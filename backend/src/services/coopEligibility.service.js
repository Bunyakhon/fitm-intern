const { WorkflowError, uuid } = require('../validators/roleWorkflow.validator');
const { GRADE_OPTIONS, normalizePrerequisites } = require('./coopPrerequisites');
const { evaluateEligibility } = require('./coopAcademic.rules');
function createEligibilityService(m) {
  async function ready(transaction) {
    const [[r]] = await m.sequelize.query("SELECT count(*)=2 AS ready FROM pg_attribute WHERE attrelid='public.coop_requests'::regclass AND NOT attisdropped AND NOT attnotnull AND ((attname='eligibility_criteria_snapshot' AND atttypid='jsonb'::regtype) OR (attname='eligibility_criteria_set_id' AND atttypid='uuid'::regtype))", { transaction });
    return r.ready;
  }
  async function catalog(student, periodId, transaction) {
    if (!transaction) return m.sequelize.transaction({ isolationLevel: 'REPEATABLE READ' }, t => catalog(student, periodId, t));
    const periods = await m.CoopAcademicPeriod.findAll({ order: [['academic_year', 'DESC'], ['semester', 'ASC']], transaction });
    const base = { periods, program: student.major, gpax: student.gpa, courses: [], grade_options: GRADE_OPTIONS,
      revision: '', criteria: null, status: 'configuration_required', schema_ready: await ready(transaction) };
    if (!['IT', 'INE'].includes(student.major)) throw new WorkflowError('กรุณาตรวจสอบสาขาของนักศึกษา');
    if (!periodId) return base;
    uuid(periodId, 'academic_period_id');
    const period = periods.find(p => p.id === periodId);
    if (!period) throw new WorkflowError('ไม่พบภาคการศึกษาที่เลือก');
    base.academic_period_id = period.id; base.academic_year = period.academic_year;
    // All catalog mutations lock this parent first; resolve set and courses atomically.
    await m.CoopPrerequisiteCatalogProgram.findByPk(student.major, { transaction, lock: transaction.LOCK.SHARE });
    const set = await m.CoopEligibilityCriteriaSet.findOne({ where: { program: student.major, academic_year: period.academic_year, is_active: true, archived_at: null }, transaction, lock: transaction.LOCK.SHARE });
    if (!set) return { ...base, revision: `unconfigured:${period.id}:${student.major}` };
    const courses = await m.CoopPrerequisiteCatalogCourse.findAll({ where: { criteria_set_id: set.id, program: student.major, is_active: true, archived_at: null },
      attributes: ['course_code', 'course_name', 'english_name', 'minimum_grade', 'display_order'], order: [['display_order', 'ASC'], ['course_code', 'ASC']], transaction });
    const criteria = { id: set.id, revision: set.revision, academic_year: period.academic_year, program: student.major,
      threshold: set.gpax_threshold, operator: set.gpax_operator, gpax: student.gpa, courses: courses.map(c => c.toJSON()) };
    return { ...base, courses, criteria, status: evaluateEligibility(criteria).status,
      revision: `${set.id}:${set.revision}` };
  }
  async function submission(student, body, transaction) {
    const data = await catalog(student, body.academic_period_id, transaction);
    if (!data.schema_ready) throw Object.assign(new WorkflowError('ระบบบันทึกเกณฑ์ยังไม่พร้อม กรุณาติดต่อเจ้าหน้าที่', 503), { code: 'C04_SCHEMA_REQUIRED' });
    if (!data.academic_period_id) throw new WorkflowError('กรุณาเลือกภาคการศึกษาจากข้อมูลที่ระบบกำหนด');
    assertEligible(evaluateEligibility(data.criteria, []), { configurationOnly: true });
    if (body.prerequisite_catalog_revision !== data.revision) throw Object.assign(new WorkflowError('เกณฑ์เปลี่ยนแล้ว กรุณาโหลดและตรวจสอบรายวิชาใหม่', 409), { code: 'COOP_PREREQUISITE_CATALOG_CHANGED' });
    const courses = normalizePrerequisites(student.major, body.prerequisite_courses, data.courses.map(c => [c.course_code, c.course_name, c.english_name]));
    assertEligible(evaluateEligibility(data.criteria, courses));
    return { courses, periodId: data.academic_period_id, snapshot: data.criteria };
  }
  function assertEligible(evaluation, { configurationOnly = false } = {}) {
    if (evaluation.status === 'eligible' || configurationOnly && evaluation.status !== 'configuration_required') return;
    throw Object.assign(new WorkflowError(evaluation.status === 'configuration_required'
      ? 'ยังไม่มีเกณฑ์ที่พร้อมใช้งานสำหรับปีการศึกษาและสาขานี้ กรุณาติดต่อเจ้าหน้าที่'
      : 'ยังไม่ผ่านคุณสมบัติสหกิจศึกษา กรุณาตรวจสอบ GPAX และผลการเรียนทุกรายวิชา', 409),
    { code: 'C04_ELIGIBILITY_REQUIRED', eligibility: evaluation });
  }
  async function approval(request, student, transaction) {
    const snapshot = request.eligibility_criteria_snapshot;
    // No inferred criteria or backfill for requests created before C04.
    if (snapshot == null && request.eligibility_criteria_set_id == null) return { legacy: true };
    const period = request.academic_period_id && await m.CoopAcademicPeriod.findByPk(request.academic_period_id, { transaction, lock: transaction.LOCK.SHARE });
    if (!snapshot || snapshot.id !== request.eligibility_criteria_set_id || snapshot.program !== student.major
      || snapshot.academic_year !== period?.academic_year) {
      throw Object.assign(new WorkflowError('ขอบเขต Snapshot คุณสมบัติไม่ตรงกับคำร้อง กรุณาติดต่อเจ้าหน้าที่', 409), { code: 'C04_SNAPSHOT_SCOPE_INVALID' });
    }
    const courses = await m.CoopRequestPrerequisiteCourse.findAll({ where: { coop_request_id: request.id }, transaction });
    const [row] = await require('./coopAcademic.service').createAcademicService(m).attach([
      { ...request.toJSON(), prerequisite_courses: courses.map(c => c.toJSON()) },
    ], { transaction });
    assertEligible(row.academic.eligibility);
    return row.academic.eligibility;
  }
  return { ready, catalog, submission, approval };
}
module.exports = { createEligibilityService };
