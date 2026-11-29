import { workspaceUi, jobStatuses, coopStatuses, dateText } from './coopWorkspaceUi.js';
import { mountStaffTeacherActions } from './staffTeacherActions.js';
import { mountRecruitAddressSearch, isRecruitAddressPath } from './recruitProvince.js';
import { populateJobCategorySelect, jobCategoryLabel } from '../data/jobCategories.js';
import { showToast, showConfirmModal } from '../ui/feedback.js';
import { renderWorkLocation } from './workLocationView.js';
import {mountRecommendationModeration} from './recommendationModeration.js';
import {renderRecommendationSummary,mountPublishedRecommendations} from './recommendationView.js';

let instance = 0;
export function mountCompanyDirectory({ root, request, getToken, role = 'department_staff', canManage = () => true, onUnauthorized = () => {} }) {
  const document = root.ownerDocument, target = document.defaultView, ui = workspaceUi(document), { node, button, field, grid, table, pager } = ui;
  const prefix = `f05-${++instance}`, token = getToken(), live = () => !disposed && !!token && getToken() === token;
  const lifecycle = new AbortController();
  let disposed = false, serial = 0, detailSerial = 0, busy = false, active = false, tab = 'companies', page = 1, dirtyConfirmation = null;
  let applied = {}, data = null, address = null, moderationView = null;
  root.classList.add('coop-workspace'); root.replaceChildren(node('h1', 'จัดการสถานประกอบการ'), node('p', 'บริหารทะเบียนบริษัทและพิจารณาประกาศรับสมัครงาน'));
  const summary = node('div', undefined, 'coop-workspace-summary'), tabs = node('div', undefined, 'coop-workspace-tabs');
  const form = node('form', undefined, 'coop-workspace-filters'), results = node('div'), message = node('p'), pagination = node('div', undefined, 'coop-workspace-pager');
  message.setAttribute('role', 'status'); message.setAttribute('aria-live', 'polite');
  const q = field(form, 'q', 'ค้นหาชื่อ / อีเมล / โทรศัพท์ / จังหวัด'), province = field(form, 'province', 'จังหวัด', [['', 'ทุกจังหวัด']]);
  const verified = field(form, 'verified', 'ยืนยันอีเมล', [['', 'ทุกสถานะ'], ['yes', 'ยืนยันแล้ว'], ['no', 'ยังไม่ยืนยัน']]);
  const status = field(form, 'status', 'สถานะประกาศ', [['', 'ทุกสถานะ'], ...Object.entries(jobStatuses)]); status.value = 'pending_review';
  const category = field(form, 'category', 'หมวดหมู่งาน', [['', 'ทุกหมวดหมู่']]); populateJobCategorySelect(category, { includeLegacy: true });
  const search = node('button', 'ค้นหา', 'teacher-button teacher-button--primary'); search.type = 'submit';
  const clear = button('ล้างตัวกรอง', () => { form.reset(); apply(); });
  const add = button('+ เพิ่มสถานประกอบการ', () => editCompany(null, add), true), retry = button('ลองโหลดอีกครั้ง', () => load()); retry.hidden = true;
  form.append(search, clear, add); root.append(summary, tabs, form, message, retry, results, pagination);
  const dialog = ui.modal(root);
  const actions = mountStaffTeacherActions({ document, target, getToken, id: `${prefix}-actions`, className: 'coop-action-menu',
    available: () => active && live() && !busy && !dialog.isOpen, onError: error => failure(error) });
  const tabButtons = new Map();
  for (const [value, label] of [['companies', 'ข้อมูลสถานประกอบการ'], ['jobs', 'ประกาศรับสมัครงาน'], ...(canManage() ? [['recommendations','ความคิดเห็นนักศึกษา']] : [])]) {
    const b = button(label, () => { if (busy) return; tab = value; page = 1; applied = {}; syncTabs(); load(); });
    b.setAttribute('role', 'tab'); tabButtons.set(value, b); tabs.append(b);
  }
  tabs.setAttribute('role', 'tablist'); tabs.setAttribute('aria-label', 'ข้อมูลสถานประกอบการและประกาศ');
  function syncTabs() {
    form.hidden = tab === 'recommendations';
    for (const [value, b] of tabButtons) b.setAttribute('aria-selected', String(value === tab));
    verified.parentElement.hidden = tab !== 'companies'; status.parentElement.hidden = category.parentElement.hidden = tab !== 'jobs';
    add.hidden = tab !== 'companies' || !canManage();
    q.parentElement.firstChild.textContent = tab === 'jobs' ? 'ค้นหาบริษัท / ตำแหน่ง / หมวดหมู่' : 'ค้นหาชื่อ / อีเมล / โทรศัพท์ / จังหวัด';
    applied = { q: q.value.trim(), province: province.value, ...(tab === 'jobs' ? { status: status.value, category: category.value } : { verified: verified.value }) };
  }
  function controls() {
    root.setAttribute('aria-busy', String(busy));
    for (const control of root.querySelectorAll('input,select,button')) control.disabled = busy || !live();
    if (!busy && data) { const buttons = pagination.querySelectorAll('button'); if (buttons.length) { buttons[0].disabled = data.pagination.page <= 1; buttons[buttons.length - 1].disabled = data.pagination.page >= data.pagination.totalPages; pagination.querySelector('[aria-current]')?.setAttribute('disabled', ''); } }
  }
  function failure(error, destination = message) {
    if (!live() || [401, 403].includes(error.status)) { reset(); onUnauthorized(error); return; }
    destination.textContent = error.message || 'โหลดข้อมูลไม่สำเร็จ กรุณาลองใหม่'; destination.setAttribute('role', 'alert');
  }
  async function api(path, options) { const result = await request(path, options); return result.data; }
  function badge(value) { const b = node('span', jobStatuses[value] || value, 'coop-workspace-status'); b.dataset.status = value; return b; }
  async function load() {
    if (!active || !live() || busy) return;
    if(tab==='recommendations'){
      summary.replaceChildren();pagination.replaceChildren();message.textContent='';
      if(!moderationView){results.replaceChildren();moderationView=mountRecommendationModeration({root:results,request:api,dialog,live:()=>live()&&active&&tab==='recommendations',onError:error=>{if([401,403].includes(error.status))failure(error);}});}
      return moderationView.load();
    }
    moderationView?.dispose();moderationView=null;
    busy = true; const ticket = ++serial; actions.close(); data = null; controls(); results.replaceChildren(); pagination.replaceChildren(); retry.hidden = true;
    message.textContent = 'กำลังโหลดข้อมูล...'; message.setAttribute('role', 'status');
    summary.replaceChildren(node('p', 'กำลังโหลดภาพรวม...'));
    try {
      const [list, counts] = await Promise.all([api(`${tab === 'jobs' ? '/job-postings' : ''}?${new URLSearchParams({ ...applied, page })}`), api('/summary')]);
      if (!live() || ticket !== serial) return;
      data = list; page = list.pagination.page;
      summary.replaceChildren();
      for (const [key, label] of [['companies', 'สถานประกอบการทั้งหมด'], ['jobs', 'ประกาศทั้งหมด'], ['pending_review', 'รอพิจารณา'], ['published', 'เผยแพร่แล้ว']]) { const card = node('article', label); card.append(node('strong', counts[key])); summary.append(card); }
      if (list.provinces) { const previous = province.value; province.replaceChildren(); for (const value of ['', ...list.provinces]) { const o = node('option', value || 'ทุกจังหวัด'); o.value = value; province.append(o); } province.value = previous; }
      if (list.items.length) draw(list); else results.append(node('p', 'ไม่พบรายการตามตัวกรอง'));
      pager(pagination, list, next => { page = next; load(); }); message.textContent = 'ภาพรวมเป็นยอดทั้งหมด · จำนวนผลการค้นหาแสดงด้านล่าง';
    } catch (error) { if (ticket === serial && live()) { summary.replaceChildren(); failure(error); retry.hidden = false; } }
    finally { if (ticket === serial) { busy = false; controls(); } }
  }
  function draw(list) {
    const rows = list.items.map((row, i) => {
      if (tab === 'jobs') { const detail = button('ดูรายละเอียด', () => openJob(row.id, detail)); return [row.title, row.company_name, jobCategoryLabel(row.category), String(row.quota), row.compensation_text, dateText(row.created_at), badge(row.status), detail]; }
      const more = button('⋯', () => actions.open(more, async () => [
        { label: 'ดูรายละเอียด', icon: 'building', run: () => openCompany(row.id, 'info', more) },
        ...(canManage() ? [{ label: 'แก้ไขข้อมูล', icon: 'edit', run: async () => { const current = serial; const value = await api(`/${row.id}`); if (live() && active && current === serial) editCompany(value.company, more); } }] : []),
        { label: 'ดูประกาศรับสมัครงาน', icon: 'briefcase', run: () => openCompany(row.id, 'jobs', more) },
        { label: 'ดูนักศึกษาสหกิจที่เกี่ยวข้อง', icon: 'person', run: () => openCompany(row.id, 'students', more) },
      ])); more.title = `จัดการ ${row.name}`; more.setAttribute('aria-haspopup', 'menu'); more.setAttribute('aria-expanded', 'false'); more.setAttribute('aria-controls', `${prefix}-actions`);
      return [String((list.pagination.page - 1) * 5 + i + 1), row.name, `${row.email} / ${row.phone}`, row.province, String(row.job_count), row.email_verified_at ? 'ยืนยันแล้ว' : 'ยังไม่ยืนยัน', more];
    });
    table(results, tab === 'jobs' ? ['ตำแหน่งงาน', 'สถานประกอบการ', 'หมวดหมู่', 'จำนวนที่รับ', 'ค่าตอบแทน', 'วันที่ส่ง', 'สถานะ', 'จัดการ']
      : ['ลำดับ', 'สถานประกอบการ', 'อีเมล / โทรศัพท์', 'จังหวัด', 'ประกาศ', 'ยืนยันอีเมล', 'จัดการ'], rows, tab === 'jobs' ? 'ประกาศรับสมัครงาน' : 'ทะเบียนสถานประกอบการ');
  }
  async function openCompany(id, selected = 'info', opener) {
    actions.close(); address?.dispose(); address = null;
    dialog.open('รายละเอียดสถานประกอบการ', opener, () => { ++detailSerial; }); dialog.message.textContent = 'กำลังโหลดรายละเอียด...';
    const ticket = ++detailSerial;
    try {
      const value = await api(`/${id}`); if (!live() || ticket !== detailSerial || !dialog.isOpen) return;
      dialog.message.textContent = ''; const nav = node('div', undefined, 'coop-workspace-tabs'), body = node('div'); dialog.body.append(nav, body);
      if(value.recommendations){const summary=node('section');renderRecommendationSummary(summary,value.recommendations);dialog.body.append(summary);}
      let subSerial = 0;
      async function drawTab(which, currentPage = 1) {
        const sub = ++subSerial; body.replaceChildren(node('p', 'กำลังโหลด...'));
        if(which==='recommendations'){body.replaceChildren();mountPublishedRecommendations({root:body,request:api,path:`/${id}/recommendations`,live:()=>live()&&ticket===detailSerial&&sub===subSerial&&dialog.isOpen});return;}
        for (const b of nav.querySelectorAll('button')) b.setAttribute('aria-pressed', String(b.dataset.tab === which));
        if (which === 'info') {
          const c = value.company; body.replaceChildren(); grid(body, [['ชื่อบริษัท', c.name], ['อีเมล', c.email], ['โทรศัพท์', c.phone], ['ที่อยู่', [c.addressNo, c.moo, c.subdistrict, c.district, c.province].filter(Boolean).join(' ')],
            ['ยืนยันอีเมล', c.email_verified_at ? 'ยืนยันแล้ว' : 'ยังไม่ยืนยัน'], ['สร้างเมื่อ', dateText(c.created_at)], ['แก้ไขล่าสุด', dateText(c.updated_at)], ['จำนวนประกาศ', value.job_count]]); body.append(node('p', value.relation_notice, 'coop-workspace-note')); return;
        }
        try {
          const result = await api(`/${id}/${which}?${new URLSearchParams({ page: currentPage })}`);
          if (!live() || ticket !== detailSerial || sub !== subSerial || !dialog.isOpen) return;
          body.replaceChildren();
          if (!result.items.length) body.append(node('p', which === 'students' ? 'ไม่มีคำร้องที่เชื่อมด้วย Company ID ในขอบเขตสิทธิ์' : 'ไม่มีประกาศ'));
          else if (which === 'jobs') table(body, ['ตำแหน่ง', 'หมวดหมู่', 'จำนวนรับ', 'ค่าตอบแทน', 'วัน/สัปดาห์', 'รูปแบบงาน', 'สถานะ', 'วันที่ส่ง', 'รายละเอียด'], result.items.map(row => [row.title, jobCategoryLabel(row.category), String(row.quota), row.compensation_text, String(row.work_days_per_week), row.work_modes, badge(row.status), dateText(row.created_at), button('ดูรายละเอียด', () => openJob(row.id, opener))]), 'ประกาศของบริษัท');
          else table(body, ['รหัสนักศึกษา', 'ชื่อ-นามสกุล', 'สาขา', 'ปี/ภาคเรียน', 'ตำแหน่ง', 'สถานะ', 'สถานที่ปฏิบัติงาน'], result.items.map(row => {
            const location = node('div'); renderWorkLocation(location, row.work_location);
            return [row.student_id, `${row.first_name} ${row.last_name}`, row.major, row.academic_year ? `${row.academic_year} / ${row.semester}` : 'ไม่ระบุ', row.job_title, coopStatuses[row.status], location];
          }), 'คำร้องนักศึกษาที่เชื่อมกับบริษัท');
          const pages = node('div', undefined, 'coop-workspace-pager'); body.append(pages); pager(pages, result, next => drawTab(which, next));
        } catch (error) { if (ticket === detailSerial && sub === subSerial) { body.replaceChildren(); failure(error, body); body.append(button('ลองโหลดอีกครั้ง', () => drawTab(which, currentPage))); } }
      }
      for (const [key, label] of [['info', 'ข้อมูลทั่วไป'], ['jobs', 'ประกาศงาน'], ['students', 'นักศึกษาสหกิจ'], ['recommendations','ความคิดเห็นที่เผยแพร่']]) { const b = button(label, () => drawTab(key)); b.dataset.tab = key; nav.append(b); }
      dialog.footer.append(button('ปิด', () => dialog.close())); if (canManage()) dialog.footer.append(button('แก้ไขข้อมูล', () => editCompany(value.company, opener), true));
      await drawTab(selected);
    } catch (error) { if (ticket === detailSerial) failure(error, dialog.message); }
  }
  function editCompany(company, opener) {
    if (!canManage() || !live()) return;
    actions.close(); dialog.open(company ? 'แก้ไขข้อมูลสถานประกอบการ' : 'เพิ่มสถานประกอบการ', opener, () => { address?.dispose(); address = null; ++detailSerial; });
    const ticket = ++detailSerial;
    const form = node('form', undefined, 'coop-workspace-form'); form.id = `${prefix}-editor`;
    const inputs = {};
    const useCascade = !company || isRecruitAddressPath(company);
    for (const [key, label, max] of [['name', 'ชื่อสถานประกอบการ', 255], ['email', 'อีเมล', 254], ['phone', 'เบอร์โทรศัพท์', 32], ['addressNo', 'เลขที่', 50], ['moo', 'หมู่', 30], ['province', 'จังหวัด', 100], ['district', 'อำเภอ/เขต', 100], ['subdistrict', 'ตำบล/แขวง', 100]]) {
      const group = node('div', undefined, 'recruit-field'), labelNode = node('label', `${label}${key === 'moo' ? '' : ' *'}`), input = node('input'); input.name = key; input.id = `${prefix}-field-${key}`; input.value = company?.[key] || ''; input.maxLength = max; input.required = key !== 'moo';
      input.type = key === 'email' ? 'email' : key === 'phone' ? 'tel' : 'text'; if (key === 'email' && company) input.readOnly = true;
      if (key === 'name') input.minLength = 2; if (key === 'phone') input.minLength = 7;
      labelNode.htmlFor = input.id; group.append(labelNode);
      if (useCascade && ['province', 'district', 'subdistrict'].includes(key)) {
        const wrap = node('div', undefined, 'recruit-province-combobox'); input.autocomplete = 'off'; input.setAttribute('role', 'combobox'); input.setAttribute('aria-autocomplete', 'list'); input.setAttribute('aria-haspopup', 'listbox'); input.setAttribute('aria-expanded', 'false'); input.setAttribute('aria-controls', `${input.id}-options`);
        const toggle = button('⌄'); toggle.tabIndex = -1; toggle.setAttribute('aria-label', `เลือกรายชื่อ${label}`); wrap.append(input, toggle); group.append(wrap);
      } else group.append(input);
      const error = node('p', '', 'recruit-field__error'); error.id = `${input.id}-error`; error.setAttribute('aria-live', 'polite'); input.setAttribute('aria-describedby', error.id); group.append(error); form.append(group); inputs[key] = { input, error };
    }
    dialog.body.append(form, node('p', company ? 'อีเมลอ่านอย่างเดียว ข้อมูลคำร้องเดิมคงเป็นประวัติ' : 'การเพิ่มทะเบียนไม่ยืนยันอีเมล ไม่สร้างประกาศ และไม่ให้สิทธิ์ Magic Link อัตโนมัติ', 'coop-workspace-note'));
    if (!useCascade) dialog.body.append(node('p', 'ที่อยู่เดิมไม่ตรง Dataset จึงรักษาค่าเดิมไว้ให้แก้ไขโดยไม่ล้างข้อมูล', 'coop-workspace-note'));
    if (useCascade) address = mountRecruitAddressSearch(form, { fieldNames: { province: 'province', district: 'district', subdistrict: 'subdistrict' }, popupRoot: dialog.panel });
    const save = node('button', 'บันทึกข้อมูล', 'teacher-button teacher-button--primary'); save.type = 'submit'; save.setAttribute('form', form.id); dialog.footer.append(button('ยกเลิก', () => dialog.close()), save);
    form.addEventListener('input', () => { dialog.dirty = true; for (const { error, input } of Object.values(inputs)) { error.textContent = ''; input.removeAttribute('aria-invalid'); } }); form.addEventListener('change', () => dialog.dirty = true);
    form.addEventListener('submit', async event => {
      event.preventDefault(); address?.refresh(); if (dialog.busy || !live() || !form.reportValidity()) return;
      const values = Object.fromEntries(Object.entries(inputs).filter(([key]) => key !== 'email' || !company).map(([key, { input }]) => [key, input.value.trim()]));
      dialog.busy = true; save.disabled = true; for (const { input } of Object.values(inputs)) input.disabled = true;
      try {
        const result = await api(company ? `/${company.id}` : '', { method: company ? 'PATCH' : 'POST', body: { company: values, ...(company ? { version: company.version } : {}) } });
        if (!live() || ticket !== detailSerial) return;
        dialog.dirty = false; dialog.busy = false; dialog.close(); showToast('บันทึกทะเบียนสถานประกอบการแล้ว', 'success'); if (result.warning) showToast(result.warning, 'warning');
        if (!company) page = 1; await load(); if (live()) await openCompany(result.company.id, 'info', opener);
      } catch (error) {
        if (ticket !== detailSerial) return;
        failure(error, dialog.message);
        for (const item of error.data?.errors || []) { const key = item.path?.replace(/^company\./, ''), entry = inputs[key]; if (entry) { entry.error.textContent = item.message; entry.input.setAttribute('aria-invalid', 'true'); } }
      } finally { if (ticket === detailSerial) { dialog.busy = false; save.disabled = false; for (const { input } of Object.values(inputs)) input.disabled = false; address?.refresh(); } }
    });
  }
  async function openJob(id, opener) {
    actions.close(); dialog.open('รายละเอียดประกาศรับสมัครงาน', opener, () => { ++detailSerial; }); dialog.message.textContent = 'กำลังโหลดรายละเอียด...';
    const ticket = ++detailSerial;
    try {
      const value = await api(`/job-postings/${id}`); if (!live() || ticket !== detailSerial || !dialog.isOpen) return;
      const j = value.job; dialog.message.textContent = ''; grid(dialog.body, [['ตำแหน่งงาน', j.title], ['สถานประกอบการ', value.company.name], ['สถานะ', jobStatuses[j.status]], ['ยืนยันอีเมลชุดประกาศ', value.submission?.verification_status === 'verified' ? 'ยืนยันแล้ว' : 'ยังไม่ยืนยัน'], ['หมวดหมู่', jobCategoryLabel(j.category)], ['จำนวนที่รับ (ไม่ใช่ที่ว่างคงเหลือ)', j.quota], ['ค่าตอบแทน', j.compensation_text], ['วัน/สัปดาห์', j.work_days_per_week], ['รูปแบบการทำงาน', value.workModes.map(row => ({ onsite: 'On-site', work_from_home: 'Work from Home', hybrid: 'Hybrid' })[row.mode]).join(', ')], ['วันที่ส่ง', dateText(j.submitted_at)], ['หมดอายุ', dateText(j.expires_at)], ['รายละเอียด', j.description], ['เหตุผลไม่อนุมัติ', j.rejection_reason]]);
      dialog.body.append(node('h3', 'ประกาศอื่นในชุดการยื่นเดียวกัน'));
      const siblings = value.jobs.filter(row => row.id !== id);
      if (!siblings.length) dialog.body.append(node('p', 'ไม่มีประกาศอื่นในชุดนี้'));
      for (const row of siblings) dialog.body.append(button(`${row.title} · ${jobStatuses[row.status]}`, () => openJob(row.id, opener)));
      dialog.body.append(node('h3', 'ประวัติการพิจารณา')); if (!value.reviews.length) dialog.body.append(node('p', 'ยังไม่มีประวัติการพิจารณา'));
      for (const r of value.reviews) dialog.body.append(node('p', `${r.actor_display_name || (r.staff ? `${r.staff.first_name} ${r.staff.last_name}` : 'เจ้าหน้าที่')} · ${r.actor_role === 'super_admin' ? 'ผู้ดูแลระบบ' : 'เจ้าหน้าที่'} · ${dateText(r.createdAt)} · ${r.decision === 'approve' ? 'อนุมัติ' : 'ไม่อนุมัติ'}${r.reason ? ` · ${r.reason}` : ''}`));
      if (value.review_notice) dialog.body.append(node('p', value.review_notice, 'coop-workspace-note'));
      dialog.footer.append(button('ปิด', () => dialog.close()));
      if (value.can_review) for (const [action, label] of [['reject', 'ไม่อนุมัติ'], ['publish', 'อนุมัติและเผยแพร่']]) {
        const b = button(label, () => {
          if (dialog.busy || dirtyConfirmation) return;
          dirtyConfirmation = showConfirmModal({ title: label, message: `${label}ประกาศ ${j.title}`, parentModal: dialog.parent,
            reasonLabel: action === 'reject' ? 'เหตุผลไม่อนุมัติ (จำเป็น)' : '', returnFocus: b,
            onConfirm: async reason => {
              if (action === 'reject' && !reason?.trim()) throw Error('กรุณาระบุเหตุผล');
              dialog.busy = true;
              try { await api(`/job-postings/${id}/${action}`, { method: 'POST', body: action === 'reject' ? { reason } : {} });
                if (!live() || ticket !== detailSerial) return;
                showToast('บันทึกผลพิจารณาแล้ว', 'success');
              } catch (error) { failure(error, dialog.message); throw error; }
              finally { dialog.busy = false; }
            },
            onClose: () => { dirtyConfirmation = null; queueMicrotask(async () => { if (live() && ticket === detailSerial) { dialog.close(); await load(); if (live()) await openJob(id, opener); } }); },
          });
        }, action === 'publish'); dialog.footer.append(b);
      }
    } catch (error) { if (ticket === detailSerial) failure(error, dialog.message); }
  }
  function apply() { if (busy) return; page = 1; syncTabs(); load(); }
  form.addEventListener('submit', event => { event.preventDefault(); apply(); });
  for (const control of [province, verified, status, category]) control.addEventListener('change', apply);
  target.addEventListener('beforeunload', event => { if (dialog.dirty || dialog.busy) { event.preventDefault(); event.returnValue = ''; } }, { signal: lifecycle.signal });
  function reset() { ++serial; ++detailSerial; disposed = true; active = false; busy = false; data = null; moderationView?.dispose();moderationView=null; lifecycle.abort(); dirtyConfirmation?.(); dirtyConfirmation = null; address?.dispose(); address = null; dialog.dispose(); actions.dispose(); root.replaceChildren(); }
  syncTabs(); controls();
  return { load, dispose: reset, canLeave: () => !dialog.isOpen && !dialog.busy,
    setActive(value, jobs = false) { if (!live()) return; active = value; if (!value) { ++serial; busy = false; data = null; moderationView?.dispose();moderationView=null;results.replaceChildren(); summary.replaceChildren(); pagination.replaceChildren(); actions.close(); return; }
      if (jobs && tab !== 'jobs') { tab = 'jobs'; page = 1; syncTabs(); } load(); },
  };
}
