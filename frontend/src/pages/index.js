import '../ui/coopAssistant.js';
import { getIndexSession, getPublicJobs, getPublicJobOptions } from '../api/index.api.js';
import { getStudentToken, clearStudentSession, STUDENT_AUTH_EVENT_KEY } from '../auth/studentAuthStorage.js';
import { getRoleToken, clearRoleSession } from '../auth/roleAuthStorage.js';
import { destinations } from '../auth/loginSession.js';
import { mountContentModal, showToast } from '../ui/feedback.js';

const byId = id => document.getElementById(id);
const navAuth = byId('navAuth');
const roleNames = { student: 'นักศึกษา', teacher: 'อาจารย์', department_head: 'หัวหน้าภาควิชา', department_staff: 'เจ้าหน้าที่ภาควิชา', super_admin: 'ผู้ดูแลระบบ' };
const modeNames = { onsite: 'On-site', hybrid: 'Hybrid', work_from_home: 'Work from Home' };
let verifiedSession = null, authSequence = 0, authController, authTimer;
const sessions = () => [{ type: 'student', token: getStudentToken() }, ...['teacher', 'department_staff', 'super_admin'].map(type => ({ type, token: getRoleToken(type) }))].filter(row => row.token);
const sameSession = snapshot => {
  const current = sessions();
  return current.length === 1 && current[0].type === snapshot.type && current[0].token === snapshot.token;
};
function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}
function link(text, href, className = 'btn-login') {
  const node = element('a', className, text); node.href = href; return node;
}
function authMessage(text, retry = false) {
  navAuth.replaceChildren(element('span', 'nav-session-status', text));
  if (retry) {
    const button = element('button', 'btn-login', 'ลองใหม่'); button.type = 'button';
    button.onclick = () => checkAuth(); navAuth.append(button);
  }
}
function renderGuest() {
  navAuth.replaceChildren(link('เข้าสู่ระบบ', '/login.html'), link('สมัครสมาชิก', '/register.html', 'btn-register'));
}
function logoutButton(snapshot) {
  const logout = element('button', 'btn-register', 'ออกจากระบบ'); logout.type = 'button';
  logout.onclick = () => {
    if (!sameSession(snapshot)) { checkAuth(); return; }
    if (snapshot.type === 'student') clearStudentSession({ expectedToken: snapshot.token });
    else clearRoleSession(snapshot.type, { expectedToken: snapshot.token });
    checkAuth();
  };
  return logout;
}
function renderAccount(result, snapshot) {
  const identity = element('span', 'index-user');
  identity.append(element('span', 'nav-user-name', `${result.user.first_name || ''} ${result.user.last_name || ''}`.trim() || 'ผู้ใช้งาน'),
    element('small', 'index-role', roleNames[result.role]));
  const dashboard = link('เข้าสู่ Dashboard', result.redirect);
  dashboard.onclick = async event => {
    event.preventDefault();
    const current = await checkAuth();
    if (current && sameSession(snapshot)) window.location.assign(current.redirect);
  };
  navAuth.replaceChildren(identity, dashboard, logoutButton(snapshot));
}
async function checkAuth() {
  const sequence = ++authSequence;
  authController?.abort(); authController = new AbortController();
  window.clearTimeout(authTimer);
  const current = sessions(), snapshot = current[0];
  const previousSession = verifiedSession;
  verifiedSession = previousSession && sameSession(previousSession) ? previousSession : null;
  navAuth.setAttribute('aria-busy', 'true');
  if (!current.length) { renderGuest(); navAuth.setAttribute('aria-busy', 'false'); updateJobActions(); return null; }
  if (current.length !== 1) {
    authMessage('พบหลาย Session กรุณาเข้าสู่ระบบใหม่');
    navAuth.append(link('เข้าสู่ระบบ', '/login.html')); navAuth.setAttribute('aria-busy', 'false'); updateJobActions(); return null;
  }
  if (!previousSession || !sameSession(previousSession)) authMessage('กำลังตรวจสอบสถานะเข้าสู่ระบบ…');
  updateJobActions();
  let expiresAt = Date.now() + 30000;
  // Shape/expiry only; the response from the existing Backend guards authorizes the UI.
  try {
    const claims = JSON.parse(atob(snapshot.token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/')));
    expiresAt = claims.exp * 1000;
    authTimer = window.setTimeout(checkAuth, Math.max(1, Math.min(expiresAt - Date.now(), 2147483647)));
  } catch { /* Storage already handles malformed tokens. */ }
  try {
    const result = await getIndexSession(snapshot.token, authController.signal);
    if (sequence !== authSequence || !sameSession(snapshot)) return null;
    const expectedType = result.role === 'department_head' ? 'teacher' : result.role;
    if (!Object.hasOwn(destinations, result.role) || expectedType !== snapshot.type || result.redirect !== destinations[result.role] || !result.user) throw new Error('Invalid session response');
    verifiedSession = { ...snapshot, ...result };
    if (!previousSession || !sameSession(previousSession) || previousSession.role !== result.role
      || previousSession.user.first_name !== result.user.first_name || previousSession.user.last_name !== result.user.last_name) renderAccount(result, snapshot);
    return result;
  } catch (error) {
    if (sequence !== authSequence || !sameSession(snapshot)) return null;
    verifiedSession = null;
    if ([401, 403].includes(error.status)) {
      if (snapshot.type === 'student') clearStudentSession({ expectedToken: snapshot.token });
      else clearRoleSession(snapshot.type, { expectedToken: snapshot.token });
      renderGuest();
    } else if (error.status === 428 && error.data?.code === 'TEACHER_PASSWORD_CHANGE_REQUIRED' && snapshot.type === 'teacher') {
      authMessage('กรุณาเปลี่ยนรหัสผ่านเริ่มต้น');
      navAuth.append(link('เปลี่ยนรหัสผ่าน', '/src/teacher_coop/first_password_change.html'), logoutButton(snapshot));
    } else {
      authMessage('ยังตรวจสอบ Session ไม่ได้', true); navAuth.append(logoutButton(snapshot));
    }
    return null;
  } finally {
    if (sequence === authSequence) {
      navAuth.setAttribute('aria-busy', 'false'); updateJobActions();
      window.clearTimeout(authTimer);
      if (sameSession(snapshot)) authTimer = window.setTimeout(checkAuth, Math.max(1, Math.min(expiresAt - Date.now(), 30000)));
    }
  }
}
window.addEventListener('storage', event => {
  if (event.key === null || [STUDENT_AUTH_EVENT_KEY, 'token', 'teacherToken', 'staffToken', 'superAdminToken'].includes(event.key)) checkAuth();
});
window.addEventListener('focus', () => checkAuth());
document.addEventListener('visibilitychange', () => { if (!document.hidden) checkAuth(); });

const cards = byId('cardsContainer'), dots = byId('dotsContainer');
const previous = byId('prevBtn'), next = byId('nextBtn');
let jobs = [], page = 1, pagination = null, activeFilters = {}, jobSequence = 0, jobController;
let stops = [], activeStop = 0;
const reducedMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;
function updateJobActions() {
  cards.querySelectorAll('.job-action').forEach(action => {
    const guest = sessions().length === 0;
    const authenticated = verifiedSession && sameSession(verifiedSession);
    const student = authenticated && verifiedSession.role === 'student';
    action.hidden = !guest && !authenticated;
    action.href = student ? '/src/student_coop/student_coop.html#panel-job-matching'
      : authenticated ? verifiedSession.redirect : '/login.html?next=student-job-search';
    action.textContent = student ? 'ดูรายละเอียดในระบบนักศึกษา' : authenticated ? 'เข้าสู่ Dashboard' : 'เข้าสู่ระบบเพื่อดูรายละเอียด';
  });
}
function jobStatus(job) {
  if (job.status === 'full') return { label: 'เต็มแล้ว', tone: 'danger' };
  if (job.status !== 'open') return { label: 'ปิดรับสมัคร', tone: 'neutral' };
  return job.capacity?.availability === 'last_place'
    ? { label: 'เหลือ 1 อัตรา', tone: 'warning' } : { label: 'เปิดรับสมัคร', tone: 'success' };
}
function capacityDisplay(capacity) {
  const total = Number.isInteger(capacity?.total) && capacity.total >= 0 ? capacity.total : null;
  const remaining = Number.isInteger(capacity?.remaining) && capacity.remaining >= 0 ? capacity.remaining : null;
  return { total, remaining, percent: total > 0 && remaining !== null ? Math.min(100, remaining / total * 100) : null };
}
function jobDetail(icon, text) {
  const row = element('p', 'job-detail'), symbol = element('i', `fa-solid ${icon}`);
  symbol.setAttribute('aria-hidden', 'true'); row.append(symbol, element('span', '', text)); return row;
}
function renderJobs() {
  cards.classList.remove('is-centered'); cards.replaceChildren(); cards.scrollLeft = 0;
  for (const job of jobs) {
    const card = element('article', 'job-card');
    const top = element('div', 'job-card-top'), companyIcon = element('span', 'company-logo-icon');
    const icon = element('i', 'fa-solid fa-building'); icon.setAttribute('aria-hidden', 'true'); companyIcon.append(icon);
    const status = jobStatus(job);
    top.append(companyIcon, element('span', `job-status job-status--${status.tone}`, status.label));
    const heading = element('div', 'job-card-heading');
    heading.append(element('h3', 'job-title', job.title || 'ไม่ระบุชื่อตำแหน่ง'),
      element('p', 'company-name', job.company?.name || 'ไม่ระบุสถานประกอบการ'));
    const details = element('div', 'job-details');
    details.append(jobDetail('fa-location-dot', job.company?.province || job.company?.district || 'ไม่ระบุสถานที่ปฏิบัติงาน'),
      jobDetail('fa-briefcase', job.workModes?.map(mode => modeNames[mode] || mode).join(' / ') || 'ไม่ระบุรูปแบบการทำงาน'),
      jobDetail('fa-calendar-days', job.work_days_per_week ? `${job.work_days_per_week} วัน/สัปดาห์` : 'ไม่ระบุวันปฏิบัติงาน'));
    const compensation = element('div', 'job-compensation');
    compensation.append(element('span', 'job-field-label', 'ค่าตอบแทน'), element('strong', '', job.compensation_text || 'ไม่ระบุ'));
    if (job.compensation_text && /^[\d,.\s]+$/.test(job.compensation_text)) compensation.append(element('small', 'job-field-label', 'ประกาศไม่ได้ระบุหน่วย'));
    const counts = capacityDisplay(job.capacity), capacity = element('div', 'job-capacity');
    const summary = element('div', 'job-capacity-counts');
    summary.append(element('span', '', `รับทั้งหมด ${counts.total ?? 'ไม่ระบุ'} อัตรา`), element('strong', '', `ยังว่าง ${counts.remaining ?? 'ไม่ระบุ'} อัตรา`));
    const progress = element('progress', 'job-capacity-progress'); progress.max = 100; progress.value = counts.percent ?? 0;
    progress.hidden = counts.percent === null;
    progress.setAttribute('aria-label', 'สัดส่วนอัตราที่ยังว่าง');
    progress.setAttribute('aria-valuetext', `ยังว่าง ${counts.remaining ?? 'ไม่ระบุ'} จาก ${counts.total ?? 'ไม่ระบุ'} อัตรา`);
    const progressLabel = element('small', 'job-field-label', 'สัดส่วนอัตราที่ยังว่าง'); progressLabel.hidden = progress.hidden;
    capacity.append(summary, progress, progressLabel);
    const action = link('', '#', 'btn-register job-action');
    card.append(top, heading, details, compensation, capacity, action); cards.append(card);
  }
  updateJobActions(); requestAnimationFrame(layoutCarousel);
}
function layoutCarousel() {
  // Center only a fitting row; centering an overflowing flex track clips its start.
  cards.classList.remove('is-centered');
  const nodes = [...cards.children];
  const maximum = Math.max(0, cards.scrollWidth - cards.clientWidth);
  stops = [0];
  const stride = nodes.length > 1 ? nodes[1].offsetLeft - nodes[0].offsetLeft : cards.clientWidth;
  const perView = Math.max(1, Math.floor((cards.clientWidth + stride - (nodes[0]?.offsetWidth || 0) + 2) / Math.max(1, stride)));
  for (let index = perView; index < nodes.length; index += perView) {
    const card = nodes[index];
    const offset = Math.min(maximum, Math.max(0, card.offsetLeft - nodes[0].offsetLeft));
    if (offset > stops.at(-1) + 2) stops.push(offset);
  }
  if (maximum > 2 && maximum - stops.at(-1) > 2) stops.push(maximum);
  if (!nodes.length || maximum <= 2) stops = [0];
  dots.replaceChildren();
  stops.forEach((_, index) => {
    const button = element('button', 'slider-dot'); button.type = 'button';
    button.setAttribute('aria-label', `ชุดตำแหน่งงานที่ ${index + 1} จาก ${stops.length}`);
    button.onclick = () => moveCarousel(index); dots.append(button);
  });
  const unnecessary = stops.length <= 1;
  cards.classList.toggle('is-centered', unnecessary);
  previous.hidden = next.hidden = dots.hidden = unnecessary;
  syncCarousel();
}
function syncCarousel() {
  activeStop = stops.reduce((best, value, index) => Math.abs(value - cards.scrollLeft) < Math.abs(stops[best] - cards.scrollLeft) ? index : best, 0);
  previous.disabled = activeStop === 0; next.disabled = activeStop >= stops.length - 1;
  [...dots.children].forEach((dot, index) => { dot.classList.toggle('active', index === activeStop); dot.setAttribute('aria-current', index === activeStop ? 'true' : 'false'); });
}
function moveCarousel(index) {
  const target = Math.min(Math.max(0, index), stops.length - 1);
  cards.scrollTo({ left: stops[target] || 0, behavior: reducedMotion() ? 'instant' : 'smooth' });
}
previous.onclick = () => moveCarousel(activeStop - 1); next.onclick = () => moveCarousel(activeStop + 1);
cards.addEventListener('scroll', syncCarousel, { passive: true });
cards.addEventListener('keydown', event => {
  if (event.target !== cards || !['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) return;
  event.preventDefault(); moveCarousel(event.key === 'Home' ? 0 : event.key === 'End' ? stops.length - 1 : activeStop + (event.key === 'ArrowRight' ? 1 : -1));
});
new ResizeObserver(layoutCarousel).observe(cards);
const status = byId('jobsStatus'), retry = byId('retryJobs');
function jobState(text, error = false) {
  status.textContent = text; status.setAttribute('role', error ? 'alert' : 'status');
  retry.hidden = !error;
}
function pageControls() {
  const available = pagination && pagination.totalPages > 1;
  byId('jobPagination').hidden = !available;
  byId('previousPage').disabled = !available || page <= 1;
  byId('nextPage').disabled = !available || page >= pagination.totalPages;
  byId('pageStatus').textContent = available ? `หน้า ${page} จาก ${pagination.totalPages} · ${pagination.totalItems} ตำแหน่ง` : '';
}
async function loadJobs(targetPage = 1) {
  const sequence = ++jobSequence; jobController?.abort(); jobController = new AbortController();
  page = targetPage; jobs = []; pagination = null; renderJobs(); pageControls();
  byId('jobListings').setAttribute('aria-busy', 'true'); jobState('กำลังโหลดตำแหน่งงาน…');
  try {
    const result = await getPublicJobs({ ...activeFilters, page: String(targetPage) }, jobController.signal);
    if (sequence !== jobSequence) return;
    if (!Array.isArray(result.jobs) || !result.pagination || result.jobs.some(job => !job.capacity
      || !Number.isFinite(job.capacity.total) || job.capacity.total < 0 || !Number.isFinite(job.capacity.remaining) || job.capacity.remaining < 0)) throw new Error('Invalid jobs response');
    jobs = result.jobs; pagination = result.pagination; page = pagination.page;
    renderJobs(); pageControls();
    const filtered = Object.values(activeFilters).some(Boolean);
    jobState(jobs.length ? `พบ ${pagination.totalItems} ตำแหน่ง · เรียงตามประกาศล่าสุด`
      : filtered ? 'ไม่พบตำแหน่งงานตามเงื่อนไขค้นหา' : 'ยังไม่มีประกาศที่เปิดรับสมัคร');
  } catch {
    if (sequence === jobSequence) jobState('โหลดตำแหน่งงานไม่สำเร็จ กรุณาลองใหม่', true);
  } finally { if (sequence === jobSequence) byId('jobListings').setAttribute('aria-busy', 'false'); }
}
retry.onclick = () => loadJobs(page);
byId('previousPage').onclick = () => loadJobs(page - 1); byId('nextPage').onclick = () => loadJobs(page + 1);
function search() { activeFilters.q = byId('searchInput').value.trim(); loadJobs(); }
byId('btnSearch').onclick = search;
byId('searchInput').addEventListener('keydown', event => { if (event.key === 'Enter' && !event.isComposing) { event.preventDefault(); search(); } });

const overlay = byId('filterModal'), panel = overlay.querySelector('[role="dialog"]');
overlay.classList.remove('hidden'); overlay.hidden = true; overlay.removeAttribute('aria-hidden'); panel.tabIndex = -1;
const filterModal = mountContentModal({ overlay, panel, initialFocus: byId('filterCompany'), returnFocus: byId('btnOpenFilter') });
const filterFields = { company: 'filterCompany', position: 'filterPosition', category: 'filterCategory', province: 'filterProvince', mode: 'filterWorkType', days: 'filterWorkDays', compensation: 'filterSalary' };
byId('btnOpenFilter').onclick = () => {
  for (const [key, id] of Object.entries(filterFields)) byId(id).value = activeFilters[key] || '';
  filterModal.open();
};
byId('btnCloseFilter').onclick = () => filterModal.close();
byId('btnResetFilter').onclick = () => {
  activeFilters = {}; byId('searchInput').value = '';
  for (const id of Object.values(filterFields)) byId(id).value = '';
  filterModal.close(); loadJobs();
};
byId('btnApplyFilter').onclick = () => {
  activeFilters = { q: byId('searchInput').value.trim() };
  for (const [key, id] of Object.entries(filterFields)) activeFilters[key] = byId(id).value.trim();
  filterModal.close(); loadJobs();
};
async function loadOptions() {
  byId('retryOptions').hidden = true;
  try {
    const result = await getPublicJobOptions();
    for (const [id, values] of [['filterProvince', result.provinces], ['filterCategory', result.categories], ['filterWorkType', result.modes]]) {
      const select = byId(id), selected = select.value;
      select.replaceChildren(new Option('ทั้งหมด', ''), ...values.map(value => new Option(modeNames[value] || value, value)));
      select.value = selected; select.disabled = false;
    }
    byId('filterOptionsStatus').textContent = '';
  } catch {
    byId('filterOptionsStatus').textContent = 'โหลดตัวเลือกไม่สำเร็จ ยังค้นหาด้วยข้อความได้';
    byId('retryOptions').hidden = false;
  }
}
byId('retryOptions').onclick = loadOptions;
cards.addEventListener('click', async event => {
  const action = event.target.closest('.job-action');
  const snapshot = verifiedSession;
  if (action && snapshot && sameSession(snapshot) && snapshot.role !== 'student') {
    event.preventDefault();
    const current = await checkAuth();
    if (current && sameSession(snapshot)) window.location.assign(current.redirect);
    return;
  }
  if (action && sessions().length && !(verifiedSession?.role === 'student' && sameSession(verifiedSession))) {
    event.preventDefault(); showToast('กรุณารอการตรวจสอบ Session หรือใช้ Dashboard ตามบทบาทของคุณ', 'info'); checkAuth();
  }
});
checkAuth(); loadJobs(); loadOptions();
window.addEventListener('pagehide', () => { authController?.abort(); jobController?.abort(); window.clearTimeout(authTimer); filterModal.close(); });
window.addEventListener('pageshow', event => { if (event.persisted) { checkAuth(); loadJobs(page); } });
