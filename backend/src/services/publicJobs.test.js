// Scoped Index QA: in-memory adapters only; never connects to an application DB.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { pathToFileURL } = require('node:url');
const { Sequelize, Op } = require('sequelize');
const { createPublicJobsService, publicJobFilters } = require('./publicJobs.service');
const { createPublicJobsRouter } = require('../routes/publicJobs.routes');
const express = require('express');
const root = path.resolve(__dirname, '../../..');
const page = path.join(root, 'frontend/src/pages/index.js');
let checks = 0;
function check(condition, message) { assert.ok(condition, message); checks++; }

async function backendQA() {
  for (const query of [{ page: '0' }, { page: '1001' }, { page: '2x' }, { q: [] }, { q: 'x\n' }, { province: {} },
    { mode: 'remote' }, { category: 'invalid' }, { days: '8' }, { organization: 'startup' }, { q: 'x'.repeat(256) }]) {
    assert.throws(() => publicJobFilters(query)); checks++;
  }
  const f = publicJobFilters({ q: '50%_\\', company: 'บริษัท', position: 'Developer', category: 'IT Support', province: 'กทม.', mode: 'hybrid', days: '5', compensation: '300', page: '2' });
  check(f.conditions.find(condition => condition[Op.or])[Op.or][0].title[Op.iLike] === '%50\\%\\_\\\\%', 'wildcards escaped');
  check(f.mode === 'hybrid' && f.page === 2, 'combined filters');
  let seen, capacityQueries = 0, optionQuery;
  const data = { id: 'job-a', title: '<img src=x onerror=alert(1)>', category: 'IT Support', quota: 2, compensation_text: null,
    work_days_per_week: 5, company: { id: 'company-a', name: 'QA', province: null, district: null, email: 'PRIVATE', phone: 'PRIVATE' },
    rejection_reason: 'PRIVATE', submission_id: 'PRIVATE' };
  const m = { sequelize: { config: { database: 'isolated_qa' }, transaction: async (options, callback) => {
    check(options.readOnly && options.isolationLevel === 'REPEATABLE READ', 'read-only consistent capacity snapshot'); return callback({}); } },
    JobPosting: { findAndCountAll: async options => { seen = options; return { rows: [data], count: 13 }; } },
    Company: { findAll: async options => { optionQuery = options; return [{ province: 'กรุงเทพมหานคร' }]; } },
    JobPostingWorkMode: { findAll: async () => [{ job_posting_id: 'job-a', mode: 'onsite' }, { job_posting_id: 'job-a', mode: 'hybrid' }] },
    CoopRequest: { findAll: async options => { capacityQueries++; check(options.where.status[Op.notIn].join(',') === 'rejected,cancelled', 'existing capacity reservation policy'); return [{ job_posting_id: 'job-a', reserved: 3 }]; } } };
  const service = createPublicJobsService(m);
  const result = await service.list({ mode: 'hybrid', page: '2' });
  check(seen.limit === 12 && seen.offset === 12 && seen.distinct && !seen.subQuery, 'bounded server pagination');
  check(seen.where[Op.and][0][Op.and][0].status === 'published', 'existing published predicate');
  check(seen.where[Op.and][0][Op.and][0].archived_at === null, 'exclude archived jobs');
  check(seen.where[Op.and][0][Op.and][0][Op.or][1].expires_at[Op.gt] instanceof Date, 'exclude expired at query time');
  check(seen.where[Op.and][0][Op.and][1].id[Op.notIn].length > 0, 'exclude development jobs publicly');
  check(seen.include[0].required && seen.include[0].where[Op.and][0].archived_at === null, 'visible company required');
  check(seen.include[1].where.mode === 'hybrid', 'mode filters before pagination');
  check(!seen.attributes.includes('description') && !seen.include[0].attributes.includes('email'), 'public select allowlist');
  check(result.jobs[0].capacity.remaining === 0 && result.jobs[0].status === 'full' && capacityQueries === 1, 'capacity clamps overbooked and keeps visible full job');
  check(result.jobs[0].workModes.length === 2, 'preserves all work modes after filtering');
  check(result.jobs[0].compensation_text === null, 'does not invent missing compensation');
  check(!JSON.stringify(result).includes('PRIVATE') && !Object.hasOwn(result.jobs[0].capacity, 'reserved'), 'response allowlist');
  const options = await service.options();
  check(options.provinces.length === 1 && optionQuery.include[0].required, 'options use visible published jobs');
  // Generate the actual SQL using Sequelize model metadata, without connecting.
  const sqlDB = new Sequelize('isolated_qa', 'unused', 'unused', { dialect: 'postgres', logging: false });
  const models = {};
  for (const name of ['Company', 'JobPosting', 'JobPostingWorkMode']) {
    const file = name[0].toLowerCase() + name.slice(1) + '.model'; models[name] = require('../models/' + file)(sqlDB);
  }
  models.CoopRequest = sqlDB.define('CoopRequest', { job_posting_id: Sequelize.UUID });
  models.JobSubmission = sqlDB.define('JobSubmission', {}); models.CompanyAccessToken = sqlDB.define('CompanyAccessToken', {});
  for (const name of ['Company', 'JobPosting', 'JobPostingWorkMode']) models[name].associate(models);
  const all = [];
  for (const mode of ['', 'hybrid']) {
    const adapter = { ...m, sequelize: { ...m.sequelize }, Company: models.Company, JobPostingWorkMode: models.JobPostingWorkMode,
      JobPosting: { findAndCountAll: async options => {
        const query = { ...options, model: models.JobPosting, attributes: [...options.attributes], include: options.include.map(i => ({ ...i })) };
        models.JobPosting._validateIncludedElements(query);
        all.push(sqlDB.getQueryInterface().queryGenerator.selectQuery(models.JobPosting.getTableName(), query, models.JobPosting));
        return { rows: [], count: 0 };
      } } };
    await createPublicJobsService(adapter).list({ q: 'developer', province: 'กรุงเทพมหานคร', mode });
  }
  check(all.every(sql => sql.includes('INNER JOIN "companies"') && sql.includes('LIMIT 12') && sql.includes('"company"."name" ILIKE')), 'generated SQL joins/search/limit');
  await sqlDB.close();
  let fail = false;
  const app = express(); app.use('/api/public/jobs', createPublicJobsRouter({ list: async q => { publicJobFilters(q); if (fail) throw new Error('PRIVATE SQL'); return result; }, options: service.options }));
  const server = app.listen(0, '127.0.0.1'); await new Promise(resolve => server.once('listening', resolve));
  try {
    const origin = `http://127.0.0.1:${server.address().port}`;
    let response = await fetch(origin + '/api/public/jobs');
    check(response.status === 200 && response.headers.get('cache-control') === 'no-store', 'HTTP public no-auth/no-cache');
    response = await fetch(origin + '/api/public/jobs?mode=invalid'); check(response.status === 400, 'HTTP invalid query');
    fail = true; response = await fetch(origin + '/api/public/jobs');
    check(response.status === 503 && !(await response.text()).includes('PRIVATE'), 'HTTP error redaction');
    response = await fetch(origin + '/api/public/jobs/options'); check(response.status === 200, 'HTTP options');
  } finally { await new Promise(resolve => server.close(resolve)); }
}

async function sessionEndpointQA() {
  // Supply inert Sequelize metadata before loading the existing middleware.
  // All actor/account reads below use explicit in-memory adapters.
  const database = new Sequelize('isolated_qa', 'unused', 'unused', { dialect: 'postgres', logging: false });
  const databasePath = require.resolve('../config/database');
  const previousModule = require.cache[databasePath];
  require.cache[databasePath] = { id: databasePath, filename: databasePath, loaded: true, exports: database };
  const previousEnvironment = { JWT_SECRET: process.env.JWT_SECRET, NODE_ENV: process.env.NODE_ENV };
  process.env.JWT_SECRET = require('node:crypto').randomBytes(32).toString('hex'); process.env.NODE_ENV = 'development';
  try {
    const { createAuthenticateToken } = require('../middlewares/auth.middleware');
    const { createIndexSessionHandler } = require('../controllers/indexSession.controller');
    const jwt = require('jsonwebtoken'), id = '11111111-1111-4111-8111-111111111111';
    let type = 'student', role = 'student', revoked = false, absent = false, forced = false, active = true, changedRole = false;
    const actor = () => ({ id, student_id: 'qa', track: 'co_op', status: active ? 'active' : 'inactive', is_active: active,
      first_name: 'QA', last_name: 'Account', department: 'IT', is_department_head: changedRole || role === 'department_head',
      session_version: 1, ...(type === 'student' ? { status: 'searching' } : {}),
      ...(forced ? { password_hash: require('bcrypt').hashSync(require('./teacherPassword.policy').INITIAL_TEACHER_PASSWORD, 4) } : {}) });
    const Model = { findByPk: async () => absent ? null : actor() };
    const auth = createAuthenticateToken({ StudentModel: Model, TeacherModel: Model, StaffModel: Model, SuperAdminModel: Model,
      checkAccountAccess: async () => { if (revoked) throw Object.assign(new Error('revoked'), { code: 'ACCOUNT_UNAUTHORIZED', status: 403 }); } });
    const handler = createIndexSessionHandler({ Student: Model, Teacher: Model, DepartmentStaff: Model, SuperAdmin: Model });
    const app = express();
    app.get('/api/auth/session', (req, res, next) => { res.set('Cache-Control', 'private, no-store'); next(); }, auth, handler);
    const server = app.listen(0, '127.0.0.1'); await new Promise(resolve => server.once('listening', resolve));
    const claims = () => ({ id, actor_type: type, role, ...(type === 'student' ? { student_id: 'qa' }
      : type === 'teacher' ? { teacher_id: id } : type === 'department_staff' ? { staff_id: id } : { super_admin_id: id, session_version: 1 }) });
    const request = token => fetch(`http://127.0.0.1:${server.address().port}/api/auth/session`, token ? { headers: { Authorization: `Bearer ${token}` } } : {});
    try {
      check((await request()).status === 401, 'session HTTP requires authentication');
      for (role of ['student', 'teacher', 'department_head', 'department_staff', 'super_admin']) {
        type = role === 'department_head' ? 'teacher' : role;
        const response = await request(jwt.sign(claims(), process.env.JWT_SECRET, { expiresIn: 60 }));
        const body = await response.json();
        check(response.status === 200 && body.role === role && body.user.first_name === 'QA', `actual session middleware/handler ${role}`);
        check(response.headers.get('cache-control') === 'private, no-store' && !JSON.stringify(body).includes(id), 'session response/cache allowlist');
      }
      role = type = 'teacher'; forced = true;
      let response = await request(jwt.sign(claims(), process.env.JWT_SECRET, { expiresIn: 60 }));
      check(response.status === 428 && (await response.json()).code === 'TEACHER_PASSWORD_CHANGE_REQUIRED', 'existing forced-password guard');
      forced = false; revoked = true;
      check((await request(jwt.sign(claims(), process.env.JWT_SECRET, { expiresIn: 60 }))).status === 403, 'existing account revocation guard');
      revoked = false; absent = true;
      check((await request(jwt.sign(claims(), process.env.JWT_SECRET, { expiresIn: 60 }))).status === 401, 'deleted actor rejected');
      absent = false;
      active = false;
      check((await request(jwt.sign(claims(), process.env.JWT_SECRET, { expiresIn: 60 }))).status === 403, 'inactive actor rejected');
      active = true; changedRole = true;
      check((await request(jwt.sign(claims(), process.env.JWT_SECRET, { expiresIn: 60 }))).status === 403, 'live role change rejects old teacher token');
      changedRole = false;
      check((await request(jwt.sign(claims(), process.env.JWT_SECRET, { expiresIn: -1 }))).status === 401, 'expired signature rejected');
      check((await request(jwt.sign(claims(), 'isolated-wrong-key', { expiresIn: 60 }))).status === 401, 'invalid signature rejected');
    } finally { await new Promise(resolve => server.close(resolve)); }
  } finally {
    for (const [key, value] of Object.entries(previousEnvironment)) { if (value === undefined) delete process.env[key]; else process.env[key] = value; }
    if (previousModule) require.cache[databasePath] = previousModule; else delete require.cache[databasePath];
    await database.close();
  }
}

class Node {
  constructor(tag = 'div') { this.tagName = tag; this.children = []; this.attributes = {}; this.listeners = {}; this.value = ''; this.className = ''; this.hidden = false; this.scrollLeft = 0; this.clientWidth = 1000; this.offsetWidth = 240; this.offsetLeft = 0; this.classList = {
    remove: name => { this.className = this.className.split(' ').filter(value => value !== name).join(' '); },
    toggle: (name, yes) => { this.classList.remove(name); if (yes) this.className = `${this.className} ${name}`.trim(); },
  }; }
  append(...nodes) { this.children.push(...nodes); }
  replaceChildren(...nodes) { this.children = [...nodes]; }
  setAttribute(key, value) { this.attributes[key] = value; }
  removeAttribute(key) { delete this.attributes[key]; }
  querySelectorAll(selector) { return this.children.flatMap(child => [ ...(child.className.split(' ').includes(selector.slice(1)) ? [child] : []), ...child.querySelectorAll(selector)]); }
  closest(selector) { return this.className.split(' ').includes(selector.slice(1)) ? this : null; }
  querySelector() { return this.panel ||= new Node('section'); }
  addEventListener(key, fn) { this.listeners[key] = fn; }
  scrollTo({ left }) { this.scrollLeft = left; this.listeners.scroll?.(); }
  focus() { this.focused = true; }
  scrollIntoView() { this.scrolled = true; }
  get scrollWidth() { return this.children.length ? this.children.at(-1).offsetLeft + this.children.at(-1).offsetWidth : 0; }
  get textContent() { return this._text || this.children.map(child => child.textContent).join(' '); }
  set textContent(value) { this._text = String(value); }
}
function frontendHarness({ searchPage = false, initialSearch = '' } = {}) {
  const nodes = new Map(), events = {}, tokens = {}, cleared = [], requests = [];
  const byId = id => { if (!nodes.has(id)) nodes.set(id, new Node()); return nodes.get(id); };
  let sessionRequest = async snapshot => snapshot, jobsRequest = async () => ({ jobs: [], pagination: { page: 1, totalItems: 0, totalPages: 0 } });
  let optionsRequest = async () => ({ provinces: [], categories: [], modes: [] });
  const location = { pathname: searchPage ? '/jobs.html' : '/index.html', search: initialSearch, assign: value => { context.redirect = value; } };
  const history = { entries: [location.pathname + initialSearch], index: 0,
    apply(url) { const parsed = new URL(url, 'http://isolated.invalid'); location.pathname = parsed.pathname; location.search = parsed.search; },
    pushState(state, title, url) { this.entries.splice(++this.index); this.entries.push(url); this.apply(url); },
    replaceState(state, title, url) { this.entries[this.index] = url; this.apply(url); },
    async go(offset) { this.index += offset; this.apply(this.entries[this.index]); await events.popstate?.(); },
  };
  const destinations = { student: '/src/student_coop/student_coop.html', teacher: '/src/teacher_coop/teacher_coop.html', department_head: '/src/department_head/department_head.html', department_staff: '/src/department_staff/department_staff.html', super_admin: '/src/super_admin/super_admin.html' };
  const context = vm.createContext({ console, AbortController, Date, atob, URLSearchParams, Option: class extends Node { constructor(text, value) { super('option'); this.textContent = text; this.value = value; } },
    document: { getElementById: byId, createElement: tag => new Node(tag), addEventListener() {} },
    window: { setTimeout: () => 1, clearTimeout() {}, addEventListener: (key, fn) => { events[key] = fn; }, matchMedia: () => ({ matches: true }), location, history },
    ResizeObserver: class { observe() {} }, requestAnimationFrame: callback => callback(),
    getStudentToken: () => tokens.student || null, getRoleToken: type => tokens[type] || null,
    clearStudentSession: options => { if (tokens.student === options.expectedToken) { delete tokens.student; cleared.push('student'); } },
    clearRoleSession: (type, options) => { if (tokens[type] === options.expectedToken) { delete tokens[type]; cleared.push(type); } },
    STUDENT_AUTH_EVENT_KEY: 'studentAuthEvent', destinations,
    getIndexSession: (...args) => sessionRequest(...args), getPublicJobs: (...args) => { requests.push(args[0]); return jobsRequest(...args); },
    getPublicJobOptions: (...args) => optionsRequest(...args),
    mountContentModal: () => ({ open() {}, close() {} }), showToast() {},
  });
  for (const file of ['frontend/src/ui/publicJobCards.js', 'frontend/src/auth/publicSession.js', 'frontend/src/pages/publicSearchQuery.js']) {
    vm.runInContext(fs.readFileSync(path.join(root, file), 'utf8').replace(/^import .*;\r?\n/gm, '').replace(/^export /gm, ''), context);
  }
  const source = fs.readFileSync(searchPage ? path.join(root, 'frontend/src/pages/publicSearch.js') : page, 'utf8')
    .replace(/^import .*;\r?\n/gm, '').replace(searchPage ? 'session.checkAuth(); readLocation(); loadOptions();' : 'checkAuth(); loadJobs(); loadOptions();', '');
  const qa = searchPage ? '{readLocation,navigate,loadResults,loadOptions,parseSearchQuery,publicSearchUrl,pageNumbers,session,getQuery:()=>activeQuery,getPagination:()=>pagination}'
    : '{checkAuth,loadJobs,layoutCarousel,moveCarousel,renderJobs,search,jobStatus,capacityDisplay, getJobs:()=>jobs,setJobs:v=>{jobs=v;},getSession:()=>verifiedSession}';
  vm.runInContext(source + '\nglobalThis.qa = ' + qa + ';', context);
  return { context, byId, tokens, cleared, requests, events, history, location, qa: context.qa, destinations,
    session: fn => { sessionRequest = fn; }, jobs: fn => { jobsRequest = fn; }, options: fn => { optionsRequest = fn; } };
}
const deferred = () => { let resolve, reject; const promise = new Promise((a, b) => { resolve = a; reject = b; }); return { promise, resolve, reject }; };
async function frontendQA() {
  const h = frontendHarness(); await h.qa.checkAuth();
  check(h.byId('navAuth').children.length === 2, 'guest login/register');
  const fixture = { title: '<img onerror=x>', company: { name: '<script>x</script>' }, workModes: ['hybrid', 'onsite'], capacity: { total: 2, remaining: 1, availability: 'last_place' }, status: 'open' };
  h.qa.setJobs([fixture]); h.qa.renderJobs();
  const action = () => h.byId('cardsContainer').querySelectorAll('.job-action')[0];
  check(action().href === '/login.html?next=student-job-search' && !action().hidden, 'guest uses existing safe login flow');
  const token = Buffer.from('{}').toString('base64url') + '.' + Buffer.from(JSON.stringify({ exp: Date.now() / 1000 + 60 })).toString('base64url') + '.qa';
  for (const role of Object.keys(h.destinations)) {
    for (const key of Object.keys(h.tokens)) delete h.tokens[key];
    const type = role === 'department_head' ? 'teacher' : role; h.tokens[type] = token;
    h.session(async () => ({ role, redirect: h.destinations[role], user: { first_name: 'QA', last_name: 'User' } }));
    await h.qa.checkAuth();
    check(h.qa.getSession()?.role === role && h.byId('navAuth').children[1].href === h.destinations[role], `server-authorized ${role} dashboard`);
    check(!action().hidden && action().href === (role === 'student' ? h.destinations.student + '#panel-job-matching' : h.destinations[role]), `card action respects ${role}`);
    if (role !== 'student') {
      let prevented = false;
      await h.byId('cardsContainer').listeners.click({ target: action(), preventDefault: () => { prevented = true; } });
      check(prevented && h.context.redirect === h.destinations[role], `revalidated dashboard card navigation ${role}`);
    }
  }
  h.session(async () => { throw { status: 503 }; }); await h.qa.checkAuth();
  check(h.tokens.super_admin === token && h.cleared.length === 0 && !h.qa.getSession(), 'network failure retains session without authorizing cached profile');
  h.session(async () => { throw { status: 401 }; }); await h.qa.checkAuth();
  check(!h.tokens.super_admin && h.cleared.length === 1, 'invalid session clears only expected token');
  h.tokens.teacher = token; h.session(async () => { throw { status: 428, data: { code: 'TEACHER_PASSWORD_CHANGE_REQUIRED' } }; });
  await h.qa.checkAuth(); check(h.tokens.teacher && h.byId('navAuth').children[1].href.endsWith('/first_password_change.html'), 'forced password limited session retained');
  const old = deferred(); h.session(() => old.promise); const pending = h.qa.checkAuth();
  delete h.tokens.teacher; h.tokens.department_staff = token;
  h.session(async () => ({ role: 'department_staff', redirect: h.destinations.department_staff, user: {} })); await h.qa.checkAuth();
  old.reject({ status: 401 }); await pending;
  check(h.tokens.department_staff === token && h.qa.getSession().role === 'department_staff', 'old unauthorized response cannot clear new account');
  const oldSuccess = deferred(); h.session(() => oldSuccess.promise); const pendingSuccess = h.qa.checkAuth();
  delete h.tokens.department_staff; await h.qa.checkAuth(); oldSuccess.resolve({ role: 'department_staff', redirect: h.destinations.department_staff, user: {} }); await pendingSuccess;
  check(!h.qa.getSession() && h.byId('navAuth').children.length === 2, 'old success cannot render after logout');
  h.tokens.student = token; h.session(async () => ({ role: 'super_admin', redirect: h.destinations.super_admin, user: {} })); await h.qa.checkAuth();
  check(!h.qa.getSession() && h.tokens.student === token, 'mismatched server actor fails closed without deleting session');
  delete h.tokens.student;
  const first = deferred(), second = deferred(); let call = 0;
  h.jobs(() => (++call === 1 ? first.promise : second.promise));
  const a = h.qa.loadJobs(), b = h.qa.loadJobs(2);
  second.resolve({ jobs: [], pagination: { page: 2, totalItems: 0, totalPages: 0 } }); await b;
  first.resolve({ jobs: [{ id: 'stale' }], pagination: { page: 1 } }); await a;
  check(h.qa.getJobs().length === 0 && h.byId('jobListings').attributes['aria-busy'] === 'false', 'stale search response ignored');
  h.jobs(async () => { throw new Error('PRIVATE SQL'); }); await h.qa.loadJobs(3);
  check(!h.byId('retryJobs').hidden && !h.byId('jobsStatus').textContent.includes('PRIVATE'), 'error distinct from empty with redacted retry');
  h.jobs(async params => ({ jobs: [], pagination: { page: Number(params.page), totalItems: 0, totalPages: 0 } }));
  await h.byId('retryJobs').onclick(); check(h.requests.at(-1).page === '3', 'retry failed requested page');
  h.byId('searchInput').value = 'QA'; await h.qa.search(); await new Promise(resolve => setImmediate(resolve));
  check(h.context.redirect === '/jobs.html?q=QA', 'Index search opens dedicated public results with a query');
  await h.byId('btnResetFilter').onclick(); await new Promise(resolve => setImmediate(resolve));
  check(!Object.hasOwn(h.requests.at(-1), 'q') && h.byId('searchInput').value === '', 'reset keyword and filters');
  for (const width of [1920, 1440, 1366, 1024, 768, 390, 320]) {
    for (const count of [0, 1, 2, 3, 4, 9, 12]) {
      const container = h.byId('cardsContainer');
      container.clientWidth = Math.min(width - 72, 1080);
      const perView = container.clientWidth >= 960 ? 4 : container.clientWidth >= 720 ? 3 : container.clientWidth >= 480 ? 2 : 1;
      const size = Math.min(300, (container.clientWidth - (perView - 1) * 18) / perView);
      container.replaceChildren(...Array.from({ length: count }, (_, index) => { const node = new Node(); node.offsetWidth = size; node.offsetLeft = index * (size + 18); return node; }));
      h.qa.layoutCarousel(); h.qa.moveCarousel(999);
      check(container.scrollLeft === Math.max(0, container.scrollWidth - container.clientWidth), `carousel end geometry ${width}/${count}`);
      check(h.byId('prevBtn').hidden === (count <= perView), `carousel controls ${width}/${count}`);
      check(container.className.split(' ').includes('is-centered') === (count <= perView), `center fitting row only ${width}/${count}`);
      h.qa.moveCarousel(0); check(container.scrollLeft === 0, `carousel first card reachable ${width}/${count}`);
    }
  }
  h.qa.setJobs([fixture]); h.qa.renderJobs();
  check(h.byId('cardsContainer').querySelectorAll('.job-title')[0].textContent === '<img onerror=x>', 'card renders text nodes without HTML injection');
  const progress = h.byId('cardsContainer').querySelectorAll('.job-capacity-progress')[0];
  check(progress.max === 100 && progress.value === 50 && progress.attributes['aria-label'] === 'สัดส่วนอัตราที่ยังว่าง', 'progress shows available proportion with an accessible meaning');
  for (const [status, availability, tone] of [['open', 'available', 'success'], ['open', 'last_place', 'warning'], ['full', 'full', 'danger'], ['closed', '', 'neutral']]) {
    check(h.qa.jobStatus({ status, capacity: { availability } }).tone === tone, `semantic status uses backend ${availability || status}`);
  }
  for (const [capacity, percent] of [[{ total: 0, remaining: 0 }, null], [{ total: -1, remaining: NaN }, null], [{ total: 2, remaining: 5 }, 100], [{ total: 4, remaining: 1 }, 25], [{}, null]]) {
    check(h.qa.capacityDisplay(capacity).percent === percent, 'safe capacity ratio');
  }
  for (const compensation of ['500', '500 บาท/วัน', 'ตามตกลง', 'ไม่มีค่าตอบแทน', null]) {
    h.qa.setJobs([{ ...fixture, compensation_text: compensation }]); h.qa.renderJobs();
    const value = h.byId('cardsContainer').querySelectorAll('.job-compensation')[0];
    check(value.children[1].textContent === (compensation || 'ไม่ระบุ'), 'compensation preserved without inferred units');
    check(value.textContent.includes('ประกาศไม่ได้ระบุหน่วย') === (compensation === '500'), 'bare amount explains missing units');
  }
}
async function storageQA() {
  const { createStudentAuthStorage } = await import(pathToFileURL(path.join(root, 'frontend/src/auth/studentAuthStorage.js')));
  const { createRoleAuthStorage } = await import(pathToFileURL(path.join(root, 'frontend/src/auth/roleAuthStorage.js')));
  const memory = () => { const map = new Map(); return { getItem: key => map.get(key) ?? null, setItem: (key, value) => map.set(key, value), removeItem: key => map.delete(key) }; };
  const persistentStorage = memory(), tabStorage = memory(); let now = 1000000, generation = 0;
  const options = { persistentStorage, tabStorage, now: () => now, generation: () => String(++generation) };
  const token = payload => Buffer.from(JSON.stringify({ alg: 'HS256' })).toString('base64url') + '.' + Buffer.from(JSON.stringify({ exp: 2000, ...payload })).toString('base64url') + '.synthetic';
  const studentToken = token({ id: 'qa', student_id: 'qa', role: 'student', actor_type: 'student' });
  const student = createStudentAuthStorage(options); student.save({ token: studentToken, student: { id: 'qa', student_id: 'qa' }, remember: true });
  check(student.getToken() === studentToken && persistentStorage.getItem('token') === studentToken, 'remember stores bound session');
  const other = createStudentAuthStorage({ ...options, tabStorage: memory() }); check(other.getToken() === studentToken, 'remember adopts valid shared session');
  student.clear({ expectedToken: studentToken }); check(other.getToken() === null, 'cross-tab logout revocation');
  const teacher = createRoleAuthStorage('teacher', options), teacherToken = token({ id: 'teacher', teacher_id: 'teacher', actor_type: 'teacher', role: 'teacher' });
  teacher.save({ token: teacherToken, student: { id: 'teacher' }, remember: false }); check(teacher.getToken() === teacherToken, 'role account session');
  check(student.getToken() === null, 'old student tab does not adopt new actor'); now = 2000001;
  check(teacher.getToken() === null, 'session expiry returns guest');
}
async function publicSearchQA() {
  const initialSearch = '?q=developer&province=ชลบุรี&category=IT+Support&mode=hybrid&days=5&compensation=ตามตกลง&company=QA&position=Support&page=2';
  const h = frontendHarness({ searchPage: true, initialSearch });
  const rows = Array.from({ length: 59 }, (_, index) => ({ id: `isolated-${index}`, title: `งาน ${index} ${'Long title '.repeat(index % 3)}`,
    company: { name: 'QA company ' + 'Long name '.repeat(index % 2), province: 'ชลบุรี', district: 'เมือง' },
    category: 'IT Support', workModes: ['onsite', 'hybrid'], work_days_per_week: 5, compensation_text: 'ตามตกลง',
    capacity: { total: 2, remaining: 1, availability: 'last_place' }, status: 'open' }));
  const server = async params => {
    const page = Number(params.page), items = params.q === 'NOT_FOUND' ? [] : rows;
    return { jobs: items.slice((page - 1) * 12, page * 12), pagination: { page, pageSize: 12, totalItems: items.length, totalPages: Math.ceil(items.length / 12) } };
  };
  h.jobs(server); await h.qa.session.checkAuth(); await h.qa.readLocation();
  check(h.requests.at(-1).page === '2' && h.requests.at(-1).province === 'ชลบุรี' && h.requests.at(-1).compensation === 'ตามตกลง', 'deep link sends real combined query contract');
  check(h.byId('searchJobGrid').children.length === 12 && h.qa.getPagination().totalItems === rows.length, 'grid displays one server page');
  check(h.byId('searchJobGrid').querySelectorAll('.job-company-location')[0].textContent === 'ชลบุรี · เมือง', 'compact card company location hierarchy');
  check(h.byId('searchJobGrid').querySelectorAll('.job-capacity-progress').length === 0, 'compact grid omits capacity progress');
  check(h.byId('searchJobGrid').querySelectorAll('.job-action')[0].href === '/login.html?next=student-job-search', 'search guest uses shared safe action');
  h.options(async () => ({ provinces: ['ชลบุรี', 'กรุงเทพมหานคร'], categories: ['IT Support'], modes: ['onsite', 'hybrid', 'work_from_home'] }));
  await h.qa.loadOptions();
  check(h.byId('filterProvince').value === 'ชลบุรี' && h.byId('filterWorkType').value === 'hybrid', 'options preserve deep-linked selections');
  check(h.byId('filterProvince').children.length === 3 && !h.byId('filterProvince').disabled, 'options come from API');
  const totalPages = Math.ceil(rows.length / 12);
  for (let page = 1; page <= totalPages; page++) {
    await h.qa.navigate({ page: String(page) });
    check(h.byId('searchJobGrid').children.length === rows.slice((page - 1) * 12, page * 12).length, `server page ${page} card count`);
    check(h.byId('previousPage').disabled === (page === 1) && h.byId('nextPage').disabled === (page === totalPages), `pagination boundary ${page}`);
    check(h.byId('pageNumbers').children.some(node => node.attributes['aria-current'] === 'page' && node.textContent === String(page)), `active page ${page}`);
    check(h.location.search.includes(`page=${page}`) === (page !== 1), `canonical page URL ${page}`);
  }
  check(h.byId('resultsTitle').focused && h.byId('resultsTitle').scrolled, 'pagination focuses and scrolls results heading');
  await h.history.go(-1); check(h.qa.getPagination().page === totalPages - 1, 'popstate restores previous page');
  await h.history.go(1); check(h.qa.getPagination().page === totalPages, 'popstate restores forward page');
  const refreshed = frontendHarness({ searchPage: true, initialSearch: h.location.search }); refreshed.jobs(server); await refreshed.qa.readLocation();
  check(refreshed.qa.getPagination().page === totalPages, 'refresh restores URL page without local state');
  h.byId('searchInput').value = 'NOT_FOUND'; h.byId('publicSearchForm').listeners.submit({ preventDefault() {} });
  await new Promise(resolve => setImmediate(resolve));
  check(h.qa.getQuery().page === '1' && h.qa.getPagination().totalItems === 0 && h.byId('retrySearch').hidden, 'new filters reset page and show no results');
  await h.byId('resetSearch').onclick();
  check(h.location.search === '' && h.byId('searchInput').value === '' && h.qa.getPagination().totalItems === rows.length, 'reset clears URL/form and reloads server page one');
  for (const role of Object.keys(h.destinations)) {
    for (const key of Object.keys(h.tokens)) delete h.tokens[key];
    h.tokens[role === 'department_head' ? 'teacher' : role] = 'e30.' + Buffer.from(JSON.stringify({ exp: Date.now() / 1000 + 60 })).toString('base64url') + '.synthetic';
    h.session(async () => ({ role, redirect: h.destinations[role], user: { first_name: 'QA' } })); await h.qa.session.checkAuth();
    check(h.byId('searchJobGrid').querySelectorAll('.job-action')[0].href === (role === 'student' ? h.destinations.student + '#panel-job-matching' : h.destinations[role]), `search shared role action ${role}`);
  }
  const first = deferred(), second = deferred(); let request = 0;
  h.jobs(() => (++request === 1 ? first.promise : second.promise));
  const old = h.qa.navigate({ q: 'old' }), current = h.qa.navigate({ q: 'new' });
  second.resolve(await server({ page: '1' })); await current; first.reject({ status: 503 }); await old;
  check(h.qa.getQuery().q === 'new' && h.qa.getPagination().totalItems === rows.length && h.byId('retrySearch').hidden, 'stale error cannot replace latest results');
  h.jobs(async () => { throw { status: 503, message: 'PRIVATE SQL' }; }); await h.qa.readLocation();
  check(!h.byId('retrySearch').hidden && !h.byId('searchMessage').textContent.includes('PRIVATE') && !h.byId('searchSkeleton').hidden === false, 'API failure is redacted with retry and stops skeleton');
  h.jobs(server); await h.byId('retrySearch').onclick(); check(h.qa.getQuery().q === 'new' && h.qa.getPagination().totalItems === rows.length, 'retry retains URL conditions');
  h.options(async () => { throw new Error('options failure'); }); await h.qa.loadOptions(); check(!h.byId('retryOptions').hidden, 'options failure offers separate retry');
  await h.qa.navigate({ q: 'new', category: 'IT Support' }); h.byId('filterCategory').disabled = true;
  h.byId('publicSearchForm').listeners.submit({ preventDefault() {} }); await new Promise(resolve => setImmediate(resolve));
  check(h.qa.getQuery().category === 'IT Support', 'disabled options preserve existing filters');
  for (const query of ['?q=a&q=b', '?page=0', '?page=1001', '?days=8', '?q=%00', '?sort=random']) {
    h.location.search = query; const before = h.requests.length; await h.qa.readLocation();
    check(h.requests.length === before && h.byId('searchFeedback').hidden === false && h.qa.getPagination() === null, 'invalid URL rejected before API');
  }
  check(h.qa.publicSearchUrl({ q: 'ไทย & <script>', page: '1' }).startsWith('/jobs.html?q='), 'safe fixed-route encoded URL');
  check(h.qa.pageNumbers(500, 1000).length <= 7, 'bounded pagination controls');
  h.jobs(server); await h.qa.navigate({ page: '99' }); await new Promise(resolve => setImmediate(resolve));
  check(h.qa.getPagination().page === totalPages && h.location.search === `?page=${totalPages}`, 'out-of-range deep link replaces URL with last real page');
}
(async () => { await backendQA(); await sessionEndpointQA(); await frontendQA(); await publicSearchQA(); await storageQA(); console.log(`Public search + Index scoped isolated QA: ${checks} assertions PASS (no DB/browser/real-account verification)`); })().catch(error => { console.error(error); process.exitCode = 1; });
