const express = require('express');
const { createCriteriaService } = require('../services/coopEligibilityCriteria.service');
// Parent routers own JWT verification and live role middleware; services re-read scope on every operation.
function createCriteriaRouter(models, role) {
  const router = express.Router(), service = createCriteriaService(models, role);
  const handle = action => async (req, res) => {
    res.set('Cache-Control', 'no-store');
    try { res.json({ success: true, data: await action(req) }); }
    catch (error) {
      const code = error.original?.code || error.parent?.code;
      const status = ['42P01', '42703'].includes(code) ? 503 : ['55P03', '40P01', '40001'].includes(code) || error.name === 'SequelizeUniqueConstraintError' ? 409
        : error.name === 'SequelizeValidationError' ? 400 : [400, 401, 403, 404, 409, 503].includes(error.status) ? error.status : 500;
      res.status(status).json({ success: false, message: status === 503 ? 'C04 ยังรอเปิดใช้ Schema โดยผู้ดูแล' : status === 409 && !error.status ? 'ข้อมูลซ้ำหรือมีการบันทึกพร้อมกัน กรุณาโหลดชุดเกณฑ์ล่าสุด' : error.status ? error.message : 'ไม่สามารถจัดการเกณฑ์ได้ กรุณาลองใหม่' });
    }
  };
  router.get('/permissions', handle(r => service.capabilities(r.user)));
  router.get('/copy-preview', handle(r => service.preview(r.user, r.query.program, r.query.source)));
  router.get('/', handle(r => service.list(r.user, r.query.program)));
  router.post('/', handle(r => service.create(r.user, r.body)));
  router.get('/:id', handle(r => service.detail(r.user, r.params.id)));
  router.get('/:id/history', handle(r => service.history(r.user, r.params.id)));
  router.patch('/:id', handle(r => service.update(r.user, r.params.id, r.body)));
  router.delete('/:id', handle(r => service.update(r.user, r.params.id, r.body, true)));
  router.post('/:id/courses', handle(r => service.saveCourse(r.user, r.params.id, null, r.body)));
  router.patch('/:id/courses/:courseId', handle(r => service.saveCourse(r.user, r.params.id, r.params.courseId, r.body)));
  router.delete('/:id/courses/:courseId', handle(r => service.saveCourse(r.user, r.params.id, r.params.courseId, r.body, true)));
  return router;
}
module.exports = { createCriteriaRouter };
