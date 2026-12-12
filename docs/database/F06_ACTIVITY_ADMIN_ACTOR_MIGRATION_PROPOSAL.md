# F06 — Super Admin activity actor migration proposal

12 December 2026 · Asia/Bangkok · SQL PREPARED / NOT APPLIED / ADMIN WRITES BLOCKED

## Confirmed source contract

- `coopActivity.model.js`: `created_by`/`updated_by` belong to DepartmentStaff; schemaIntegrity references `department_staffs(id)` with RESTRICT.
- `coopActivityHistory.model.js`: `staff_id` belongs to DepartmentStaff; `coopActivity.service.js` checks a live Staff and writes staff_id/name on every activity revision.
- `coopActivityGroup` has version/CAS but no genuine Admin actor history. A role expansion must also attribute group changes.
- `/api/coop-activities/staff` requires the authenticated Department Staff identity. Admin workspace activities are read-only under live Admin authorization.
- Approved policy is Staff + Super Admin management, Student read-only. Policy authorization does not supply a missing audit identity or make Admin a Staff.

## Proposed forward migration and source integration

1. Standalone executable scripts are now prepared from Models, schemaIntegrity, postgresIntegrity and the applied annual SQL. Each script checks its required actual PostgreSQL16/intern_system/public catalog when the user runs it. **No live catalog was inspected and no SQL was executed by Codex.** A mismatch must stop activation, not trigger data repair or a guessed mapping. This preparation supersedes the earlier proposal's requirement to inspect live catalog before writing scripts, as explicitly authorized by the current task.
2. Keep Staff FK columns and historical rows. Add typed Admin creator/updater references to activities and a typed Admin reference to activity history; exactly one Staff/Admin identity per creator, updater and history event. Use real `super_admins` identity only after target inspection, RESTRICT retention and explicit validated CHECKs. A text role alone is insufficient.
3. Preserve all existing snapshots/rendered history. Add actor type to new event projection, preserving saved legacy actor names; do not rewrite previous snapshots to an invented Admin. Keep activity history append-only.
4. Add append-only group mutation attribution in the same transaction as group CAS. Prefer an existing suitable audit adapter after checking its storage contract; otherwise propose a minimal typed group-history table with real Staff/Admin FKs and snapshots. No silent unaudited Admin group writes.
5. Update Sequelize associations/Integrity and runtime readiness alongside the additive migration. Staff and Admin service entry points must receive a server-built actual actor, verify it live, lock the genuine principal, and recheck before commit; never accept role/staff/admin IDs from the request body.
6. Add scoped Admin activity read/manage permission checks using existing Admin policy and department scope. Do not grant accounts automatically or expand unrelated privileges. Register Admin routes only with readiness+permission gates. Reuse the same business validation, target-year constraints, CAS, creation-key replay and duplicate guard. Align UI capabilities with server readiness.
7. Keep Student/Public projections on their existing allowlists. Batch creation may remain sequential existing single-item calls, with actual actor history for each successful item; no atomic-batch claim.

## Activation and acceptance requirements

Prepared **new** Target/Preflight/Forward/Postflight files below; applied 20261210 annual SQL is unchanged. Preflight checks FK targets, genuine actors, retained counts and invalid references. Forward is transactional, with locks/timeouts and no data reset. Postflight verifies typed FK columns, exactly-one CHECKs, validated indexes/constraints and retained counts/history. The user applies approved SQL manually; no SQL was executed here.

Required follow-up coverage: live Staff/Admin authorization, Student/unauthenticated rejection, genuine actor attribution for create/edit/publish/cancel/group writes, idempotent replay under each principal, CAS conflicts, transaction rollback/audit failure, unchanged historical snapshots, no private-field leaks. Browser, PostgreSQL concurrency and user acceptance remain pending. Do not enable Admin write routes or emulate Staff until these contracts are activated.

## Current delivery boundary

Staff modal/batch/duplicate/read-only preview can use the existing API without this migration. Super Admin management is **BLOCKED BY UNVERIFIED ACTOR STORAGE + PENDING BACKEND INTEGRATION**, with current read-only access preserved. This document explains the separately executable SQL; it is not deployment approval or evidence of a database change.

## Schema ก่อนและหลัง

| Storage | ก่อน | หลัง Forward ที่เสนอ |
|---|---|---|
| coop_activities creator | created_by NOT NULL → department_staffs.id | created_by nullable + created_by_admin nullable → super_admins.id; num_nonnulls(...)=1 |
| coop_activities updater | updated_by NOT NULL → department_staffs.id | updated_by nullable + updated_by_admin nullable → super_admins.id; num_nonnulls(...)=1 |
| coop_activity_history actor | staff_id NOT NULL → department_staffs.id | staff_id nullable + admin_id nullable → super_admins.id; num_nonnulls(...)=1 |
| coop_activity_group_history | ไม่มี | Revision history: id/group_id/version/action/staff_id/admin_id/actor_name/reason/snapshot/created_at; typed FKs + exactly-one actor + unique(group_id,version) |

ทุก FK ใหม่ใช้ ON DELETE RESTRICT / ON UPDATE NO ACTION. FK Staff เดิมไม่ถูกลบหรือเปลี่ยน และไม่แปลง Staff ID เป็น Admin ID. Actor type มาจากคอลัมน์ FK ที่มีค่า ไม่เก็บ role text ซ้ำที่อาจขัดกับ FK. Creator ทั้ง Staff และ Admin เปลี่ยนไม่ได้; updater เปลี่ยนชนิดได้เมื่อ service เขียนชุด actor ให้ครบใน transaction/version ใหม่. บัญชีที่ถูกปิดใช้งานยังคง FK เพื่อรักษาประวัติ แต่ไม่มีสิทธิ์ Mutation ใหม่.

`super_admins.id` เป็นหลักฐาน FK ของ Admin ทั้ง Legacy Admin และ Teacher-backed Admin grant. `resolveAdminPrincipal()` คืน principal.id = grant.id; ห้ามใช้ Teacher JWT id/teacher_id แทน grant.id. Snapshot actor_name ของรายการเดิมคงเดิม ไม่เอาชื่อปัจจุบันมาเขียนทับ. New-event role/name ต้องสร้างจาก authenticated principal ฝั่ง server.

Group history เป็น business revision history ไม่ใช่ generic audit table ใหม่สำหรับทุก Feature. ตรวจ shared audit adapters แล้ว: admin รับเฉพาะ Admin, staff_account ผูก Staff/account action contract, f05 ผูก F05 resource/action allowlist; ไม่มี storage ที่ให้ทั้ง typed actor + Group FK + unique revision โดยไม่เปลี่ยนโมดูลอื่น. จึงใช้ Group History แบบเดียวกับ Activity History. ไม่สร้าง creator/history ย้อนหลังให้ Group เดิมที่ไม่มีหลักฐาน; event แรกของ Group เก่าอาจเป็น updated version > 1.

## SQL package และขั้นตอนที่ผู้ใช้เป็นเจ้าของ

| ไฟล์ใน backend/src/db/migrations/ | หน้าที่ |
|---|---|
| [20261212_coop_activity_admin_actor_preflight.sql](../../backend/src/db/migrations/20261212_coop_activity_admin_actor_preflight.sql) | Read-only target/catalog/business guards, PK/FK/unique-index fields, annual readiness, CAS/history functions+triggers, actor references, detect already/partial activation, counts |
| [20261212_coop_activity_admin_actor_forward.sql](../../backend/src/db/migrations/20261212_coop_activity_admin_actor_forward.sql) | Transaction เดียว, recheck ก่อน DDL, เพิ่ม 3 UUID columns/6 typed FKs/4 XOR CHECKs/Group History+revision keys+5 actor indexes, เพิ่ม Admin-creator guard และ immutable group/history TRUNCATE guards |
| [20261212_coop_activity_admin_actor_postflight.sql](../../backend/src/db/migrations/20261212_coop_activity_admin_actor_postflight.sql) | Read-only ตรวจ types/nullability, ทั้ง 15 constraints ใหม่, indexes, guard bodies/enabled triggers, existing CAS/history/annual contracts, actor counts และ constraint catalog |

1. Review SQL ทั้งสามไฟล์และ Backup ก่อน Apply. ใช้ pgAdmin Query Tool บน PostgreSQL16 / intern_system / public; ไม่ใช้ CLI runner/db:init/db:reset/sync. หยุด Activity/Group/Account writes ชั่วคราวตลอด Preflight → Forward → Postflight เพื่อให้ count comparison มีความหมาย. ไม่เลือก Apply เฉพาะบาง statement.
2. Run Preflight ทั้งไฟล์และเก็บ Data Output + Messages (counts ไม่จำเป็นต้องเป็นศูนย์). หาก exception ให้หยุดและ `ROLLBACK;` ใน Query Tool ก่อนวิเคราะห์; ห้ามซ่อม actor ด้วย ID ที่สร้างเอง. Preflight ปฏิเสธ RLS/inherited/partitioned tables และ session_replication_role ที่ไม่ใช่ origin เพื่อไม่ซ่อนข้อมูลหรือข้าม Trigger.
3. หลัง Review/อนุมัติผล Preflight จึง Apply Forward **ครั้งเดียว**. lock_timeout 5s, statement_timeout 120s ต่อ statement; SHARE บน principals และ ACCESS EXCLUSIVE บน Activity/History/Group/Target ทำให้ readers/writers รอได้ จึงใช้ maintenance window. ข้อมูลใหญ่ต้องประเมิน temp space/lock duration ก่อน; ไม่เพิ่ม timeout หรือ bypass guard เพื่อฝืน Apply.
4. Forward เก็บ **ทุกคอลัมน์เดิมทุก Row** ของ Activity/History/Group/Target ใน temp snapshot แล้วเทียบแบบ EXCEPT ALL สองทางก่อน COMMIT โดยตัดเฉพาะ 3 คอลัมน์ใหม่ออก. ไม่มี UPDATE/DELETE/Backfill/Seed บนข้อมูลเดิม. actor_name/snapshot/creation_key/hash/version/dates/targets/presentation อยู่ใน preservation comparison ทั้งหมด. Temp snapshot ถูกลบอัตโนมัติเมื่อ Commit/Rollback และไม่แสดงข้อมูลส่วนบุคคลใน Data Output.
5. Forward ตรวจ readiness ของโครงสร้างใหม่ภายใน Transaction ก่อน Commit อีกครั้ง. ถ้า statement ใดผิดพลาดให้ ROLLBACK ทั้งชุด; ไม่มี IF NOT EXISTS/การซ่อม partial schema. ตรวจ Messages ว่าไม่มี error และ COMMIT สำเร็จจริง; **การมี Final SELECT output เพียงอย่างเดียวไม่ใช่หลักฐานการ Activate** หาก client ยังส่ง statement ต่อหลัง error.
6. Run Postflight ทั้งไฟล์ เก็บ Messages + Data Output. Activity/History/Group/Target counts และ Staff attribution counts ต้องตรง Preflight ขณะ writers หยุด, admin_created_activities/admin_history/group_history = 0 ทันทีหลัง migration. ตัวเลขศูนย์นี้เป็น expected NEW storage ณ activation ไม่ใช่สมมติฐานว่าข้อมูลเก่าว่าง. Forward พิสูจน์ equality รายแถวใน Transaction; Postflight คนละ session พิสูจน์ได้เฉพาะโครงสร้าง/สภาพปัจจุบันและเทียบ count กับหลักฐาน Preflight ไม่แทน Backup.
7. ตรวจผลผู้ใช้ก่อนเริ่ม source integration/เปิด Admin write. `admin_writes_enabled_by_this_script=false` ทุกไฟล์; SQL ไม่เพิ่ม Permission/Grant/Route/Account. SQL activation ไม่ใช่ automated tests, concurrency, browser หรือ user acceptance.

PK/FK ตรวจ ordered catalog fields พร้อม namespace/delete/update/validation. CHECK/function เปรียบเทียบ source definition อย่างระวังและ normalize CRLF/outer whitespace; equivalent rendering ที่ต่างอาจถูกปฏิเสธเพื่อให้ Review แทนการยอมรับเงียบ. Annual CHECKs ตรวจการมีอยู่/validated พร้อมหลักฐาน 20261210 postflight เดิม ไม่อ้างว่าได้ตรวจนิยามทั้งหมดกับ live catalog. Final SELECT อยู่ท้ายไฟล์ตาม pgAdmin convention; อ่าน exception/Messages ร่วมเสมอ.

## Compatibility และ Backend ที่ต้องทำหลัง SQL verified

- **Models/Integrity:** เพิ่ม nullable typed Admin associations, exactly-one validations, Group History model + auto-discovery registration/constraints/indexes/functions/triggers และ readiness ของโครงสร้างใหม่นี้. ห้ามเรียก model-driven init บน live DB เพื่อซ่อม unmodeled columns. Models ปัจจุบันยังไม่รู้จักคอลัมน์ใหม่; scripts ไม่ได้ทำให้ integration นี้เสร็จ.
- **Authenticated actor:** สร้าง `{role,id,name}` จาก live Staff หรือ `resolveAdminPrincipal()` เท่านั้น; ล็อก principals และตรวจ active/account/session/Teacher grant stamp/expiry/permission ภายใน transaction เดียวกับ write; recheck ตาม authorization contract. Request body ไม่เลือก actor. Legacy Admin และ Teacher-backed grant ต้องได้ชื่อจริงจาก principal โดยไม่อ่าน credentials ลง audit.
- **Create/Edit/Publish/Cancel:** set creator/updater ให้ Staff/Admin ฝั่งเดียว, clear updater อีกฝั่งเมื่อเปลี่ยนชนิด actor, set history staff_id/admin_id ให้ตรง principal, เพิ่ม actor projection สำหรับ management history โดยคง saved snapshots เดิม. Publish ใช้ created/updated event + snapshot.status/published_at ตาม enum เดิม ไม่เพิ่ม action='published' ที่ CHECK ปัจจุบันไม่รองรับ.
- **CAS/Idempotency:** ใช้ advisory-lock query แยก readiness เหมือนเดิม; replay ownership เปรียบเทียบ role + ID ไม่ใช้ UUID อย่างเดียว แม้ Staff/Admin UUID เท่ากัน. Creation-key unique/creation_hash/legacy replay/group rename snapshot/duplicate-key guard คงเดิม. Update ยัง lock row/expected version; activity + targets + audit ต้อง commit/rollback พร้อมกัน.
- **Group audit:** ทุก create/update ของทั้ง Staff/Admin ต้องเขียน Group History หลัง Group CAS ใน transaction เดียวกัน พร้อม genuine actor/snapshot/version/action/reason. Audit failure ต้อง rollback mutation. SQL ไม่สามารถรู้ JWT principal และไม่สร้าง Group events แทน service. วางแผน maintenance/source deployment ให้ไม่เกิดช่วงที่อ้างว่าทุก Group write audited ทั้งที่ยังใช้ service เก่า.
- **RBAC/routes/controller:** F06 มี inline route handlers ใน coopActivities.routes.js ไม่มี coopActivities.controller.js แยก. รักษา /staff middleware เดิม; เพิ่ม Admin entry point ผ่าน live Admin authorization/development gate/explicit capabilities หลัง readiness verified เท่านั้น. ไม่ reuse overview/accounts.read เป็นสิทธิ์ write. ปัจจุบัน Admin permission allowlist ยังไม่มี F06 read/manage; การตั้งชื่อ/เปิด capability และ DB permission CHECK ที่เกี่ยวข้องต้องออกแบบใน follow-up ที่ได้รับอนุมัติ ไม่อยู่ใน Actor SQL ชุดนี้ และไม่ Auto Grant.
- **Visibility:** ไม่เปลี่ยน Student/Public allowlists, published_at NOT NULL, status published/canceled หรือ Public show_on_index=true; ไม่คืน actor/admin IDs/history/internal notes ไปยัง Student/Public. Presentation columns เป็น layout ไม่ใช่ target permission. Current F06 shared calendar ไม่มี department_id บนกิจกรรม; ถ้าจะเพิ่ม department partition ต้องมี Requirement แยก ไม่อนุมาน scope จาก Staff email/Teacher grant.

## Preservation / rollback considerations

- ไม่แก้ applied 20261210 SQL, existing CAS/history function bodies, Staff FKs, Activity/Group/Target records, historical snapshots หรือ permissions. เพิ่ม Trigger Admin creator แยกเพื่อรักษา CAS guard เดิม. History rows ยัง append-only และเพิ่ม TRUNCATE guard; ordinary service ไม่ UPDATE/DELETE history อยู่แล้ว.
- หาก Forward ล้มเหลวก่อน COMMIT: PostgreSQL rollback DDL/constraints/indexes/temp snapshots ทั้ง Transaction; ผู้ใช้ต้องจบ aborted transaction ด้วย ROLLBACK ก่อนทำต่อ. ตรวจ schema ใหม่ ไม่ assume ว่าสำเร็จจากข้อความ SELECT.
- หลัง COMMIT: ไม่จัดทำ destructive Down script ที่ drop actor columns/history เพราะอาจมี Admin events/Group revisionsแล้ว. Safe operational rollback คือหยุด Admin writes, เก็บ additive schema/history/FKs ไว้ และใช้ read-only management จนแก้ integration. การย้อนเป็น Staff-only writer ต้องตรวจว่าบริการเก่าจัดการแถว Admin ได้ถูกต้อง; **ไม่ deploy old writer blindly บน Admin-owned rows** และไม่เปลี่ยน attribution เป็น Staff.
- หากจำเป็นต้องถอย DDL จริง ให้มี task/backup/catalog/dependency review ใหม่และพิสูจน์ว่าไม่มี Admin refs/Group history หรือข้อมูลที่จะสูญเสีย. ห้ามลบประวัติหรือปิด constraint เพื่อให้ย้อนผ่าน. ไม่ assume ว่า database ยังเป็น 0 rows จากหลักฐาน pgAdmin ครั้งก่อน.

## Verification boundary / next task

Static SQL/source compatibility review, dataset text consistency, UTF-8, diff และ preservation เท่านั้น. ไม่มี PostgreSQL parser/server/live catalog, SQL execution, product tests, Docker หรือ runtime concurrency validation. Scripts **PREPARED FOR REVIEW — NOT ACTIVATED**; schema readiness errorsต้อง Review จากหลักฐานผู้ใช้ก่อนแก้.

NEXT TASK: ผู้ใช้ Review SQL package แล้วทำ Preflight แบบ read-only ผ่าน pgAdmin ส่ง Data Output/Messages มาให้ตรวจ ก่อนพิจารณา Forward activation. Reference image/Group mapping review เป็นส่วนอิสระที่ยังรอหลักฐาน; ดู [ตาราง Mapping](../reference/F06_CALENDAR_2569_MAPPING.md). **Tests: NOT RUN — USER-OWNED TESTING.**
