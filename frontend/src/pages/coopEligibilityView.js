export const ELIGIBILITY_LABELS = { eligible: 'ผ่านเกณฑ์คำนวณ', ineligible: 'ไม่ผ่านเกณฑ์', pending_grades: 'รอผลการเรียน', incomplete: 'ข้อมูลไม่ครบ', configuration_required: 'รอตั้งค่าเกณฑ์รายปี',
  passed: 'ผ่าน', failed: 'ไม่ผ่าน', studying_pending: 'กำลังเรียน / รอเกรด', missing_invalid: 'ข้อมูลไม่ครบ / ไม่ถูกต้อง', unreviewed: 'ไม่มีประวัติตรวจเดิม', staff_verified: 'เคยตรวจยืนยัน (ประวัติเดิม)', returned: 'เคยส่งกลับ (ประวัติเดิม)', review_needed: 'ข้อมูลเปลี่ยนจากประวัติเดิม' };
export function renderEligibility(root, evaluation, { courses = true } = {}) {
  const doc = root.ownerDocument, node = (tag, text) => { const e = doc.createElement(tag); if (text !== undefined) e.textContent = text; return e; };
  root.replaceChildren(); root.classList.add('coop-academic-summary'); root.setAttribute('aria-live', 'polite');
  if (!evaluation) { root.append(node('p', 'กำลังประเมินคุณสมบัติ...')); return; }
  root.append(node('strong', `C04: ${ELIGIBILITY_LABELS[evaluation.status] || evaluation.status}`));
  const ref = evaluation.criteria;
  if (ref) root.append(node('p', `${ref.program} · ปี ${ref.academic_year} · เกณฑ์ v${ref.revision}`));
  if (evaluation.gpax) root.append(node('p', `GPAX ${evaluation.gpax.actual ?? 'ยังไม่ระบุ'} · ต้องมากกว่า ${evaluation.gpax.threshold} · ${ELIGIBILITY_LABELS[evaluation.gpax.status]}`));
  const count = evaluation.counts, total = evaluation.courses?.length || 0;
  if (count && total) {
    const progress = node('progress'); progress.max = total; progress.value = count.passed; progress.setAttribute('aria-label', `ผ่าน ${count.passed} จาก ${total} วิชา`);
    root.append(node('p', `ผ่าน ${count.passed}/${total} · ไม่ผ่าน ${count.failed} · รอเกรด ${count.studying_pending} · ไม่ครบ ${count.missing_invalid}`), progress);
  }
  if (courses && total) {
    const list = node('dl'); list.className = 'coop-workspace-grid';
    for (const c of evaluation.courses) list.append(node('dt', `${c.course_code} ${c.course_name}`), node('dd', `ขั้นต่ำ ${c.minimum_grade} · ได้ ${c.actual_grade ?? '—'} · ${ELIGIBILITY_LABELS[c.status]}`));
    root.append(list);
  }
  for (const reason of evaluation.reasons || []) root.append(node('p', reason));
  root.append(node('p', evaluation.status === 'eligible'
    ? 'ผ่านการคัดกรองคุณสมบัติแล้ว คำร้องยังต้องได้รับการพิจารณาจากอาจารย์และหัวหน้าภาคตามขั้นตอนเดิม'
    : 'ต้องผ่าน GPAX และเกณฑ์รายวิชาครบก่อนส่งหรืออนุมัติคำร้อง หากยังไม่มีเกณฑ์ กรุณาติดต่อเจ้าหน้าที่'));
}
