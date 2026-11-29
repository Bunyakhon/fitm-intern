import { workspaceUi, coopStatuses, dateText } from './coopWorkspaceUi.js';
import { renderWorkLocation, safeMapsUrl } from './workLocationView.js';
import { showToast, showConfirmModal } from '../ui/feedback.js';
import '../styles/student_placements.css';

const choices = { recommended: ['แนะนำ', 'เช่น พี่เลี้ยงให้คำแนะนำดี ได้ทำงานจริง และเรียนรู้เทคโนโลยีใหม่'],
  not_recommended: ['ไม่แนะนำ', 'เช่น งานไม่ตรงกับสาขาที่เรียน หรือได้รับการดูแลไม่เพียงพอ'], unsure: ['ไม่แน่ใจ', 'อธิบายข้อดีและข้อจำกัดที่ทำให้ยังไม่แน่ใจ'] };
function choiceIcon(document, value) {
  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  for (const [key, content] of Object.entries({ viewBox: '0 0 24 24', fill: 'none', stroke: 'currentColor', 'stroke-width': '1.8', 'aria-hidden': 'true' })) svg.setAttribute(key, content);
  const path = document.createElementNS(svg.namespaceURI, 'path');
  path.setAttribute('d', value === 'recommended' ? 'M7 10v11H3V10h4Zm0 1 5-8c2 0 3 1 2 4l-1 3h6c2 0 2 2 1 5l-2 6H7' : value === 'not_recommended' ? 'M7 14V3H3v11h4Zm0-1 5 8c2 0 3-1 2-4l-1-3h6c2 0 2-2 1-5l-2-6H7' : 'M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20Zm-3-14c0-4 7-4 6 0 0 2-3 2-3 5m0 3v1'); svg.append(path); return svg;
}
export function mountStudentPlacementWorkspace({ root, kind, request, getToken, onUnauthorized }) {
  const document = root.ownerDocument, target = document.defaultView, { node, button, grid } = workspaceUi(document), location = kind === 'work-location';
  root.classList.add('coop-workspace', 'student-placement-workspace');
  root.replaceChildren(node('h2', location ? 'สถานที่ปฏิบัติงาน' : 'แนะนำสถานประกอบการ'), node('p', location ? 'ข้อมูลสถานที่จริงสำหรับการนิเทศ แยกจากคำร้องสหกิจศึกษา' : 'แบ่งปันประสบการณ์สหกิจศึกษาให้กับรุ่นน้อง แยกจากการประเมินสถานประกอบการ'));
  const context = node('section', undefined, 'section-card'), message = node('p'), retry = button('โหลดข้อมูลล่าสุด', () => reload()), view = node('section'), form = node('form', undefined, 'section-card student-placement-form');
  message.setAttribute('role', 'status'); message.setAttribute('aria-live', 'polite'); root.append(context, message, retry, view, form);
  let data = null, loaded = false, loading = false, saving = false, editing = true, serial = 0, session = null, dirty = false, clearConfirm = null;
  const live = () => !!session && session === getToken();
  let address, maps, reason, counter, checkMessage, consent; const radios = [];
  if (location) {
    const label = node('label', 'ที่อยู่เพิ่มเติม (ไม่บังคับ)'); address = node('textarea'); address.name = 'address'; address.maxLength = 2000; label.append(address);
    const mapLabel = node('label', 'Google Maps Link *'); maps = node('input'); maps.type = 'url'; maps.name = 'google_maps_url'; maps.required = true; maps.maxLength = 2048; maps.placeholder = 'https://maps.app.goo.gl/…'; mapLabel.append(maps);
    checkMessage = node('p'); checkMessage.setAttribute('role', 'status');
    const openGoogle = node('a', 'ไปที่ Google Maps', 'teacher-button'); openGoogle.href = 'https://www.google.com/maps'; openGoogle.target = '_blank'; openGoogle.rel = 'noopener noreferrer';
    form.append(label, mapLabel, openGoogle, button('ตรวจรูปแบบลิงก์', () => { const url = safeMapsUrl(maps.value.trim()); checkMessage.replaceChildren(node('span', url ? 'รูปแบบลิงก์รองรับ ยังไม่ได้ยืนยันสถานที่จริง กรุณาเปิดตรวจสอบด้วยตนเอง ' : 'กรุณากรอก HTTPS Google Maps Link ที่รองรับ')); if (url) { const a = node('a', 'เปิดลิงก์เพื่อตรวจสอบ'); a.href = url; a.target = '_blank'; a.rel = 'noopener noreferrer'; checkMessage.append(a); } }), checkMessage);
  } else {
    const fieldset = node('fieldset', undefined, 'student-recommendation-choices'); fieldset.append(node('legend', 'คุณจะแนะนำสถานประกอบการนี้ให้รุ่นน้องหรือไม่?'));
    for (const [value, [label]] of Object.entries(choices)) {
      const control = node('label', undefined, 'student-recommendation-card'), input = node('input'); input.type = 'radio'; input.name = 'recommendation'; input.value = value; input.required = true;
      const face = node('span'); face.append(choiceIcon(document, value), node('strong', label)); const selected = node('small', 'เลือกแล้ว'); selected.hidden = true; face.append(selected); control.dataset.choice = value; control.append(input, face); fieldset.append(control); radios.push({ input, selected });
    }
    const label = node('label', 'เหตุผลประกอบความคิดเห็น *'); reason = node('textarea'); reason.name = 'reason'; reason.required = true; reason.maxLength = 4000; reason.setAttribute('aria-describedby', 'studentRecommendationReasonHint'); label.append(reason);
    counter = node('p', '0/2,000 ตัวอักษร'); counter.setAttribute('aria-live', 'polite');
    const hint = node('p', 'กรุณาระบุเหตุผลจากประสบการณ์จริง และไม่ระบุข้อมูลส่วนบุคคล ข้อมูลลับ หรือข้อมูลที่ระบุตัวบุคคลอื่นโดยไม่จำเป็น', 'coop-workspace-note'); hint.id = 'studentRecommendationReasonHint';
    const consentLabel = node('label', undefined, 'student-publication-consent'); consent = node('input'); consent.type = 'checkbox'; consent.name = 'publication_consent'; consent.checked = false;
    consentLabel.append(consent, node('span', 'ยินยอมให้เผยแพร่ความคิดเห็นและเหตุผลโดยไม่แสดงชื่อหรือรหัสนักศึกษา หลังผ่านการตรวจข้อความและมีผู้แสดงความคิดเห็นที่ไม่ซ้ำกันอย่างน้อย 5 คน'));
    form.append(fieldset, label, counter, hint, consentLabel, node('p', 'บันทึกเป็นส่วนตัวได้โดยไม่ต้องยินยอมเผยแพร่ การแก้ไขจะส่งตรวจข้อความใหม่ และถอนความยินยอมเพื่อยุติการเผยแพร่ได้', 'coop-workspace-note'));
  }
  const cancel = button('ยกเลิก', () => { restore(); editing = !stored(); draw(); }), save = node('button', location ? 'บันทึกข้อมูล' : 'บันทึกความคิดเห็น', 'teacher-button teacher-button--primary'); save.type = 'submit';
  const actions = node('div', undefined, 'coop-workspace-tabs'); actions.append(cancel, save); form.append(actions);
  function stored() { return location ? data?.location : data?.recommendation; }
  function values() { return location ? { address: address.value.trim(), google_maps_url: maps.value.trim() } : { recommendation: radios.find(r => r.input.checked)?.input.value || '', reason: reason.value.replace(/^[\p{White_Space}\uFEFF]+|[\p{White_Space}\uFEFF]+$/gu,''), publication_consent: consent.checked }; }
  function baseline() { const row = stored(); return location ? { address: row?.address || '', google_maps_url: row?.google_maps_url || '' } : { recommendation: row?.recommendation || '', reason: row?.reason || '', publication_consent: row?.publication_consent === true }; }
  function restore() { const row = baseline(); if (location) { address.value = row.address; maps.value = row.google_maps_url; checkMessage.textContent = ''; } else { for (const r of radios) r.input.checked = r.input.value === row.recommendation; reason.value = row.reason; consent.checked = row.publication_consent; } dirty = false; controls(); }
  function controls() {
    const enabled = loaded && live() && !!data?.can_save && !loading && !saving;
    for (const input of form.querySelectorAll('input,textarea,button')) input.disabled = !enabled;
    if (!location) {
      const length = [...reason.value].length; counter.textContent = `${length.toLocaleString('th-TH')}/2,000 ตัวอักษร`; reason.setCustomValidity(length > 2000 ? 'เหตุผลต้องไม่เกิน 2,000 ตัวอักษร' : '');
      const chosen = radios.find(r => r.input.checked)?.input.value; reason.placeholder = choices[chosen]?.[1] || 'เล่าประสบการณ์และเหตุผลที่เลือกความคิดเห็นนี้';
      for (const r of radios) r.selected.hidden = !r.input.checked;
    }
    save.disabled = !enabled || !dirty; cancel.disabled = loading || saving || !loaded; retry.disabled = loading || saving;
  }
  function draw() {
    context.replaceChildren(); view.replaceChildren();
    if (data?.placement) { const p = data.placement; grid(context, [['สถานประกอบการตามคำร้อง', p.company_name], ['ตำแหน่งงาน', p.job_title], ['ปี/ภาคเรียน', p.academic_year ? `${p.academic_year} / ${p.semester}` : null], ['สถานะ', coopStatuses[p.status]], ['ช่วงฝึกงาน', `${p.work_start_date || 'ไม่ระบุ'} – ${p.work_end_date || 'ไม่ระบุ'}`]]); }
    if (stored() && !editing) {
      if (location) renderWorkLocation(view, { state: 'saved', location: stored() });
      else { grid(view, [['ความคิดเห็น', choices[stored().recommendation]?.[0]], ['เหตุผล', stored().reason], ['การเผยแพร่', ({private:'ส่วนตัว',pending_review:'รอตรวจข้อความ',approved:'ผ่านการตรวจข้อความ (แสดงเมื่อถึงเกณฑ์จำนวนผู้แนะนำ)',rejected:'ไม่อนุมัติการเผยแพร่'})[stored().moderation_status]], ['แก้ไขล่าสุด', dateText(stored().updated_at)]]); }
      const edit = button('แก้ไขข้อมูล', () => { editing = true; draw(); }); edit.disabled = !data?.can_save; view.append(edit);
    }
    if (!location && data?.can_withdraw) { const withdraw = button('ถอนความยินยอมเผยแพร่', () => {
      if (saving || loading || clearConfirm) return;
      clearConfirm = showConfirmModal({ title:'ถอนความยินยอมเผยแพร่?', message:'ความคิดเห็นจะกลับเป็นส่วนตัวและยุติการเผยแพร่ ร่างที่ยังไม่บันทึกจะถูกแทนที่ด้วยข้อมูลล่าสุด', onClose:()=>{clearConfirm=null;}, onConfirm:async()=>{
        const ticket=++serial;saving=true;controls();
        try {await request('/api/student-coop/company-recommendation/consent',{method:'PUT',body:{request_id:data.placement.id,version:data.version}});if(!live()||ticket!==serial)return;dirty=false;loaded=false;saving=false;showToast('ถอนความยินยอมแล้ว','success');await load({force:true});}
        catch(error){if(ticket===serial)failure(error);throw error;}finally{if(ticket===serial){saving=false;controls();}}
      }});
    }); withdraw.disabled=saving||loading;view.append(withdraw); }
    form.hidden = !!stored() && !editing; controls();
  }
  function failure(error) {
    if (session !== getToken()) { reset(); return; }
    if ([401, 403].includes(error.status)) { reset(); onUnauthorized(error); return; }
    message.textContent = error.message || 'ดำเนินการไม่สำเร็จ กรุณาลองใหม่'; message.setAttribute('role', 'alert');
  }
  async function load({ force = false } = {}) {
    if (loading || saving || !getToken()) return;
    if (loaded && session === getToken() && !force) return;
    session = getToken(); const ticket = ++serial; loading = true; message.textContent = 'กำลังโหลดข้อมูล...'; controls();
    try {
      const result = await request(`/api/student-coop/${kind}`); if (!live() || ticket !== serial) return;
      data = result; loaded = true; editing = !stored(); message.textContent = result.message || (location ? 'บันทึกแยกตามรอบฝึกงาน ไม่แก้ข้อมูลบริษัทหรือคำร้องย้อนหลัง' : 'บันทึกเป็นส่วนตัว หรือยินยอมส่งตรวจเพื่อเผยแพร่ได้'); message.setAttribute('role', 'status'); restore(); draw();
    } catch (e) { if (ticket === serial) { loaded = false; data = null; failure(e); draw(); } }
    finally { if (ticket === serial) { loading = false; controls(); } }
  }
  function reload() {
    if (loading || saving || clearConfirm) return;
    if (!dirty) return load({ force: true });
    clearConfirm = showConfirmModal({ title: 'โหลดข้อมูลล่าสุด?', message: 'ร่างที่ยังไม่ได้บันทึกจะถูกแทนที่ด้วยข้อมูลล่าสุด', onConfirm: () => load({ force: true }), onClose: () => { clearConfirm = null; } });
  }
  form.addEventListener('input', () => { dirty = JSON.stringify(values()) !== JSON.stringify(baseline()); controls(); });
  form.addEventListener('change', () => { dirty = JSON.stringify(values()) !== JSON.stringify(baseline()); controls(); });
  form.addEventListener('submit', async event => {
    event.preventDefault(); if (saving || !data?.can_save || !dirty || !live() || !form.reportValidity()) return;
    const ticket = ++serial, body = { ...values(), request_id: data.placement.id, version: data.version };
    saving = true; controls(); message.textContent = 'กำลังบันทึก...';
    try {
      const result = await request(`/api/student-coop/${kind}`, { method: 'PUT', body }); if (!live() || ticket !== serial) return;
      data = result; dirty = false; editing = false; restore(); draw(); message.textContent = 'บันทึกข้อมูลแล้ว'; message.setAttribute('role', 'status'); showToast('บันทึกข้อมูลแล้ว', 'success');
    } catch (e) { if (ticket === serial) failure(e); }
    finally { if (ticket === serial) { saving = false; controls(); } }
  });
  function reset() { ++serial; session = null; loaded = loading = saving = dirty = false; data = null; editing = true; clearConfirm?.(); clearConfirm = null; context.replaceChildren(); view.replaceChildren(); message.textContent = ''; form.reset(); if (location) checkMessage.replaceChildren(); form.hidden = false; controls(); }
  target.addEventListener('beforeunload', event => { if (dirty || saving) { event.preventDefault(); event.returnValue = ''; } });
  controls();
  return { load, reset, hasChanges: () => dirty, isBusy: () => loading || saving, isSaving: () => saving };
}
