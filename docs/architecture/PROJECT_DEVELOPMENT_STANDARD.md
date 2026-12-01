# FITM-INTERN — Project Development Standard

วันที่มีผล: **30 พฤศจิกายน 2026 · Asia/Bangkok**. Simple, Consistent, Functional, Maintainable.
ใช้กับ Requirement ที่ได้รับมอบหมาย ไม่อนุญาต Rewrite, งานสัปดาห์ถัดไป หรือเปลี่ยนนโยบายมหาวิทยาลัยเอง.

## Delivery status — DEV-01–DEV-11

| Task | ผลจริงรอบนี้ |
|---|---|
| DEV-01 | **Implemented บางส่วน / Pending Activation:** AGENTS, README, Current Handoff และเอกสารนี้ปรับแล้ว; Project Skill เขียนไม่ได้ตามสิทธิ์เครื่องมือ ข้อความฉบับพร้อมใช้ด้านท้ายยังไม่ได้ติดตั้ง |
| DEV-02 | **Implemented:** Forward-only policy; F05 FK/PK อ่าน catalog fields, index อ่าน text array; positive read readiness cache 5 วินาที; writes/final authorization ตรวจสด. ไม่มี DDL ใหม่ |
| DEV-03 | **Reviewed + standard adopted:** ใช้ F05 deletion lifecycle/impact/confirmation/transaction/refresh เดิม และเชื่อม audit adapter; ไม่ Rewrite CRUD ที่มีอยู่หรือเพิ่ม Delete API ทุกโมดูล |
| DEV-04 | **Implemented:** permissionPolicy ใช้ร่วมใน Super Admin/F05; Live Principal, Role/Scope และ Explicit Grants เดิมยังอยู่ |
| DEV-05 | **Implemented:** audit.service เชื่อม Admin management, Staff Teacher Account และ F05 mutation; คง 3 storage/records/constraints |
| DEV-06 | **Reviewed บางส่วน:** PostgreSQL จริง 65 tables/723 columns/65 PK/110 FK/351 constraints/165 indexes; ตรวจ model/reference และจัดกลุ่มครบ. Definition-level live inspection ครั้งถัดมาถูก Docker API ปฏิเสธ |
| DEV-07 | **Implemented:** ขยาย tokens ใน main.css และเชื่อม palette ใน Teacher/Head/Staff/Student + Shared UI; ไม่เปลี่ยน layout/navigation |
| DEV-08 | **Reviewed / Preserved:** Role Templates ทั้ง 7 บทบาทคงแยกเดิม ไม่มี HTML/Sidebar/Menu/Dashboard route changes |
| DEV-09 | **Implemented:** ใช้ Shared Confirmation/Toast/Button CSS เดิม, semantic variants ข้าม role; คง table/modal/pager utilities เดิม ไม่มี framework/library ใหม่ |
| DEV-10 | **Implemented:** Current Handoff + เอกสารมาตรฐานเดียว; อ่าน Audit เดิม, Source ที่เกี่ยวข้องและ targeted metadata ไม่ Full Requirements Audit |
| DEV-11 | **Implemented workflow:** Source/Integration ครบส่วนที่เขียนได้ก่อนส่ง Manual Acceptance; JS syntax 9 files/CSS parse 6 files ตรวจแล้ว. ไม่มี runtime acceptance claim |

## Development rules and token-efficient workflow

1. อ่าน AGENTS, Project Skill, README เฉพาะสถานะ/วิธีใช้ปัจจุบัน และ Current Handoff; อ่านประวัติเมื่อเกี่ยวข้อง. Current Handoff คือสถานะงานปัจจุบัน ส่วน Source บอกพฤติกรรมจริง.
2. บันทึก Git status/HEAD/diff baseline; รักษา Uncommitted Changes. รอบนี้เริ่ม Git สะอาดที่ `f4ea6db`; จำนวน dirty files ใน Handoff วันที่ 29 พฤศจิกายนเป็นประวัติ ไม่ใช่ baseline รอบนี้.
3. Requirement → Design → Implementation → Activation → Manual Acceptance → Final Fix. ไม่หยุดหลังเสนอแผน ไม่ถามการตัดสินใจทางเทคนิคปกติ; ทำ Source ส่วนอิสระให้ครบแม้รอ SQL Activation.
4. แก้ Models/Schema/API/Permission ที่จำเป็นได้ภายใน Requirement ใช้ Architecture เดิม. ไม่ Full Audit/refactor นอกงาน ไม่ทำ ER Diagram/68-requirement review/Week 2 acceptance/Week 3/Tracker/Supabase/Login-OAuth/Matching-NLP.
5. อ่านเฉพาะไฟล์/Callers/Dependencies ที่ต้องใช้ ใช้ Audit เดิม ไม่สร้างรายงานแยกสำหรับงานเล็ก ไม่แสดง Source ทั้งไฟล์ใน Final และไม่สร้าง Tests เกินขอบเขต.
6. ไม่ Reset/Restore/Stash/Clean/Commit/Push, ไม่แก้ secrets, ไม่สร้าง Actor/Data/Grants สมมติ, ไม่ข้ามสิทธิ์เครื่องมือ. ถ้าถูกปฏิเสธให้บันทึกเฉพาะขั้นตอนนั้นและทำส่วนอื่นต่อ.

## Schema / migration standards

- ตรวจ target database/schema/version และ catalog จริงแบบ Read-only ผ่าน Docker ก่อนออก Schema change. Model/Association/Integrity คือ Source contract ของ model-driven initialization; PostgreSQL จริงคือหลักฐาน deployed schema.
- Docker API ปฏิเสธให้ใช้ Models/Associations/SQL/Audit เดิมต่อ ไม่อ้างว่า fallback ยืนยัน Live Definitions แล้ว. ไม่เปลี่ยนช่องทางเพื่อข้าม Permission.
- เปลี่ยน Tables/Columns/PK/FK/Constraints/Indexes/Models/Readiness ได้เมื่อจำเป็น. ออก **Forward SQL ใหม่** พร้อม Target guard, Preflight, transaction/locks/timeouts, preservation strategy, Apply และ Postflight; ห้ามแก้ SQL ที่ Apply สำเร็จแล้ว.
- ผู้ใช้ Apply migration บนฐานข้อมูลจริงเอง. ไม่ Execute DDL/DML, Reset/Drop/Truncate, ลบ Volumes หรือ Startup sync/alter/force โดยพลการ. ไม่ฟื้น Umzug/ledger หรือเรียก runner จากประวัติ.
- Constraints รักษาความถูกต้องและ Referential Integrity. เทียบ FK/PK ด้วย catalog fields/ordered text arrays; ไม่ใช้ deparser string เป็นตัวตัดสิน. Versioned CHECK/trigger guards ยังคงตรวจเพื่อรักษา audit/authorization ไม่ normalize SQL แบบเปลี่ยนความหมาย.
- F05 รักษา `a.attname::text` และ CRLF→LF normalization เดิม. Readiness ไม่ใช้ DDL. `f05MutationReady(...,{cacheForRead:true})` cache เฉพาะผล ready เป็นเวลา 5 วินาทีต่อ Sequelize instance; Permission/Account/Session ไม่ cache. Read-only capability อาจแสดงผล schema เก่าได้ไม่เกิน 5 วินาที แต่ mutation เข้า uncached check และ final live authorization เดิมทุกครั้ง. ผลไม่พร้อม/error ไม่ cache.
- ไม่มี Schema change ที่จำเป็นในรอบนี้ จึง **ไม่มี SQL ใหม่และไม่มี migration ที่ต้อง Apply สำหรับงานรอบนี้**. สถานะ Activation ของ SQL F05/S19/S20 เดิมยังอิงผลผู้ใช้เดิม ไม่ยืนยันใหม่จาก table counts.

## CRUD standards

ใช้ Create/Read/Update/Delete ของ module ตาม Requirement; Archive/Restore เฉพาะมีเหตุผลทางธุรกิจ ไม่เพิ่ม restore ทุกตาราง.
Backend ต้องตรวจ Live Actor/Role/Scope/Permission, validate payload และ concurrency token; Frontend ไม่ใช้ flags เป็นหลักฐานอนุญาต.
ก่อน delete ให้แสดงผลกระทบ/ชื่อ/จำนวนที่เกี่ยวข้องผ่าน Shared Confirmation พร้อมเหตุผลเมื่อจำเป็น:
ไม่มี business history สำคัญ → Hard Delete; มี Requests/Placements/Reviews/Retained References → Archive/Soft Delete.
Expired Tokens, Audit Snapshot หรือ Operational Metadata ไม่ใช่เหตุ Block โดยอัตโนมัติ; จัดการเฉพาะ resource scope และรักษา shared references.

F05 ใช้ `f05DeletionLifecycle` + `f05Mutation.service` เดิม: inspect impact → confirm → resource/principal locks → version recheck → mutate + genuine actor audit ใน transaction เดียว → final live authorization → commit → refresh summary/filter/pager.
Unknown retained references เลือก Archive; Audit อยู่ต่อหลัง hard delete. ไม่เปลี่ยน matching score หรือ historical read projection.
Module อื่นใช้ retention rules ที่อนุมัติแล้ว ไม่ยก F05 policy ไปปลดข้อกำหนดธุรกิจของ Student/Teacher โดยอัตโนมัติ.
ไม่เพิ่ม permission/audit tables ตามชื่อ Requirement และไม่ Rewrite CRUD ทั้งระบบ.

## RBAC design

Role เป็นฐานร่วมกับ Resource Scope และ Explicit Grants ที่จำเป็น. ไม่มี Auto Grant/Impersonation/Bypass.
Shared `permissionPolicy.hasPermission(assignments,key)` และ `assignedPermissions(assignments,allowlist)` ตรวจ assignment เท่านั้น;
ไม่ resolve identity, ไม่ grant จาก role และไม่แทน Live Backend authorization.
`superAdmin.policy.allowed` ยังต้อง active principal; `authorizeWorkspace` ยังตรวจ JWT/session expiry, live principal/account control และ development gate.
F05 Staff ยังต้อง active staff + directory grant + action key และ lock ก่อนเขียน/ตรวจซ้ำก่อน commit.

| Role | ขอบเขตที่รักษา |
|---|---|
| Student | owner/track/placement และ request scope เดิม |
| Teacher | class/project advisor และ student relationship เดิม |
| Department Head | Teacher identity + live head flag/department guard |
| Department Staff | active account + staff workspace scope; catalog grant IT/INE และ F05 directory grants แยกหน้าที่ |
| Super Admin | explicit permission assignment, live membership/principal, account control/development gate |
| External Company | existing company session/magic-link capability; ไม่ใช้ Staff/Admin permission แทน |
| Mentor | existing verification/review capability; ไม่ปลอม student/teacher actor |

`super_admins.permissions`, `admin_account_controls`, `f05_staff_permissions`, `coop_prerequisite_catalog_grants` มีหน้าที่ต่างกัน:
membership/assignments, revocation, directory mutation และ program-scoped catalog.
**คง storage เดิม**; ไม่เปลี่ยน assignment/allowlist keys/uniqueness/FKs.
Catalog authorization ยังคง query explicit active grant ตาม program ไม่ถูกลดเป็น role-only check.
Shared Service เป็นมาตรฐานใหม่; ไม่บังคับรวมตารางหรือขยาย Helper ให้ยกเลิก scope.

## Audit design

`createAuditService(models).write(storage,event,transaction)` รับ server-built event:
`actor:{id,role}`, `action`, `resource:{type,id,name?}`, optional `reason`, `before/after`, `changes`, `requestId`;
Timestamp ใช้ existing model/database defaults.
Adapter ไม่รับ Request Body โดยตรงและไม่ authorize แทน Caller.
Caller คง field allowlist/redaction, readiness, reason policy, transaction และ final authorization เดิม.

| Adapter / Existing Storage | Field mapping / Consumer ที่เชื่อมแล้ว |
|---|---|
| admin / admin_audit_logs | actor_id/action/target_type/target_id/changes; superAdmin.service management writer |
| staff_account / staff_account_audit_logs | actor_type/id, teacher target, department/request/result/reason/changes; staffTeacherAudit.service |
| f05 / f05_mutation_audits | exactly one staff/admin FK, target/name/before/after/reason/request; f05Mutation.service |

Storage-specific fields ต้องส่งตาม adapter: Admin reasons/snapshots อยู่ภายใน `changes` ตาม contract เดิม; Staff ใช้ sanitized `changes` และ reason code; F05 ใช้ before/after columns.
ไม่มีการย้าย/ลบ audit records หรือเปลี่ยน timestamp/append-only/unique request/FK contract.
Existing direct audit callers ใน Company Review/Recommendation/Approval/Login ยังคงเดิมเพื่อจำกัด scope; module ใหม่ใช้ adapter กลาง ไม่อ้างว่า migrate ทุก caller แล้ว.
Business History, Review History และ Revision History ต้องคงต่างจาก security/operational audit; ไม่ audit ทุก read/ทุก field update โดยไม่มีเหตุผล.

### Consolidation candidates — Planned only

Audit 3 storage มี Actor/Action/Target/Time/Changes ร่วมกัน จึงเป็น **conditional CONSOLIDATION CANDIDATE** ในอนาคต;
รอบนี้จัดเป็น **SHARED SERVICE** และไม่รวม physical storage.
F05 มี exactly-one actor/FK/append-only/request replay; Staff มี department/result/retention/unique request; Admin มี string target/settings/account actions.
ความต่างเหล่านี้ทำให้ merge ทันทีไม่ปลอดภัย.

ถ้ารับ Requirement รวม storage ในอนาคต ต้องตรวจ live schema/data coverage ก่อน, ออก mapping `source_table + source_id` แบบไม่ชนกัน,
รักษา original actor/FKs/timestamp/reason/snapshot/operation uniqueness, Backfill แบบตรวจจำนวนและ referential coverage โดยไม่ลบต้นฉบับ,
เทียบ readers/replay/retention แล้วค่อยสลับ adapter หลังผู้ใช้ Apply และตรวจรับ. **ยังไม่มี migration หรือการย้ายข้อมูลในรอบนี้**.
Permission storage ไม่เสนอรวมเพราะ scope และ revocation semantics ต่างกัน. Token tables ไม่เสนอรวมจากชื่อเพราะ lifecycle/capability ต่างกัน.
ไม่พบหลักฐานพอจัดตารางใดเป็น **UNUSED CANDIDATE**; explicit/dynamic model references ไม่ได้พิสูจน์ runtime usage หรือการไม่ใช้งาน.

## Database table review — Live catalog + source evidence

**30 พฤศจิกายน 2026:** Docker exec → PostgreSQL **16.15**, database **intern_system**, schema **public**.
คำสั่งสำเร็จใช้ `BEGIN READ ONLY` และอ่าน `pg_class/pg_namespace/pg_attribute/pg_constraint/pg_index`;
นับจริง **65 tables, 723 columns, 65 PK, 110 FK, 351 constraints (รวม PK/FK/UQ/CHECK), 165 indexes**.
ไม่อ่าน business rows/credentials และไม่เปลี่ยน schema/data.
จำนวนเป็นผล catalog metadata ครั้งนี้ ไม่ใช่จำนวน hardcode ที่ใช้ตรวจระบบ.

คำสั่งถัดมาเพื่ออ่าน Full Column Types/Defaults/Constraint/Index Definitions ถูก Docker API ปฏิเสธ `permission denied ... dockerDesktopLinuxEngine` ก่อน psql.
**Definition-level Live Schema Comparison จึงยังไม่ครบ**; ไม่ retry/ยกระดับ/เปลี่ยนช่องทางข้ามสิทธิ์.
ใช้ [Audit 8 พฤศจิกายน](../database/DATABASE_AUDIT_2026-11-08.md) เฉพาะ baseline 56 tables/640 columns และใช้ Models/Associations/Integrity/Forward SQL ปัจจุบันเป็น Source evidence ต่อ;
ไม่อ้าง definitions ของ 56 ตารางเก่าเป็น current 65-table verification.

Inventory ด้านล่างแยกหลักฐานชัดเจน: **Columns/PK/FK/Constraints/Indexes มาจาก Live Query สำเร็จ**;
หน้าที่/Classification/Model และ Source reference มาจาก Source Inspection. Source mapping ครบ 65 ชื่อ โดย Profile child 5 tables register ผ่าน aggregate factory.
Column-level type/nullability/default equivalence, FK actions, validated flags และ exact index definitions ของ live DB รอบนี้ **ยังไม่ยืนยันครบ**;
เอกสารนี้ไม่ใช่ Full Audit หรือ Manual Acceptance.

### User Management

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `department_staffs` | ตัวตนและสถานะเจ้าหน้าที่; **KEEP** | 13 / 1 / 0 / 2 / 2 | [DepartmentStaff](../../backend/src/models/departmentStaff.model.js); [coopActivity.service.js](../../backend/src/services/coopActivity.service.js) |
| `mentors` | ตัวตนพี่เลี้ยง; **KEEP** | 10 / 1 / 1 / 3 / 3 | [Mentor](../../backend/src/models/mentor.model.js); [companyEvaluation.service.js](../../backend/src/services/companyEvaluation.service.js) |
| `students` | ตัวตนนักศึกษา/track/อาจารย์ที่ปรึกษา; **KEEP** | 20 / 1 / 2 / 7 / 4 | [Student](../../backend/src/models/student.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |
| `teachers` | ตัวตนอาจารย์/สถานะ Head; **KEEP** | 16 / 1 / 0 / 2 / 2 | [Teacher](../../backend/src/models/teacher.model.js); [coopClassAdvisor.service.js](../../backend/src/services/coopClassAdvisor.service.js) |

### Authentication and Authorization

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `admin_account_controls` | เปิดปิดบัญชี/เพิกถอน session ข้าม role; **SHARED SERVICE** | 7 / 1 / 0 / 2 / 1 | [AdminAccountControl](../../backend/src/models/adminAccountControl.model.js); [adminAccountAccess.service.js](../../backend/src/services/adminAccountAccess.service.js) |
| `company_access_tokens` | ยืนยันประกาศของบริษัท; **KEEP** | 10 / 1 / 2 / 6 / 4 | [CompanyAccessToken](../../backend/src/models/companyAccessToken.model.js); [companyManagementSession.service.js](../../backend/src/services/companyManagementSession.service.js) |
| `coop_prerequisite_catalog_grants` | explicit grant ต่อ staff/หลักสูตร; **SHARED SERVICE** | 7 / 1 / 2 / 4 / 2 | [CoopPrerequisiteCatalogGrant](../../backend/src/models/coopPrerequisiteCatalogGrant.model.js); [coopPrerequisiteCatalog.service.js](../../backend/src/services/coopPrerequisiteCatalog.service.js) |
| `f05_staff_permissions` | explicit grants ลบ/ถอน directory; **SHARED SERVICE** | 6 / 1 / 2 / 5 / 1 | [F05StaffPermission](../../backend/src/models/f05StaffPermission.model.js); [f05MutationAccess.js](../../backend/src/services/f05MutationAccess.js) |
| `google_auth_requests` | OAuth challenge/nonce lifecycle; **KEEP** | 7 / 1 / 0 / 1 / 2 | [GoogleAuthRequest](../../backend/src/models/googleAuthRequest.model.js); [googleAuth.service.js](../../backend/src/services/googleAuth.service.js) |
| `google_identities` | verified subject mapping; **KEEP** | 8 / 1 / 3 / 6 / 5 | [GoogleIdentity](../../backend/src/models/googleIdentity.model.js); [googleAuth.service.js](../../backend/src/services/googleAuth.service.js) |
| `internship_review_tokens` | สิทธิ์ Mentor พิจารณารายสัปดาห์; **KEEP** | 9 / 1 / 2 / 4 / 2 | [InternshipReviewToken](../../backend/src/models/internshipReviewToken.model.js); [internshipLog.service.js](../../backend/src/services/internshipLog.service.js) |
| `mentor_tokens` | verification capability ของ Mentor; **KEEP** | 7 / 1 / 1 / 3 / 2 | [MentorToken](../../backend/src/models/mentorToken.model.js); [mentorToken.service.js](../../backend/src/services/mentorToken.service.js) |
| `super_admins` | admin identity/membership และ explicit permissions; **SHARED SERVICE** | 12 / 1 / 1 / 6 / 3 | [SuperAdmin](../../backend/src/models/superAdmin.model.js); [f05MutationReadiness.js](../../backend/src/services/f05MutationReadiness.js) |
| `supervision_tokens` | capability ยืนยันนัดหมาย; **KEEP** | 8 / 1 / 1 / 3 / 3 | [SupervisionToken](../../backend/src/models/supervisionToken.model.js); [supervision.service.js](../../backend/src/services/supervision.service.js) |

### Student Profile

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `student_addresses` | ที่อยู่ปัจจุบัน/ทะเบียนบ้าน; **KEEP** | 12 / 1 / 1 / 5 / 2 | [StudentAddress](../../backend/src/models/studentProfileAggregate.schema.js); [studentProfileAggregate.service.js](../../backend/src/services/studentProfileAggregate.service.js) |
| `student_close_friends` | ข้อมูลผู้ติดต่อใกล้ชิด; **KEEP** | 10 / 1 / 1 / 3 / 2 | [StudentCloseFriend](../../backend/src/models/studentProfileAggregate.schema.js); [studentProfileAggregate.service.js](../../backend/src/services/studentProfileAggregate.service.js) |
| `student_education_records` | ประวัติการศึกษา; **KEEP** | 12 / 1 / 1 / 7 / 2 | [StudentEducationRecord](../../backend/src/models/studentProfileAggregate.schema.js); [studentProfileAggregate.service.js](../../backend/src/services/studentProfileAggregate.service.js) |
| `student_files` | ไฟล์และ metadata เจ้าของ; **KEEP** | 18 / 1 / 2 / 10 / 7 | [StudentFile](../../backend/src/models/studentFile.model.js); [studentCoopProject.service.js](../../backend/src/services/studentCoopProject.service.js) |
| `student_profiles` | ข้อมูลประวัติหลัก; **KEEP** | 53 / 1 / 1 / 11 / 2 | [StudentProfile](../../backend/src/models/studentProfile.model.js); [googleStudentProfile.service.js](../../backend/src/services/googleStudentProfile.service.js) |
| `student_skills` | ทักษะและระดับ; **KEEP** | 8 / 1 / 1 / 5 / 2 | [StudentSkill](../../backend/src/models/studentProfileAggregate.schema.js); [jobMatchingExplanation.service.js](../../backend/src/services/jobMatchingExplanation.service.js) |
| `student_training_records` | ประวัติการอบรม; **KEEP** | 9 / 1 / 1 / 3 / 2 | [StudentTrainingRecord](../../backend/src/models/studentProfileAggregate.schema.js); [studentProfileValidation.js](../../backend/src/services/studentProfileValidation.js) |

### Company and Recruitment

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `companies` | ทะเบียนสถานประกอบการ/สถานะ archive; **KEEP** | 15 / 1 / 0 / 1 / 4 | [Company](../../backend/src/models/company.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |
| `job_posting_reviews` | review ของประกาศ/ผู้ตัดสินใจจริง; **KEEP** | 9 / 1 / 3 / 7 / 3 | [JobPostingReview](../../backend/src/models/jobPostingReview.model.js); [jobReview.service.js](../../backend/src/services/jobReview.service.js) |
| `job_posting_work_modes` | รูปแบบปฏิบัติงานต่อประกาศ; **KEEP** | 5 / 1 / 1 / 3 / 3 | [JobPostingWorkMode](../../backend/src/models/jobPostingWorkMode.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |
| `job_postings` | ประกาศและ publication lifecycle; **KEEP** | 19 / 1 / 2 / 7 / 4 | [JobPosting](../../backend/src/models/jobPosting.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |
| `job_submissions` | ชุดประกาศร่วม/verification lifecycle; **KEEP** | 11 / 1 / 1 / 3 / 2 | [JobSubmission](../../backend/src/models/jobSubmission.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |

### Cooperative Education

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `company_evaluations` | S12 แบบประเมินสถานประกอบการ; **KEEP** | 11 / 1 / 2 / 5 / 2 | [CompanyEvaluation](../../backend/src/models/companyEvaluation.model.js); [companyEvaluation.service.js](../../backend/src/services/companyEvaluation.service.js) |
| `company_recommendation_reviews` | S19 การพิจารณาความยินยอมเผยแพร่; **KEEP** | 8 / 1 / 3 / 8 / 4 | [CompanyRecommendationReview](../../backend/src/models/companyRecommendationReview.model.js); [companyRecommendation.service.js](../../backend/src/services/companyRecommendation.service.js) |
| `company_recommendations` | S19 ความคิดเห็นเจ้าของ placement; **KEEP** | 13 / 1 / 2 / 9 / 3 | [CompanyRecommendation](../../backend/src/models/companyRecommendation.model.js); [companyRecommendation.service.js](../../backend/src/services/companyRecommendation.service.js) |
| `company_response_history` | ประวัติตอบรับ/ปฏิเสธของบริษัท; **KEEP** | 12 / 1 / 4 / 7 / 2 | [CompanyResponseHistory](../../backend/src/models/companyResponseHistory.model.js); [staffDocuments.service.js](../../backend/src/services/staffDocuments.service.js) |
| `company_responses` | ผลตอบรับคำร้องปัจจุบัน; **KEEP** | 11 / 1 / 4 / 6 / 2 | [CompanyResponse](../../backend/src/models/companyResponse.model.js); [staffDocuments.service.js](../../backend/src/services/staffDocuments.service.js) |
| `coop_academic_periods` | ภาค/ปีการศึกษากลาง; **KEEP** | 3 / 1 / 0 / 2 / 2 | [CoopAcademicPeriod](../../backend/src/models/coopAcademicPeriod.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |
| `coop_activities` | ปฏิทินกิจกรรมสหกิจศึกษา; **KEEP** | 20 / 1 / 2 / 11 / 4 | [CoopActivity](../../backend/src/models/coopActivity.model.js); [coopActivity.service.js](../../backend/src/services/coopActivity.service.js) |
| `coop_activity_history` | ประวัติการเปลี่ยนกิจกรรม; **KEEP** | 9 / 1 / 2 / 5 / 2 | [CoopActivityHistory](../../backend/src/models/coopActivityHistory.model.js); [coopActivity.service.js](../../backend/src/services/coopActivity.service.js) |
| `coop_document_revisions` | รุ่นเอกสารและ frozen snapshot; **KEEP** | 13 / 1 / 2 / 5 / 2 | [CoopDocumentRevision](../../backend/src/models/coopDocumentRevision.model.js); [staffDocuments.service.js](../../backend/src/services/staffDocuments.service.js) |
| `coop_documents` | เอกสารคำร้องปัจจุบัน; **KEEP** | 16 / 1 / 3 / 9 / 3 | [CoopDocument](../../backend/src/models/coopDocument.model.js); [staffDocuments.service.js](../../backend/src/services/staffDocuments.service.js) |
| `coop_prerequisite_catalog_courses` | รายวิชา prerequisite ต่อหลักสูตร; **KEEP** | 11 / 1 / 2 / 4 / 2 | [CoopPrerequisiteCatalogCourse](../../backend/src/models/coopPrerequisiteCatalogCourse.model.js); [coopPrerequisiteCatalog.service.js](../../backend/src/services/coopPrerequisiteCatalog.service.js) |
| `coop_prerequisite_catalog_programs` | หลักสูตร IT/INE ของ catalog; **KEEP** | 4 / 1 / 0 / 2 / 1 | [CoopPrerequisiteCatalogProgram](../../backend/src/models/coopPrerequisiteCatalogProgram.model.js); [coopPrerequisiteCatalog.service.js](../../backend/src/services/coopPrerequisiteCatalog.service.js) |
| `coop_request_academic_history` | append-only การเปลี่ยนสถานะการศึกษา; **KEEP** | 13 / 1 / 3 / 5 / 3 | [CoopRequestAcademicHistory](../../backend/src/models/coopRequestAcademicHistory.model.js); [coopAcademic.service.js](../../backend/src/services/coopAcademic.service.js) |
| `coop_request_academic_states` | สถานะการศึกษาปัจจุบัน; **KEEP** | 4 / 1 / 1 / 3 / 1 | [CoopRequestAcademicState](../../backend/src/models/coopRequestAcademicState.model.js); [coopAcademic.service.js](../../backend/src/services/coopAcademic.service.js) |
| `coop_request_delivery_methods` | ช่องทางจัดส่งเอกสารคำร้อง; **KEEP** | 5 / 1 / 1 / 2 / 2 | [CoopRequestDeliveryMethod](../../backend/src/models/coopRequestDeliveryMethod.model.js); [roleWorkflow.service.js](../../backend/src/services/roleWorkflow.service.js) |
| `coop_request_prerequisite_courses` | snapshot รายวิชา ณ คำร้อง; **KEEP** | 10 / 1 / 1 / 4 / 2 | [CoopRequestPrerequisiteCourse](../../backend/src/models/coopRequestPrerequisiteCourse.model.js); [coopAcademic.service.js](../../backend/src/services/coopAcademic.service.js) |
| `coop_request_reviews` | business review/ผู้ตัดสินใจจริง; **KEEP** | 11 / 1 / 4 / 8 / 2 | [CoopRequestReview](../../backend/src/models/coopRequestReview.model.js); [coopRequestReview.compat.js](../../backend/src/services/coopRequestReview.compat.js) |
| `coop_requests` | คำร้องและ placement ต้นทาง; **KEEP** | 19 / 1 / 4 / 5 / 6 | [CoopRequest](../../backend/src/models/coopRequest.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |
| `coop_work_locations` | S20 สถานที่ปฏิบัติงานโดยเจ้าของ; **KEEP** | 7 / 1 / 1 / 7 / 2 | [CoopWorkLocation](../../backend/src/models/coopWorkLocation.model.js); [placementCandidateSchema.js](../../backend/src/services/placementCandidateSchema.js) |

### Internship

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `internship_daily_logs` | บันทึกรายวัน/วันหยุด; **KEEP** | 13 / 1 / 1 / 7 / 2 | [InternshipDailyLog](../../backend/src/models/internshipDailyLog.model.js); [internshipLog.service.js](../../backend/src/services/internshipLog.service.js) |
| `internship_week_events` | ประวัติ submit/review รายสัปดาห์; **KEEP** | 10 / 1 / 2 / 9 / 2 | [InternshipWeekEvent](../../backend/src/models/internshipWeekEvent.model.js); [internshipLog.service.js](../../backend/src/services/internshipLog.service.js) |
| `internship_weeks` | ชุดรายสัปดาห์และ snapshot; **KEEP** | 11 / 1 / 2 / 9 / 2 | [InternshipWeek](../../backend/src/models/internshipWeek.model.js); [internshipLog.service.js](../../backend/src/services/internshipLog.service.js) |

### Project and Examination

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `coop_project_advisor_requests` | คำขอและการตัดสินใจอาจารย์โครงการ; **KEEP** | 12 / 1 / 3 / 6 / 4 | [CoopProjectAdvisorRequest](../../backend/src/models/coopProjectAdvisorRequest.model.js); [coopProjectAdvisor.service.js](../../backend/src/services/coopProjectAdvisor.service.js) |
| `coop_project_links` | ลิงก์เอกสารโครงการของนักศึกษา; **KEEP** | 6 / 1 / 1 / 5 / 1 | [CoopProjectLink](../../backend/src/models/coopProjectLink.model.js); [studentProjectLinks.service.js](../../backend/src/services/studentProjectLinks.service.js) |
| `coop_projects` | ข้อมูลโครงการสหกิจศึกษา; **KEEP** | 5 / 1 / 1 / 3 / 2 | [CoopProject](../../backend/src/models/coopProject.model.js); [coopProjectAdvisor.service.js](../../backend/src/services/coopProjectAdvisor.service.js) |
| `coop_topic_documents` | เอกสารสอบหัวข้อโครงการ; **KEEP** | 15 / 1 / 1 / 10 / 3 | [CoopTopicDocument](../../backend/src/models/coopTopicDocument.model.js); [coopTopicExam.service.js](../../backend/src/services/coopTopicExam.service.js) |
| `coop_topic_exam_committee_members` | กรรมการต่อการสอบ; **KEEP** | 7 / 1 / 2 / 4 / 3 | [CoopTopicExamCommitteeMember](../../backend/src/models/coopTopicExamCommitteeMember.model.js); [coopTopicExam.service.js](../../backend/src/services/coopTopicExam.service.js) |
| `coop_topic_exam_history` | revision history ตารางสอบ; **KEEP** | 6 / 1 / 1 / 3 / 2 | [CoopTopicExamHistory](../../backend/src/models/coopTopicExamHistory.model.js); [coopTopicExam.service.js](../../backend/src/services/coopTopicExam.service.js) |
| `coop_topic_exams` | ตารางสอบและสถานะ; **KEEP** | 17 / 1 / 2 / 10 / 3 | [CoopTopicExam](../../backend/src/models/coopTopicExam.model.js); [coopTopicExam.service.js](../../backend/src/services/coopTopicExam.service.js) |

### Supervision

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `supervision_appointments` | นัดหมายการนิเทศ; **KEEP** | 15 / 1 / 6 / 13 / 3 | [SupervisionAppointment](../../backend/src/models/supervisionAppointment.model.js); [staffTeachers.service.js](../../backend/src/services/staffTeachers.service.js) |
| `supervision_events` | ประวัตินัดหมาย/การตอบยืนยัน; **KEEP** | 9 / 1 / 2 / 5 / 2 | [SupervisionEvent](../../backend/src/models/supervisionEvent.model.js); [supervision.service.js](../../backend/src/services/supervision.service.js) |
| `supervision_images` | หลักฐานภาพผลนิเทศ; **KEEP** | 7 / 1 / 1 / 4 / 3 | [SupervisionImage](../../backend/src/models/supervisionImage.model.js); [supervisionResult.service.js](../../backend/src/services/supervisionResult.service.js) |
| `supervision_result_revisions` | snapshot ผลนิเทศแต่ละรุ่น; **KEEP** | 7 / 1 / 2 / 4 / 2 | [SupervisionResultRevision](../../backend/src/models/supervisionResultRevision.model.js); [supervisionResult.service.js](../../backend/src/services/supervisionResult.service.js) |
| `supervision_results` | ผลนิเทศ/ผู้ยืนยันจริง; **KEEP** | 16 / 1 / 4 / 14 / 2 | [SupervisionResult](../../backend/src/models/supervisionResult.model.js); [staffTeachers.service.js](../../backend/src/services/staffTeachers.service.js) |

### Audit and Settings

| Table | หน้าที่ / Classification | Columns / PK / FK / Constraints / Indexes | Model / Source reference |
|---|---|---|---|
| `admin_audit_logs` | ประวัติการจัดการโดย Super Admin; **SHARED SERVICE** | 7 / 1 / 1 / 2 / 2 | [AdminAuditLog](../../backend/src/models/adminAuditLog.model.js); [companyDirectory.service.js](../../backend/src/services/companyDirectory.service.js) |
| `f05_mutation_audits` | receipt ลบ/ถอน F05 และ request replay; **SHARED SERVICE** | 12 / 1 / 2 / 8 / 3 | [F05MutationAudit](../../backend/src/models/f05MutationAudit.model.js); [f05Mutation.service.js](../../backend/src/services/f05Mutation.service.js) |
| `staff_account_audit_logs` | staff จัดการ Teacher/retention history; **SHARED SERVICE** | 11 / 1 / 1 / 3 / 3 | [StaffAccountAuditLog](../../backend/src/models/staffAccountAuditLog.model.js); [staffTeacherAudit.service.js](../../backend/src/services/staffTeacherAudit.service.js) |
| `staff_teacher_retention_clearances` | หลักฐานอนุมัติ retention ไม่ใช่ audit ทั่วไป; **KEEP** | 10 / 1 / 1 / 3 / 2 | [StaffTeacherRetentionClearance](../../backend/src/models/staffTeacherRetentionClearance.model.js); [staffTeacherAudit.service.js](../../backend/src/services/staffTeacherAudit.service.js) |
| `system_settings` | ค่าระบบที่อนุญาตให้จัดการ; **KEEP** | 6 / 1 / 1 / 3 / 1 | [SystemSetting](../../backend/src/models/systemSetting.model.js); [superAdmin.service.js](../../backend/src/services/superAdmin.service.js) |

## Global theme and design tokens

ใช้ Branding เดิม **CWIE-IT CoopConnect / ระบบจัดการสหกิจศึกษา**, โลโก้เดิม, Noto Sans Thai UI และ TH Sarabun New สำหรับเอกสาร.
ไม่สร้าง theme/framework ใหม่. `main.css` เป็น shared token source; `teacher_design`, `department_head`, `staff_workspace` ใช้ aliases ตาม role,
`student_coop` ใช้ danger aliases เดิมที่เชื่อม shared palette. ขนาด/spacing/layout role เดิมคงไว้.

| Purpose | Shared tokens |
|---|---|
| Primary/View/Edit | --color-primary (#1450a3), --color-primary-hover, --action-primary |
| Approve/Success | --color-success (#166534), --color-success-soft, --action-success |
| Delete/Reject/Danger | --color-danger (#b91c1c), --color-danger-hover, --color-danger-soft, --action-danger |
| Withdraw/Warning | --color-warning (#92400e), --color-warning-soft, --action-warning |
| Disabled | --color-disabled, --color-disabled-surface |
| Surfaces/Text | --bg, --surface/--white, --border, --text, --muted/--secondary |
| Typography | existing --app-font-family/--font-ui/--font-document, --ui-text-*; --font-body/--font-size-* aliases |
| Spacing/Radius | --space-1/2/3/4/6; --radius-sm/md/lg |
| Shadow/Interaction | existing --shadow-sm/md, --focus-ring, --hover-surface |

Shared Feedback ใช้ palette tokens; Confirmation รองรับ primary/success/danger/warning ผ่าน existing variant option ทุก role.
Default intent เดิมคงไว้: Teacher/Head/Staff primary, role อื่น danger.
Existing F05 withdraw ยังคง explicit danger variant ตาม UX เดิม; ไม่เปลี่ยน caller ที่เพิ่งแก้หรืออ้างว่า semantic migration ครบทุกปุ่ม.
Disabled/loading/focus และ role-specific styles เดิมยังใช้; ไม่เปลี่ยน font sizes หรือ responsive geometry.
Legacy literals ที่อยู่นอกจุดซ้ำที่ตรวจพบไม่ได้ Rewrite ทั้ง repository.

## Role templates and shared components

Student, Teacher, Department Staff, Department Head, Super Admin, External Company และ Mentor คง HTML/page entry/routes/sidebar/menu/navigation/dashboard ของตน.
ใช้ Shared Styles/Services ร่วมกัน ไม่รวมเป็น dashboard template เดียว. F05 table/modal refinements,
S12/S19 single-page recommendation UX, S11/S20 tabs/forms และ Draft/Session contracts คงอยู่.
ไม่ซ่อนทั้งฟอร์มเพราะยังไม่ eligible: ใช้ visible form/disabled action พร้อมเหตุผล และ Backend ตรวจจริงตาม existing implementations.

| UI responsibility | Existing component / การใช้จริง |
|---|---|
| Buttons/Inputs/Filters/Grid/Pagination | coopWorkspaceUi.workspaceUi; ใช้ต่อผ่าน companyDirectoryUi และ workspaces เดิม |
| Data Tables | teacherListView.createTeacherTable / appendTeacherTableRow; F05 คง scoped colgroups/classes |
| Summary Cards/Badges/Empty/Loading States | companyDirectoryUi.stack/badge/state และ companyDirectory.js เดิม |
| Icons | organizationUi.organizationIcon → existing staffIcon; ไม่เพิ่ม icon framework |
| Content Modal/Confirm/Toast/Busy | ui/feedback.js และ workspaceUi.modal; ใช้ token palette และ variant เดิมเพิ่ม warning |
| Action Menu | coop workspace floating/body portal utilities เดิม; ไม่เปลี่ยน geometry/keyboard/focus |

ไม่มีการย้าย HTML เมนู/Workflow หรือสร้าง library ใหม่.
ไม่มีการอ้างว่านำทุกหน้ามาใช้ component ใหม่ทั้งหมด; รอบนี้ reuse existing integration และปรับ Shared CSS/Feedback ในจุดร่วมจริง.

## Definition of Done / validation / activation

- Source และ callers ที่แก้เชื่อมครบภายใน Requirement; API payloads, RBAC outcomes, historical storage และ role templates คง contract.
- ถ้าต้องเปลี่ยน schema ต้องมี Forward/Apply/Postflight ที่รักษาข้อมูล และแสดง Pending Activation จนผู้ใช้ Apply; รอบนี้ไม่มี DDL.
- ตรวจ syntax JS 9 files ด้วย `node --check` ได้ exit 0; parse CSS 6 files ด้วย PostCSS ที่ติดตั้งอยู่แล้วได้ exit 0. เป็น syntax/static evidence เท่านั้น ไม่ใช่ behavior/browser tests.
- ตรวจ Git diff/UTF-8/scope ก่อนจบ; รายงานผลจริงใน Current Handoff แยกจากประวัติ.
- **Tests: NOT RUN — USER-OWNED TESTING.** ไม่มี Unit/Integration/E2E/API/Database Mutation tests, Browser Automation, build หรือ health checks.
- User Manual Acceptance: F05 impact/delete/archive/withdraw/replay/permission revocation/audit atomicity, Staff Teacher Account audit, Admin account/permission audit;
Theme/Confirmation variants ของแต่ละ role/keyboard/focus/responsive และ regression F05/S12/S19/S11/S20.
ใช้ Checklist เดิมตามงาน ไม่สร้างผลรับรองหรือ Test Cases จำนวนมากใหม่.
- **Remaining Issues:** Project Skill write permission; incomplete live definition inspection; runtime/visual/concurrency/rollback ยังรอผู้ใช้.
- **Pending Decisions:** ไม่มีนโยบายมหาวิทยาลัยใหม่ที่ต้องเดา. Physical audit consolidation เป็นข้อเสนออนาคต ไม่ใช่งาน Activation รอบนี้.
- **NEXT TASK:** ติดตั้ง Project Skill ข้อความด้านล่างเมื่อเขียนได้, ผู้ใช้ตรวจ runtime/manual acceptance ของส่วนที่เปลี่ยน; แก้เฉพาะผลที่ยืนยัน ไม่เริ่ม Week 3.

## Pending Activation — Project Skill replacement

เครื่องมือปฏิเสธการเขียน `.agents/skills/fitm-intern-workflow/SKILL.md` (protected/read-only path);
AGENTS/README/Current Handoff ใช้ข้อตกลงใหม่แล้วตามคำสั่งผู้ใช้ซึ่งมีลำดับสูงกว่า Skill เดิม.
ข้อความด้านล่าง **เตรียมแล้วแต่ยังไม่ได้ติดตั้ง**; เก็บไว้ในเอกสารกลางนี้แทนการสร้างไฟล์ Skill ซ้ำหรือข้ามสิทธิ์:

```markdown
---
name: fitm-intern-workflow
description: Implement scoped FITM-INTERN changes with existing architecture, shared services and theme; validate changed source, maintain continuity, and hand off activation and manual acceptance to the user. Use for FITM-INTERN, not unrelated repositories or global configuration.
---

# FITM-INTERN Workflow

ข้อตกลง 30 พฤศจิกายน 2026 (Asia/Bangkok) แทนข้อจำกัดเดิมเฉพาะ Static/Syntax, Schema/Migration และลำดับพัฒนา.
ใช้ [AGENTS.md](../../../AGENTS.md) และ [Project Development Standard](../../../docs/architecture/PROJECT_DEVELOPMENT_STANDARD.md).
คำสั่งงานปัจจุบันมาก่อนกฎทั่วไป; ไม่ขยายขอบเขตงาน/สิทธิ์เครื่องมือ.

## Context / continuity
Windows/VS Code/Docker; Vite/HTML/CSS/JS :5173, Node/Express/Sequelize :5000, PostgreSQL16/intern_system.
อ่าน README/Current Handoff เฉพาะส่วนปัจจุบัน; Source เป็นหลักฐานพฤติกรรมจริง. ใช้ Audit เดิม ไม่ Full Audit ซ้ำ.
รักษา Unified Login/OAuth/Identity, Session/JWT/Remember Me/cross-tab/Drafts, Branding และ Role Templates เดิม.
รักษา Student → advisor_review → department_head_review → approved, students.advisor_teacher_id,
Catalog IT/INE, Academic Eligibility/Original Snapshot/Latest State/append-only History/Revision และ live RBAC.
Approval ไม่ใช่ Academic Certification; ไม่เดานโยบายมหาวิทยาลัย.

## Execute within scope
Requirement → Design → Implementation → Activation → Manual Acceptance → Final Fix.
ไม่ถาม technical clarification/confirmation งานที่อนุญาตแล้ว; ทำ Source/Integration ให้ครบ.
แก้ Models/Schema/API/Permission ที่จำเป็นได้ ไม่หยุดเพียงเพราะโครงสร้างเดิมไม่รองรับ.
ใช้ Architecture/Shared Permission/Audit/CRUD/Theme/Components เดิมก่อนเพิ่มระบบ; ไม่ Rewrite/refactor นอกงาน.
อ่าน git status/HEAD/relevant diff และรักษางานค้าง. ไม่ Reset/Restore/Stash/Clean/Commit/Push/แก้ Secrets/สร้าง Actor หรือ Auto Grant.
ไม่ข้ามสิทธิ์; ถูกปฏิเสธให้บันทึกเฉพาะขั้นตอนแล้วทำงานอิสระต่อ ไม่ขอซ้ำ/เปลี่ยนช่องทางเพื่อข้ามระบบ.

## Schema / data
ตรวจ Live Schema แบบ Read-only ผ่าน Docker; หากปฏิเสธใช้ Models/Associations/SQL/Audit ต่อพร้อมข้อจำกัด.
Models/Integrity คือ Source Contract; เปลี่ยนที่จำเป็นได้ด้วย Forward SQL ใหม่พร้อม Target/Preflight/Apply/Postflight.
ไม่แก้ Migration ที่ Apply แล้ว. ผู้ใช้ Apply จริงเอง; ทำ Source ต่อระหว่างรอและระบุ Pending Activation.
ไม่มี Reset/Drop/Truncate/Volume deletion/Startup sync/alter หรือใช้ runner/init จากประวัติ.
รักษา F05 a.attname::text และ CRLF normalization; ไม่ปลด FK/Constraints/Authorization เพื่อให้ CRUD ผ่าน.
Hard Delete เมื่อไม่มีประวัติสำคัญ; Archive ตามธุรกิจ. ไม่ Block จาก Expired Tokens/Audit Metadata โดยอัตโนมัติ.

## Static / manual acceptance
ตรวจ Source/Static/Syntax เฉพาะไฟล์ที่แก้ได้โดยไม่ขอซ้ำ; อ่าน scripts ปัจจุบันก่อน.
Tests/Browser Automation/build/whole-project lint-typecheck/health ต้องอนุญาตเฉพาะงาน.
ไม่รัน Database Mutation Tests บนข้อมูลจริง. Manual Acceptance เป็นหน้าที่ผู้ใช้; Checklist เดิม 59 กรณีคง PENDING USER RESULTS.
Tests: NOT RUN — USER-OWNED TESTING เมื่อไม่รันทดสอบ; แยก Static/Syntax และผลผู้ใช้/ประวัติพร้อมวันที่ ไม่สร้างผลรับรองเอง.

## Handoff / final
หลังพัฒนาอัปเดต HANDOFF_fitm-intern.md หลักไฟล์เดียวเป็น UTF-8: วันที่ Asia/Bangkok/งาน/สิ่งที่ทำจริง/ไฟล์/
workflow-contracts/tests/ข้อจำกัด/Pending Decisions/Remaining Issues/NEXT TASK. เก็บประวัติ ไม่บันทึกซ้ำเมื่องานไม่เปลี่ยน.
README เมื่อ usage/architecture เปลี่ยน; Skill เมื่อ agreement เปลี่ยน. ไม่สร้างรายงานซ้ำหรือ Source dump.
ตรวจ Diff/Git/UTF-8/Static-Syntax เฉพาะไฟล์แก้ก่อนจบ.
Final ภาษาไทยสั้น: UPDATED FILES + Git ก่อน/หลัง, RULES APPLIED, NOT MODIFIED, TESTS,
PENDING DECISIONS / BLOCKERS, NEXT TASK. แยก Implemented/Reviewed/Planned/Pending Activation; ไม่ถามปิดท้าย/เริ่มงานถัดไปเอง.
```

