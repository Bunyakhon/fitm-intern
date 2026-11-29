import { workspaceUi } from './coopWorkspaceUi.js';
import { createJobCard } from './studentJobRecommendations.js';
import { populateJobCategorySelect } from '../data/jobCategories.js';
import {renderRecommendationSummary,mountPublishedRecommendations} from './recommendationView.js';

export function mountStudentCompanyDirectory({ document, request, getToken, canWrite, onBrowse, onJobRequest, onUnauthorized }) {
  const panel = document.getElementById('panel-job-matching'), ui = workspaceUi(document), { node, button, field, grid, pager } = ui;
  const token = () => getToken(), header = panel.querySelector('.panel-header');
  let active = false, tab = 'matching', serial = 0, summarySerial = 0, detailSerial = 0, page = 1, loading = false, browserLoaded = false, session = null, applied = {}, paused = false;
  const alive = ticket => !paused && !!session && session === token() && (ticket === undefined || ticket === serial);
  const summary = node('div', undefined, 'coop-workspace-summary'), tabs = node('nav', undefined, 'coop-workspace coop-workspace-tabs student-company-tabs'); tabs.setAttribute('aria-label', 'ค้นหาสถานประกอบการ');
  const matching = node('div'), browser = document.getElementById('jobBrowserTitle').closest('section');
  const original = [...panel.children].filter(child => child !== header && child !== browser);
  for (const child of original) matching.append(child);
  matching.id = 'studentMatchingTab'; browser.id = 'studentJobBrowserTab';
  const directory = node('section', undefined, 'coop-workspace'); directory.id = 'studentCompanyDirectoryTab';
  const form = node('form', undefined, 'coop-workspace-filters'), q = field(form, 'q', 'ชื่อบริษัท / จังหวัด / ตำแหน่งงาน'), province = field(form, 'province', 'จังหวัด', [['', 'ทุกจังหวัด']]);
  const category = field(form, 'category', 'หมวดหมู่งาน', [['', 'ทุกหมวดหมู่']]); populateJobCategorySelect(category, { includeLegacy: true });
  const hiring = field(form, 'hiring', 'เปิดรับสมัคร', [['all', 'ทุกบริษัทที่มีสิทธิ์เห็น'], ['open', 'มีประกาศเผยแพร่ที่ยังไม่หมดอายุ']]);
  const search = node('button', 'ค้นหาสถานประกอบการ', 'teacher-button teacher-button--primary'); search.type = 'submit';
  const message = node('p'), list = node('div', undefined, 'coop-workspace-cards'), pages = node('div', undefined, 'coop-workspace-pager'); message.setAttribute('role', 'status'); message.setAttribute('aria-live', 'polite');
  const retry = button('ลองโหลดอีกครั้ง', () => loadDirectory()); retry.hidden = true;
  form.append(search, button('ล้างตัวกรอง', () => { form.reset(); apply(); })); directory.append(form, message, retry, list, pages);
  panel.append(summary, tabs, matching, directory, browser);
  const tabButtons = new Map(), targets = { matching, companies: directory, jobs: browser };
  const browserScope = node('div', undefined, 'job-matching-note'); browser.prepend(browserScope);
  let dialog = ui.modal(panel.querySelector('h2')); panel.querySelector('h2').tabIndex = -1;
  for (const [key, label] of [['matching', 'งานแนะนำสำหรับคุณ'], ['companies', 'ค้นหาสถานประกอบการ'], ['jobs', 'ประกาศรับสมัครงาน']]) {
    const b = button(label, () => selectTab(key)); b.setAttribute('aria-controls', targets[key].id); b.setAttribute('aria-pressed', String(key === tab)); tabs.append(b); tabButtons.set(key, b);
  }
  function selectTab(value, { load = true } = {}) {
    tab = value; for (const [key, target] of Object.entries(targets)) { target.hidden = key !== tab; tabButtons.get(key).setAttribute('aria-pressed', String(key === tab)); }
    // Matching DOM and ranked results stay mounted. No analysis is triggered.
    if (!active || !load) return;
    if (tab === 'companies' && !loading) loadDirectory();
    if (tab === 'jobs' && !browserLoaded) { browserLoaded = true; onBrowse(); }
  }
  function error(error, where = message) {
    if (session !== token()) { reset(); return; }
    if ([401, 403].includes(error.status)) { reset(); onUnauthorized(error); return; }
    where.textContent = error.message || 'โหลดข้อมูลไม่สำเร็จ กรุณาลองใหม่'; where.setAttribute('role', 'alert');
  }
  async function summaryLoad(ticket) {
    summary.replaceChildren(node('p', 'กำลังโหลดภาพรวม...'));
    try {
      const result = await request('/api/student-companies/summary'); if (!alive() || ticket !== summarySerial) return;
      summary.replaceChildren(); for (const [key, label] of [['companies', 'สถานประกอบการที่ค้นหาได้'], ['jobs', 'ประกาศที่เปิดรับตามสิทธิ์'], ['provinces', 'จังหวัดที่มีสถานประกอบการ']]) { const card = node('article', label); card.append(node('strong', result[key])); summary.append(card); }
      const previous = province.value; province.replaceChildren(); for (const value of ['', ...result.province_options]) { const o = node('option', value || 'ทุกจังหวัด'); o.value = value; province.append(o); } province.value = previous;
      summary.append(node('p', result.notice, 'coop-workspace-note'));
    } catch (e) { if (alive() && ticket === summarySerial) { summary.replaceChildren(node('p', 'ยังโหลดภาพรวมไม่ได้', 'coop-workspace-note')); if ([401, 403].includes(e.status)) error(e); } }
  }
  async function loadDirectory(nextPage = page) {
    if (!active || !alive() || loading) return;
    const ticket = ++serial; loading = true; retry.hidden = true; list.replaceChildren(); pages.replaceChildren(); message.textContent = 'กำลังค้นหาสถานประกอบการ...';
    for (const input of form.elements) input.disabled = true;
    try {
      const result = await request('/api/student-companies?' + new URLSearchParams({ ...applied, page: nextPage })); if (!alive(ticket)) return;
      page = result.pagination.page;
      for (const company of result.items) {
        const card = node('article'), detail = button('ดูรายละเอียด', () => openCompany(company, detail));
        card.append(node('h3', company.name), node('p', [company.district, company.province].filter(Boolean).join(' · ')),
          node('p', `${company.published_job_count} ประกาศที่ยังเปิดรับ · จำนวนตามประกาศรวม ${company.announced_quota} คน`), node('p', 'จำนวนตามประกาศไม่ใช่จำนวนที่ว่างคงเหลือ', 'coop-workspace-note'));
        if (company.development_data) card.append(node('p', company.development_label, 'job-development-label'));
        const recommendations=node('section');renderRecommendationSummary(recommendations,company.recommendations);card.append(recommendations,detail);list.append(card);
      }
      message.textContent = result.items.length ? 'ผลค้นหาตามตัวกรอง · ยอดภาพรวมด้านบนเป็นทุกบริษัทในขอบเขตสิทธิ์' : 'ไม่พบสถานประกอบการตามตัวกรอง';
      pager(pages, result, next => loadDirectory(next));
    } catch (e) { if (alive(ticket)) { error(e); retry.hidden = false; } }
    finally { if (ticket === serial) { loading = false; for (const input of form.elements) input.disabled = false; } }
  }
  function apply() { if (loading) return; applied = { q: q.value.trim(), province: province.value, category: category.value, hiring: hiring.value }; page = 1; loadDirectory(); }
  form.addEventListener('submit', event => { event.preventDefault(); apply(); });
  for (const input of [province, category, hiring]) input.addEventListener('change', apply);
  async function openCompany(company, opener) {
    if (!active || !alive()) return;
    dialog.open('รายละเอียดสถานประกอบการ', opener, () => ++detailSerial); const ticket = ++detailSerial;
    dialog.message.textContent = 'กำลังโหลดรายละเอียด...';
    try {
      const result = await request(`/api/student-companies/${encodeURIComponent(company.id)}`); if (!alive() || ticket !== detailSerial || !dialog.isOpen) return;
      const c = result.company, tabbar = node('div', undefined, 'coop-workspace-tabs student-company-tabs'), body = node('div'); let subSerial = 0;
      dialog.message.textContent = ''; dialog.body.append(node('h3', c.name), tabbar, body); dialog.footer.append(button('ปิด', () => dialog.close()));
      async function show(which, currentPage = 1) {
        const sub = ++subSerial; body.replaceChildren(); for (const b of tabbar.querySelectorAll('button')) b.setAttribute('aria-pressed', String(b.dataset.tab === which));
        if (which === 'info') {
          grid(body, [['สถานประกอบการ', c.name], ['จังหวัด / อำเภอ', [c.district, c.province].filter(Boolean).join(' · ')], ['โทรศัพท์ที่เปิดเผยได้', c.contact?.phone], ['อีเมลที่เปิดเผยได้', c.contact?.email], ['ที่อยู่ที่เปิดเผยได้', c.contact?.office_address]]);
          if (c.contact?.source?.type === 'company_website') {
            try { const website = new URL(c.contact.website); if (website.protocol === 'https:') { const link = node('a', website.hostname, 'teacher-button'); link.href = website.href; link.target = '_blank'; link.rel = 'noopener noreferrer'; body.append(link, node('p', 'ข้อมูลติดต่อทั่วไปจากเว็บไซต์บริษัท ไม่ใช่การยืนยันผู้ติดต่อ HR หรือการเปิดรับปัจจุบัน', 'coop-workspace-note')); } } catch { /* Ignore malformed legacy contact URLs. */ }
          }
          if (c.development_data) body.append(node('p', c.development_label, 'job-development-label'));
          body.append(node('p', 'แสดงบริษัทที่มีประกาศเผยแพร่และยังไม่หมดอายุตามสิทธิ์ กรุณาติดต่อสอบถามการเปิดรับก่อนยื่นคำร้อง', 'coop-workspace-note'));
          body.append(button('ดูประกาศในหน้าค้นหางาน', () => { dialog.close(); browserScope.replaceChildren(node('span', `ประกาศของ ${c.name} `), button('ทุกสถานประกอบการ', () => { browserScope.replaceChildren(); onBrowse(null); })); selectTab('jobs', { load: false }); browserLoaded = true; onBrowse(c); })); return;
        }
        if(which==='recommendations'){mountPublishedRecommendations({root:body,request,path:`/api/student-companies/${encodeURIComponent(c.id)}/recommendations`,live:()=>alive()&&ticket===detailSerial&&sub===subSerial&&dialog.isOpen,onError:e=>{if([401,403].includes(e.status))error(e);}});return;}
        body.append(node('p', 'กำลังโหลดข้อมูล...'));
        try {
          const result = await request(`/api/student-companies/${encodeURIComponent(c.id)}/${which === 'jobs' ? 'jobs' : 'recommendations'}?${new URLSearchParams({ page: currentPage })}`);
          if (!alive() || ticket !== detailSerial || sub !== subSerial || !dialog.isOpen) return;
          body.replaceChildren();
          if (which === 'jobs') {
            for (const job of result.items) {
              const card = createJobCard(job, { recommendation: false, canWrite: canWrite() });
              card.querySelector('[data-job-posting-id]')?.addEventListener('click', event => { event.stopPropagation(); const b = event.currentTarget; dialog.close(); onJobRequest(b); }); body.append(card);
            }
            if (!result.items.length) body.append(node('p', 'ไม่มีประกาศที่ยังเปิดรับ'));
          } else {
            // Reserved for a publication policy that explicitly permits these fields.
            for (const item of result.items || []) { const card = node('article'); card.append(node('strong', 'นักศึกษาสหกิจศึกษา · ไม่เปิดเผยชื่อ'), node('p', ({ recommended: 'แนะนำ', not_recommended: 'ไม่แนะนำ', unsure: 'ไม่แน่ใจ' })[item.recommendation]), node('p', item.reason)); body.append(card); }
            if (!(result.items || []).length) body.append(node('p', 'ยังไม่มีความคิดเห็นที่เปิดเผยได้'));
          }
          const pagination = node('div', undefined, 'coop-workspace-pager'); body.append(pagination); if (result.pagination) pager(pagination, result, next => show(which, next));
        } catch (e) { if (ticket === detailSerial && sub === subSerial && alive()) { body.replaceChildren(node('p', e.message || 'ข้อมูลส่วนนี้ยังไม่พร้อมใช้งาน')); if (![503, 404].includes(e.status)) body.append(button('ลองโหลดอีกครั้ง', () => show(which, currentPage))); if ([401, 403].includes(e.status)) error(e); } }
      }
      for (const [key, label] of [['info', 'ข้อมูลทั่วไป'], ['jobs', 'ประกาศงาน'], ['recommendations', 'ความคิดเห็นจากรุ่นพี่']]) { const b = button(label, () => show(key)); b.dataset.tab = key; tabbar.append(b); } show('info');
    } catch (e) { if (ticket === detailSerial && alive()) error(e, dialog.message); }
  }
  function reset() { paused = true; active = false; session = null; ++serial; ++summarySerial; ++detailSerial; loading = false; browserLoaded = false; page = 1; applied = {}; form.reset(); province.replaceChildren(); const option = node('option', 'ทุกจังหวัด'); option.value = ''; province.append(option); list.replaceChildren(); pages.replaceChildren(); summary.replaceChildren(); message.textContent = ''; browserScope.replaceChildren(); dialog.dispose(); dialog = ui.modal(panel.querySelector('h2')); }
  selectTab('matching', { load: false });
  return { openCompany, reset, canLeave: () => !dialog.isOpen,
    setActive(value) { active = value; if (!value) { ++serial; loading = false; return; } if (!getToken()) return;
      if (session && session !== getToken()) { reset(); return; } session = getToken(); paused = false; summaryLoad(++summarySerial); selectTab(tab); },
  };
}
