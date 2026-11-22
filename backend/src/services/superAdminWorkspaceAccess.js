const p = require('./superAdmin.policy');
const { resolveAdminPrincipal } = require('./teacherAdminGrant.service');
async function authorizeAdminWorkspace(models, claims, { transaction, lock } = {}) {
  p.developmentOnly();
  if (!claims || !Number.isFinite(claims.exp) || claims.exp <= Date.now() / 1000 || !Number.isFinite(claims.iat)) p.fail('Admin Session หมดอายุ กรุณาเข้าสู่ระบบใหม่', 401);
  const principal = await resolveAdminPrincipal(models, claims, { transaction, lock });
  if (!principal) p.fail('Admin Session ถูกเพิกถอนแล้ว', 401);
  // Explicit combined capability using the existing permission model. A basic
  // accounts.read grant alone never opens cross-workspace student documents.
  for (const permission of ['accounts.read', 'overview.read']) p.requirePermission(principal, permission);
  return principal;
}
module.exports = { authorizeAdminWorkspace };
