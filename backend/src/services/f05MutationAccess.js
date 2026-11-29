const { WorkflowError } = require('../validators/roleWorkflow.validator');
const { authorizeWorkspace } = require('./coopWorkspaceAccess');
const { f05MutationReady } = require('./f05MutationReadiness');
const PERMISSIONS = Object.freeze(['companies.delete','job-postings.delete','job-postings.withdraw']);
async function mutationAccess(m, context, transaction, { permission, write = false } = {}) {
  if (!['department_staff','super_admin'].includes(context?.role)) throw new WorkflowError('ไม่มีสิทธิ์ดำเนินการ F05',403);
  const actor = await authorizeWorkspace(m, context, 'companies.read', transaction, write);
  const readiness = await f05MutationReady(m, transaction);
  let permissions = [];
  if (context.role === 'super_admin') permissions = PERMISSIONS.filter(key => actor.permissions?.includes(key));
  else if (readiness.ready) {
    const grant = await m.F05StaffPermission.findByPk(actor.id, { transaction, ...(write ? { lock:transaction.LOCK.SHARE } : {}) });
    if (grant?.scope === 'directory' && Array.isArray(grant.permissions)) permissions = PERMISSIONS.filter(key => grant.permissions.includes(key));
  }
  if (permission) {
    if (!readiness.ready) throw new WorkflowError(readiness.reason,503);
    if (!permissions.includes(permission)) throw new WorkflowError('บัญชีนี้ยังไม่ได้รับสิทธิ์ลบ/ถอนข้อมูล F05 รายการนี้',403);
  }
  return { actor, permissions, ...readiness, scope:'directory' };
}
module.exports = { mutationAccess, PERMISSIONS };
