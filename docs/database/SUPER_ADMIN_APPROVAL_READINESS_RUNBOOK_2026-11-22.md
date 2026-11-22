# Super Admin Approval — Exact Preflight, Preservation and Recovery

## Approved Policies and Source Integration — 22 November 2026

คำสั่ง Project Owner ฉบับ **Super Admin Approved Policies Implementation & Database Readiness** อนุมัตินโยบายต่อไปนี้แล้ว. ส่วนนี้แทนข้อความ Pending/Proposed สำหรับนโยบายชุดนี้ใน records ด้านล่างเฉพาะที่อนุมัติ; ไม่แทน authorization ให้ execute/test/deploy/activate. **ADMIN WRITE DISABLED / DATABASE NOT MODIFIED / UNTESTED**

| Policy | APPROVED POLICY | IMPLEMENTED SOURCE / Current Boundary |
| --- | --- | --- |
| D01 | 5 Operations เดิม, explicit permissions, เฉพาะภาควิชาที่ระบบรับผิดชอบ, Actual Actor ไม่ impersonate | Resolver/live principal/permission check/request relationship/scope comparator/audit context พร้อมใน Source; authoritative department storage ยังไม่มีจึง fail closed |
| D02 | Admin บัญชีเดียวสองขั้นได้ตามลำดับ แยก Command/Transaction/History/Audit; ไม่มีเหตุผล override เพราะคนเดียวกัน | Reuse Writer/state rules/validator/locks/replay; เพิ่ม authorization provenance ใน transaction เดิม; ไม่เปิด writer |
| History | Append-only; correction/cancellation of prior outcomes ต้องเป็น authorized compensating/new event | Prepared UPDATE/DELETE/TRUNCATE guards เดิม; contract ระบุ append-only. ไม่ Apply; ไม่เพิ่ม correction/force-status operation ให้ 5 keys เดิม |
| Signatory | Delegated signing ต้องมี official verifiable delegation; Admin ไม่ได้เป็น signer อัตโนมัติ | New structural/evidence/audit DTO contract + closed signing guard; authority storage/official verification ยังขาด |
| D08 | เตรียม 6 Stages แยก Backup/Preflight/Migration/Verification/Activation/Recovery | Entry/exit/stop conditions ด้านล่าง; **Planning Approved ≠ Execution Approved** |

### Implemented D01 Integration

`superAdminApproval.policy.js` เปลี่ยนจาก Pending ทั้งหมดเป็น policy APPROVED และ map 5 keys เดิมเท่านั้น. `resolvePermission()`/`requireOperationPermission()` ไม่ fallback ไป accounts.write/Workspace/Teacher role; resolve Native/Teacher membership ใหม่จากฐานตาม guardเดิม, status/version/revocation/password-bound membership. Invalid session เป็น401, unsupported/missing grantเป็น403; ยังไม่มีการลงทะเบียน keys ใน active allowlist/DB permission CHECK หรือให้ grant ใคร

| Operation | Approved Key | Request Conditions | Scope / Actor / Audit | Runtime Status |
| --- | --- | --- | --- | --- |
| Approve Stage1 | coop-requests.advisor-approve | advisor_review→department_head_review, expected state/time/history ตรง | Managed+granted department ต้องตรง Student→class advisor→Teacher.department; actual SuperAdmin FK; Review+Central Audit | DISABLED |
| Reject Stage1 | coop-requests.advisor-reject | advisor_review→rejected; reason ตามเดิม | เงื่อนไข scope/actual actor/atomic audit เช่นเดียวกัน | DISABLED |
| Approve Stage2 | coop-requests.head-approve | department_head_review→approved หลังขั้น1 commit; same Admin ได้ | Scope เช่นเดียวกัน ไม่สวม Head identity; separate Review+Audit | DISABLED |
| Reject Stage2 | coop-requests.head-reject | department_head_review→rejected; ขั้น1ครบ/reasonตามเดิม | Scope/actual actor/atomic audit ตามคำสั่งแยก | DISABLED |
| Read History | coop-requests.history.read | authenticated live principal + explicit permission + request scope | คืน actual actors; GET ไม่สร้าง approval-success Audit | New service/controller PREPARED, unmounted, scope guard closed |

เพิ่ม `superAdminApproval.scope.js`: ตรวจ request/student/advisor UUID relationships และ exact Teacher.department จาก Backend ไม่อนุมาน major/email/Frontend department. Context contract ต้องเป็น managed registry+Admin grant ของ principal เดียวกัน มี active/version และ exact department match; missing/malformed relationship ปฏิเสธ ไม่ fallback global. Teacher membership/department ของผู้ใช้เองไม่ใช่ scope grant. Advisor relationship ใช้ระบุภาควิชาตาม Head scope เดิม ไม่เปลี่ยน academic ownership/role/status ของ Actor

**Scope storage ยังไม่ implement:** Student ไม่มี department column, Native Admin ไม่มี scope field, Teacher grant ไม่กำหนด system-managed department และ system_settings เดิมจำกัด admin.page_size. `loadDepartmentScope()` ปิดด้วย ADMIN_APPROVAL_SCOPE_NOT_INSTALLED; ไม่มี callback/env/claims switch ให้แทนแหล่งอำนาจ. Pure comparator ไม่ใช่ authority source และไม่ถูกเรียกด้วย client-supplied scope ใน runtime path

เพิ่ม `superAdminApproval.activation.js` hard-closed ก่อน Writer เข้า Transaction/DB และยังคง schema gate ปิดอีกชั้น. History service ใช้ read-only snapshot/compat reader เดิมโดยไม่มี new-column query; หากไม่มี scope store จะปฏิเสธก่อน DB. Controller ทั้ง write/history ยังไม่ mount. Workspace notice เปลี่ยนเป็น policy approved แต่ actions unavailable ตามเดิม ไม่มี Frontend redesign

**Compatibility boundary:** Cross-role Workspace read routes เดิมยังใช้ combined accounts.read+overview.read ตามงานเดิม ไม่อ้างว่าผ่าน D01 department scope ใหม่แล้ว. ก่อนเปิด Approval release ต้อง integrate scope กับ approval/history callers ที่เกี่ยวข้องและตรวจ cross-department denial จริง; ห้ามอาศัย legacy broad read หรือ Workspace switcher เพื่อ bypass new operation grants. รอบนี้ไม่ขยาย reads หรือเปิด new history endpoint และยังไม่รับรอง department isolation ของ legacy routes

Writer เก็บ authorization.permission/policy_version และ scope registry/grant IDs+versions/department ใน Central Audit เดียวกับ status update/typed Review. ไม่เก็บ principal object/password/JWT. Preservation audit query เตรียมตรวจ permission ให้ตรง stage/decision และ scope provenance ตรง responsibility; ไม่สร้าง Audit ย้อนหลังเพื่อให้ผ่าน. D02/replay/uncertain-commit semantics เดิมคงอยู่; success หลัง managed transaction เสร็จจริงเท่านั้น

### Department Scope Storage Proposal — NOT APPLIED

Technical proposal สำหรับ storage ที่ขาด **ไม่ใช่ชื่อ Table/Column ที่มีอยู่จริง** และยังไม่ใส่ DDL เข้า Typed FK expansion:

| Entity ที่จำเป็น | Proposed fields / integrity | Integration Boundary |
| --- | --- | --- |
| Managed department registry | UUID id, canonical department varchar(255) UNIQUE, active, positive version | ค่า canonical ต้องได้รับการรับรองและตรง Teacher.department เดิมอย่างชัดเจน; ไม่ hardcode label/normalizeข้อมูลจริงเอง |
| Explicit Admin department grant | UUID id, super_admin_id FK→super_admins RESTRICT, registry_id FK→registry RESTRICT, active/version, UNIQUE principal+registry | Native/Teacher membership ใช้ principal/grant ID เดียวกับ Admin Audit; ไม่ auto-enroll จาก email/role/Teacher.department |
| Scope governance audit | ผู้ให้/ถอนสิทธิ์จริง, previous/new scope/version, เวลา/เหตุผลตาม operation, immutable history | Grant/revoke ต้องผ่าน live governance guards/current-password/atomic audit และ common Admin lock; registry/grants ต้อง recheck+lock ก่อน approval mutation |

Storage names, canonical department records, exact constraints/Model registration/CRUD/revocation และ preflight ต้องเตรียม/ตรวจในงาน schema scope ที่ได้รับอนุญาตต่อไป. นโยบาย department-only อนุมัติแล้ว; สิ่งที่ขาดเป็น technical authority source/deployment ไม่ใช่เหตุให้ขออนุมัติ D01 ซ้ำ

### Signatory Authorization Contract and Minimal Migration Proposal

เพิ่ม `documentSignatory.contract.js` โดยไม่เชื่อม Staff generate/render/mutate/read. `prepareDelegationUsage()` ตรวจโครงสร้าง signer=delegatee, delegator/official authority record/evidence record+checksum, active/version, effective interval [from,until) ด้วย Date หรือ canonical UTC timestamp จาก Backend, exact department/document types cooperation/placement, document/request/Student IDs+revision และ separate actual actor/responsible Teacher/Staff. คืน **STRUCTURALLY_CONSISTENT_NOT_AUTHORIZED**, signing_available=false พร้อม candidate audit context เท่านั้น ไม่สร้างหลักฐานปลอม/ไม่รับรองความแท้จาก JSON. `authorizeDelegatedSigning()` ปิด503 SIGNATORY_AUTHORITY_NOT_INSTALLED เสมอจนมี verified Backend authority source

Proposed storage ที่จำเป็น (ยังไม่ตั้งชื่อ physical tables/DDL โดยเดา existing schema):

- Authority subject identity ที่ผูกตัวตนบุคคลอย่างตรวจสอบได้ แยกจาก application actor; issuer/delegator authority record ต้องตรวจว่ามีอำนาจมอบหมายจริง ไม่ถือว่า Admin account เป็นผู้มอบได้เสมอ
- Official evidence record: private immutable document reference/checksum/provenance/verification status; ไม่เก็บ binary/evidence/ข้อมูลจริงใน repo และไม่สร้างตัวอย่างที่อ้างว่าเป็นการมอบอำนาจจริง
- Versioned delegation: typed references ถึง delegator/delegatee/evidence/authority, canonical department, allowed document types, status/revocation/effective timestamps พร้อม CHECK start<end/valid version และ FK RESTRICT. Domain-specific identity/source/retention mapping ยังต้องให้ผู้รับผิดชอบข้อมูลยืนยันก่อน executable DDL
- Append-only delegation usage: ผูก document revision เดิมผ่าน `(coop_document_id, version)` ที่ source มี unique reference อยู่แล้ว, actual actor typed FK, responsible entities, authorized signer/delegation/evidence version, scope/time และ operation audit ใน transaction เดียวกัน. เมื่อ Actor เป็น Staff ห้ามใส่ Staff UUID ใน AdminAuditLog.actor_id; ใช้ typed business usage journal ส่วน Central Admin Audit ใช้ actual Admin FK เท่านั้น

ไม่มี active Delegation Models/registry ที่ตรวจได้ใน source; จึง **ไม่เตรียม executable delegation migration โดยเดา FK targets**. การเพิ่ม storage นี้เป็น proposal เฉพาะ prerequisite ที่ขาด ไม่เปลี่ยน Actor architecture ของ Approval. Historical signer/snapshot/HTML/checksum/Staff creator/updater/revision FKs คงเดิม. Legacy metadataอ่านได้; block เฉพาะ future delegated-signing path ที่ยืนยันอำนาจไม่ได้. หนังสือ reviewed path ยังเป็น dev-letter-v1 HTML/print ไม่เพิ่ม PDF/signature engine และไม่เปิด Document Write

### Approved History Enforcement Boundary

`superAdminApproval.contract.js.historyPolicy` ระบุ APPEND_ONLY; prepared immutable guards ใช้ตามเดิมและยังไม่ Apply. Source normal Teacher/Head/Staff workflow สร้าง Review ใหม่ ไม่พบ Review.update()/destroy() ใน source ที่อ่าน; DELETE cleanup/maintenance จะถูกปฏิเสธหลังติดตั้ง guards และไม่อยู่ normal approval flow. ไม่รัน cleanup ซ้ำ/ไม่เพิ่ม bypass

การชดเชยผลเดิมต้องเป็น new event + link ไป prior Review + current authorization/scope + from/new state/time/actual actor/reason/audit โดยไม่แก้แถวเก่า. 5 operations ที่อนุมัติรอบนี้ยังไม่มี correction/reopen/force-status operation; ต้องกำหนด eligible business transitions/event schema ในงาน correction โดยเฉพาะ ไม่ขยาย CHECK ให้รับ arbitrary terminal-state rewrite ภายใต้คำว่า append-only

### D08 Approved Six-stage Runbook — Future Only

| Stage | Entry Conditions | Prepared Actions / Exit Conditions | Stop Conditions |
| --- | --- | --- | --- |
| 1 Backup | Operator/target/window/backup execution ได้รับอนุญาตแยก; ระบุ RPO/RTO/retention/storage owner | Private access-controlled storage นอก repo, backup integrity/manifests, restore procedure และ isolated restore rehearsal; exit เมื่อผู้รับผิดชอบยืนยัน restorable backup/retention ตามแผน | Target/สิทธิ์/storage/retentionไม่ชัด, backupเสีย/restoreไม่ยืนยัน; ห้ามทดลองrestoreทับฐานจริง |
| 2 Preflight | Frozen source+working-tree snapshot และ read-only verification ได้รับอนุญาต; backupพร้อม | ใช้ prepared SQL/query plans เก็บ exact catalog/data baseline, NOT VALID/FKs/history/Audit/dependencies/owner+ACL; ประเมิน lock/capacity; exit เมื่อหลักฐานครบและ exact ambiguities ปิดแล้ว | FAIL/NOT VERIFIED/drift/invalid legacy/missing evidence; ไม่แก้ data/constraintsให้ผ่าน |
| 3 Migration | Specific DDL/target/window ได้รับอนุมัติแยก; compatible readersพร้อม; pause writersและ frozen baseline | Existing expand-first draft: maintenance+Admin locks→locked preflight→nullable fields/FK→validated replacement CHECKs→index→history guards→owning-transaction precommit verification→commit; ไม่ backfill/rewrite historical rows | Lock timeout/unknown dependency/validation/preservation failure → rollback owning transaction; ไม่ partial commit/disable guards |
| 4 Verification | Approved schema expansion completed; verification authorizationพร้อม; writersยังควบคุมตามwindow | Preservation/reference/history/Audit/ORM/readers/legacy Teacher-Head-Staff flow/snapshot-document checks; recordsก่อน–หลังครบ; exit เมื่อผู้ใช้ยืนยันผลที่จำเป็นจริง | Counts/digests/actor/checksum/ownershipต่าง, typed Auditไม่ตรง, active Model/integrity drift หรือ document authorityไม่พร้อมสำหรับ operationที่จะเปิด |
| 5 Activation | D01 source+trusted department storage/live grants, typed schema/ORM/snapshot/signatory enforcement, history+Audit atomicity verified; Owner อนุญาต TestsและActivate | Align active permission allowlist+DB CHECKและ explicit minimum grants; reviewed route registration/runtime gate/Shared Confirmation UI; safe monitoring/error/replay/commit uncertainty; exit เมื่อ Manual Acceptance/activation evidenceได้รับการยืนยัน | เงื่อนไขใดขาด, unsafe default flag/client bypass, unverified scope/signer, ไม่มี Owner activation; approval policy อย่างเดียวไม่เปิด gate |
| 6 Recovery | Incident/rollback decision ได้รับอนุญาต; ปิด writes/ควบคุม grantsก่อน; เก็บ evidence/Audit | ก่อน commit rollback; หลัง commitไม่มี typed history/receipts/dependencyใหม่จึงพิจารณา guarded down; หลังมี typed historyใช้ compatible app rollback/target-specific forward repair หรือ authorized backup/PITR+reconcile post-backup writes; exit เมื่อ integrityและ recovery objectivesยืนยัน | ห้าม destructive down/convert Admin→Teacher/ลบAudit, unknown recoverygap หรือ restoreที่สูญธุรกรรมโดยไม่ได้รับอนุญาต; ห้ามอ้าง rollbackได้ทุกกรณี |

รายละเอียด11ขั้นและ read-only capture contract ที่เตรียมก่อนหน้านี้ด้านล่างยังเป็น technical reference สำหรับ6Stagesนี้; statusนโยบายที่เคย Pending ถูกแทนเฉพาะตามตาราง APPROVED ล่าสุด

### Verification and Activation Status

**PREFLIGHT PREPARED — NOT EXECUTED:** เพิ่ม static `backend/scripts/prepared/superAdminApprovalPreflight.sql` เป็น SELECT-only evidence companion ไม่มี transaction commit/rollback/DDL/DML/locks; ผู้ใช้ต้องได้รับอนุญาตและยืนยัน read-only snapshot/targetก่อนใช้ในอนาคต. Source-generated full query plans/pure assessors เดิม reuse; policyApproved field อ้าง source APPROVED แล้ว แต่ grantsActivated=false/activation CLOSED เสมอ. ไม่ถือว่า companion SQL แทน full CHECK scans/preservation

**VERIFIER PREPARED — NOT EXECUTED:** Reuse all-table counts/keyed hashes/orphan/history/Audit/snapshot/checksum/ownership verification; เพิ่ม audit permission/scope provenance contract. Baselineต้องเป็น actual before capture ไม่ hardcode cleanup counts. ไม่มี SQL/builder/assessor invocation หรือผล runtime PASS รอบนี้

**Remaining technical blockers:** Managed registry/Admin scope storage+governance CRUD, migration/Models/Integrity alignment, active permission allowlist+CHECK release, legacy approval read-caller scope integration, exact target/schema/canonical/dependency evidence, precommit capture/orchestration, official authority/evidence backend, Snapshot-v2 generation integration, runtime activation verifier, tests/Manual Acceptance และ Owner execution/activation authorization. **APPROVED POLICY ≠ Production Ready**

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** Git baselineจริง14 Modified/25 Untracked (ต่างจาก22ในคำสั่งแนบ) →14 Modified/29 Untracked, 0 Deleted. เพิ่ม4ไฟล์ (activation/scope/signatory contracts+SQL companion); แก้ baseline14ไฟล์ (8Source+6Docs). ไม่มี dependency install/update/SQL/Tests/Build/Lint/Syntax/Browser/Health/Docker/Commit/Push. Recommended next implementation: ทำ authoritative department storage/Model+governance contract และ scope integration ใน releaseที่ Owner อนุมัติ จากนั้นเก็บ target-specific evidence ตามD08ก่อน migration/activation; ไม่เริ่มเอง

## Earlier Readiness Record — Policy Status Superseded Above

22 พฤศจิกายน 2026 (Asia/Bangkok). **PREPARED / NOT EXECUTED. Actual database preflight: NOT VERIFIED. Admin Write: CLOSED.** ต่อจาก [D01 Matrix/Compatibility](SUPER_ADMIN_D01_COMPATIBILITY_2026-11-22.md) และ Migration Draft เดิม. เอกสารนี้เป็นคู่มือใช้ Source ที่เตรียมจริงในงานอนาคต ไม่ใช่การอนุญาตรัน SQL/Deploy/checks รอบนี้

## Sources and Interfaces

| Source | สิ่งที่เตรียม | สิ่งที่ยังไม่ดำเนินการ |
| --- | --- | --- |
| `backend/src/db/prepared/superAdminApproval.preflight.js` | `buildPreflightPlan(models, { phase: 'legacy' หรือ 'expanded' })` สร้าง SELECT catalog/data-scan queries และ source expectations; `assessPreflight(plan, evidence, target)` ประเมินหลักฐาน | ไม่เรียก builders/assessor/SQL; ไม่เปิด connection; ไม่มี executor/CLI/activation |
| `backend/src/db/prepared/superAdminApproval.preservation.js` | `buildPreservationPlan(models, { maxRowsPerTable })` สร้าง counts/keyed fingerprints/orphan/history/audit/checksum queries; `assessPreservation(plan, before, after, { maintenanceEvidence })` เทียบข้อมูล | ไม่เก็บ/export row copies; ไม่รัน capture/compare; ไม่มี filesystem writer |
| `backend/src/db/prepared/superAdminApproval.migration.js` | Draft expansion/guarded down; อ้าง readiness sources ใหม่ | ไม่ใช่ runner; deploymentReady=false; ไม่รัน DDL/locks/backup |

`models` ต้องมาจาก **frozen reviewed source registration ครบ associations/registerSchemaIntegrity** ใน operator tooling ที่ได้รับอนุญาตแยก; libraries ไม่ import `models/index`, `config/database`, `initialize` หรือ app. ใช้ source snapshot ของ legacy models ก่อนเพิ่ม active fields; expanded plan เพิ่ม fields/FK/CHECK/index/guard จาก detached contract ให้เอง. ไม่ใช้ model object ที่ขาด associations หรือมาจาก upgrade release ปนกับ baseline. เก็บ source revision **พร้อม working-tree source snapshot/digests** เพราะ Git HEAD เพียงอย่างเดียวไม่ครอบคลุม uncommitted source

**ผลที่ assessors คืนในอนาคต:** PASS = รายการในขอบเขตมีหลักฐานตรงตาม contract; FAIL = พบ mismatch/integrity/preservation violation; NOT VERIFIED = ขาดหลักฐาน, SQL error/permission ไม่พอ, เกิน capacity, history กำกวม หรือ expression/default/predicate ยังเทียบ exact ไม่ได้. Overall ให้ FAIL มาก่อน NOT VERIFIED มาก่อน PASS. ทุกผลยังมี `activation: CLOSED`; PASS ของ data/schema ไม่อนุมัติ policy/การลงนาม/เปิด route. รอบนี้ **ไม่มีผล PASS/FAIL ที่เกิดจากการรัน** และทุก runtime item ยัง NOT VERIFIED

## Read-only Evidence Collection Contract

1. ในงานอนาคตต้องได้รับอนุญาตตรวจ target/checks โดยเฉพาะก่อน ใช้ connection ของ operator ที่มี SELECT และ catalog access อยู่แล้ว. ไม่ยกระดับ/grant/เปลี่ยน RLS เพื่อให้ตรวจผ่าน; `pg_control_system()` อาจต้อง privilege เพิ่ม หากอ่านไม่ได้ให้ NOT VERIFIED และส่งให้ผู้รับผิดชอบ ไม่ปลอม system identifier
2. `plan.queries` คือ object ชื่อ query → SQL; `plan.scans` ของ Preflight เป็น array `{ key, sql }`. Consumer ภายนอกต้องเก็บ **array ของ result rows** ใต้ key เดิม เช่น `evidence.identity`, `evidence['check:table:constraint']`. Query ที่ error/timeout/permission denied ให้เว้น key และบันทึก error code อย่างปลอดภัย; ห้ามใส่ `[]`/ศูนย์เพื่อแทนการตรวจสำเร็จ. ไม่มี code สำหรับต่อฐานหรือ execute ใน libraries รอบนี้
3. ใช้ REPEATABLE READ / READ ONLY หนึ่ง snapshot ต่อ evidence capture; ไม่ใช้ FOR UPDATE/LOCK/advisory lock/temporary table/sequence/set_config/DDL/DML ใน query bundles. กำหนด session search path ที่เชื่อถือได้ตามขั้นตอน operator ที่อนุมัติแยก; identity ต้องเห็น effective path `[pg_catalog, public]`. เก็บ identity, system identifier, database OID, endpoint และ snapshot marker จาก transaction เดียวกับผลที่เหลือ. ไม่รวมผลคนละ session/เวลาให้ดูเหมือน snapshot เดียว
4. ตรวจ identity/catalog/relation safety ก่อน data scans. ปฏิเสธ unexpected target, nonordinary/RLS/partition/inheritance/rules/disabled triggers หรือ user-defined behavior ที่ไม่อยู่ source. ไม่เรียก `initialize`/db:init/sync/reset หรือ temporary DDL เพื่อ normalize expression. SQL ใน bundle อ้าง public relations ที่ quote จาก trusted Models และใช้ PostgreSQL catalog functions; ไม่มี SQL จาก HTTP/body/client
5. `target` สำหรับ Preflight ต้องระบุ operator-reviewed `systemIdentifier`, `databaseOid`, `serverAddress`, `serverPort`; socket endpoint อาจเป็น null ได้แต่ต้องระบุอย่างชัดเจน. การเทียบนี้ไม่พิสูจน์ Docker context/host ownership ต้องให้ operator ยืนยัน server จริงเอง
6. Dependencies/security queries คืน metadata สำหรับ review. เมื่อผู้รับผิดชอบอ่าน inventory แล้วจึง pin digest ด้วย exported pure `hash(rows)` เป็น `target.reviewedDependencyDigest` และ `target.reviewedSecurityDigest` ของ **phase/target ที่ตรวจจริง**; ห้าม self-approve โดย hash ผลแล้วใส่ทันทีโดยไม่ review. OIDs/ACL อาจเปลี่ยนหลัง expansion ต้อง review expanded inventory ใหม่ ไม่ใช้ legacy digest ทับ
7. Exact CHECK/default/index-predicate ใช้ text comparison ที่รักษา casts/grouping/quotes ไม่ยุบ semantic differences. PostgreSQL deparser อาจจัดรูปแบบต่างจาก source ทั้งที่เท่ากัน; library จะให้ NOT VERIFIED ไม่อ้างว่าเท่ากัน. ต้องมี reviewed target-specific canonical evidence/source update ก่อนถือว่าปิดประเด็น; ไม่ข้ามด้วย flag หรือ default PASS. ค่าประเภท/nullability/enums/keys/actions/index properties/trigger types/function bodies/flags ใช้ structured comparisons
8. Captures เป็น **private in-memory verification state**. Row queries คืนเพียง PK fingerprints และ row fingerprints ไม่คืนชื่อ/email/credentials/password hashes/tokens/row JSON; full-row JSON ใช้ภายใน PostgreSQL เพื่อ digest เท่านั้น. Assessors ไม่ echo fingerprints/IDs/SQL errors. ไม่ paste raw captures ลง Chat/Handoff/repo/CI logs; ไม่เพิ่ม file exporter หรือ backup ข้อมูลจริงใน repo

## Exact Preflight Coverage

| กลุ่ม | หลักฐาน/การตรวจ |
| --- | --- |
| Target | intern_system, PostgreSQL major16, cluster system identifier/database OID/endpoint, non-recovery primary, origin, READ ONLY evidence transaction, snapshot/format settings; ไม่อ้างว่า read-only checks พิสูจน์ write privileges |
| Tables/Columns | Scope จาก approval/requests/students/personnel/Admin/Audit/Google/company/documents/revisions/responses/academic dependencies; table inventory, type/enum/null/default/collation/generated/identity; public relation safety ข้ามตารางที่ data scans ต้องอาศัย |
| Keys/References | PK fields; FKs ทั้งขาออกและขาเข้าที่แตะ scope รวม composite FKs; exact columns/order/actions/schema/validation/nondeferrable/MATCH SIMPLE; orphan scans ตาม source ทั้งก่อน–หลัง |
| CHECKs | Exact inventory/definition/validation state จาก postgresIntegrity และ expanded branch จาก contract. Data scan ใช้ `expression IS FALSE` ตาม PostgreSQL CHECK semantics ที่ยอมรับ NULL; column NOT NULL ตรวจแยก |
| Indexes | Source registered indexes/unique attributes, field order/predicate, validity/readiness, btree/default sort/opclass/collation, include/expression/null-distinct flags; unknown indexes ไม่ถือว่าปลอดภัยอัตโนมัติ |
| Triggers/Functions | Origin/enabled และ exact noninternal trigger inventory, event/row bits, args/qual/column/constraint flags, function schema/name; exact body/language/signature/security/config/volatility/parallel/strict/leakproof/support และ owner/ACL review |
| Dependencies | pg_depend inventory ของ relations และ trigger functions, incoming FKs, CHECK functions, views/rules/extension/ownership dependencies; ตรวจ unknown objects ก่อน replacement/drop และต้อง review target-specific digest |
| History/Audit/Documents | Actor CHECK+FK scans; history ambiguity/approved request evidence; typed Review ↔ matching Central Audit/receipt; snapshot/document references; renderer checksum diagnostics; authority/official-template acceptance ยังเป็น policy ไม่ใช่ FK |

ไม่สมมติว่า source ตรง live DB; Legacy CHECK ที่ source ระบุ NOT VALID อาจมี validation state หรือข้อมูลต่างจริง. Known metadata mismatch เป็น FAIL หรือ expression ambiguity เป็น NOT VERIFIED ตามชนิดหลักฐาน ต้องหยุดเฉพาะขั้นที่เกี่ยวข้อง ไม่ repair ข้อมูล/constraint เอง

## Preservation Capture and Comparison

Preservation plan ครอบคลุม **ทุก registered application table** เพื่อไม่ตกหล่น Student-owned descendants/cleanup baseline, personnel credentials/status/roles, Admin membership, central settings/Audit, documents/revisions/responses และ row references. เป็นการจับ fingerprint เพื่อรักษาข้อมูล ไม่ใช่ Business Audit/Feature ใหม่. Inventory ต้องตรง Models และเป็น ordinary public tables ไม่มี RLS/rules/partitions/inheritance. Unknown/missing relations หรือ query ไม่ครบให้หยุด ไม่ละตารางที่ไม่มีสิทธิ์อ่านออกจากผล

- เก็บ counts จากฐานจริงแต่ละ capture ไม่ hardcode Student count=0/2 หรือเลข personnel เดิม. Cleanup ที่ผู้ใช้รายงานสำเร็จ 22 พฤศจิกายน 2026 เป็น continuity evidence เท่านั้น ไม่ใช่ expected live count ตลอดไป; ไม่รัน cleanup ซ้ำ. บัญชี/Students ใหม่ที่เกิดก่อน freeze จะเป็น baseline ชุดปัจจุบัน
- Fingerprint เป็น SHA-256 ของ ordered PK tuple และ full row JSON. หลัง expansion ละเฉพาะ **สี่คอลัมน์ใหม่ที่เป็น NULL ของ legacy Review**; typed rows/metadata ที่มีค่าไม่ถูกละ จึงตรวจพบการเขียนใหม่. ไม่ละ timestamp/credentials/ownership/snapshot/HTML/checksum/actor fields อื่น
- เปรียบเทียบ exact key→digest multiset และ count ทุกตาราง ตรวจ missing/extra/changed rows และ duplicate/malformed fingerprints. SQL มี `maxRowsPerTable+1` bound; cap เริ่มต้น 100000 เป็น resource limit ปรับได้ในช่วงที่ Source อนุญาต **ไม่ใช่ baseline count**. หาก count เกิน cap ให้ NOT VERIFIED ไม่ใช้ prefix digest เป็น PASS; ระบบใหญ่ต้องพัฒนา reviewed streaming verifier แยก
- ตรวจ orphan ตาม source FK ทั้งหมด; ตรวจ history ที่กำกวม/อนุมัติแล้วแต่ evidence ไม่ครบเป็น NOT VERIFIED เพื่อแยก historical anomaly ออกจาก DDL preservation. ห้ามสร้างประวัติย้อนหลังให้ผ่าน
- ตรวจ typed Admin Review มี Central Audit ที่ตรง Actor/request/review/operation/stage/decision/from/to/reason เพียงหนึ่งรายการ และไม่มี orphan receipt. ตรวจ checksum ของ HTML ตาม SHA-256 UTF-8 ของ Staff service ทั้ง current/revisions; compare whole row จึงยังตรวจพบกรณีแก้ทั้ง HTML และ checksum ให้สอดคล้องกัน
- ตรวจ snapshot เป็น JSON object, unsupported versions/v2 occurrences, subject IDs ที่บันทึกเทียบ request/Student. Whole-row fingerprint ปกป้อง authorized-signatory metadata/responsibility/actor evidence แม้ยังไม่อนุมัติ authority policy. ไม่เทียบ responsible Teacher ปัจจุบันเพื่อ rewrite ผู้รับผิดชอบใน snapshot เก่า
- Before/after ต้องเป็น target/format settings ชุดเดียวกัน รวม minor version/timezone/datestyle/extra_float_digits/encoding และมี **maintenanceEvidence** จากผู้รับผิดชอบที่ยืนยันหยุด writes ระหว่าง captures. Fingerprints ไม่พิสูจน์การหยุด writes; ถ้ามี concurrent DML ผลต่างต้องตรวจใหม่ ไม่ ignore

เครื่องมือนี้เตรียมอ่าน **committed before/after READ ONLY snapshots**; ไม่เห็น DDL ที่ยังไม่ commit ในอีก session. Source migration draft ยังต้องมี preservation capture/verification **ภายใน owning migration transaction ก่อน commit** โดย orchestration ที่ได้รับอนุญาตแยก. Reuse query/compare logic ได้ แต่ต้องกำหนด approved transaction-mode contract ให้ชัด ไม่ป้อน RW identity ปลอมเป็น READ ONLY เพื่อให้ assessor ผ่าน. Post-commit discrepancy ไม่สามารถอ้างว่าปิดด้วย transaction rollback ย้อนหลังได้

## D01 Owner Decision Matrix

**APPROVED:** หลักการ operation-based access ใช้ actual Actor โดยไม่ impersonate; D02 Admin บัญชีเดียวทำสองขั้นได้ตามลำดับ แยก Command/Transaction/Audit และไม่เพิ่มเหตุผล override เพราะคนเดียวกัน. รายละเอียดแถวต่อไปนี้ยังไม่อนุมัติเพิ่ม

| Operation | Existing Allowed Roles | Proposed Super Admin Grant | Business Scope | Actor Type | Audit Requirement | Signatory Dependency | Schema Dependency | Policy Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Approve Stage1 | Assigned Class Advisor Teacher | coop-requests.advisor-approve | เดิม students.advisor_teacher_id; Admin department/program/period/cross-scope PENDING | Teacher เดิม / proposed SuperAdmin principal | Review + coop-request.review ใน transaction เดียวสำหรับ Admin | ไม่ให้สิทธิ์ลงนาม; downstream evidence acceptance ยัง PENDING | Typed FK/actor+transition CHECK/index/guards/model alignment | Grant PROPOSED; scope PENDING |
| Reject Stage1 | Assigned Class Advisor Teacher | coop-requests.advisor-reject | เช่นเดียวกับขั้น1; reason เดิมต้องมี | Teacher / proposed SuperAdmin | Atomic Review+Audit แยกคำสั่ง | ไม่มีการเปลี่ยน signer | Typed FK/CHECK/reason/history | Grant PROPOSED; scope PENDING |
| Approve Stage2 | Head Teacher + department guard | coop-requests.head-approve | เดิม Head scope ผ่าน class-advisor department; Admin scope PENDING; ต้องมีขั้น1 commit | Teacher ภายใต้ Head authority / proposed SuperAdmin | Audit คนละรายการ/transaction กับขั้น1 แม้บัญชีเดียว | Approved request ต้องมี document-compatible evidence; ไม่เป็น signer อัตโนมัติ | Typed FK/complete stage history/snapshot compatibility | Grant PROPOSED; D02 APPROVED; scope PENDING |
| Reject Stage2 | Head Teacher + department guard | coop-requests.head-reject | ขั้น2+ขั้น1 history+reason; Admin scope PENDING | Teacher ภายใต้ Head authority / proposed SuperAdmin | Atomic Review+Audit ตามคำสั่ง | ไม่เปลี่ยน signer/academic ownership | Typed FK/CHECK/history/reason | Grant PROPOSED; scope PENDING |
| Read Approval History | Teacher/Head ตาม relationship/scope; Staff guard เดิม; Admin combined read gates เดิม | coop-requests.history.read | จะใช้แทนหรือร่วม accounts.read+overview.read และ disclosure scope ยัง PENDING | ไม่สร้าง write Actor; อ่านผู้ทำจริงจาก history | GET ไม่สร้าง approval-success event | อ่าน evidence ไม่อนุมัติ authority | Legacy/expanded readers; optional typed fields | Key PROPOSED; history policy PENDING |

Owner ต้องตัดสิน grant/revoke governance, Native-vs-Teacher membership, scope storage/source และ missing/inactive advisor behavior; ไม่มี global bypass/default grant หรือใช้ major เป็น department. D03–D06 ไม่อยู่การ implement รอบนี้. D08 target/backup/recovery/execution authority ยัง PENDING

## Snapshot v2 / Document Compatibility Checklist

- [ ] ผู้ใช้ตรวจ Legacy reader กับ expanded reader และ alias/projections ของ Sequelize ทั้ง direct/separate; Unknown/mixed Actor ต้อง unresolved ไม่เติม Teacher แทน Admin
- [ ] Pure v2 builder ผูก request/Student/history เดียว มีผลสองขั้นและเวลาตามลำดับ; same Admin ใช้สอง command ตาม D02; actor/review/subject/responsibility แยกกัน
- [ ] Owner ยืนยันให้หนังสือใหม่/revision ใหม่ใช้ Admin approval evidence ได้ และระบุ official template/evidence/retention/correction; ไม่ rewrite snapshots/revisions เก่า
- [ ] ลงทะเบียน schema/model/readers ก่อน writer, ปรับ snapshot()/missing()/requireComplete()/template version ในงานที่อนุมัติ โดยคง validation/Placement/accepted cooperation revision guards เดิม
- [ ] Signatory อ้างแหล่งอำนาจ/การมอบหมายที่ Owner รับรอง มี validation แยก actual actor/academic responsibility/Staff recorder; ไม่รับชื่อ Admin เป็น signer อัตโนมัติ
- [ ] ผู้ใช้ตรวจ historical snapshot/metadata/HTML/checksum/print เดิมและ v2 rejection/acceptance ที่เหมาะสม; reviewed path ปัจจุบันเป็น dev-letter-v1 HTML + browser print ไม่ใช่ official PDF/signature engine
- [ ] Source signer ปัจจุบันเป็น saved signatory_name/position metadata; NOT_VERIFIED_BY_CURRENT_SCHEMA คงอยู่จน authority model/policy ได้รับอนุมัติ. Admin document recorder ยังติด Staff-only FKs เป็นอีกงาน ไม่แก้จาก approval grant

## Future Deployment and Recovery Runbook

**ทุกขั้นด้านล่าง NOT EXECUTED และต้องมี authorization เฉพาะงาน.**

| ลำดับ | การดำเนินการในอนาคต / Evidence และ Stop Condition |
| --- | --- |
| 1. Backup Database | Owner ยืนยัน server/DB/PG16/operator, maintenance plan และ RPO/RTO/retention; จัด private backup นอก repo. Backup ล้มเหลว/ไม่ครบ → หยุด |
| 2. Confirm Backup Restorability | ทวน backup integrity และ restore rehearsal บน isolated authorized target พร้อมบันทึก version/เวลา/ผล; ห้ามทดลอง restore ทับฐานจริง. ยังไม่มีหลักฐาน → NOT VERIFIED/หยุด |
| 3. Preflight Checks | ใช้ frozen source + legacy read-only query plans; identity/catalog/security/dependencies ก่อน data scans, review exact differences, orphan/history/Audit/document evidence. FAIL/NOT VERIFIED ใดไม่พร้อม → ไม่ migrate |
| 4. Review Maintenance Window / Locks | ประกาศ/หยุด writers ตามแผน, freeze before capture, ประเมิน lock/index/check scan cost; target drift หลัง read-only snapshot ต้อง recheck ใน owning DDL transaction. Read-only preflight ไม่ป้องกัน DDL race |
| 5. Apply Approved Migration | เมื่ออนุมัติแยกและมี reviewed orchestration จึงใช้ draft: READ COMMITTED → schema advisory lock624061016 → Admin lock63828018 → ordered table locks → locked exact preflight → nullable columns → FK/expanded CHECK VALIDATE → replace CHECKs → unique index → immutable guards → precommit preservation/schema checks → commit. ไม่มี partial commits/การแก้ legacy data ให้ผ่าน |
| 6. Preservation Verification | ตรวจภายใน transaction ตาม approved contract ก่อน commit; หลัง commit เก็บ expanded READ ONLY evidence และเทียบ frozen before ด้วย verifier. Protected counts/digests/keys/Audit/snapshots/checksums/ownership ต้องตรง; mismatch → writers คงปิดและเข้าสู่ recovery |
| 7. Application Compatibility Verification | Active fields/association/schemaIntegrity FK/index/postgresIntegrity CHECK/guards ต้องตรงฐานก่อนใช้ upgraded model; legacy initializer จะตรวจ extra columns/definition drift ห้าม db:init/sync/alter/reset. ผู้ใช้ตรวจ readers/history/writer dry availability gates/document-v2/signatory/Audit filters/session/revocation ตามงานที่อนุญาต |
| 8. Enable Approved Permission Grants | D01 keys/governance/scope/history อนุมัติและ schema permission CHECK/allowlist aligned ก่อน explicit minimum grants; บันทึก audit และรักษา revocation. ห้าม mass-grant เพราะ role Admin; รอบนี้ไม่แก้ keys/CHECK/grants |
| 9. Activate Admin Write | Owner อนุญาตและผล schema/preservation/document/acceptance ที่จำเป็นครบ จึงทำ reviewed runtime verifier และ route/feature/UI confirmation release. ไม่มี env/client bypass; prepared PASS เพียงอย่างเดียวไม่เปิด gate |
| 10. Manual Acceptance | ผู้ใช้ทดสอบเฉพาะข้อมูลที่อนุญาต: D02 สองคำสั่ง, scope/operation/expiry/revoke/password, stale/concurrency/idempotency/atomic audit/uncertain commit, legacy+typed document. เก็บผลตามวันที่และที่มา ไม่ใช้ผลเก่าเป็นผลใหม่ |
| 11. Recovery / Rollback | ปิด writers/เพิกถอน grants ที่เกี่ยวข้องตาม authorized procedure ก่อน รักษา compatible read paths. ก่อน commit ใช้ transaction rollback; หลัง commit ไม่มี typed history/receipts และ exact expanded baseline/dependencies ตรง จึงพิจารณา guarded down ด้วย authorization แยก. เมื่อมี typed history **ห้าม destructive down/แปลง Actor/ลบ Audit** ใช้ compatible app rollback หรือ target-specific forward repair. หากไม่ได้ ต้องใช้ authorized backup/PITR recovery พร้อม reconcile ธุรกรรมหลัง backup ตาม RPO/RTO ไม่รับรอง rollback ได้ทุกกรณี |

**Lock/Legacy Risks:** ACCESS EXCLUSIVE บน Audit/Reviews/Admins บล็อก reads ด้วย; lock timeout5s/statement180s เป็น draft defaults ไม่ใช่ผล benchmark. Validating CHECK ใหม่ scan legacy NOT VALID rows; invalid ต้อง abort. Nonconcurrent unique index build อยู่ transaction ต้องมี capacity/window. New history guards กระทบ cleanup/review maintenance; `deleteTwoStudents.sql`/cleanup inventories เดิมไม่รองรับ expansion และไม่ควรถูกรันหรือแก้ให้ข้าม guards ในงานนี้. Catalog/data snapshots ไม่แทน backup และ library ไม่ป้องกัน privileged DB owner จากการแก้ guards

## Current Status and Remaining Blockers

**PREPARED:** Read-only catalog/data SQL generators, pure tri-state assessors, exact counts+keyed-row preservation comparison, source-linked migration dependency order, 5-operation Owner Matrix, compatibility checklist และ runbook11ขั้น. **NOT EXECUTED:** builders/assessors/SQL/backup/verification/migration/restore/Manual Acceptance ทั้งหมด

**PENDING/BLOCKED:** D01 grants/scope/history; Signatory/document evidence policy; D08 target/backup/recovery/check execution authority; actual catalog/data evidence/canonical expression reconciliation; owning-transaction precommit capture + reviewed deployment orchestration; Active Model/integrity registration; runtime activation verifier; document generation acceptance. Read-only tooling ไม่แก้ policy หรือสร้าง permissions และไม่ทำให้ migration deploymentReady=true

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่มี tests/build/lint/syntax/typecheck/browser/health/SQL/query/migration/Docker. Code paths/SQL aliases/result types/catalog deparser/body comparisons/full-row formatting/limits/concurrency/checksum/up/down/recovery ทั้งหมด UNTESTED. Recommended next task: Owner พิจารณา Matrix/Runbook แล้วอนุญาต read-only evidence collection/verification ใน target ที่ยืนยันเป็นงานแยก; แก้เฉพาะ source/canonical discrepancies ที่พบก่อนขอ migration authorization. ไม่เริ่มโมดูลถัดไปเอง
