// Assignment checks only. Callers must resolve a live principal and resource
// scope first; neither a role name nor a browser flag grants a permission.
function hasPermission(assignments, permission) {
  return Array.isArray(assignments) && assignments.includes(permission);
}

function assignedPermissions(assignments, allowlist) {
  return allowlist.filter(permission => hasPermission(assignments, permission));
}

module.exports = { hasPermission, assignedPermissions };
