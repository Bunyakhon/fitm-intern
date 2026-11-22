# Super Admin Approval Policy and Implementation Preparation

## Current Approved Policies Implementation

22 พฤศจิกายน2026 (Asia/Bangkok). **APPROVED POLICY:** D01ทั้ง5Operationsแบบdepartment-scoped, D02 sameAdminสองขั้นแยกCommand/Transaction/Audit, Append-onlyHistory, OfficialDelegationRequired, D08 six-stagePlanningไม่ใช่Execution. แทนPendingเดิมของส่วนนี้;ไม่อนุญาต tests/SQL/DB/grants/activation

**IMPLEMENTED SOURCE:** approved permission resolver/live principal/request relationship/scope comparator/audit provenance; newclosed activationguard; Writerreuseเดิมและเพิ่มprepared read-onlyHistoryservice/controller; Signatorystructuralcontract+closed authorityguard. **BLOCKED TECHNICALLY:** nativeAdminไม่มีdepartmentและTeacher membershipไม่ใช่scopegrant จึงปิดscope loader503จนมีverifiedmanaged registry/Adminscopestore. ไม่มีtrustedstoreจากclient/env/callback ไม่อนุมานmajor/email

**PREPARED / NOT APPLIED:** TypedAdminFK/historyguardsเดิมพร้อมapproved metadataและpermissionalignmentdependency;ไม่มีactiveModel/allowlist/CHECK/grantschange. เพิ่มstatic SELECT-only `backend/scripts/prepared/superAdminApprovalPreflight.sql`; fullpreflight/preservationgeneratorsreuse ไม่execute. PreparedAuditverifierตรวจstage permission/scopeprovenanceใหม่. Signatory/delegation/departmentstorageเป็นproposalเฉพาะสิ่งที่ขาด ยังไม่มีexecutableDDLของunknownFKtargets

**ADMIN WRITE DISABLED / DATABASE NOT MODIFIED / UNTESTED.** LegacyTeacher/Head/Staff/Workspace reads/DocumentGeneration/HTML/checksum/signerคงเดิม;newhistoryreadunmounted. ต้องintegrateD01scopeกับapprovalreadcallersก่อนactivation. D08Entry/Exit/Stop/BackupRetention/Recoveryและmigrationboundaryอยู่ใน [Approved Policies Runbook](SUPER_ADMIN_APPROVAL_READINESS_RUNBOOK_2026-11-22.md#approved-policies-and-source-integration--22-november-2026). **PREFLIGHT PREPARED — NOT EXECUTED / VERIFIER PREPARED — NOT EXECUTED / Tests: NOT RUN — USER-OWNED TESTING.** Git14Modified/25Untracked→14Modified/29Untracked,0Deleted;เพิ่ม4แก้14baselinepaths. ข้อความPending/Proposedนโยบายเดียวกันด้านล่างเป็นpriorrecordไม่ใช่สถานะล่าสุด

## Current Exact Preflight and Data Preservation Readiness

22 พฤศจิกายน 2026 (Asia/Bangkok). **PREPARED / NOT EXECUTED:** เพิ่ม `backend/src/db/prepared/superAdminApproval.preflight.js` และ `superAdminApproval.preservation.js` เป็น read-only query generators+pure tri-state assessors ไม่มี connection/executor/startup import/Apply Runner. ตรวจ metadata/source contracts, target identity/dependencies/security review, legacy actor/FK/history, keyed row preservation ทุก registered table, Audit links, snapshots/checksums/document references และ dynamic cleanup baseline. ไม่เรียก builders/assessors หรือรัน SQL

**Actual Preflight/Preservation: NOT VERIFIED. Migration: NOT APPLIED / deploymentReady=false. Admin Write: CLOSED.** ไม่มี Active Model/permission/route/UI/Document Generation change. D01 operation grants/scope/history/signatory ยังรอ Owner; D02 APPROVED คนเดียวสองขั้นแยก Command/Transaction/Audit คงเดิม. Source CHECK/default/predicate deparser ambiguities ต้อง review ไม่เดาว่าเท่ากัน; in-transaction locked preflight/precommit capture integration ยังไม่เสร็จ

คู่มือ interfaces/evidence shape, Owner Decision Matrix, Snapshot-v2/signatory compatibility และ Runbook11ขั้นอยู่ใน [Readiness Runbook](SUPER_ADMIN_APPROVAL_READINESS_RUNBOOK_2026-11-22.md). ก่อนเริ่ม deployment ต้องมี target/backup-restorability/maintenance authorization และ runtime evidence ที่ครบจริง. **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** Baseline14 Modified/22 Untracked →14 Modified/25 Untracked; เพิ่ม3แก้6ไม่มีลบ. ส่วนด้านล่างเป็น prior preparation record และไม่ใช้ข้อความ “ยังไม่มี preflight/preservation Source” เป็นสถานะล่าสุด

## Current D01 Policy Finalization and Schema Readiness

22 พฤศจิกายน 2026 (Asia/Bangkok), ตามคำสั่งแนบล่าสุด. **APPROVED:** D01 หลักการ/ตัวตนจริงและ D02 คนเดียวสองขั้นแยก Command/Transaction/Audit. **PROPOSED:** 5 candidate operation keys, grants/scope/history disclosure และ document evidence/signatory details ยังไม่ได้รับอนุมัติเพิ่ม. **BLOCKED:** writer activation; gates policy/scope/schema ยังปิดและไม่มี write route

**PREPARED / NOT APPLIED:** เพิ่ม pure `backend/src/db/prepared/superAdminApproval.migration.js` คืน expansion/rollback statement arrays และ prerequisite manifest; ไม่มี runner/connection/startup hook และไม่ได้เรียก builder/SQL. ใช้ legacy CHECK จาก contract export; validate replacement ก่อนถอดชุดเดิม, FK RESTRICT/partial unique/immutable Review guards, single maintenance transaction และ guarded rollback ก่อนมี typed history. ยังไม่มี executable exact preflight/preservation verifier จึง deploymentReady=false. ไม่แก้ active Models/associations/integrity หรือ permission allowlist

**IMPLEMENTED SOURCE / UNTESTED:** เสริม pure snapshot v2 builder ให้ต้องรับ `{ request, student, reviews }`, ผูก IDs/history กับ subject เดียวกัน, ตรวจสองขั้น/เวลาตามลำดับ และคง D02 คนเดียวได้. Document projection อ่าน saved subject v2; legacy snapshot/HTML/checksum/signer และ generation guards ไม่เปลี่ยน. Builder ไม่ได้เชื่อม generation จน Owner ยืนยัน evidence/template/signatory

Matrix สถานะราย 5 Operations, Owner Decisions, Integration, 8 ขั้น deployment/recovery และข้อจำกัดอยู่ใน [Current Readiness Update](SUPER_ADMIN_D01_COMPATIBILITY_2026-11-22.md#current-readiness-update--22-november-2026). **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** Baseline 14 Modified/21 Untracked → 14 Modified/22 Untracked; เพิ่ม 1 แก้ 7 baseline paths ไม่มีลบ. ข้อความด้านล่างเป็นบันทึกรอบก่อน ไม่ใช้สถานะ NOT GENERATED เดิมแทน migration draft ที่เตรียมแล้วในรอบนี้

## Current D01 Principle and Reader Compatibility

อัปเดต 22 พฤศจิกายน 2026 (Asia/Bangkok) ตามคำสั่ง Project Owner เรื่อง D01 Authorization Policy & Approval Schema Compatibility. **D01 หลักการได้รับการยืนยันแล้ว; Operation Matrix/scope/grants/signatory details ยังรอยืนยัน.** แทนที่ข้อความเดิมที่มอง D01 เป็น Pending ทั้งหมดเฉพาะส่วนหลักการ โดยไม่เปลี่ยน active authorization. รายงานครบพร้อม Matrix 10 Operations/กลุ่มงานและ dependencies อยู่ใน [D01 Authorization Matrix and Approval Compatibility](SUPER_ADMIN_D01_COMPATIBILITY_2026-11-22.md)

**D02 APPROVED คงเดิม**: คนเดียวสองขั้นตามลำดับ แยก Command/Transaction/Audit ไม่บังคับ reason เพราะคนเดียวกัน. Admin write gates ทั้ง policy/scope/schema ยังปิด; ไม่เปิด Route/ให้สิทธิ์/แก้ฐานจริง

**Implemented Source:** เพิ่ม `coopRequestReview.compat.js` เลือก legacy columns + optional Admin ID/stage จาก PostgreSQL whole-row JSON โดยไม่อ้าง column ใหม่โดยตรง; normalize actual actor แยก Teacher/Head/Staff/Student/Admin และแสดง unknown/mixed เป็น unresolved. ใช้ใน Role Workflow detail/Head list, Staff document reviews และ shared approval history โดยคง guards/fields เดิม. เพิ่ม `coopApprovalSnapshot.compat.js` อ่าน legacy/v2 evidence และ pure builder v2 ที่ยังไม่ต่อ mutate/render พร้อม read-only document roles projection ใน Staff detail. ไม่ rewrite saved snapshot/checksum หรือสร้าง Admin signer

**Prepared / Not Applied:** เพิ่ม SuperAdmin association descriptor ใน detached contract ไม่ register Active Model; Migration/activation sequence และ rollback อยู่ในรายงานใหม่ ไม่มี executable installer/SQL ที่รัน. `missing()`/`requireComplete()`/Placement guards ยังใช้ contract เดิม; current letters เป็น Development HTML/print workflow และ signatory metadata ยังไม่มี authority FK ใน reviewed path จึงยังไม่เปิดให้ typed snapshot v2 ผ่าน generation

**D01 SOURCE STATUS:** policy metadata = principle APPROVED, operations/scope PENDING_OWNER_CONFIRMATION, activation CLOSED. ยังคง 5 candidate keys เดิม ไม่เพิ่ม permission name/allowlist หรือ dynamic grant schema. การอ่าน optional metadata ไม่ใช่ exact runtime schema verifier/authorization และยังไม่รับรองว่า ORM alias/legacy query ทำงานจริงเพราะห้ามรัน checks

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** Checklist 65 → 71 เพิ่ม SA66–SA71; ทุกช่องยัง PENDING USER RESULTS. Git ก่อน **14 Modified / 18 Untracked / 0 Deleted** → หลัง **14 Modified / 21 Untracked / 0 Deleted**, HEAD `6e070c1`. เพิ่ม 3 ไฟล์ (review compat, snapshot compat, D01 report), แก้ 9 baseline paths ตาม Handoff ไม่มีลบ/ทับงานเดิม/SQL execution/Docker/Commit/Push

**Remaining Blockers / NEXT TASK:** ยืนยัน Matrix/scope/governance/signatory, D08 target/recovery/deployment/check authorization แล้วทำ exact schema verifier/active Model registration/typed audit and UI compatibility ก่อนเปิด writer. ไม่เริ่มโมดูลอื่น. ส่วน D02 implementation ด้านล่างเป็น continuity record; ข้อความ D01 เดิมที่ขัดสถานะล่าสุดให้ใช้ส่วนนี้และรายงาน D01

## Previous D02 Approved Implementation Record

อัปเดต 22 พฤศจิกายน 2026 (Asia/Bangkok) ตามคำสั่งแนบ **Super Admin Approval Implementation (D02 Approved)** ของ Project Owner. ส่วนนี้แทนที่สถานะ D02 Pending และกฎที่บังคับเหตุผลทุก Admin approval ใน Preparation Record เดิมด้านล่างเฉพาะส่วนที่ขัดกัน โดยรักษาประวัติเดิมทั้งหมด

**D02 APPROVED — Same Super Admin may approve Stage 1 and Stage 2 sequentially, using separate requests, transactions and audit records.**

**D01 STATUS: PENDING.** รายงานเดิมและคำสั่งแนบยังไม่มี approval ของ operation scopes/governance. การอนุมัติ D02 ไม่เปิด Global Bypass และไม่ให้สิทธิ์ Business write ด้วย `accounts.write`. Endpoint เขียน Admin Approval ยังไม่ได้ mount; authorization/scope และ schema activation gates ปฏิเสธก่อนเปิด Transaction/เรียกฐานข้อมูล หากมีการเรียก Service ที่เตรียมไว้โดยตรง

### Approved policy and implementation scope

- `advisor_review` approve → `department_head_review`; คำสั่งใหม่หลังขั้นแรก commit แล้วจึง approve → `approved`. ใช้ Shared Approval State Rules เดิม ไม่เพิ่ม Enum หรือ auto-approve สองขั้น
- อนุญาต actual Admin คนเดียวในทั้งสองขั้น ไม่เพิ่มเงื่อนไขผู้อนุมัติต้องต่างคน และไม่บังคับเหตุผลเพราะเป็นคนเดียวกัน. Validator ใช้ `decisionPayload()` เดิม: approve มี reason ได้, reject ต้องมี reason. ไม่ได้เพิ่ม force status/reopen/bypass operation; override กรณีอื่นยังต้องเป็นไปตาม policy เฉพาะ
- `approvalCommand()` ยังคง strict payload/UUID/preconditions/operation ID และไม่รับ Client Actor. UUID ของ request/operation normalize เป็น lowercase เพื่อให้ lookup/digest ของคำสั่งเดียวกันสอดคล้องกัน
- การเห็นหน้ารายละเอียดหรือประวัติไม่ให้สิทธิ์เขียน และยังไม่เปลี่ยนสิทธิ์อ่านเดิม `accounts.read` + `overview.read` ขณะรอ D01

### Implemented source and runtime boundary

| Source | เขียนเสร็จจริง | สถานะการใช้งาน |
| --- | --- | --- |
| `backend/src/services/superAdminApproval.service.js` | Transactional writer ต่อหนึ่ง command, READ COMMITTED, Common Admin lock, live principal/password/expiry, Student→Request locks, locked advisor context, state/history guards, replay/conflict, typed Review + Central Audit และ commit uncertainty | **PREPARED / BLOCKED** — ไม่มี Route ใช้; D01/scope/schema gates ปิด. ไม่ได้รันหรือพิสูจน์ atomicity กับฐานจริง |
| `backend/src/services/superAdminApproval.policy.js` | แยก candidate operation keys 5 รายการ, claim/session validation และ re-resolve Native/Teacher-grant principal | **AUTHORIZATION CONTRACT PREPARED** — ไม่ลงทะเบียน keys/ไม่ grant จริง; `assertPolicyApproved()` และ `authorizeScope()` ปฏิเสธแบบ source gate ไม่มี env/client switch หรือ injected scope callback ให้เปิดได้ |
| `backend/src/controllers/superAdminApproval.controller.js` | Prepared controller, no-store, structured safe errors/receipt และ uncertainty response | **NOT MOUNTED** — ยังไม่เพิ่ม API endpoint หรือเปลี่ยน routes/authentication middleware |
| `backend/src/db/prepared/superAdminApproval.contract.js` | Proposed attributes/FK/CHECK/index/history guard definitions สำหรับ Review + closed activation gate | **PREPARED / NOT APPLIED** — ไม่ auto-register, ไม่ใช่ executable installer และไม่มี SQL execution |
| `backend/src/services/coopRequestApprovalHistory.js` | Shared stage projection และประวัติรายขั้นพร้อม actual actor/time/decision/reason | ใช้โดย Workspace reader แล้ว; รองรับ Admin descriptor เมื่อมี fields ที่ถูกต้องในอนาคต แต่ current review reader ยังใช้ legacy attributes ไม่มี query column ใหม่ |
| `backend/src/services/superAdminWorkspaces.service.js` | เพิ่มสอง sections ในรายละเอียดคำร้องผ่าน generic renderer เดิม เก็บประวัติรวมไว้ แสดงขั้นรอ/ตัวตน/เวลา และ notice ว่า Admin write ยังปิด | **SOURCE IMPLEMENTED / UNTESTED** — ไม่มีปุ่มส่งคำสั่งเขียน; `approval_actions.available=false`, operations ว่าง; Frontend/CSS/Branding ไม่แก้ |
| `backend/src/validators/superAdminApproval.validator.js` | ปรับ reason ให้ตรง D02 โดย reuse existing validator; คง strict preconditions และ credential-free command DTO | ถูกเรียกจาก prepared Service เท่านั้น ไม่มี live mutation caller |

Candidate keys เป็น `coop-requests.advisor-approve`, `coop-requests.advisor-reject`, `coop-requests.head-approve`, `coop-requests.head-reject`, `coop-requests.history.read`. ใช้แยก Operation ตามคำสั่งแนบ แต่ชื่อ/การให้สิทธิ์/scope ยังเป็น **ข้อเสนอ D01** ไม่ใช่ active permission allowlist. ไม่สร้าง dynamic permissions schema ใหม่

### Transaction and audit behavior in prepared writer

Writer เปิด managed Sequelize Transaction ของตนเองหนึ่งครั้งต่อ invocation ไม่รับ Transaction จาก Client หรืออนุมัติขั้นถัดไปภายในคำสั่งเดียว. Common Admin lock `63828018` มาก่อน module row locks ตาม protocol เดิม; resolve principal ใหม่หลัง lock และตรวจ current password กับ principal จริง ไม่ใช้ cached middleware object เป็นหลักฐานสิทธิ์สุดท้าย

ก่อนเปลี่ยนสถานะต้อง reauthorize scope จาก locked Student/Request/advisor, เทียบ expected status/updated timestamp และอ่าน Business Reviews. ขั้นที่ 2 ต้องมี approval ขั้นแรกจาก `advisor_review` → `department_head_review` หนึ่งรายการที่บันทึกแล้ว ไม่มีการเทียบว่าผู้ทำสองขั้นต่างคน. ประวัติซ้ำ/ถูก reject/cancel/ไม่ตรงลำดับปฏิเสธด้วย conflict. Legacy `submitted` review ที่ DB CHECK เคยยอมรับไม่ถูกแปลงเป็นหลักฐานใหม่อัตโนมัติ ต้องทบทวน compatibility ก่อน activation

Review ทำหน้าที่เป็น durable operation receipt ใน contract รอบนี้: unique `(super_admin_id, operation_id)` และ SHA-256 ของ command fields ที่กำหนดแน่นอน ไม่มี password/token. Retry key เดิม + payload เดิมคืน receipt เดิมหลัง reauthorize โดยไม่ update status/insert review/audit ซ้ำ; key เดิมต่าง payload/resource ได้ conflict. `to_status` ใน receipt เป็นผล ณ คำสั่งเดิม ไม่ใช่คำยืนยันสถานะปัจจุบันหลังมีอีกขั้นตามมา. เปลี่ยน key แล้วส่งขั้นเดิมซ้ำยังต้องผ่าน state/history guards และถูกปฏิเสธเมื่อขั้นนั้นเสร็จแล้ว

การเปลี่ยน Request, insert `CoopRequestReview` และ `AdminAuditLog.create(..., { transaction })` ใช้ Transaction เดียวกันทั้งหมด. Review มี `actor_role='super_admin'` และ principal/grant FK ของจริง; Teacher/Student/Staff actor FKs เป็น null. Central audit action เสนอ `coop-request.review` เก็บ review/operation ID, stage/decision/from/to/reason, authenticated identity และ responsibility context จากข้อมูลที่ lock แล้ว ไม่มี Password/JWT หรือข้อมูลบัญชีทั้งก้อน. Timestamp ใช้ Model timestamps เดิม

ถ้า audit write หรือ operation ใด throw ก่อน commit ให้ managed transaction rollback; Source ไม่คืน success ในเส้นทางนั้น. หาก callback จบแล้ว commit acknowledgement ขัดข้อง ให้ 503 `ADMIN_APPROVAL_COMMIT_UNCERTAIN` และ reconcile operation เดิม ไม่อ้างว่า rollback แน่นอน. นี่เป็น **รายละเอียด Source ที่เตรียมแล้ว ไม่ใช่ผลตรวจ Runtime หรือการรับรอง Atomic Audit สำเร็จ**

### Schema contract and migration status

Prepared attribute factory เพิ่ม nullable `super_admin_id` UUID FK → `super_admins.id` RESTRICT, `review_stage` STRING(32), `operation_id` UUID, `command_sha256` CHAR(64); ไม่ merge เข้า Active Sequelize Model. มี proposed partial unique index ต่อ Admin/operation, replacement actor/transition/reason CHECK และ proposed append-only Review guards สำหรับ UPDATE/DELETE/TRUNCATE. ชื่อวัตถุใหม่เป็น **contract ที่เสนอ** ไม่กล่าวอ้างว่ามีอยู่ใน target DB

Legacy CHECK expressions อ่านจาก integrity Source เดิมเพื่อคง Student submit/cancel, Staff cancel และ Teacher/Head transitions รวม branch `submitted` ทางประวัติ โดยให้ fields ใหม่ของ legacy เป็น null ไม่ backfill immutable rows. Admin branch แยก stage จากตัวตน มี FK จริงและ reason optional สำหรับ approve/required สำหรับ reject. ไม่มี uniqueness บังคับผู้ทำคนละคนระหว่าง stages. Cross-row history/permission/scope checks ยังอยู่ใน writer/authorization ไม่ทำ CHECK ที่ query ตารางอื่น

**Migration runner/SQL file: NOT GENERATED. Database application: NONE.** Target/legacy data validation, exact DDL upgrade/rollback และ active permission/scope storage ยังรอ D01/D08. Definition strings ใน contract ไม่มี installer/main/apply function และไม่ถูก import จาก startup/integrity registration. `assertSchemaActivated()` ปฏิเสธเสมอจนมี activation release ที่ติดตั้ง exact runtime verifier และ downstream compatibility จริง ไม่เปลี่ยนเป็นผ่านเพียงเพราะ column exists

ก่อนสร้าง executable upgrade ต้องเพิ่ม active Model fields/associations/integrity ใน release ที่สอดคล้อง, ทบทวน metadata/legacy NOT VALID constraints/cleanup/deletion dependencies, และเตรียม compatible readers. ห้าม reset/force sync/disable constraints หรือ rewrite Actor ย้อนหลัง. หลังมี Admin review แล้ว rollback writer ด้วย compatible release และรักษา FK/history/operation receipts ไม่ drop schema/แปลง Admin เป็น Teacher เพื่อคืนโปรแกรมเก่า

### Remaining blockers and backward compatibility

1. **D01:** ยังต้องอนุมัติ keys/governance และ scope (global หรือจำกัด department/program/period, missing advisor/department, Native/Teacher grant) แล้ว implement real `authorizeScope()`; current scope gate ปฏิเสธเองแยกจาก policy gate จึงไม่เปิด global เมื่อแก้ gate แรกเพียงจุดเดียว
2. **D08:** ยังไม่มี schema deployment/target/recovery/acceptance approval และยังไม่มี exact live schema verifier; Model/constraints/Trigger definitions ปัจจุบันไม่ถูกเปลี่ยน
3. **Document evidence/signatory:** D02 ที่อนุมัติไม่ได้กำหนดผู้ลงนามหนังสือหรือวิธีรับ Admin approval ใน snapshot. `staffDocuments.snapshot()/missing()` ยังต้องมี Teacher approvals ทั้งสองขั้น จึงเป็น blocker ก่อน activation แม้ typed FK ถูกติดตั้งแล้ว. ไม่ผ่อน document preconditions หรือสร้าง Teacher approver ปลอม
4. **Readers/audit:** Current attributes ยังไม่อ่าน Admin fields; ต้องทำ versioned Actor DTO/snapshot และรวม `coop-request.review` ใน audit action filter ก่อนเปิดใช้งาน ไม่สร้าง audit จาก GET หรือแก้ประวัติเดิม
5. **Runtime acceptance:** ยังไม่รัน code/tests/schema/transaction/browser. Existing Teacher/Head/Staff/Student write services และ payload/ownership/cancellation, class/project advisor pointers, Authentication/session/Google/Branding/Responsive คง Source เดิมในรอบนี้. Approval history UI เพิ่มผ่าน shared renderer เท่านั้น

### Manual acceptance and next task

ขยาย [Super Admin Checklist](../testing/SUPER_ADMIN_MANUAL_ACCEPTANCE_CHECKLIST.md) **53 → 65 กรณี** เพิ่ม SA54–SA65: disabled readiness UI, คนเดียวสองขั้น, ขั้น 2 ก่อนขั้น 1, replay/duplicate, concurrency, audit แยก, audit failure rollback, operation/scope denial, Teacher/Head compatibility, D02 reason, expiry/revocation/uncertainty และ Schema/document compatibility. ทุกช่องผลว่าง **PENDING USER RESULTS**; กรณีเขียนจริงรอ activation ที่อนุมัติแล้ว ไม่ใช่คำสั่งให้ทดสอบหรือเปิดสิทธิ์ขณะนี้

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่มี automated checks, SQL/DB query, migration execution, Docker operations หรือ Commit/Push. **NEXT TASK:** finalize D01 แล้วเตรียม active schema/legacy/document compatibility และ activation verifier เป็นงานที่อนุมัติแยก ก่อน mount writer/Confirmation UI. ยังไม่เริ่มโมดูลถัดไป

**Git / Files:** baseline **14 Modified / 13 Untracked / 0 Deleted**, HEAD `6e070c1`; เพิ่ม 5 Source files ตามตาราง (policy/service/controller/schema contract/history helper); แก้ 6 baseline files: validator, workspace reader, Checklist, Actor Proposal, Approval preparation document และ Handoff. หลังงาน **14 Modified / 18 Untracked / 0 Deleted**. เก็บงานค้างเดิมครบ ไม่มีลบหรือทับเนื้อหาเดิม

## Previous Preparation Record before D02 Approval

วันที่ 22 พฤศจิกายน 2026 (Asia/Bangkok). ต่อจาก [Actor and Schema Proposal](SUPER_ADMIN_ACTOR_SCHEMA_PROPOSAL_2026-11-22.md) โดยเลือกโมดูลพิจารณาคำร้องสหกิจศึกษาเป็นโมดูลแรก

**สถานะ:** เตรียมกฎสถานะร่วมและ command validator แล้ว; **Admin approval write ยังไม่เปิดใช้งาน**. Scope และสิทธิ์แต่ละ stage ยังรอ D01/D02. Migration ด้านล่างเป็น blueprint ที่ยังไม่สร้าง executable script และยังไม่ Apply. ไม่เปลี่ยน Models/Database/Permissions/Routes/UI เพื่อเปิดงานที่ยังรอนโยบาย

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่มี SQL/Migration/DB query/Tests/Build/Lint/Syntax Checks/Browser Automation/Health Checks หรือ Docker/PostgreSQL changes

## Approved Policy

คำว่า Approved ในส่วนนี้หมายถึงข้อกำหนดเดิมที่มีผลและคำสั่งชัดเจนของงานรอบนี้ ไม่ได้ยกระดับร่างนโยบายด้านล่างเป็นข้ออนุมัติ

- เตรียมโมดูล Approval ก่อน โดยใช้ **Typed Admin FK Architecture** ตามคำสั่งรอบนี้ ไม่เลือก Actor registry กลาง. D07 จึงได้ข้อยุติเฉพาะทิศทางสถาปัตยกรรมของโมดูลนี้ รายละเอียด legacy/deployment ยังไม่ถือว่าอนุมัติ
- รักษาลำดับและความหมายเดิม: Student submit → `advisor_review` → `department_head_review` → `approved`; Teacher ใช้ class advisor relationship และ Head ใช้ Teacher flag/department guard เดิม. Reject จากขั้นที่รอพิจารณาเป็น `rejected`. Approval ไม่ใช่ Academic Certification
- ผู้ดำเนินการ Admin ต้องเป็น actual Super Admin principal/grant; ไม่แก้ `req.user`/JWT หรือใส่ Admin UUID ลง Teacher/Staff FK. เก็บ Student/class advisor/project advisor และบุคลากรผู้รับผิดชอบตามความสัมพันธ์เดิม
- Override ต้องมีเหตุผลและ Audit Trail; Backend ต้องตรวจ Permission ราย Operation. การเห็น Workspace หรือมี `accounts.write` ไม่เพียงพอสำหรับ Approval
- รักษา UX/UI, Authentication, live RBAC, revocation, expiry, Shared Confirmation/Toast และ Audit เดิม. ห้ามเปิดส่วนที่ใช้ Schema ใหม่จนติดตั้งและตรวจสอบตามงานที่ได้รับอนุญาตแล้ว
- รอบนี้อนุญาตการเตรียม Source ที่ไม่ติดนโยบาย แต่ห้ามรัน SQL/Migration/Tests/automated checks หรือแก้ฐานข้อมูลจริง

การระบุว่า Super Admin จะ approve/reject ได้ใน stage ที่ได้รับอนุญาตยังเป็น **ร่างนโยบาย** เพราะผู้ใช้ระบุให้ “เสนอให้” และยังไม่ได้กำหนดว่า stage/scope ใดได้รับอนุญาตจริง

## Proposed Policy

| เรื่อง | ร่างนโยบายสำหรับการพิจารณา | ผลต่อการพัฒนา |
| --- | --- | --- |
| Stage | Admin พิจารณาได้เฉพาะ stage ที่ policy อนุมัติ และ request ต้องอยู่ใน stage นั้นจริง | ไม่มี approve ครั้งเดียวข้าม advisor ไป approved; Client เลือก stage ไม่ใช่หลักฐานสิทธิ์ |
| Actual actor | `actor_role='super_admin'`, `super_admin_id` → `super_admins.id`; `teacher_id`, `student_id`, `department_staff_id` ใน review เป็น null | แยก `review_stage` ออกจาก actual actor. Teacher-linked Admin บันทึก grant ID พร้อม authenticated Teacher identity ใน audit context |
| ผู้รับผิดชอบ | ไม่เปลี่ยน Student advisor pointers หรือย้ายเจ้าของงานเมื่อ Admin พิจารณา; เก็บ context ของ class advisor/department จาก locked data ประกอบ Audit | ไม่ใส่ Teacher ผู้รับผิดชอบลง review.teacher_id เพื่อปลอมเป็นผู้อนุมัติ. การไม่มี class advisor/department ต้องเป็น Pending Decision ไม่ใช้ Admin เป็น fallback โดยอัตโนมัติ |
| Reason | Admin intervention ทุกครั้งต้องมีเหตุผล ทั้ง approve และ reject | Validator เตรียมไว้แล้ว; Teacher/Head payload และ optional approval reason เดิมคงพฤติกรรมเดิม |
| Capabilities | ใช้ชื่อเสนอเดิม `coop-requests.advisor-review` / `coop-requests.head-review` แล้ว authorize ต่อ `(stage, decision, scope)` บน Backend | ยังไม่เพิ่ม keys ลง permission allowlist หรือ DB CHECK และไม่ grant จริง; D01 ต้องกำหนดว่าจะให้ approve/reject แยกสิทธิ์ละเอียดกว่านี้หรือไม่ |
| Separation of duties | ตรวจ underlying identity รวมกรณี Teacher กับ Admin grant เป็นบุคคลเดียวกัน | D02 ยังต้องเลือกกติกา ไม่เทียบ UUID คนละ namespace แล้วนับเป็นสองคน และไม่กำหนดเองว่าคนเดียวอนุมัติสองขั้นได้/ไม่ได้ |
| Override boundary | การเข้าทำรายการผ่าน Admin authority ให้มี reason/Audit โดยยังรักษาลำดับ state เดิม | ไม่รวม force status, reopen rejected/approved, bypass eligibility, cancel, แก้ assignment หรือแก้ผลย้อนหลัง |
| Concurrency/retry | คำสั่ง Admin ต้องมี expected status/updated timestamp และ operation ID; ปฏิเสธ stale/reused-with-different-payload | Validator ตรวจได้เฉพาะรูปแบบ การเทียบกับฐานจริงและ durable idempotency ยังไม่ implement |
| Audit | Request update + Business Review + Central Admin Audit ต้องสำเร็จ/rollback ร่วมกัน | ถ้า audit เขียนไม่ได้ ห้าม commit status; ไม่เก็บ Password/JWT/Token หรือ request body ทั้งก้อน |

คำว่า override ในร่างนี้เป็น Administrative intervention ใน stage ที่ถูกต้อง ไม่ใช่ข้ออนุมัติให้ข้าม business invariants. ขอบเขตสิทธิ์และการใช้งานจริงยังไม่ finalized

## Pending Decisions D01 to D08

| Decision จากรายงานเดิม | ความเกี่ยวข้องกับ Approval | สถานะและส่วนที่ต้องหยุด |
| --- | --- | --- |
| D01 Scope/governance | เกี่ยวโดยตรง: global/department/program/period, ผู้ให้สิทธิ์, Native กับ Teacher grant ใช้ scope ใด, แยก approve/reject หรือไม่ | **Pending** — หยุด capability registration/grants, scope authorization และ writer. ห้ามอนุมาน department จาก Student.major; ต้องกำหนดกรณี advisor/department ไม่มีด้วย |
| D02 Stage/separation/signatory | เกี่ยวโดยตรง: Admin ทำขั้นใด คนเดียวสองขั้นหรือ Teacher stage แรกแล้ว Admin stage สองได้หรือไม่; ใครลงนามหนังสือ | **Pending** — หยุด stage-authority policy, Admin transition CHECK branch และ Admin write Controller/Service. Signatory/การยอมรับ Admin approval ในเอกสารเป็น integration blocker ก่อนเปิด workflow |
| D03 Advisor consent/reassignment | ไม่จำเป็นต้องเปลี่ยนสำหรับ approve/reject ที่รักษาความสัมพันธ์เดิม | คง Student request + Teacher acceptance; ไม่เพิ่ม assign/reassign ในงานนี้. หากต้องทำแทนกรณีไม่มี advisor หรือเปลี่ยน advisor ระหว่าง review ให้กลับมาตัดสิน D03 |
| D04 Company satisfaction correction | ไม่ใช่ Approval และไม่ใช่หลักฐานคะแนนวิชาการ | คง Pending นอกโมดูล ไม่เพิ่มเงื่อนไข/สิทธิ์แก้ผลประเมินใน approval command |
| D05 Completed/published correction/retention | เกี่ยวเมื่อขอ reopen/แก้ review หรือผลที่ออกหนังสือแล้ว | ห้าม reopen/แก้ประวัติใน scope รอบแรก; policy correction/retention ยัง Pending และไม่ทำให้ approval กลายเป็น grade certification |
| D06 Final Exam/rubric/weights/committee | ไม่ใช่ dependency สำหรับการอนุมัติคำร้องตามระบบเดิม | คง Pending นอกโมดูล ไม่เพิ่มเกณฑ์สอบ/คะแนน/กรรมการเอง |
| D07 Actor design/legacy/CO-09 hardening | Typed Admin FK สำหรับ Approval ถูกเลือกแล้วในคำสั่งรอบนี้ | **Selected architecture only** — รายละเอียด columns/legacy validation/idempotency/audit identity preservation เป็น blueprint. ไม่รวม CO-09 hardening และไม่อนุมัติ DDL จริง |
| D08 Deployment/recoverability/acceptance | เกี่ยวโดยตรงกับการ Apply และ activation | **Pending / NOT AUTHORIZED** — ยังไม่ยืนยัน target/backup/recovery/window/acceptance; ห้าม Apply หรือเปิด Admin writes |

ไม่มีการเลือกคำตอบของ D01/D02 หรือแก้ข้อกำหนดเดิมเพื่อให้เริ่มเขียนฐานข้อมูลได้ ส่วนที่ทำต่อได้คือ shared stage rules, validation และแผนเชื่อมต่อที่ไม่ตัดสินสิทธิ์

## Implemented Code

| ไฟล์ | สิ่งที่ทำเสร็จจริง | ขอบเขต |
| --- | --- | --- |
| [coopRequestApproval.rules.js](../../backend/src/services/coopRequestApproval.rules.js) | แยก state targets และ role-stage map เดิม; มี pure `approvalTransition(stage, decision)` แยก stage ออกจากตัวตน | ไม่มี permission grant, authorization, Model import หรือ DB access |
| [roleWorkflow.service.js](../../backend/src/services/roleWorkflow.service.js) | ใช้ shared `ROLE_APPROVAL_STAGES` แทน constant ที่ประกาศซ้ำ | ไม่เปลี่ยน Teacher/Head payload/status/actor guards/Student→Request locks/Staff cancellation หรือเพิ่ม Admin writer; รักษา uncommitted Admin read-context guard เดิม |
| [superAdminApproval.validator.js](../../backend/src/validators/superAdminApproval.validator.js) | เตรียม `approvalCommand(requestId, body)` โดย reuse UUID/text/privileged-body validation และ shared transitions | **ยังไม่มี production caller**. Reject unknown fields รวม Client-supplied Actor/permission/scope; ต้องมี confirmation/password รูปแบบเดิม, stage/decision, reason, expected state/time และ operation ID; ไม่คืน Password ใน command DTO |

Validator บังคับ stage ได้เฉพาะ `advisor_review` / `department_head_review`, approve/reject เท่านั้น และ expected status ต้องตรง stage. Timestamp ต้องเป็น canonical UTC millisecond แบบ guard cancellation เดิม. การตรวจ Password ใน validator เป็นแค่รูปแบบ ไม่ใช่การยืนยันกับบัญชีจริง; operation ID เป็นแค่ UUID ไม่ใช่ durable replay protection และค่าที่ normalize แล้วไม่ใช่ trusted authorization context

ไม่มีการเพิ่ม Route/Controller/Mutation Service/UI หรือ import validator นี้เข้าทางเขียนข้อมูล. ไม่เพิ่ม `super_admin_id` ลง Active Sequelize Model ในขณะที่ฐานยังไม่ติดตั้ง เพราะ default SELECT/include อาจอ้าง column ที่ยังไม่มีและทำให้ workflow เดิมเสีย

## UI Controller and Service Preparation

### Approval UI and Confirmation

Reuse Admin workspace request detail ใน `superAdminWorkspaces.js` และ `beginEdit`/Shared Confirmation/Toast ใน `superAdmin.js` เมื่อ Backend รายงาน readiness และ authorized operations หลัง policy/schema verification แล้ว รอบนี้ยังไม่แสดงปุ่มใหม่หรือเปลี่ยน branding/layout

หน้าร่างในอนาคตต้องแสดงคำร้อง/Student, stage ปัจจุบัน, decision, actual Super Admin, class advisor/department context และเหตุผล; ไม่แสดง Role Selector เพื่อสวม Teacher/Staff. ผู้ใช้ยืนยัน Password/รายละเอียดผ่าน Shared Confirmation เดิม ป้องกัน busy/double submit, session change, stale detail และรักษา reason draft เมื่อ validation/network/conflict ไม่สำเร็จ. การเปลี่ยนคำร้องหรือ session ต้องยกเลิก confirmation ที่ค้าง ปุ่ม Frontend ไม่แทนการตรวจสิทธิ์ Backend

### Controller and authorization

ใช้ Admin routes/authentication/rate limits/no-store ที่มีอยู่ และเตรียม API แบบแยกจาก `/teachers` หรือ `/department-head`. URL เช่น `POST /api/admin/coop-requests/:id/reviews` เป็น **ข้อเสนอ** ไม่ได้สร้าง Route นี้ในรอบนี้ Controller ต้องแยก validation, authentication, authorization และ schema/policy readiness; ห้ามเรียก `reviewRequest('teacher', otherTeacherId, ...)` ด้วย Admin session

ชื่อ capability ให้ derive จาก stage/decision ฝั่ง server เท่านั้น ไม่รับ permission/actor/department จาก request body. เมื่อ D01/D02 พร้อมให้สร้าง server-owned context ตามแนวทาง `coopTopicExam.policy.js`, re-resolve live principal ด้วย `teacherAdminGrant.service.js` และรักษา Development/fresh password-bound membership/session guards เดิม

### Transaction plan

1. Validate input ด้วย prepared validator โดยไม่ถือว่าผ่าน authorization จากนั้นเริ่ม Transaction และใช้ Common Admin advisory/revocation protocol ก่อน module locks
2. Re-resolve principal และ account controls หลังรอ lock ตรวจ version/expiry/capability/scope/Password จริง; ตรวจ identity separation ตาม D02 รวม historical approvals จากทุก authority ของบุคคลนั้น
3. Discover target โดยไม่เปลี่ยนข้อมูล แล้ว lock Student ก่อน Request ตาม `reviewRequest()` เดิม; อ่าน request/student/advisor/department ที่เกี่ยวข้องใหม่ และ lock/revalidate relationship/Teacher context ที่ใช้ตัดสิน scope ให้คงที่ถึง commit
4. ตรวจ schema contract readiness, expected status/updated timestamp, stage, authorized decision และทุก business precondition. ใช้ expected time เป็น concurrency guard ร่วมกับ locks ไม่เป็นหลักฐานตัวตน หากต้องใช้ integer revision เพิ่มให้กำหนดใน schema contract ก่อน
5. ตรวจ durable operation key ใต้ unique constraint/lock: key ซ้ำ payload เดิมให้คืน receipt เดิมเฉพาะเมื่อ session/scope ปัจจุบันยังได้รับอนุญาต; key เดิมต่าง payload/resource/actor ต้อง 409. ห้ามสร้าง audit หรือเปลี่ยน status ซ้ำ
6. Update status, insert typed Admin Business Review, insert `AdminAuditLog` และ idempotency receipt ใน Transaction เดียวกัน. เก็บ actual principal, authenticated identity, stage, from/to, decision/reason, responsible relationship context และ operation/review IDs ด้วย safe projection
7. ตรวจ expiry อีกครั้งก่อน commit; หาก audit/FK/CHECK/lock เกิดปัญหา rollback ทั้งชุด. Commit acknowledgement ไม่แน่ชัดให้ผู้ใช้โหลดสถานะและ reconcile operation ID เดิมก่อน retry ไม่แสดง false success หรือสร้าง operation ใหม่อัตโนมัติ

`superAdmin.service.js` มี privileged transaction wrapper แต่ยังเป็น closure สำหรับ account/settings operations ไม่ใช่ API ที่ Approval เรียกใช้ได้ตรง ๆ. Implementation ถัดไปต้อง extract/reuse protocol อย่างเจาะจงภายใน scope และคง Password/confirmation/last-admin/self protections ของบัญชีเดิม ไม่ copy cached `req.superAdmin` ไปเชื่อว่า valid ตลอด Transaction

### Error handling contract ที่เสนอ

| เหตุการณ์ | การตอบ/พฤติกรรม |
| --- | --- |
| Payload/Actor field/decision/reason/timestamp ไม่ถูกต้อง | 400; ใช้ `WorkflowError` เดิม. Validator ใหม่มี code สำหรับ command invalid โดยข้อผิดพลาดจาก shared UUID/text/privileged-body ยังคง error contract ของ helper เดิม |
| ไม่มี expected state/time | 428 `ADMIN_APPROVAL_PRECONDITION_REQUIRED` จาก validator ใหม่ |
| Session invalid/revoked/expired | 401 จาก Backend; ไม่ส่งคำสั่งซ้ำและให้ใช้ session flow เดิม |
| Capability/scope/dual-stage policy ไม่อนุญาต | 403; ไม่ fallback เป็น Teacher/Staff |
| Target ไม่มีหรือไม่อยู่ใน scope | ใช้ 404/403 ตาม disclosure policy ที่กำหนด ต้องกำหนดก่อน Route ไม่เปิดเผย private target ผ่าน preflight |
| Stage/stale state/replay payload conflict/lock timeout | 409; reload ก่อนยืนยันใหม่ reason draft คงอยู่ |
| Policy/schema ไม่พร้อม | เมื่อมี Route ในอนาคตใช้ 503 พร้อม code คงที่; ตรวจ exact contract ไม่เพียง column exists. **ปัจจุบันยังไม่มี Route จึงไม่ได้ให้บริการ readiness/error endpoint ใหม่** |
| Unknown FK/CHECK/DB/audit failure | Rollback; ข้อความปลอดภัย ไม่ส่ง SQLERRM/PII/constraint detail ไป Client |
| Commit uncertainty | 503 พร้อม reconciliation instruction/operation ID ที่ปลอดภัย ห้ามแปลว่า transaction rollback แน่นอน |

## Prepared but Not Applied Migration

**Prepared: schema/upgrade blueprint. Executable SQL/installer: NOT GENERATED — POLICY DEPENDENT. Applied: NONE.** ผู้ใช้อนุญาตให้เตรียม script ได้เมื่อไม่มี policy conflict แต่ Admin CHECK branch/permissions/scope และ dual-stage rules ยังขึ้นกับ D01/D02 การสร้าง migration ที่เปิด transition ก่อนมีคำตอบจะเลือกนโยบายแทนผู้ใช้ จึงหยุดเฉพาะส่วนนี้

| Object | Change blueprint | เงื่อนไขก่อนทำ script |
| --- | --- | --- |
| `coop_request_reviews` | เพิ่ม nullable `super_admin_id` UUID FK → `super_admins.id` RESTRICT และ `review_stage` สำหรับ Admin rows; existing actor FKs คงเดิม | ยืนยัน exact names/legacy contract ตาม D07; เพิ่ม Models/associations/`schemaIntegrity.js` คู่ deployment ไม่ใช่ startup sync |
| `coop_reviews_actor_check` | Legacy branch เพิ่มเงื่อนไข Admin FK/stage เป็น null; Admin branch actual role=super_admin, Admin FK ไม่ null, Student/Teacher/Staff actor FK เป็น null และ stage อยู่ในชุดที่อนุมัติ | รอ authorized stage set จาก D02. ต้องตรวจ null/discriminator อย่างชัดเจน ไม่ให้ SQL UNKNOWN เปิดทางหลาย Actor |
| `coop_reviews_transition_check` | คง legacy submit/cancel/Teacher/Head semantics และเพิ่ม Admin stage+decision+from/to เฉพาะที่อนุมัติ | Source Service รับ Teacher เฉพาะ advisor_review แต่ DB CHECK เดิมยังมี submitted branch: **ไม่ขยาย Service ให้รับ submitted** และไม่ลบ legacy branchโดยไม่ตรวจข้อมูล. CHECK นี้ปัจจุบันระบุ NOT VALID ใน Source ไม่ใช่ผลตรวจ runtime |
| Reason constraint | Legacy approval reason เดิมไม่เปลี่ยน; Admin ทุก decision ต้องมี trimmed nonempty reason ไม่เกิน 2,000 | ไม่ใช้ ALTER เพื่อบังคับเหตุผลย้อนหลังกับ Teacher approvals เดิม; validation/constraint ต้องตรงกัน |
| Idempotency | เสนอ receipt ที่มี principal FK, request FK, operation UUID, payload digest, review FK/ผลลัพธ์และเวลา; unique `(super_admin_id, operation_id)` | รายละเอียด persistence ยังเป็น blueprint เพื่อไม่บังคับ backfill immutable review rows; ถ้าใช้ column ใน reviews แทนต้องทบทวน same semantics/unique แล้วกำหนดก่อนเขียน script |
| Review/audit history | Preserve ทุก review/snapshot เดิม และเพิ่ม insert-only Business Review integrity สำหรับ contract ใหม่; Central Audit guard เดิมคง | สำรวจ dependency/delete lifecycle และ legacy data ก่อนเพิ่ม UPDATE/DELETE/TRUNCATE protection ที่เกี่ยวข้อง ไม่อ้างว่ามี review immutable Trigger นี้อยู่แล้ว |
| Permissions | ขยาย source allowlist + `super_admin_permissions_check` เฉพาะ approved capabilities และ policy scope storage ตาม D01 | ไม่ grant ให้อัตโนมัติ; ต้องจัดการ revocation/audit และ compatible permission reader ใน release เดียวกัน |
| Readers/documents | Safe actor/stage DTO และ snapshot version สำหรับ approval ใหม่; แยกผู้อนุมัติจากผู้ลงนาม | `staffDocuments.snapshot()/missing()` ยังเลือก Teacher approve และต้องมี teacher_id class/head จริง หากไม่ปรับก่อนเปิด Admin approval จะได้ approved request ที่ออกเอกสารไม่ได้ |

การแก้ Blueprint เป็น executable targeted upgrade ต้องตรวจ exact previous constraint/function/FK definitions และ target PostgreSQL 16 ภายใต้ maintenance/recovery plan ที่อนุมัติ ไม่ใช้ `db:init`, reset, force/alter sync หรือ Migration ledger จากประวัติ. รักษา legacy rows ด้วย nullable additions/explicit legacy branches ไม่ disable trigger หรือ rewrite actor ย้อนหลัง

**Rollback:** ก่อน commit ใช้ Transaction rollback; หลังมี Admin review/audit/receipt แล้วให้ปิด writer และใช้ compatible release ที่อ่าน Actor ใหม่ได้ รักษา FK/history/permission keys ที่ถูกใช้งานแล้ว. ห้ามลบ reviews/audit/receipt หรือเปลี่ยนเป็น Teacher เพื่อคืน Schema เก่า รายละเอียด recovery ตามข้อ 8 ของ [ข้อเสนอหลัก](SUPER_ADMIN_ACTOR_SCHEMA_PROPOSAL_2026-11-22.md)

## Compatibility and Database Risks

- Teacher/Head review guard และ body เดิมต้องคง: Stage map ย้ายที่อยู่เท่านั้น ไม่เพิ่ม expected fields/reason requirement ใหม่ให้ clients เดิม. Staff cancellation/Student submit/cancel และ Academic snapshot/history ยังใช้ flow เดิม
- Default Model reads, selected review attributes, Teacher/Staff associations และ Admin detail renderer ต้องรองรับ nullable old actor columns + actual Admin descriptor ก่อนเปิด writes; ห้ามใช้ inner join แล้วทำให้ Admin review หายจาก history
- แยก class advisor ของ Student จาก Project Advisor และแยก Head department policy; Admin action ไม่เปลี่ยน relationship. ป้องกัน concurrent advisor/Teacher department/Head flag/permission changes ขณะ authorization มิฉะนั้น state lock อย่างเดียวไม่รักษา scope
- `staffDocuments.snapshot()` เลือก history ด้วย `actor_role='teacher'/'department_head'` และ `missing()` ต้องมี Teacher IDs. ต้องมี policy สำหรับ Admin approval evidence/signatory และ compatible reader ก่อน activation ของ Approval แม้ยังไม่เปิด Admin document writer
- Review ไม่ได้ snapshot original assignment ครบทุกอย่างอยู่แล้ว การเก็บ relationship context ใหม่ให้เริ่ม ณ การกระทำใหม่ ห้ามอ้างว่ารู้ตัวตนผู้รับผิดชอบย้อนหลังทุกแถว
- `coop_reviews_transition_check`/reason CHECK มี NOT VALID ใน Source; ต้องตรวจ target/legacy ก่อนกำหนด validation plan. Exact table/FK inventory ใน manual Student cleanup อาจปฏิเสธ Schema ใหม่โดยตั้งใจ ไม่แก้หรือรัน Cleanup เพื่อรองรับการพัฒนานี้
- Governance/deletion preflight ต้องเห็น Admin business FKs/receipt dependencies ใหม่; principal ที่มี history ต้องรักษาตัวตนและใช้ deactivation ตาม lifecycle ไม่ cascade หรือย้ายประวัติ
- Schema/permission changes ต้องมี compatible rollout/rollback; ห้ามถือ column presence หรือ frontend enabled flag เป็น readiness หลักฐานว่า FK/CHECK/Trigger/legacy readers/policy พร้อม

## Remaining Blockers and Untested Items

**Remaining Blockers:** D01/D02 ยังไม่ finalized; D07 ยังเป็น architecture choice ไม่ใช่ approval ของ DDL contract รายละเอียด; D08 ไม่อนุญาต deployment. ยังไม่มี write controller/service, scope/permission registration, actual password verification สำหรับ Approval, typed FK/Model changes, transactional Business+Central Audit, durable idempotency, compatible Admin approval snapshots หรือ UI mutation

**Untested:** Shared stage extraction และ prepared validator ยังไม่ได้รัน; legacy Teacher/Head/Staff/Student regression, Admin positive/negative authorization, real schema constraints, transaction atomicity, revocation ขณะรอ lock, stale write/retry, commit uncertainty, Shared Confirmation/Responsive/Session, document generation compatibility และ upgrade/rollback ยังไม่มีผลใหม่ ผู้ใช้เป็นผู้ตรวจรับภายหลัง; ถ้าจะให้ Codex รัน checks ต้องอนุญาตเฉพาะรอบนั้น

User acceptance หลัง Implementation ต้องครอบคลุม Advisor approve/reject → Head approve/reject ตาม stage ที่อนุมัติ, Actor injection, missing reason/preconditions, Native/Teacher-grant identity, same-person two-stage ตาม D02, out-of-scope, revoked/expired during locks, repeated operation, audit failure rollback และอ่าน history/ออกเอกสารได้ทั้ง legacy กับ Admin โดยไม่เปลี่ยน snapshot เดิม ทั้งหมด **PENDING USER RESULTS** ไม่ใช่ผลทดสอบ

## Next Implementation Module

งานถัดไปยังอยู่ที่ **Approval Module**: ปิด D01/D02 และ schema contract ส่วนที่เกี่ยวข้องก่อน จากนั้นเตรียม typed FK upgrade + compatible readers/document evidence + authorization + atomic command writer และ UI ตามขอบเขตที่อนุมัติ หลัง Approval พร้อมจึงพิจารณาโมดูลหนังสือ/ผลตอบกลับเป็นโมดูลถัดไป ไม่เริ่ม Recruitment, Supervision, Advisor override, Evaluation หรือ Final Exam ในรอบนี้

## Updated Files and Baseline

ก่อนงาน **14 Modified / 10 Untracked / 0 Deleted**, HEAD `6e070c1`. รอบนี้เพิ่ม shared rules, prepared validator และรายงานนี้ รวม 3 ไฟล์ใหม่; แก้ `roleWorkflow.service.js` เฉพาะ stage extraction และเพิ่ม Current Handoff. หลังงาน **14 Modified / 13 Untracked / 0 Deleted**. Files ใน baseline รวมรายงานข้อเสนอเดิมและงาน Backend/Frontend เดิมคงอยู่ทั้งหมด ไม่ Commit/Push/Reset/Restore/Stash

หลักฐาน Source: `roleWorkflow.service.js`/routes/controller/validator, `coopRequestReview.model.js`, `postgresIntegrity.js`, `superAdmin.service.js`/routes/policy/workspace/deletion, `staffDocuments.service.js` และ `superAdmin.js`/`superAdminWorkspaces.js`/`superAdminManagement.js`. Source ปัจจุบันเป็นพฤติกรรมหลัก ส่วนรายงาน/Handoff เดิมให้บริบท ไม่ยกผลเก่ามาเป็นผลทดสอบใหม่
