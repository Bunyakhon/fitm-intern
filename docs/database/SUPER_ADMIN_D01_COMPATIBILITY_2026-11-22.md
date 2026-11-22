# D01 Authorization Matrix and Approval Compatibility

## Current Approved Policies Implementation — 22 November 2026

Project Owner อนุมัติแล้วตามคำสั่ง **Super Admin Approved Policies Implementation & Database Readiness**: **D01 five operations + department-only explicit authorization; D02 same Admin sequential separate Command/Transaction/Audit; History append-only; official delegation for delegated signing; D08 staged planning only.** สถานะ Pending/Proposed ของนโยบายเหล่านี้ใน recordsก่อนหน้าถูกแทนเฉพาะส่วนนี้ ไม่ใช่อนุญาต SQL/Tests/Deploy/Grants/Activation

**IMPLEMENTED SOURCE:** `superAdminApproval.policy.js` มี approved 5-key resolver, live Native/Teacher-principal authorization และ typed session errors โดยไม่ fallback permission/role. เพิ่ม `superAdminApproval.scope.js` ตรวจ Student→class advisor→Teacher.department และ managed+granted department context ของ principal; authoritative storage ยังขาดจึงปฏิเสธด้วย503 ไม่ hardcodeหรือรับscopeจากFrontend/Teacher membership. แยก `superAdminApproval.activation.js` ที่ปิด writeก่อนDBเสมอ

Writer reuseเดิม เพิ่ม permission/policy/scope provenanceใน Central Audit transactionเดิม; D02/state/history/replay/password/locks/uncertain commitคงเดิม. เพิ่ม prepared read-only history service/controller โดยใช้ compatibility reader; unmounted และ fail closedก่อนDBเมื่อscope storeขาด. Workspace notice/codeเปลี่ยนเป็น ADMIN_APPROVAL_DISABLED ตาม approved policy แต่ไม่มี UI/route/active grant change

**Signatory:** เพิ่ม `documentSignatory.contract.js` ตรวจโครงสร้าง signer/delegator/delegatee/evidence/authority/scope/time/status/document-revision/audit separation โดยคืน NOT_AUTHORIZED และ signing_available=false; live delegation authorizerปิด503จนมีofficial backend store. ไม่เปลี่ยน saved signer/legacy reads/snapshot/checksum/Staff generation และไม่เปิด Document Write. Storage proposal ของ department/authority/delegation/usageอยู่ใน Runbook แยกจากสิ่งที่มีจริง ไม่เดาFKtargetมาสร้างDDL

**History / Schema / Readiness:** Prepared Review guardsยังไม่Apply; historyPolicyประกาศAPPEND_ONLY ไม่มี correction/force-status operationเพิ่มใน5keys. Migration metadataบันทึกapprovedpolicies/permission activationdependencies แต่activeModels/allowlist/CHECK/grantsคงเดิม. เพิ่ม SELECT-only `backend/scripts/prepared/superAdminApprovalPreflight.sql` เป็นcompanion; fullpreflight/preservationgeneratorsreuseและauditverificationเพิ่มpermission/scopeprovenance. **PREFLIGHT PREPARED — NOT EXECUTED / VERIFIER PREPARED — NOT EXECUTED / Migration NOT APPLIED**

**ADMIN WRITE DISABLED / DATABASE NOT MODIFIED / UNTESTED.** Department-only policy APPROVED แต่ storage/CRUD/canonical registryrecordsยังต้องพัฒนา; scope isolationของ legacy approval-read callersยังต้องintegrateก่อนactivation ไม่ถือว่า old Workspace combined grantsผ่านnewD01scopeแล้ว. แผนD08ล่าสุดมี6Stagesพร้อมEntry/Exit/StopConditionsและแผนRecoveryหลังtypedhistoryใน [Approved Policies Runbook](SUPER_ADMIN_APPROVAL_READINESS_RUNBOOK_2026-11-22.md#approved-policies-and-source-integration--22-november-2026)

**Git:** actual baseline14 Modified/25 Untracked (ไม่ใช่22ที่ระบุในไฟล์แนบ) →14 Modified/29 Untracked,0Deleted. เพิ่ม4: activation/scope/signatory modules+SQL; แก้ baseline14: policy/service/controller/workspace/contract/migration/preflight/preservation และ6เอกสาร. Checklist80→85, PENDING USER RESULTS; **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED**. Next: authoritative department storage+governance/source integration และtarget-specific evidenceตามD08ในงานอนุญาตแยก;ไม่เริ่มเอง

## Current Exact Preflight and Preservation Preparation — 22 November 2026

ตามคำสั่งแนบ **Exact Schema Preflight & Data Preservation Readiness** เพิ่ม Source ที่ใช้งานได้ในงานตรวจอนาคต: `superAdminApproval.preflight.js` สร้าง read-only catalog/scans และ pure assessor จาก registered source Models+Integrity+typed contract; `superAdminApproval.preservation.js` สร้าง counts/keyed fingerprints/orphan/history/Audit/checksum queries และ pure before/after assessor. ไม่ import app/connection/initializer; ไม่มี executor/CLI/DDL/DML/locks/automatic activation. **Builders/assessors/SQL: NOT EXECUTED. Actual Exact Preflight/Data Preservation: NOT VERIFIED**

Prepared assessors แยก PASS/FAIL/NOT VERIFIED ภายหลังเมื่อมีหลักฐานจริง; ขาดข้อมูล/over-cap/deparser ambiguity/unknown snapshot/history ต้องไม่ PASS. Scope catalog ตรวจ exact columns/PK/FK/CHECK/index/trigger/function และ reviewed target-specific dependency/owner/ACL evidence; preservation จับทุก registered application table เพื่อเก็บ Student cleanup/personnel/central Audit/documents baseline แบบ dynamic ไม่มี count คงที่. Row evidence เป็น private fingerprints ไม่ใช่ copies/credentials; ไม่มี exporter/log raw data

Migration Draft อ้าง read-only tooling ใหม่ แต่ **deploymentReady=false**; ไม่ได้สร้าง Apply Runner หรือ runtime activation verifier. Owning-transaction locked preflight/precommit capture ยังต้อง integration ในงานที่อนุญาตแยก; committed READ ONLY snapshots ไม่เห็น uncommitted DDL ใน session อื่น. Source-defined expression/default/predicate ที่ deparser จัดรูปต่างยัง NOT VERIFIED จนมี canonical evidence review ไม่ใช้ normalized text เพื่อข้าม Integrity

**D01:** principles APPROVED; 5 operation grants PROPOSED, scope/governance/history/signatory PENDING. **D02 APPROVED คงเดิม** แยก Command/Transaction/Audit คนเดียวสองขั้นได้. ไม่เปิด Grant/Route/Feature Gate; snapshot generation/HTML/checksum/signer/responsibility/actual Actor เดิมไม่เปลี่ยน

เอกสารใช้งาน Source, Matrix9คอลัมน์สำหรับ Owner, Snapshot-v2 checklist, dependency order/ความเสี่ยง และ **Deployment/Recovery Runbook11ขั้น** อยู่ใน [Readiness Runbook](SUPER_ADMIN_APPROVAL_READINESS_RUNBOOK_2026-11-22.md). หลักฐานทุกขั้นใน runbook ยัง NOT VERIFIED/NOT EXECUTED; backup/restore/read-only SQL/migration/checks ต้องมี authorization แยก

**Git รอบนี้:** 14 Modified/22 Untracked → 14 Modified/25 Untracked, 0 Deleted. เพิ่ม 2 Source libraries+Runbook1; แก้ baseline6: migration draft, รายงานนี้, Approval Preparation, Actor Proposal, Checklist, Handoff. Checklist75→80 เพิ่ม SA76–SA80 ทุกกรณี PENDING USER RESULTS. **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED**; ไม่เรียก JS/SQL/schema/data verification หรือ tools ที่ห้าม

**Pending/Next:** Owner ยืนยัน D01/signatory/D08 และพิจารณาอนุญาต read-only evidence collection ภายหลัง; resolve exact catalog/canonical/dependency/legacy anomalies ก่อนสร้าง reviewed deployment orchestration. Runtime activation gates คงปิด. ส่วนสถานะเดิมด้านล่างเก็บเป็นประวัติ; ข้อความที่ว่ายังไม่มี preflight/preservation Source ถูกแทนด้วย libraries ที่เตรียมแล้วเฉพาะส่วนนี้ ไม่ได้หมายความว่าผ่าน preflight จริง

## Current Readiness Update — 22 November 2026

ตามคำสั่งแนบ **D01 Policy Finalization & Schema Implementation Readiness** ใช้ Matrix และ Writer เดิมต่อ ไม่ออกแบบ Dashboard/Writer ใหม่. คำสั่งล่าสุดระบุรายการ D01 ว่าเป็น “นโยบายที่เสนอให้พิจารณา” จึง **ยังไม่เปลี่ยน Operation/scope เป็น APPROVED**. ส่วนนี้แทนสถานะ preparation ที่ระบุว่ายังไม่มี Migration Source ในรอบก่อน; รายละเอียดและประวัติเดิมด้านล่างยังคงอยู่

| ส่วน | สถานะล่าสุด | ขอบเขต |
| --- | --- | --- |
| D01 หลักการทำงานตาม Operation โดยใช้ตัวตนจริง | APPROVED | ไม่ impersonate/ไม่เปลี่ยน academic ownership; ไม่ใช่ blanket permission |
| D02 คนเดียวอนุมัติสองขั้น | APPROVED | ทีละ Command/Transaction/Audit หลังขั้นก่อน commit; ไม่ข้ามขั้น/ไม่ทำผลซ้ำ/ไม่บังคับเหตุผลเพราะคนเดียวกัน |
| Approve Stage 1 — `coop-requests.advisor-approve` | PROPOSED / BLOCKED activation | advisor_review → department_head_review; key/grant/scope ยังรอ Owner |
| Reject Stage 1 — `coop-requests.advisor-reject` | PROPOSED / BLOCKED activation | advisor_review → rejected; reason ตามเดิม |
| Approve Stage 2 — `coop-requests.head-approve` | PROPOSED / BLOCKED activation | department_head_review → approved; ต้องมีผลขั้น 1 ที่ commit แล้ว |
| Reject Stage 2 — `coop-requests.head-reject` | PROPOSED / BLOCKED activation | department_head_review → rejected; ต้องมีขั้น 1 และ reason |
| History — `coop-requests.history.read` | PROPOSED | key เฉพาะยังไม่ active; เส้นทางอ่านเดิมใช้ accounts.read + overview.read ตามเดิม |
| Writer/validator/shared rules/history/reader/atomic audit | IMPLEMENTED SOURCE / UNTESTED | reuse source เดิม; writer ยังไม่เชื่อม Route; ไม่รับรอง transaction runtime |
| Typed FK/CHECK/index/association/Review guards | PREPARED / NOT APPLIED | detached contract และ Migration draft ใหม่; Active Models/Integrity ไม่เปลี่ยน |
| Snapshot v1 reader/v2 builder | IMPLEMENTED SOURCE / UNTESTED | v2 ผูก request/Student/history; ไม่เชื่อม generation |
| Document evidence acceptance/signatory authority | BLOCKED / Pending Decision | Role/approval/ผู้บันทึกไม่มอบอำนาจลงนามอัตโนมัติ; legacy generation คงเดิม |
| Deployment/readiness verifier/activation | BLOCKED | ไม่รัน SQL/Deploy/checks; policy/scope/schema gates CLOSED |

### Owner Decisions ที่ยังต้องยืนยัน

1. ยืนยัน 5 candidate keys และ grant governance: ใครให้/ถอนสิทธิ์ ใช้ Native Admin และ Teacher membership เหมือนกันหรือไม่; ห้ามผูกสิทธิ์กับ accounts.write หรือ Workspace เพียงอย่างเดียว. Explicit Operation Grants/no global bypass เป็นแนวทางที่เสนอ; ยังไม่มีการ grant จริง
2. ขอบเขตบริหาร: department/program/academic period/cross-department และความหมายของ global scope ถ้ามี; authoritative scope source และวิธีจัดการ missing/inactive advisor. ยังไม่มี scope storage/predicate ที่อนุมัติ ห้ามใช้ Student.major เป็น department หรือใช้ fallback allow-all
3. History disclosure: ใช้ key ใหม่แทนหรือร่วมกับ combined read guards เดิมอย่างไร; ไม่ตัดสินแทน Owner และไม่เปลี่ยนการอ่านเดิมในรอบนี้
4. รับ Admin evidence ในหนังสือใหม่/revision ใหม่อย่างไร; อำนาจลงนามมาจาก registry/การมอบหมายใด, ใครตรวจ/อนุมัติ signer, รูปแบบ template/evidence/retention/correction. ไม่ใช้ D02 เป็นอำนาจลงนามหรือเหตุให้เปลี่ยน signer
5. D08: target/server/operator, maintenance window, RPO/RTO, backup/restore rehearsal และผู้อนุญาตการ execute/verification/activation. คำสั่งเตรียม Source รอบนี้ไม่อนุญาตขั้นตอนเหล่านั้น

D03–D06 ยัง Pending สำหรับโมดูลถัดไป; Typed Admin FK เป็นแนวทางที่ผู้ใช้เลือกให้เตรียมใน Approval แต่ไม่เท่ากับอนุมัติ DDL/การย้าย Actor ของทุกโมดูลตาม D07

### Migration Source ที่เตรียมจริง

เพิ่ม [`superAdminApproval.migration.js`](../../backend/src/db/prepared/superAdminApproval.migration.js) เป็น **pure `buildMigrationDraft()`** ไม่มี connection/query/CLI/runner/startup registration และ **ไม่ได้เรียกฟังก์ชันนี้ในรอบนี้**. คืน statement arrays กับ prerequisite manifest สำหรับผู้พัฒนางาน deployment ภายหลัง; **deploymentReady=false, activation=CLOSED**. ไม่ใช่ script พร้อมคัดลอกไปรัน และไม่เพิ่ม migration-based workflow/ledger

- Source จาก `coopRequestReview.model.js`, `postgresIntegrity.js`, `schemaIntegrity.js`, `superAdminIntegrity.js` และ prepared contract เดิม. Contract export สำเนา legacy CHECK definitions เพื่อไม่เขียน expression ซ้ำหรือเดาชื่อ. Existing Teacher/Staff/Student FK/associations คงเดิม
- เตรียม nullable/default-free super_admin_id UUID, review_stage varchar(32), operation_id UUID, command_sha256 char(64), Admin FK RESTRICT และ partial unique (super_admin_id, operation_id). ไม่แก้ permissions CHECK/allowlist/grants
- เพิ่ม replacement CHECKs ใต้ชื่อ _expanded แล้ว VALIDATE **ก่อน** drop/rename ชุดเดิมใน transaction เดียว. สแกน legacy rows ด้วย; ถ้ามี historical violation ของ source NOT VALID ต้อง abort และรายงาน ไม่มีการแก้แถวให้ผ่าน. ไม่รับประกันว่าจะ migrate ข้อมูลจริงผ่าน
- เตรียม CREATE FUNCTION แบบไม่ replace และ immutable Review UPDATE/DELETE/TRUNCATE guards. หากพบชื่อ/partial deployment ที่มีอยู่ต้องหยุด ไม่ IF EXISTS/ไม่เขียนทับ function ที่ไม่รู้จัก. Central Audit FK/guards เดิมต้องตรวจและคงไว้; transactional audit ไม่ถูกแทนด้วย trigger นี้
- Setup draft ใช้ local timeouts, PostgreSQL16/writable/origin/READ COMMITTED target checks, maintenance/Admin advisory locks และ ACCESS EXCLUSIVE locks ตามลำดับ. ค่าตั้งต้น 5s/180s ต้องทบทวนตามขนาดข้อมูล/maintenance window ไม่ใช่ผล benchmark. Locks บล็อก reads ชั่วคราวด้วย จึงต้องวาง downtime
- มี guarded rollback draft เฉพาะ **ไม่มี typed metadata/history และไม่มี coop-request.review Audit receipts**; restore source legacy CHECKs/NOT VALID state โดยไม่ลบ Review/Audit rows. หาก live baseline ต่างจาก source หรือมี dependency ใหม่ ต้องเตรียม target-specific rollback; DROP RESTRICT ไม่ใช้ CASCADE. หลังมี typed history ให้คง expansion และ rollback application ไป compatible release

**ยังไม่พร้อม execute:** exact catalog/legacy-data preflight, preservation digest capture/comparison, post-DDL verification และ deployment orchestrator เป็น requirements ใน manifest **ยังไม่ implement เป็น executable verifier**. Target SQL checks ไม่พิสูจน์ server/Docker context. ต้องตรวจทุก column/default/PK/FK/CHECK validation flag/index predicate/trigger body/enabled state/owner/ACL/dependencies ภายใต้ locks ก่อน DDL. Reuse แนวทาง PostgreSQL parse-tree comparison ใน initialize.js เมื่อได้รับอนุมัติ ห้าม normalize จนเสีย casts/grouping หรือเรียก db:init/reset เพื่อทดลอง

### Snapshot และ Signatory Integration

ปรับ pure `prepareApprovalSnapshotV2({ request, student, reviews })` ให้รับ request context ที่ชัดเจน: valid request/Student IDs, request.student_id ต้องตรง, ทุก history row ต้องเป็นคำร้องเดียวกัน, มี approve สองขั้นอย่างละหนึ่งและไม่มี reject/cancel, review IDs ต่างกันและเวลาขั้น 2 ไม่ก่อนขั้น 1. คืน subject IDs พร้อม actual approvers และ responsibility. **ไม่บังคับให้ Admin สองขั้นต่างคน** ตาม D02; equal timestamp precision ไม่ใช่เหตุ reject แต่ตัว Writer ยังคงแยก transaction. ไม่มี caller ใช้ builder เพื่อ generate และการตรวจนี้ไม่แทน live permission/FK/academic/signatory authorization

Reader รับ legacy/v2 และ document projection อ่าน subject ที่ v2 บันทึกไว้ได้; legacy snapshots ไม่ถูก rewrite. `staffDocuments.snapshot()/missing()/requireComplete()` และ dev-letter-v1 ยังไม่ยอมรับ Admin v2 เพื่อ generate; template renderer ไม่ได้รับการแก้ไข. ต้องมี release ที่อนุมัติ acceptance policy/template และแยกตรวจ signer ก่อนเปิด writer เพื่อไม่สร้างคำร้อง approved ที่ปลายทางใช้ไม่ได้. ชื่อ signer ปัจจุบันเป็น saved metadata และ authority ยัง NOT_VERIFIED_BY_CURRENT_SCHEMA; ไม่เติม Admin/responsible Teacher/Staff เป็น signer เอง

### Integration ที่รักษาไว้และ Activation Preconditions

5 operations ยังคงใช้ keys จาก `superAdminApproval.policy.js`; mutations ผ่าน strict command validator + shared approval rules + writer เดิม ไม่รวมสองขั้นเป็นคำสั่งเดียว. Request mutation/typed Review/Central Audit อยู่ transaction เดียวกันตาม Source; replay อ้าง historical receipt หลัง reauthorization ไม่อ้างว่าปัจจุบันคำร้องยังอยู่สถานะเดิม. Commit uncertainty ต้อง reconcile operation ID ไม่รายงาน success ที่ยืนยันไม่ได้. GET history ไม่สร้าง success Audit

Active Model ยังไม่มีคอลัมน์ใหม่; writer ไม่ได้ mount และ policy/scope/schema gates ปฏิเสธก่อน writer เข้าฐาน. Activation release ต้องจัด **active Model fields + associations + schemaIntegrity FK/index + postgresIntegrity CHECK/guards** ให้ตรง expanded schema ด้วย. Initializer เดิมตรวจ extra columns/definition drift จึงห้ามรัน initializer เก่าหรือ sync/alter เพื่อ “แก้” expansion. ไม่เปลี่ยน Authentication/JWT/Teacher membership/password/revocation และ Development-only restrictions

| ลำดับในอนาคต | เงื่อนไข/หลักฐานก่อนเดินต่อ |
| --- | --- |
| 1. Database Backup | Owner อนุญาต target/backup/retention/RPO/RTO; backup แยกจาก source และ restore rehearsal ที่ได้รับอนุญาต; ไม่เก็บข้อมูลจริงใน repo |
| 2. Schema Preflight | ตรวจ server/PG16/schema baseline ภายใต้ locks; source vs deployed exact definitions, legacy invalid/orphans/dependencies และ preservation state; drift/invalid ต้องหยุด |
| 3. Migration Execution | อนุญาตแยก; reviewed runner ใช้ READ COMMITTED หนึ่ง transaction, setup→preflight→expansion→verification→commit; ไม่มี partial commits |
| 4. Data Integrity Verification | CHECK/FK validated, index ready/valid, guards เปิด; compare keyed digests ทุก legacy row โดยตัดเฉพาะสี่ NULL keys ที่เพิ่ม; assignments/snapshots/HTML/checksums/Audit คงเดิม |
| 5. Application Compatibility Verification | ผู้ใช้ตรวจ legacy/expanded readers, active Model/integrity alignment, snapshots/template/signatory, Teacher/Head/Staff flow และ Audit filters; ห้าม rollback ไป release ที่อ่าน typed history ไม่ได้ |
| 6. Activation Gate | D01 keys/grants/scope/history และ document policy อนุมัติ; exact runtime verifier พร้อม; deploy/verification ที่จำเป็นครบ. รอบนี้ยังไม่มี route/feature gate เปิดได้ |
| 7. Manual Acceptance | ผู้ใช้ตรวจ Checklist รวม D02/permissions/revocation/concurrency/replay/audit rollback/uncertainty/reader+document; ไม่สร้างผล PASS แทนผู้ใช้ |
| 8. Rollback / Recovery | ก่อน commit ใช้ rollback transaction; หลัง commit ปิด writes และคง compatible readers; reverse DDL เฉพาะตรวจไม่มี typed history/dependencies และได้รับอนุญาต. Restore ทั้งฐานเป็น recovery ตามแผนที่อนุมัติและต้องพิจารณาธุรกรรมหลัง backup |

**Database Risks:** source legacy NOT VALID อาจซ่อน violations; CHECK/unique-index scans และ ACCESS EXCLUSIVE อาจ timeout/กระทบอ่าน; append-only guards เพิ่มข้อจำกัดให้ cleanup เดิม; cleanup SQL inventory ไม่รู้จัก FK/guards ใหม่และควรปฏิเสธ ห้ามแก้/รันเพื่อให้ผ่าน. Migration นี้ไม่แก้ permission scope/signatory/DB owner bypass; DB owner ยังเปลี่ยน guards ได้เช่นเดิม. ไม่มี data backfill/ข้อมูลส่วนบุคคลในผลรายงาน

**Untested:** Migration draft builder/DDL/up/down/preflight/locks/data preservation ยังไม่รัน; snapshot binding/malformed evidence/reader alias/HTML/checksum และ writer authorization/atomicity/concurrency/replay/recovery ยังไม่มีผล runtime ใหม่. **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** Checklist เพิ่ม SA72–SA75, ทุกกรณี PENDING USER RESULTS

**Git รอบนี้:** ก่อน 14 Modified / 21 Untracked / 0 Deleted; หลัง 14 Modified / 22 Untracked / 0 Deleted. เพิ่ม migration draft 1 ไฟล์; แก้ baseline 7 ไฟล์: contract, snapshot compat, รายงานนี้, Approval Preparation, Actor Proposal, Checklist และ Handoff. ไม่ลบ/เขียนทับงานค้าง ไม่แก้ active routes/Models/Frontend/cleanup/DB และไม่ Commit/Push

**Next Implementation Task:** ปิด D01 operation/scope/history และ document evidence/signatory decisions จาก Owner แล้วทำ executable exact preflight/preservation verifier + target-specific deployment orchestration ในงานที่ได้รับอนุญาตแยก. โมดูลถัดจาก Approval ตาม dependencies คือ Document Evidence Compatibility; ยังไม่เริ่ม Admin Document Write หรือโมดูลอื่นในรอบนี้

## Prior Compatibility Record

22 พฤศจิกายน 2026 (Asia/Bangkok). ต่อจากคำสั่ง Project Owner เรื่อง D01 Authorization Policy & Approval Schema Compatibility และ [Approval Preparation](SUPER_ADMIN_APPROVAL_PREPARATION_2026-11-22.md)

**D01 PRINCIPLE APPROVED / OPERATION DETAILS PENDING.** หลักการที่ผู้ใช้ยืนยันคือ Super Admin ทำงานตาม Operation และเงื่อนไขธุรกิจได้โดยไม่เปลี่ยน Role หรือ Impersonate. หลักการนี้ไม่ให้ Global Bypass, ไม่ยืนยัน scope/grants/ผู้ลงนาม และไม่เปิดทุก Operation โดยอัตโนมัติ. Matrix ด้านล่างเป็นรายละเอียดสำหรับยืนยันก่อน activation

**D02 APPROVED** คงเดิม: Admin คนเดียว approve ขั้น 1 แล้วขั้น 2 ได้ แยก Command/Request/Transaction/Audit ตามลำดับ ไม่ทำสองขั้นในครั้งเดียว ไม่สร้าง side effects ซ้ำ และไม่บังคับ reason เพราะเป็นคนเดียวกัน. Reject ยังคงต้องมี reason ตาม Service เดิม

**Admin Approval Write: CLOSED. Database: NOT MODIFIED. Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่รัน SQL/Migration/DB query/automated checks/Docker หรือ Commit/Push

## D01 Policy Matrix

### Actor และบทบาทที่ Source มีอยู่

| ชื่อทางธุรกิจ | ตัวแทนใน Source ปัจจุบัน |
| --- | --- |
| Teacher / Class Advisor | Teacher account; การพิจารณาคำร้องอิง `students.advisor_teacher_id` |
| Academic Supervisor / Project Advisor | งานนิเทศ/โครงการใช้ Teacher ที่สัมพันธ์กับ `students.coop_advisor_teacher_id`; ไม่มี JWT actor ใหม่ชื่อ Academic Supervisor/Project Advisor ให้เปลี่ยนเข้า |
| Department Head | Teacher account + `is_department_head` และ department guard; ตัวตนจริงยังเป็น Teacher |
| Department Staff | DepartmentStaff account + active/live route guards; ต้องยึด scope ของแต่ละ Service จริง ไม่สมมติว่าทุก Staff operation จำกัด department เหมือนกัน |
| Cooperative Education Administrator | ไม่มี fixed JWT actor ชื่อนี้ในเส้นทางที่อ่าน; Admin `chair` เป็น Workspace ไม่ใช่ authority grant ใหม่ |
| Super Admin | Native principal หรือ Teacher session ที่ผูก Admin membership ตาม password/version/revocation guards. Actual business authority เป็น Super Admin principal/grant ส่วน authenticated identity ยังคงตัวตนเดิม |

ต้องแยก **Actual Actor**, **Responsible Academic**, **Responsible Staff**, **Authorized Signatory** และ **Subject**. Review `teacher_id` เดิมหมายถึง Teacher ผู้ทำรายการจริง ไม่ใช่ช่องใส่อาจารย์ผู้รับผิดชอบแทน Admin. `super_admin_id` ต้องอ้าง principal/grant ของผู้ทำจริง ส่วน Student/advisor pointers คงเดิม และข้อความผู้ลงนามไม่ใช่ผลจากการอนุมัติด้วย Admin

### Approval operations จาก 5 keys ที่เตรียมไว้

ชื่อ keys อ่านจาก `superAdminApproval.policy.js`; ไม่เพิ่มชื่อใหม่และไม่ลงทะเบียนเข้า active allowlist ในรอบนี้. Allowed roles ช่อง Admin เป็น **ร่าง Operation policy ภายใต้หลักการที่อนุมัติ**; รายการ Actor เดิมเป็นพฤติกรรม Source ไม่ใช่การให้สิทธิ์เพิ่ม

| Operation | Required Permission | Allowed Roles | Required Business Conditions | Actual Actor Type | Responsible Entity / Subject | Audit Event | Database Dependencies |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Approve Stage 1 | Admin เสนอ `coop-requests.advisor-approve`; Teacher เดิมใช้ role/relationship guard | เดิม Class Advisor Teacher; เสนอ authorized Admin ตาม D01 scope | อยู่ advisor_review, expected state/time ตรง, history ไม่เคยจบขั้นนี้, assignment/scope ถูกต้อง; ผลเป็น department_head_review เท่านั้น | Teacher เดิม / Super Admin principal สำหรับคำสั่ง Admin | Class advisor ของ Student คงเดิม; Subject = CoopRequest/Student ไม่ย้ายเจ้าของ | เดิม Business Review approve; Admin source เตรียม `coop-request.review` + Review ต่อ command | Teacher/Student/Request FKs เดิม; Admin FK/stage/operation uniqueness และ Audit FK ที่ต้องพร้อม |
| Approve Stage 2 | Admin เสนอ `coop-requests.head-approve`; Head เดิมใช้ Teacher flag/department guard | เดิม Head; เสนอ authorized Admin | อยู่ department_head_review และมีผลขั้น 1 บันทึกแล้ว; คนเดียวกันได้ตาม D02; แยก transaction; final approved หลังผ่านขั้นนี้เท่านั้น | Teacher ภายใต้ Head authority / Super Admin | Head department context ตาม advisor relationship; Subject เดิม ไม่กำหนด Head คนใหม่จาก Admin | Review และ Central Admin Audit ของขั้น 2 แยกขั้น 1 | เช่นเดียวกับขั้น 1 + compatible stage history และ document evidence |
| Reject Stage 1 | Admin เสนอ `coop-requests.advisor-reject`; Teacher guard เดิม | Class Advisor Teacher / proposed authorized Admin | อยู่ advisor_review, reason ไม่ว่าง, state/history/scope ตรง; ผล rejected ไม่เดินไปขั้น 2 | Teacher / Super Admin | Class advisor/Subject เดิม | Business Review reject; Admin `coop-request.review` decision reject | Typed actor CHECK, reason constraint, request locks และ atomic audit |
| Reject Stage 2 | Admin เสนอ `coop-requests.head-reject`; Head guard เดิม | Head / proposed authorized Admin | อยู่ department_head_review, หลักฐานขั้น 1 พร้อม, reason ไม่ว่าง; ผล rejected | Teacher ภายใต้ Head authority / Super Admin | Academic context และ Subject เดิม | Review reject และ Central Admin Audit แยก command | Stage/history checks, typed FK และ audit dependencies |
| View Approval History | เดิม Admin Workspace ใช้ `accounts.read` + `overview.read`; เสนอ operation เฉพาะ `coop-requests.history.read` | Teacher เฉพาะ Student ใน scope; Head department scope; Staff guard เดิม; Admin ที่ผ่าน combined read guards เดิม | Authenticate/live authorization ก่อนอ่านตามเส้นทางเดิม; proposed scope/disclosure policy ต้องยืนยัน; GET ไม่เปลี่ยนข้อมูล | ไม่มี write Actor ใหม่; คืน Actual Actor ของแต่ละ history row | Subject = request/Student; Responsible ไม่ถูกนำมาปลอมเป็น actual reviewer | ไม่สร้าง approval-success Audit จาก GET | Legacy Review/Teacher/Staff references; optional Admin read projection ที่ไม่อ้าง column ใหม่โดยตรง |

`accounts.write`, Workspace switcher หรือ `POLICY_STATUS.principle='APPROVED'` ใช้แทน permission/scope ของคำสั่งไม่ได้. ประเด็นว่าจะแทนที่ combined history read เดิมด้วย key เฉพาะหรือให้ทำงานคู่กันยังรอยืนยัน ไม่เปลี่ยนสิทธิ์อ่านเดิมให้กว้างขึ้นหรือแคบลงเอง

### Business operations นอก Approval

ตารางนี้แสดง Matrix/dependencies สำหรับการวางลำดับงานเท่านั้น รอบนี้ไม่ implement/open mutations ของโมดูลเหล่านี้ และไม่ตั้งชื่อ Admin permission ใหม่โดยพลการ

| Operation | Required Permission | Allowed Roles | Required Business Conditions | Actual Actor Type | Responsible Entity / Subject | Audit Event | Database Dependencies |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Document Management | เดิม Staff route/active guards; Admin write permission ยังไม่กำหนด; Admin อ่านผ่าน Workspace gates เดิม | Staff เดิม; Admin ตามหลักการแต่ writes ปิด | approved/document_issued/in_progress, evidence ครบ; Placement ต้อง generated cooperation revision + accepted response; version/checksum/issue date; signatory policy แยก | Staff recorder เดิม; proposed Super Admin recorder ไม่ใช่ signer | Responsible academic จาก Student/approval context; Staff recorder ตาม document references; Subject=request/Student | `CoopDocumentRevision` create/edit/generate/regenerate; CompanyResponseHistory แยก | Staff creator/updater/revision/response FKs; composite cooperation revision FK/trigger; Admin actor ยังไม่ขยาย |
| Supervision Records | เดิม Teacher/Project Advisor guards; Admin write permission ยังไม่กำหนด | Assigned Teacher; Mentor เฉพาะ confirmation ตาม token เดิม; Admin writes ปิด | Student/Teacher/mentor/request relationship ตรง, appointment confirmed/version/snapshot สำหรับผล; completed freeze | Teacher เดิม; Mentor confirmation ของตน; Admin ต้องมี typed actor ใหม่ | Assigned Teacher/mentor คงเดิม; Subject=Student/appointment/result | SupervisionEvent และ ResultRevision เดิม | Teacher author/revision FKs, appointment/image composite FKs, result/appointment/history guards |
| Advisor Assignment | Class Advisor Admin operation เดิมใช้ accounts.read + accounts.write + permissions.write; Project assignment ไม่มี Admin permission ที่ active | Student ขอ Project Advisor, requested Teacher accept/reject; Head direct assign/Admin direct Project role ปฏิเสธ | คง request+acceptance/confirmed relationship และ locks; Class Advisor Admin เปลี่ยนได้ภายใต้ no-active-request guard เดิม | Student/Teacher เดิม; Class Advisor management ใช้ Super Admin; Project override ยังไม่เปิด | Target Teacher เป็น Responsible Academic ไม่ใช่ actual Admin; Subject=Student | Class Advisor `account.roles` audit; Project request state/time เดิม ยังต้องมี intervention history ก่อนเปิด override | Student Teacher pointers, ProjectAdvisorRequest FKs/state/time checks/one-current index; ยังต้อง D03 |
| Evaluation Management | Company satisfaction ใช้ Student ownership/co_op guard; Admin correction/academic grading permissions ยังไม่กำหนด | Student owner เดิม; Admin reads ตาม Workspace เดิม writes ปิด | Satisfaction 5×1–10 ไม่ใช่คะแนนวิชาการ; correction/version/consent และ final rubric ยังต้องตกลง | Student owner เดิม; Admin editor ต้องเป็น actual Admin ในประวัติใหม่ | Owner=Student, feedback เกี่ยวกับสถานประกอบการ/mentor; academic assessed Student เป็นอีก domain | Satisfaction ปัจจุบัน update row/timestamp ยังไม่มี editor/revision audit ครบ; ไม่กล่าวอ้างว่ามีแล้ว | CompanyEvaluation Student/Mentor FKs และ score checks; correction history/version ยังไม่ติดตั้ง; academic assessment ยังไม่มีโมดูล |
| Examination Management | CO-09 เดิม Staff manager หรือ Admin `topic-exams.manage`; Final Exam ยังไม่มี permission/module | Staff/authorized Admin สำหรับ CO-09 เดิม; Final Pending | CO-09 document/status/version/schedule/conflict/committee guards; Final ไม่ใช้ CO-09 completed แทนคะแนน | CO-09 server-issued Staff/Admin actor string; กรรมการเป็น Teacher ที่รับผิดชอบ | Student/Project เป็น Subject; committee Teacher แยก actual manager | CO-09 exam history ต่อ version; ไม่ใช่ typed Admin FK หรือ final grade audit | CO-09 document/exam/committee/history tables; Final assessment/rubric/publish/retake ต้อง D06 และ schema ใหม่ |

## Approved Proposed and Pending Decisions

| สถานะ | รายการ |
| --- | --- |
| APPROVED PRINCIPLE | Admin ใช้ความสามารถราย Operation โดยไม่ impersonate; แยก Actor/Responsible Academic/Responsible Staff/Signatory/Subject; live Backend authorization; Typed Admin FK direction สำหรับ Approval; D02 sequential same-person approvals |
| PROPOSED DETAIL | Matrix 5 Approval keys, mapping operation+scope, snapshot v2 และ detached SuperAdmin association; ไม่ใช่ active grants/schema |
| PENDING D01 | scope global หรือ department/program/period; ผู้ให้/ถอน grants และขอบเขต; Native กับ Teacher membership ใช้เงื่อนไขเดียวกันหรือไม่; missing advisor/department; legacy history-read permissions เทียบ key ใหม่; disclosure 403/404; ยืนยัน Matrix ราย Operation |
| PENDING DOCUMENT POLICY | Admin approval evidence ใช้ออกหนังสืออย่างไร; ผู้มีอำนาจลงนาม/หลักฐานอำนาจ/การมอบหมาย/วันมีผล; การแก้ผู้ลงนาม/การออกใหม่/retention; ไม่กำหนดเองจาก role/email/name |
| PENDING DEPLOYMENT | D08 target, recovery/window, exact schema/legacy preflight, permitted migration/apply, user testing authorization/results และ activation; ไม่ถือคำสั่งเตรียมงานเป็นอนุญาตรัน |

## Implemented Reader Compatibility

เพิ่ม [coopRequestReview.compat.js](../../backend/src/services/coopRequestReview.compat.js) เป็น layer กลางของ Role Workflow/Staff Documents/Approval history. Active Sequelize Model ไม่ถูกเพิ่ม fields หรือ association ใหม่. Query เลือก legacy columns แบบ explicit และอ่าน **เฉพาะ** Admin ID/stage จาก composite row JSON ผ่าน `to_jsonb`/`jsonb_build_object`; key ที่ยังไม่มีใน row คืน null จึงไม่ generate การอ้าง `table.super_admin_id`/`table.review_stage` ก่อน Migration และไม่ต้อง probe/เปลี่ยน schema

ชื่อ alias มาจาก trusted Review Model และผ่าน Query Generator quoting ไม่มาจาก Client. ไม่มี SELECT * ที่ส่งทั้ง row กลับ, ไม่มี Admin credential join และไม่ส่ง operation digest/Password/Token. เทคนิคนี้เป็น PostgreSQL-specific ตาม stack ปัจจุบัน Source ยังไม่ได้รัน ต้องให้ผู้ใช้ตรวจทั้ง direct detail และ separate hasMany history query รวม ORM alias หลัง deployment ของ Source

Reader คง `actor_role`, Teacher/Staff/Student IDs และ associations เดิม พร้อมเพิ่ม `actual_actor`, nullable `super_admin_id`/`review_stage`. Head normalize เป็น actual Teacher พร้อม authority_role=department_head. Admin normalize เป็น principal/grant ID ไม่ใช่ Teacher ผู้รับผิดชอบ. Unsupported/mixed/malformed actor references แสดง unresolved โดยไม่เลือก Actor ให้เอง คำว่า consistent หมายถึง shape ของ references เท่านั้น ไม่ใช่ผลตรวจ signature/FK validation/permission

Role Workflow request detail และ Head list ใช้ projection/normalizer นี้ภายใต้ authorization/MVCC เดิม; Staff document history ใช้ layer เดียวกัน. Stage history helper และ prepared writer ใช้ stage interpretation ร่วมกัน. ไม่เปลี่ยน Teacher/Head/Staff/Student mutation contracts หรือเปิด Admin route. Frontend renderers เดิมยังคงอยู่; Admin Workspace ใช้ canonical actor labels แล้ว ส่วน renderer อื่นที่อ่านเฉพาะ legacy fields ต้องตรวจ typed Admin display ก่อน activation ไม่ยก layer นี้เป็นหลักฐานว่า UI ทุกหน้าพร้อมแล้ว

## Approval Snapshot Compatibility

Snapshot ปัจจุบันของ `staffDocuments.snapshot()` เก็บ Student/request projection และ approval.class/head แบบ `{teacher_id,name,approved_at}` โดยเลือก Teacher/Head approve ที่ตรง from/to; class advisor/project advisor IDs อยู่ใน Student snapshot เป็น relationship. Head snapshot ไม่ใช่ผู้ลงนามหนังสือ เพราะ renderer ใช้ `metadata.signatory_name/signatory_position` แยก

เพิ่ม [coopApprovalSnapshot.compat.js](../../backend/src/services/coopApprovalSnapshot.compat.js) สำหรับ **อ่านโดยไม่ mutate** legacy snapshot และ proposed v2. Legacy ที่ไม่มี version marker ถือเป็นรูปแบบเดิม ไม่ rewrite/backfill saved snapshot. Unknown version/invalid evidence คืน unsupported/unresolved ไม่ fallback ให้กลายเป็น approval ที่ผ่าน

`prepareApprovalSnapshotV2()` เป็น pure builder ที่ยัง **ไม่ถูกเรียกจาก mutate/render/generate**. เสนอ `approval_schema_version=2`, review/stage/from/to/decision/time/actual_actor และ responsibility แยก; ต้องมีผล approve ที่ไม่กำกวมทั้งสองขั้น Actor references consistent ไม่มี conflicting stage decision/cancellation. D02 ยอมให้คนเดียวกันทั้งสองขั้น ไม่มี different-person check. Builder ไม่ใส่ชื่อ/ตัวตน Admin เป็น signatory และไม่สร้างสิทธิ์ออกเอกสาร

Staff document detail เพิ่ม `document_approval_compatibility` เป็น read metadata ต่อฉบับ แยก evidence/subject/responsibility/recording Staff/signatory โดยคง documents/revisions/snapshot/metadata เดิม. `missing()`/`requireComplete()` และ placement eligibility ยังใช้เงื่อนไขเดิมทุกข้อ **ไม่ยอมรับ Admin snapshot v2 เพื่อสร้างเอกสารใน release นี้**. Snapshot reader พร้อมแปลโครงสร้างไม่ได้หมายถึง policy อนุมัติให้ใช้ evidence นั้นแล้ว

## Document Signatory and PDF Compatibility

Source ที่อ่าน: `coopDocumentTemplate.js`, `staffDocuments.service.js`, `staffDocuments.routes.js` และ `frontend/src/pages/staffDocuments.js`. มีหนังสือ cooperation/placement แบบ Development template `dev-letter-v1`; backend generate/render/store/checksum และ preview/download เป็น **HTML**. Frontend มี print action จาก preview; ไม่พบ PDF renderer ในเส้นทางหนังสือชุดนี้ จึงไม่กล่าวอ้างว่าเป็น official PDF generation หรือแปลงไฟล์ไปเป็นรูปแบบใหม่ในงานนี้

`signatory_name`/`signatory_position` เป็นข้อความ metadata ที่ Staff แก้ผ่าน allowlist เดิม ไม่มี Signatory FK/registry/authority verification ใน reviewed document path. Compatibility projection ระบุแหล่ง `saved_document_metadata` และ `NOT_VERIFIED_BY_CURRENT_SCHEMA`; ไม่ทำให้ข้อความที่มีอยู่หาย และไม่ตัดสินว่าบุคคลนั้นได้รับ/ไม่ได้รับอำนาจตามกฎหมายจากชื่อที่บันทึกไว้

ผู้กด create/edit/generate ปัจจุบันบันทึก Staff FK ใน creator/updater และ revision; approval reviewers เป็นอีกชุด; Student คือ Subject; academic responsibility เป็นอีกความสัมพันธ์. Super Admin อาจจัดการเอกสารตามสิทธิ์ที่อนุมัติในอนาคต แต่ไม่เป็น signer อัตโนมัติ การเพิ่ม Admin document recorder ยังต้องขยาย Staff-only FK ในโมดูลหนังสือแยกจาก Approval

แนวทางอนาคต: ยืนยัน authoritative signatory source/การมอบหมายก่อน สร้าง snapshot/template version ใหม่สำหรับ Admin evidence แล้วติดตั้ง policy validation ที่ตรวจ actor/stage/signatory แยกกัน ใช้เฉพาะเอกสารใหม่หรือ revision ใหม่ตามนโยบายที่อนุมัติ. ไม่ rewrite snapshot/rendered HTML/content checksum หรือชื่อผู้ลงนามของฉบับเดิม; placement ต้องคง accepted response + generated cooperation revision reference ที่ถูกต้อง ไม่อนุมาน acceptance จาก Admin role

## Typed FK and Model Compatibility

Existing Review actor columns คือ teacher_id/student_id/department_staff_id มี FK/association เดิม ส่วน proposed nullable `super_admin_id`, review_stage, operation_id และ command_sha256 อยู่ใน detached contract เท่านั้น. เพิ่ม **association descriptor** `superAdminActor` ใน contract โดยไม่มี `belongsTo()` registration หรือ Active Model field change จึงไม่ทำ default SELECT/join ที่พึ่ง column ใหม่

Actor/transition/reason CHECK proposals รักษา legacy branches และแยก Admin exactly-one actual reference; D02 ไม่มี constraint บังคับคนละคน. Foreign key Admin ใช้ RESTRICT เพื่อรักษาประวัติ. Operation unique index และ proposed immutable Review guards ยังไม่ติดตั้ง; Central Audit actor FK/append-only guard เดิมไม่เปลี่ยน. Source transition/reason CHECK เดิมมี NOT VALID แต่ยังไม่ได้ตรวจ validation state/legacy rows ของฐานจริง ห้ามอ้างว่าข้อมูลเก่าผ่านทั้งหมด

Reader compatibility ไม่ตรวจแทน FK integrity และไม่ใช่ schema readiness verifier. ก่อนเปิด writes ต้องมี exact deployed metadata verification, Model+association+integrity alignment, operation audit filtering, history/receipt semantics, scope และ snapshot/document authorization ที่พร้อมจริง ไม่ใช่ตรวจเฉพาะ column exists

## Migration Sequence and Rollback

**Prepared / Not Applied:** detached attribute/FK/CHECK/index/association/guard contract และ sequence ต่อไปนี้. **Executable migration/installer: NOT GENERATED.** ผู้ใช้ห้าม query/apply ฐานจริง จึงไม่มีหลักฐาน target Schema/legacy data ที่เพียงพอสำหรับสรุป executable deployment; รายละเอียด scope/signatory ยังไม่ finalized. ไม่เรียก migration ledger/Umzug/init/reset/alter sync จากประวัติ

1. ยืนยัน Operation Matrix/scope/signatory และ D08 target/recoverability/window/ผู้อนุญาต checks ก่อน freeze deployment contract
2. ในงานที่ได้รับอนุญาตภายหลัง ตรวจ target PostgreSQL 16/DB/server และ exact column/FK/CHECK/Trigger/index definitions, legacy null/mixed actors/state/history/snapshots/dependencies โดยไม่พิมพ์ credentials/PII; unknown drift ต้องหยุดเฉพาะส่วน ไม่แก้ข้อมูลให้ผ่านเอง
3. จัด backup/recovery/restore rehearsal ตามการอนุมัติแยก แล้ว deploy readers ที่รองรับทั้งสองรูปแบบก่อน writes; readers รอบนี้ไม่ขึ้นกับ Admin columns ที่จะเพิ่ม
4. Expand-first เพิ่ม nullable Admin metadata/FK/index และ REVIEW guards ตาม contract ที่ตรวจแล้วใน maintenance transaction; ไม่ backfill immutable rows. เปลี่ยน CHECK แบบรักษา legacy และ enforce Admin branches พร้อม policy/integrity definitions ที่สอดคล้องกัน รักษา validation-state evidence และเตรียม validation phase ที่อนุมัติ
5. ลงทะเบียน Active Model fields/association/integrity เฉพาะ release ที่ฐานรองรับ; เพิ่ม compatible Audit/DTO/readers และ snapshot/template/version handling โดยไม่เปิด writer หรือเปลี่ยนผู้ลงนามอัตโนมัติ
6. ตรวจ data preservation: legacy row/actor references/snapshot/rendered HTML/checksum/assignments ไม่ถูกแก้, Admin FK restrictions และ receipt/history retention คงอยู่; ทบทวน deletion และ manual cleanup inventory ที่จะปฏิเสธ Schema ใหม่ ห้ามรัน cleanup เพื่อให้ผ่าน
7. เมื่อผู้ใช้อนุญาต checks ในงานนั้นและยืนยันผลที่จำเป็นแล้ว จึง implement exact runtime activation verifier และ mount writer/Confirmation UI ภายใต้ per-operation permissions. รอบนี้ทุก gate ยังปิด

ถ้า upgrade ยังไม่ commit ให้ rollback transaction. หลัง commit แต่ไม่มี new typed data อาจ reverse exact expansion ได้เฉพาะเมื่ออนุมัติและตรวจ dependencies/legacy contract ครบ. หลังมี Admin history/operation receipts แล้วให้ปิด writerและใช้ compatible release รักษา columns/FKs/history/permission keys ไม่ drop หรือแปลง Actor เป็น Teacher/Staff เพื่อกลับโปรแกรมเก่า ไม่ restore ทั้งฐานเป็นทาง undo โดยพลการเพราะอาจเสียธุรกรรมหลัง backup

## Remaining Blockers and Activation Gate

`POLICY_STATUS` ใน Source ระบุ principle APPROVED / operations+scope PENDING_OWNER_CONFIRMATION / activation CLOSED. `assertPolicyApproved()`, `authorizeScope()` และ `assertSchemaActivated()` ยังคงปฏิเสธ ไม่มี Route mount/feature flag/env bypass หรือ grant ใหม่. Compatibility readers ไม่ได้เปิดทางให้เขียน

ก่อนเปิดต้องครบ: D01 matrix/details approved; migration ได้รับอนุมัติและ Apply ในอนาคต; actual typed FK/Model/audit/transaction dependencies พร้อม; snapshot/document/signatory compatibility ได้ข้อยุติ; ผู้ใช้อนุญาตและยืนยันผลตรวจที่จำเป็นแล้ว. ยังเหลือ real scope policy, exact live schema verifier, active registration, document-generation evidence acceptance และ UI/Audit typed display verification

## Untested Items and Git Status

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่รัน SQL/query/migration/tests/build/lint/syntax/browser/health/Docker. PostgreSQL whole-row projection/Sequelize aliases/legacy and future-column layouts, normalization/mixed references, snapshots/HTML/checksum/print, permission/scope/revocation, transactions/idempotency/atomic audit และ upgrade/rollback ยังไม่ได้รันตรวจในรอบนี้ ไม่รับรองพร้อมใช้งานจริง

Checklist เพิ่ม SA66–SA71 เป็น **PENDING USER RESULTS** สำหรับ legacy reader, optional columns, mixed actors/Head Teacher identity, immutable snapshots, signatory separation และ closed activation. ไม่ถือเป็นสิทธิ์ให้ Codex รันหรือสร้างข้อมูลทดสอบ

ก่อนงาน **14 Modified / 18 Untracked / 0 Deleted**, HEAD `6e070c1`; หลังงาน **14 Modified / 21 Untracked / 0 Deleted**. เพิ่ม 3 ไฟล์: review compatibility, snapshot compatibility และรายงานนี้; แก้ 9 baseline files: roleWorkflow/staffDocuments/approvalHistory/policy/schema contract, Actor Proposal, Approval Preparation, Checklist และ Handoff. เก็บทั้ง 32 baseline paths ไม่มี reset/clean/restore/stash/commit/push และไม่แตะ Cleanup/Secrets/Database/Frontend

**Recommended Next Task:** Project Owner ยืนยันรายละเอียด Matrix/scope/signatory แล้วเตรียม deployment/verification contract ในงานแยกตาม D08 ก่อนเปิด Admin Approval Write. ทำเฉพาะ Approval ต่อ ไม่เริ่มโมดูลอื่นเอง

## Source References

- Approval: `backend/src/services/roleWorkflow.service.js`, `coopRequestApproval.rules.js`, `superAdminApproval.policy.js`, `superAdminApproval.service.js`, `backend/src/models/coopRequestReview.model.js`, `backend/src/routes/roleWorkflow.routes.js`
- Identity/Audit: `backend/src/middlewares/auth.middleware.js`, `teacherAdminGrant.service.js`, `superAdmin.policy.js`, `superAdmin.service.js`, `backend/src/models/adminAuditLog.model.js`, `backend/src/db/superAdminIntegrity.js`
- Documents: `staffDocuments.service.js`, `companyResponseRules.js`, `coopDocumentTemplate.js`, `backend/src/routes/staffDocuments.routes.js`, document/revision/response Models และ `frontend/src/pages/staffDocuments.js`
- Other Operations: `supervision.service.js`, `supervisionResult.service.js`, `coopProjectAdvisor.service.js`, `superAdminManagement.service.js`, `companyEvaluation.service.js`, `coopTopicExam.policy.js`/service/routes/Models
- Schema: `backend/src/models/schemaIntegrity.js`, `backend/src/db/postgresIntegrity.js`, `initialize.js`, `prepared/superAdminApproval.contract.js`; [Actor Proposal](SUPER_ADMIN_ACTOR_SCHEMA_PROPOSAL_2026-11-22.md), [Approval Preparation](SUPER_ADMIN_APPROVAL_PREPARATION_2026-11-22.md), [Handoff](../../HANDOFF_fitm-intern.md)
