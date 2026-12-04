import { workspaceUi, dateText } from './coopWorkspaceUi.js';
import { showConfirmModal, showToast } from '../ui/feedback.js';
import '../styles/coop_prerequisite_catalog.css';

// One workspace and API contract for Staff and explicitly scoped Admins.
export function mountEligibilityCriteria({ root, request, getToken, onUnauthorized = () => {} }) {
  const doc = root.ownerDocument, token = getToken(), ui = workspaceUi(doc);
  const { node, button } = ui, hadClass = root.classList.contains('prerequisite-catalog'), hadWorkspaceClass = root.classList.contains('coop-workspace');
  root.classList.add('prerequisite-catalog', 'coop-workspace'); root.tabIndex = -1;
  const dialog = ui.modal(root);
  dialog.panel.classList.add('prerequisite-catalog');
  let disposed = false, busy = false, confirming = false, closeConfirm, serial = 0;
  let programs = [], grades = [], program = '', sets = [], selected = null, courses = [], search = '', filter = '';
  const live = () => !disposed && !!token && getToken() === token;
  const status = item => item.archived_at ? 'เก็บถาวร' : item.is_active ? 'เปิดใช้งาน' : 'ปิดใช้งาน';
  const field = (label, control) => { const wrap = node('label', label); wrap.append(control); return wrap; };
  const input = (type, props = {}) => Object.assign(node('input'), { type, ...props });
  const option = (select, value, label) => { const o = node('option', label); o.value = value; select.append(o); };
  const heading = node('header', undefined, 'criteria-heading'), tabs = node('div', undefined, 'criteria-tabs');
  heading.append(node('h2', 'เกณฑ์การออกสหกิจศึกษา'), node('p', 'เลือกปีและสาขาเพื่อกำหนด GPAX และรายวิชาที่ต้องผ่าน การแก้เกณฑ์ไม่เปลี่ยน Snapshot ของคำร้องเดิม'));
  tabs.setAttribute('role', 'group'); tabs.setAttribute('aria-label', 'สาขาที่ได้รับสิทธิ์');
  const summary = node('div', undefined, 'criteria-summary'), toolbar = node('div', undefined, 'catalog-toolbar');
  const years = node('select'), message = node('p'), content = node('div'); message.setAttribute('aria-live', 'polite');
  toolbar.append(field('ปีการศึกษา / ชุดเกณฑ์', years), button('เพิ่มชุดเกณฑ์', () => editSet(null), true), button('โหลดข้อมูล / สิทธิ์ใหม่', () => load(true)));
  root.replaceChildren(heading, summary, tabs, toolbar, message, content);
  function controls() {
    root.setAttribute('aria-busy', String(busy));
    for (const c of root.querySelectorAll('button,input,select')) c.disabled = busy || confirming || dialog.isOpen || !programs.length || c.dataset.locked === 'true';
    toolbar.lastElementChild.disabled = busy || confirming || dialog.isOpen;
  }
  function error(e) {
    if (!live()) return;
    const text = e.status === 409 ? 'ข้อมูลเปลี่ยนหรือซ้ำ กรุณาปิดหน้าต่างแล้วโหลดเกณฑ์ล่าสุด ร่างยังอยู่ให้ตรวจสอบ' : e.message || 'ดำเนินการไม่สำเร็จ กรุณาลองใหม่';
    message.textContent = text; message.setAttribute('role', 'alert'); if (dialog.isOpen) dialog.message.textContent = text;
    showToast(text, 'error');
    if ([401, 403].includes(e.status)) { programs = []; sets = []; courses = []; selected = null;
      dialog.dirty = false; dialog.busy = false; dialog.close(); render(); onUnauthorized(e); }
  }
  function confirm(title, text, action) {
    if (busy || confirming || dialog.isOpen || !live()) return;
    confirming = true; controls();
    closeConfirm = showConfirmModal({ title, message: text, fallbackFocus: root, onConfirm: async () => { confirming = false; if (live()) await action(); },
      onClose: () => { confirming = false; closeConfirm = undefined; controls(); } });
  }
  async function load(permissions = false) {
    if (!live() || busy || dialog.isOpen || confirming) return;
    busy = true; const ticket = ++serial; controls(); message.textContent = 'กำลังโหลดเกณฑ์...';
    try {
      if (permissions) {
        const { data } = await request('/permissions'); if (!live() || ticket !== serial) return;
        if (!Array.isArray(data.grade_options) || data.default_minimum_grade !== 'C' || data.grade_options.length !== 5 || data.grade_options.some(g => !['A', 'B+', 'B', 'C+', 'C'].includes(g))) throw Error('ตัวเลือกเกรดขั้นต่ำยังไม่พร้อม');
        programs = data.programs; grades = data.grade_options; if (!programs.includes(program)) program = programs[0] || '';
      }
      if (!programs.length) { selected = null; sets = []; courses = []; render(); message.textContent = 'ยังไม่มีสิทธิ์จัดการเกณฑ์ IT / INE กรุณาติดต่อผู้ดูแลสิทธิ์'; return; }
      const { data } = await request('?' + new URLSearchParams({ program })); if (!live() || ticket !== serial) return;
      sets = data.sets; const next = sets.find(s => s.id === selected?.id) || sets[0];
      if (next) { const detail = await request('/' + encodeURIComponent(next.id)); if (!live() || ticket !== serial) return; selected = detail.data.set; courses = detail.data.courses; }
      else { selected = null; courses = []; }
      render(); message.textContent = 'GPAX ใช้ > แบบเคร่งครัด · ขั้นต่ำรายวิชา C ขึ้นไป · การลบเก็บเป็นประวัติ';
      message.setAttribute('role', 'status');
    } catch (e) { error(e); }
    finally { if (live() && ticket === serial) { busy = false; controls(); } }
  }
  async function mutate(path, method, body) {
    if (busy || !live()) return false;
    busy = true; dialog.busy = true; controls();
    dialog.panel.querySelectorAll('input,select,button').forEach(c => { c.disabled = true; });
    try {
      const { data } = await request(path, { method, body }); if (!live()) return false;
      selected = data.set || selected; dialog.dirty = false; dialog.busy = false; dialog.close();
      showToast('บันทึกข้อมูลแล้ว', 'success'); busy = false; await load(); return true;
    } catch (e) { error(e); return false; }
    finally { if (live()) { busy = false; dialog.busy = false; dialog.panel.querySelectorAll('input,select,button').forEach(c => { c.disabled = false; }); controls(); } }
  }
  function editableButton(label, action, primary = false) {
    const b = button(label, action, primary); b.dataset.locked = String(!!selected?.archived_at); return b;
  }
  function render() {
    tabs.replaceChildren(); years.replaceChildren(); summary.replaceChildren(); content.replaceChildren();
    for (const p of programs) { const b = button(p, () => { program = p; selected = null; search = filter = ''; load(); }); b.setAttribute('aria-pressed', String(p === program)); tabs.append(b); }
    for (const s of sets) option(years, s.id, `${s.academic_year} · ${status(s)} · v${s.revision}`);
    if (!sets.length) option(years, '', 'ยังไม่มีชุดเกณฑ์'); years.value = selected?.id || '';
    for (const [label, value] of [['ชุดเกณฑ์ในสาขา', sets.length], ['เปิดใช้งาน', sets.filter(s => s.is_active).length], ['รายวิชาในชุดที่เลือก', courses.length], ['วิชาที่ใช้งาน', courses.filter(c => c.is_active && !c.archived_at).length]]) {
      const card = node('article', undefined, 'criteria-stat'); card.append(node('span', label), node('strong', String(value))); summary.append(card);
    }
    if (!selected) { content.append(node('p', 'เริ่มต้นด้วยการเพิ่มชุดเกณฑ์ เลือกปีการศึกษาที่ถูกต้องและคัดลอกรายวิชาเดิมได้', 'criteria-empty')); return; }
    const set = selected, card = node('section', undefined, 'criteria-gpax');
    const badge = node('span', status(set), 'criteria-badge'); badge.dataset.status = set.archived_at ? 'archived' : set.is_active ? 'active' : 'inactive';
    card.append(node('h3', `${set.program} · ปีการศึกษา ${set.academic_year}`), badge,
      node('strong', `GPAX > ${set.gpax_threshold}`, 'criteria-threshold'), node('p', `Revision ${set.revision} · ตรวจรายวิชาแยกกัน ไม่เฉลี่ยเกรดข้ามวิชา`),
      editableButton('แก้ไขชุดเกณฑ์', () => editSet(set)), editableButton('เก็บชุดเกณฑ์ถาวร', () => confirm('เก็บชุดเกณฑ์ถาวร', 'ปิดใช้งานชุดเกณฑ์นี้ เก็บรายวิชาและ Snapshot ของคำร้องเดิมไว้ ไม่ลบ Academic Period', () => mutate('/' + set.id, 'DELETE', { expected_revision: set.revision }))),
      button('ประวัติการเปลี่ยนแปลง', () => history(set)));
    content.append(card);
    const tools = node('div', undefined, 'catalog-toolbar'), q = input('search', { value: search, placeholder: 'รหัสหรือชื่อรายวิชา', maxLength: 255 }), f = node('select');
    for (const [v, label] of [['', 'ทุกสถานะ'], ['active', 'เปิดใช้งาน'], ['inactive', 'ปิดใช้งาน'], ['archived', 'เก็บถาวร']]) option(f, v, label); f.value = filter;
    tools.append(field('ค้นหารายวิชา', q), field('สถานะรายวิชา', f), editableButton('เพิ่มรายวิชา', () => editCourse(null), true)); content.append(tools);
    const matched = node('p'); matched.setAttribute('aria-live', 'polite');
    const table = node('div', undefined, 'catalog-table-wrap'); content.append(matched, table);
    const draw = () => {
      table.replaceChildren();
      const rows = courses.filter(c => `${c.course_code} ${c.course_name} ${c.english_name || ''}`.toLocaleLowerCase().includes(search.toLocaleLowerCase()) && (!filter || (c.archived_at ? 'archived' : c.is_active ? 'active' : 'inactive') === filter));
      matched.textContent = `แสดง ${rows.length} จาก ${courses.length} รายวิชา · เปิดใช้งาน ${courses.filter(c => c.is_active && !c.archived_at).length} วิชา`;
      ui.table(table, ['รหัสวิชา', 'ชื่อรายวิชา', 'ขั้นต่ำ', 'สถานะ', 'จัดการ'], rows.map(c => {
        const actions = node('div', undefined, 'criteria-actions');
        if (!c.archived_at) actions.append(editableButton('แก้ไข', () => editCourse(c)),
          editableButton(c.is_active ? 'ปิดใช้งาน' : 'เปิดใช้งาน', () => confirm('เปลี่ยนสถานะรายวิชา', c.course_code + ' ' + c.course_name, () => mutate(`/${set.id}/courses/${c.id}`, 'PATCH', { expected_revision: set.revision, is_active: !c.is_active }))),
          editableButton('เก็บถาวร', () => confirm('เก็บรายวิชาถาวร', 'ปิดใช้งานและเก็บประวัติ ' + c.course_code, () => mutate(`/${set.id}/courses/${c.id}`, 'DELETE', { expected_revision: set.revision }))));
        return [c.course_code, `${c.course_name}${c.english_name ? ' / ' + c.english_name : ''}`, c.minimum_grade, status(c), actions];
      }), `รายวิชา ${program} ปี ${set.academic_year}`);
      if (!rows.length) table.append(node('p', courses.length ? 'ไม่พบวิชาตรงกับตัวกรอง' : 'ยังไม่มีรายวิชาในชุดเกณฑ์นี้', 'criteria-empty'));
      controls();
    };
    q.addEventListener('input', () => { search = q.value.trim(); draw(); }); f.addEventListener('change', () => { filter = f.value; draw(); }); draw();
  }
  function openForm(title) {
    if (!live() || busy || dialog.isOpen) return null;
    dialog.open(title, doc.activeElement, controls); controls();
    const form = node('form'), fields = node('div', undefined, 'catalog-fields'); form.append(fields); dialog.body.append(form);
    form.addEventListener('input', () => { dialog.dirty = true; });
    const save = node('button', 'บันทึก', 'teacher-button teacher-button--primary'); save.type = 'submit'; form.append(save);
    return { form, fields, save };
  }
  function editSet(set) {
    const view = openForm(set ? 'แก้ไขชุดเกณฑ์' : 'เพิ่มชุดเกณฑ์รายปี'); if (!view) return;
    const { form, fields, save } = view;
    const year = input('number', { value: set?.academic_year || '', min: '1', max: '9999', step: '1', required: true }); fields.append(field('ปีการศึกษา', year));
    if (set) {
      const gpax = input('number', { value: set.gpax_threshold, min: '0', max: '4', step: '.01', required: true }), active = input('checkbox', { checked: set.is_active });
      fields.append(field('GPAX ต้องมากกว่า (>)', gpax), field('เปิดใช้งานชุดเกณฑ์', active));
      form.addEventListener('submit', e => { e.preventDefault(); if (form.reportValidity()) mutate('/' + set.id, 'PATCH', { academic_year: Number(year.value), gpax_threshold: gpax.value, is_active: active.checked, expected_revision: set.revision }); });
    } else {
      const copy = node('select'), preview = node('div', undefined, 'criteria-copy-preview'); let copyRevision = null, ticket = 0;
      option(copy, '', 'ไม่คัดลอก'); option(copy, 'legacy', 'Legacy ของสาขานี้ — ขั้นต่ำ C');
      for (const s of sets) option(copy, s.id, `${s.academic_year} · ${status(s)} · v${s.revision}`);
      fields.append(field('คัดลอกรายวิชาจาก', copy)); fields.after(preview);
      copy.addEventListener('change', async () => {
        const current = ++ticket; copyRevision = null; preview.replaceChildren(); save.disabled = !!copy.value;
        if (!copy.value) { dialog.busy = false; return; }
        preview.append(node('p', 'กำลังโหลดตัวอย่าง...')); dialog.busy = true;
        try {
          const result = await request('/copy-preview?' + new URLSearchParams({ program, source: copy.value }));
          if (!live() || current !== ticket || !dialog.isOpen) return;
          copyRevision = result.data.revision;
          preview.replaceChildren();
          ui.table(preview, ['รหัส', 'รายวิชา', 'ขั้นต่ำ', 'สถานะ'], result.data.courses.map(c => [c.course_code, c.course_name, c.minimum_grade, c.is_active ? 'เปิดใช้งาน' : 'ปิดใช้งาน']), 'ตัวอย่างก่อนคัดลอก');
          preview.prepend(node('p', `คัดลอก ${result.data.courses.length} วิชา · ไม่แก้ Legacy และไม่กำหนดปีให้ข้อมูลเดิม`));
          save.disabled = false;
        } catch (e) { if (current === ticket) { preview.replaceChildren(node('p', 'โหลดตัวอย่างไม่สำเร็จ กรุณาเลือกต้นทางใหม่')); error(e); } }
        finally { if (current === ticket) dialog.busy = false; }
      });
      form.addEventListener('submit', e => { e.preventDefault(); if (!form.reportValidity() || copy.value && !copyRevision) return;
        mutate('', 'POST', { program, academic_year: Number(year.value), copy_from: copy.value || null, copy_revision: copyRevision }); });
    }
    year.focus();
  }
  function editCourse(course) {
    if (selected?.archived_at) return;
    const view = openForm(course ? 'แก้ไขรายวิชา' : 'เพิ่มรายวิชา'); if (!view) return;
    const { form, fields } = view, set = selected;
    const code = input('text', { value: course?.course_code || '', pattern: '[0-9]{9}', maxLength: 9, required: true }); code.inputMode = 'numeric';
    const name = input('text', { value: course?.course_name || '', maxLength: 255, required: true }), english = input('text', { value: course?.english_name || '', maxLength: 255 });
    const grade = node('select'), order = input('number', { value: course?.display_order || 0, min: 0, max: 10000, step: 1, required: true }), active = input('checkbox', { checked: course?.is_active ?? true });
    for (const g of grades) option(grade, g, g); grade.value = course?.minimum_grade || 'C'; grade.required = true;
    fields.append(field('รหัสรายวิชา 9 หลัก', code), field('ชื่อรายวิชา', name), field('ชื่อภาษาอังกฤษ (ไม่บังคับ)', english), field('เกรดขั้นต่ำ C ขึ้นไป', grade), field('ลำดับแสดงผล', order), field('เปิดใช้งานรายวิชา', active));
    form.addEventListener('submit', e => { e.preventDefault(); if (!form.reportValidity()) return;
      mutate(`/${set.id}/courses${course ? '/' + course.id : ''}`, course ? 'PATCH' : 'POST', { expected_revision: set.revision, course_code: code.value.trim(), course_name: name.value.trim(), english_name: english.value.trim() || null, minimum_grade: grade.value, display_order: Number(order.value), is_active: active.checked }); });
    code.focus();
  }
  async function history(set) {
    if (!live() || busy || dialog.isOpen) return;
    dialog.open('ประวัติการเปลี่ยนแปลง · ' + set.academic_year, doc.activeElement, controls); controls(); dialog.busy = true;
    dialog.message.textContent = 'กำลังโหลดประวัติ...';
    try {
      const result = await request(`/${set.id}/history`); if (!live() || !dialog.isOpen) return;
      dialog.message.textContent = 'ประวัติล่าสุดไม่เกิน ' + result.data.limit + ' รายการ · ไม่แก้ไขประวัติย้อนหลัง';
      const list = node('ol', undefined, 'criteria-history');
      for (const event of result.data.events) {
        const item = node('li'), changes = event.changes || {};
        item.append(node('strong', changes.operation || 'แก้ไขเกณฑ์'), node('p', `${dateText(event.createdAt)} · ${event.actor_type} · ${event.actor_id}`));
        const details = node('details'); details.append(node('summary', 'ข้อมูลก่อน / หลัง'), node('pre', JSON.stringify({ before: changes.before, after: changes.after }, null, 2))); item.append(details); list.append(item);
      }
      if (!result.data.events.length) list.append(node('li', 'ยังไม่มีประวัติ')); dialog.body.append(list);
    } catch (e) { error(e); } finally { dialog.busy = false; }
  }
  years.addEventListener('change', () => { selected = sets.find(s => s.id === years.value) || null; search = filter = ''; load(); });
  const beforeUnload = e => { if (live() && dialog.dirty) { e.preventDefault(); e.returnValue = ''; } };
  const sessionChanged = () => { if (!live()) dispose(); };
  function dispose() { if (disposed) return; disposed = true; ++serial; closeConfirm?.(); dialog.dispose(); doc.defaultView.removeEventListener('beforeunload', beforeUnload); doc.defaultView.removeEventListener('storage', sessionChanged); root.replaceChildren(); if (!hadClass) root.classList.remove('prerequisite-catalog'); if (!hadWorkspaceClass) root.classList.remove('coop-workspace'); }
  doc.defaultView.addEventListener('beforeunload', beforeUnload); doc.defaultView.addEventListener('storage', sessionChanged);
  return { load: () => load(true), setActive(value) { if (value) return load(true); }, canLeave: () => !busy && !confirming && !dialog.isOpen, dispose };
}
