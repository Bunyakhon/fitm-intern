import * as api from '../api/coopActivities.api.js';
import { roleSessionStorage } from '../auth/roleAuthStorage.js';
import { getCurrentStaff } from '../api/staffDocuments.api.js';
import { showConfirmModal, showToast, setButtonLoading } from '../ui/feedback.js';
import { bangkokLocal, monthRange, calendarDays, node, renderActivity, statusLabels, activityDate, shiftCalendarMonth } from './coopActivityView.js';
export function mountCoopActivities({ document, container, staff = false, services = api, confirm = showConfirmModal, toast = showToast, loading = setButtonLoading, storage = staff ? roleSessionStorage : localStorage } = {}) {
  if (!container) return;
  container.classList.add('activity-widget');
  container.innerHTML = `<div class="teacher-heading"><div><${staff ? 'h1 tabindex="-1"' : 'h2'}>ปฏิทินกิจกรรม</${staff ? 'h1' : 'h2'}><p>กิจกรรมสหกิจศึกษา · วันเวลาประเทศไทย (Asia/Bangkok)</p></div><div class="activity-header-actions">${staff ? '<button id="activityNew" type="button" class="teacher-button teacher-button--primary"><i class="fa-solid fa-plus" aria-hidden="true"></i>สร้างกิจกรรม</button>' : ''}</div></div>
    <form id="activityFilters" class="activity-filters"><label>ค้นหากิจกรรม<input id="activitySearch" maxlength="100"></label><label>ประเภท<select id="activityCategory"><option value="">ทุกประเภท</option><option value="orientation">ปฐมนิเทศ</option><option value="training">อบรม</option><option value="presentation">นำเสนอ</option><option value="other">อื่น ๆ</option></select></label><label>สถานะ<select id="activityStatus"><option value="">ทุกสถานะ</option>${staff ? '<option value="draft">ร่าง</option>' : ''}<option value="published">เผยแพร่</option><option value="canceled">ยกเลิก</option></select></label><label>รูปแบบ<select id="activityView"><option value="month">รายเดือน</option><option value="list">รายการตามเวลา</option></select></label><label id="activityMonthLabel">เลือกเดือน (ค.ศ.)<input id="activityMonth" type="month" required></label><label id="activityFromLabel" hidden>รายการตั้งแต่<input id="activityFrom" type="date"></label><label id="activityToLabel" hidden>ถึงวันที่<input id="activityTo" type="date"></label><button class="teacher-button" type="submit">ค้นหา</button></form>
    <div class="activity-calendar-card"><nav id="activityMonthNavigation" class="activity-month-navigation" aria-label="เปลี่ยนเดือน"><strong id="activityMonthTitle" aria-live="polite"></strong><div class="activity-month-actions"><button id="activityMonthPrev" type="button" aria-label="เดือนก่อนหน้า"><i class="fa-solid fa-chevron-left" aria-hidden="true"></i></button><button id="activityMonthNext" type="button" aria-label="เดือนถัดไป"><i class="fa-solid fa-chevron-right" aria-hidden="true"></i></button><button id="activityToday" type="button">วันนี้</button></div></nav><div class="activity-legend" aria-label="คำอธิบายสถานะกิจกรรม">${(staff ? ['draft','published','canceled'] : ['published','canceled']).map(status => `<span class="activity-status" data-status="${status}">${statusLabels[status]}</span>`).join('')}</div><p id="activityMessage" role="status" aria-live="polite"></p><button id="activityRetry" type="button" hidden>ลองอีกครั้ง</button><div id="activityResults"></div><div class="activity-paging" hidden><button id="activityPrev" type="button">ก่อนหน้า</button><span id="activityPage"></span><button id="activityNext" type="button">ถัดไป</button></div></div>
    <section id="activityDetail" aria-labelledby="activityDetailHeading" hidden><h2 id="activityDetailHeading" tabindex="-1">รายละเอียดกิจกรรม</h2><button id="activityClose" type="button">ปิดรายละเอียด</button><div id="activityDetailBody"></div><div id="activityActions"></div><div id="activityHistory"></div></section>
    ${staff ? `<form id="activityForm" class="activity-form" hidden><h2 id="activityFormHeading" tabindex="-1">สร้างกิจกรรม</h2><p>รายละเอียด สถานที่ และลิงก์ประชุมจะปรากฏให้นักศึกษาเมื่อเผยแพร่</p><label class="activity-field-wide">ชื่อกิจกรรม<input name="title" maxlength="200" required></label><label class="activity-field-wide">รายละเอียด<textarea name="description" maxlength="10000" rows="3"></textarea></label><label>ประเภท<select name="category"><option value="orientation">ปฐมนิเทศ</option><option value="training">อบรม</option><option value="presentation">นำเสนอ</option><option value="other">อื่น ๆ</option></select></label><label>เริ่ม (Asia/Bangkok)<input name="starts_at" type="datetime-local" required></label><label>สิ้นสุด (Asia/Bangkok)<input name="ends_at" type="datetime-local" required></label><label>สถานที่<input name="location" maxlength="500"></label><label>ลิงก์ประชุม (https)<input name="meeting_url" type="url" maxlength="1000"></label><label class="activity-field-wide">บันทึกภายในเจ้าหน้าที่<textarea name="internal_notes" maxlength="5000" rows="3"></textarea></label><label>สถานะ<select name="status"><option value="draft">ร่าง</option><option value="published">เผยแพร่</option></select></label><label class="activity-field-wide" id="activityReasonLabel" hidden>เหตุผลแก้ไข<textarea name="reason" maxlength="2000"></textarea></label><div class="activity-form-actions"><button id="activitySave" type="submit" class="teacher-button">บันทึกกิจกรรม</button><button id="activityDiscard" type="button">ปิดแบบฟอร์ม</button></div></form>` : ''}`;
  const get = id => container.querySelector(`#${id}`), tokenKey = staff ? 'staffToken' : 'token', token = storage.getItem(tokenKey), live = () => !!token && storage.getItem(tokenKey) === token;
  let busy = false, modal = false, offset = 0, total = 0, current = null, editing = null, creationKey = null, authorized = !staff, retryAction = refresh;
  get('activityMonth').value = bangkokLocal(new Date()).slice(0,7);
  const say = message => { get('activityMessage').textContent = message; };
  function controls() { for (const el of container.querySelectorAll('button,input,select,textarea')) el.disabled = busy || modal || !live() || !authorized; get('activityPrev').disabled ||= offset === 0; get('activityNext').disabled ||= offset+20 >= total; }
  function handle(error, retry = refresh) {
    retryAction = retry; get('activityRetry').hidden = [401,403].includes(error.status); get('activityRetry').textContent = error.status === 409 ? 'โหลดรายละเอียดล่าสุด' : 'ลองอีกครั้ง';
    if ([401,403].includes(error.status)) { authorized = false; get('activityResults').replaceChildren(); closeDetail(); get('activityDetailBody').replaceChildren(); get('activityHistory').replaceChildren(); if (staff) { get('activityForm').hidden = true; get('activityForm').reset(); } editing = null; creationKey = null; }
    say(error.message || 'โหลดกิจกรรมไม่สำเร็จ'); toast(error.message || 'ดำเนินการไม่สำเร็จ','error');
  }
  const button = (label, action, intent) => { const el = node(document,'button',label,'teacher-button'); el.type = 'button'; if (staff && intent) el.dataset.intent = intent; el.addEventListener('click',action); return el; };
  function closeDetail() { current = null; get('activityDetail').hidden = true; get('activityActions').replaceChildren(); }
  async function refresh() {
    if (busy || modal || !live() || !authorized) return;
    busy = true; controls(); closeDetail(); get('activityRetry').hidden = true; get('activityResults').replaceChildren(); get('activityResults').setAttribute('aria-busy','true'); say('กำลังโหลดกิจกรรม...');
    const monthly = get('activityView').value === 'month';
    get('activityMonthLabel').hidden = !monthly; get('activityMonthNavigation').hidden = !monthly; for (const id of ['activityFromLabel','activityToLabel']) get(id).hidden = monthly;
    try {
      if (monthly) { if (!/^\d{4}-(0[1-9]|1[0-2])$/.test(get('activityMonth').value)) throw Error('กรุณาเลือกเดือนที่ถูกต้อง'); get('activityMonthTitle').textContent = new Intl.DateTimeFormat('th-TH', { month: 'long', year: 'numeric', timeZone: 'Asia/Bangkok' }).format(new Date(get('activityMonth').value + '-01T00:00+07:00')); }
      const query = { search: get('activitySearch').value.trim(), category: get('activityCategory').value, status: get('activityStatus').value };
      if (monthly) Object.assign(query,monthRange(get('activityMonth').value));
      else { if (get('activityFrom').value) query.from = `${get('activityFrom').value}T00:00+07:00`; if (get('activityTo').value) { const next = new Date(`${get('activityTo').value}T00:00:00Z`); next.setUTCDate(next.getUTCDate()+1); query.to = `${next.toISOString().slice(0,10)}T00:00+07:00`; } }
      let result = await services.listActivities({ ...query, limit: monthly ? 200 : 20, offset: monthly ? 0 : offset },staff);
      if (!live()) return;
      if (!monthly && offset && !result.activities.length) { offset = Math.max(0, Math.floor((result.total-1)/20)*20); result = await services.listActivities({ ...query,limit:20,offset },staff); }
      const rows = [...result.activities]; total = result.total;
      if (monthly) { while (rows.length < total) { const page = await services.listActivities({ ...query,limit:200,offset:rows.length },staff); if (!live()) return; if (!page.activities.length) throw Error('ข้อมูลปฏิทินเปลี่ยนระหว่างโหลด กรุณารีเฟรช'); rows.push(...page.activities); } }
      if (!live()) return;
      const root = get('activityResults');
      if (monthly) {
        const grid = node(document,'div',undefined,'activity-grid');
        grid.tabIndex = 0; grid.setAttribute('role', 'region'); grid.setAttribute('aria-label', 'ปฏิทินกิจกรรมรายเดือน เลื่อนแนวนอนเพื่อดูวันทั้งหมด');
        for (const [index,label] of ['อา.','จ.','อ.','พ.','พฤ.','ศ.','ส.'].entries()) grid.append(node(document,'div',label,`activity-weekday${index === 0 || index === 6 ? ' is-weekend' : ''}`));
        const today = bangkokLocal(new Date()).slice(0,10);
        const start = new Date(`${get('activityMonth').value}-01T00:00:00Z`).getUTCDay(); for (let i=0;i<start;i++) grid.append(node(document,'div',undefined,'activity-day activity-blank'));
        for (const day of calendarDays(get('activityMonth').value,rows)) { const weekday = new Date(`${day.date}T00:00:00Z`).getUTCDay(), cell = node(document,'div',undefined,`activity-day${weekday === 0 || weekday === 6 ? ' is-weekend' : ''}${day.activities.length ? ' has-events' : ''}${day.date === today ? ' is-today' : ''}`), date = node(document,'span',String(day.day),'activity-day-number'); if (day.date === today) date.setAttribute('aria-current','date'); cell.append(date); for (const row of day.activities) { const label = `${row.title} · ${statusLabels[row.status]}`, el = button(label,() => detail(row.id)); el.title = label; el.setAttribute('aria-label',`${day.date} ${label}`); el.className = `activity-event activity-${row.status}`; cell.append(el); } grid.append(cell); }
        root.append(grid);
      } else for (const row of rows) { const card = node(document,'article',undefined,'activity-card'); renderActivity(card,row); card.append(button('รายละเอียด',() => detail(row.id))); root.append(card); }
      if (!rows.length) root.append(node(document,'p','ไม่มีกิจกรรมในช่วงเวลาหรือเงื่อนไขที่เลือก ลองเปลี่ยนเดือนหรือตัวกรอง','activity-empty'));
      container.querySelector('.activity-paging').hidden = monthly || total <= 20; get('activityPage').textContent = `หน้า ${offset/20+1} · ${total} กิจกรรม`;
      say(rows.length ? `พบ ${total} กิจกรรม` : 'ยังไม่มีกิจกรรมตรงกับตัวกรอง');
    } catch (error) { handle(error); }
    finally { get('activityResults').removeAttribute('aria-busy'); busy = false; controls(); }
  }
  async function detail(id) {
    if (busy || modal || !live()) return; busy = true; closeDetail(); controls(); get('activityRetry').hidden = true; say('กำลังโหลดรายละเอียด...');
    try {
      const data = await services.getActivity(id,staff); if (!live()) return; current = data.activity;
      const root = get('activityDetailBody'); root.replaceChildren(); renderActivity(root,current); get('activityHistory').replaceChildren();
      if (staff) {
        root.append(node(document,'p',`บันทึกภายใน: ${current.internal_notes || '-'}`));
        if (current.status !== 'canceled') get('activityActions').append(button('แก้ไขกิจกรรม',() => openForm(current)),button('ยกเลิกกิจกรรม',askCancel,'danger'));
        for (const event of data.history) { const section = node(document,'details'), summary = node(document,'summary',`ฉบับ ${event.version} · ${event.actor_name} · ${event.action} · ${activityDate(event.created_at)}`); section.append(summary,node(document,'p',event.reason)); renderActivity(section,event.snapshot); section.append(node(document,'p',`บันทึกภายใน: ${event.snapshot.internal_notes || '-'}`)); get('activityHistory').append(section); }
      }
      get('activityDetail').hidden = false; get('activityDetailHeading').focus(); say('โหลดรายละเอียดแล้ว');
    } catch(error) { handle(error,() => detail(id)); }
    finally { busy = false; controls(); }
  }
  function openForm(row = null) {
    if (!staff || busy || modal || !live()) return;
    editing = row; creationKey = row ? null : crypto.randomUUID(); const form = get('activityForm'); form.reset();
    for (const name of ['title','description','category','starts_at','ends_at','location','meeting_url','internal_notes','status']) { const el = form.elements.namedItem(name); el.value = row ? (name.endsWith('_at') ? bangkokLocal(row[name]) : row[name]) : (name === 'category' ? 'orientation' : name === 'status' ? 'draft' : ''); }
    const status = form.elements.namedItem('status'); status.querySelector('option[value="draft"]').hidden = !!row?.published_at;
    get('activityReasonLabel').hidden = !row; form.elements.namedItem('reason').required = !!row; get('activityFormHeading').textContent = row ? 'แก้ไขกิจกรรม' : 'สร้างกิจกรรม'; form.hidden = false; get('activityFormHeading').focus();
  }
  function ask(operation, message) {
    if (busy || modal || !live()) return; modal = true; controls();
    confirm({ variant: operation === 'cancel' ? 'danger' : 'primary', title: message, message: 'ตรวจสอบข้อมูลก่อนยืนยัน การดำเนินการนี้จะเก็บประวัติ', reasonLabel: operation === 'cancel' ? 'เหตุผลยกเลิก (บันทึกภายใน)' : '', onClose: () => { modal = false; controls(); }, onConfirm: async reason => {
      if (!live()) throw Error('กรุณาเข้าสู่ระบบใหม่'); busy = true; loading(get('activitySave'),true,'กำลังบันทึก...'); controls();
      try {
        let result;
        if (operation === 'cancel') result = await services.cancelActivity(current.id,{ version: current.version,reason });
        else { const form = get('activityForm'), body = {}; for (const name of ['title','description','category','starts_at','ends_at','location','meeting_url','internal_notes','status']) body[name] = form.elements.namedItem(name).value; for (const name of ['starts_at','ends_at']) body[name] += '+07:00';
          if (editing) { body.version = editing.version; body.reason = form.elements.namedItem('reason').value.trim(); result = await services.editActivity(editing.id,body); } else result = await services.createActivity({ ...body,creation_key: creationKey });
        }
        if (!live()) return; get('activityForm').hidden = true; editing = null; creationKey = null; toast('บันทึกกิจกรรมแล้ว','success'); busy = false; modal = false; await refresh(); await detail(result.activity.id);
      } catch(error) { const id = editing?.id || current?.id; handle(error, id ? () => detail(id) : refresh); if (error.status === 409) say(`${error.message} · โหลดรายละเอียดล่าสุดก่อนแก้ไขอีกครั้ง ร่างที่ยังไม่บันทึกยังอยู่`); throw error; }
      finally { busy = false; loading(get('activitySave'),false,'กำลังบันทึก...'); controls(); }
    } });
  }
  function askCancel() { ask('cancel','ยืนยันยกเลิกกิจกรรม'); }
  for (const [id, step] of [['activityMonthPrev', -1], ['activityMonthNext', 1]]) get(id).addEventListener('click', () => { if (busy || modal || !live() || !authorized) return; if (!get('activityMonth').value) { say('กรุณาเลือกเดือนที่ถูกต้อง'); return; } get('activityMonth').value = shiftCalendarMonth(get('activityMonth').value, step); offset = 0; refresh(); });
  get('activityToday').addEventListener('click',() => { if (busy || modal || !live() || !authorized) return; get('activityMonth').value = bangkokLocal(new Date()).slice(0,7); offset = 0; refresh(); });
  get('activityRetry').addEventListener('click',() => retryAction()); get('activityFilters').addEventListener('submit',event => { event.preventDefault(); offset = 0; refresh(); });
  for (const id of ['activityView','activityMonth']) get(id).addEventListener('change',() => { offset=0; refresh(); });
  get('activityPrev').addEventListener('click',() => { offset -= 20; refresh(); }); get('activityNext').addEventListener('click',() => { offset += 20; refresh(); }); get('activityClose').addEventListener('click',closeDetail);
  if (staff) { get('activityNew').addEventListener('click',() => openForm()); get('activityDiscard').addEventListener('click',() => { get('activityForm').hidden=true; editing=null; creationKey=null; }); get('activityForm').addEventListener('submit',event => { event.preventDefault(); if (get('activityForm').reportValidity()) ask('save',editing ? 'ยืนยันแก้ไขกิจกรรม' : 'ยืนยันสร้างกิจกรรม'); }); }
  controls(); const ready = (async () => { if (!live()) { say('กรุณาเข้าสู่ระบบเพื่อดูปฏิทิน'); return; } if (staff) { try { const response = await (services.getCurrentStaff || getCurrentStaff)(); authorized = response.data?.is_active === true; } catch(error) { handle(error); } } await refresh(); })();
  return { ready,refresh,detail,openForm };
}
if (typeof document !== 'undefined' && document.body.dataset.workflowRole === 'department_staff') {
  mountCoopActivities({ document,container: document.getElementById('activityCalendar'),staff:true });
  // The complete Staff workspace owns navigation; keep legacy pages compatible.
  if (!document.body.hasAttribute('data-staff-workspace')) {
  function navigate() { const calendar = location.hash === '#activities', account = location.hash === '#own-account'; document.getElementById('documents').hidden = calendar || account; document.getElementById('activities').hidden = !calendar; for (const link of document.querySelectorAll('.sidebar-menu a')) { const selected = link.hash === (account ? '#own-account' : calendar ? '#activities' : '#documents'); link.classList.toggle('active',selected); if (selected) link.setAttribute('aria-current','page'); else link.removeAttribute('aria-current'); } }
  window.addEventListener('hashchange',navigate); navigate();
  }
}
