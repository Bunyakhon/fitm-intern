import { workspaceUi, coopStatuses } from './coopWorkspaceUi.js';
import { mountTeacherSearchToolbar } from './teacherSearchToolbar.js';
import { mountTeacherListView } from './teacherListView.js';
import { academicPeriodText, studentIdentity } from './teacherListView.js';
import { renderWorkLocation } from './workLocationView.js';
import {renderRecommendationSummary,mountPublishedRecommendations} from './recommendationView.js';

let instance = 0;
export function mountCoopSearch({ root, request, getToken, onUnauthorized = () => {} }) {
  const document = root.ownerDocument, ui = workspaceUi(document), { node, button, grid, table, pager } = ui, token = getToken();
  let disposed = false, active = false, serial = 0, detailSerial = 0, busy = false, tab = 'students', page = 1, data = null;
  const live = () => !disposed && !!token && getToken() === token;
  root.classList.add('coop-workspace'); root.replaceChildren(node('h1', 'ค้นหาข้อมูลสหกิจศึกษา'), node('p', 'ค้นหานักศึกษาและสถานประกอบการตามขอบเขตสิทธิ์ · อ่านอย่างเดียว'));
  const cards = node('div', undefined, 'coop-workspace-summary'), tabs = node('div', undefined, 'coop-workspace-tabs'), statusLabel = node('label', 'สถานะคำร้อง'), status = node('select');
  for (const [value, label] of [['', 'ทุกสถานะ'], ...Object.entries(coopStatuses)]) { const option = node('option', label); option.value = value; status.append(option); } statusLabel.append(status);
  const message = node('p'); message.setAttribute('role', 'status'); message.setAttribute('aria-live', 'polite'); message.id = `t03-result-${++instance}`;
  const rows = node('div'), pages = node('div', undefined, 'coop-workspace-pager'), anchor = node('div'); anchor.id = `t03-anchor-${instance}`;
  root.append(cards, node('p', 'รายการเก่าที่ไม่มี Company ID จะแสดงเป็นประวัติแยกตามคำร้อง และไม่นับเป็นทะเบียนบริษัท', 'coop-workspace-note'), tabs, statusLabel, anchor, message, rows, pages);
  const dialog = ui.modal(root);
  let listView;
  const toolbar = mountTeacherSearchToolbar({ document, anchor, status, placeholder: 'ชื่อ / รหัสนักศึกษา / บริษัท / ตำแหน่ง / จังหวัด', onApply: () => { page = 1; load(); }, pageSize: () => listView?.pageSize || 10 });
  listView = mountTeacherListView({ document, summary: toolbar.summary, menu: `coop-search`, label: 'ผลการค้นหาสหกิจศึกษา', onChange: draw,
    onSort: () => { page = 1; load(); }, onPageSize: () => { page = 1; load(); } });
  const retry = button('ลองโหลดอีกครั้ง', () => load()); retry.hidden = true; message.after(retry);
  const tabButtons = new Map();
  for (const [value, label] of [['students', 'ค้นหานักศึกษาสหกิจศึกษา'], ['companies', 'ค้นหาสถานประกอบการ']]) {
    const b = button(label, () => { if (busy) return; tab = value; page = 1; syncTabs(); load(); }); b.setAttribute('role', 'tab'); tabs.append(b); tabButtons.set(value, b);
  }
  tabs.setAttribute('role', 'tablist'); tabs.setAttribute('aria-label', 'ประเภทข้อมูลสหกิจศึกษา');
  function syncTabs() { for (const [value, b] of tabButtons) b.setAttribute('aria-selected', String(value === tab)); }
  function query(extra = {}) { return { ...toolbar.query(), status: status.value, sort: listView.sort, page_size: listView.pageSize, ...extra }; }
  async function api(path) { return (await request(path)).data; }
  function failure(error, destination = message) {
    if (!live() || [401, 403].includes(error.status)) { dispose(); onUnauthorized(error); return; }
    destination.textContent = error.message || 'โหลดข้อมูลไม่สำเร็จ กรุณาลองใหม่'; destination.setAttribute('role', 'alert');
  }
  function controls() { toolbar.setBusy(busy || !live()); toolbar.setLoading(busy); listView.setBusy(busy || !live()); for (const b of tabButtons.values()) b.disabled = busy || !live(); }
  async function load() {
    if (!active || !live() || busy) return;
    const ticket = ++serial; busy = true; data = null; controls(); rows.replaceChildren(); pages.replaceChildren(); retry.hidden = true;
    message.textContent = 'กำลังค้นหา...'; toolbar.loading(); cards.replaceChildren(node('p', 'กำลังโหลดภาพรวม...'));
    try {
      const [result, summary] = await Promise.all([api(`/${tab}?${new URLSearchParams(query({ page }))}`), api('/summary')]);
      if (!live() || ticket !== serial) return;
      data = result; page = result.pagination.page; cards.replaceChildren();
      for (const [key, label] of [['students', 'นักศึกษาในขอบเขตสิทธิ์'], ['companies', 'ทะเบียนบริษัทที่เกี่ยวข้อง'], ['in_progress', 'กำลังปฏิบัติงาน']]) { const card = node('article', label); card.append(node('strong', summary[key])); cards.append(card); }
      toolbar.update(result); message.textContent = tab === 'students' ? 'แสดงแยกตามคำร้องและปี/ภาคเรียนเดียวกัน · ภาพรวมนับนักศึกษาไม่ซ้ำ' : 'บริษัทเชื่อมด้วย Company ID · ประวัติที่ไม่มี ID แยกตามคำร้อง';
      draw();
    } catch (error) { if (ticket === serial && live()) { cards.replaceChildren(); failure(error); retry.hidden = false; } }
    finally { if (ticket === serial) { busy = false; controls(); } }
  }
  const period = row => academicPeriodText({ academicPeriod: { academic_year: row.academic_year, semester: row.semester } });
  function draw() {
    rows.replaceChildren(); pages.replaceChildren(); if (!data) return;
    if (!data.items.length) rows.append(node('p', 'ไม่พบข้อมูลตามเงื่อนไข'));
    else if (listView.view === 'table') {
      const cells = data.items.map(row => {
        const detail = button('ดูรายละเอียด', () => tab === 'students' ? openStudent(row, detail) : openCompany(row.company_key, detail));
        return tab === 'students' ? [row.student_id, studentIdentity(document, `${row.first_name} ${row.last_name}`, row.student_id), row.major, period(row), row.company_name, row.job_title, coopStatuses[row.status] || 'ไม่มีคำร้อง', detail]
          : [row.company_name, row.province, String(row.students), row.job_titles, row.historical_snapshot ? 'ประวัติตามคำร้อง' : 'ทะเบียนบริษัท', detail];
      });
      table(rows, tab === 'students' ? ['รหัสนักศึกษา', 'ชื่อ-นามสกุล', 'สาขา', 'ปี/ภาคเรียน', 'สถานประกอบการ', 'ตำแหน่ง', 'สถานะ', 'รายละเอียด'] : ['สถานประกอบการ', 'จังหวัด', 'นักศึกษาใน Scope', 'ตำแหน่ง', 'แหล่งข้อมูล', 'รายละเอียด'], cells, 'ผลการค้นหาสหกิจศึกษา');
    } else {
      const list = node('div', undefined, 'coop-workspace-cards');
      for (const row of data.items) {
        const card = node('article'), detail = button('ดูรายละเอียด', () => tab === 'students' ? openStudent(row, detail) : openCompany(row.company_key, detail));
        card.append(node('h2', tab === 'students' ? `${row.first_name} ${row.last_name}` : row.company_name));
        if (tab === 'students') card.append(node('p', `${row.student_id} · ${row.major} · ${period(row)}`), node('p', row.company_name || 'ไม่ระบุสถานประกอบการ'), node('p', row.job_title || 'ไม่ระบุตำแหน่ง'), node('p', coopStatuses[row.status] || 'ไม่มีคำร้อง'));
        else card.append(node('p', row.province || 'ไม่ระบุจังหวัด'), node('p', `${row.students} นักศึกษาในขอบเขตสิทธิ์`), node('p', row.job_titles || 'ไม่ระบุตำแหน่ง'), node('p', row.historical_snapshot ? 'ประวัติตามคำร้อง ไม่มี Company ID' : 'ทะเบียนสถานประกอบการ'));
        card.append(detail); list.append(card);
      } rows.append(list);
    }
    pager(pages, data, next => { page = next; load(); });
  }
  async function openStudent(row, opener) {
    dialog.open('รายละเอียดนักศึกษาสหกิจศึกษา', opener, () => ++detailSerial); const ticket = ++detailSerial; dialog.message.textContent = 'กำลังโหลดรายละเอียด...';
    try {
      const result = await api(`/students/${row.student_uuid}${row.request_id ? `?${new URLSearchParams({ request_id: row.request_id })}` : ''}`);
      if (!live() || ticket !== detailSerial || !dialog.isOpen) return;
      dialog.message.textContent = ''; const s = result.student, nav = node('div', undefined, 'coop-workspace-tabs'), body = node('div');
      dialog.body.append(node('h3', `${s.first_name} ${s.last_name}`), nav, body);
      const sections = { general: [['รหัสนักศึกษา', s.student_id], ['ชื่อ-นามสกุล', `${s.first_name} ${s.last_name}`], ['สาขา', s.major], ['ที่ปรึกษาชั้นเรียน', s.class_advisor], ['ที่ปรึกษาโครงการ/นิเทศ', s.project_advisor]],
        company: [['ชื่อบริษัทปัจจุบัน', s.company_name], ['ชื่อบริษัทตามคำร้อง', s.snapshot_company_name], ['จังหวัด', s.province], ['โทรศัพท์', s.company_phone], ['อีเมล', s.company_email], ['ที่อยู่', s.company_address], ['ตำแหน่ง', s.job_title]],
        placement: [['ปี/ภาคเรียน', period(s)], ['สถานะ', coopStatuses[s.status]], ['ช่วงปฏิบัติงาน', s.work_start_date && s.work_end_date ? `${s.work_start_date} – ${s.work_end_date}` : null]] };
      function show(which) { body.replaceChildren(); if (which === 'location') renderWorkLocation(body, result.work_location); else grid(body, sections[which]); for (const b of nav.querySelectorAll('button')) b.setAttribute('aria-pressed', String(b.dataset.tab === which)); }
      for (const [key, label] of [['general', 'ข้อมูลทั่วไป'], ['company', 'สถานประกอบการ'], ['placement', 'ข้อมูลการฝึกงาน'], ['location', 'สถานที่ปฏิบัติงาน']]) { const b = button(label, () => show(key)); b.dataset.tab = key; nav.append(b); }
      show('general'); dialog.body.append(node('p', result.notice, 'coop-workspace-note'));
      if (s.company_key) dialog.footer.append(button('ดูข้อมูลสถานประกอบการ', () => openCompany(s.company_key, opener)));
      dialog.footer.append(button('ปิด', () => dialog.close()));
    } catch (error) { if (ticket === detailSerial) failure(error, dialog.message); }
  }
  async function openCompany(key, opener) {
    dialog.open('รายละเอียดสถานประกอบการในขอบเขตสิทธิ์', opener, () => ++detailSerial); const ticket = ++detailSerial;
    const appliedQuery = query(); let subSerial = 0;
    async function roster(currentPage = 1) {
      const sub = ++subSerial; dialog.message.textContent = 'กำลังโหลดรายละเอียด...';
      try {
        const result = await api(`/companies/${encodeURIComponent(key)}?${new URLSearchParams({ ...appliedQuery, page: currentPage })}`);
        if (!live() || ticket !== detailSerial || sub !== subSerial || !dialog.isOpen) return;
        dialog.body.replaceChildren(dialog.message); dialog.message.textContent = ''; dialog.footer.replaceChildren();
        const c = result.company; grid(dialog.body, [['สถานประกอบการ', c.company_name], ['จังหวัด', c.province], ['โทรศัพท์', c.company_phone], ['อีเมล', c.company_email], ['ที่อยู่', c.company_address]]);
        dialog.body.append(node('p', result.notice, 'coop-workspace-note'));
        if (result.recommendations) {const summary=node('section');renderRecommendationSummary(summary,result.recommendations);dialog.body.append(summary);
          if(c.company_id)dialog.body.append(button('อ่านความคิดเห็นที่เผยแพร่',()=>{dialog.body.replaceChildren();const published=node('section');dialog.body.append(published);mountPublishedRecommendations({root:published,request:api,path:`/companies/${encodeURIComponent(key)}/recommendations`,live:()=>live()&&ticket===detailSerial&&dialog.isOpen});}));}
        table(dialog.body, ['รหัสนักศึกษา', 'ชื่อ-นามสกุล', 'ปี/ภาคเรียน', 'ตำแหน่ง', 'ช่วงปฏิบัติงาน', 'สถานะ', 'รายละเอียด'], result.items.map(s => [s.student_id, `${s.first_name} ${s.last_name}`, period(s), s.job_title, s.work_start_date ? `${s.work_start_date} – ${s.work_end_date}` : null, coopStatuses[s.status], button('ดูรายละเอียด', () => openStudent(s, opener))]), 'นักศึกษาตามขอบเขตสิทธิ์');
        const p = node('div', undefined, 'coop-workspace-pager'); dialog.body.append(p); pager(p, result, next => roster(next)); dialog.footer.append(button('ปิด', () => dialog.close()));
      } catch (error) { if (ticket === detailSerial && sub === subSerial) { failure(error, dialog.message); dialog.footer.replaceChildren(button('ลองโหลดอีกครั้ง', () => roster(currentPage))); } }
    }
    await roster();
  }
  function dispose() { disposed = true; active = false; ++serial; ++detailSerial; dialog.dispose(); root.replaceChildren(); }
  syncTabs(); controls();
  return { load, dispose, setActive(value) { active = value; if (!value) { ++serial; busy = false; data = null; rows.replaceChildren(); pages.replaceChildren(); cards.replaceChildren(); toolbar.loading(); } else load(); }, canLeave: () => !dialog.isOpen };
}
