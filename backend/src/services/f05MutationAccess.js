const { WorkflowError } = require('../validators/roleWorkflow.validator');
const { authorizeWorkspace } = require('./coopWorkspaceAccess');
const { f05MutationReady } = require('./f05MutationReadiness');
const { hasPermission, assignedPermissions } = require('./permissionPolicy');
const PERMISSIONS = Object.freeze(['companies.delete','job-postings.delete','job-postings.withdraw']);
async function mutationAccess(m, context, transaction, { permission, write = false } = {}) {
  if (!['department_staff','super_admin'].includes(context?.role)) throw new WorkflowError('ไม่มีสิทธิ์ดำเนินการ F05',403);
  const actor = await authorizeWorkspace(m, context, 'companies.read', transaction, write);
  const readiness = await f05MutationReady(m, transaction, { cacheForRead: !write });
  let permissions = [];
  if (context.role === 'super_admin') permissions = assignedPermissions(actor.permissions, PERMISSIONS);
  else if (readiness.ready) {
    const grant = await m.F05StaffPermission.findByPk(actor.id, { transaction, ...(write ? { lock:transaction.LOCK.SHARE } : {}) });
    if (grant?.scope === 'directory') permissions = assignedPermissions(grant.permissions, PERMISSIONS);
  }
  if (permission) {
    if (!readiness.ready) throw new WorkflowError(readiness.reason,503);
    if (!hasPermission(permissions, permission)) throw new WorkflowError('บัญชีนี้ยังไม่ได้รับสิทธิ์ลบ/ถอนข้อมูล F05 รายการนี้',403);
  }
  return { actor, permissions, ...readiness, scope:'directory' };
}
module.exports = { mutationAccess, PERMISSIONS };
