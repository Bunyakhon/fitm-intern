// Standalone isolated checks: node backend/test/week4Documents.test.js. No DB pool, .env, server or child process.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { createRequire } = require('node:module');
const { randomUUID, createHash } = require('node:crypto');
const { Op } = require('sequelize');
const { createStaffDocumentsService } = require('../src/services/staffDocuments.service');
const read = require('../src/services/coopDocumentRead.service');
const rules = require('../src/services/companyResponseRules');
const calendarRules = require('../src/services/coopActivityRules');
const capacity = require('../src/services/jobCapacity.service');
const template = require('../src/services/coopDocumentTemplate');
const root = path.resolve(__dirname, '../..');
let assertions = 0;
const check = (value, label) => { assert.ok(value, label); assertions++; };
const clone = value => JSON.parse(JSON.stringify(value));
async function rejected(fn, expected) {
  await assert.rejects(fn, error => error.code === expected || error.status === expected); assertions++;
}
const record = data => Object.assign(data, {
  get(key) { return typeof key === 'string' ? this[key] : this.toJSON(); },
  toJSON() { return clone(Object.fromEntries(Object.entries(this).filter(([, value]) => typeof value !== 'function'))); },
  async update(values) { Object.assign(this, clone(values)); this.updatedAt = new Date(); return this; },
});
function fixture() {
  const staffId = randomUUID(), studentId = randomUUID(), requestId = randomUUID(), teacherId = randomUUID();
  let authorized = true, schema = true, failAudit = false;
  const student = record({ id: studentId, student_id: 'ISOLATED', first_name: 'Original', last_name: 'Fixture', major: 'IT', advisor_teacher_id: teacherId });
  const request = record({ id: requestId, student_id: studentId, status: 'approved', company_name: 'Fixture', company_address: 'Bangkok postal address', company_province: 'Bangkok', letter_recipient_name: 'Recipient', work_start_date: '2026-12-01', work_end_date: '2027-03-01', student });
  const location = record({ id: randomUUID(), address: 'Chonburi workplace', google_maps_url: 'https://maps.google.com/?q=fixture', version: 1 });
  const approvals = [
    { actor_role: 'teacher', from_status: 'advisor_review', to_status: 'department_head_review' },
    { actor_role: 'department_head', from_status: 'department_head_review', to_status: 'approved' },
  ].map(value => record({ id: randomUUID(), coop_request_id: requestId, teacher_id: teacherId, decision: 'approve', ...value }));
  const documents = [], revisions = [], responses = [], responseHistory = [], transactions = [];
  const find = (rows, where) => rows.find(row => Object.entries(where).every(([key, value]) => row[key] === value));
  const models = {
    sequelize: {
      getQueryInterface: () => ({ queryGenerator: { quoteIdentifier: value => '"' + value + '"' } }), literal: value => value,
      query: async sql => [[{ ready: sql.includes('recovery_reason_check') ? schema : true }]],
      async transaction(options, callback) {
        if (typeof options === 'function') { callback = options; options = {}; }
        transactions.push(options);
        const lists = [documents, revisions, responses, responseHistory], before = lists.map(clone);
        try { return await callback({ LOCK: { UPDATE: 'UPDATE', SHARE: 'SHARE' } }); }
        catch (error) { lists.forEach((list, index) => list.splice(0, list.length, ...before[index].map(record))); throw error; }
      },
    },
    DepartmentStaff: { findOne: async () => authorized ? { id: staffId } : null }, Teacher: {},
    Student: { findByPk: async () => student }, CoopRequest: { findByPk: async () => request },
    CoopWorkLocation: { findOne: async options => { check(options.where.student_id === studentId && options.where.coop_request_id === requestId, 'Work location scoped to request and owner'); return location; } },
    CoopRequestReview: { name: 'CoopRequestReview', findAll: async () => approvals },
    CoopDocument: {
      findOne: async ({ where }) => find(documents, where), findAll: async () => documents,
      create: async values => { const row = record({ id: randomUUID(), ...clone(values) }); documents.push(row); return row; },
    },
    CoopDocumentRevision: {
      create: async values => {
        if (failAudit) throw Error('Injected audit failure');
        check(!revisions.some(row => row.coop_document_id === values.coop_document_id && row.version === values.version), 'Unique immutable revision');
        const row = record({ id: randomUUID(), ...clone(values) }); revisions.push(row); return row;
      }, findOne: async ({ where }) => find(revisions, where), findAll: async () => revisions,
    },
    CompanyResponse: { findOne: async ({ where }) => find(responses, where), create: async values => { const row = record({ id: randomUUID(), ...clone(values) }); responses.push(row); return row; } },
    CompanyResponseHistory: { create: async values => responseHistory.push(record(clone(values))), findAll: async () => responseHistory },
  };
  const render = doc => '<html>' + JSON.stringify({ snapshot: doc.snapshot, metadata: doc.metadata, version: doc.version }) + '</html>';
  const service = createStaffDocumentsService(models, { render });
  const mutate = (type, action, body) => service.mutate(staffId, requestId, type, action, body);
  const cooperation = () => documents.find(row => row.document_type === 'cooperation');
  const placement = () => documents.find(row => row.document_type === 'placement');
  const response = (patch = {}) => ({ status: 'accepted', responded_at: '2020-01-01', note: 'Fixture response', cooperation_document_id: cooperation().id, cooperation_version: cooperation().version, ...patch });
  return { models, service, staffId, requestId, student, request, location, documents, revisions, responses, responseHistory, transactions, mutate, cooperation, placement, response,
    authorized: value => { authorized = value; }, schema: value => { schema = value; }, failAudit: value => { failAudit = value; } };
}
async function documentsQA() {
  const h = fixture();
  await rejected(() => h.mutate('placement', 'create', {}), 'COOPERATION_LETTER_REQUIRED');
  await h.mutate('cooperation', 'create', { issue_date: '2026-12-07', subject: 'Saved subject' });
  const frozen = clone(h.cooperation().snapshot);
  check(frozen.request.company_address === 'Bangkok postal address' && frozen.work_location.address === 'Chonburi workplace', 'Postal and actual work addresses are distinct');
  h.student.first_name = 'Changed profile'; h.location.address = 'Changed workplace';
  const before = JSON.stringify([h.documents, h.revisions]);
  await h.service.previewDraft(h.staffId, h.requestId, 'cooperation', { version: 1, subject: 'Unsaved preview' });
  check(before === JSON.stringify([h.documents, h.revisions]) && h.transactions.at(-1).readOnly, 'Preview is read-only');
  await h.mutate('cooperation', 'generate', { version: 1 });
  const oldHTML = h.cooperation().rendered_html;
  check(h.cooperation().metadata.official === false && h.cooperation().snapshot.student.first_name === 'Original', 'Mockup and original snapshot retained');
  check(h.cooperation().content_sha256 === createHash('sha256').update(oldHTML).digest('hex'), 'Generated content hash');
  await rejected(() => h.mutate('placement', 'create', {}), 'COMPANY_RESPONSE_REQUIRED');
  await h.service.recordCompanyResponse(h.staffId, h.requestId, h.response());
  await h.mutate('placement', 'create', { issue_date: '2026-12-07' });
  check(h.placement().snapshot.work_location.address === 'Changed workplace' && h.cooperation().snapshot.work_location.address === 'Chonburi workplace', 'New placement captures actual workplace without changing cooperation evidence');
  h.location.address = 'Later change';
  await h.mutate('placement', 'generate', { version: 1 });
  check(h.placement().snapshot.work_location.address === 'Changed workplace', 'Saved placement workplace remains frozen');
  await rejected(() => h.service.recordCompanyResponse(h.staffId, h.requestId, h.response({ version: 1, correction_reason: 'Correct actual response' }), true), 'COMPANY_RESPONSE_LOCKED_BY_PLACEMENT');
  await h.mutate('cooperation', 'edit', { version: 2, subject: 'Changed letter' });
  await h.mutate('cooperation', 'generate', { version: 3 });
  for (const action of ['edit', 'generate']) await rejected(() => h.mutate('placement', action, { version: 2 }), 'COOPERATION_RESPONSE_MISMATCH');
  await rejected(() => h.service.previewDraft(h.staffId, h.requestId, 'placement', { version: 2 }), 'COOPERATION_RESPONSE_MISMATCH');
  await rejected(() => h.mutate('placement', 'create', {}), 'COOPERATION_RESPONSE_MISMATCH');
  const detail = await h.service.detail(h.staffId, h.requestId);
  check(detail.placement.code === 'COOPERATION_RESPONSE_MISMATCH', 'Eligibility explains stale binding');
  h.schema(false);
  await rejected(() => h.service.recover(h.staffId, h.requestId, { version: 2, reason: 'Revision changed' }), 'DOCUMENT_RECOVERY_SCHEMA_REQUIRED'); h.schema(true);
  await rejected(() => h.service.recover(h.staffId, h.requestId, { version: 1, reason: 'Stale' }), 409);
  const historyBefore = clone(h.revisions);
  h.failAudit(true); await assert.rejects(() => h.service.recover(h.staffId, h.requestId, { version: 2, reason: 'Injected rollback' }), /Injected audit failure/); assertions++;
  h.failAudit(false);
  check(h.placement().status === 'generated' && h.revisions.length === historyBefore.length, 'Audit failure rolls back recovery in transaction fixture');
  await h.service.recover(h.staffId, h.requestId, { version: 2, reason: 'Company must reconfirm changed revision' });
  check(h.placement().status === 'cancelled' && h.revisions.at(-1).reason, 'Recovery records cancelled state, reason, actor and version');
  await rejected(() => h.service.recover(h.staffId, h.requestId, { version: 3, reason: 'Repeat' }), 409);
  await rejected(() => h.service.recordCompanyResponse(h.staffId, h.requestId, h.response({ cooperation_version: 2, version: 1, correction_reason: 'Old UI' }), true), 'COOPERATION_REVISION_CONFLICT');
  await h.service.recordCompanyResponse(h.staffId, h.requestId, h.response({ version: 1, correction_reason: 'Actual acceptance for latest letter' }), true);
  check(h.responses[0].version === 2 && h.responses[0].cooperation_version === 4 && h.responseHistory.length === 2, 'Explicit correction binds latest evidence and appends history');
  await h.mutate('placement', 'create', { issue_date: '2026-12-07' });
  check(h.placement().version === 4 && h.documents.length === 2, 'Recreate reuses document identity with increasing version');
  await h.mutate('placement', 'generate', { version: 4 });
  check(h.placement().version === 5 && h.placement().status === 'generated', 'New current placement generated');
  const historical = await h.service.content(h.staffId, h.requestId, 'cooperation', { version: '2' });
  check(historical.html === oldHTML && historical.filename.startsWith('historical-'), 'Historical content unchanged and filename distinguished');
  const placementHistory = await h.service.content(h.staffId, h.requestId, 'placement', { version: '2' });
  check(placementHistory.filename.startsWith('historical-'), 'Cancelled placement remains downloadable as history');
  h.responses[0].version++;
  await rejected(() => h.mutate('placement', 'generate', { version: 5 }), 'PLACEMENT_ACCEPTANCE_MISMATCH'); h.responses[0].version--;
  h.authorized(false); await rejected(() => h.service.recover(h.staffId, h.requestId, { version: 5, reason: 'Unauthorized' }), 403); h.authorized(true);
  const admin = createStaffDocumentsService(h.models, { adminClaims: { id: randomUUID() } });
  await rejected(() => admin.recover(h.staffId, h.requestId, { version: 5, reason: 'Admin must not impersonate Staff' }), 409);
  const html = template.renderDevelopmentLetter({ ...h.cooperation().toJSON(), preview: true });
  check(html.includes('เอกสารตัวอย่าง — ไม่ใช่หนังสือทางการ') && html.includes('สถานที่ปฏิบัติงานจริง') && html.includes('Bangkok postal address') && html.includes('Chonburi workplace'), 'Actual template separates addresses and preserves watermark');
  const saved = clone(h.cooperation().snapshot); template.effectiveSnapshot(saved, { manual_fields: { 'request.company_address': 'Must not overwrite', 'work_location.address': 'Must not overwrite' } });
  check(saved.request.company_address === frozen.request.company_address && saved.work_location.address === frozen.work_location.address, 'Effective snapshot never mutates originals');
  const tampered = h.revisions.find(row => row.coop_document_id === h.cooperation().id && row.version === 2); tampered.rendered_html += 'tampered';
  await rejected(() => h.service.content(h.staffId, h.requestId, 'cooperation', { version: '2' }), 500);
  const draft = fixture(); await draft.mutate('cooperation', 'create', { issue_date: '2026-12-07' }); await draft.mutate('cooperation', 'generate', { version: 1 }); await draft.service.recordCompanyResponse(draft.staffId, draft.requestId, draft.response()); await draft.mutate('placement', 'create', {});
  await draft.service.recover(draft.staffId, draft.requestId, { version: 1, reason: 'Cancel draft' });
  await rejected(() => draft.mutate('placement', 'create', {}), 'COMPANY_RESPONSE_RECONFIRM_REQUIRED');
  await draft.service.recordCompanyResponse(draft.staffId, draft.requestId, draft.response({ version: 1, correction_reason: 'Reconfirm same actual acceptance after recovery' }), true);
  await draft.mutate('placement', 'create', {}); check(draft.placement().version === 3, 'Draft recovery permits recreation only after reconfirmation');
  const badBinding = rules.placementEligibility({ status: 'approved' }, { id: 'A', status: 'generated', version: 2, content_sha256: 'hash', generated_at: new Date() }, { status: 'accepted', cooperation_document_id: 'B', cooperation_version: 2 });
  check(!badBinding.available, 'Document ID mismatch rejected');
  const missing = fixture(); missing.location.address = null;
  await missing.mutate('cooperation', 'create', { issue_date: '2026-12-07' });
  await rejected(() => missing.mutate('cooperation', 'generate', { version: 1 }), 'DOCUMENT_MISSING_DATA');
  await missing.mutate('cooperation', 'edit', { version: 1, manual_fields: { 'work_location.address': 'Manual actual workplace' } });
  await missing.mutate('cooperation', 'generate', { version: 2 });
  check(missing.cooperation().snapshot.work_location.address === null && missing.cooperation().metadata.manual_fields['work_location.address'], 'Manual workplace supplements letter only');
  await missing.service.recordCompanyResponse(missing.staffId, missing.requestId, missing.response());
  check(missing.responses.length === 1, 'Manually completed workplace permits response without changing source snapshot');
  const legacy = fixture(); legacy.location.address = null;
  await legacy.mutate('cooperation', 'create', {}); delete legacy.cooperation().snapshot.work_location;
  await legacy.mutate('cooperation', 'generate', { version: 1 });
  await legacy.service.recordCompanyResponse(legacy.staffId, legacy.requestId, legacy.response());
  const legacyDetail = await legacy.service.detail(legacy.staffId, legacy.requestId);
  check(legacyDetail.editor_missing_fields.placement.includes('work_location.address') && !Object.hasOwn(legacy.cooperation().snapshot, 'work_location'), 'Legacy cooperation remains usable; new placement requests missing actual workplace');
  check(template.effectiveSnapshot(legacy.cooperation().snapshot, { manual_fields: { 'work_location.address': 'Manual actual workplace' } }).work_location.address === 'Manual actual workplace', 'Legacy letter accepts an explicit worksite supplement without missing-section error');
  await legacy.mutate('placement', 'create', {});
  await rejected(() => legacy.mutate('placement', 'generate', { version: 1 }), 'DOCUMENT_MISSING_DATA');
}
function viewModule(file, extras = {}) {
  const context = vm.createContext({ ...extras });
  vm.runInContext(fs.readFileSync(path.join(root, file), 'utf8').replace(/^import .*;\r?\n/gm, '').replace(/^export /gm, ''), context);
  return context;
}
async function periodAndCalendarQA() {
  const view = viewModule('frontend/src/pages/coopActivityView.js');
  const stamp = view.bangkokLocal('2026-12-31T18:00:59.999Z', true) + '+07:00';
  check(stamp === '2027-01-01T01:00:59+07:00' && +calendarRules.dateTime(stamp) === +new Date('2026-12-31T18:00:59Z'), 'Overview preserves Bangkok seconds without fractions');
  check(view.bangkokLocal('2026-12-31T18:00:59.999Z') === '2027-01-01T01:00', 'Calendar form remains minute precision');
  check(view.monthRange('2026-12').to === '2027-01-01T00:00+07:00', 'Year boundary');
  check(view.shiftCalendarMonth('2026-12', 1) === '2027-01' && view.shiftCalendarMonth('2027-01', -1) === '2026-12' && view.shiftCalendarMonth('2024-03', -1) === '2024-02', 'Calendar month navigation preserves year/leap boundaries');
  check(view.calendarDays('2024-02', []).length === 29 && view.calendarDays('2025-02', []).length === 28, 'Leap year');
  const event = [{ starts_at: '2026-12-31T23:00+07:00', ends_at: '2027-01-02T00:00+07:00' }];
  check(view.calendarDays('2027-01', event)[0].activities.length === 1 && view.calendarDays('2027-01', event)[1].activities.length === 0, 'Midnight exclusive boundary');
  const m = { CoopAcademicPeriod: {}, sequelize: { literal: value => value } };
  const filter = read.trackingFilters(m, { academic_year: '2569', semester: '2' });
  check(filter.period.where.academic_year === 2569 && filter.period.where.semester === 2, 'Year and semester share bound-period association');
  check(read.trackingFilters(m, { period: 'legacy' }).requestWhere.academic_period_id === null, 'Legacy never inferred from current period');
  await rejected(async () => read.trackingFilters(m, { period: 'legacy', semester: '2' }), 400);
  await rejected(async () => read.trackingFilters(m, { semester: '2 OR 1=1' }), 400);
  const ui = viewModule('frontend/src/pages/coopPeriodFilters.js', { Option: function(text, value) { this.text = text; this.value = value; } });
  const select = value => ({ value, replaceChildren(...options) { this.options = options; } });
  const year = select('2569'), semester = select('2'), periods = [{ academic_year: 2568, semester: 2 }, { academic_year: 2569, semester: 1 }];
  ui.populatePeriodFilters(year, semester, periods); check(semester.value === '' && semester.options.length === 2, 'Changing year clears unavailable semester from actual options');
  year.value = 'legacy'; ui.populatePeriodFilters(year, semester, periods); check(semester.disabled && ui.periodQuery(year.value, '2').period === 'legacy', 'Legacy disables semester and excludes year query');
  const statuses = ['advisor_review', 'approved', 'cancelled', 'rejected'];
  const models = { CoopRequest: { findAll: async options => [{ job_posting_id: 'fixture', reserved: statuses.filter(status => !options.where.status[Op.notIn].includes(status)).length }] } };
  const job = { id: 'fixture', quota: 3 };
  check((await capacity.attachCapacity(models, [job]))[0].capacity.remaining === 1, 'Shared capacity excludes released requests'); statuses[0] = 'cancelled';
  check((await capacity.attachCapacity(models, [job]))[0].capacity.remaining === 2 && job.quota === 3, 'Cancellation releases exactly one without changing quota');
  check((await capacity.attachCapacity(models, [job]))[0].capacity.remaining === 2, 'Repeated read does not release twice');
}
async function cancellationQA() {
  for (const stage of ['advisor_review', 'department_head_review']) for (const order of ['cancel-cancel', 'approve-cancel', 'cancel-approve']) {
    const ids = { staff: randomUUID(), teacher: randomUUID(), head: randomUUID(), student: randomUUID(), request: randomUUID(), job: randomUUID() };
    const audits = [], orders = []; let tail = Promise.resolve();
    const request = { id: ids.request, student_id: ids.student, job_posting_id: ids.job, status: stage, updatedAt: new Date('2026-12-07T00:00:00Z'), async update(values) { Object.assign(this, values); this.updatedAt = new Date(+this.updatedAt + 1); } };
    const student = { id: ids.student, advisor_teacher_id: ids.teacher };
    const models = {
      sequelize: { async transaction(options, callback) { const tx = { LOCK: { UPDATE: 'UPDATE', SHARE: 'SHARE' }, order: [] }; try { return await callback(tx); } finally { orders.push(tx.order); tx.release?.(); } } },
      DepartmentStaff: { findOne: async ({ transaction }) => { transaction.order.push('actor'); return { id: ids.staff }; } },
      Teacher: { findOne: async ({ where, transaction }) => { transaction.order.push('actor'); return { id: where.id, status: 'active', department: 'IT', is_department_head: where.id === ids.head }; }, findByPk: async () => ({ department: 'IT' }) },
      JobPosting: { findByPk: async (id, { transaction }) => { const previous = tail; tail = new Promise(resolve => { transaction.release = resolve; }); await previous; transaction.order.push('job'); return { id }; } },
      Student: { findByPk: async (id, { transaction }) => { transaction.order.push('student'); return student; } },
      CoopRequest: { findByPk: async (id, options) => { if (options.lock) options.transaction.order.push('request'); return request; }, unscoped() { return this; } },
      CoopRequestReview: { create: async values => { audits.push(values); return values; } },
    };
    const file = path.join(root, 'backend/src/services/roleWorkflow.service.js'), relative = createRequire(file), module = { exports: {} };
    const dependencies = { '../models': models, './teacherAuth.service': { TEACHER_PROFILE_FIELDS: [] }, './staffAuth.service': {}, './coopAcademic.service': { createAcademicService: () => ({}) }, './coopEligibility.service': { createEligibilityService: () => ({ approval: async () => {} }) } };
    vm.runInNewContext(fs.readFileSync(file, 'utf8'), { module, exports: module.exports, require: name => Object.hasOwn(dependencies, name) ? dependencies[name] : relative(name), Date, console });
    const service = module.exports.createRoleWorkflowService(models), expected = { reason: 'Fixture', expected_status: stage, expected_updated_at: request.updatedAt.toISOString() };
    const cancel = () => service.reviewRequest('department_staff', ids.staff, ids.request, 'cancel', expected);
    const approve = () => service.reviewRequest(stage === 'advisor_review' ? 'teacher' : 'department_head', stage === 'advisor_review' ? ids.teacher : ids.head, ids.request, 'approve', {});
    const operations = order === 'cancel-cancel' ? [cancel, cancel] : order === 'approve-cancel' ? [approve, cancel] : [cancel, approve];
    const results = await Promise.allSettled(operations.map(operation => operation()));
    check(results.filter(result => result.status === 'fulfilled').length === 1, `${stage}/${order}: one winner`);
    check(results.find(result => result.status === 'rejected').reason.status === 409, 'Stale/transition conflict');
    check(audits.length === 1, 'One audit only');
    check(orders.every(values => values.join(',') === 'actor,job,student,request'), 'Job -> Student -> Request lock ordering');
    const legacy = await service.reviewRequest('department_staff', ids.staff, ids.request, 'cancel', { reason: 'Legacy reason-only client' }).then(() => true, error => error.status);
    check(legacy === (order === 'approve-cancel' && stage === 'advisor_review' ? true : 409), 'Legacy compatibility and allowed statuses preserved');
  }
}
async function calendarQA() {
  const { createCoopActivityService } = require('../src/services/coopActivity.service');
  const staffId = randomUUID(), rows = [], history = [], targets = [], lockKeys = [];
  const group = { id: randomUUID(), academic_year: 2569, cohort_year: 2566, year_level: 4, display_name: 'Fixture annual group', display_order: 0, version: 1, header_tone: 'yellow' };
  const otherYearGroup = { ...group, id: randomUUID(), academic_year: 2570 };
  const groups = [group, otherYearGroup];
  let lastQuery, schemaReady = true;
  // Only the conditions used by this Calendar fixture; no database or general ORM emulator.
  const matches = (row, where) => Object.entries(where).every(([key, value]) => {
    if (value && Object.hasOwn(value, Op.in)) return value[Op.in].includes(row[key]);
    if (value && Object.hasOwn(value, Op.ne)) return row[key] !== value[Op.ne];
    if (value && Object.hasOwn(value, Op.gt)) return new Date(row[key]) > value[Op.gt];
    if (value && Object.hasOwn(value, Op.lt)) return new Date(row[key]) < value[Op.lt];
    return row[key] === value;
  });
  const hydrate = row => {
    if (row) row.targets = targets.filter(target => target.activity_id === row.id).map(target => ({ group_id: target.group_id, group: groups.find(item => item.id === target.group_id) }));
    return row;
  };
  const m = {
    sequelize: {
      query: async (sql, options) => {
        if (sql.includes("to_regclass('public.coop_activities')")) return [[{ activities: true, history: true, groups: true, targets: schemaReady, header_tone: true, annual_columns: 4, annual_constraints: 10, annual_indexes: 4 }]];
        if (sql === 'SELECT pg_advisory_xact_lock(hashtextextended(:key,0))') { lockKeys.push(options.replacements.key); return [[]]; }
        throw Error('Unexpected Calendar fixture SQL');
      },
      transaction: async callback => callback({ LOCK: { SHARE: 'SHARE', UPDATE: 'UPDATE' } }),
    },
    DepartmentStaff: { findOne: async () => ({ id: staffId, first_name: 'Fixture', last_name: 'Staff' }) },
    CoopActivityGroup: { findAll: async ({ where }) => groups.filter(row => matches(row, where)).sort((a, b) => a.id.localeCompare(b.id)) },
    CoopActivityTarget: {
      bulkCreate: async values => { targets.push(...clone(values)); },
      destroy: async ({ where }) => { for (let i = targets.length - 1; i >= 0; i--) if (matches(targets[i], where)) targets.splice(i, 1); },
    },
    CoopActivity: {
      findOne: async ({ where }) => hydrate(rows.find(row => matches(row, where))),
      findByPk: async id => hydrate(rows.find(row => row.id === id)),
      create: async values => { const row = record({ id: randomUUID(), ...values }); row.reload = async () => hydrate(row); rows.push(row); return row; },
      findAndCountAll: async options => { lastQuery = options; const filtered = rows.filter(row => matches(row, options.where)); return { rows: filtered.slice(options.offset, options.offset + options.limit).map(hydrate), count: filtered.length }; },
    },
    CoopActivityHistory: {
      create: async values => history.push(record(clone(values))),
      findOne: async ({ where }) => history.find(row => matches(row, where)),
      findAll: async ({ where }) => history.filter(row => matches(row, where)),
    },
  };
  const service = createCoopActivityService(m), input = { creation_key: randomUUID(), title: 'Fixture activity', category: 'training', starts_at: '2026-12-31T23:00+07:00', ends_at: '2027-01-01T01:00+07:00', status: 'draft', internal_notes: 'Private fixture note',
    academic_year: group.academic_year, group_ids: [group.id], is_all_day: false, show_on_index: false,
    schedule_presentation: { row_order: 1, column_ids: [group.id], tone: 'exam', text_format: 'marks' } };
  schemaReady = false;
  await rejected(() => service.create(staffId, input), 'ACTIVITY_SCHEMA_REQUIRED');
  check(rows.length === 0 && history.length === 0 && targets.length === 0 && lockKeys.length === 0, 'Schema failure stops before Calendar mutation or advisory lock');
  schemaReady = true;
  await rejected(() => service.create(staffId, { ...input, creation_key: randomUUID(), status: 'published', group_ids: [], schedule_presentation: {} }), 'ANNUAL_TARGETS_REQUIRED');
  await rejected(() => service.create(staffId, { ...input, creation_key: randomUUID(), status: 'published', academic_year: null, group_ids: [], schedule_presentation: {} }), 'ANNUAL_TARGETS_REQUIRED');
  await rejected(() => service.create(staffId, { ...input, creation_key: randomUUID(), group_ids: [otherYearGroup.id], schedule_presentation: {} }), 'GROUP_YEAR_MISMATCH');
  await rejected(() => service.create(staffId, { ...input, creation_key: randomUUID(), schedule_presentation: { column_ids: [otherYearGroup.id] } }), 'PRESENTATION_YEAR_MISMATCH');
  check(rows.length === 0 && history.length === 0 && targets.length === 0, 'Invalid annual targets, presentation columns and publish input create no records');
  const first = await service.create(staffId, input), replay = await service.create(staffId, input);
  check(history[0].staff_id === staffId && rows[0].created_by === staffId && rows[0].updated_by === staffId, 'Activity service records the genuine authenticated Staff identity in event and history');
  check(first.activity.version === 1 && replay.replayed && history.length === 1 && rows.length === 1, 'Calendar durable retry does not duplicate event or audit');
  check(targets.length === 1 && targets[0].activity_id === first.activity.id && targets[0].group_id === group.id && targets[0].academic_year === input.academic_year, 'Annual target link preserves activity, group and academic year');
  check(first.activity.groups[0]?.header_tone === 'yellow' && first.activity.schedule_presentation.column_ids[0] === group.id, 'Activity reload exposes annual group and presentation fields');
  check(lockKeys.includes(input.creation_key), 'Creation advisory lock uses its own query contract');
  const createdSnapshot = clone(history[0].snapshot);
  group.display_name = 'Renamed fixture annual group'; group.header_tone = 'blue';
  const renamedReplay = await service.create(staffId, input);
  check(renamedReplay.replayed && renamedReplay.activity.groups[0]?.display_name === group.display_name && history.length === 1 && targets.length === 1, 'Creation retry uses original snapshot after group rename without duplicate targets or audit');
  check(JSON.stringify(history[0].snapshot) === JSON.stringify(createdSnapshot), 'Group changes do not mutate the created history snapshot');
  await rejected(() => service.create(staffId, { ...input, title: 'Conflicting retry' }), 'CREATION_KEY_CONFLICT');
  check((await service.list()).total === 0, 'Unpublished activity hidden from students');
  await rejected(() => service.detail(first.activity.id), 'ACTIVITY_NOT_FOUND');
  const edit = { ...input, version: 1, reason: 'Publish actual event', status: 'published' }; delete edit.creation_key;
  await service.update(staffId, first.activity.id, edit);
  check(history.length === 2 && rows[0].version === 2, 'Calendar edit/publish appends audit');
  await rejected(() => service.update(staffId, first.activity.id, edit), 'STALE_ACTIVITY');
  const publicView = await service.detail(first.activity.id);
  check(!Object.hasOwn(publicView.activity, 'internal_notes') && !Object.hasOwn(publicView.activity, 'created_by') && !Object.hasOwn(publicView, 'history'), 'Student projection excludes staff notes, identity and audit');
  await service.list({ from: '2027-01-01T00:00:59+07:00', to: '2027-02-01T00:00+07:00' }, true);
  check(+lastQuery.where.ends_at[Op.gt] === +new Date('2026-12-31T17:00:59Z') && +lastQuery.where.starts_at[Op.lt] === +new Date('2027-01-31T17:00Z'), 'Overview uses strict end boundary and month query uses exclusive start boundary');
  await service.update(staffId, first.activity.id, { version: 2, reason: 'Canceled event' }, true);
  check((await service.detail(first.activity.id)).activity.status === 'canceled' && history.length === 3, 'Published cancellation remains visible with history');
  check(targets.length === 1 && JSON.stringify(history[0].snapshot) === JSON.stringify(createdSnapshot) && history[1].snapshot.groups[0].header_tone === 'blue', 'Edit replaces target links once and cancellation preserves links and immutable earlier history');
  await rejected(() => service.update(staffId, first.activity.id, { version: 3, reason: 'Again' }, true), 'ACTIVITY_CANCELED');
  await rejected(() => service.create(staffId, { ...input, creation_key: randomUUID(), starts_at: '2025-02-29T12:00+07:00' }), 'INVALID_DATE');
}
async function ownershipAndQueueQA() {
  const h = fixture(); await h.mutate('cooperation', 'create', {}); await h.mutate('cooperation', 'generate', { version: 1 });
  const source = fs.readFileSync(path.join(root, 'backend/src/controllers/coopRequest.controller.js'), 'utf8');
  const owned = source.slice(source.indexOf('async function findOwnedRequest('), source.indexOf('exports.getMyCoopRequests ='));
  const content = source.slice(source.indexOf('exports.getMyDocumentContent ='), source.indexOf('exports.createCoopRequest ='));
  const exports = {}; let reads = 0;
  vm.runInNewContext(owned + content, { exports, require: () => require('../src/validators/roleWorkflow.validator'), registry: h.models,
    CoopRequest: { findOne: async ({ where }) => where.student_id === h.student.id && where.id === h.requestId ? h.request : null },
    sequelize: h.models.sequelize, documentRead: { readDocumentContent: (...args) => { reads++; return read.readDocumentContent(...args); } },
    toErrorResponse: (error, res) => { res.statusCode = error.status; },
  });
  const response = () => ({ statusCode: 200, set() {}, send(value) { this.value = value; } });
  const req = { user: { id: randomUUID() }, params: { id: h.requestId, type: 'cooperation', mode: 'download' }, query: { version: '2' } };
  const forbidden = response(); await exports.getMyDocumentContent(req, forbidden);
  check(forbidden.statusCode === 404 && reads === 0 && !forbidden.value, 'Foreign student cannot reach document bytes');
  req.user.id = h.student.id; const permitted = response(); await exports.getMyDocumentContent(req, permitted);
  check(permitted.value === h.cooperation().rendered_html && reads === 1, 'Owning student reads exact Staff-generated revision');
  let listed, counted;
  const catalog = [{ academic_year: 2568, semester: 2 }, { academic_year: 2569, semester: 1 }];
  h.models.CoopRequest.findAll = async options => { listed = options; return []; };
  h.models.CoopRequest.count = async options => { counted = options; return 0; };
  h.models.CoopAcademicPeriod = { findAll: async () => catalog };
  for (const filters of [{ academic_year: '2568', semester: '2', search: 'Fixture', program: 'IT' }, { period: 'legacy' }]) {
    const result = await h.service.list(h.staffId, { ...filters, metadata: '1', offset: '25', limit: '25' });
    check(result.total === 0 && result.filters.periods === catalog && listed.offset === 25, 'Document queue returns actual period catalog and count metadata');
    check(counted.where === listed.where && counted.transaction === listed.transaction && counted.distinct && h.transactions.at(-1).readOnly, 'Queue rows and totals use identical predicates in one read snapshot');
    check(counted.include[1].where?.semester === listed.include[1].where?.semester && (filters.period !== 'legacy' || counted.where.academic_period_id === null), 'Period/legacy count matches row scope');
  }
  check(Array.isArray(await h.service.list(h.staffId, {})), 'Overview array API consumer remains compatible');
  const integrity = require('../src/db/week4DocumentRecoveryIntegrity');
  const sql = fs.readFileSync(path.join(root, 'backend/src/db/migrations/20261207_week4_document_recovery_forward.sql'), 'utf8');
  for (const item of integrity.constraints) check(sql.includes(`ADD CONSTRAINT ${item.name} ${item.definition} NOT VALID`), 'Forward SQL and model-driven CHECK definition match');
  check(integrity.constraints.find(item => item.name === 'coop_document_revisions_action_check').definition.includes('version >= 1'), 'Initialization preserves user-activated positive revision version guard');
}
async function frontendQA() {
  // Minimal DOM adapter tests event/query contracts only; it makes no rendering claims.
  const html = fs.readFileSync(path.join(root, 'frontend/src/department_staff/department_staff.html'), 'utf8');
  class Element {
    constructor(tag, owner) { this.tagName = tag; this.ownerDocument = owner; this.children = []; this.dataset = {}; this.value = ''; this.listeners = {}; this.textContent = ''; this.classList = { add() {} }; }
    append(...rows) { this.children.push(...rows); }
    replaceChildren(...rows) { this.children = rows; }
    before() {} focus() {} remove() {} click() { (this.ownerDocument.clicked ||= []).push(this); return this.fire('click'); }
    setAttribute(name, value) { (this.attributes ||= {})[name] = value; } removeAttribute(name) { delete this.attributes?.[name]; }
    addEventListener(type, listener) { (this.listeners[type] ||= []).push(listener); }
    async fire(type, event = {}) { for (const fn of this.listeners[type] || []) await fn({ preventDefault() {}, target: this, ...event }); await new Promise(setImmediate); }
    querySelectorAll(selector) { return this.children.flatMap(child => [ ...(selector.split(', ').includes(child.tagName) || (selector === '[data-supplement-field]' && child.dataset.supplementField) ? [child] : []), ...child.querySelectorAll(selector) ]); }
  }
  const period = viewModule('frontend/src/pages/coopPeriodFilters.js', { Option: function(text, value) { this.text = text; this.value = value; } });
  const calendar = viewModule('frontend/src/pages/coopActivityView.js');
  const createdUrls = [], revokedUrls = [], timers = [];
  const statusView = viewModule('frontend/src/pages/coopDocumentStatus.js', { Blob, URL: { createObjectURL() { const value = 'blob:fixture-' + createdUrls.length; createdUrls.push(value); return value; }, revokeObjectURL(value) { revokedUrls.push(value); } }, setTimeout: callback => timers.push(callback) });
  for (const tracking of [false, true]) {
    const ids = new Map(), document = { createElement: tag => new Element(tag, document), getElementById: id => { assert.ok(ids.has(id), `HTML must define ${id}`); return ids.get(id); }, addEventListener() {}, dispatchEvent() {} };
    for (const [, tag, id] of html.matchAll(/<(\w+)[^>]*\bid="([^"]+)"/g)) ids.set(id, new Element(tag, document));
    const storage = new Map([['fixture-key', 'fixture-session']]), queries = [], catalog = [{ academic_year: 2568, semester: 2 }, { academic_year: 2569, semester: 1 }];
    let modal, recovered, responseBody, failList = false, total = 60, widgetMounts = 0, widgetLoads = 0, widgetCanLeave = true;
    const h = fixture(); await h.mutate('cooperation', 'create', {}); await h.mutate('cooperation', 'generate', { version: 1 });
    const data = await h.service.detail(h.staffId, h.requestId);
    const noop = () => {}, widget = () => { widgetMounts++; return { canLeave: () => widgetCanLeave, dispose() {}, load() { widgetLoads++; } }; };
    const context = viewModule(tracking ? 'frontend/src/pages/staffCoopRequests.js' : 'frontend/src/pages/staffDocuments.js', {
      STAFF_TOKEN_KEY: 'fixture-key', ...period, bangkokLocal: calendar.bangkokLocal, URL,
      getCurrentStaff: noop, getDocumentQueue: noop, getDocumentRequest: noop, saveStaffDocument: noop, getStaffDocumentContent: noop, previewStaffDocumentDraft: noop, saveCompanyResponse: noop, recoverPlacement: noop,
      getStaffCoopRequests: noop, getStaffCoopRequest: noop, cancelStaffCoopRequest: noop, mountStaffConsentSearch: widget, mountEligibilityReview: widget,
      LETTER_STATUS: { generated: 'มีฉบับตัวอย่าง' }, trackingDate: () => '', renderTrackingSummary: statusView.renderTrackingSummary, statusBadge: statusView.statusBadge,
      CustomEvent: function(type, values) { this.type = type; Object.assign(this, values); },
    });
    const get = id => document.getElementById(id), prefix = tracking ? 'staffCoop' : 'staffDocument';
    get(tracking ? 'staffCoopDocumentType' : 'staffQueueType').value = 'cooperation';
    get(tracking ? 'staffCoopDocumentStatus' : 'staffDocumentStatus').value = 'all';
    const mount = tracking ? context.mountStaffCoopRequests : context.mountStaffDocuments;
    const api = mount({ document, storage: { getItem: key => storage.get(key), removeItem: key => storage.delete(key) }, location: { replace() {} }, me: async () => ({ data: { id: h.staffId, is_active: true } }),
      list: async query => { queries.push(clone(query)); if (failList) throw Error('Fixture network error'); return { data: { rows: total ? [h.request] : [], total, filters: { periods: catalog, programs: ['IT'] }, summary: { total, pending: 10, cancelled: 5, cooperation: 4, placement: 2 } } }; },
      detail: async () => ({ data }), save: noop, content: noop, draftPreview: noop, cancel: noop,
      responseSave: async (id, body) => { responseBody = body; }, recover: async (id, body) => { recovered = body; }, confirm: options => { modal = options; }, toast: noop, loading: noop,
    });
    await api.ready;
    check(await api.refresh() === true, 'Queue completes rendering without swallowed UI errors');
    check(!get(tracking ? 'staffCoopPagination' : 'staffDocumentPagination').hidden, 'Multi-page queue retains pagination');
    check(queries.at(-1).offset === 0 && queries.at(-1).metadata === '1', 'Queue starts with consistent metadata and first page');
    await get(tracking ? 'staffCoopNext' : 'staffNext').fire('click');
    check(queries.at(-1).offset === 25, 'Queue pagination retains page size');
    get(prefix + 'Year').value = '2569'; get(prefix + 'Semester').value = '2'; await get(prefix + 'Year').fire('change');
    check(queries.at(-1).offset === 0 && queries.at(-1).academic_year === '2569' && !queries.at(-1).semester, 'Year change clears incompatible semester before request and resets page');
    get(prefix + 'Semester').value = '1'; await get(prefix + 'Semester').fire('change');
    check(queries.at(-1).semester === '1', 'Semester filter serialized');
    get(prefix + 'Year').value = 'legacy'; await get(prefix + 'Year').fire('change');
    check(queries.at(-1).period === 'legacy' && !queries.at(-1).academic_year && get(prefix + 'Semester').disabled, 'Legacy request and disabled semester');
    await get(prefix + 'Reset').fire('click');
    check(!queries.at(-1).period && !queries.at(-1).academic_year && !queries.at(-1).semester && !get(prefix + 'Semester').disabled, 'Reset restores all periods');
    total = 0; check(await api.refresh() === true && get(tracking ? 'staffCoopPagination' : 'staffDocumentPagination').hidden, 'Empty queue hides pagination');
    check(get(tracking ? 'staffCoopList' : 'staffDocumentList').querySelectorAll('td').some(cell => cell.colSpan >= 6), 'Empty message stays inside table');
    total = 1; check(await api.refresh() === true && get(tracking ? 'staffCoopPagination' : 'staffDocumentPagination').hidden, 'Single-page queue hides pagination'); total = 60;
    failList = true; await api.refresh(); check(!get(prefix + 'Reset').disabled, 'Network failure restores controls for retry'); failList = false;
    check(await api.refresh() === true, 'Retry restores rows and Backend counts');
    if (tracking) {
      const count = queries.length; get('staffCoopSearch').value = 'Retained filter';
      check(get('staffCoopSummary').children.length === 5 && widgetMounts === 2, 'Five Backend summary cards and two modules mounted once');
      await get('staffStudentDocumentsTab').fire('click');
      check(get('staffStudentDocumentsTab').attributes['aria-selected'] === 'true' && get('staffRequestPanel').hidden, 'Document tab selects one panel');
      check(widgetLoads === 0, 'Document search waits for an explicit search query');
      await get('staffC04Tab').fire('click'); check(widgetLoads === 1, 'C04 loads on first activation');
      await get('staffRequestTab').fire('click'); await get('staffC04Tab').fire('click');
      check(widgetLoads === 2 && widgetMounts === 2 && queries.length === count + 1 && get('staffCoopSearch').value === 'Retained filter', 'Tab reentry reloads data while preserving filters and module instances');
      widgetCanLeave = false; await get('staffRequestTab').fire('click'); check(get('staffC04Tab').attributes['aria-selected'] === 'true', 'Open child modal blocks parent tab switch'); widgetCanLeave = true;
      await get('staffC04Tab').fire('keydown', { key: 'Home' }); check(get('staffRequestTab').attributes['aria-selected'] === 'true' && get('staffRequestTab').tabIndex === 0, 'Home restores request tab with roving focus');
      await get('staffRequestTab').fire('keydown', { key: 'End' }); check(get('staffC04Tab').attributes['aria-selected'] === 'true', 'End activates C04');
      await get('staffC04Tab').fire('keydown', { key: 'ArrowRight' }); check(get('staffRequestTab').attributes['aria-selected'] === 'true', 'Arrow navigation wraps');
      storage.clear(); await get('staffStudentDocumentsTab').fire('click'); check(get('staffRequestTab').attributes['aria-selected'] === 'true', 'Expired session blocks tab interaction');
      continue;
    }
    check(await api.openDetail(h.requestId) === true, 'Document detail and editor complete rendering');
    get('staffCompanyRespondedAt').value = '2026-12-07'; await get('staffCompanyResponseForm').fire('submit');
    const firstModal = modal; await get('staffCompanyResponseForm').fire('submit'); check(firstModal === modal, 'Second response submit cannot nest confirmation');
    await modal.onConfirm(); modal.onClose();
    check(responseBody.cooperation_document_id === h.cooperation().id && responseBody.cooperation_version === 2, 'UI sends explicit cooperation revision binding');
    data.documents.push({ id: randomUUID(), document_type: 'placement', status: 'draft', version: 1 }); data.recovery_ready = true;
    await api.openDetail(h.requestId); await get('staffPlacementRecover').fire('click');
    check(modal.reasonLabel && modal.reasonMaxLength === 2000, 'Recovery uses shared reason confirmation');
    await modal.onConfirm('Actual correction reason'); modal.onClose();
    check(recovered.version === 1 && recovered.reason === 'Actual correction reason', 'Recovery sends selected version and reason');
  }
  const listeners = new Map(), document = { createElement: tag => new Element(tag, document), defaultView: { addEventListener: (name, fn) => listeners.set(name, fn), removeEventListener: name => listeners.delete(name) } };
  document.body = document.createElement('body'); const trackingRoot = document.createElement('section');
  const owner = { id: 'fixture-owner', status: 'approved', documents: [{ id: 'fixture-letter', document_type: 'cooperation', status: 'cancelled', version: 3 }] };
  const tracking = statusView.mountCoopDocumentStatus({ root: trackingRoot, request: owner, revisions: [{ document_type: 'cooperation', coop_document_id: 'fixture-letter', status: 'generated', action: 'generate', version: 2 }], content: async () => new Blob(['<html>Fixture historical bytes</html>']), isLive: () => true });
  check(trackingRoot.querySelectorAll('span').some(el => el.dataset.tone === 'danger' && el.textContent === 'ยกเลิกแล้ว'), 'Student sees explicit cancelled document badge');
  await trackingRoot.querySelectorAll('button').find(el => el.textContent === 'ดูฉบับนี้').fire('click');
  check(trackingRoot.querySelectorAll('p').some(el => el.textContent.includes('ประวัติ ไม่ใช่ฉบับปัจจุบัน')), 'Historical preview is identified after loading');
  await trackingRoot.querySelectorAll('button').find(el => el.textContent === 'ปิดตัวอย่าง').fire('click');
  check(revokedUrls.includes(createdUrls[0]), 'Closing Student preview releases its blob URL');
  await trackingRoot.querySelectorAll('button').find(el => el.textContent === 'ดาวน์โหลดฉบับนี้').fire('click');
  check(document.clicked[0].download.startsWith('historical-'), 'Student historical download remains explicitly named');
  tracking.dispose();
  check(createdUrls.every(value => revokedUrls.includes(value)) && listeners.size === 0 && trackingRoot.children.length === 0, 'Tracking dispose releases download blobs and session/page listeners');
  const nodes = new Map(), calendarQueries = [], calendarContainer = document.createElement('section');
  const staffPanel = document.createElement('section'), documentListeners = new Map();
  const calendarIds = new Map([['activities', staffPanel], ['activityCalendar', calendarContainer]]);
  staffPanel.id = 'activities'; calendarContainer.id = 'activityCalendar'; staffPanel.append(calendarContainer);
  let formResets = 0, modalDisposals = 0;
  // Extend the document only for Calendar mount/lifecycle; keep earlier Student checks unchanged.
  Object.assign(document, {
    getElementById(id) { assert.ok(calendarIds.has(id), `Calendar fixture must define ${id}`); return calendarIds.get(id); },
    addEventListener(type, listener) { if (!documentListeners.has(type)) documentListeners.set(type, new Set()); documentListeners.get(type).add(listener); },
    removeEventListener(type, listener) { const handlers = documentListeners.get(type); handlers?.delete(listener); if (handlers?.size === 0) documentListeners.delete(type); },
    dispatchEvent(event) { for (const listener of [...(documentListeners.get(event.type) || [])]) listener.call(document, event); return !event.defaultPrevented; },
  });
  calendarContainer.querySelector = selector => nodes.get(selector);
  calendarContainer.querySelectorAll = () => [...nodes.values()];
  Object.defineProperty(calendarContainer, 'innerHTML', { set(markup) {
    for (const [, tag, attrs] of markup.matchAll(/<(\w+)([^>]*)>/g)) {
      const id = /\bid="([^"]+)"/.exec(attrs)?.[1];
      if (id) { const element = document.createElement(tag); element.id = id; nodes.set('#' + id, element); calendarIds.set(id, element); }
    }
    for (const [, id] of fs.readFileSync(path.join(root, 'frontend/src/pages/coopActivities.js'), 'utf8').matchAll(/\bget\('([^']+)'\)/g)) assert.ok(calendarIds.has(id), `Calendar markup must define ${id}`);
    for (const id of ['activityView', 'activityCategory', 'activityStatus']) nodes.get('#' + id).value = id === 'activityView' ? 'month' : '';
    const formFields = new Map([...markup.matchAll(/name="([^"]+)"/g)].map(([,name]) => [name,document.createElement('input')]));
    for (const input of formFields.values()) { input.defaultValue = input.value; input.defaultChecked = input.checked = false; }
    nodes.get('#activityForm').elements = { namedItem(name) { assert.ok(formFields.has(name), `Calendar form must define ${name}`); return formFields.get(name); } };
    nodes.get('#activityForm').reset = () => { for (const input of formFields.values()) { input.value = input.defaultValue; input.checked = input.defaultChecked; } formResets++; };
    nodes.set('.activity-paging', document.createElement('div'));
  } });
  const calendarModal = { panel: document.createElement('section'), message: document.createElement('p'), isOpen: false,
    dispose() { this.isOpen = false; this.busy = false; this.dirty = false; this.panel.replaceChildren(); modalDisposals++; } };
  // This legacy month-navigation fixture does not exercise the shared form modal.
  const draftView = viewModule('frontend/src/pages/coopActivityDrafts.js', { ...calendar, URL });
  const calendarUI = viewModule('frontend/src/pages/coopActivities.js', { ...calendar, ...draftView, crypto: { randomUUID }, renderAnnualSchedule() {},
    workspaceUi: () => ({ modal: () => calendarModal }) });
  // Module constants are lexical in the VM; provide labels as the real imported mapping.
  vm.runInContext("globalThis.statusLabels = { draft: 'ร่าง', published: 'เผยแพร่', canceled: 'ยกเลิก' }", calendarUI);
  const calendarWidget = calendarUI.mountCoopActivities({ document, container: calendarContainer, staff: true, storage: { getItem: () => 'fixture-session' }, confirm() {}, toast() {}, loading() {}, services: { getCurrentStaff: async () => ({ data: { is_active: true } }), getActivitySchedule: async () => ({ academic_year:null,years:[],groups:[],activities:[] }), listActivities: async query => { calendarQueries.push(query); return { activities: [], total: 0 }; } } });
  await calendarWidget.ready;
  check(document.getElementById('activities') === staffPanel && document.getElementById('activityMonth') === nodes.get('#activityMonth') && nodes.get('#activityRetry').hidden && nodes.get('#activityMessage').textContent === 'พบ 0 กิจกรรม', 'Calendar mount completes and document resolves the real Staff host and control instances');
  check(staffPanel.staffCanLeave === calendarWidget.canLeave && staffPanel.staffCanLeave(), 'Staff Calendar installs its navigation guard without bypassing the Staff mount');
  check(documentListeners.get('staff:viewchange')?.size === 1 && listeners.has('storage') && listeners.has('beforeunload'), 'Calendar registers document and window lifecycle listeners');
  nodes.get('#activityView').value='month'; await nodes.get('#activityView').fire('change');
  check(calendarQueries.length === 1 && nodes.get('#activityMonthTitle').textContent, 'Calendar renders month controls and loads its existing API once');
  const month = nodes.get('#activityMonth').value;
  await nodes.get('#activityMonthNext').fire('click');
  check(nodes.get('#activityMonth').value === calendar.shiftCalendarMonth(month, 1) && calendarQueries.at(-1).from === calendar.monthRange(calendar.shiftCalendarMonth(month, 1)).from, 'Next month refreshes the exact Bangkok query interval');
  await nodes.get('#activityMonthPrev').fire('click'); check(nodes.get('#activityMonth').value === month, 'Previous month restores original month');
  const priorQueries = calendarQueries.length; nodes.get('#activityMonth').value = ''; await nodes.get('#activityMonth').fire('change');
  check(calendarQueries.length === priorQueries && !nodes.get('#activityToday').disabled, 'Invalid month shows error and restores controls');
  nodes.get('#activityMonth').value = month; await nodes.get('#activityMonth').fire('change'); check(calendarQueries.length === priorQueries + 1, 'Correcting an invalid month permits retry');
  nodes.get('#activityView').value = 'list'; await nodes.get('#activityView').fire('change');
  check(nodes.get('#activityMonthNavigation').hidden && calendarQueries.at(-1).limit === 20, 'List view hides month navigation and preserves server pagination');
  const beforeViewChange = calendarQueries.length;
  document.dispatchEvent({ type: 'staff:viewchange', detail: { view: 'documents' } }); await new Promise(setImmediate);
  check(calendarQueries.length === beforeViewChange, 'Another Staff view does not refresh the Calendar');
  calendarModal.isOpen = true;
  document.dispatchEvent({ type: 'staff:viewchange', detail: { view: 'activities' } }); await new Promise(setImmediate);
  check(!staffPanel.staffCanLeave() && calendarQueries.length === beforeViewChange, 'Open Calendar modal blocks navigation and view-change refresh');
  calendarModal.isOpen = false;
  document.dispatchEvent({ type: 'staff:viewchange', detail: { view: 'activities' } }); await new Promise(setImmediate);
  check(calendarQueries.length === beforeViewChange + 1 && staffPanel.staffCanLeave() && nodes.get('#activityRetry').hidden && nodes.get('#activityMessage').textContent === 'ยังไม่มีกิจกรรมตรงกับตัวกรอง', 'Returning to Staff activities completes refresh through the registered handler');
  const titleField = nodes.get('#activityForm').elements.namedItem('title'), allDayField = nodes.get('#activityForm').elements.namedItem('is_all_day');
  titleField.value = 'Unsaved fixture title'; allDayField.checked = true;
  calendarWidget.dispose();
  check(modalDisposals === 1 && formResets === 1 && titleField.value === titleField.defaultValue && allDayField.checked === allDayField.defaultChecked, 'Calendar disposal disposes its modal and resets form fields');
  check(documentListeners.size === 0 && listeners.size === 0, 'Calendar disposal removes document and window listeners');
  check(!Object.hasOwn(staffPanel, 'staffCanLeave') && !Object.hasOwn(calendarContainer, 'activityController') && calendarContainer.children.length === 0, 'Calendar disposal removes its navigation guard, controller and contents');
  const afterDispose = calendarQueries.length;
  document.dispatchEvent({ type: 'staff:viewchange', detail: { view: 'activities' } }); await new Promise(setImmediate);
  check(calendarQueries.length === afterDispose, 'Disposed Calendar cannot refresh from Staff view-change events');
}
async function studentCalendarQA() {
  // Separate DOM adapter for the Student shell; existing F03/Staff Calendar fixtures stay intact.
  class Element {
    constructor(tag, ownerDocument) { Object.assign(this, { tagName: tag, ownerDocument, children: [], dataset: {}, attributes: {}, listeners: {}, hidden: false, className: '', isConnected: true }); this.classList = { add: value => { this.className += ' ' + value; } }; }
    set textContent(value) { this.text = value; this.children = []; }
    get textContent() { return String(this.text || '') + this.children.map(child => child.textContent).join(' '); }
    append(...children) { this.children.push(...children); }
    replaceChildren(...children) { this.text = ''; this.children = children; }
    setAttribute(name, value) { this.attributes[name] = value; }
    removeAttribute(name) { delete this.attributes[name]; }
    addEventListener(name, handler) { this.listeners[name] = handler; }
    focus() { this.ownerDocument.activeElement = this; }
    scrollIntoView() {}
    querySelectorAll(selector) { return this.children.flatMap(child => [...(selector.split(',').some(part => part.trim().startsWith('.') ? child.className.split(' ').includes(part.trim().slice(1)) : child.tagName === part.trim()) ? [child] : []), ...child.querySelectorAll(selector)]); }
    querySelector(selector) { const [parent, child] = selector.split(' '); return child ? this.querySelector(parent)?.querySelector(child) : this.querySelectorAll(parent)[0]; }
    async fire(name, event = {}) { await this.listeners[name]?.({ preventDefault() {}, ...event }); }
  }
  const listeners = new Map();
  const document = { createElement: tag => new Element(tag, document), createTextNode: text => { const el = new Element('#text', document); el.textContent = text; return el; }, defaultView: { addEventListener: (name, handler) => listeners.set(name, handler), removeEventListener: name => listeners.delete(name) } };
  const activityView = viewModule('frontend/src/pages/coopActivityView.js', { URL });
  const annual = viewModule('frontend/src/pages/coopAnnualSchedule.js', { ...activityView, statusLabels: vm.runInContext('statusLabels', activityView) });
  const root = new Element('div', document), groups = ['A','B','C'].map((name, index) => ({ id: randomUUID(), display_name: name, display_order: index, header_tone: index ? 'blue' : 'yellow' }));
  let year = 2711, live = true, missing = false, networkFailure = false, wrongYear = false, unauthorized = false, authFailures = 0;
  const queries = [], rows = [{ id: randomUUID(), title: 'Student published event', academic_year: year, category: 'training', starts_at: '2026-12-20T00:00:00+07:00', ends_at: '2026-12-21T00:00:00+07:00', is_all_day: true, status: 'published', description: '**Readable** [[red]]Important[[/red]]', meeting_url: 'https://example.test/meeting', groups: [groups[0]], schedule_presentation: { row_order: 1, column_ids: [groups[0].id, groups[2].id], text_format: 'marks' } },
    { id: randomUUID(), title: 'Student canceled event', academic_year: year, category: 'training', starts_at: '2026-12-21T09:00:00+07:00', ends_at: '2026-12-21T10:00:00+07:00', status: 'canceled', description: 'Cancellation retained', groups: [groups[1]], schedule_presentation: { row_order: 1 } }];
  let activities = rows;
  const widget = annual.mountStudentAnnualCalendar({ root, isLive: () => live,
    loadPeriod: async () => { if (unauthorized) throw Object.assign(Error('Expired session'), { status: 401 }); return missing ? undefined : { academic_year: year }; },
    load: async query => { queries.push(clone(query)); if (networkFailure) throw Error('Fixture network failure'); return { academic_year: wrongYear ? year - 1 : year, years: [year + 5, year - 1], groups, activities }; },
    onUnauthorized: () => { authFailures++; },
  });
  await widget.ready;
  check(queries.length === 1 && Object.keys(queries[0]).join() === 'academic_year' && queries[0].academic_year === year, 'Student autoload uses configured academic period rather than latest available year or calendar dates');
  check(root.querySelectorAll('select,input,form').length === 0 && !root.textContent.includes('ค้นหา'), 'Student Calendar creates no year/search/type/status/view filters');
  check(root.textContent.includes(`ประจำปีการศึกษา ${year}`) && root.textContent.includes('2 กิจกรรม') && root.textContent.includes('Asia/Bangkok'), 'Student schedule has dynamic heading, count and Thailand timezone');
  check(root.querySelectorAll('th').some(cell => cell.dataset.headerTone === 'yellow') && root.querySelectorAll('th').some(cell => cell.dataset.headerTone === 'blue') && root.querySelectorAll('strong').some(el => el.textContent === 'Readable'), 'Actual shared renderer preserves dynamic group tones and rich text');
  check(root.querySelector('tbody').children.length === 1 && root.querySelectorAll('a').some(link => link.textContent === 'ร่วมกิจกรรมเดียวกัน') && root.textContent.includes('ยกเลิก'), 'Shared rows, noncontiguous columns and cancellation remain visible');
  check(root.textContent.includes('20 ธันวาคม 2569') && !root.textContent.includes('20 ธันวาคม 2569 – 21 ธันวาคม 2569'), 'Student all-day schedule retains inclusive Thailand end date');
  const detailButton = root.querySelectorAll('button').find(el => el.textContent === rows[0].title); document.activeElement = detailButton; await detailButton.fire('click');
  const details = root.querySelector('.student-calendar-detail');
  check(!details.hidden && details.querySelectorAll('a').some(link => link.href === rows[0].meeting_url) && !details.textContent.includes('แก้ไขกิจกรรม'), 'Student activity details preserve meeting access without management actions');
  await details.fire('keydown', { key: 'Escape' });
  check(details.hidden && document.activeElement === detailButton, 'Closing Student details restores keyboard focus');
  activities = [{ ...rows[0], schedule_presentation: { column_ids: [groups[0].id, groups[1].id] } }]; await widget.refresh();
  check(root.querySelectorAll('td').some(cell => cell.colSpan === 2), 'Student shell retains contiguous column spans from the shared annual renderer');
  activities = []; year++; await widget.refresh();
  check(queries.at(-1).academic_year === year && root.textContent.includes(`ประจำปีการศึกษา ${year}`) && root.textContent.includes('ยังไม่มีกำหนดการ') && root.textContent.includes('ยังไม่มีกิจกรรมที่เผยแพร่สำหรับปีการศึกษานี้'), 'Reentry reloads configured year and shows current-year empty state without historical fallback');
  const beforeMissing = queries.length; missing = true; await widget.refresh();
  check(queries.length === beforeMissing && root.textContent.includes('ยังไม่ได้กำหนดปีการศึกษา') && !root.querySelectorAll('button')[0].hidden, 'Missing configured year blocks schedule requests and offers retry');
  missing = false; networkFailure = true; await widget.refresh();
  check(root.textContent.includes('Fixture network failure') && !root.querySelectorAll('button')[0].hidden && !root.querySelectorAll('button')[0].disabled, 'Student network failure restores enabled Retry');
  networkFailure = false; await root.querySelectorAll('button')[0].fire('click');
  check(root.textContent.includes('0 กิจกรรม') && root.querySelectorAll('button')[0].hidden, 'Student Retry reloads successfully without filters');
  wrongYear = true; await widget.refresh();
  check(!root.querySelector('table') && root.textContent.includes('ปีการศึกษาของกำหนดการไม่ตรง'), 'Student refuses an unrelated response year instead of displaying history'); wrongYear = false;
  activities = [{ ...rows[0], academic_year: year - 1 }]; await widget.refresh();
  check(!root.querySelector('table'), 'Student refuses activities from a different academic year'); activities = [];
  unauthorized = true; await widget.refresh();
  check(authFailures === 1 && root.children.length === 0 && !root.activityController && listeners.size === 0, 'Unauthorized Student clears content/controller/listener and invokes existing session handler');
  let finishPeriod, lateScheduleCalls = 0;
  const late = annual.mountStudentAnnualCalendar({ root, isLive: () => live, loadPeriod: () => new Promise(resolve => { finishPeriod = resolve; }), load: async () => { lateScheduleCalls++; } });
  live = false; finishPeriod({ academic_year: year }); await late.ready;
  check(lateScheduleCalls === 0 && root.children.length === 0 && !root.activityController && listeners.size === 0, 'Session change during academic-period loading discards response and cleans up');
}

async function activityManagementQA() {
  const view = viewModule('frontend/src/pages/coopActivityView.js');
  const drafts = viewModule('frontend/src/pages/coopActivityDrafts.js', { ...view, URL });
  const year = 2777, group = { id:randomUUID(),academic_year:year }, key = randomUUID();
  const values = { academic_year:year,title:'Batch draft',category:'other',is_all_day:true,starts_at:'2026-12-31',ends_at:'2027-01-02',group_ids:[group.id],description:'**Safe**',schedule_presentation:{row_order:15,tone:'exam',text_format:'marks'},show_on_index:true,status:'published' };
  const valid = drafts.activityDraftPayload(values,key,[group]);
  check(!valid.errors.length && valid.payload.status === 'draft' && valid.payload.show_on_index === false && valid.payload.creation_key === key, 'Batch preparation always creates private drafts using the supplied fresh creation key');
  check(valid.payload.starts_at === '2026-12-31T00:00+07:00' && valid.payload.ends_at === '2027-01-03T00:00+07:00', 'Batch all-day inclusive end converts to the next Bangkok midnight across calendar years');
  for (const change of [{title:''},{starts_at:'2026-02-30'},{ends_at:'2026-01-01'},{category:'unsupported'},{group_ids:[randomUUID()]},{schedule_presentation:{column_ids:[randomUUID()]}},{schedule_presentation:{row_order:-1}},{meeting_url:'javascript:bad'}]) check(drafts.activityDraftPayload({...values,...change},key,[group]).errors.length > 0, 'Each invalid batch row is rejected before any create request');
  const source = { ...valid.payload,id:randomUUID(),groups:[group],version:12,status:'canceled',published_at:'2026-12-01T00:00Z',show_on_index:true,history:[{private:true}],internal_notes:'Private',created_by:randomUUID() };
  const before = JSON.stringify(source), copy = drafts.duplicateActivityDraft(source);
  check(['id','creation_key','version','history','published_at','status','created_by'].every(field=>!Object.hasOwn(copy,field)) && copy.show_on_index === false, 'Duplicate drops identity, creation key, status, publication and history');
  check(copy.ends_at === '2027-01-02' && copy.group_ids[0] === group.id && copy.schedule_presentation.row_order === 15, 'Duplicate preserves dates, targets and presentation as an unsaved editable draft');
  copy.schedule_presentation.row_order = 2;
  check(source.schedule_presentation.row_order === 15, 'Editing a duplicate does not mutate the original presentation');
  const preview = drafts.activityPreviewActivity(source);
  check(!Object.hasOwn(preview,'internal_notes') && !Object.hasOwn(preview,'created_by') && !Object.hasOwn(preview,'creation_key') && JSON.stringify(source) === before, 'Annual preview projection excludes private metadata without changing the source');
  const rows = ['A','B','C'].map(title=>({payload:{...valid.payload,title,creation_key:randomUUID()}})), calls = []; let failB = true;
  const create = async body => { calls.push(clone(body)); if (body.title==='B' && failB) throw Error('Temporary failure'); return {activity:{id:randomUUID()}}; };
  const first = await drafts.submitActivityDraftRows(rows,create,()=>true);
  check(first.saved===2 && first.failed===1 && rows[1].status==='failed' && rows[0].status==='saved', 'Independent batch reports partial success instead of claiming atomic/all-success behavior');
  failB = false; const retry = await drafts.submitActivityDraftRows(rows,create,()=>true);
  check(retry.saved===3 && calls.length===4 && JSON.stringify(calls[1])===JSON.stringify(calls[3]), 'Retry submits only the failed row using identical payload and idempotency key');
  const count = calls.length; await assert.rejects(()=>drafts.submitActivityDraftRows([{},rows[0]],create,()=>true),/ตรวจสอบ/); assertions++;
  check(calls.length===count, 'Invalid rows block the whole submission before creating any rows');
  const stopped = [{payload:valid.payload}]; await drafts.submitActivityDraftRows(stopped,create,()=>false);
  check(calls.length===count && stopped[0].status === undefined, 'Session change stops batch writes before the next request');
  const authRows = [{payload:valid.payload},{payload:valid.payload}]; let authCalls = 0;
  await rejected(()=>drafts.submitActivityDraftRows(authRows,async()=>{authCalls++;throw Object.assign(Error('Unauthorized'),{status:401});},()=>true),401);
  check(authCalls===1 && authRows[0].status==='failed' && authRows[1].status===undefined, 'Authentication failure stops remaining batch requests');
  const markup = drafts.activityEditorMarkup();
  check(['ข้อมูลกิจกรรม','กลุ่มนักศึกษา','รายละเอียดกิจกรรม','ตั้งค่าขั้นสูง','การเผยแพร่'].every(label=>markup.includes(label)) && !/<details[^>]*\bopen\b/.test(markup), 'Editor sections preserve advanced controls collapsed by default');
  check(markup.includes('activityFormPreview') && markup.includes('activityDescriptionPreview') && markup.includes('activityClearGroups'), 'Editor exposes preview, live rich text and clear-group controls');
  const authSource = fs.readFileSync(path.join(root,'backend/src/middlewares/auth.middleware.js'),'utf8');
  const factory = vm.runInNewContext('('+authSource.slice(authSource.indexOf('function createRequireDepartmentStaff'),authSource.indexOf('const requireDepartmentStaff')).trim()+')', { DEPARTMENT_STAFF_ACTOR_TYPE:'department_staff',DEPARTMENT_STAFF_ROLE:'department_staff',DepartmentStaff:{} });
  const staffId = randomUUID(); let active = true, query;
  const guard = factory({ StaffModel:{findOne:async options=>{query=options;return active?{id:staffId}:null;}} });
  const response = () => ({statusCode:200,status(code){this.statusCode=code;return this;},json(data){this.data=data;return this;}});
  const req = {user:{id:staffId,staff_id:staffId,actor_type:'department_staff',role:'department_staff'}}; let next = 0;
  await guard(req,response(),()=>{next++;});
  check(next===1 && req.departmentStaff.id===staffId && query.where.is_active===true, 'Actual Staff authorization resolves the live authenticated Staff account');
  for (const role of ['student','super_admin']) { const res=response(); await guard({user:{...req.user,actor_type:role,role}},res,()=>{next++;}); check(res.statusCode===403 && next===1, `${role} cannot impersonate Staff; Admin management stays blocked pending typed actor migration`); }
  active = false; const disabled = response(); await guard(req,disabled,()=>{next++;});
  check(disabled.statusCode===403 && next===1, 'Disabled Staff is rejected before activity writes');
  const authenticateFactory = vm.runInNewContext('('+authSource.slice(authSource.indexOf('function createAuthenticateToken'),authSource.indexOf('const authenticateToken')).trim()+')', { Student:{},Teacher:{},DepartmentStaff:{},SuperAdmin:{} });
  const anonymous = response(); await authenticateFactory()({headers:{}},anonymous,()=>{next++;});
  check(anonymous.statusCode===401 && next===1, 'Unauthenticated activity requests are rejected by the actual shared authentication middleware');
  const dataset = JSON.parse(fs.readFileSync(path.join(root,'docs/reference/f06-calendar-2569.json'),'utf8'));
  check(dataset.activities.length===19 && new Set(dataset.activities.map(row=>row.source_row)).size===18 && dataset.activities.filter(row=>row.source_row===15).length===2, 'Reference dataset preserves 19 activities, 18 source rows and shared row 15');
  check(dataset.activities.every(row=>row.status==='draft' && row.show_on_index===false && row.is_all_day && !row.location && !row.meeting_url) && !dataset.ready_for_import && !dataset.image_verified, 'Reference dataset stays private, unimported and explicitly unverified against the unavailable image');
}

(async () => {
  await documentsQA(); await periodAndCalendarQA(); await cancellationQA(); await calendarQA(); await ownershipAndQueueQA(); await frontendQA(); await studentCalendarQA(); await activityManagementQA();
  console.log(JSON.stringify({ result: 'PASS', assertions, database: 'NOT ACCESSED', postgresConcurrency: 'NOT VERIFIED', browser: 'NOT VERIFIED' }));
})().catch(error => { console.error(error.stack); process.exitCode = 1; });
