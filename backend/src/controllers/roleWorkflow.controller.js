const {
  createRoleWorkflowService,
} = require("../services/roleWorkflow.service");
function handler(action, { teacherDirectory = false } = {}) {
  return async (req, res) => {
    try {
      return res.json({ success: true, data: await action(req) });
    } catch (error) {
      const status = (teacherDirectory ? [400, 401, 403, 404, 409, 503] : [400, 403, 404, 409]).includes(error.status)
        ? error.status
        : error.name === "SequelizeUniqueConstraintError" ||
            ["40001", "40P01"].includes(error.parent?.code)
          ? 409
          : error.name === "SequelizeValidationError"
            ? 400
            : 500;
      return res
        .status(status)
        .json({
          success: false,
          ...(teacherDirectory && ['first_name', 'last_name', 'first_name_en', 'last_name_en', 'academic_title', 'major'].includes(error.field) ? { field: error.field } : {}),
          ...(error.code?.startsWith('C04_') ? { code: error.code, ...(error.eligibility ? { eligibility: error.eligibility } : {}) } : {}),
          message:
            error.status === status
              ? error.message
              : status === 409
                ? "Conflicting update; refresh and try again"
                : status === 400
                  ? "Invalid input"
                  : "Unable to complete workflow operation",
        });
    }
  };
}
function createRoleWorkflowController(service = createRoleWorkflowService()) {
  const privateRead = action => {
    const read = handler(action);
    return (req, res) => { res.set('Cache-Control', 'private, no-store'); return read(req, res); };
  };
  const roleHandler = (role, action) =>
    handler((req) => action(req, req.user.id, role));
  return {
    profile: (role) =>
      role === 'department_staff' ? privateRead(req => service.profile(role, req.user.id))
        : roleHandler(role, (req, id) => service.profile(role, id)),
    listRequests: (role) =>
      role === 'department_staff' ? privateRead(req => service.listRequests(role, req.user.id, req.query))
        : roleHandler(role, (req, id) => service.listRequests(role, id, req.query)),
    requestDetail: (role) =>
      role === 'department_staff' ? privateRead(req => service.requestDetail(role, req.user.id, req.params.id)) : roleHandler(role, (req, id) =>
        service.requestDetail(role, id, req.params.id),
      ),
    reviewRequest: (role, decision) =>
      roleHandler(role, (req, id) =>
        service.reviewRequest(role, id, req.params.id, decision, req.body),
      ),
    listJobs: handler((req) => service.listJobs(req.user.id, req.query)),
    jobDetail: handler((req) => service.jobDetail(req.user.id, req.params.id)),
    reviewJob: (decision) =>
      handler((req) =>
        service.reviewJob(req.user, req.params.id, decision, req.body),
      ),
    listTeachers: privateRead((req) =>
      service.listTeachers(req.user.id, req.query),
    ),
    teacherSummary: privateRead(req => service.teacherSummary(req.user.id, req.query)),
    listStaffTeachers: privateRead(req => service.listStaffTeachers(req.user.id, req.query)),
    staffTeacherDetail: privateRead(req => service.staffTeacherDetail(req.user.id, req.params.id)),
    headTeacherDetail: (req, res) => { res.set('Cache-Control', 'private, no-store'); return handler(req => service.headTeacherDetail(req.user.id, req.params.id, req.user), { teacherDirectory: true })(req, res); },
    updateTeacher: (req, res) => { res.set('Cache-Control', 'private, no-store'); return handler(req =>
      service.updateTeacher(req.user.id, req.params.id, req.body, { claims: req.user, version: req.get('If-Match') }), { teacherDirectory: true })(req, res); },
    updateOwnProfile: role => roleHandler(role, (req, id) => service.updateOwnProfile(role, id, req.body)),
    profileOptions: role => roleHandler(role, (req, id) => service.profileOptions(role, id)),
    assignProjectAdvisor: handler((req) =>
      service.assignProjectAdvisor(req.user.id, req.params.id, req.body, req.user),
    ),
  };
}
module.exports = { createRoleWorkflowController };
