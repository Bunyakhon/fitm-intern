const crypto = require('node:crypto');
const { Op, fn, col, where: sqlWhere } = require('sequelize');
const { uuid, object, page, WorkflowError } = require('../validators/roleWorkflow.validator');
const { TEMPLATE_VERSION, TITLES, SUPPLEMENT_FIELDS, effectiveSnapshot, letterDefaults, renderDevelopmentLetter } = require('./coopDocumentTemplate');
const { responseValues, placementEligibility } = require('./companyResponseRules');
const { reviewReadOptions, normalizeReview } = require('./coopRequestReview.compat');
const { documentApprovalCompatibility } = require('./coopApprovalSnapshot.compat');
const documentRead = require('./coopDocumentRead.service');
const ELIGIBLE = ['approved', 'document_issued', 'in_progress'];
const STUDENT_FIELDS = ['id', 'student_id', 'first_name', 'last_name', 'major', 'email', 'advisor_teacher_id', 'coop_advisor_teacher_id'];
const DOC_FIELDS = ['id', 'coop_request_id', 'document_type', 'status', 'version', 'document_number', 'metadata', 'snapshot', 'template_version', 'content_sha256', 'generated_at', 'created_by', 'updated_by', 'createdAt', 'updatedAt'];
const EDITABLE = ['document_number', 'issue_date', 'recipient_name', 'recipient_position', 'subject', 'body', 'signatory_name', 'signatory_position', 'notes', 'manual_fields'];
function fail(status, message, extra = {}) { throw Object.assign(new WorkflowError(message, status), extra); }
function type(value) { if (!Object.hasOwn(TITLES, value)) fail(400, 'ประเภทเอกสารไม่ถูกต้อง'); return value; }
function date(value) { return typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) && Number.isFinite(Date.parse(value)) && new Date(value).toISOString().slice(0, 10) === value; }
function metadata(body, updating = false, preview = false) {
  object(body, updating || preview ? ['version', ...EDITABLE] : EDITABLE, { empty: !updating });
  if (updating && (!Number.isInteger(body.version) || body.version < 1)) fail(400, 'กรุณาระบุ version ของเอกสาร');
  if (preview && body.version !== undefined && (!Number.isInteger(body.version) || body.version < 1)) fail(400, 'ฉบับเอกสารไม่ถูกต้อง');
  const result = {};
  for (const field of EDITABLE) if (Object.hasOwn(body, field)) {
    const value = body[field];
    if (field === 'manual_fields') {
      object(value, Object.keys(SUPPLEMENT_FIELDS), { empty: true }); result.manual_fields = {};
      for (const [key, supplied] of Object.entries(value)) {
        if (supplied !== null && typeof supplied !== 'string') fail(400, 'ข้อมูลเพิ่มเติมไม่ถูกต้อง');
        const text = supplied?.trim() || null, max = key === 'request.company_address' ? 2000 : 255;
        if (text && (text.length > max || /[\u0000-\u001f\u007f]/.test(text.replace(/[\n\r\t]/g, '')))) fail(400, 'ข้อมูลเพิ่มเติมยาวเกินกำหนดหรือมีอักขระที่ไม่รองรับ');
        if (key.startsWith('request.work_') && text && !date(text)) fail(400, 'วันที่ฝึกไม่ถูกต้อง');
        result.manual_fields[key] = text;
      }
    }
    else if (field === 'issue_date') { if (!(preview && !value) && !date(value)) fail(400, 'วันที่หนังสือไม่ถูกต้อง'); result[field] = value || null; }
    else {
      if (value !== null && typeof value !== 'string') fail(400, `ข้อมูล ${field} ไม่ถูกต้อง`);
      const text = value?.trim() || null, max = field === 'body' ? 8000 : field === 'notes' ? 2000 : field === 'document_number' ? 80 : 255;
      if (text && (text.length > max || /[\u0000-\u001f\u007f]/.test(text.replace(/[\n\r\t]/g, '')))) fail(400, `ข้อมูล ${field} ยาวเกินกำหนดหรือมีอักขระที่ไม่รองรับ`);
      result[field] = text;
    }
  }
  return result;
}
function missing(snapshot) {
  const result = [];
  for (const field of ['first_name', 'last_name', 'student_id', 'major']) if (!snapshot.student?.[field]?.trim()) result.push(`student.${field}`);
  for (const field of ['company_name', 'company_address', 'company_province', 'letter_recipient_name']) if (!snapshot.request?.[field]?.trim()) result.push(`request.${field}`);
  for (const field of ['work_start_date', 'work_end_date']) if (!date(snapshot.request?.[field])) result.push(`request.${field}`);
  if (snapshot.request?.work_end_date < snapshot.request?.work_start_date) result.push('request.work_period');
  if (!snapshot.approval?.class?.teacher_id) result.push('approval.class');
  if (!snapshot.approval?.head?.teacher_id) result.push('approval.head');
  return result;
}
function requireComplete(snapshot) {
  const fields = missing(snapshot);
  if (fields.length) fail(400, 'ไม่สามารถสร้างเอกสารได้ เนื่องจากข้อมูลยังไม่ครบ', { code: 'DOCUMENT_MISSING_DATA', missing_fields: fields });
}
function requireApprovals(snapshot) {
  const fields = missing(snapshot).filter(field => field.startsWith('approval.'));
  if (fields.length) fail(409, 'ยังไม่มีหลักฐานอนุมัติครบ ไม่สามารถสร้างหนังสือแทนการอนุมัติได้', { code: 'DOCUMENT_MISSING_DATA', missing_fields: fields });
}
const publicDocument = row => Object.fromEntries(DOC_FIELDS.map(key => [key, row.get ? row.get(key) : row[key]]));
function createStaffDocumentsService(m, { render = renderDevelopmentLetter, adminClaims = null } = {}) {
  async function responseSchemaReady(transaction) {
    const [[schema]] = await m.sequelize.query("SELECT to_regclass('company_responses') IS NOT NULL AND to_regclass('company_response_history') IS NOT NULL AS ready", { transaction });
    return schema.ready === true;
  }
  const schemaBlocker = { available: false, code: 'COMPANY_RESPONSE_SCHEMA_REQUIRED', message: 'ระบบยังไม่พร้อมบันทึกผลตอบกลับ ต้องตรวจสอบและติดตั้ง migration 017 โดยผู้ดูแลก่อน' };
  async function requireResponseSchema(transaction) { if (!await responseSchemaReady(transaction)) fail(409, schemaBlocker.message, { code: schemaBlocker.code }); }
  async function actor(id, transaction, readOnly = false) {
    if (adminClaims) {
      if (!readOnly) fail(409, 'การเขียนเอกสารต้องรองรับผู้บันทึก Super Admin ใน Schema ก่อน ไม่บันทึกแทน Staff');
      return require('./superAdminWorkspaceAccess').authorizeAdminWorkspace(m, adminClaims, { transaction });
    }
    uuid(id, 'staff id');
    const record = await m.DepartmentStaff.findOne({ where: { id, is_active: true }, attributes: ['id'], transaction, ...(transaction && !readOnly ? { lock: transaction.LOCK.SHARE } : {}) });
    if (!record) fail(403, 'Department staff authorization is required');
  }
  async function lockedRequest(id, transaction, write = true) {
    uuid(id, 'request id');
    const reference = await m.CoopRequest.findByPk(id, { attributes: ['student_id'], transaction });
    if (!reference) fail(404, 'ไม่พบคำร้อง');
    const locks = write ? { lock: transaction.LOCK.UPDATE } : {};
    const student = await m.Student.findByPk(reference.student_id, { attributes: STUDENT_FIELDS, transaction, ...locks });
    const request = await m.CoopRequest.findByPk(id, { transaction, ...locks });
    if (!student || !request) fail(404, 'ไม่พบคำร้อง');
    if (!ELIGIBLE.includes(request.status)) fail(409, 'จัดการเอกสารได้เฉพาะคำร้องที่ผ่านการอนุมัติแล้ว', { code: 'REQUEST_NOT_APPROVED' });
    return { student, request };
  }
  async function reviews(id, transaction) {
    const rows = await m.CoopRequestReview.findAll({ where: { coop_request_id: id }, ...reviewReadOptions(m), order: [['created_at', 'ASC'], ['id', 'ASC']], transaction });
    return rows.map(normalizeReview);
  }
  function snapshot(request, student, history) {
    const approval = (role, from, to) => {
      const row = history.find(review => review.actor_role === role && review.decision === 'approve' && review.from_status === from && review.to_status === to);
      return row ? { teacher_id: row.teacher_id, name: row.teacher ? `${row.teacher.academic_title || ''}${row.teacher.first_name} ${row.teacher.last_name}`.trim() : null, approved_at: row.createdAt } : null;
    };
    return {
      student: Object.fromEntries(STUDENT_FIELDS.filter(key => key !== 'email').map(key => [key, student[key]])),
      request: Object.fromEntries(['id', 'student_id', 'company_id', 'job_posting_id', 'company_name', 'company_address', 'company_province', 'letter_recipient_name', 'letter_recipient_position_department', 'work_start_date', 'work_end_date'].map(key => [key, request[key]])),
      approval: { class: approval('teacher', 'advisor_review', 'department_head_review'), head: approval('department_head', 'department_head_review', 'approved') },
    };
  }
  async function list(staffId, query = {}) {
    await actor(staffId, undefined, true);
    const hasResponseSchema = await responseSchemaReady();
    object(query, ['status', 'search', 'document_status', 'document_type', 'academic_year', 'program', 'offset', 'limit'], { empty: true });
    const filters = documentRead.trackingFilters(m, query);
    const { limit, offset } = page(query);
    if (query.status && !ELIGIBLE.includes(query.status)) fail(400, 'สถานะคำร้องไม่ถูกต้อง');
    if (query.search !== undefined && (typeof query.search !== 'string' || query.search.length > 100)) fail(400, 'คำค้นยาวเกินกำหนด');
    const where = { status: query.status || { [Op.in]: ELIGIBLE } };
    if (query.search?.trim()) {
      const pattern = `%${query.search.trim().replace(/[\\%_]/g, '\\$&')}%`;
      where[Op.or] = ['company_name', '$student.student_id$', '$student.first_name$', '$student.last_name$'].map(key => ({ [key]: { [Op.iLike]: pattern } }));
      where[Op.or].push(sqlWhere(fn('concat', col('student.first_name'), ' ', col('student.last_name')), { [Op.iLike]: pattern }));
    }
    if (filters.predicate) where[Op.and] = [filters.predicate];
    return m.CoopRequest.findAll({ where, attributes: ['id', 'company_name', 'status', 'submitted_at', 'updatedAt'],
      include: [{ model: m.Student, as: 'student', attributes: STUDENT_FIELDS.filter(key => key !== 'email'), required: true, ...(filters.studentWhere ? { where: filters.studentWhere } : {}) }, filters.period, documentRead.documentInclude(m), ...(hasResponseSchema ? [{ model: m.CompanyResponse, as: 'companyResponse', attributes: ['status', 'responded_at', 'version', 'updatedAt'] }] : [])],
      order: [['submitted_at', 'DESC'], ['id', 'ASC']], limit, offset, subQuery: false });
  }
  async function detail(staffId, id) {
    uuid(id, 'request id'); await actor(staffId, undefined, true);
    const request = await m.CoopRequest.findByPk(id, { include: [{ model: m.Student, as: 'student', attributes: STUDENT_FIELDS }, { model: m.CoopRequestDeliveryMethod, as: 'deliveryMethods', attributes: ['method'] }, { model: m.JobPosting, as: 'jobPosting', attributes: ['id', 'title', 'description'] }] });
    if (!request) fail(404, 'ไม่พบคำร้อง');
    const history = await reviews(id);
    const documents = await m.CoopDocument.findAll({ where: { coop_request_id: id }, attributes: DOC_FIELDS, order: [['document_type', 'ASC']] });
    const revisions = await m.CoopDocumentRevision.findAll({ where: { coop_document_id: { [Op.in]: documents.map(doc => doc.id) } }, attributes: ['id', 'coop_document_id', 'version', 'action', 'status', 'department_staff_id', 'document_number', 'content_sha256', 'createdAt'], include: [{ model: m.DepartmentStaff, as: 'staff', attributes: ['id', 'first_name', 'last_name'] }], order: [['created_at', 'ASC'], ['version', 'ASC']] });
    const savedCooperation = documents.find(doc => doc.document_type === 'cooperation');
    const hasResponseSchema = await responseSchemaReady();
    const company = hasResponseSchema ? await responseRead(id) : { response: null, history: [] };
    const placement = hasResponseSchema ? placementEligibility(request, savedCooperation, company.response) : { ...schemaBlocker };
    const currentSnapshot = snapshot(request, request.student, history);
    const cooperationSnapshot = savedCooperation?.snapshot || currentSnapshot;
    const fields = missing(effectiveSnapshot(cooperationSnapshot, savedCooperation?.metadata));
    const savedPlacement = documents.find(doc => doc.document_type === 'placement');
    const placementSnapshot = savedPlacement?.snapshot || cooperationSnapshot;
    const approvalFields = [...new Set([...missing(placementSnapshot), ...missing(currentSnapshot)])].filter(field => field.startsWith('approval.'));
    if (placement.available && approvalFields.length) Object.assign(placement, { available: false, code: 'DOCUMENT_MISSING_DATA', message: 'หลักฐานอนุมัติยังไม่ครบ', missing_fields: approvalFields });
    const editorDefaults = {}, editorMissing = {};
    for (const [documentType, base] of [['cooperation', cooperationSnapshot], ['placement', placementSnapshot]]) {
      const saved = documents.find(doc => doc.document_type === documentType);
      const supplements = saved?.metadata.manual_fields || (documentType === 'placement' ? savedCooperation?.metadata.manual_fields : {}) || {};
      editorDefaults[documentType] = { ...letterDefaults(documentType, effectiveSnapshot(base, { manual_fields: supplements })), manual_fields: supplements };
      editorMissing[documentType] = missing(base).filter(field => Object.hasOwn(SUPPLEMENT_FIELDS, field));
    }
    return { request, reviews: history, documents, revisions, editor_defaults: editorDefaults, editor_missing_fields: editorMissing,
      supplemental_labels: SUPPLEMENT_FIELDS, blocking_fields: missing(currentSnapshot).filter(field => field.startsWith('approval.')),
      document_approval_compatibility: documents.map(doc => ({ document_id: doc.id, document_type: doc.document_type, ...documentApprovalCompatibility(doc) })), missing_fields: fields, eligible: ELIGIBLE.includes(request.status), company_response: company.response, company_response_history: company.history, company_response_ready: hasResponseSchema, company_response_editable: hasResponseSchema && ELIGIBLE.includes(request.status) && savedCooperation?.status === 'generated' && !documents.some(doc => doc.document_type === 'placement'), placement, template: { version: TEMPLATE_VERSION, official: false, format: 'html', paper: 'A4' } };
  }
  const RESPONSE_FIELDS = ['id', 'coop_request_id', 'status', 'responded_at', 'note', 'version', 'department_staff_id', 'cooperation_document_id', 'cooperation_version', 'createdAt', 'updatedAt'];
  const staffInclude = [{ model: m.DepartmentStaff, as: 'staff', attributes: ['id', 'first_name', 'last_name'] }];
  async function responseRead(id) {
    const response = await m.CompanyResponse.findOne({ where: { coop_request_id: id }, attributes: RESPONSE_FIELDS, include: staffInclude });
    const history = response ? await m.CompanyResponseHistory.findAll({ where: { company_response_id: response.id }, attributes: ['id', 'company_response_id', 'status', 'responded_at', 'note', 'version', 'department_staff_id', 'cooperation_document_id', 'cooperation_version', 'action', 'correction_reason', 'createdAt'], include: staffInclude, order: [['version', 'ASC']] }) : [];
    return { response, history };
  }
  async function getCompanyResponse(staffId, id) {
    uuid(id, 'request id'); await actor(staffId);
    await requireResponseSchema();
    if (!await m.CoopRequest.findByPk(id, { attributes: ['id'] })) fail(404, 'ไม่พบคำร้อง');
    return responseRead(id);
  }
  async function recordCompanyResponse(staffId, id, body, correcting = false) {
    const values = responseValues(body, correcting);
    return m.sequelize.transaction(async transaction => {
      await actor(staffId, transaction);
      const { request, student } = await lockedRequest(id, transaction);
      await requireResponseSchema(transaction);
      // Student -> request serializes response changes and both document types.
      const cooperation = await m.CoopDocument.findOne({ where: { coop_request_id: id, document_type: 'cooperation' }, transaction, lock: transaction.LOCK.UPDATE });
      const prerequisite = placementEligibility(request, cooperation, { status: 'accepted' });
      if (!prerequisite.available) fail(409, prerequisite.message, { code: prerequisite.code });
      requireComplete(effectiveSnapshot(snapshot(request, student, await reviews(id, transaction)), cooperation.metadata));
      requireComplete(effectiveSnapshot(cooperation.snapshot, cooperation.metadata));
      let response = await m.CompanyResponse.findOne({ where: { coop_request_id: id }, transaction, lock: transaction.LOCK.UPDATE });
      if (!correcting && response) fail(409, 'มีผลตอบกลับแล้ว กรุณาใช้การแก้ไขพร้อมระบุเหตุผล', { code: 'COMPANY_RESPONSE_EXISTS' });
      if (correcting && !response) fail(404, 'ยังไม่มีผลตอบกลับให้แก้ไข', { code: 'COMPANY_RESPONSE_NOT_FOUND' });
      if (correcting && response.version !== body.version) fail(409, 'ผลตอบกลับเปลี่ยนแปลงแล้ว กรุณาโหลดข้อมูลล่าสุด', { code: 'COMPANY_RESPONSE_VERSION_CONFLICT' });
      if (await m.CoopDocument.findOne({ where: { coop_request_id: id, document_type: 'placement' }, transaction }))
        fail(409, 'มีหนังสือส่งตัวแล้ว จึงแก้ไขผลตอบกลับไม่ได้ ต้องดำเนินการยกเลิกเอกสารผ่านกระบวนการที่กำหนดก่อน', { code: 'COMPANY_RESPONSE_LOCKED_BY_PLACEMENT' });
      const { correction_reason, ...data } = values;
      if (correcting && response.status === data.status && new Date(response.responded_at).getTime() === data.responded_at.getTime() && response.note === data.note)
        fail(409, 'ข้อมูลผลตอบกลับเหมือนฉบับที่บันทึกแล้ว', { code: 'COMPANY_RESPONSE_UNCHANGED' });
      const saved = { ...data, department_staff_id: staffId, cooperation_document_id: cooperation.id, cooperation_version: cooperation.version, version: response ? response.version + 1 : 1 };
      if (response) await response.update(saved, { transaction });
      else response = await m.CompanyResponse.create({ coop_request_id: id, ...saved }, { transaction });
      await m.CompanyResponseHistory.create({ company_response_id: response.id, ...saved, action: correcting ? 'correct' : 'create', correction_reason: correction_reason || null }, { transaction });
      return Object.fromEntries(RESPONSE_FIELDS.map(key => [key, response[key]]));
    });
  }
  async function audit(document, staffId, action, transaction) {
    await m.CoopDocumentRevision.create({ coop_document_id: document.id, version: document.version, action, status: document.status, department_staff_id: staffId,
      document_number: document.document_number, metadata: document.metadata, snapshot: document.snapshot, template_version: document.template_version, rendered_html: document.rendered_html, content_sha256: document.content_sha256 }, { transaction });
  }
  async function documentContext(id, documentType, transaction, write = true) {
    const { request, student } = await lockedRequest(id, transaction, write);
    let cooperation, response;
    if (documentType === 'placement') {
      await requireResponseSchema(transaction);
      const locks = write ? { lock: transaction.LOCK.UPDATE } : {};
      cooperation = await m.CoopDocument.findOne({ where: { coop_request_id: id, document_type: 'cooperation' }, transaction, ...locks });
      response = await m.CompanyResponse.findOne({ where: { coop_request_id: id }, transaction, ...locks });
      const eligibility = placementEligibility(request, cooperation, response);
      if (!eligibility.available) fail(409, eligibility.message, { code: eligibility.code });
    }
    return { request, student, cooperation, response };
  }
  async function draftSnapshot(id, request, student, documentType, cooperation, response, transaction) {
    const current = snapshot(request, student, await reviews(id, transaction));
    requireApprovals(current);
    const saved = documentType === 'placement' ? JSON.parse(JSON.stringify(cooperation.snapshot)) : current;
    requireApprovals(saved);
    if (documentType === 'placement') {
      saved.company_response = { id: response.id, version: response.version, status: response.status, responded_at: response.responded_at, note: response.note, department_staff_id: response.department_staff_id };
      saved.cooperation_document = { id: cooperation.id, version: cooperation.version, content_sha256: cooperation.content_sha256 };
    }
    return saved;
  }
  function renderChecked(document) {
    const html = render(document);
    if (typeof html !== 'string' || !html.trim() || Buffer.byteLength(html) > 250000) fail(500, 'สร้างฉบับตัวอย่างไม่สำเร็จ');
    return html;
  }
  async function previewDraft(staffId, id, documentType, body) {
    type(documentType); const values = metadata(body, false, true);
    return m.sequelize.transaction({ isolationLevel: 'REPEATABLE READ', readOnly: true }, async transaction => {
      await actor(staffId, transaction, true);
      const { request, student, cooperation, response } = await documentContext(id, documentType, transaction, false);
      const doc = await m.CoopDocument.findOne({ where: { coop_request_id: id, document_type: documentType }, transaction });
      if ((doc && body.version !== doc.version) || (!doc && body.version !== undefined)) fail(409, 'เอกสารเปลี่ยนแล้ว กรุณาโหลดข้อมูลล่าสุด');
      const base = doc?.snapshot || await draftSnapshot(id, request, student, documentType, cooperation, response, transaction);
      requireApprovals(base);
      const { document_number, ...meta } = values;
      const preview = { id: doc?.id, document_type: documentType, document_number: document_number === undefined ? doc?.document_number : document_number,
        version: doc?.version || 1, template_version: TEMPLATE_VERSION, snapshot: base, preview: true,
        metadata: { ...letterDefaults(documentType, base), manual_fields: cooperation?.metadata.manual_fields || {}, ...(doc?.metadata || {}), ...meta, official: false } };
      return { html: renderChecked(preview), filename: `${documentType}-draft-preview.html` };
    });
  }
  async function mutate(staffId, id, documentType, action, body) {
    type(documentType);
    let values;
    if (action === 'generate') { object(body, ['version']); if (!Number.isInteger(body.version) || body.version < 1) fail(400, 'กรุณาระบุ version ของเอกสาร'); }
    else values = metadata(body, action === 'edit');
    return m.sequelize.transaction(async transaction => {
      await actor(staffId, transaction);
      const { request, student, cooperation, response } = await documentContext(id, documentType, transaction);
      let document = await m.CoopDocument.findOne({ where: { coop_request_id: id, document_type: documentType }, transaction, lock: transaction.LOCK.UPDATE });
      if (action === 'create') {
        if (document) fail(409, 'มีเอกสารชนิดนี้แล้ว กรุณาเปิดฉบับที่บันทึกไว้');
        const savedSnapshot = await draftSnapshot(id, request, student, documentType, cooperation, response, transaction);
        const { document_number = null, ...meta } = values;
        document = await m.CoopDocument.create({ coop_request_id: id, document_type: documentType, status: 'draft', version: 1,
          document_number, metadata: { issue_date: new Date().toISOString().slice(0, 10), ...letterDefaults(documentType, savedSnapshot),
            manual_fields: cooperation?.metadata.manual_fields || {}, ...meta, official: false }, snapshot: savedSnapshot, template_version: TEMPLATE_VERSION, created_by: staffId, updated_by: staffId }, { transaction });
      } else {
        if (!document) fail(404, 'ไม่พบเอกสาร');
        if (document.version !== body.version) fail(409, 'เอกสารมีการเปลี่ยนแปลงแล้ว กรุณาโหลดข้อมูลล่าสุด');
        if (action === 'edit') {
          const { document_number, ...meta } = values;
          const next = { ...document.metadata, ...meta, official: false };
          if (JSON.stringify(next) === JSON.stringify(document.metadata) && (document_number === undefined || document_number === document.document_number)) return publicDocument(document);
          await document.update({ ...(document_number !== undefined ? { document_number } : {}), metadata: next, template_version: TEMPLATE_VERSION, status: 'draft', rendered_html: null, content_sha256: null, generated_at: null, version: document.version + 1, updated_by: staffId }, { transaction });
        } else {
          requireComplete(effectiveSnapshot(document.snapshot, document.metadata));
          const text = { ...letterDefaults(documentType, document.snapshot), ...document.metadata };
          if (!text.subject?.trim() || !text.body?.trim()) fail(400, 'กรุณาระบุเรื่องและเนื้อหาหนังสือ');
          if (documentType === 'placement' && (document.snapshot.company_response?.id !== response.id || document.snapshot.company_response?.version !== response.version || document.snapshot.company_response?.status !== 'accepted'))
            fail(409, 'หลักฐานตอบรับในร่างหนังสือส่งตัวไม่ตรงกับข้อมูลที่บันทึก', { code: 'PLACEMENT_ACCEPTANCE_MISMATCH' });
          if (!date(document.metadata.issue_date)) fail(400, 'วันที่หนังสือไม่ถูกต้อง');
          const version = document.version + 1;
          const nextMetadata = { ...document.metadata, official: false };
          const rendered = renderChecked({ ...publicDocument(document), version, metadata: nextMetadata, template_version: TEMPLATE_VERSION });
          const wasGenerated = document.status === 'generated';
          await document.update({ version, metadata: nextMetadata, template_version: TEMPLATE_VERSION, status: 'generated', rendered_html: rendered, content_sha256: crypto.createHash('sha256').update(rendered).digest('hex'), generated_at: new Date(), updated_by: staffId }, { transaction });
          action = wasGenerated ? 'regenerate' : 'generate';
        }
      }
      await audit(document, staffId, action, transaction);
      return publicDocument(document);
    });
  }
  async function content(staffId, id, documentType, query = {}) {
    await actor(staffId, undefined, true);
    return documentRead.readDocumentContent(m, id, documentType, query);
  }
  return { list, detail, mutate, content, previewDraft, getCompanyResponse, recordCompanyResponse };
}
module.exports = { createStaffDocumentsService, ELIGIBLE, missing };
