const { WorkflowError, object, text } = require('./roleWorkflow.validator');
const EDITABLE = ['first_name', 'last_name', 'academic_title', 'major'];
function teacherValues(body, creating = false) {
  object(body, creating ? [...EDITABLE, 'email'] : EDITABLE);
  if (creating && ['first_name', 'last_name', 'email'].some(key => !Object.hasOwn(body, key)))
    throw new WorkflowError('กรุณากรอกชื่อ นามสกุล และอีเมล');
  const values = {};
  for (const [key, raw] of Object.entries(body)) {
    if (['academic_title', 'major'].includes(key)) {
      // Teacher Model / self-profile contract uses nullable free-text titles;
      // major membership is checked against the existing catalog in the service.
      values[key] = raw === null || typeof raw === 'string' && !raw.trim() ? null : text(raw, key);
      if (values[key] && /[\u0000-\u001f\u007f]/.test(values[key])) throw new WorkflowError('ข้อมูลมีอักขระที่ไม่รองรับ');
    } else if (key === 'email') {
      values.email = text(raw, 'email', 254).toLowerCase();
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(values.email)) throw new WorkflowError('รูปแบบอีเมลไม่ถูกต้อง');
    } else {
      values[key] = text(raw, key);
      if (!/^[\u0e01-\u0e3a\u0e40-\u0e4e]+(?:[ '-][\u0e01-\u0e3a\u0e40-\u0e4e]+)*$/.test(values[key]))
        throw new WorkflowError('ชื่อและนามสกุลต้องเป็นภาษาไทย ไม่มีตัวเลขหรือคำนำหน้า');
    }
  }
  return values;
}
module.exports = { teacherValues };
