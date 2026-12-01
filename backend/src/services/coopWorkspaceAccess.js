const { WorkflowError, uuid } = require('../validators/roleWorkflow.validator');
const { assertAccountAccess } = require('./adminAccountAccess.service');
const p = require('./superAdmin.policy');
const { resolveAdminPrincipal } = require('./teacherAdminGrant.service');

// Contexts are constructed by authenticated routers, never from a payload.
async function authorizeWorkspace(m, context, permission, transaction, write = false) {
  const { role, claims } = context;
  if (!claims || !Number.isFinite(claims.exp) || claims.exp <= Date.now() / 1000 || !Number.isFinite(claims.iat))
    throw new WorkflowError('Session หมดอายุ กรุณาเข้าสู่ระบบใหม่', 401);
  const lock = write ? transaction.LOCK.SHARE : undefined;
  if (role === 'super_admin') {
    p.developmentOnly();
    const principal = await resolveAdminPrincipal(m, claims, { transaction, lock });
    if (!principal) throw new WorkflowError('Admin Session ถูกเพิกถอนแล้ว', 401);
    p.requirePermission(principal, permission);
    return principal;
  }
  // T03 uses the existing Teacher context for a verified Head's Teacher account.
  // The search service still applies the same advisor/student resource scope.
  const headTeacher = role === 'teacher' && permission === 'coop-search.read' && claims.role === 'department_head'
    && claims.actor_type === 'teacher' && claims.teacher_id === claims.id;
  if (!['department_staff', 'teacher'].includes(role) || (claims.role !== role && !headTeacher))
    throw new WorkflowError('ไม่มีสิทธิ์เข้าพื้นที่ทำงานนี้', 403);
  uuid(claims.id);
  const Model = role === 'teacher' ? m.Teacher : m.DepartmentStaff;
  const actor = await Model.findOne({ where: { id: claims.id, ...(role === 'teacher' ? { status: 'active' } : { is_active: true }) },
    attributes: headTeacher ? ['id', 'is_department_head'] : ['id'], transaction, ...(lock ? { lock } : {}) });
  if (!actor || (headTeacher && actor.is_department_head !== true)) throw new WorkflowError('บัญชีไม่พร้อมใช้งาน', 403);
  await assertAccountAccess(m, role, actor.id, { transaction, issuedAt: claims.iat });
  return actor;
}
module.exports = { authorizeWorkspace };
