# F07 Staff Teacher Lifecycle — Round 7 Implementation / Approval Package

27 พฤศจิกายน 2026 (Asia/Bangkok). **SOURCE IMPLEMENTED — SCHEMA / RETENTION APPROVAL PENDING. ไม่ได้ Apply SQL หรือเปลี่ยนบัญชีจริง.** ส่วน Round 7 นี้แทนข้อเสนอที่ว่าไม่มี Delete implementation ใน Round 6; ประวัติเดิมเก็บไว้ด้านล่าง.

## Reactivation: หลักฐานและข้อจำกัด

Source ก่อน Round 6 เขียนทั้ง Teacher.status=inactive และ AdminAccountControl.enabled=false เมื่อ Staff ปิดบัญชี แต่ Reactivate รับเฉพาะ enabled=true. เป็นสาเหตุจาก Source ที่อธิบายบัญชีเก่าจากเส้นทางนี้ได้ **ยังไม่ยืนยันว่าเป็นสาเหตุของบัญชีที่ผู้ใช้รายงาน** เพราะไม่มี API error/ข้อมูลบัญชีจริง และ Docker exec อ่าน metadata ถูกปฏิเสธในรอบก่อน; รอบนี้ไม่ข้ามสิทธิ์หรือเรียกซ้ำ. เตรียม [Read-only pgAdmin SQL](F07_REACTIVATION_DIAGNOSTIC_2026-11-27.sql) สำหรับบัญชีเป้าหมายและ FK/column/trigger จริงแล้ว ไม่ได้รัน.

Teacher ใช้ `status` ไม่ใช่ `is_active`; `is_active` เป็นของ Staff/Admin. Staff ต้อง active มี Session ที่ยังไม่หมดอายุ/ไม่ถูก revoke และมี department ตรง Teacher จริง. Head และ Admin membership ทั้ง active/inactive ได้รับการป้องกัน.

| API condition | Error / remedy |
| --- | --- |
| native inactive + control enabled + audit ready | Reactivate เพิ่ม revocation cutoff/version ก่อนเปลี่ยน status; ไม่เปลี่ยน enabled/password/role/department. |
| control false + latest central account.status receipt after=false | 409 `TEACHER_CENTRAL_HOLD`; ต้องให้ผู้ดูแลส่วนกลางตัดสินใจ. |
| control false แต่ไม่มีหลักฐานยืนยันผู้สั่ง | 409 `TEACHER_CONTROL_ORIGIN_UNKNOWN`; ไม่เรียกว่า Central Hold โดยอัตโนมัติ. ตรวจรายบัญชี; หากผู้ดูแลยืนยันให้เปิด ใช้ Super Admin status workflow ที่มี version/permission/revocation/audit เดิม. |
| ไม่มี control record | 409 `TEACHER_CONTROL_MISSING`; ต้องตรวจที่มา. **Super Admin status เดิมก็ปฏิเสธการเปิด native inactive ที่ไม่มี control** จึงต้องเสนอ backend remediation เฉพาะบัญชีที่ผ่านอนุมัติต่างหาก ไม่เสนอ UPDATE SQL หรือให้ Staff สร้าง control เพื่อหลบ guard. |
| ไม่มี revocation storage / audit schema ไม่พร้อม | 503 `TEACHER_REVOCATION_NOT_READY` / `STAFF_AUDIT_NOT_READY`. |
| Protected / Scope / Session | 403 / 404 / 401 หรือ live guard เดิม; ไม่มีการยกระดับสิทธิ์. |

บัญชีที่ Staff ปิดจาก Source ปัจจุบันจะคง enabled เดิมไว้; เมื่อเดิม enabled=true จะเปิดกลับได้หลังติดตั้ง audit โดยไม่ Reset Password. Token เก่าไม่กลับมาใช้ได้ ต้อง Login ใหม่. ยังรอผู้ใช้ทดสอบจริง.

## Durable Audit และการติดตั้ง

เพิ่ม Model `StaffAccountAuditLog` และ `StaffTeacherRetentionClearance`; auto-discovery เดิมโหลด Model และ PostgreSQL integrity module สำหรับ explicit initialization เท่านั้น. ไม่มี startup sync/alter หรือ migration runner. [DDL ที่เตรียมไว้](../../backend/src/db/staffTeacherLifecycle.sql) เพิ่มสองตาราง สอง functions และ append-only UPDATE/DELETE/TRUNCATE triggers; ไม่เปลี่ยน AdminAuditLog หรือ AccountControl schema เดิม.

Audit ครอบคลุม CREATE_TEACHER / UPDATE_TEACHER / RESET_PASSWORD / DEACTIVATE_TEACHER / REACTIVATE_TEACHER / DELETE_TEACHER. เก็บ actor_id/actor_type/target_id/department/action/created_at/request_id/result/reason และ minimal changes. Request ID เป็น UUID ที่ Server สร้างใหม่ในแต่ละ HTTP request และส่ง X-Request-ID; ไม่ใช่ idempotency key/retry guarantee. Result=SUCCESS หมายถึงเฉพาะ mutation ที่ commit จริง; failed/denied/uncertain requests ไม่สร้าง success receipt และไม่อ้างว่าเป็นระบบ audit ทุก attempted request. Audit failure ทำให้ mutation rollback.

เก็บเฉพาะชื่อฟิลด์ที่เปลี่ยน/สถานะก่อนหลัง/clearance reference ไม่เก็บชื่อ อีเมลจริง รหัสผ่าน Hash Token หรือ Storage path. FK actor→DepartmentStaff RESTRICT; target ไม่มี FK จึงคงหลักฐานหลังลบ Teacher. Clearance ผู้อนุมัติ→SuperAdmin RESTRICT และ target ไม่มี FK เช่นกัน. อายุการเก็บ/ผู้มีสิทธิ์อ่านและ DB roles ยังต้องอนุมัติ; ไม่มี purge job.

**Deployment prerequisite:** Source รอบ 7 บังคับ durable audit สำหรับการเขียนข้อมูลทั้ง 6 แบบ; ก่อน schema พร้อมจะปฏิเสธ 503 โดยไม่บันทึกข้อมูลบางส่วน. การอ่าน/ค้นหา/รายละเอียดเดิมยังใช้ได้ และ UI แสดงเหตุผล. ต้องประสาน apply DDL หลังอนุมัติก่อนเปิด mutations; ไม่ deploy Source นี้โดยถือว่า DDL ถูกติดตั้งแล้ว.

Readiness อ่าน physical columns/types/nullability, actor FK RESTRICT, ไม่มี target FK, PK, unique request index, validated checks และ append-only trigger/function body ที่คาดไว้. ตรวจซ้ำโดยไม่ cache; lock audit schema ตลอด transaction. ไม่ใช้ console เป็น durable fallback.

## Permanent Delete / Retention V1 ที่รออนุมัติ

มีเส้นทาง `destroy` จริงใน DELETE API แล้ว แต่ต้องครบทุกเงื่อนไข: exact scope/nonprotected/inactive/control enabled, audit พร้อม, clearance ตรงข้อมูลปัจจุบัน, FK/model/app dependencies/triggers/rules/private storage ผ่าน และพิมพ์ DELETE. ตรวจซ้ำภายใต้ ADMIN_LOCK/Teacher row+table locks และ dependency table locks ก่อน revoke session + audit insert + Teacher destroy ใน transaction เดียว. Backend สำเร็จจึงคืน deleted/preserved_audit/sessions_revoked=true; cleanup=not_required/files_deleted=false. FK conflict ย้อนทั้งรายการและตอบ409; ไม่ cascade/null/unlink เพื่อให้ลบได้.

นโยบาย V1 ที่เสนอเป็น **เก็บทุกความสัมพันธ์/ไฟล์/Google Identity**: พบสิ่งใดให้ปฏิเสธและใช้ Deactivate. ไม่ลบ Google mapping, auth proofs หรือ private old/staged bytes; คง revocation tombstone และ audit ทั้งสองระบบ. ไม่เพิ่มนโยบาย cleanup/subject reassignment โดยปริยาย.

[Clearance SQL template](F07_RETENTION_CLEARANCE_2026-11-27.sql) เป็นรายการเขียนข้อมูลที่ **ยังไม่อนุมัติ/ไม่รัน** สำหรับผู้ปฏิบัติการ DB ที่ได้รับมอบหมายหลังตรวจบัญชีเฉพาะราย; ไม่มี Staff API สำหรับสร้าง clearance. ต้องอนุมัติ policy NO_RETAINED_DEPENDENCIES_V1 และให้ผู้มีสิทธิ์ accounts.write/accounts.status รับรองว่าไม่มีข้อมูลต้องเก็บ รวมชื่อใน snapshot/ข้อมูลเข้ารหัส/ข้อมูลไม่ผูก UUID. SQL ต้องระบุ UUID/scope/updated_at ที่มี microseconds/control version+cutoff ที่ตรวจไว้เอง; placeholders ไม่ตรงจะยกเลิก.

Clearance ผูกกับ dependency_revision ซึ่งคำนวณจาก table OID/column definitions และ tuple tableoid/ctid/xmin ของ application tables (public และ external FK children); **ไม่อ่าน/Hash ค่า credentials หรือเนื้อหาบัญชี**. เปลี่ยนแถว/Schema หลัง review จะไม่ตรง จึงต้องทบทวนใหม่. Audit/control tombstones/clearance ที่ตั้งใจเก็บไม่นับใน revision; control ของเป้าหมายยังเทียบ version/cutoff/enabled แยก. Admin reviewer ต้อง active/มี permissions และไม่ถูก central disable.

V1 อนุรักษ์ข้อมูลมาก: แม้ข้อมูลที่ไม่เกี่ยวข้องเปลี่ยนก็ทำให้ clearance หมดความใช้ได้; การลบ lock application tables ชั่วคราว (lock timeout5s/statement15s) เพื่อกันข้อมูลเปลี่ยนระหว่างตรวจและ commit. บัญชีมีรูป/Google/history หรือ storage ยืนยันไม่ได้ลบไม่ได้. ฐานขนาดใหญ่/การเขียนพร้อมกันอาจได้409/timeout ต้องทบทวนในช่วงที่ผู้ดูแลควบคุมการเขียน; **ยังไม่ผ่าน runtime/performance acceptance**. ไม่ทำ concurrent schema deployment ระหว่าง approval/delete. การปรับให้ละเอียดกว่านี้ต้องมี ownership/retention policy ที่อนุมัติ ไม่ขยายรอบนี้.

## Approval / Rollback Plan

1. อนุมัติสองตาราง/append-only functions+triggers, retention/ผู้ดู audit และ policy V1/clearance process/DB role separation ก่อน Apply. ตรวจ instance/DB16/public และสำรองข้อมูลตามกระบวนการของผู้ดูแล.
2. ผู้ใช้/ผู้ดูแล Apply DDL เองเมื่ออนุมัติ; script ตรวจ target และปฏิเสธ schema ที่มีอยู่ ไม่ drop/alter/backfill. App role ควร SELECT+INSERT audit, SELECT clearance; clearance INSERT สำหรับผู้ปฏิบัติการ DB แยกเท่านั้น. ไม่มี GRANT ให้ actor ผู้ใช้หรือแก้ .env ในงานนี้.
3. ก่อน COMMIT หาก DDL ผิดพลาดใช้ ROLLBACK ใน transaction เดิม; ไม่มี Teacher rows ถูกแก้โดย DDL. หลัง COMMIT ให้เก็บตาราง/functions/guards/records ทั้งหมด แม้ rollback application version; ไม่ DROP/TRUNCATE/ปิด trigger เพื่อย้อนเวอร์ชัน. หยุด Staff mutations ที่ edge/maintenance ก่อน rollback ไป Source เก่าที่มีเพียง console audit; รักษาการอ่านและข้อมูล.
4. การลบที่ commit แล้ว **ไม่มี inverse SQL สร้าง Teacher กลับอัตโนมัติ**. ต้องผ่าน incident recovery/backup ที่อนุมัติ; เก็บ revocation tombstone ต่อเนื่องและห้าม revive sessions. ยังไม่มีบัญชีถูกลบในการพัฒนานี้.

**Pending:** actual affected-account diagnostic / actual schema metadata จากผู้ใช้, schema+retention/roles approval, target-specific clearance, runtime/manual acceptance. **Tests: NOT RUN — USER-OWNED TESTING. FINAL STATUS: PENDING USER ACCEPTANCE.**

---

## Historical Round 6 Proposal — superseded where specified above

# F07 Staff Teacher Lifecycle / Durable Audit Proposal

27 พฤศจิกายน 2026 (Asia/Bangkok). **PROPOSAL ONLY — PENDING DECISION. ไม่มีการอนุมัติ/Apply Schema ในRound6.**

## เหตุผลและขอบเขต

`AdminAuditLog.actor_id` อ้างSuperAdminด้วยFK RESTRICT (`backend/src/models/adminAuditLog.model.js:6`). Staff actor UUIDจึงใช้ตารางเดิมเป็นDurable Auditไม่ได้ และห้ามปลอมSuper Admin actor/สร้างAdmin membershipเพื่อเขียนLog. F07เดิมบันทึกApplication eventหลังCommitเท่านั้น ไม่เทียบเท่าDurable Audit. ตามคำสั่งRound6 **Permanent Deleteยังไม่เปิดใช้** แม้บัญชีไม่มีประวัติ; GETdeletion-planคืนallowed=falseและDELETEปฏิเสธทุกครั้ง ไม่มีdestroy/unlink/cleanup pathหรือFlagให้เปิดข้าม.

`AdminAccountControl` มีenabled/revoked_before/versionแต่ไม่มีผู้สั่งระงับ/เหตุผล/ที่มา (`adminAccountControl.model.js:5–8`). Central enabled=falseของบัญชีเดิมจึงแยกStaff-deactivatedกับAdmin-suspendedอย่างพิสูจน์ไม่ได้. **ไม่ใช้การไม่มีAdminAuditเป็นหลักฐานว่าStaffสั่ง และไม่Auto-backfill.**

## ส่วนที่ทำได้โดยไม่เปลี่ยนSchemaในRound6

- Staff Deactivateใหม่: status=inactiveและเพิ่มrevocation tombstone/versionในTransaction โดยไม่เปลี่ยนcentral enabled; หากมีCentral Holdเดิมต้องคงไว้. Live BackendยังปฏิเสธบัญชีinactiveและTokenเก่าผ่านrevoked_before.
- Reactivate: เฉพาะsameDepartment/nonHead/nonAdmin/statusinactiveและมีControl enabled=trueที่ยืนยันจากDB; bumprevoked_beforeแบบmonotonic/versionก่อนstatusactive. ไม่เขียนenabled=true ไม่ResetCredential/Role/Scope/permissions และForced Changeคงเดิม. LegacyCentralDisabled/NoControlให้ผู้ดูแลตรวจสอบผ่านWorkflowที่มีสิทธิ์ ไม่รันSQLแก้ข้อมูลอัตโนมัติ.
- Delete preflightอ่านFKจริงทั้งหมดรวมcomposite/CASCADE/SET NULL, Registered Model references, Polymorphic actor/review IDs, JSON snapshots, triggersและownerStorage. ทุกrelationship/historyถือเป็นเหตุเก็บรักษา ไม่Cascade/nullFKเพื่อให้ลบได้. Snapshotที่มีเพียงชื่อหรือEncrypted recordsยังไม่มีapprovedownership/retention classification จึงไม่ถือว่าไม่มีUUIDแล้วปลอดภัย.
- Tombstone/Existing Audit/Private bytesคงไว้. Cleanup status=not_startedและfiles_deleted=falseเสมอ เพราะไม่ได้เปิดDelete. ไม่มีชื่อPath/Hash/TokenในResponseหรือเอกสาร.

## Schemaที่เสนอให้พิจารณา (ยังไม่Implement)

ใช้Model-driven initializationตามRepository ไม่มีMigration runner/Startup sync/alter. ตัวอย่างModel `StaffAccountAuditLog` / table `staff_account_audit_logs` ใหม่ โดยไม่เปลี่ยนFKของAdminAuditLogเดิม:

| Field | ข้อเสนอ |
| --- | --- |
| id | UUID primary key |
| actor_staff_id | UUID NOT NULL references department_staffs.id, RESTRICT; นโยบายเก็บตัวตนผู้กระทำเมื่อบัญชีStaffถูกลบต้องอนุมัติ |
| action | VARCHAR(80) NOT NULL: teacher.deactivate/reactivate/delete |
| target_type / target_id | teacher / UUIDเป้าหมาย; targetไม่ใช้FKที่ลบLogตามบัญชีเพื่อให้Auditอยู่หลังDelete |
| department | Scopeที่Backendยืนยัน ณ เวลาทำรายการ; ความจำเป็น/retentionต้องอนุมัติ |
| changes | JSONBเก็บเฉพาะชื่อฟิลด์/สถานะก่อนหลังและผลRevocation ไม่เก็บชื่อEmailCredentialHashJWT/Storage path |
| request_id / created_at | Unique idempotency correlationและเวลาServer |

ต้องมีappend-only guard/สิทธิ์DBจำกัดUPDATE/DELETE, Atomic audit insertในTransactionเดียวกับMutation, ตรวจPhysical schemaตรงModelก่อนเปิดfeature และDurable retentionที่ผู้ใช้อนุมัติ. Console eventไม่ใช้แทนการเขียนAuditสำเร็จ. จัดทำExact DDL/Model/Integrity/Deployment/Rollbackแยกหลังอนุมัติหลักการและรายละเอียด ไม่รันDDLจากProposalนี้.

หากต้องการเปิดLegacyInactiveโดยStaff ให้พิจารณาLifecycle hold recordแยกที่ระบุsource actor/เหตุผล/authorization เช่นstaff-only deactivation record แต่ต้องไม่เปลี่ยนcentral Admin hold policy. ไม่มีการเพิ่มfieldหรือเขียนข้อมูลที่มาย้อนหลังในRound6.

## Pending Decisions ก่อนเปิดPermanent Delete

1. อนุมัติStaff Durable Audit schema/สิทธิ์append-only/ระยะเก็บ/ผู้ดูAudit และการรักษาStaff actor reference.
2. Academic Retention Policy: ประเภทข้อมูล/Immutable snapshots/Audit/การอนุมัติ/ชื่อผู้กระทำที่ต้องรักษา รวมข้อมูลที่ไม่ผูกFKและEncrypted records. ไม่เดาระยะเวลาเก็บหรือลบHistory.
3. GoogleIdentity/Auth records: กรณีใดอนุญาตunlink/purge, ต้องป้องกันSubjectถูกนำไปผูกคนอื่นผิดPolicy; session/tombstoneต้องรักษาการเพิกถอนแม้Teacherrowหาย.
4. Private Storageเดิมเก็บold/stagedbytesไว้. ต้องอนุมัติขอบเขตAccount-owned deletion/RetentionและCleanup outbox/retry/ผู้รับผิดชอบเมื่อCleanupล้มเหลวก่อนเพิ่มPhysical unlink. รูปหรือไฟล์ค้างในRound6ยังเป็นBlocker ไม่ลบทดลอง.
5. Approved DB lock order/Row revision confirmation/Idempotency และการตรวจDependenciesซ้ำในDelete transaction. CurrentDELETEตรวจภายใต้locksแต่ปฏิเสธเสมอ ยังไม่ใช่การรับรองFutureDeleteปลอดภัยจากการมีFKอย่างเดียว.

## หลังอนุมัติ (งานถัดไป ไม่เริ่มในRound6)

เพิ่มModel+Integrity+Explicit reviewedDDLและdeployโดยผู้ใช้; ImplementDurableAudit/Retention classifier/Deletionที่ปลอดภัยภายใต้LocksตามWorkflowอื่น, เพิกถอนSessionและเก็บTombstone, Commitก่อนทำCleanupผ่านOutboxที่ทำซ้ำได้. Responseต้องแยกdeletedกับcleanup_pending/failedและห้ามRetryDBDeleteเมื่อผลCommitไม่แน่นอน. การถอยเวอร์ชันต้องเก็บAudit/Refs/Filesไม่Dropข้อมูล. ห้ามปิดTrigger/FKหรือCascadeประวัติ.

**Tests: NOT RUN — USER-OWNED TESTING.** ไม่มีการลบบัญชีจริง/ไฟล์จริง/ApplyDDLหรือผลทดสอบRuntimeจากCodex. รายการตรวจรับRound6อยู่ในHANDOFF_fitm-intern.md.
