const { randomUUID } = require('node:crypto');
const { QueryTypes } = require('sequelize');
const { object, uuid } = require('../validators/roleWorkflow.validator');
const { studentOwner, currentPlacement, fail } = require('./studentPlacementAccess');
const { schemaReady, requireSchema } = require('./placementCandidateSchema');
const { googleMapsUrl } = require('../validators/googleMapsUrl');
function locationPayload(body) {
  object(body, ['request_id', 'google_maps_url', 'address', 'version']);
  uuid(body.request_id, 'request_id');
  if (!Number.isInteger(body.version) || body.version < 0 || body.version >= 2147483647) fail(400, 'WORK_LOCATION_VERSION_REQUIRED', 'กรุณาเปิดข้อมูลล่าสุดก่อนบันทึก');
  if (body.address !== undefined && body.address !== null && (typeof body.address !== 'string' || [...body.address].length > 2000 || /[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f]/u.test(body.address))) fail(400, 'WORK_LOCATION_ADDRESS_INVALID', 'ที่อยู่เพิ่มเติมต้องไม่เกิน 2,000 ตัวอักษร');
  return { request_id: body.request_id, google_maps_url: googleMapsUrl(body.google_maps_url), address: body.address?.trim() || null, version: body.version };
}
function createWorkLocationService(m) {
  const select = (sql, bind, transaction) => m.sequelize.query(sql, { bind, transaction, type: QueryTypes.SELECT });
  async function read(claims) {
    await studentOwner(m, claims);
    await requireSchema(m, 'work_location');
    const result = await m.sequelize.transaction({ isolationLevel: 'REPEATABLE READ', readOnly: true }, async tx => {
      await m.sequelize.query('SET TRANSACTION READ ONLY', { transaction: tx });
      await studentOwner(m, claims, tx);
      const context = await currentPlacement(m, claims.id, tx);
      if (!context.placement) return { ...context, location: null, can_save: false };
      const [row] = await select('SELECT address,google_maps_url,version,created_at,updated_at FROM public.coop_work_locations WHERE coop_request_id=$id', { id: context.placement.id }, tx);
      return { ...context, location: row ? { ...row, google_maps_url: googleMapsUrl(row.google_maps_url) } : null, version: row?.version || 0, can_save: true };
    });
    await studentOwner(m, claims);
    return result;
  }
  async function save(claims, body) {
    await studentOwner(m, claims);
    await requireSchema(m, 'work_location');
    const values = locationPayload(body);
    return m.sequelize.transaction(async tx => {
      await m.sequelize.query("SET LOCAL lock_timeout='5s'", { transaction: tx });
      await studentOwner(m, claims, tx, true);
      const context = await currentPlacement(m, claims.id, tx, true);
      if (!context.placement) fail(409, 'WORK_LOCATION_PLACEMENT_REQUIRED', context.message);
      if (values.request_id !== context.placement.id) fail(409, 'WORK_LOCATION_PLACEMENT_CHANGED', 'รอบฝึกงานเปลี่ยนแล้ว ร่างยังอยู่ กรุณาเปิดข้อมูลรอบล่าสุดก่อนบันทึก');
      const [current] = await select('SELECT address,google_maps_url,version FROM public.coop_work_locations WHERE coop_request_id=$id FOR UPDATE', { id: context.placement.id }, tx);
      if ((current?.version || 0) !== values.version) fail(409, 'WORK_LOCATION_CONFLICT', 'ข้อมูลเปลี่ยนแล้ว ร่างยังอยู่ กรุณาเปิดข้อมูลล่าสุดก่อนบันทึก');
      if (!current) await select(`INSERT INTO public.coop_work_locations(id,coop_request_id,address,google_maps_url,version)
        VALUES($id,$request,$address,$url,1) RETURNING id`, { id: randomUUID(), request: context.placement.id, address: values.address, url: values.google_maps_url }, tx);
      else if (current.address !== values.address || current.google_maps_url !== values.google_maps_url) await select(`UPDATE public.coop_work_locations
        SET address=$address,google_maps_url=$url,version=version+1,updated_at=CURRENT_TIMESTAMP WHERE coop_request_id=$request RETURNING id`,
      { request: context.placement.id, address: values.address, url: values.google_maps_url }, tx);
      await studentOwner(m, claims, tx);
      const [location] = await select('SELECT address,google_maps_url,version,created_at,updated_at FROM public.coop_work_locations WHERE coop_request_id=$id', { id: context.placement.id }, tx);
      return { ...context, location, version: location.version, can_save: true };
    });
  }
  return { read, save };
}
// Call only after the caller has authorized these exact request IDs. No identity
// or broad student query is performed here. Optional storage never breaks T03/F05.
async function optionalWorkLocations(m, requestIds) {
  const ids = [...new Set(requestIds.filter(Boolean))]; ids.forEach(id => uuid(id));
  try {
    if (!await schemaReady(m, 'work_location')) return { state: 'schema_not_ready', items: [] };
    if (!ids.length) return { state: 'ready', items: [] };
    const rows = await m.sequelize.query('SELECT coop_request_id,address,google_maps_url,version,updated_at FROM public.coop_work_locations WHERE coop_request_id=ANY($ids::uuid[])',
      { bind: { ids }, type: QueryTypes.SELECT });
    return { state: 'ready', items: rows.map(row => ({ ...row, google_maps_url: googleMapsUrl(row.google_maps_url) })) };
  } catch { return { state: 'unavailable', items: [] }; }
}
function workLocationProjection(batch, requestId) {
  if (!requestId) return { state: 'no_placement', location: null };
  const row = batch.items.find(item => item.coop_request_id === requestId);
  return { state: batch.state === 'ready' ? row ? 'saved' : 'empty' : batch.state,
    location: row ? { address: row.address, google_maps_url: row.google_maps_url, updated_at: row.updated_at } : null };
}
module.exports = { createWorkLocationService, optionalWorkLocations, workLocationProjection, locationPayload };
