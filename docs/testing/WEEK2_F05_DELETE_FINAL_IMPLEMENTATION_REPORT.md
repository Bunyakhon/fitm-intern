# W2-F05-013 — Final Implementation / Activation

29 พฤศจิกายน 2026 (Asia/Bangkok). **Source implemented; new lifecycle SQL / runtime acceptance pending; existing permissions user-confirmed.**

คำสั่งเดิมอนุญาต Permission/Audit/Schema Design เฉพาะ F05; คำสั่งแก้ Schema Drift วันที่29พฤศจิกายน2026 เพิ่มการอนุญาต Read-only Database Inspection และ Execute Preflight เท่านั้น ยังห้าม Execute Forward/เปลี่ยนข้อมูลบัญชี. **Tests: NOT RUN — USER-OWNED TESTING** (ยกเว้น Inspection/Preflight ที่อนุญาตเฉพาะรอบนี้).

## Current business logic — delete / archive lifecycle

29 พฤศจิกายน2026 (Asia/Bangkok). ผู้ใช้ยืนยันผล **Original Preflight/Forward/Postflight PASS, Runtime Readiness PASS, StaffสองบัญชีมีPermissionsครบและปุ่มแสดงแล้ว**; เป็นผลจากผู้ใช้ก่อนงานนี้ ไม่ใช่ผลตรวจของ Codex/SQLชุดใหม่. รักษาการแก้ `a.attname::text` ของผู้ใช้.

- Company Delete ครอบคลุมประกาศของบริษัทภายใต้ `companies.delete` เดิม: ไม่มี Retained FK Evidence → ลบ Tokens/Sessions/Magic Linksของบริษัท, Jobs/Work Modes, Submissions และ Company ในTransactionเดียว. มีคำร้อง/Placement/Review/RecommendationหรือReferenceที่ต้องเก็บ → Archive Company+Jobsด้วย `archived_at`, Revoke CredentialsและCancel Pending Submissions โดยเก็บประวัติ/Links/FKsทั้งหมด. ไม่มีการ BlockเพียงเพราะมีประกาศหรือAudit.
- Job Delete ไม่ใช้ Publication/Review Timestamp หรือTokenเป็นเหตุBlock. ไม่มีReferenceที่ต้องรักษา→Hard Delete; มีคำร้อง/Review/ประวัติอื่น→Archive. ล้างSubmission/Verification Tokensเฉพาะเมื่อไม่มีJobsเหลือและไม่มีReferenceอื่น; ถ้ามีActiveSiblingคงSubmission/Tokenเดิม ไม่Revoke Company Sessionหรือแก้บริษัทอื่น. ถ้าเหลือแต่ArchivedJobsให้RevokeเฉพาะVerificationของชุดนั้นและCancelเฉพาะPending Submission.
- ตรวจImpactก่อนยืนยันและหลังCompany→Jobs/Submission/Token Locks. VersionรวมImpact/Child State; จำนวนหรือแผนเปลี่ยน→409ให้เปิดConfirmationใหม่. AuditในTransactionเดียวเก็บMode/Counts/Child Job Names/IDs/เหตุผล; Auditก่อนหน้ายังคงอยู่หลังHard Deleteและไม่ใช่ตัวBlock. Unknown ReferencesเลือกArchive ไม่Cascadeประวัติ.
- Active Lists/Counts/Provinces/Staff Legacy Jobs/Company Owner Jobs/Public Student Selection-New Request/Published Matchingไม่คืนArchivedRows. ไม่ใช้Global Default Scope จึงรักษาT03/Request/Placement HistoryและSnapshotที่อ่านRecordเดิม. ArchivedCompanyเข้าManagement Session/ขอMagic Link/Verifyใหม่ไม่ได้; ArchivedJobReview/OwnerEditไม่ได้. ไม่เปลี่ยนMatchingScore/Role/PermissionAssignment.
- ConfirmationเดิมแสดงจำนวนJobs/Requests/Credentials, Hard Deleteหรือเก็บประวัติ, Shared Submission Impact; Layout/SummaryCards/CSSเดิมคงไว้. Enabled/DisabledและBackendAuthorizationเดิมยังทำงาน. ไม่มีRestore EndpointหรือAuto Grantใหม่.

### Activation — new lifecycle SQL only / Windows CMD

SQLเก่า `20261129_f05_013_{preflight,forward,postflight}.sql` Applyแล้วตามผู้ใช้ จึง **ไม่แก้/ไม่รันซ้ำ**. ชุดใหม่เพิ่มNullable `companies.archived_at`, `job_postings.archived_at` และแทนเฉพาะResource Delete Guard: เอาAudit/Publication/TokenBlockออก แต่คงReference Safety/Work-mode Cascade/Append-only Audit/Request FK RESTRICT. ไม่มีAccountData/Grant/History Cleanupระหว่างApply SQL. ForwardมีTarget/ExistingState PreflightในTransaction; Postflightอ่านเฉพาะContractที่เปลี่ยน.

ผู้ใช้พักBackendเดิมก่อน, รันจากRepositoryRootทีละคำสั่ง และไปขั้นถัดไปเมื่อไม่มีError:

```bat
docker exec -i intern_postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d intern_system < backend\src\db\migrations\20261129_f05_013_delete_lifecycle_forward.sql
docker exec -i intern_postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d intern_system < backend\src\db\migrations\20261129_f05_013_delete_lifecycle_postflight.sql
```

จากนั้นใช้Backend/Frontend Sourceรุ่นนี้ผ่านDev Workflowเดิม, เปิดใหม่/RefreshและเปิดDetailล่าสุดก่อนDelete. ไม่ต้องAssign Permissionใหม่. ForwardErrorก่อนCOMMIT→Rollbackเมื่อConnectionจบ; หลังเริ่มArchive/มีAuditแล้วให้Forward Fix ไม่DropColumns/AuditหรือReset. Codexไม่รันSQL/DB/Restart/Build/Tests/Syntaxรอบนี้; **Tests: NOT RUN — USER-OWNED TESTING.**

Manual Retestโดยผู้ใช้: (1) Company+หลายJobs+Tokens/MagicLink/Sessionแต่ไม่มีRetainedReferences→ลบได้เฉพาะบริษัทนั้นและAuditยังอยู่; (2) Company/JobมีRequests/Placement/Review→นำออกจากรายการแต่History/IDs/FKsเดิมไม่หาย; (3) JobในSharedSubmission→SiblingและVerificationยังใช้ได้; (4) LastJob→Credentialsเก่าใช้ไม่ได้; (5) PermissionRevoked/Cancel/409/InjectedAuditFailure→ไม่เกิดPartialDelete; (6) Counts/Pager/Filters/5ActionLocations/History/PublishedSelectionตรงกัน. ยังไม่ได้ยืนยันผลเหล่านี้.

Filesรอบนี้22ไฟล์: Models `company.model.js`, `jobPosting.model.js`, `f05Mutation.schema.js`; Services `f05DeletionLifecycle.js` (ใหม่), `f05Mutation.service.js`, `f05MutationReadiness.js`, `companyDirectory.service.js`, `companyManagement.service.js`, `companyManagementSession.service.js`, `companyVerification.service.js`, `jobEligibility.js`, `internthDevelopmentData.js`, `jobReview.service.js`, `jobSubmission.service.js`, `roleWorkflow.service.js`; New SQL2ไฟล์ข้างต้น; `backend/test/f05MutationPayload.test.js` (ปรับCaseเดิม/ไม่รัน), `frontend/src/pages/companyDirectory.js`, Reportนี้, README, Handoff. ไม่มีไฟล์ลบ; Baseline29Modified+21Untracked→36Modified+22Untrackedตามgit statusที่รวมmigrationsเป็นDirectory: 12BaselineDirtyแก้ต่อ +7NewlyModified +3NewFiles. Pending Decisions: ไม่มี; Remaining: SQLใหม่/Runtime/Concurrency/Atomicity/Visualยังรอผู้ใช้. NEXT TASK: Activate SQLใหม่และส่งผลRetest ไม่เริ่มงานอื่นเอง.

## Previous UX correction — W2-F05-013 delete button visibility

29 พฤศจิกายน2026 (Asia/Bangkok). แก้เฉพาะ Shared Frontend `companyDirectory.js`/`company_directory.css`: เลิกกรองรายการด้วย permitted. Staff/Super Admin ที่เข้าหน้าจัดการได้เห็น Company Delete / Job Delete + Withdraw เสมอใน Detail Footer, Company/Job Row Menu และ Company Modal Job Tab. ปุ่ม Footer สีแดงพร้อม Icon เดิมอยู่ด้านซ้าย; เหตุผล Disabled แสดงข้างปุ่มผ่านข้อความ/Title/aria-describedby โดยไม่เปลี่ยน Body/Tabs/Summary/Layout อื่น.

Enabled เฉพาะ Schema Ready + Server permitted + eligible เป็น true ครบ; Schema ไม่พร้อมแสดงเหตุผลจาก Backend, Schema พร้อมแต่ไม่มีสิทธิ์แจ้ง Permission Key ที่ขาด, มีข้อมูลอ้างอิง/สถานะไม่รองรับใช้เหตุผลจาก Backend. Capability ขาด/ยังยืนยันไม่ได้ยังแสดง Disabled พร้อมข้อความให้เปิดรายละเอียดใหม่. ไม่อนุมานสิทธิ์ Staff จากการเข้าหน้าจัดการ; ป้องกัน Confirmation ด้วย Capability Guards อีกชั้น. เมื่อ Enabled ใช้ Existing Confirmation/API/Version/Reason/Request ID/Refresh เดิม.

Syntax รอบนี้: `node --check frontend/src/pages/companyDirectory.js` Exit0; CSS/Source ทบทวนเฉพาะส่วนที่แก้ ไม่รัน Build/Browser/API/DB/Automated Tests. **Tests: NOT RUN — USER-OWNED TESTING.** ผู้ใช้ตรวจทั้ง5จุดของ Staff/Admin ในกรณี Schemaไม่พร้อม/ไม่Granted/มีReferences/Enabled→Cancel-Confirm/APIจริง; ตรวจ Footer Mobile และ Summary/Modalส่วนอื่นเดิม. Backend/RBAC/Schema/Migrations/Assignments ไม่แก้รอบนี้.

Files รอบ Visibility: Frontend2ไฟล์ + Reportนี้ + Handoff รวม4ไฟล์เดิม ไม่มีเพิ่ม/ลบ; Gitก่อน/หลังคง29 Modified +21 Untracked /0 Deleted (50รายการ). Pending Decisions: ไม่มี; Remaining Issues: Visual/Runtime/ManualAcceptanceยังไม่ยืนยัน และข้อจำกัด Activationในส่วน Schema Correctionด้านล่างยังคงเดิม. NEXT TASK: รอผู้ใช้ตรวจ UI/ส่งผล ไม่ ApplySQL/เริ่มงานอื่นเอง.

## Previous correction — W2-F05-013 permission schema drift

- Read-only Inspection จริง29พฤศจิกายน2026: `intern_postgres` / `intern_system` / PostgreSQL16.15 / ไม่ใช่ Standby; Validated CHECK มี8Permissions, `session_version >= 0`, email trim/lower guard; ตาราง F05 ทั้งสองยังไม่มี. ไม่อ่านหรือแสดงข้อมูลบัญชีส่วนบุคคล.
- Permission History เฉพาะที่เกี่ยวข้อง: CO-09 Preview/Database Audit เดิมมี8Keys; Source ที่ HEAD มี12Keys; Working Source `superAdmin.policy.js` ปัจจุบันมี15Keys. `superAdminIntegrity.js` สร้าง Allowlist จาก Policy ครบอยู่แล้ว จึงไม่แก้ Policy/Grants หรือ Migration เก่า.
- แก้ Preflight/Forward ให้รับเฉพาะ Known Baseline ครบ8/12/15Keys โดยไม่สนลำดับ; Unknown/Missing/Duplicate Keys หรือ CHECK Shape ที่เสีย email/session/array guards ปฏิเสธ. ตรวจข้อมูลเดิมแบบ EXISTS โดยไม่คืน PII/ไม่ซ่อมหรือ Assign อัตโนมัติ. Partial Tables/Functions/Target/FK Guards เดิมคงไว้.
- Forward ขยาย Allowlist ครบ15Keys: เดิม8 + `companies.read`, `companies.manage`, `job-postings.review`, `coop-search.read`, `companies.delete`, `job-postings.delete`, `job-postings.withdraw`. แทนเฉพาะ JSONB Allowlist ใน CHECK เดิม จึงรักษา email casts/validation และ session_version; ไม่มี Account UPDATE/Auto Grant.
- Postflight และ Runtime Readiness ตรวจครบ15Keysและ Full CHECK Shape รวม array/email/session guards; Runtime อิง Policy โดยตรงและปฏิเสธ Duplicate Keys. Guard/Role/RBAC/Development Gate/Explicit Assignment เดิมไม่เปลี่ยน.
- **Preflight ฉบับแก้แล้วยังไม่ยืนยัน Execution:** คำสั่งส่งไฟล์ผ่าน Docker ถูกปฏิเสธ `permission denied ... npipe:////./pipe/dockerDesktopLinuxEngine` ก่อน psql ทำงาน แม้ Read-only Inspection ก่อนหน้าสำเร็จ. ไม่พยายามข้ามสิทธิ์/ขออนุมัติซ้ำ. ผู้ใช้ต้องรัน Preflight ด้านล่างก่อน Forward; ไม่มีการ Execute Forward/Postflight/DDL/Mutation จริงในรอบนี้.
- ไฟล์รอบนี้6ไฟล์: SQL3ไฟล์, `f05MutationReadiness.js`, Report นี้, `HANDOFF_fitm-intern.md`; ไม่มีเพิ่ม/ลบไฟล์. Baseline และหลังงานคง29 Modified +21 Untracked /0 Deleted (50รายการตาม git status; migrations รวมเป็น1Directory). ทั้ง6ไฟล์เป็นงานค้างเดิม; Frontend/README/Models/Policy/Tests และ Baseline อื่นคงเดิม. รายการ Files/Validation ด้านท้ายเป็นประวัติรอบ Implementation ก่อนหน้า ไม่ใช่ผลตรวจใหม่.

Pending Decisions: ไม่มี Policy ใหม่ต้องตัดสิน. Remaining Issues: Preflight/Forward/Postflight และ Runtime Acceptance ยังรอผู้ใช้; สิทธิ์ Docker ขัดขวาง Preflight ใน Session นี้. NEXT TASK: ผู้ใช้รัน Preflight→Forward→Postflight ตามลำดับ แล้ว Explicit Assignment/Manual Acceptance; ไม่เริ่มงานถัดไปเอง.

## Implementation / actual endpoints

ใช้ `createF05MutationService()` ร่วมกัน ไม่ Impersonate Company/Staff. Routes ต่อไปนี้มีจริงภายใต้ทั้ง `/api/staff/companies` และ `/api/admin/f05`:

| Method / relative path | Live permission | ผล |
| --- | --- | --- |
| DELETE `/:id` | companies.delete | ลบบริษัทที่ไม่มี Retained Dependencies |
| DELETE `/job-postings/:id` | job-postings.delete | ลบประกาศที่เข้าเงื่อนไข; ลบได้เฉพาะ Work-mode Metadata ที่ Cascade เดิม |
| POST `/job-postings/:id/withdraw` | job-postings.withdraw | published→withdrawn + withdrawn_at; เก็บประวัติ/คำร้องเดิม |

Body ทุก Mutation: `{confirmed:true, version, reason, request_id}`. `version` มาจาก `mutations.version` ใน Detail ล่าสุด (ไม่ใช่ Company Edit Version); Reason จำเป็น <=2,000 UTF-16 units ไม่มี Control Characters, Request ID เป็น UUID. Actor/Permission/Force/Extra Fields จาก Body ถูกปฏิเสธ. Routes เฉพาะ Job อยู่ก่อน Company `/:id`.

GET Detail เดิมเพิ่ม `mutations` แบบ Additive: schema_ready, version, delete/withdraw `{permitted,eligible,reason}`. Row Menus โหลด Detail/Live Capabilities เมื่อเปิด; Footer และ Company Jobs Menu ใช้ข้อมูลเดียวกัน. ข้อตกลง Visibility ล่าสุดแทนการซ่อนเมื่อไม่มีสิทธิ์: แสดงเสมอและ Disabled พร้อมเหตุผลจน Schema/Permission/Eligibility พร้อมครบ. Server ตรวจซ้ำเสมอ.

Shared Confirmation ระบุชื่อจริง/ข้อความลบถาวรหรือถอน/เหตุผล/Red Confirm/Cancel/Busy. Error ไม่ปิดหน้าต่าง; Cancel ไม่เปลี่ยนข้อมูล. Request ID เดิมใช้ Retry หลัง Network Error ได้แบบ Idempotent เฉพาะ Actor/Action/Target/Version/Reason เดียวกัน. สำเร็จแล้วจึงปิด Confirmation/Refresh Summary + List/Filtered Count/Server-clamped Page; เก็บ Tab/Filters. Job Detail เปิดใหม่หลัง Withdraw; ถ้าทำจาก Company Jobs จะเปิด Company Jobs ใหม่. W2-F05-014 Cards/Global Counts/Focus/Abort/Serial Guards คงอยู่.

## Authorization / scope / assignment

- เพิ่ม Allowlist `companies.delete`, `job-postings.delete`, `job-postings.withdraw`; ไม่ Auto Grant/เปลี่ยนบัญชีใดระหว่างพัฒนา.
- Staff ต้อง Genuine Active DepartmentStaff + Live Session/Account Control และมีแถว `f05_staff_permissions` ที่ระบุ Permission นั้นจริง. ไม่มีแถว/Permission ว่าง→ไม่มีสิทธิ์. Scope `directory` คือทะเบียน F05 ทั้งระบบตามขอบเขต Read เดิม; Company ไม่มี Department Owner Column จึงไม่เดาขอบเขตจากชื่อภาควิชา. ไม่เพิ่มสิทธิ์อ่าน Student/Module อื่น.
- Admin ต้องผ่าน Genuine Native Admin/Teacher Membership Guard เดิม, Development Guard และ `companies.read` + Permission ของ Action. ตรวจจาก Principal จริง ไม่ใช้ Frontend Flags. Permission ใหม่ยังผ่าน Explicit Assignment/Session Version/Not-self/Governance เดิม.
- เพิ่ม PUT `/api/admin/accounts/department_staff/:id/f05-permissions` โดยใช้ `permissions.write`, Current Password/confirmed/If-Match และ Admin Audit เดิมแบบ Atomic. UI ใช้ปุ่มจัดการสิทธิ์เดิมของ Staff Detail; เลือกได้เฉพาะ3สิทธิ์นี้. Target Active จึงเพิ่มสิทธิ์ได้; บัญชี Inactive ยังถอนสิทธิ์ทั้งหมดได้. เปลี่ยนสิทธิ์โดย Lock Staff Row ให้ประสานกับ Mutation ที่ถือ SHARE Lock; มีผลกับคำขอใหม่ทันที.

## Schema / audit / integrity

- `f05_mutation_audits`: UUID PK, Exactly-one DepartmentStaff/SuperAdmin FK (RESTRICT), action/target type checks, Target UUID **ไม่มี Resource FK เพื่ออยู่หลัง Delete**, Resource Name, Before/After JSONB, Reason, created_at, Unique request_id และ Target Index. Actions: COMPANY_DELETE / JOB_POSTING_DELETE / JOB_POSTING_WITHDRAW.
- BEFORE UPDATE/DELETE และ BEFORE TRUNCATE Triggers ทำ Audit Append-only. Audit Create อยู่ใน Transaction เดียวกับ Mutation; Create/Final Authorization/Commit ล้มเหลว→Rollback Resource และ Metadata ทั้งหมด. ไม่ใช้ Teacher Audit/Fake Admin/Review Decision แทน Withdrawal. Review History เดิมไม่แก้.
- `f05_staff_permissions`: Staff PK/FK, JSONB Allowlist เริ่มว่าง, Explicit directory scope, Version, Genuine Admin Grantor FK และ updated_at. ไม่ Seed Grants.
- เปลี่ยน FK ของ `coop_requests.company_id` และ `job_posting_id` จาก SET NULL เป็น **RESTRICT** โดยรักษาชื่อ Constraint เดิม; Models/Associations/Schema Integrity ปรับตรงกัน. ไม่อัปเดต Request/Placement หรือ Cascade ประวัติ.
- BEFORE DELETE Guards ของ Company/Job ตรวจ Incoming FKsจริงและปฏิเสธHard Deleteที่ยังเหลือReference; ยอมCascadeเฉพาะWork ModesตามFKจริง. Contractใหม่ใช้Archiveเมื่อมีRetainedReferences และไม่ใช้Audit/Publication/OutstandingVerificationเป็นเหตุBlock.
- Runtime Readiness ตรวจ Columns/Types/Nullability/PK/FK/Checks/Unique Request Index/Functions Body + Search Path/Enabled Triggers/RLS/Admin Allowlist โดยอ่าน Catalog เท่านั้น. ไม่ Cache ข้าม Transaction/ไม่ Apply DDL. Schema ไม่ครบ→Mutation 503; UI ไม่เปิด Action ที่ยังใช้ไม่ได้.

### Actual eligibility / concurrency

บริษัท: มีJobs/Submission/Tokens/Sessions/Magic Links/Auditก็Deleteได้. Operational ChildrenถูกจัดการภายในTransaction; RetainedRequest/Review/Recommendation/ReferencesเลือกArchiveทั้งCompany+JobsแทนการลบHistory. Auditเดิมอยู่ต่อและไม่ใช่เหตุBlock.

ประกาศ: ทุกPublicationStateรองรับDelete; ReferencesตัดสินHard DeleteหรือArchive. Active Shared Siblings/Submission/Verificationคงเดิม; EmptySubmission/OwnTokensล้างเมื่อปลอดภัย หรือRevoke/CancelPendingโดยคงRecordที่ยังมีHistory. ไม่แตะCompanyอื่น.

Withdraw: เฉพาะ Current published; ไม่ยกเลิกคำร้องหรือ Placement. Existing `jobEligibility.js` อนุญาตเฉพาะ published ที่ไม่หมดอายุ จึงไม่เปิดรายการ withdrawn เป็น Open Job. Company Owner Withdraw/Verification Workflow เดิมไม่เปลี่ยน.

Mutation ใช้ READ COMMITTED, Lock Timeout5s, Lock Genuine Actor/Staff Grant และ Company→Job ตาม Owner Workflow, Version/State/Dependency Recheck หลัง Lock และ Final Live Authorization. Parent UPDATE Lock ประสานกับ FK KEY SHARE ของ Reference Inserts; RESTRICT เป็นแนวป้องกันสุดท้ายสำหรับ Canonical Request Links. Review ถือ Job Lock จึง Serialize/Conflict กับ Delete/Withdraw; Lock/Deadlock/Serialization/Reference Conflicts ตอบ409 ไม่มีข้อมูลภายใน DB. Unique Request ID และ Replay Recheck หลัง Lock ป้องกัน Retry ซ้ำ. Concurrency/Atomicity ยังต้องยืนยันกับ DB จริงโดยผู้ใช้.

## Previous activation — original applied SQL / historical commands

คำสั่งในส่วนนี้เป็นประวัติของMigrationที่ผู้ใช้ยืนยันว่าApplyสำเร็จแล้ว ห้ามรันซ้ำสำหรับงานLifecycle. ใช้ **Activation — new lifecycle SQL only** ด้านบนแทน; Original PostflightคาดFunctionBodyเก่าจึงไม่ใช่PostflightของLifecycleใหม่.

SQL อยู่ `backend/src/db/migrations/20261129_f05_013_{preflight,forward,postflight}.sql`; เป็น Forward Migration ใหม่เฉพาะงานนี้ ไม่ใช้ Migration เก่า/Reset/Sync/Alter Startup. Preflight ตรวจ PostgreSQL16, Writable `intern_system`, Existing Validated FKs/Known Admin Allowlist8/12/15Keys/Full CHECK Shape/Existing Account Compatibility และไม่ยอม Existing/Partial New Tables/Functions. Forward ถือ DDL Locks และตรวจซ้ำภายใน Transaction, เพิ่ม Tables/Checks/Indexes/Functions/Triggers, เปลี่ยน2FK และขยาย Admin Allowlist ครบ15Keys โดยไม่เปลี่ยน Grants/Session/Account Data. Postflight อ่าน Catalog ตรวจ Contract/Full Permission CHECK; ไม่ใช่ Runtime Test.

ผู้ใช้ตรวจ Target/SQL ก่อน แล้วรันทีละคำสั่งจาก Repository Root ใน **Windows CMD** (Container/DB ตาม Compose ปัจจุบัน):

```bat
docker exec -i intern_postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d intern_system < backend\src\db\migrations\20261129_f05_013_preflight.sql
```

ถ้า Preflight ไม่มี Error และตรวจ Target แล้ว จึง Apply:

```bat
docker exec -i intern_postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d intern_system < backend\src\db\migrations\20261129_f05_013_forward.sql
```

แล้วตรวจ Catalog:

```bat
docker exec -i intern_postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d intern_system < backend\src\db\migrations\20261129_f05_013_postflight.sql
```

ใช้ Source Backend/Frontend รุ่นนี้ผ่านขั้นตอน Dev Deployment เดิมและ Refresh Browser; Codex ไม่ Restart/Rebuild ให้. หาก Forward สำเร็จแล้วห้ามรันซ้ำ; ถ้าบอก Already/Partial ให้ตรวจ Postflight/สถานะจริง ไม่ลบ Tables เพื่อให้ผ่าน.

Permission activation หลัง Schema พร้อม:

1. Admin ที่มี accounts.read + permissions.write เปิดจัดการบัญชี เลือก Target SuperAdmin/Teacher Membership **อีกบัญชีตาม Not-self Guard เดิม** → แก้ไขสิทธิ์ → คงสิทธิ์เข้าหน้า F05/companies.read เดิมและเลือก3สิทธิ์ที่ต้องการ → ยืนยันรหัสผ่าน. Target ต้องเข้าสู่ระบบใหม่ตาม Session Version เดิม. ไม่แก้ Permissions ผ่าน SQL/Bootstrap หรือ Auto Grant ทุกบัญชี.
2. เลือก Active Staff → ปุ่ม **กำหนดสิทธิ์ลบ/ถอน F05** → เลือกเฉพาะ Actions ที่อนุมัติสำหรับบัญชีนั้น → ยืนยันรหัสผ่าน. Checkbox ว่างหมายถึงไม่มีสิทธิ์; ปิดทั้งหมดเพื่อ Revoke. เปิดเมนู/Detail ใหม่ให้อ่าน Live Capabilities. ถ้า Button Disabled ให้ตรวจ Schema Postflight ก่อน.
3. ทดสอบ Account ที่ไม่ได้ Grant/Inactive/Revoked แยกจากบัญชีได้รับสิทธิ์. ไม่ให้สิทธิ์เพิ่มเติมเพียงเพื่อเปลี่ยนผล Test.

Rollback strategy: Forward เป็น Transaction เดียวพร้อม ON_ERROR_STOP/Timeout; Error ก่อน COMMIT จะ Rollback DDL ทั้งชุดเมื่อ Connection จบ. หลัง COMMIT/เริ่มมี Audit ให้ Revoke3Permissions เพื่อหยุดใช้งานและใช้ Forward Fix ที่ตรวจ Data แล้ว; **ไม่มี Down Script ที่ Drop Audit/Grants หรือคืน SET NULL เพื่อทำลายประวัติ**. ไม่มีการ Backup/Reset/ลบข้อมูลจริงระหว่างงานนี้.

## Test cases / manual acceptance — all pending user results

มี Unit Boundary Cases ใน `backend/test/f05MutationPayload.test.js` สำหรับ Confirmation/Version/Reason/UUID/Body Actor Injection/Publication State. ยังไม่ Execute; ผู้ใช้เลือกใช้คำสั่งนี้จาก Backend Directory:

```bat
cd backend
node --test test/f05MutationPayload.test.js
```

ตารางต่อไปนี้เป็น Cases ที่เขียนไว้ให้ผู้ใช้ดำเนินการหลัง Activation ใน Development ที่ตนควบคุม ไม่ใช่ผลทดสอบ:

| ID | Cases / expected evidence |
| --- | --- |
| 013-01/02 | Granted Staff / Granted Admin ลบ Staff-created Empty Company จาก Row และ Detail: หายเฉพาะบริษัทเป้าหมาย, Audit Actor/Name/Reason/Request ID ตรง, Summary/Count/Page Update |
| 013-03/04 | Staff / Admin ลบJobที่ไม่มีRetainedReferencesทุกPublicationState: WorkModesหายเฉพาะJobนั้น; SharedActiveSiblings/Tokenคงเดิม, EmptySubmissionCleanupเมื่อปลอดภัย, AuditตรงActor |
| 013-05/06 | Staff / Admin ถอน Published Job: status/withdrawn_at เปลี่ยน, Genuine Review History/Requests/Placement/Company Identity คงเดิม; Public/Student Open Directory ไม่แสดง |
| 013-07 | ไม่มี3Grants/มีเพียง manage หรือ review/Teacher/Student/Company Session ยิง Staff/Admin Route: ปฏิเสธ; ไม่สร้าง Audit/Mutation |
| 013-08 | Deactivate/Expire/Revoke Session/ลบ Permission หลังเปิด Detail แล้ว Submit: Server ปฏิเสธแม้ DTO เก่ายังแสดงปุ่ม |
| 013-09 | Staff Grant ผ่าน Admin UI: Password/If-Match/permissions.write จริง; Unknown Keys/Grant Inactive/Body Actor/Force ปฏิเสธ; Revoke แล้วคำขอใหม่ไม่มีสิทธิ์ |
| 013-10 | CompanyมีJobs/Submission/Token/Session/AdminAuditแต่ไม่มีRetainedReference: HardDeleteได้พร้อมOwnChildren; มีRequests/Placement/Recommendations/Review→ArchiveและHistoryเดิมไม่หาย |
| 013-11 | Published/Reviewed/Withdrawn/Rejected/Expiredไม่Blockด้วยStateอย่างเดียว; ActualReview/RequestReferences→Archive, Auditอย่างเดียวไม่Block, ไม่มีReferences→HardDelete |
| 013-12 | ActiveUnusedVerificationไม่BlockDelete; SharedActiveSiblingคงToken/Submission, LastJobCleanupหรือArchiveRevokeเฉพาะชุดเป้าหมาย ไม่แตะบริษัทอื่น |
| 013-13 | AdditionalFK/Unknown/Composite/RLS/UnvalidatedReference: ServiceเลือกArchiveโดยไม่ลบHistory; DirectHardDeleteที่ยังมีReferenceถูกDBGuardปฏิเสธ |
| 013-14 | สอง Connection ส่ง Delete กับ Review / Create Request / Create Reference พร้อมกันทั้งสองลำดับ: Commit เฉพาะลำดับที่รักษา FK; Reference ที่ Commit แล้วต้องไม่ถูก NULL/Cascade หาย |
| 013-15 | Withdraw กับ Review/Withdraw ซ้ำ/Owner Update พร้อมกัน: Serialized/409/Version Conflict; คำร้องคงเดิม |
| 013-16 | Request ID เดิมกับ Payload เดิม Retry หลังสำเร็จหรือ Network Timeout: สำเร็จแบบ Replay ไม่เพิ่ม Audit; ID เดิมกับ Actor/Target/Reason/Version อื่น Conflict |
| 013-17 | Integration Harness Inject Audit Create/Commit Failure: Resource/Metadata กลับสภาพเดิม ไม่มี Partial Audit. ทำด้วย Harness ที่ควบคุม ไม่ Drop Table/Disable Trigger จริง |
| 013-18 | Controlled Audit UPDATE/DELETE/TRUNCATE ถูก Append-only Guard ปฏิเสธ; Exactly-one Actor/FK/Action/Target/Unique Request Checks ป้องกันข้อมูลปลอม |
| 013-19 | Cancel/Escape/Blank Reason/Double Click/Loading/Error503/Conflict409: ไม่มี Request เมื่อ Cancel, Error ไม่ปิด Confirmation/Parent, Submit ไม่ซ้ำ; Name/Warnings ถูกต้อง |
| 013-20 | ลบแถวสุดท้ายหน้าสุดท้าย/ทำจาก Company Jobs/Job Detail: Clamp Page, Count/Summary/Related Detail Update, Active Tab/Search/Filters เดิม, Menu/Modal Focus/Responsive เดิม |
| 013-21 | ก่อน Activation/Controlled Missing Constraint/Trigger Disabled/Function Drift: Readiness ไม่เปิด Mutation. ห้ามเปลี่ยน Schema จริงเพื่อทดสอบโดยไม่ควบคุม |
| Regression | ทวน O01/O02/O03 ตาม Checklist เดิม: Public Verification/Magic Link/Company Owner Edit-Withdraw/Verified Session Create→pending_review; F05 Create/Edit/Genuine Staff-Admin Review; S19 Consent/Threshold/Moderation/Privacy; S20 Work Location/Placement; W2-F05-014 Cards/Filters/Global Summary/Keyboard/History/Async Guards |

Audit evidence ให้ตรวจผ่านผู้ดูแล/SQL Read-only ที่ตนอนุญาต โดยไม่ส่ง PII/Reason ส่วนตัว/Token/Cookie/Secrets มาลงรายงาน. ผลรับเดิมที่ผู้ใช้ส่ง29พฤศจิกายน2026: 11 PASS / 0 FAIL / 3 NOT RUN (F05-RT-06,12,13) เป็นรอบก่อน ไม่ใช่ผล013หรือ014ใหม่นี้.

## Previous implementation evidence / files / Git — 29 November 2026

Modified14 (4 Baseline Dirty +10 Newly Modified):

- Existing Dirty: `frontend/src/pages/companyDirectory.js`, `frontend/src/styles/company_directory.css` (เดิม Untracked), `README.md`, `HANDOFF_fitm-intern.md`.
- Newly Modified: `backend/src/db/postgresIntegrity.js`; Models `company.model.js`, `jobPosting.model.js`, `coopRequest.model.js`, `schemaIntegrity.js`; Routes `coopWorkspace.routes.js`, `superAdmin.routes.js`; Services `superAdmin.policy.js`, `superAdmin.service.js`; `frontend/src/pages/superAdmin.js`.

Added12: `backend/src/models/f05Mutation.schema.js`, `f05MutationAudit.model.js`, `f05StaffPermission.model.js`; `backend/src/db/f05MutationIntegrity.js`; 3 SQL Files ใน migrations ข้างต้น; Services `f05MutationReadiness.js`, `f05MutationAccess.js`, `f05Mutation.service.js`; `backend/test/f05MutationPayload.test.js`; Report นี้. ไม่มีไฟล์ลบ/แก้ Migration เก่าหรือ Skill/Tracker.

`node --check`19 JavaScript Files Exit0 ไม่มี Parse Error; หลังแก้เพิ่มเติมตรวจเฉพาะ2ไฟล์ที่เปลี่ยนซ้ำ Exit0. Static Read-only Check ยืนยัน Forward SQL มี Functions/Checks/Triggers ตรง Shared Contract และ Admin Allowlist เรียงตาม Policy ไม่มี Data Mutation Statements. ตรวจ Diff/UTF-8/Scope โดยไม่ Execute Application Module/SQL.

**Tests: NOT RUN — USER-OWNED TESTING.** ไม่รัน Automated Tests/Build/Browser/API/DB/Mutation/Health Checks ไม่ Apply SQL/Restart/Rebuild/Backup/ส่งอีเมล/แก้.env/ให้สิทธิ์หรือสร้างบัญชีจริง. SQL ผ่าน Source Inspection เท่านั้น ยังไม่ใช่ PostgreSQL Execution/Acceptance.

Baseline main/HEAD `f64308d64cf49eb608cfa6c0c9086594c9d144b7`: **19 Modified +9 Untracked /0 Deleted (28)**. หลังงาน **29 Modified +21 Untracked /0 Deleted (50)**; 10 Newly Modified Clean Files +12 New Files, อีก4ไฟล์แก้ต่อจาก Baseline. Baselineอื่น24ไฟล์คงไว้. ไม่มี Commit/Push/Reset/Restore/Stash/Clean.

Pending Decisions เดิม: ไม่มี Permission/Audit Design Blocker ค้าง. สถานะปัจจุบันให้ใช้ Current business logic ด้านบนแทนหลักฐานรอบ Implementation นี้; Original SQL/Permissionsผู้ใช้ยืนยันแล้ว แต่ Lifecycle SQL/Runtime Retestใหม่ยังรอผู้ใช้และไม่ปิด Week2. NEXT TASK: ผู้ใช้Activate SQLใหม่และส่งผลตาม Cases ข้างต้น; แก้เฉพาะผลที่ยืนยัน ไม่เริ่ม Week3.
