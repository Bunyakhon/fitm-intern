// Synthetic boundary cases only; no connection, fixtures, accounts or data writes.
const test = require('node:test');
const assert = require('node:assert/strict');
const { mutationPayload, jobDeleteStateReason } = require('../src/services/f05Mutation.service');
const valid = () => ({confirmed:true,version:'a'.repeat(64),reason:'แก้ไขรายการที่บันทึกผิด',request_id:'11111111-1111-4111-8111-111111111111'});
test('requires explicit confirmation, opaque version, reason and request UUID', () => {
  assert.equal(mutationPayload(valid()).reason,valid().reason);
  for (const patch of [{confirmed:false},{version:''},{version:'A'.repeat(64)},{reason:'\ufeff  '},{reason:'x'.repeat(2001)},{reason:'a\u0000b'},{request_id:'invalid'}]) assert.throws(() => mutationPayload({...valid(),...patch}));
});
test('does not accept caller-supplied actor, role or permission', () => {
  for (const key of ['actor','department_staff_id','super_admin_id','role','permission','force']) assert.throws(() => mutationPayload({...valid(),[key]:true}));
});
test('publication state alone does not block delete; references decide hard delete or archive', () => {
  for (const status of ['published','withdrawn','rejected','expired']) assert.equal(jobDeleteStateReason({status}),null);
  for (const field of ['published_at','reviewed_at','withdrawn_at']) assert.equal(jobDeleteStateReason({status:'pending_review',[field]:new Date('2026-11-29T00:00:00Z')}),null);
  assert.ok(jobDeleteStateReason({archived_at:new Date('2026-11-29T00:00:00Z')}));
});
test('unpublished state alone is only a candidate; transaction must still inspect dependencies', () => {
  assert.equal(jobDeleteStateReason({status:'pending_review'}),null);
  assert.equal(jobDeleteStateReason({status:'pending_email_verification'}),null);
});
