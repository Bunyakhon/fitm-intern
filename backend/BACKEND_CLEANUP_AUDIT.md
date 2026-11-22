# Complete Backend File Audit & Safe Source Cleanup — FITM-INTERN

อัปเดต: **22 พฤศจิกายน 2026 (Asia/Bangkok)**. Repository `Bunyakhon/fitm-intern`. Local Working Tree เป็นข้อมูลหลัก; ตรวจ GitHub `main` ก่อนสร้าง Local Inventory.

## ผลงานและขอบเขตหลักฐาน

- ลบไฟล์จริง **0 ไฟล์**: ไม่พบไฟล์ที่มีหลักฐานเพียงพอให้เป็น DELETE. นำ Dead Require Bindings ออก **2 จุด** โดยคงการโหลด Module เดิม/Export/Feature logic/Permissions ทุกจุด.
- แก้ `backend/src/services/coopTopicExam.service.js:1`: ลบเฉพาะ `QueryTypes` ที่ไม่มี usage; `Op`, `Transaction` และ Sequelize module load ยังอยู่.
- แก้ `backend/src/services/superAdmin.service.js:4`: ลบเฉพาะ `assertAccountAccess` ที่ไม่ได้ถูกเรียกในไฟล์นี้; คง `accountControl`, ตัวโมดูล, exported guard และ callers อื่นทั้งหมด. ไม่ได้ลบ/ลด Authorization check ที่ทำงานอยู่.
- เพิ่มรายงานนี้ และอัปเดต Current Handoff ตามขอบเขตที่อนุญาต; **ไม่แก้ Frontend/README/Docker/Root Config**.
- Source/Config/SQL/Markdown/PowerShell text **274 ไฟล์**อ่านเนื้อหาสำหรับ Reference/Symbol/CLI/SQL/Export analysis. Font binaries **8 ไฟล์**ตรวจ Metadata/ความเหมือน; `.env` ตรวจเฉพาะ Metadata ไม่อ่านค่า. Third-party packages ตรวจ Path/สถานะตามข้อยกเว้น ไม่อ่าน Source ทุกไฟล์.
- แยก Full-text Inventory/Reference Scan/Targeted Source Review ออกจาก Runtime/SQL evidence. Text/Regex graph ไม่พิสูจน์ทุก Dynamic branch หรือความเทียบเท่าของฟังก์ชัน; เก็บ REVIEW เมื่อเจตนาเลิกใช้ไม่ชัด. ไม่อ้างว่าได้ทดสอบ API/ฐานข้อมูลหรืออ่าน Package Source ทุกไฟล์.

**Tests: NOT RUN — USER-OWNED TESTING.** ไม่รัน Tests, Build, Lint, Typecheck, Syntax Checks, Browser Automation, Health Checks, App/CLI imports, Docker, Database/Seeder/Cleanup/Provisioning scripts หรือ SQL. ทำ Source/Filesystem/Git reads และเขียน Source/Documentation ภายในขอบเขตเท่านั้น. ผลทดสอบ/DB maintenance ใน Handoff เก่าเป็นประวัติ ไม่ใช่ผลใหม่.

## GitHub Comparison / Baseline / Counts

- GitHub recursive Tree อ่านครบ (`truncated=false`): Backend **282 files**, repository 930 files; Snapshot `b491653830d5e36c83408b586d184d1e9c20f3f5` ตรง Local HEAD และ `origin/main`.
- เปรียบเทียบ Index blob identities ของ Backend กับ GitHub Snapshot ตรงครบ 282 Paths; differences=0. ไม่ Fetch/Pull/Restore/Checkout มาทับ Local. Source table ด้านล่างแสดงทุก Remote Backend path; Local-only source คือ ignored `backend/.env`.
- Baseline ของงานนี้มีงาน Frontend เดิม **2 Modified / 3 Deleted / 1 Untracked**, Backend/Handoff สะอาด. ไม่ยก Baseline รุ่นเก่าใน Handoff มาแทน Git ปัจจุบัน.

```text
 M frontend/src/auth/googleSession.js
 D frontend/src/pages/departmentHeadLogin.js
 D frontend/src/pages/staffLogin.js
 M frontend/src/pages/studentProfileWorkspace.js
 D frontend/src/pages/teacherLogin.js
?? frontend/FRONTEND_CLEANUP_AUDIT.md
```

| กลุ่ม | ก่อน | ลบจริง | หลัง |
| --- | ---: | ---: | ---: |
| Backend Source/Config/Test/SQL/Fonts/Docs/local environment | 283 | 0 | 284 (เพิ่มรายงาน 1) |
| Backend node_modules / nested install outputs | 5,230 | 0 | 5,230 |
| Local backend/storage files | 0 | 0 | 0 |
| Generated outside node_modules | 0 | 0 | 0 |
| **Backend files รวม** | **5,513** | **0** | **5,514** |

Before Source/Config/Assets size: **3,057,094 bytes**. Handoff อยู่ Repository Root จึงไม่นับใน Backend counts. Runtime Docker Storage/Database counts **NOT READ**; Local directory ที่ว่างไม่ใช่หลักฐานว่า Docker volume หรือฐานข้อมูลไม่มีข้อมูล.

## Runtime / CLI / Dynamic Dependency Graph

เริ่มจาก `backend/src/app.js`: Text graph พบ **200 reachable source/asset paths**, 711 require/workflow/model/font edges (รวม Edge ซ้ำต่างชนิด). Controller/Router/Middleware/Validator และ Service ของระบบหลักเชื่อมจาก Runtime root; Service files ที่ไม่อยู่ Runtime graph มีเพียง `superAdmin.test.js` / `teacherAdminGrant.test.js` ซึ่งเป็น Test roots.

```text
src/app.js -> mounted Routes / router factories -> Controllers / service factories
           -> Services / validators / middleware -> Models -> shared config/database.js
models/index.js -> every *.model.js -> profile aggregate factories -> associate(db)
                -> schemaIntegrity -> current PostgreSQL integrity definitions
package.json / explicit CLI / PowerShell / documented deployment -> tooling & preparation SQL
documentFonts -> dynamic WOFF2 filename array -> backend font assets
```

- Model Registry **53 `*.model.js` files** โหลดด้วย `fs.readdirSync` + `require(path.join(__dirname,file))`; ห้ามถือว่า Model เป็น Dead Code เพราะไม่มี literal require. Registry ยังเรียก `registerStudentProfileAggregate`, factories/schema และ `associate(db)` ของแต่ละ Model.
- พบ Association declarations **94 รายการจาก Source**; เก็บ Models/Associations/Indexes/Constraints/Integrity เดิมครบ. ไม่ยืนยัน Catalog หรือ DB constraints ด้วย SQL.
- `app.js` ใช้ authenticate แล้ว listen; ไม่มีการเพิ่ม sync/alter/init/reset ระหว่าง Startup. CLI ของ initialize.js และ npm scripts เป็น Roots ที่ต้องเก็บ แต่ไม่ได้รับอนุญาตให้รันในงานนี้.
- Static local `require()` ที่สแกน resolve ได้ ไม่มี Missing module candidate ที่พบ. Dynamic registries/Model factories/Test loaders พิจารณาแยก; ไม่อ้างว่าครอบคลุมทุกค่าที่สร้างแบบ Dynamic.
- Factory exports ที่ถูกเรียกภายในไฟล์, callbacks, route registration และ `require.main`/direct CLI invocation ไม่ใช่ unused เพียงเพราะไม่มี Frontend caller.

Metadata/Documentation references ที่ยังไม่แก้:

- `backend/package.json` มี `main: index.js` แต่ Before Inventory ไม่มี `backend/index.js`. Startup scripts ใช้ `src/app.js` โดยตรง จึงไม่ใช่ Missing Startup require ที่พบ; เก็บ Package Metadata เดิมและรายงานไว้สำหรับผู้ดูแลตัดสินใจเรื่อง package entry contract.
- `backend/scripts/googleOAuthDiagnostic.README.md` อ้างคำสั่งทดสอบ `backend/test/googleOAuthDiagnostic.test.js` และ `backend/test/googleToken.test.js` ซึ่งไม่มีใน Source Inventory ปัจจุบัน. เป็น Stale Documentation reference; ไม่สร้าง Test files/เดาชื่อใหม่หรือรันคำสั่งตามประวัติ. Diagnostic CLI และ Frontend Diagnostic page ยังมีอยู่จึงคงเครื่องมือจริงไว้.

| Dynamic require source | Line | Expression / scope |
| --- | ---: | --- |
| `backend/src/models/index.js` | 24 | `path.join(__dirname, file)` |
| `backend/src/seeders/accountPreparation.js` | 56 | ``../models/${filename}.model`)(sequelize` |
| `backend/src/seeders/assignTeacherAdmin.js` | 130 | ``../models/${file}.model`)(db` |
| `backend/src/seeders/assignTeacherAdmin.test.js` | 124 | ``../models/${file}.model`)(db` |
| `backend/src/seeders/teacherDashboardDemoSafety.js` | 37 | `path.join(folder, file))(sequelize` |
| `backend/src/services/superAdmin.test.js` | 142 | ``../models/${file}.model`)(db` |
| `backend/src/services/teacherAdminGrant.test.js` | 39 | ``../models/${file}.model`)(db` |
| `backend/test/companyJobFixes.test.js` | 16 | `name` |
| `backend/test/mentorVerificationEmail.test.js` | 16 | `name) { if (Object.hasOwn(dependencies, name)` |
| `backend/test/phase1.test.js` | 16 | `name` |
| `backend/test/phase1.test.js` | 18 | `name` |

## API / Frontend Dependency Evidence

Frontend consumers เป็น Prefix literals ที่พบใน Source ปัจจุบัน ใช้ยืนยันว่าต้องรักษา API families ไม่ใช่ผล API tests หรือการรับรองทุก Method/Response. กราฟ Router/Controller แยกแสดงใน Inventory; ไม่เปลี่ยน endpoint/body/authorization/error contracts.

| app.js mount | Router expression | Frontend literal consumers |
| --- | --- | --- |
| `/api/auth` (line 66) | `authRoutes)` | `frontend/src/api/auth.api.js`<br>`frontend/src/api/googleAuth.api.js`<br>`frontend/src/auth/studentAuthStorage.js`<br>`frontend/src/pages/index.js`<br>`frontend/src/pages/login.js`<br>`frontend/src/pages/register.js`<br>`frontend/src/pages/student_coop.js` |
| `/api/admin` (line 67) | `require('./routes/superAdmin.routes').createSuperAdminRouter())` | `frontend/src/api/superAdmin.api.js` |
| `/api/student-profile` (line 70) | `studentProfileRoutes)` | `frontend/src/api/studentProfile.api.js` |
| `/api/teachers` (line 73) | `teacherRoutes)` | `frontend/src/api/teacher.api.js`<br>`frontend/src/api/teacherDashboard.api.js`<br>`frontend/src/api/teacherProjectAdvisor.api.js`<br>`frontend/src/api/teacherProjectDocuments.api.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/teacherAccountEditor.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/src/pages/teacherPdfPreview.js` |
| `/api/teachers/dashboard` (line 74) | `require('./routes/teacherDashboard.routes').createTeacherDashboardRouter())` | `frontend/src/api/teacherDashboard.api.js` |
| `/api/teachers/project-documents` (line 75) | `require('./routes/teacherProjectDocuments.routes').createTeacherProjectDocumentsRouter())` | `frontend/src/api/teacherProjectDocuments.api.js`<br>`frontend/src/pages/teacherPdfPreview.js` |
| `/api/mentors` (line 78) | `mentorRoutes)` | `frontend/src/api/mentor.api.js` |
| `/api/mentor-verification` (line 79) | `mentorVerificationRoutes)` | `frontend/src/api/mentorVerification.api.js` |
| `/api/coop-requests` (line 80) | `coopRequestRoutes)` | `frontend/src/api/coopRequest.api.js` |
| `/api/job-submissions` (line 81) | `jobSubmissionRoutes)` | `frontend/src/api/recruitStudent.api.js` |
| `/api/staff/auth` (line 82) | `staffAuthRoutes)` | `frontend/src/api/staffDocuments.api.js` |
| `/api/staff` (line 83) | `createRoleWorkflowRouter("department_staff"))` | `frontend/src/api/coopPrerequisiteCatalog.api.js`<br>`frontend/src/api/staffCoopRequests.api.js`<br>`frontend/src/api/staffDocuments.api.js`<br>`frontend/src/api/staffTeachers.api.js`<br>`frontend/src/pages/coopActivities.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/staffDocuments.js`<br>`frontend/src/pages/staffTeachers.js` |
| `/api/teachers` (line 84) | `createRoleWorkflowRouter("teacher"))` | `frontend/src/api/teacher.api.js`<br>`frontend/src/api/teacherDashboard.api.js`<br>`frontend/src/api/teacherProjectAdvisor.api.js`<br>`frontend/src/api/teacherProjectDocuments.api.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/teacherAccountEditor.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/src/pages/teacherPdfPreview.js` |
| `/api/department-head` (line 85) | `createRoleWorkflowRouter("department_head"))` | `frontend/src/api/departmentHead.api.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/teacherAccountEditor.js` |
| `/api/job-matches` (line 86) | `jobMatchingRoutes)` | `frontend/src/api/jobMatching.api.js` |
| `/api/student-coop` (line 87) | `createStudentCoopRouter())` | `frontend/src/api/studentCoop.api.js` |
| `/api/coop-topic-exams` (line 88) | `require('./routes/coopTopicExams.routes').createCoopTopicExamsRouter())` | `frontend/src/api/coopTopicExams.api.js` |
| `/api/internship-logs` (line 89) | `require("./routes/internshipLogs.routes").createInternshipLogsRouter())` | `frontend/src/api/internshipLogs.api.js` |
| `/api/supervision` (line 90) | `require("./routes/supervision.routes").createSupervisionRouter())` | `frontend/src/api/supervision.api.js`<br>`frontend/src/pages/mentorSupervision.js`<br>`frontend/src/pages/studentSupervision.js`<br>`frontend/src/pages/supervisionResult.js`<br>`frontend/src/pages/teacherSupervision.js` |
| `/api/coop-activities` (line 91) | `require("./routes/coopActivities.routes").createCoopActivitiesRouter())` | `frontend/src/api/coopActivities.api.js` |

- Unified email/password Login, legacy Backend endpoints และ Google auth/linking routes คงอยู่ แม้ Frontend บางหน้าจะเปลี่ยนเป็น Unified Login แล้ว. API compatibility/direct clients ยังเป็นเหตุให้เก็บ Authentication modules.
- คง Live RBAC, actual Head flag/department scope, ambiguity guard, central revocation, JWT expiry/Remember Me/logout/cross-tab contracts และ Google nonce/subject mapping/ownership policy. ไม่เปิด flags หรือแก้ Environment.
- คง Student Draft/Revision/Aggregate Save, immutable academic snapshots/history, advisor/head approval flow, Staff/Mentor/Company/Recruitment workflows และ controlled capabilities.
- PDF viewer assets ยังเป็น Backend allowlisted `pdfjs-dist` route; document generation ใช้ Embedded WOFF2 จาก `documentFonts.js`; อ้างอิง Frontend fonts อย่างเดียวแทน Backend copies ไม่ได้โดยไม่เปลี่ยน Packaging/Contract.

## Cleanup Scripts — Decisions

| Path | Status | Source / Documentation Evidence |
| --- | --- | --- |
| `backend/scripts/prepareSyntheticCleanup.cjs` | REVIEW — retained | Phase A SELECT/optional backup CLI; อ่าน provenance receipts และสร้าง private inventory. README:335/cleanup plan/Handoff ยังอ้างอิง Historical workflow; ไม่มีหลักฐานว่าทุก Recovery/continuity use ถูกยกเลิก |
| `backend/scripts/analyzeSyntheticCleanup.cjs` | REVIEW — retained | Offline inventory/FK/provenance analysis แต่มี manifest/storage backup side effects; README:336/cleanup plan ยังอ้างอิง; ไม่มี app caller ไม่ใช่หลักฐานพอให้ลบ Tool |
| `backend/scripts/finalDevelopmentCleanup.cjs` | REVIEW — retained | Hardcoded private artifact roots และ date-bound 12 November workflow; มี prepare/rehearse/apply/files/summary และ trigger-function replacement. เอกสารระบุ DB COMMIT แล้วแต่ File Step ยังค้าง จึงไม่พิสูจน์ว่า One-shot จบครบ; ห้ามรันตามนโยบายรอบนี้ |
| `backend/scripts/studentDataCleanup.cjs` | KEEP | README Current Maintenance และ Handoff 22 November ยังใช้; guards/retention diagnostics ปัจจุบันต้องเก็บ. Retention Decision ยังค้าง; ไม่รัน Dry-run หรือ Execute |

หลักฐาน Historical: `docs/database/FITM_SYNTHETIC_DATA_CLEANUP_PLAN.md:3,37` และ Handoff ส่วน “Final Development DB Cleanup COMMITTED / Files Permission Blocker — 12 November 2026”. เป็นรายงานเก่า **ไม่ใช่การยืนยันสถานะ Storage/DB รอบนี้**. Current Retention/Security agreement ไม่อนุญาตนำ trigger-replacement เก่ามาใช้; การเก็บ Source เพื่อ Continuity ไม่ใช่คำอนุญาตให้รัน. ไม่เปิด private manifests/vault/dumps เพื่อทดลองพิสูจน์ความหมดอายุ.

## SQL / Migrations / Prepared

| SQL Path | Caller / Purpose | Status |
| --- | --- | --- |
| `backend/src/db/coopProjectLinks.down.sql` | Manual guarded reversal only when link table is empty; retains rollback contract<br>Callers: — | REVIEW — retained |
| `backend/src/db/coopProjectLinks.up.sql` | Manual additive project-link schema preparation<br>Callers: — | REVIEW — retained |
| `backend/src/db/coopTopicExam.preview.sql` | CO-09 reviewed SQL snapshot read for model/schema equivalence<br>Callers: `backend/src/db/coopTopicExamDevelopment.js` | KEEP |
| `backend/src/db/developmentAccountColumns.sql` | Required additive personnel columns, read by current development provisioning<br>Callers: `backend/src/seeders/developmentAccountPreparation.js` | KEEP |
| `backend/src/db/studentProfileEnglishTitle.preview.sql` | Review-only additive English-prefix preparation with deliberate rollback<br>Callers: — | REVIEW — retained |
| `backend/src/db/superAdminDevelopment.sql` | Admin schema preparation SQL read by prepareSuperAdminSchema.js<br>Callers: `backend/src/db/prepareSuperAdminSchema.js` | KEEP |
| `backend/src/db/teacherAdminMembership.sql` | Teacher admin-membership schema SQL read by prepareTeacherAdminSchema.js<br>Callers: `backend/src/db/prepareTeacherAdminSchema.js` | KEEP |
| `backend/src/db/teacherProfileImage.sql` | Manual additive teacher image deployment preparation, not startup SQL<br>Callers: — | REVIEW — retained |

- JavaScript อ่าน SQL โดยตรง **4 ไฟล์**: CO-09 preview, Super Admin development, Teacher admin membership และ Development Account Columns. เก็บทั้งไฟล์และ callers. ไม่ใช่เพียงสามไฟล์ที่ยกตัวอย่างในคำสั่ง.
- SQL Manual/Preview/Down อีก **4 ไฟล์**ยังมี Deployment/Review/Rollback purpose และเอกสารอ้างอิง; ไม่สรุปว่าเลิกใช้จากการมี Column/Table ในฐานปัจจุบัน. ไม่อ่านฐานจริง ไม่ลบ Rollback contract และไม่รัน SQL.
- `backend/src/db/migrations/` **มีจริงแต่ไม่มีไฟล์**; ไม่พบ Local/Untracked Migration. เก็บ Directory เดิม. Current schema workflow เป็น Models/initialize/associations/integrity ไม่ใช่ Umzug.
- `backend/src/db/prepared/` มี **2 tracked README files**, ไม่มี Prepared JS/SQL migration files. เก็บ REVIEW ในฐานะ Historical Continuity; ไม่ตีความคำสั่งติดตั้ง/Backup/Umzug เก่าเป็น Workflow ที่ต้องรัน.

| Prepared documentation | Missing historical source | Action |
| --- | --- | --- |
| `backend/src/db/prepared/google-oauth/README.md:38` | `backend/scripts/installGoogleOAuth026.js` | REVIEW documentation; report only, do not recreate historical installers |
| `backend/src/db/prepared/google-oauth/README.md:60` | `backend/scripts/backupGoogleOAuth026.js` | REVIEW documentation; report only, do not recreate historical installers |

## Seeders / Account Provisioning / Credentials

- เก็บ Seeders/Fixture/Test/PowerShell ทั้ง **23 ไฟล์**. `seedTeachers.js` เป็น Standalone roster/CLI แม้ไม่มี app import; ผู้ใช้ห้ามลบ Master Data/รายชื่ออาจารย์ จึง KEEP. ไม่คัดลอกชื่อ/Email/รหัสบัญชีจริงลงรายงาน.
- Current provisioning chain: `prepareDevelopmentAccounts.ps1` → `prepareDevelopmentAccounts.js` → `developmentAccountPreparation.js` → `accountPreparation.js`/`.data.js`/fixtures → guarded Models และ `developmentAccountColumns.sql`.
- `developmentCredentialVault.ps1` เป็น DPAPI/private-ACL infrastructure; `.local-dev-accounts`/private vault ไม่ถูกเปิด อ่านค่า สร้างใหม่ หรือลบ. Source ที่อ้างถึง vault/receipt ต้องเก็บแม้เอกสารเก่าระบุ Artifact หาย; ขาด Artifact ไม่ใช่หลักฐานว่า Source ไร้ประโยชน์.
- `createDepartmentStaff`, `setDepartmentHead`, `bootstrapSuperAdmin`, `assignTeacherAdmin`, `devTeacherCredential`, `grantCoopCatalog` เป็น Explicit CLI/provisioning tools; มี Role/Account side effects หากรัน จึงอ่านเท่านั้น ไม่สร้าง/ลบบัญชีหรือให้สิทธิ์.
- Teacher Demo/Search/Completion/Safety ยังเชื่อมกับ receipts/Target guards และ Documentation; ไม่ลบหรือรันเพื่อสร้าง receipt ทดแทน. ไม่ merge กับ current account provisioning โดยเดาว่าบทบาทเหมือนกัน.

## Storage / Generated / Dependencies / Duplicates

- `backend/storage/` มี Directory จริงแต่ไม่พบไฟล์ Local ใน Before Inventory; เก็บไว้ทั้งหมด. Docker named-volume contents ไม่ได้อ่านและไม่นับว่าเป็นศูนย์. ไม่แตะ Upload/Stored Files หรือ Model file references.
- `backend/logs/` ไม่พบใน Local; ไม่พบ Build/cache/generated file ภายนอก node_modules ที่พิสูจน์ให้ลบได้. ไม่มี Private Backup/Credential artifacts ถูกเปิด/ลบ.
- `backend/node_modules/` มี 5,230 file Paths; installation/caches/native binaries/licenses คงเดิมทั้งหมด. ไม่มี install/reinstall/upgrade/delete หรือ Package integrity test.
- Source/Asset files ภายใน Backend ไม่มีคู่ที่เหมือนกันทั้งไฟล์จาก byte-digest comparison ในหน่วยความจำ (ไม่อ่าน `.env`). Similar helper names ไม่ใช่หลักฐานว่า semantic behavior เท่ากัน.

| Intentional identical public asset copies across apps | Decision |
| --- | --- |
| `backend/src/assets/fonts/th-sarabun-new/GPL-2.0.txt`<br>`frontend/public/fonts/th-sarabun-new/GPL-2.0.txt` | KEEP both; separate app/container packaging and font licence family |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew Bold.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew Bold.ttf` | KEEP both; separate app/container packaging and font licence family |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf` | KEEP both; separate app/container packaging and font licence family |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew Italic.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew Italic.ttf` | KEEP both; separate app/container packaging and font licence family |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew.ttf` | KEEP both; separate app/container packaging and font licence family |

WOFF2 ถูกอ่านจริงผ่าน Filename Array ใน `documentFonts.js`; TTF regular/bold ยังมี Development Console references และคง Font family/licences ทั้งชุด. ไม่ลบ Font หรือรวมไฟล์ต่าง Format เพียงเพราะขนาด/หน้าที่คล้ายกัน. ไม่เปลี่ยน Document/PDF output.

## Unused Exports / Dead Code

ลบ Dead Require Bindings ที่ยืนยันได้ 2 จุดข้างต้น; ไม่พบ Single-use named function candidate ที่ไม่มีชื่อซ้ำจาก Text Scan. ไม่ถือว่าข้อสังเกตนี้พิสูจน์ว่าไม่มี Dead Arrow Function/closure หรือทุก Dynamic callback ถูกใช้.

Export names ต่อไปนี้ไม่พบ Identifier ใน Backend/Frontend JS ไฟล์อื่นที่สแกน; หลายตัวมี Local callers, Factory/CLI/Test/Reflection usage หรือเป็น Contract ที่ต้องรักษา. เป็น **REVIEW symbols / KEEP files**, ไม่ลบ Public Exports จากการค้นชื่อไม่พบอย่างเดียว.

| Path | Export Candidate | Action |
| --- | --- | --- |
| `backend/scripts/googleOAuthDiagnostic.js` | `createDiagnostic` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `MIN_SCORE` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `SCHEMA_VERSION` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `TOP_K` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `createCandidateSources` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `createCandidateText` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `enrichMatches` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `normalizeJobs` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `readStudentResume` | KEEP public export / review usage context |
| `backend/src/controllers/jobMatching.controller.js` | `validateNlpResponse` | KEEP public export / review usage context |
| `backend/src/controllers/staffAuth.controller.js` | `createStaffLoginHandler` | KEEP public export / review usage context |
| `backend/src/db/coopTopicExamDevelopment.js` | `checkEquivalent` | KEEP public export / review usage context |
| `backend/src/db/coopTopicExamDevelopment.js` | `equivalentSnapshot` | KEEP public export / review usage context |
| `backend/src/db/coopTopicExamDevelopment.js` | `preservedSchema` | KEEP public export / review usage context |
| `backend/src/db/correctFocalSolutionDevelopment.js` | `correctFocalSolutionDevelopment` | KEEP public export / review usage context |
| `backend/src/db/initialize.js` | `normalizeDefinition` | KEEP public export / review usage context |
| `backend/src/db/prepareSuperAdminSchema.js` | `applySchema` | KEEP public export / review usage context |
| `backend/src/db/prepareTeacherAdminSchema.js` | `applyMembershipSchema` | KEEP public export / review usage context |
| `backend/src/db/publishInternthDevelopment.js` | `publishInternthDevelopment` | KEEP public export / review usage context |
| `backend/src/db/seedJobMatchingDemo.js` | `DEMO_COMPANIES` | KEEP public export / review usage context |
| `backend/src/db/seedJobMatchingDemo.js` | `assertDevelopmentEnvironment` | KEEP public export / review usage context |
| `backend/src/db/seedJobMatchingDemo.js` | `seedJobMatchingDemo` | KEEP public export / review usage context |
| `backend/src/db/studentProfileDevelopment.js` | `inspectDevelopment` | KEEP public export / review usage context |
| `backend/src/middlewares/teacherAuth.middleware.js` | `requireDepartmentHead` | KEEP public export / review usage context |
| `backend/src/middlewares/upload.middleware.js` | `MIME_EXTENSIONS` | KEEP public export / review usage context |
| `backend/src/middlewares/upload.middleware.js` | `RESUME_MIME_EXTENSIONS` | KEEP public export / review usage context |
| `backend/src/models/studentProfileAggregate.schema.js` | `pendingAcknowledgementDesign` | KEEP public export / review usage context |
| `backend/src/routes/jobSubmission.routes.js` | `createJobSubmissionRouter` | KEEP public export / review usage context |
| `backend/src/seeders/assignTeacherAdmin.js` | `AssignmentError` | KEEP public export / review usage context |
| `backend/src/seeders/devTeacherCredential.js` | `CredentialError` | KEEP public export / review usage context |
| `backend/src/seeders/devTeacherCredential.js` | `createTeacherCredentialManager` | KEEP public export / review usage context |
| `backend/src/seeders/grantCoopCatalog.js` | `prepareCatalogGrant` | KEEP public export / review usage context |
| `backend/src/seeders/prepareDevelopmentAccounts.js` | `vaultPath` | KEEP public export / review usage context |
| `backend/src/seeders/prepareDevelopmentAccounts.js` | `verifyAndFixtures` | KEEP public export / review usage context |
| `backend/src/seeders/teacherDashboardDemo.js` | `cleanupReport` | KEEP public export / review usage context |
| `backend/src/seeders/teacherDashboardDemoSafety.js` | `persistedRow` | KEEP public export / review usage context |
| `backend/src/seeders/teacherSearchDemo.js` | `TEACHER` | KEEP public export / review usage context |
| `backend/src/services/companyEvaluation.service.js` | `validateEvaluation` | KEEP public export / review usage context |
| `backend/src/services/companyVerification.service.js` | `EMAIL_VERIFICATION_PURPOSE` | KEEP public export / review usage context |
| `backend/src/services/coopPrerequisiteCatalog.service.js` | `PROGRAMS` | KEEP public export / review usage context |
| `backend/src/services/coopTopicExam.rules.js` | `EXAM_STATUSES` | KEEP public export / review usage context |
| `backend/src/services/coopTopicExam.rules.js` | `REVIEW_STATUSES` | KEEP public export / review usage context |
| `backend/src/services/coopTopicExam.rules.js` | `TRANSITIONS` | KEEP public export / review usage context |
| `backend/src/services/email.service.js` | `verifyEmailConnection` | KEEP public export / review usage context |
| `backend/src/services/googleStudentProfile.service.js` | `googlePictureUrl` | KEEP public export / review usage context |
| `backend/src/services/internshipLogRules.js` | `addDays` | KEEP public export / review usage context |
| `backend/src/services/internthDevelopmentData.js` | `COMPANY_IDS` | KEEP public export / review usage context |
| `backend/src/services/internthDevelopmentData.js` | `COMPANY_KEYS` | KEEP public export / review usage context |
| `backend/src/services/internthDevelopmentData.js` | `JOB_SOURCE_IDS` | KEEP public export / review usage context |
| `backend/src/services/internthDevelopmentData.js` | `decorateDevelopmentJob` | KEEP public export / review usage context |
| `backend/src/services/nlpMatching.client.js` | `NlpMatchingConnectionError` | KEEP public export / review usage context |
| `backend/src/services/nlpMatching.client.js` | `NlpMatchingTimeoutError` | KEEP public export / review usage context |
| `backend/src/services/projectDocumentUrl.rules.js` | `MAX_URL_LENGTH` | KEEP public export / review usage context |
| `backend/src/services/roleWorkflow.service.js` | `STAGES` | KEEP public export / review usage context |
| `backend/src/services/staffDocuments.service.js` | `ELIGIBLE` | KEEP public export / review usage context |
| `backend/src/services/studentProfileAggregate.service.js` | `OWNER_ATTRIBUTES` | KEEP public export / review usage context |
| `backend/src/services/studentProfileAggregate.service.js` | `PROFILE_ATTRIBUTES` | KEEP public export / review usage context |
| `backend/src/services/studentProfileAggregate.service.js` | `aggregateRevision` | KEEP public export / review usage context |
| `backend/src/services/studentProfileContacts.js` | `safeFacebookUrl` | KEEP public export / review usage context |
| `backend/src/services/studentProfilePdf.client.js` | `localProcessorUrl` | KEEP public export / review usage context |
| `backend/src/services/studentProfilePdfImport.service.js` | `fileInfo` | KEEP public export / review usage context |
| `backend/src/services/studentProfilePdfImport.service.js` | `normalizeField` | KEEP public export / review usage context |
| `backend/src/services/studentProfilePdfImport.service.js` | `recordIdentity` | KEEP public export / review usage context |
| `backend/src/services/studentProfileValidation.js` | `EXTRA_PROFILE_FIELDS` | KEEP public export / review usage context |
| `backend/src/validators/jobSubmission.validator.js` | `MAX_JOB_POSTINGS_PER_SUBMISSION` | KEEP public export / review usage context |

ไม่ลบ Legacy Auth/API, Models, Master Data, Unopened Features หรือ Service Factory เพื่อให้จำนวนไฟล์ลดลง. ไม่รวม generic `fail`/validator/request helpers ของแต่ละ Role เพราะ Error Contract/Transaction/Actor context ต่างกัน.

## Complete Source Inventory — 283 Before Paths

ทุก Path เป็น Repository-relative. `Caller` แยก Runtime/Tool graph กับ `[docs]` references; เอกสารเป็น Workflow evidence ไม่ใช่การเรียก Runtime. Handoff line references ใน Metadata เดิมหมายถึง Baseline ก่อนเพิ่ม Current Handoff รอบนี้. `Dependencies` เป็น Local resolved targets; Built-in/npm packages คงตาม package.json/lock. ทุก Source Path มีใน GitHub Snapshot ยกเว้น `backend/.env`.

| Path | Type / Purpose | Caller / Workflow Evidence | Local Dependencies | Status / Reason |
| --- | --- | --- | --- | --- |
| `backend/.dockerignore` | Docker context exclusions including node_modules/.env | `Docker build context`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:272` | — | KEEP; Startup/install/development configuration root |
| `backend/.env` | Private local environment; metadata only, contents not read | `backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/db/seedInternthDevelopment.js`<br>`backend/src/seeders/prepareDevelopmentAccounts.js`<br>`backend/src/seeders/teacherDashboardDemoSafety.js`<br>`backend/test/coopTopicExamsDevelopment.test.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>`backend/test/studentAddressMooPostgres.test.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfilePostgres.test.js`<br>`backend/test/studentProfileSkillsPostgres.test.js` | — | KEEP; Private local configuration; metadata only, no read/write |
| `backend/.env.example` | Environment variable example; values omitted | —<br>[docs] `HANDOFF_fitm-intern.md:759`<br>`README.md:1327`<br>`docs/PROJECT_FULL_AUDIT.md:273` | — | KEEP; Startup/install/development configuration root |
| `backend/Dockerfile` | Node 20 development container; npm run dev | `docker-compose.yml / development environment`<br>[docs] `HANDOFF_fitm-intern.md:678`<br>`docs/PROJECT_FULL_AUDIT.md:271` | — | KEEP; Startup/install/development configuration root |
| `backend/package-lock.json` | Tracked reproducible npm dependency lock | `backend/test/securityWaveA.test.js`<br>[docs] `HANDOFF_fitm-intern.md:1397`<br>`README.md:1300`<br>`docs/PROJECT_FULL_AUDIT.md:27050` | — | KEEP; Startup/install/development configuration root |
| `backend/package.json` | npm entry/CLI/test scripts and dependency declarations | `backend/test/securityWaveA.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4471`<br>`README.md:1316`<br>`docs/PROJECT_FULL_AUDIT.md:274` | `backend/src/app.js`<br>`backend/src/db/initialize.js`<br>`backend/src/db/prepareSuperAdmin.ps1`<br>`backend/src/db/seedJobMatchingDemo.js`<br>`backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/seeders/bootstrapSuperAdmin.js`<br>`backend/src/seeders/createDepartmentStaff.js`<br>`backend/src/seeders/devTeacherCredential.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/teacherAdminGrant.test.js` | KEEP; Startup/install/development configuration root |
| `backend/scripts/analyzeSyntheticCleanup.cjs` | Historical offline provenance/FK graph and storage backup/manifest analysis | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:1713`<br>`README.md:336`<br>`docs/database/FITM_SYNTHETIC_DATA_CLEANUP_PLAN.md:262` | — | REVIEW; Historical maintenance artifacts/receipts and pending file step; no proof workflow is fully retired; never execute in this audit |
| `backend/scripts/finalDevelopmentCleanup.cjs` | Date-bound 12 November one-shot restore/rehearse/apply/file maintenance workflow | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:29`<br>`docs/database/FITM_SYNTHETIC_DATA_CLEANUP_PLAN.md:33` | — | REVIEW; Historical maintenance artifacts/receipts and pending file step; no proof workflow is fully retired; never execute in this audit |
| `backend/scripts/googleOAuthDiagnostic.README.md` | Current diagnostic invocation/origin/nonce/security workflow documentation | —<br>[docs] `docs/PROJECT_FULL_AUDIT.md:276`<br>`docs/audits/FITM_GOOGLE_WORKSPACE_HOSTED_DOMAIN_DIAGNOSTIC.md:32` | `backend/scripts/googleOAuthDiagnostic.js` | KEEP; Documented direct CLI/development/security workflow or graph dependency |
| `backend/scripts/googleOAuthDiagnostic.js` | Explicit development Google token diagnostic server; direct CLI root | `backend/scripts/googleOAuthDiagnostic.README.md`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:275`<br>`docs/audits/FITM_GOOGLE_WORKSPACE_HOSTED_DOMAIN_DIAGNOSTIC.md:23` | `backend/src/services/googleToken.service.js` | KEEP; Documented direct CLI/development/security workflow or graph dependency |
| `backend/scripts/prepareSyntheticCleanup.cjs` | Historical Phase A SELECT inventory and optional private backup preparation | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:1713`<br>`README.md:335`<br>`docs/database/FITM_SYNTHETIC_DATA_CLEANUP_PLAN.md:262` | — | REVIEW; Historical maintenance artifacts/receipts and pending file step; no proof workflow is fully retired; never execute in this audit |
| `backend/scripts/studentDataCleanup.cjs` | Current guarded student maintenance/retention diagnostics; not an application route | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:34`<br>`README.md:9` | `backend/src/config/env.js`<br>`backend/src/config/storage.js`<br>`backend/src/models/index.js` | KEEP; Current README/Handoff maintenance tool; immutable-history retention issue remains; no DB access authorized here |
| `backend/src/app.js` | Express startup, CORS/parser/error handling, route mounts and explicit DB authenticate | `backend/package.json`<br>`backend/test/securityWaveA.test.js`<br>[docs] `HANDOFF_fitm-intern.md:1730`<br>`README.md:249`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:153` | `backend/src/config/allowedOrigins.js`<br>`backend/src/config/database.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/auth.routes.js`<br>`backend/src/routes/coopActivities.routes.js`<br>`backend/src/routes/coopRequest.routes.js`<br>`backend/src/routes/coopTopicExams.routes.js`<br>`backend/src/routes/internshipLogs.routes.js`<br>`backend/src/routes/jobMatching.routes.js`<br>`backend/src/routes/jobSubmission.routes.js`<br>`backend/src/routes/mentor.routes.js`<br>`backend/src/routes/mentorVerification.routes.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/routes/staffAuth.routes.js`<br>`backend/src/routes/studentCoop.routes.js`<br>`backend/src/routes/studentProfile.routes.js`<br>`backend/src/routes/superAdmin.routes.js`<br>`backend/src/routes/supervision.routes.js`<br>`backend/src/routes/teacher.routes.js`<br>`backend/src/routes/teacherDashboard.routes.js`<br>`backend/src/routes/teacherProjectDocuments.routes.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/assets/fonts/th-sarabun-new/GPL-2.0.txt` | Font licence/embedding exception notice | `backend/src/services/documentFonts.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:278`<br>`frontend/public/fonts/th-sarabun-new/fonts.css:2` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/LICENSE.txt` | Font licence/embedding exception notice | `backend/src/services/documentFonts.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:279`<br>`frontend/public/fonts/th-sarabun-new/fonts.css:2` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew Bold.ttf` | Document font binary: THSarabunNew Bold.ttf | —<br>[docs] `dev-env-manager/src/server.js:44`<br>`docs/PROJECT_FULL_AUDIT.md:282` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew Bold.woff2` | Document font binary: THSarabunNew Bold.woff2 | `backend/src/services/documentFonts.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:283` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf` | Document font binary: THSarabunNew BoldItalic.ttf | —<br>[docs] `docs/PROJECT_FULL_AUDIT.md:280` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew BoldItalic.woff2` | Document font binary: THSarabunNew BoldItalic.woff2 | `backend/src/services/documentFonts.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:281` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew Italic.ttf` | Document font binary: THSarabunNew Italic.ttf | —<br>[docs] `docs/PROJECT_FULL_AUDIT.md:284` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew Italic.woff2` | Document font binary: THSarabunNew Italic.woff2 | `backend/src/services/documentFonts.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:285` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew.ttf` | Document font binary: THSarabunNew.ttf | —<br>[docs] `dev-env-manager/src/server.js:43`<br>`docs/PROJECT_FULL_AUDIT.md:286`<br>`frontend/public/fonts/th-sarabun-new/fonts.css:5` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/assets/fonts/th-sarabun-new/THSarabunNew.woff2` | Document font binary: THSarabunNew.woff2 | `backend/src/services/documentFonts.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:287` | — | KEEP; Keep document font family/licenses and separate frontend/backend packaging |
| `backend/src/config/allowedOrigins.js` | CORS allowed-origin policy | `backend/src/app.js`<br>`backend/src/config/oauth.js`<br>[docs] `HANDOFF_fitm-intern.md:4746`<br>`README.md:1122`<br>`docs/PROJECT_FULL_AUDIT.md:277` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/config/database.js` | Shared Sequelize PostgreSQL instance and environment-backed connection configuration | `backend/src/app.js`<br>`backend/src/db/correctFocalSolutionDevelopment.js`<br>`backend/src/db/publishInternthDevelopment.js`<br>`backend/src/db/seedInternthDevelopment.js`<br>`backend/src/db/studentAddressMoo.js`<br>`backend/src/models/index.js`<br>`backend/src/services/jobEligibility.js`<br>[docs] `HANDOFF_fitm-intern.md:611`<br>`docs/PROJECT_FULL_AUDIT.md:215`<br>`docs/audits/FITM_GOOGLE_OAUTH_DEVELOPMENT_CONFIGURATION_READINESS.md:19` | `backend/src/config/env.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/config/env.js` | Validated environment configuration access | `backend/scripts/studentDataCleanup.cjs`<br>`backend/src/config/database.js`<br>[docs] `HANDOFF_fitm-intern.md:610`<br>`docs/PROJECT_FULL_AUDIT.md:290`<br>`docs/audits/FITM_FULL_PROJECT_AUDIT_2026-10-10.md:145` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/config/nlp.js` | NLP endpoint/client configuration | `backend/src/services/nlpMatching.client.js`<br>`backend/src/services/studentProfilePdf.client.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:291` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/config/oauth.js` | Google enabled/domain/hosted-domain/onboarding gates | `backend/src/controllers/googleAuth.controller.js`<br>`backend/src/services/googleAuth.service.js`<br>[docs] `HANDOFF_fitm-intern.md:197`<br>`docs/PROJECT_FULL_AUDIT.md:288`<br>`docs/audits/FITM_GAP_AND_PRIORITY_REPORT_2026-10-10.md:31` | `backend/src/config/allowedOrigins.js`<br>`backend/src/services/studentIdentity.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/config/recruitment.js` | Recruitment capability/expiry configuration | `backend/src/middlewares/recruitmentRateLimit.middleware.js`<br>`backend/src/routes/jobSubmission.routes.js`<br>`backend/src/services/captcha.service.js`<br>`backend/src/services/companyVerification.service.js`<br>`backend/src/services/recruitmentRecovery.service.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:293` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/config/storage.js` | Private storage root/path configuration | `backend/scripts/studentDataCleanup.cjs`<br>`backend/src/controllers/studentProfile.controller.js`<br>`backend/src/db/inspectCo09Storage.js`<br>`backend/src/middlewares/upload.middleware.js`<br>`backend/src/services/coopTopicDocumentStorage.js`<br>`backend/src/services/googleStudentProfile.service.js`<br>`backend/src/services/studentCoopProject.service.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/src/services/studentProfileNationalId.js`<br>`backend/src/services/studentProfilePdfImport.service.js`<br>`backend/src/services/supervisionResult.service.js`<br>`backend/src/services/teacherProfileImage.service.js`<br>`backend/src/services/teacherProjectDocuments.service.js`<br>[docs] `HANDOFF_fitm-intern.md:5391`<br>`docs/PROJECT_FULL_AUDIT.md:294`<br>`docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:149` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/auth.controller.js` | HTTP controller/factory: auth controller | `backend/src/routes/auth.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:197`<br>`README.md:1742`<br>`docs/PROJECT_FULL_AUDIT.md:295` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/studentIdentity.js`<br>`backend/src/services/unifiedAuth.service.js`<br>`backend/src/validators/personName.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/companyEvaluation.controller.js` | HTTP controller/factory: company Evaluation controller | `backend/src/routes/studentCoop.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:6617`<br>`docs/PROJECT_FULL_AUDIT.md:296`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:129` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/companyResponse.controller.js` | HTTP controller/factory: company Response controller | `backend/src/routes/coopRequest.routes.js`<br>[docs] `docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:102`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:473`<br>`docs/PROJECT_FULL_AUDIT.md:297` | `backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/coopAcademic.controller.js` | HTTP controller/factory: coop Academic controller | `backend/src/routes/coopRequest.routes.js` | `backend/src/services/coopAcademic.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/coopProjectAdvisor.controller.js` | HTTP controller/factory: coop Project Advisor controller | `backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/routes/studentCoop.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:1783`<br>`docs/PROJECT_FULL_AUDIT.md:215` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/coopRequest.controller.js` | HTTP controller/factory: coop Request controller | `backend/src/routes/coopRequest.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:26`<br>`README.md:1031`<br>`docs/PROJECT_FULL_AUDIT.md:299` | `backend/src/models/index.js`<br>`backend/src/services/coopAcademic.service.js`<br>`backend/src/services/coopClassAdvisor.service.js`<br>`backend/src/services/coopDepartmentHead.service.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js`<br>`backend/src/services/coopPrerequisites.js`<br>`backend/src/services/internthDevelopmentData.js`<br>`backend/src/services/jobEligibility.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/googleAuth.controller.js` | HTTP controller/factory: google Auth controller | `backend/src/routes/googleAuth.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:197`<br>`docs/PROJECT_FULL_AUDIT.md:292`<br>`docs/audits/FITM_GOOGLE_DEV_LINKING_READINESS_2026-10-14.md:33` | `backend/src/config/oauth.js`<br>`backend/src/services/googleAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/jobMatching.controller.js` | HTTP controller/factory: job Matching controller | `backend/src/routes/jobMatching.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:1034`<br>`README.md:1745`<br>`docs/PROJECT_FULL_AUDIT.md:301` | `backend/src/models/index.js`<br>`backend/src/services/internthDevelopmentData.js`<br>`backend/src/services/jobEligibility.js`<br>`backend/src/services/jobMatchingExplanation.service.js`<br>`backend/src/services/jobMatchingProfile.service.js`<br>`backend/src/services/jobSearchFilters.js`<br>`backend/src/services/nlpMatching.client.js`<br>`backend/src/services/resumeText.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/jobSubmission.controller.js` | HTTP controller/factory: job Submission controller | `backend/src/routes/jobSubmission.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:7967`<br>`docs/PROJECT_FULL_AUDIT.md:302`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:129` | `backend/src/services/captcha.service.js`<br>`backend/src/services/companyVerification.service.js`<br>`backend/src/services/email.service.js`<br>`backend/src/services/jobSubmission.service.js`<br>`backend/src/services/recruitmentRecovery.service.js`<br>`backend/src/validators/jobSubmission.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/mentor.controller.js` | HTTP controller/factory: mentor controller | `backend/src/routes/mentor.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:2840`<br>`README.md:1751`<br>`docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:63` | `backend/src/models/index.js`<br>`backend/src/services/email.service.js`<br>`backend/src/services/mentorToken.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/mentorVerification.controller.js` | HTTP controller/factory: mentor Verification controller | `backend/src/routes/mentorVerification.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:4246`<br>`docs/PROJECT_FULL_AUDIT.md:304`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:153` | `backend/src/models/index.js`<br>`backend/src/services/mentorToken.service.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/roleWorkflow.controller.js` | HTTP controller/factory: role Workflow controller | `backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/routes/staffAuth.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:448`<br>`docs/PROJECT_FULL_AUDIT.md:305` | `backend/src/services/roleWorkflow.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/staffAuth.controller.js` | HTTP controller/factory: staff Auth controller | `backend/src/routes/staffAuth.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:609`<br>`docs/PROJECT_FULL_AUDIT.md:306`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:144` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/staffAuth.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/staffTeachers.controller.js` | HTTP controller/factory: staff Teachers controller | `backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:283` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/studentProfile.controller.js` | HTTP controller/factory: student Profile controller | `backend/src/routes/studentProfile.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:7160`<br>`README.md:1743`<br>`docs/PROJECT_FULL_AUDIT.md:294` | `backend/src/config/storage.js`<br>`backend/src/controllers/studentProfileAggregate.controller.js`<br>`backend/src/models/index.js`<br>`backend/src/services/resumeOcr.client.js`<br>`backend/src/services/resumeText.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/studentProfileAggregate.controller.js` | HTTP controller/factory: student Profile Aggregate controller | `backend/src/controllers/studentProfile.controller.js`<br>`backend/src/routes/studentProfile.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:4078`<br>`docs/PROJECT_FULL_AUDIT.md:307`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE3A_IMPLEMENTATION.md:288` | `backend/src/models/index.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/src/services/studentProfileValidation.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/studentProfilePdfImport.controller.js` | HTTP controller/factory: student Profile Pdf Import controller | `backend/src/routes/studentProfile.routes.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:309`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE4_PDF_IMPORT.md:215` | `backend/src/models/index.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfilePdfImport.service.js`<br>`backend/src/services/studentProfileValidation.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/teacher.controller.js` | HTTP controller/factory: teacher controller | `backend/src/routes/teacher.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:7902`<br>`docs/PROJECT_FULL_AUDIT.md:311`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:164` | `backend/src/models/index.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/teacherAuth.controller.js` | HTTP controller/factory: teacher Auth controller | `backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:283`<br>`docs/PROJECT_FULL_AUDIT.md:310`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:164` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/teacherAuth.service.js`<br>`backend/src/services/teacherPassword.policy.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/teacherPassword.controller.js` | HTTP controller/factory: teacher Password controller | `backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:282` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/controllers/unifiedAuth.controller.js` | HTTP controller/factory: unified Auth controller | `backend/src/routes/auth.routes.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>`backend/test/coopSubmissionPostgres.test.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:312` | `backend/src/services/unifiedAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/addCoopAcademicPeriods.js` | Explicit database preparation/integrity tooling: add Coop Academic Periods | `backend/src/seeders/teacherSearchDemo.js`<br>[docs] `HANDOFF_fitm-intern.md:1850`<br>`docs/development/TEACHER_DASHBOARD_DEMO.md:20` | — | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/coopAcademicDevelopment.js` | Explicit database preparation/integrity tooling: coop Academic Development | `backend/test/coopAcademic.test.js`<br>`backend/test/coopAcademicPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2473`<br>`README.md:581` | `backend/src/db/coopAcademicIntegrity.js`<br>`backend/src/models/index.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/coopAcademicIntegrity.js` | Immutable academic snapshots/history and academic integrity definitions | `backend/src/db/coopAcademicDevelopment.js`<br>`backend/src/db/postgresIntegrity.js`<br>`backend/test/coopAcademicPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:11`<br>`docs/database/FITM_SYNTHETIC_DATA_CLEANUP_PLAN.md:53` | `backend/src/services/coopAcademic.rules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/coopPrerequisiteCatalog.js` | Academic prerequisite catalog definition/preparation | `backend/src/db/postgresIntegrity.js`<br>`backend/test/coopPrerequisiteCatalogPostgres.test.js`<br>`backend/test/coopSubmissionPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2425`<br>`README.md:664`<br>`docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md:32` | `backend/src/models/index.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js`<br>`backend/src/services/coopPrerequisites.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/coopProjectLinks.down.sql` | Manual guarded reversal only when link table is empty; retains rollback contract | —<br>[docs] `HANDOFF_fitm-intern.md:2084`<br>`docs/database/STUDENT_PROJECT_LINKS_SCHEMA.md:34` | — | REVIEW; Manual deployment/preview/rollback preparation; absence of JS require does not prove obsolete; may be needed for another environment |
| `backend/src/db/coopProjectLinks.up.sql` | Manual additive project-link schema preparation | —<br>[docs] `HANDOFF_fitm-intern.md:2062`<br>`docs/database/STUDENT_PROJECT_LINKS_SCHEMA.md:24` | — | REVIEW; Manual deployment/preview/rollback preparation; absence of JS require does not prove obsolete; may be needed for another environment |
| `backend/src/db/coopProjectLinksIntegrity.js` | Project document-link integrity definitions | `backend/src/db/postgresIntegrity.js`<br>[docs] `HANDOFF_fitm-intern.md:2084`<br>`docs/database/STUDENT_PROJECT_LINKS_SCHEMA.md:17` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/coopTopicExam.preview.sql` | CO-09 reviewed SQL snapshot read for model/schema equivalence | `backend/src/db/coopTopicExamDevelopment.js`<br>[docs] `HANDOFF_fitm-intern.md:3266`<br>`README.md:767` | — | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/coopTopicExamDevelopment.js` | Explicit database preparation/integrity tooling: coop Topic Exam Development | `backend/test/coopTopicExamsDevelopment.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3228`<br>`README.md:734` | `backend/src/db/coopTopicExam.preview.sql`<br>`backend/src/db/coopTopicExamSchema.js`<br>`backend/src/db/initialize.js`<br>`backend/src/db/postgresIntegrity.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/services/superAdmin.policy.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/coopTopicExamIntegrity.js` | CO-09 scheduling/history/document integrity definitions | `backend/src/db/coopTopicExamSchema.js`<br>`backend/src/db/postgresIntegrity.js`<br>[docs] `HANDOFF_fitm-intern.md:3295` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/coopTopicExamSchema.js` | CO-09 schema/model comparison descriptors | `backend/src/db/coopTopicExamDevelopment.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3266`<br>`README.md:767` | `backend/src/db/coopTopicExamIntegrity.js`<br>`backend/src/db/superAdminIntegrity.js`<br>`backend/src/models/index.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/correctFocalSolutionDevelopment.js` | Explicit database preparation/integrity tooling: correct Focal Solution Development | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:2152`<br>`README.md:424` | `backend/src/config/database.js`<br>`backend/src/db/seedInternthDevelopment.js`<br>`backend/src/models/jobPostingWorkMode.model.js`<br>`backend/src/services/internthDevelopmentData.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/developmentAccountColumns.sql` | Required additive personnel columns, read by current development provisioning | `backend/src/seeders/developmentAccountPreparation.js`<br>[docs] `HANDOFF_fitm-intern.md:4493` | — | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/initialize.js` | Explicit model-driven init/reset/verify-empty CLI; never run during audit/startup | `backend/package.json`<br>`backend/src/db/coopTopicExamDevelopment.js`<br>`backend/src/db/studentEducationStatus.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/services/googleAuth.service.js`<br>[docs] `AGENTS.md:43`<br>`HANDOFF_fitm-intern.md:4849`<br>`README.md:1207` | `backend/src/db/postgresIntegrity.js`<br>`backend/src/models/index.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/inspectCo09Storage.js` | Explicit database preparation/integrity tooling: inspect Co09 Storage | `backend/test/coopTopicExamsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3271`<br>`README.md:750` | `backend/src/config/storage.js`<br>`backend/src/models/index.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/postgresIntegrity.js` | PostgreSQL integrity definitions aligned with models | `backend/src/db/coopTopicExamDevelopment.js`<br>`backend/src/db/initialize.js`<br>`backend/src/db/studentAddressMoo.js`<br>`backend/src/db/studentEducationStatus.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/test/coopPrerequisiteCatalogPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `AGENTS.md:43`<br>`HANDOFF_fitm-intern.md:1030`<br>`README.md:249` | `backend/src/db/coopAcademicIntegrity.js`<br>`backend/src/db/coopPrerequisiteCatalog.js`<br>`backend/src/db/coopProjectLinksIntegrity.js`<br>`backend/src/db/coopTopicExamIntegrity.js`<br>`backend/src/db/superAdminIntegrity.js`<br>`backend/src/models/studentProfileAggregate.schema.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/prepareSuperAdmin.ps1` | Explicit database preparation/integrity tooling: prepare Super Admin | `backend/package.json`<br>[docs] `HANDOFF_fitm-intern.md:1395`<br>`README.md:337` | `backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/db/prepareTeacherAdminSchema.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/prepareSuperAdminSchema.js` | Explicit database preparation/integrity tooling: prepare Super Admin Schema | `backend/src/db/prepareSuperAdmin.ps1`<br>`backend/src/db/prepareTeacherAdminSchema.js`<br>`backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>[docs] `HANDOFF_fitm-intern.md:1395`<br>`README.md:337` | `backend/.env`<br>`backend/src/db/superAdminDevelopment.sql`<br>`backend/src/db/superAdminIntegrity.js`<br>`backend/src/services/superAdmin.policy.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/prepareTeacherAdminSchema.js` | Explicit database preparation/integrity tooling: prepare Teacher Admin Schema | `backend/src/db/prepareSuperAdmin.ps1`<br>[docs] `HANDOFF_fitm-intern.md:4453`<br>`README.md:337` | `backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/db/superAdminIntegrity.js`<br>`backend/src/db/teacherAdminMembership.sql` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/prepared/google-oauth/README.md` | Historical prepared/Umzug documentation; current initialization is model-driven | —<br>[docs] `HANDOFF_fitm-intern.md:4827`<br>`README.md:1834`<br>`docs/PROJECT_FULL_AUDIT.md:315` | — | REVIEW; Historical prepared continuity with stale migration references; preserve until documentation-retirement decision |
| `backend/src/db/prepared/student-profile-phase2a/README.md` | Historical profile preparation continuity; live definitions moved into current model registry | —<br>[docs] `docs/PROJECT_FULL_AUDIT.md:316`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE2A_PREPARATION.md:192` | — | REVIEW; Historical prepared continuity with stale migration references; preserve until documentation-retirement decision |
| `backend/src/db/publishInternthDevelopment.js` | Explicit database preparation/integrity tooling: publish Internth Development | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:2158`<br>`README.md:430` | `backend/src/config/database.js`<br>`backend/src/db/seedInternthDevelopment.js`<br>`backend/src/services/internthDevelopmentData.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/seedInternthDevelopment.js` | Explicit database preparation/integrity tooling: seed Internth Development | `backend/src/db/correctFocalSolutionDevelopment.js`<br>`backend/src/db/publishInternthDevelopment.js`<br>[docs] `HANDOFF_fitm-intern.md:2236`<br>`README.md:467` | `backend/.env`<br>`backend/src/config/database.js`<br>`backend/src/models/company.model.js`<br>`backend/src/models/jobPosting.model.js`<br>`backend/src/models/jobSubmission.model.js`<br>`backend/src/services/internthDevelopmentData.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/seedJobMatchingDemo.js` | Explicit database preparation/integrity tooling: seed Job Matching Demo | `backend/package.json`<br>[docs] `HANDOFF_fitm-intern.md:7920`<br>`docs/PROJECT_FULL_AUDIT.md:317`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:129` | `backend/src/models/index.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/studentAddressMoo.js` | Explicit database preparation/integrity tooling: student Address Moo | `backend/test/studentAddressMooPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2932` | `backend/src/config/database.js`<br>`backend/src/db/postgresIntegrity.js`<br>`backend/src/db/studentProfileDevelopment.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/studentEducationStatus.js` | Explicit database preparation/integrity tooling: student Education Status | `backend/test/studentEducationTrainingPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3053` | `backend/src/db/initialize.js`<br>`backend/src/db/postgresIntegrity.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/studentProfileAggregate.schema.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/studentProfileDevelopment.js` | Explicit database preparation/integrity tooling: student Profile Development | `backend/src/db/coopTopicExamDevelopment.js`<br>`backend/src/db/studentAddressMoo.js`<br>`backend/src/db/studentEducationStatus.js`<br>`backend/test/coopTopicExamsDevelopment.test.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>`backend/test/studentAddressMooPostgres.test.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfilePostgres.test.js`<br>`backend/test/studentProfileSkillsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4001`<br>`README.md:923` | `backend/src/db/initialize.js`<br>`backend/src/db/postgresIntegrity.js`<br>`backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/services/studentProfileContacts.js` | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/studentProfileEnglishTitle.preview.sql` | Review-only additive English-prefix preparation with deliberate rollback | —<br>[docs] `HANDOFF_fitm-intern.md:3494`<br>`README.md:815` | — | REVIEW; Manual deployment/preview/rollback preparation; absence of JS require does not prove obsolete; may be needed for another environment |
| `backend/src/db/superAdminDevelopment.sql` | Admin schema preparation SQL read by prepareSuperAdminSchema.js | `backend/src/db/prepareSuperAdminSchema.js`<br>[docs] `HANDOFF_fitm-intern.md:4453` | — | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/superAdminIntegrity.js` | Admin identity/account control/audit integrity definitions | `backend/src/db/coopTopicExamSchema.js`<br>`backend/src/db/postgresIntegrity.js`<br>`backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/db/prepareTeacherAdminSchema.js`<br>[docs] `HANDOFF_fitm-intern.md:4453` | `backend/src/services/superAdmin.policy.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/db/teacherAdminMembership.sql` | Teacher admin-membership schema SQL read by prepareTeacherAdminSchema.js | `backend/src/db/prepareTeacherAdminSchema.js`<br>[docs] `HANDOFF_fitm-intern.md:4453` | — | KEEP; Explicit CLI/preparation/integrity dependency or documented deployment tool; never run during audit |
| `backend/src/db/teacherProfileImage.sql` | Manual additive teacher image deployment preparation, not startup SQL | —<br>[docs] `HANDOFF_fitm-intern.md:1448`<br>`README.md:358` | — | REVIEW; Manual deployment/preview/rollback preparation; absence of JS require does not prove obsolete; may be needed for another environment |
| `backend/src/middlewares/auth.middleware.js` | Request/auth/upload/rate-limit middleware: auth middleware | `backend/src/routes/auth.routes.js`<br>`backend/src/routes/coopActivities.routes.js`<br>`backend/src/routes/coopRequest.routes.js`<br>`backend/src/routes/coopTopicExams.routes.js`<br>`backend/src/routes/googleAuth.routes.js`<br>`backend/src/routes/internshipLogs.routes.js`<br>`backend/src/routes/jobMatching.routes.js`<br>`backend/src/routes/mentor.routes.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/routes/staffAuth.routes.js`<br>`backend/src/routes/studentCoop.routes.js`<br>`backend/src/routes/studentProfile.routes.js`<br>`backend/src/routes/superAdmin.routes.js`<br>`backend/src/routes/supervision.routes.js`<br>`backend/src/routes/teacher.routes.js`<br>`backend/src/routes/teacherDashboard.routes.js`<br>`backend/src/routes/teacherProjectDocuments.routes.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>`backend/test/securityWaveA.test.js`<br>[docs] `HANDOFF_fitm-intern.md:283`<br>`docs/PROJECT_FULL_AUDIT.md:129`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:144` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/staffAuth.service.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherPassword.policy.js`<br>`backend/src/services/unifiedAuth.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/middlewares/recruitmentRateLimit.middleware.js` | Request/auth/upload/rate-limit middleware: recruitment Rate Limit middleware | `backend/src/routes/jobSubmission.routes.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:293`<br>`docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:152`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:162` | `backend/src/config/recruitment.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/middlewares/teacherAuth.middleware.js` | Request/auth/upload/rate-limit middleware: teacher Auth middleware | `backend/src/routes/googleAuth.routes.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/routes/supervision.routes.js`<br>`backend/src/routes/teacherDashboard.routes.js`<br>`backend/src/routes/teacherProjectDocuments.routes.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:320`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:164`<br>`docs/audits/FITM_GAP_AND_PRIORITY_REPORT_2026-10-10.md:56` | `backend/src/models/index.js`<br>`backend/src/services/teacherAuth.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/middlewares/upload.middleware.js` | Request/auth/upload/rate-limit middleware: upload middleware | `backend/src/routes/studentCoop.routes.js`<br>`backend/src/routes/studentProfile.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:6829`<br>`README.md:1744`<br>`docs/PROJECT_FULL_AUDIT.md:294` | `backend/src/config/storage.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/models/adminAccountControl.model.js` | Sequelize model/associations: admin Account Control; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:4471`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:105` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/adminAuditLog.model.js` | Sequelize model/associations: admin Audit Log; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:4471`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:128` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/company.model.js` | Sequelize model/associations: company; automatic registry root | `backend/src/db/seedInternthDevelopment.js`<br>`backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:324`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:306`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:156` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/companyAccessToken.model.js` | Sequelize model/associations: company Access Token; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:322`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:307`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:188` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/companyEvaluation.model.js` | Sequelize model/associations: company Evaluation; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:6617`<br>`docs/PROJECT_FULL_AUDIT.md:323`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:308` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/companyResponse.model.js` | Sequelize model/associations: company Response; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:104`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:477`<br>`docs/PROJECT_FULL_AUDIT.md:326` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/companyResponseHistory.model.js` | Sequelize model/associations: company Response History; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:105`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:478`<br>`docs/PROJECT_FULL_AUDIT.md:325` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopAcademicPeriod.model.js` | Sequelize model/associations: coop Academic Period; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:1850` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopActivity.model.js` | Sequelize model/associations: coop Activity; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:141`<br>`docs/PROJECT_FULL_AUDIT.md:328`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:134` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopActivityHistory.model.js` | Sequelize model/associations: coop Activity History; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:141`<br>`docs/PROJECT_FULL_AUDIT.md:327`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:135` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopDocument.model.js` | Sequelize model/associations: coop Document; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:5826`<br>`docs/PROJECT_FULL_AUDIT.md:329`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:313` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopDocumentRevision.model.js` | Sequelize model/associations: coop Document Revision; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:5826`<br>`docs/PROJECT_FULL_AUDIT.md:330`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:314` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopPrerequisiteCatalogCourse.model.js` | Sequelize model/associations: coop Prerequisite Catalog Course; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:2759`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:464` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopPrerequisiteCatalogGrant.model.js` | Sequelize model/associations: coop Prerequisite Catalog Grant; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:2759`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:492` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopPrerequisiteCatalogProgram.model.js` | Sequelize model/associations: coop Prerequisite Catalog Program; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:2759`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:516` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopProject.model.js` | Sequelize model/associations: coop Project; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:6829`<br>`README.md:1750`<br>`docs/PROJECT_FULL_AUDIT.md:332` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopProjectAdvisorRequest.model.js` | Sequelize model/associations: coop Project Advisor Request; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:978`<br>`docs/PROJECT_FULL_AUDIT.md:331`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:316` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopProjectLink.model.js` | Sequelize model/associations: coop Project Link; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:2084`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:33`<br>`docs/database/STUDENT_PROJECT_LINKS_SCHEMA.md:7` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopRequest.model.js` | Sequelize model/associations: coop Request; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:7918`<br>`docs/PROJECT_FULL_AUDIT.md:334`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:317` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopRequestAcademicHistory.model.js` | Sequelize model/associations: coop Request Academic History; automatic registry root | `backend/src/models/index.js` | `backend/src/services/coopPrerequisites.js` | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopRequestAcademicState.model.js` | Sequelize model/associations: coop Request Academic State; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/database/DATABASE_AUDIT_2026-11-08.md:624` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopRequestDeliveryMethod.model.js` | Sequelize model/associations: coop Request Delivery Method; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:333`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:318`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:648` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopRequestPrerequisiteCourse.model.js` | Sequelize model/associations: coop Request Prerequisite Course; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:2757`<br>`docs/PROJECT_FULL_AUDIT.md:335`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:319` | `backend/src/services/coopPrerequisites.js` | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopRequestReview.model.js` | Sequelize model/associations: coop Request Review; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:6916`<br>`docs/PROJECT_FULL_AUDIT.md:336`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:320` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopTopicDocument.model.js` | Sequelize model/associations: coop Topic Document; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:3295`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:46`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:768` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopTopicExam.model.js` | Sequelize model/associations: coop Topic Exam; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:3295`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:856` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopTopicExamCommitteeMember.model.js` | Sequelize model/associations: coop Topic Exam Committee Member; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:3295`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:808` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/coopTopicExamHistory.model.js` | Sequelize model/associations: coop Topic Exam History; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:3295`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:833` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/departmentStaff.model.js` | Sequelize model/associations: department Staff; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:337`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:321`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:897` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/googleAuthRequest.model.js` | Sequelize model/associations: google Auth Request; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:338`<br>`docs/audits/FITM_GOOGLE_DEV_LINKING_READINESS_2026-10-14.md:34`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:926` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/googleIdentity.model.js` | Sequelize model/associations: google Identity; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:339`<br>`docs/audits/FITM_GOOGLE_DEV_LINKING_READINESS_2026-10-14.md:34`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:949` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/index.js` | Dynamic *.model.js registry, profile aggregate registration, associations and integrity hooks | `backend/scripts/studentDataCleanup.cjs`<br>`backend/src/app.js`<br>`backend/src/controllers/auth.controller.js`<br>`backend/src/controllers/coopRequest.controller.js`<br>`backend/src/controllers/jobMatching.controller.js`<br>`backend/src/controllers/mentor.controller.js`<br>`backend/src/controllers/mentorVerification.controller.js`<br>`backend/src/controllers/staffAuth.controller.js`<br>`backend/src/controllers/studentProfile.controller.js`<br>`backend/src/controllers/studentProfileAggregate.controller.js`<br>`backend/src/controllers/studentProfilePdfImport.controller.js`<br>`backend/src/controllers/teacher.controller.js`<br>`backend/src/controllers/teacherAuth.controller.js`<br>`backend/src/db/coopAcademicDevelopment.js`<br>`backend/src/db/coopPrerequisiteCatalog.js`<br>`backend/src/db/coopTopicExamSchema.js`<br>`backend/src/db/initialize.js`<br>`backend/src/db/inspectCo09Storage.js`<br>`backend/src/db/seedJobMatchingDemo.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/routes/coopActivities.routes.js`<br>`backend/src/routes/coopRequest.routes.js`<br>`backend/src/routes/coopTopicExams.routes.js`<br>`backend/src/routes/internshipLogs.routes.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/routes/studentCoop.routes.js`<br>`backend/src/routes/supervision.routes.js`<br>`backend/src/routes/teacherDashboard.routes.js`<br>`backend/src/routes/teacherProjectDocuments.routes.js`<br>`backend/src/seeders/createDepartmentStaff.js`<br>`backend/src/seeders/devTeacherCredential.js`<br>`backend/src/seeders/grantCoopCatalog.js`<br>`backend/src/seeders/seedTeachers.js`<br>`backend/src/seeders/setDepartmentHead.js`<br>`backend/src/seeders/teacherDashboardDemoSafety.js`<br>`backend/src/services/companyVerification.service.js`<br>`backend/src/services/googleAuth.service.js`<br>`backend/src/services/jobSubmission.service.js`<br>`backend/src/services/mentorToken.service.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/unifiedAuth.service.js`<br>`backend/test/coopAcademicPostgres.test.js`<br>`backend/test/coopPrerequisiteCatalogPostgres.test.js`<br>`backend/test/coopSubmissionPostgres.test.js`<br>`backend/test/coopTopicExamsDevelopment.test.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>`backend/test/securityWaveA.test.js`<br>`backend/test/studentAddressMooPostgres.test.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>`backend/test/studentProfilePostgres.test.js`<br>`backend/test/studentProfileSkillsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:7743`<br>`docs/PROJECT_FULL_AUDIT.md:139`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:27` | `backend/src/config/database.js`<br>`backend/src/models/adminAccountControl.model.js`<br>`backend/src/models/adminAuditLog.model.js`<br>`backend/src/models/company.model.js`<br>`backend/src/models/companyAccessToken.model.js`<br>`backend/src/models/companyEvaluation.model.js`<br>`backend/src/models/companyResponse.model.js`<br>`backend/src/models/companyResponseHistory.model.js`<br>`backend/src/models/coopAcademicPeriod.model.js`<br>`backend/src/models/coopActivity.model.js`<br>`backend/src/models/coopActivityHistory.model.js`<br>`backend/src/models/coopDocument.model.js`<br>`backend/src/models/coopDocumentRevision.model.js`<br>`backend/src/models/coopPrerequisiteCatalogCourse.model.js`<br>`backend/src/models/coopPrerequisiteCatalogGrant.model.js`<br>`backend/src/models/coopPrerequisiteCatalogProgram.model.js`<br>`backend/src/models/coopProject.model.js`<br>`backend/src/models/coopProjectAdvisorRequest.model.js`<br>`backend/src/models/coopProjectLink.model.js`<br>`backend/src/models/coopRequest.model.js`<br>`backend/src/models/coopRequestAcademicHistory.model.js`<br>`backend/src/models/coopRequestAcademicState.model.js`<br>`backend/src/models/coopRequestDeliveryMethod.model.js`<br>`backend/src/models/coopRequestPrerequisiteCourse.model.js`<br>`backend/src/models/coopRequestReview.model.js`<br>`backend/src/models/coopTopicDocument.model.js`<br>`backend/src/models/coopTopicExam.model.js`<br>`backend/src/models/coopTopicExamCommitteeMember.model.js`<br>`backend/src/models/coopTopicExamHistory.model.js`<br>`backend/src/models/departmentStaff.model.js`<br>`backend/src/models/googleAuthRequest.model.js`<br>`backend/src/models/googleIdentity.model.js`<br>`backend/src/models/internshipDailyLog.model.js`<br>`backend/src/models/internshipReviewToken.model.js`<br>`backend/src/models/internshipWeek.model.js`<br>`backend/src/models/internshipWeekEvent.model.js`<br>`backend/src/models/jobPosting.model.js`<br>`backend/src/models/jobPostingReview.model.js`<br>`backend/src/models/jobPostingWorkMode.model.js`<br>`backend/src/models/jobSubmission.model.js`<br>`backend/src/models/mentor.model.js`<br>`backend/src/models/mentorToken.model.js`<br>`backend/src/models/registerStudentProfileAggregate.js`<br>`backend/src/models/schemaIntegrity.js`<br>`backend/src/models/student.model.js`<br>`backend/src/models/studentFile.model.js`<br>`backend/src/models/studentProfile.model.js`<br>`backend/src/models/superAdmin.model.js`<br>`backend/src/models/supervisionAppointment.model.js`<br>`backend/src/models/supervisionEvent.model.js`<br>`backend/src/models/supervisionImage.model.js`<br>`backend/src/models/supervisionResult.model.js`<br>`backend/src/models/supervisionResultRevision.model.js`<br>`backend/src/models/supervisionToken.model.js`<br>`backend/src/models/systemSetting.model.js`<br>`backend/src/models/teacher.model.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/models/internshipDailyLog.model.js` | Sequelize model/associations: internship Daily Log; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:61`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:479`<br>`docs/PROJECT_FULL_AUDIT.md:341` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/internshipReviewToken.model.js` | Sequelize model/associations: internship Review Token; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:61`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:480`<br>`docs/PROJECT_FULL_AUDIT.md:342` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/internshipWeek.model.js` | Sequelize model/associations: internship Week; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:61`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:481`<br>`docs/PROJECT_FULL_AUDIT.md:344` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/internshipWeekEvent.model.js` | Sequelize model/associations: internship Week Event; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:61`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:482`<br>`docs/PROJECT_FULL_AUDIT.md:343` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/jobPosting.model.js` | Sequelize model/associations: job Posting; automatic registry root | `backend/src/db/seedInternthDevelopment.js`<br>`backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:345`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:326`<br>`docs/audits/FITM_FULL_PROJECT_AUDIT_2026-10-10.md:139` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/jobPostingReview.model.js` | Sequelize model/associations: job Posting Review; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:346`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:327`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:1115` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/jobPostingWorkMode.model.js` | Sequelize model/associations: job Posting Work Mode; automatic registry root | `backend/src/db/correctFocalSolutionDevelopment.js`<br>`backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:347`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:328`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:1141` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/jobSubmission.model.js` | Sequelize model/associations: job Submission; automatic registry root | `backend/src/db/seedInternthDevelopment.js`<br>`backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:348`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:329`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:1204` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/mentor.model.js` | Sequelize model/associations: mentor; automatic registry root | `backend/src/models/index.js`<br>[docs] `README.md:1751`<br>`docs/PROJECT_FULL_AUDIT.md:349`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:330` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/mentorToken.model.js` | Sequelize model/associations: mentor Token; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:350`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:331`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:1232` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/registerStudentProfileAggregate.js` | Registers current profile extension attributes/relation models and hooks | `backend/src/models/index.js`<br>`backend/src/seeders/accountPreparation.js`<br>`backend/src/seeders/teacherDashboardDemoSafety.js`<br>`backend/test/mentorVerificationEmail.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3572`<br>`docs/PROJECT_FULL_AUDIT.md:340`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE3A_IMPLEMENTATION.md:289` | `backend/src/models/studentProfileAggregate.factories.js`<br>`backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/services/studentProfileContacts.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/models/schemaIntegrity.js` | Registers model/integrity definitions; do not remove for lack of direct model require | `backend/src/models/index.js`<br>`backend/src/seeders/teacherDashboardDemoSafety.js`<br>[docs] `AGENTS.md:43`<br>`HANDOFF_fitm-intern.md:1030`<br>`README.md:779` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/models/student.model.js` | Sequelize model/associations: student; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:197`<br>`docs/PROJECT_FULL_AUDIT.md:129`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:332` | `backend/src/services/studentIdentity.js` | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/studentFile.model.js` | Sequelize model/associations: student File; automatic registry root | `backend/src/models/index.js`<br>`backend/test/mentorVerificationEmail.test.js`<br>[docs] `HANDOFF_fitm-intern.md:7673`<br>`docs/PROJECT_FULL_AUDIT.md:353`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:333` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/studentProfile.model.js` | Sequelize model/associations: student Profile; automatic registry root | `backend/src/models/index.js`<br>`backend/test/mentorVerificationEmail.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3348`<br>`docs/PROJECT_FULL_AUDIT.md:357`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:334` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/studentProfileAggregate.factories.js` | Profile relation model/index/association factories | `backend/src/models/registerStudentProfileAggregate.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3069`<br>`README.md:1311`<br>`docs/PROJECT_FULL_AUDIT.md:351` | `backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/services/studentProfileContacts.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/models/studentProfileAggregate.schema.js` | Current profile extension and relation schema specifications | `backend/src/db/postgresIntegrity.js`<br>`backend/src/db/studentEducationStatus.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/registerStudentProfileAggregate.js`<br>`backend/src/models/studentProfileAggregate.factories.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/src/services/studentProfileValidation.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3069`<br>`README.md:1311`<br>`docs/PROJECT_FULL_AUDIT.md:139` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/models/superAdmin.model.js` | Sequelize model/associations: super Admin; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:4453`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:1594` | `backend/src/services/superAdmin.policy.js` | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/supervisionAppointment.model.js` | Sequelize model/associations: supervision Appointment; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:235`<br>`docs/PROJECT_FULL_AUDIT.md:358`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:158` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/supervisionEvent.model.js` | Sequelize model/associations: supervision Event; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:330`<br>`docs/PROJECT_FULL_AUDIT.md:359`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:159` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/supervisionImage.model.js` | Sequelize model/associations: supervision Image; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:5695`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:219`<br>`docs/PROJECT_FULL_AUDIT.md:360` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/supervisionResult.model.js` | Sequelize model/associations: supervision Result; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:5695`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:218`<br>`docs/PROJECT_FULL_AUDIT.md:361` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/supervisionResultRevision.model.js` | Sequelize model/associations: supervision Result Revision; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:5695`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:220`<br>`docs/PROJECT_FULL_AUDIT.md:362` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/supervisionToken.model.js` | Sequelize model/associations: supervision Token; automatic registry root | `backend/src/models/index.js`<br>[docs] `docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:331`<br>`docs/PROJECT_FULL_AUDIT.md:363`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:163` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/systemSetting.model.js` | Sequelize model/associations: system Setting; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:4471`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:1830` | `backend/src/services/superAdmin.policy.js` | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/models/teacher.model.js` | Sequelize model/associations: teacher; automatic registry root | `backend/src/models/index.js`<br>[docs] `HANDOFF_fitm-intern.md:1465`<br>`docs/PROJECT_FULL_AUDIT.md:364`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:341` | — | KEEP; models/index.js loads every non-hidden *.model.js and invokes associate(db) |
| `backend/src/routes/auth.routes.js` | Express router/factory: auth routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:2003`<br>`docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:11` | `backend/src/controllers/auth.controller.js`<br>`backend/src/controllers/unifiedAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/routes/googleAuth.routes.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/coopActivities.routes.js` | Express router/factory: coop Activities routes | `backend/src/app.js`<br>[docs] `README.md:1763`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:143`<br>`docs/PROJECT_FULL_AUDIT.md:277` | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/services/coopActivity.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/coopPrerequisiteCatalog.routes.js` | Express router/factory: coop Prerequisite Catalog routes | `backend/src/routes/roleWorkflow.routes.js`<br>`backend/test/securityWaveA.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2759` | `backend/src/services/coopPrerequisiteCatalog.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/coopRequest.routes.js` | Express router/factory: coop Request routes | `backend/src/app.js`<br>`backend/test/coopAcademicPostgres.test.js`<br>`backend/test/coopPrerequisiteCatalogPostgres.test.js`<br>`backend/test/coopSubmissionPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2306`<br>`docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:113`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:452` | `backend/src/controllers/companyResponse.controller.js`<br>`backend/src/controllers/coopAcademic.controller.js`<br>`backend/src/controllers/coopRequest.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/models/index.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/coopTopicExams.routes.js` | Express router/factory: coop Topic Exams routes | `backend/src/app.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:613` | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/services/coopTopicExam.policy.js`<br>`backend/src/services/coopTopicExam.rules.js`<br>`backend/src/services/coopTopicExam.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/googleAuth.routes.js` | Express router/factory: google Auth routes | `backend/src/routes/auth.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:760`<br>`docs/PROJECT_FULL_AUDIT.md:300`<br>`docs/audits/FITM_GOOGLE_DEV_LINKING_READINESS_2026-10-14.md:33` | `backend/src/controllers/googleAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/internshipLogs.routes.js` | Express router/factory: internship Logs routes | `backend/src/app.js`<br>[docs] `docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:61`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:486`<br>`docs/PROJECT_FULL_AUDIT.md:98` | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/services/email.service.js`<br>`backend/src/services/internshipLog.service.js`<br>`backend/src/services/internshipLogRules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/jobMatching.routes.js` | Express router/factory: job Matching routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:2178`<br>`docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:44` | `backend/src/controllers/jobMatching.controller.js`<br>`backend/src/middlewares/auth.middleware.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/jobSubmission.routes.js` | Express router/factory: job Submission routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:7945`<br>`docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:38` | `backend/src/config/recruitment.js`<br>`backend/src/controllers/jobSubmission.controller.js`<br>`backend/src/middlewares/recruitmentRateLimit.middleware.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/mentor.routes.js` | Express router/factory: mentor routes | `backend/src/app.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:23`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:81` | `backend/src/controllers/mentor.controller.js`<br>`backend/src/middlewares/auth.middleware.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/mentorVerification.routes.js` | Express router/factory: mentor Verification routes | `backend/src/app.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:27`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:121` | `backend/src/controllers/mentorVerification.controller.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/roleWorkflow.routes.js` | Express router/factory: role Workflow routes | `backend/src/app.js`<br>`backend/src/routes/staffAuth.routes.js`<br>`backend/test/coopAcademicPostgres.test.js`<br>`backend/test/coopPrerequisiteCatalogPostgres.test.js`<br>`backend/test/coopSubmissionPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:283`<br>`README.md:1032`<br>`docs/PROJECT_FULL_AUDIT.md:98` | `backend/src/controllers/coopProjectAdvisor.controller.js`<br>`backend/src/controllers/roleWorkflow.controller.js`<br>`backend/src/controllers/staffTeachers.controller.js`<br>`backend/src/controllers/teacherAuth.controller.js`<br>`backend/src/controllers/teacherPassword.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/coopPrerequisiteCatalog.routes.js`<br>`backend/src/routes/staffDocuments.routes.js`<br>`backend/src/routes/teacherProfileImage.routes.js`<br>`backend/src/services/coopProjectAdvisor.service.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/teacherPassword.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/staffAuth.routes.js` | Express router/factory: staff Auth routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:7951`<br>`docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:42` | `backend/src/controllers/roleWorkflow.controller.js`<br>`backend/src/controllers/staffAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/routes/roleWorkflow.routes.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/staffDocuments.routes.js` | Express router/factory: staff Documents routes | `backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:5826`<br>`docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:113`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:453` | `backend/src/services/staffDocuments.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/studentCoop.routes.js` | Express router/factory: student Coop routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:2084`<br>`docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:45` | `backend/src/controllers/companyEvaluation.controller.js`<br>`backend/src/controllers/coopProjectAdvisor.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/upload.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/services/companyEvaluation.service.js`<br>`backend/src/services/coopProjectAdvisor.service.js`<br>`backend/src/services/studentCoopProject.service.js`<br>`backend/src/services/studentProjectLinks.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/studentProfile.routes.js` | Express router/factory: student Profile routes | `backend/src/app.js`<br>`backend/test/studentAddressMooPostgres.test.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfilePostgres.test.js`<br>`backend/test/studentProfileSkillsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4078`<br>`docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:14` | `backend/src/controllers/studentProfile.controller.js`<br>`backend/src/controllers/studentProfileAggregate.controller.js`<br>`backend/src/controllers/studentProfilePdfImport.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/upload.middleware.js`<br>`backend/src/services/studentProfileFiles.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/superAdmin.routes.js` | Express router/factory: super Admin routes | `backend/src/app.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4453` | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/services/superAdmin.policy.js`<br>`backend/src/services/superAdmin.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/supervision.routes.js` | Express router/factory: supervision routes | `backend/src/app.js`<br>[docs] `README.md:1769`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:233`<br>`docs/PROJECT_FULL_AUDIT.md:277` | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/services/email.service.js`<br>`backend/src/services/supervision.service.js`<br>`backend/src/services/supervisionResult.service.js`<br>`backend/src/services/supervisionResultRules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/teacher.routes.js` | Express router/factory: teacher routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:4771`<br>`docs/PROJECT_FULL_AUDIT.md:277`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:22` | `backend/src/controllers/teacher.controller.js`<br>`backend/src/middlewares/auth.middleware.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/teacherDashboard.routes.js` | Express router/factory: teacher Dashboard routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:1729`<br>`docs/development/TEACHER_DASHBOARD_ACTION_CENTER.md:58` | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/services/teacherDashboard.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/teacherProfileImage.routes.js` | Express router/factory: teacher Profile Image routes | `backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:1437` | `backend/src/services/teacherProfileImage.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/routes/teacherProjectDocuments.routes.js` | Express router/factory: teacher Project Documents routes | `backend/src/app.js`<br>[docs] `HANDOFF_fitm-intern.md:1783`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:35` | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/services/teacherProjectDocuments.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/seeders/ACCOUNT_PREPARATION.md` | Current provisioning/fixture/vault workflow documentation; roster values not reproduced | —<br>[docs] `HANDOFF_fitm-intern.md:4502` | `backend/src/seeders/accountPreparation.test.js`<br>`backend/src/seeders/prepareAccounts.js`<br>`backend/src/seeders/prepareDevelopmentAccounts.js`<br>`backend/src/seeders/prepareDevelopmentAccounts.ps1` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/accountPreparation.data.js` | Required personnel inventory and synthetic fixture source; no identity values copied into report | `backend/src/seeders/accountPreparation.js`<br>`backend/src/seeders/accountPreparation.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4513` | — | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/accountPreparation.fixtures.js` | In-memory synthetic image/PDF fixture bytes | `backend/src/seeders/accountPreparation.test.js`<br>`backend/src/seeders/prepareDevelopmentAccounts.js`<br>`backend/src/seeders/verifyDevelopmentAccounts.js`<br>[docs] `HANDOFF_fitm-intern.md:4513` | — | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/accountPreparation.js` | Account plan/disposable provisioning/model factories | `backend/src/seeders/accountPreparation.test.js`<br>`backend/src/seeders/developmentAccountPreparation.js`<br>`backend/src/seeders/prepareAccounts.js`<br>`backend/src/seeders/prepareDevelopmentAccounts.js`<br>`backend/src/seeders/verifyDevelopmentAccounts.js`<br>[docs] `HANDOFF_fitm-intern.md:4502` | `backend/src/models/registerStudentProfileAggregate.js`<br>`backend/src/seeders/accountPreparation.data.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileValidation.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/accountPreparation.test.js` | Test/fixture/browser-helper source (not run): accountPreparation.test.js | `backend/src/seeders/ACCOUNT_PREPARATION.md`<br>[docs] `HANDOFF_fitm-intern.md:4514` | `backend/src/seeders/accountPreparation.data.js`<br>`backend/src/seeders/accountPreparation.fixtures.js`<br>`backend/src/seeders/accountPreparation.js`<br>`backend/src/seeders/developmentAccountPreparation.js`<br>`backend/src/seeders/prepareAccounts.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/src/seeders/assignTeacherAdmin.js` | Controlled teacher-admin membership assignment CLI | `backend/package.json`<br>`backend/src/seeders/assignTeacherAdmin.test.js`<br>`backend/src/seeders/bootstrapSuperAdmin.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4433` | `backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/seeders/bootstrapSuperAdmin.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/superAdmin.policy.js`<br>`backend/src/services/teacherAdminGrant.service.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/assignTeacherAdmin.test.js` | Test/fixture/browser-helper source (not run): assignTeacherAdmin.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:4433`<br>`README.md:1175` | `backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/seeders/bootstrapSuperAdmin.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/src/seeders/bootstrapSuperAdmin.js` | Controlled admin bootstrap CLI from package.json | `backend/package.json`<br>`backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/seeders/assignTeacherAdmin.test.js`<br>`backend/src/services/superAdmin.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4433` | `backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/services/superAdmin.policy.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/createDepartmentStaff.js` | Explicit staff account creation CLI from package.json | `backend/package.json`<br>[docs] `HANDOFF_fitm-intern.md:7935`<br>`docs/PROJECT_FULL_AUDIT.md:340`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:144` | `backend/src/models/index.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/devTeacherCredential.js` | Controlled development teacher credential CLI | `backend/package.json`<br>[docs] `HANDOFF_fitm-intern.md:6036`<br>`docs/PROJECT_FULL_AUDIT.md:340`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:164` | `backend/src/models/index.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/developmentAccountPreparation.js` | Current development plan/credentials/target guards/provisioning | `backend/src/seeders/accountPreparation.test.js`<br>`backend/src/seeders/prepareDevelopmentAccounts.js`<br>`backend/src/seeders/verifyDevelopmentAccounts.js`<br>[docs] `HANDOFF_fitm-intern.md:4502` | `backend/src/db/developmentAccountColumns.sql`<br>`backend/src/seeders/accountPreparation.js`<br>`backend/src/services/studentProfileAggregate.service.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/developmentCredentialVault.ps1` | DPAPI/private-ACL credential infrastructure; preserve, do not inspect vault data | `backend/src/seeders/prepareDevelopmentAccounts.ps1`<br>[docs] `HANDOFF_fitm-intern.md:1394`<br>`README.md:331` | — | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/grantCoopCatalog.js` | Explicit prerequisite-catalog grant provisioning tool | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:2374`<br>`README.md:541`<br>`docs/testing/COOP_REQUEST_MANUAL_TEST_CHECKLIST.md:151` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/prepareAccounts.js` | Account plan/disposable CLI | `backend/src/seeders/ACCOUNT_PREPARATION.md`<br>`backend/src/seeders/accountPreparation.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4502` | `backend/src/seeders/accountPreparation.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/prepareDevelopmentAccounts.js` | Current explicit development provisioning/verification CLI | `backend/src/seeders/ACCOUNT_PREPARATION.md`<br>`backend/src/seeders/prepareDevelopmentAccounts.ps1`<br>[docs] `HANDOFF_fitm-intern.md:4502`<br>`README.md:331` | `backend/.env`<br>`backend/src/seeders/accountPreparation.fixtures.js`<br>`backend/src/seeders/accountPreparation.js`<br>`backend/src/seeders/developmentAccountPreparation.js`<br>`backend/src/seeders/verifyDevelopmentAccounts.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/prepareDevelopmentAccounts.ps1` | Current PowerShell entry to vault/provisioning runner | `backend/src/seeders/ACCOUNT_PREPARATION.md`<br>[docs] `HANDOFF_fitm-intern.md:1394`<br>`README.md:331`<br>`docs/testing/COOP_REQUEST_MANUAL_TEST_CHECKLIST.md:14` | `backend/src/seeders/developmentCredentialVault.ps1`<br>`backend/src/seeders/prepareDevelopmentAccounts.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/seedTeachers.js` | Standalone legacy teacher/master-data roster CLI; preserve roster/infrastructure | —<br>[docs] `docs/PROJECT_FULL_AUDIT.md:340`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:164` | `backend/src/models/index.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/setDepartmentHead.js` | Explicit existing-teacher head designation CLI; no automatic role policy change | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:7524`<br>`docs/PROJECT_FULL_AUDIT.md:340`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:164` | `backend/src/models/index.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/teacherDashboardDemo.js` | Guarded development demonstration provisioning/retained-receipt lifecycle | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:27`<br>`README.md:332`<br>`docs/development/TEACHER_DASHBOARD_DEMO.md:99` | `backend/src/seeders/teacherDashboardDemoCompletion.js`<br>`backend/src/seeders/teacherDashboardDemoSafety.js`<br>`backend/src/services/coopPrerequisites.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/teacherDashboardDemoCompletion.js` | Teacher demo completion tooling requiring original receipt | `backend/src/seeders/teacherDashboardDemo.js`<br>[docs] `HANDOFF_fitm-intern.md:1867`<br>`README.md:333`<br>`docs/audits/TEACHER_BUGFIX_ROUND1_2026-11-11.md:14` | `backend/src/seeders/teacherDashboardDemoSafety.js`<br>`backend/src/services/coopAcademic.rules.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js`<br>`backend/src/services/coopPrerequisites.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/teacherDashboardDemoSafety.js` | Shared target/receipt/model safety helpers for teacher demo tooling | `backend/src/seeders/teacherDashboardDemo.js`<br>`backend/src/seeders/teacherDashboardDemoCompletion.js`<br>`backend/src/seeders/teacherSearchDemo.js`<br>[docs] `HANDOFF_fitm-intern.md:1867`<br>`README.md:332` | `backend/.env`<br>`backend/src/models/index.js`<br>`backend/src/models/registerStudentProfileAggregate.js`<br>`backend/src/models/schemaIntegrity.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/teacherSearchDemo.js` | Teacher-search fixture/provenance tooling requiring receipt | `Explicit standalone CLI / documented tooling root`<br>[docs] `HANDOFF_fitm-intern.md:1850`<br>`README.md:334`<br>`docs/audits/TEACHER_BUGFIX_ROUND1_2026-11-11.md:14` | `backend/src/db/addCoopAcademicPeriods.js`<br>`backend/src/seeders/teacherDashboardDemoSafety.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/seeders/verifyDevelopmentAccounts.js` | Development account verification/fixture tooling; not executed | `backend/src/seeders/prepareDevelopmentAccounts.js`<br>[docs] `HANDOFF_fitm-intern.md:4502` | `backend/src/seeders/accountPreparation.fixtures.js`<br>`backend/src/seeders/accountPreparation.js`<br>`backend/src/seeders/developmentAccountPreparation.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Standalone/current provisioning or protected roster/credential/test infrastructure; do not delete for missing runtime import |
| `backend/src/services/adminAccountAccess.service.js` | Live central account enabled/revocation checks | `backend/src/controllers/auth.controller.js`<br>`backend/src/controllers/staffAuth.controller.js`<br>`backend/src/controllers/teacherAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/seeders/grantCoopCatalog.js`<br>`backend/src/services/coopClassAdvisor.service.js`<br>`backend/src/services/coopDepartmentHead.service.js`<br>`backend/src/services/coopProjectAdvisor.service.js`<br>`backend/src/services/coopTopicExam.policy.js`<br>`backend/src/services/googleAuth.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>`backend/src/services/teacherPassword.service.js`<br>`backend/src/services/teacherProfileImage.service.js`<br>`backend/src/services/unifiedAuth.service.js`<br>[docs] `HANDOFF_fitm-intern.md:4471`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:2074` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/captcha.service.js` | Service/rules/client: captcha service | `backend/src/controllers/jobSubmission.controller.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:293`<br>`docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:158`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:168` | `backend/src/config/recruitment.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/companyEvaluation.service.js` | Service/rules/client: company Evaluation service | `backend/src/routes/studentCoop.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:6482`<br>`README.md:1753`<br>`docs/PROJECT_FULL_AUDIT.md:377` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/companyResponseRules.js` | Service/rules/client: company Response Rules | `backend/src/services/staffDocuments.service.js`<br>[docs] `docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:106`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:488`<br>`docs/PROJECT_FULL_AUDIT.md:387` | `backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/companyVerification.service.js` | Service/rules/client: company Verification service | `backend/src/controllers/jobSubmission.controller.js`<br>`backend/src/services/jobSubmission.service.js`<br>`backend/src/services/recruitmentRecovery.service.js`<br>[docs] `HANDOFF_fitm-intern.md:1144`<br>`docs/PROJECT_FULL_AUDIT.md:293`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:129` | `backend/src/config/recruitment.js`<br>`backend/src/models/index.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopAcademic.rules.js` | Service/rules/client: coop Academic rules | `backend/src/db/coopAcademicIntegrity.js`<br>`backend/src/seeders/teacherDashboardDemoCompletion.js`<br>`backend/src/services/coopAcademic.service.js`<br>`backend/test/coopAcademic.test.js`<br>[docs] `docs/database/DATABASE_AUDIT_2026-11-08.md:2209` | `backend/src/services/coopPrerequisites.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopAcademic.service.js` | Service/rules/client: coop Academic service | `backend/src/controllers/coopAcademic.controller.js`<br>`backend/src/controllers/coopRequest.controller.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/test/phase1.test.js`<br>[docs] `HANDOFF_fitm-intern.md:1564` | `backend/src/services/coopAcademic.rules.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopActivity.service.js` | Service/rules/client: coop Activity service | `backend/src/routes/coopActivities.routes.js`<br>[docs] `README.md:1763`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:142`<br>`docs/PROJECT_FULL_AUDIT.md:366` | `backend/src/services/coopActivityRules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopActivityRules.js` | Service/rules/client: coop Activity Rules | `backend/src/services/coopActivity.service.js`<br>[docs] `docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:142`<br>`docs/PROJECT_FULL_AUDIT.md:389` | `backend/src/services/supervisionRules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopClassAdvisor.service.js` | Service/rules/client: coop Class Advisor service | `backend/src/controllers/coopRequest.controller.js`<br>`backend/test/coopSubmissionPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2450` | `backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopDepartmentHead.service.js` | Service/rules/client: coop Department Head service | `backend/src/controllers/coopRequest.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:2306`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:2331` | `backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopDocumentTemplate.js` | Self-contained co-op document HTML templates using documentFonts | `backend/src/services/staffDocuments.service.js`<br>[docs] `HANDOFF_fitm-intern.md:1028`<br>`docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:114`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:454` | `backend/src/services/documentFonts.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopPrerequisiteCatalog.service.js` | Service/rules/client: coop Prerequisite Catalog service | `backend/src/controllers/coopRequest.controller.js`<br>`backend/src/db/coopPrerequisiteCatalog.js`<br>`backend/src/routes/coopPrerequisiteCatalog.routes.js`<br>`backend/src/seeders/grantCoopCatalog.js`<br>`backend/src/seeders/teacherDashboardDemoCompletion.js`<br>`backend/src/seeders/teacherDashboardDemoSafety.js`<br>`backend/test/coopPrerequisiteCatalogPostgres.test.js`<br>`backend/test/coopSubmissionPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2759` | `backend/src/services/coopPrerequisites.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopPrerequisites.js` | Service/rules/client: coop Prerequisites | `backend/src/controllers/coopRequest.controller.js`<br>`backend/src/db/coopPrerequisiteCatalog.js`<br>`backend/src/models/coopRequestAcademicHistory.model.js`<br>`backend/src/models/coopRequestPrerequisiteCourse.model.js`<br>`backend/src/seeders/teacherDashboardDemo.js`<br>`backend/src/seeders/teacherDashboardDemoCompletion.js`<br>`backend/src/services/coopAcademic.rules.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/test/coopAcademic.test.js`<br>`backend/test/coopAcademicPostgres.test.js`<br>`backend/test/coopPrerequisiteCatalogPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2757`<br>`docs/PROJECT_FULL_AUDIT.md:299`<br>`docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md:142` | `backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopProjectAdvisor.service.js` | Service/rules/client: coop Project Advisor service | `backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/routes/studentCoop.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:859`<br>`README.md:1748`<br>`docs/PROJECT_FULL_AUDIT.md:149` | `backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/teacherSearch.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopTopicDocumentStorage.js` | Service/rules/client: coop Topic Document Storage | `backend/src/services/coopTopicExam.service.js`<br>`backend/src/services/teacherProjectDocuments.service.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:1800`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:33` | `backend/src/config/storage.js`<br>`backend/src/services/coopTopicExam.rules.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopTopicExam.policy.js` | Service/rules/client: coop Topic Exam policy | `backend/src/routes/coopTopicExams.routes.js`<br>`backend/src/services/coopTopicExam.service.js`<br>`backend/test/coopTopicExams.test.js`<br>[docs] `HANDOFF_fitm-intern.md:612`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:33` | `backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/coopTopicExam.rules.js`<br>`backend/src/services/superAdmin.policy.js`<br>`backend/src/services/teacherAdminGrant.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopTopicExam.rules.js` | Service/rules/client: coop Topic Exam rules | `backend/src/routes/coopTopicExams.routes.js`<br>`backend/src/services/coopTopicDocumentStorage.js`<br>`backend/src/services/coopTopicExam.policy.js`<br>`backend/src/services/coopTopicExam.service.js`<br>`backend/src/services/teacherProjectDocuments.service.js`<br>`backend/test/coopTopicExams.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2049` | `backend/src/services/projectDocumentUrl.rules.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/coopTopicExam.service.js` | Transactional CO-09 scheduling/review/documents service; only unused require binding removed | `backend/src/routes/coopTopicExams.routes.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:614`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:33` | `backend/src/services/coopTopicDocumentStorage.js`<br>`backend/src/services/coopTopicExam.policy.js`<br>`backend/src/services/coopTopicExam.rules.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/documentFonts.js` | Builds embedded WOFF2 document font styles from filename array | `backend/src/services/coopDocumentTemplate.js`<br>[docs] `HANDOFF_fitm-intern.md:4301`<br>`README.md:1276`<br>`docs/PROJECT_FULL_AUDIT.md:281` | `backend/src/assets/fonts/th-sarabun-new/GPL-2.0.txt`<br>`backend/src/assets/fonts/th-sarabun-new/LICENSE.txt`<br>`backend/src/assets/fonts/th-sarabun-new/THSarabunNew Bold.woff2`<br>`backend/src/assets/fonts/th-sarabun-new/THSarabunNew BoldItalic.woff2`<br>`backend/src/assets/fonts/th-sarabun-new/THSarabunNew Italic.woff2`<br>`backend/src/assets/fonts/th-sarabun-new/THSarabunNew.woff2` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/email.service.js` | Service/rules/client: email service | `backend/src/controllers/jobSubmission.controller.js`<br>`backend/src/controllers/mentor.controller.js`<br>`backend/src/routes/internshipLogs.routes.js`<br>`backend/src/routes/supervision.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:2876`<br>`docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:63`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:350` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/googleAuth.service.js` | Google nonce/subject ownership/linking/session workflow | `backend/src/controllers/googleAuth.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:197`<br>`docs/PROJECT_FULL_AUDIT.md:129`<br>`docs/audits/FITM_GOOGLE_DEV_LINKING_READINESS_2026-10-14.md:33` | `backend/src/config/oauth.js`<br>`backend/src/db/initialize.js`<br>`backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/googleStudentProfile.service.js`<br>`backend/src/services/googleToken.service.js`<br>`backend/src/services/staffAuth.service.js`<br>`backend/src/services/studentIdentity.js`<br>`backend/src/services/teacherAuth.service.js`<br>`backend/src/services/teacherPassword.policy.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/googleStudentProfile.service.js` | Guarded verified Google profile claim/picture processing | `backend/src/services/googleAuth.service.js`<br>[docs] `HANDOFF_fitm-intern.md:196` | `backend/src/config/storage.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/src/validators/personName.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/googleToken.service.js` | Google ID token signature/issuer/audience/expiry/nonce verification | `backend/scripts/googleOAuthDiagnostic.js`<br>`backend/src/services/googleAuth.service.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:275`<br>`docs/audits/FITM_GOOGLE_DEV_LINKING_READINESS_2026-10-14.md:33`<br>`docs/audits/FITM_GOOGLE_VERIFIED_HOSTED_DOMAIN_CONFIGURATION_2026-10-14.md:28` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/internshipLog.service.js` | Service/rules/client: internship Log service | `backend/src/routes/internshipLogs.routes.js`<br>[docs] `README.md:1752`<br>`docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:61`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:489` | `backend/src/services/internshipLogRules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/internshipLogRules.js` | Service/rules/client: internship Log Rules | `backend/src/routes/internshipLogs.routes.js`<br>`backend/src/services/internshipLog.service.js`<br>`backend/test/phase1.test.js`<br>[docs] `docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md:61`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:490`<br>`docs/PROJECT_FULL_AUDIT.md:369` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/internthDevelopmentData.js` | Service/rules/client: internth Development Data | `backend/src/controllers/coopRequest.controller.js`<br>`backend/src/controllers/jobMatching.controller.js`<br>`backend/src/db/correctFocalSolutionDevelopment.js`<br>`backend/src/db/publishInternthDevelopment.js`<br>`backend/src/db/seedInternthDevelopment.js`<br>`backend/src/services/jobEligibility.js`<br>[docs] `HANDOFF_fitm-intern.md:1034`<br>`README.md:472` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/jobEligibility.js` | Service/rules/client: job Eligibility | `backend/src/controllers/coopRequest.controller.js`<br>`backend/src/controllers/jobMatching.controller.js`<br>`backend/test/phase1.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2178`<br>`docs/database/DATABASE_AUDIT_2026-11-08.md:2252` | `backend/src/config/database.js`<br>`backend/src/services/internthDevelopmentData.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/jobMatchingExplanation.service.js` | Service/rules/client: job Matching Explanation service | `backend/src/controllers/jobMatching.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:2178` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/jobMatchingProfile.service.js` | Service/rules/client: job Matching Profile service | `backend/src/controllers/jobMatching.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:2211` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/jobSearchFilters.js` | Service/rules/client: job Search Filters | `backend/src/controllers/jobMatching.controller.js`<br>`backend/test/companyJobFixes.test.js`<br>[docs] `HANDOFF_fitm-intern.md:1034`<br>`README.md:106` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/jobSubmission.service.js` | Service/rules/client: job Submission service | `backend/src/controllers/jobSubmission.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:1156`<br>`README.md:1788`<br>`docs/PROJECT_FULL_AUDIT.md:302` | `backend/src/models/index.js`<br>`backend/src/services/companyVerification.service.js`<br>`backend/src/services/recruitmentRecovery.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/mentorToken.service.js` | Service/rules/client: mentor Token service | `backend/src/controllers/mentor.controller.js`<br>`backend/src/controllers/mentorVerification.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:4246`<br>`README.md:1792`<br>`docs/PROJECT_FULL_AUDIT.md:303` | `backend/src/models/index.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/nlpMatching.client.js` | Service/rules/client: nlp Matching client | `backend/src/controllers/jobMatching.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:7787`<br>`README.md:303`<br>`docs/PROJECT_FULL_AUDIT.md:291` | `backend/src/config/nlp.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/projectDocumentUrl.rules.js` | Service/rules/client: project Document Url rules | `backend/src/services/coopTopicExam.rules.js`<br>`backend/src/services/studentProjectLinks.service.js`<br>`backend/src/services/teacherProjectDocuments.service.js`<br>[docs] `HANDOFF_fitm-intern.md:2032`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:45` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/recruitmentRecovery.service.js` | Service/rules/client: recruitment Recovery service | `backend/src/controllers/jobSubmission.controller.js`<br>`backend/src/services/jobSubmission.service.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:293`<br>`docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:145`<br>`docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:155` | `backend/src/config/recruitment.js`<br>`backend/src/services/companyVerification.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/resumeOcr.client.js` | Service/rules/client: resume Ocr client | `backend/src/controllers/studentProfile.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:7809`<br>`docs/PROJECT_FULL_AUDIT.md:308`<br>`docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:131` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/resumeText.service.js` | Service/rules/client: resume Text service | `backend/src/controllers/jobMatching.controller.js`<br>`backend/src/controllers/studentProfile.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:8051`<br>`README.md:1744`<br>`docs/PROJECT_FULL_AUDIT.md:301` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/roleWorkflow.service.js` | Service/rules/client: role Workflow service | `backend/src/controllers/roleWorkflow.controller.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:283`<br>`README.md:1031`<br>`docs/PROJECT_FULL_AUDIT.md:149` | `backend/src/models/index.js`<br>`backend/src/services/coopAcademic.service.js`<br>`backend/src/services/coopPrerequisites.js`<br>`backend/src/services/staffAuth.service.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherAuth.service.js`<br>`backend/src/services/teacherSearch.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/staffAuth.service.js` | Service/rules/client: staff Auth service | `backend/src/controllers/staffAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/services/googleAuth.service.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/unifiedAuth.service.js`<br>[docs] `HANDOFF_fitm-intern.md:696`<br>`docs/PROJECT_FULL_AUDIT.md:306`<br>`docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:125` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/staffDocuments.service.js` | Service/rules/client: staff Documents service | `backend/src/routes/staffDocuments.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:956`<br>`README.md:1758`<br>`docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md:114` | `backend/src/services/companyResponseRules.js`<br>`backend/src/services/coopDocumentTemplate.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/staffTeachers.service.js` | Service/rules/client: staff Teachers service | `backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:283` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherAuth.service.js`<br>`backend/src/services/teacherPassword.policy.js`<br>`backend/src/validators/roleWorkflow.validator.js`<br>`backend/src/validators/staffTeachers.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentCoopProject.service.js` | Service/rules/client: student Coop Project service | `backend/src/routes/studentCoop.routes.js`<br>`backend/src/services/teacherProjectDocuments.service.js`<br>[docs] `HANDOFF_fitm-intern.md:1800`<br>`README.md:1750`<br>`docs/PROJECT_FULL_AUDIT.md:215` | `backend/src/config/storage.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentIdentity.js` | Service/rules/client: student Identity | `backend/src/config/oauth.js`<br>`backend/src/controllers/auth.controller.js`<br>`backend/src/models/student.model.js`<br>`backend/src/services/googleAuth.service.js`<br>`backend/test/phase1.test.js`<br>[docs] `HANDOFF_fitm-intern.md:197`<br>`docs/PROJECT_FULL_AUDIT.md:295` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfileAggregate.service.js` | Service/rules/client: student Profile Aggregate service | `backend/src/controllers/studentProfileAggregate.controller.js`<br>`backend/src/controllers/studentProfilePdfImport.controller.js`<br>`backend/src/seeders/accountPreparation.js`<br>`backend/src/seeders/developmentAccountPreparation.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3069`<br>`docs/PROJECT_FULL_AUDIT.md:307`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE3A_IMPLEMENTATION.md:290` | `backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/services/studentProfileContacts.js`<br>`backend/src/services/studentProfileEnglishTitle.js`<br>`backend/src/services/studentProfileIntegrity.js`<br>`backend/src/services/studentProfileNationalId.js`<br>`backend/src/services/studentProfileValidation.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfileContacts.js` | Service/rules/client: student Profile Contacts | `backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/registerStudentProfileAggregate.js`<br>`backend/src/models/studentProfileAggregate.factories.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfilePdfImport.service.js`<br>`backend/src/services/studentProfileValidation.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4078` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfileEnglishTitle.js` | Service/rules/client: student Profile English Title | `backend/src/services/studentProfileAggregate.service.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3570` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfileFiles.service.js` | Service/rules/client: student Profile Files service | `backend/src/controllers/studentProfileAggregate.controller.js`<br>`backend/src/routes/studentProfile.routes.js`<br>`backend/src/services/googleStudentProfile.service.js`<br>`backend/src/services/studentProfilePdfImport.service.js`<br>`backend/src/services/teacherProfileImage.service.js`<br>[docs] `HANDOFF_fitm-intern.md:28`<br>`docs/PROJECT_FULL_AUDIT.md:215`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE3A_IMPLEMENTATION.md:291` | `backend/src/config/storage.js`<br>`backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileValidation.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfileIntegrity.js` | Service/rules/client: student Profile Integrity | `backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileValidation.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:411`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE1_IMPLEMENTATION.md:64` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfileNationalId.js` | Service/rules/client: student Profile National Id | `backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileValidation.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3650` | `backend/src/config/storage.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfilePdf.client.js` | Service/rules/client: student Profile Pdf client | `backend/src/services/studentProfilePdfImport.service.js`<br>[docs] `docs/PROJECT_FULL_AUDIT.md:291`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE4_PDF_IMPORT.md:216` | `backend/src/config/nlp.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfilePdfImport.service.js` | Service/rules/client: student Profile Pdf Import service | `backend/src/controllers/studentProfilePdfImport.controller.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3069`<br>`docs/PROJECT_FULL_AUDIT.md:294`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE4_PDF_IMPORT.md:217` | `backend/src/config/storage.js`<br>`backend/src/services/studentProfileContacts.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/src/services/studentProfilePdf.client.js`<br>`backend/src/services/studentProfileValidation.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProfileValidation.js` | Service/rules/client: student Profile Validation | `backend/src/controllers/studentProfileAggregate.controller.js`<br>`backend/src/controllers/studentProfilePdfImport.controller.js`<br>`backend/src/seeders/accountPreparation.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/src/services/studentProfilePdfImport.service.js`<br>`backend/test/studentEducationTrainingPostgres.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3069`<br>`docs/PROJECT_FULL_AUDIT.md:139`<br>`docs/audits/FITM_STUDENT_PROFILE_PHASE3A_IMPLEMENTATION.md:292` | `backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/services/studentProfileContacts.js`<br>`backend/src/services/studentProfileIntegrity.js`<br>`backend/src/services/studentProfileNationalId.js`<br>`backend/src/validators/personName.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/studentProjectLinks.service.js` | Service/rules/client: student Project Links service | `backend/src/routes/studentCoop.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:2084`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:33` | `backend/src/services/projectDocumentUrl.rules.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/superAdmin.policy.js` | Service/rules/client: super Admin policy | `backend/src/db/coopTopicExamDevelopment.js`<br>`backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/db/superAdminIntegrity.js`<br>`backend/src/models/superAdmin.model.js`<br>`backend/src/models/systemSetting.model.js`<br>`backend/src/routes/superAdmin.routes.js`<br>`backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/seeders/bootstrapSuperAdmin.js`<br>`backend/src/services/coopTopicExam.policy.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/superAdminAuth.service.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherPassword.service.js`<br>[docs] `HANDOFF_fitm-intern.md:3297` | `backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/superAdmin.service.js` | Admin account/settings/permissions service; only unused require binding removed | `backend/src/routes/superAdmin.routes.js`<br>`backend/src/services/coopTopicExam.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>[docs] `HANDOFF_fitm-intern.md:959` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/staffAuth.service.js`<br>`backend/src/services/superAdmin.policy.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherAuth.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/superAdmin.test.js` | Test/fixture/browser-helper source (not run): superAdmin.test.js | `backend/package.json`<br>[docs] `HANDOFF_fitm-intern.md:1372`<br>`README.md:319` | `backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/routes/superAdmin.routes.js`<br>`backend/src/seeders/bootstrapSuperAdmin.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/superAdmin.policy.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/src/services/superAdminAuth.service.js` | Service/rules/client: super Admin Auth service | `backend/src/services/unifiedAuth.service.js`<br>[docs] `HANDOFF_fitm-intern.md:4471` | `backend/src/services/superAdmin.policy.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/supervision.service.js` | Service/rules/client: supervision service | `backend/src/routes/supervision.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:1767`<br>`README.md:1769`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:234` | `backend/src/services/supervisionRules.js`<br>`backend/src/services/teacherSearch.service.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/supervisionResult.service.js` | Service/rules/client: supervision Result service | `backend/src/routes/supervision.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:953`<br>`README.md:1772`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:222` | `backend/src/config/storage.js`<br>`backend/src/services/supervisionResultRules.js`<br>`backend/src/services/supervisionRules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/supervisionResultRules.js` | Service/rules/client: supervision Result Rules | `backend/src/routes/supervision.routes.js`<br>`backend/src/services/supervisionResult.service.js`<br>[docs] `HANDOFF_fitm-intern.md:5695`<br>`docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:221`<br>`docs/PROJECT_FULL_AUDIT.md:379` | `backend/src/services/supervisionRules.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/supervisionRules.js` | Service/rules/client: supervision Rules | `backend/src/services/coopActivityRules.js`<br>`backend/src/services/supervision.service.js`<br>`backend/src/services/supervisionResult.service.js`<br>`backend/src/services/supervisionResultRules.js`<br>`backend/test/phase1.test.js`<br>[docs] `docs/NEXT_DAY_DEVELOPMENT_REVIEW.md:332`<br>`docs/PROJECT_FULL_AUDIT.md:389` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherAdminGrant.service.js` | Teacher admin capability/membership/credential stamp checks | `backend/src/middlewares/auth.middleware.js`<br>`backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/services/coopTopicExam.policy.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>`backend/src/services/teacherPassword.service.js`<br>`backend/src/services/unifiedAuth.service.js`<br>`backend/test/coopTopicExamsPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4453` | `backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/superAdmin.policy.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherAdminGrant.test.js` | Test/fixture/browser-helper source (not run): teacherAdminGrant.test.js | `backend/package.json`<br>[docs] `HANDOFF_fitm-intern.md:1373`<br>`README.md:320` | `backend/src/controllers/unifiedAuth.controller.js`<br>`backend/src/db/prepareSuperAdminSchema.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/routes/superAdmin.routes.js`<br>`backend/src/seeders/assignTeacherAdmin.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/unifiedAuth.service.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/src/services/teacherAuth.service.js` | Service/rules/client: teacher Auth service | `backend/src/controllers/teacherAuth.controller.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/services/googleAuth.service.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/superAdmin.service.js`<br>`backend/src/services/teacherProfileImage.service.js`<br>`backend/src/services/unifiedAuth.service.js`<br>[docs] `HANDOFF_fitm-intern.md:283`<br>`docs/PROJECT_FULL_AUDIT.md:310`<br>`docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:126` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherDashboard.service.js` | Service/rules/client: teacher Dashboard service | `backend/src/routes/teacherDashboard.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:1729`<br>`docs/development/TEACHER_DASHBOARD_ACTION_CENTER.md:58` | `backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherPassword.policy.js` | Forced initial-password and password policy guards | `backend/src/controllers/teacherAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/services/googleAuth.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/teacherPassword.service.js`<br>`backend/src/services/unifiedAuth.service.js`<br>[docs] `HANDOFF_fitm-intern.md:162` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherPassword.service.js` | Teacher own-password change/admin reset workflow | `backend/src/routes/roleWorkflow.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:282` | `backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/superAdmin.policy.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherPassword.policy.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherProfileImage.service.js` | Service/rules/client: teacher Profile Image service | `backend/src/routes/teacherProfileImage.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:1437` | `backend/src/config/storage.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/studentProfileFiles.service.js`<br>`backend/src/services/teacherAuth.service.js`<br>`backend/src/services/unifiedAuth.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherProjectDocuments.service.js` | Service/rules/client: teacher Project Documents service | `backend/src/routes/teacherProjectDocuments.routes.js`<br>[docs] `HANDOFF_fitm-intern.md:1800`<br>`docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md:35` | `backend/src/config/storage.js`<br>`backend/src/services/coopTopicDocumentStorage.js`<br>`backend/src/services/coopTopicExam.rules.js`<br>`backend/src/services/projectDocumentUrl.rules.js`<br>`backend/src/services/studentCoopProject.service.js`<br>`backend/src/services/teacherSearch.service.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/teacherSearch.service.js` | Service/rules/client: teacher Search service | `backend/src/services/coopProjectAdvisor.service.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/src/services/supervision.service.js`<br>`backend/src/services/teacherProjectDocuments.service.js`<br>[docs] `HANDOFF_fitm-intern.md:1748`<br>`docs/audits/TEACHER_BUGFIX_ROUND1_2026-11-11.md:12`<br>`docs/audits/TEACHER_BUGFIX_ROUND2_2026-11-11.md:21` | `backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/services/unifiedAuth.service.js` | Actual actor credential resolution/session issuing/ambiguity guards | `backend/src/controllers/auth.controller.js`<br>`backend/src/controllers/coopRequest.controller.js`<br>`backend/src/controllers/mentorVerification.controller.js`<br>`backend/src/controllers/unifiedAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/seeders/accountPreparation.test.js`<br>`backend/src/seeders/verifyDevelopmentAccounts.js`<br>`backend/src/services/coopClassAdvisor.service.js`<br>`backend/src/services/coopDepartmentHead.service.js`<br>`backend/src/services/googleAuth.service.js`<br>`backend/src/services/mentorToken.service.js`<br>`backend/src/services/superAdmin.test.js`<br>`backend/src/services/teacherAdminGrant.test.js`<br>`backend/src/services/teacherProfileImage.service.js`<br>[docs] `HANDOFF_fitm-intern.md:283`<br>`docs/PROJECT_FULL_AUDIT.md:129` | `backend/src/models/index.js`<br>`backend/src/services/adminAccountAccess.service.js`<br>`backend/src/services/staffAuth.service.js`<br>`backend/src/services/superAdminAuth.service.js`<br>`backend/src/services/teacherAdminGrant.service.js`<br>`backend/src/services/teacherAuth.service.js`<br>`backend/src/services/teacherPassword.policy.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/validators/jobSubmission.validator.js` | Input/URL/name/UUID validator: job Submission validator | `backend/src/controllers/jobSubmission.controller.js`<br>[docs] `HANDOFF_fitm-intern.md:7815`<br>`docs/PROJECT_FULL_AUDIT.md:302` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/validators/personName.validator.js` | Input/URL/name/UUID validator: person Name validator | `backend/src/controllers/auth.controller.js`<br>`backend/src/services/googleStudentProfile.service.js`<br>`backend/src/services/studentProfileValidation.js`<br>`backend/test/phase1.test.js`<br>[docs] `HANDOFF_fitm-intern.md:4604`<br>`docs/PROJECT_FULL_AUDIT.md:295` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/validators/roleWorkflow.validator.js` | Input/URL/name/UUID validator: role Workflow validator | `backend/src/controllers/companyResponse.controller.js`<br>`backend/src/controllers/staffAuth.controller.js`<br>`backend/src/controllers/teacherAuth.controller.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/middlewares/teacherAuth.middleware.js`<br>`backend/src/seeders/devTeacherCredential.js`<br>`backend/src/seeders/grantCoopCatalog.js`<br>`backend/src/seeders/setDepartmentHead.js`<br>`backend/src/services/companyResponseRules.js`<br>`backend/src/services/coopAcademic.rules.js`<br>`backend/src/services/coopAcademic.service.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js`<br>`backend/src/services/coopPrerequisites.js`<br>`backend/src/services/coopProjectAdvisor.service.js`<br>`backend/src/services/coopTopicDocumentStorage.js`<br>`backend/src/services/coopTopicExam.rules.js`<br>`backend/src/services/coopTopicExam.service.js`<br>`backend/src/services/roleWorkflow.service.js`<br>`backend/src/services/staffDocuments.service.js`<br>`backend/src/services/staffTeachers.service.js`<br>`backend/src/services/studentProjectLinks.service.js`<br>`backend/src/services/superAdmin.policy.js`<br>`backend/src/services/teacherDashboard.service.js`<br>`backend/src/services/teacherProfileImage.service.js`<br>`backend/src/services/teacherProjectDocuments.service.js`<br>`backend/src/services/teacherSearch.service.js`<br>`backend/src/validators/staffTeachers.validator.js`<br>`backend/test/companyJobFixes.test.js`<br>`backend/test/phase1.test.js`<br>`backend/test/studentProfileContacts.test.js`<br>[docs] `HANDOFF_fitm-intern.md:1465`<br>`docs/PROJECT_FULL_AUDIT.md:297` | — | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/src/validators/staffTeachers.validator.js` | Input/URL/name/UUID validator: staff Teachers validator | `backend/src/services/staffTeachers.service.js`<br>[docs] `HANDOFF_fitm-intern.md:365` | `backend/src/validators/roleWorkflow.validator.js` | KEEP; Connected from app.js through route/controller/service/model/integrity/asset graph |
| `backend/test/companyJobFixes.test.js` | Test/fixture/browser-helper source (not run): companyJobFixes.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:1034`<br>`README.md:110` | `backend/src/services/jobSearchFilters.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/coopAcademic.test.js` | Test/fixture/browser-helper source (not run): coopAcademic.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:1369`<br>`README.md:313` | `backend/src/db/coopAcademicDevelopment.js`<br>`backend/src/services/coopAcademic.rules.js`<br>`backend/src/services/coopPrerequisites.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/coopAcademicPostgres.test.js` | Test/fixture/browser-helper source (not run): coopAcademicPostgres.test.js | `Explicit test runner/fixture root (not executed)` | `backend/src/db/coopAcademicDevelopment.js`<br>`backend/src/db/coopAcademicIntegrity.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/coopRequest.routes.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/services/coopPrerequisites.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/coopPrerequisiteCatalogPostgres.test.js` | Test/fixture/browser-helper source (not run): coopPrerequisiteCatalogPostgres.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:2451`<br>`README.md:652`<br>`docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md:32` | `backend/src/db/coopPrerequisiteCatalog.js`<br>`backend/src/db/postgresIntegrity.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/coopRequest.routes.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js`<br>`backend/src/services/coopPrerequisites.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/coopSubmissionPostgres.test.js` | Test/fixture/browser-helper source (not run): coopSubmissionPostgres.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:2406` | `backend/src/controllers/unifiedAuth.controller.js`<br>`backend/src/db/coopPrerequisiteCatalog.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/coopRequest.routes.js`<br>`backend/src/routes/roleWorkflow.routes.js`<br>`backend/src/services/coopClassAdvisor.service.js`<br>`backend/src/services/coopPrerequisiteCatalog.service.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/coopTopicExams.test.js` | Test/fixture/browser-helper source (not run): coopTopicExams.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:1370`<br>`README.md:314` | `backend/src/services/coopTopicExam.policy.js`<br>`backend/src/services/coopTopicExam.rules.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/coopTopicExamsDevelopment.test.js` | Test/fixture/browser-helper source (not run): coopTopicExamsDevelopment.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:3213`<br>`README.md:734` | `backend/.env`<br>`backend/src/db/coopTopicExamDevelopment.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/index.js`<br>`backend/test/helpers/coopTopicExamsBrowser.cjs` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/coopTopicExamsPostgres.test.js` | Test/fixture/browser-helper source (not run): coopTopicExamsPostgres.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:3215`<br>`README.md:771` | `backend/.env`<br>`backend/src/db/coopTopicExamSchema.js`<br>`backend/src/db/inspectCo09Storage.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/coopTopicExams.routes.js`<br>`backend/src/services/coopTopicDocumentStorage.js`<br>`backend/src/services/coopTopicExam.service.js`<br>`backend/src/services/teacherAdminGrant.service.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/helpers/coopTopicExamsBrowser.cjs` | Test/fixture/browser-helper source (not run): coopTopicExamsBrowser.cjs | `backend/test/coopTopicExamsDevelopment.test.js`<br>[docs] `HANDOFF_fitm-intern.md:3228`<br>`README.md:734` | — | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/mentorVerificationEmail.test.js` | Test/fixture/browser-helper source (not run): mentorVerificationEmail.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:1371`<br>`README.md:315`<br>`docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md:412` | `backend/src/models/registerStudentProfileAggregate.js`<br>`backend/src/models/studentFile.model.js`<br>`backend/src/models/studentProfile.model.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/phase1.test.js` | Test/fixture/browser-helper source (not run): phase1.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:2451`<br>`README.md:590`<br>`docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md:438` | `backend/src/services/coopAcademic.service.js`<br>`backend/src/services/internshipLogRules.js`<br>`backend/src/services/jobEligibility.js`<br>`backend/src/services/studentIdentity.js`<br>`backend/src/services/supervisionRules.js`<br>`backend/src/validators/personName.validator.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/securityWaveA.test.js` | Test/fixture/browser-helper source (not run): securityWaveA.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:1368`<br>`README.md:312`<br>`docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md:438` | `backend/package-lock.json`<br>`backend/package.json`<br>`backend/src/app.js`<br>`backend/src/middlewares/auth.middleware.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/coopPrerequisiteCatalog.routes.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/studentAddressMooPostgres.test.js` | Test/fixture/browser-helper source (not run): studentAddressMooPostgres.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:2940` | `backend/.env`<br>`backend/src/db/studentAddressMoo.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/studentProfile.routes.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/studentEducationTrainingPostgres.test.js` | Test/fixture/browser-helper source (not run): studentEducationTrainingPostgres.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:2981` | `backend/.env`<br>`backend/src/db/studentEducationStatus.js`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/index.js`<br>`backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/routes/studentProfile.routes.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileContacts.js`<br>`backend/src/services/studentProfileNationalId.js`<br>`backend/src/services/studentProfilePdfImport.service.js`<br>`backend/src/services/studentProfileValidation.js`<br>`backend/test/studentProfileContacts.test.js`<br>`frontend/src/api/studentProfile.api.js`<br>`frontend/src/pages/studentProfileAddress.js`<br>`frontend/src/pages/studentProfileBirthCalendar.js`<br>`frontend/src/pages/studentProfilePdfDraft.js`<br>`frontend/src/pages/studentProfileWorkspaceDraft.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/studentProfileContacts.test.js` | Test/fixture/browser-helper source (not run): studentProfileContacts.test.js | `backend/test/studentEducationTrainingPostgres.test.js`<br>[docs] `HANDOFF_fitm-intern.md:2909`<br>`README.md:823` | `backend/src/db/postgresIntegrity.js`<br>`backend/src/models/index.js`<br>`backend/src/models/registerStudentProfileAggregate.js`<br>`backend/src/models/studentProfileAggregate.factories.js`<br>`backend/src/models/studentProfileAggregate.schema.js`<br>`backend/src/services/studentProfileAggregate.service.js`<br>`backend/src/services/studentProfileContacts.js`<br>`backend/src/services/studentProfileEnglishTitle.js`<br>`backend/src/services/studentProfileNationalId.js`<br>`backend/src/services/studentProfilePdfImport.service.js`<br>`backend/src/services/studentProfileValidation.js`<br>`backend/src/validators/roleWorkflow.validator.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/studentProfilePostgres.test.js` | Test/fixture/browser-helper source (not run): studentProfilePostgres.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:3513`<br>`README.md:821` | `backend/.env`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/studentProfile.routes.js`<br>`frontend/src/api/studentProfile.api.js`<br>`frontend/src/pages/studentProfileBirthCalendar.js`<br>`frontend/src/pages/studentProfilePdfDraft.js`<br>`frontend/src/pages/studentProfileWorkspaceDraft.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |
| `backend/test/studentProfileSkillsPostgres.test.js` | Test/fixture/browser-helper source (not run): studentProfileSkillsPostgres.test.js | `Explicit test runner/fixture root (not executed)`<br>[docs] `HANDOFF_fitm-intern.md:3323`<br>`README.md:785` | `backend/.env`<br>`backend/src/db/studentProfileDevelopment.js`<br>`backend/src/models/index.js`<br>`backend/src/routes/studentProfile.routes.js`<br>`frontend/src/api/studentProfile.api.js`<br>`frontend/src/pages/studentProfileBirthCalendar.js`<br>`frontend/src/pages/studentProfilePdfDraft.js`<br>`frontend/src/pages/studentProfileWorkspaceDraft.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP; Explicit test root/fixtures; absence of application import is expected |

New after inventory: `backend/BACKEND_CLEANUP_AUDIT.md` — KEEP; requested audit report, not a Runtime module. `HANDOFF_fitm-intern.md` updated outside Backend only as explicitly authorized.

## Export / Function Inventory

Symbols are static source metadata; no module was imported or executed. Named functions include factories, inner callbacks and CLI routines; list is not a runtime coverage claim.

| Source | Exports | Named Functions |
| --- | --- | --- |
| `backend/scripts/analyzeSyntheticCleanup.cjs` | — | `closure`<br>`docker`<br>`main`<br>`walk` |
| `backend/scripts/finalDevelopmentCleanup.cjs` | — | `connect`<br>`docker`<br>`hashFile`<br>`backendNode`<br>`closure`<br>`metadata`<br>`snapshot`<br>`compareRows`<br>`authMetadata`<br>`authDrift`<br>`integrity`<br>`counts`<br>`targetGuard`<br>`verifyStorage`<br>`walk`<br>`prepare`<br>`walk`<br>`loadManifest`<br>`canonicalRestoredSchema`<br>`expectedSchema`<br>`restoreCopy`<br>`expectedPost`<br>`expectImmutableRejection`<br>`cleanup`<br>`deleteFiles`<br>`main` |
| `backend/scripts/googleOAuthDiagnostic.js` | `createDiagnostic` | `createDiagnostic`<br>`complete`<br>`send`<br>`readBody`<br>`main` |
| `backend/scripts/prepareSyntheticCleanup.cjs` | — | `docker`<br>`main` |
| `backend/scripts/studentDataCleanup.cjs` | — | `protectedCounts`<br>`academicRetentionEvidence`<br>`schema`<br>`inspect`<br>`fingerprints`<br>`scanStudentFiles`<br>`main` |
| `backend/src/config/allowedOrigins.js` | `getAllowedOrigins`<br>`getCorsOptions` | `getAllowedOrigins`<br>`getCorsOptions` |
| `backend/src/config/database.js` | `sequelize` | — |
| `backend/src/config/env.js` | `databaseEnvironment` | `databaseEnvironment` |
| `backend/src/config/nlp.js` | `getNlpMatchingConfig` | `readIntegerEnv`<br>`getNlpMatchingConfig` |
| `backend/src/config/oauth.js` | `ROLES`<br>`checkGoogleIdentity`<br>`domains`<br>`getGoogleConfig` | `configurationError`<br>`domains`<br>`getGoogleConfig`<br>`checkGoogleIdentity` |
| `backend/src/config/recruitment.js` | `getRecruitmentSecurityConfig`<br>`isRecruitmentSubmissionEnabled` | `isRecruitmentSubmissionEnabled`<br>`readIntegerEnv`<br>`getRecruitmentSecurityConfig` |
| `backend/src/config/storage.js` | `STORAGE_ROOT`<br>`ensureDirectory`<br>`ensureStudentStorage`<br>`getStudentStoragePaths`<br>`resolveStoragePath`<br>`toStorageRelativePath` | — |
| `backend/src/controllers/auth.controller.js` | `getCurrentStudent`<br>`loginStudent`<br>`registerStudent` | — |
| `backend/src/controllers/companyEvaluation.controller.js` | `createCompanyEvaluationController` | `createCompanyEvaluationController` |
| `backend/src/controllers/companyResponse.controller.js` | `createStudentCompanyResponseHandler` | `createStudentCompanyResponseHandler` |
| `backend/src/controllers/coopAcademic.controller.js` | `createAcademicController` | `createAcademicController` |
| `backend/src/controllers/coopProjectAdvisor.controller.js` | `createCoopProjectAdvisorController` | `createCoopProjectAdvisorController` |
| `backend/src/controllers/coopRequest.controller.js` | `cancelCoopRequest`<br>`checkCompanyDuplicate`<br>`createCoopRequest`<br>`getClassAdvisorReadiness`<br>`getCoopRequestById`<br>`getDepartmentHead`<br>`getMyCoopRequests`<br>`getPrerequisiteCatalog`<br>`getPublishedJobPostingForCoopRequest`<br>`searchCompanies` | `validationError`<br>`normalizeRequiredText`<br>`normalizeOptionalText`<br>`normalizeOptionalUuid`<br>`normalizeDate`<br>`normalizeDeliveryMethods`<br>`normalizeRequestPayload`<br>`toErrorResponse`<br>`findOwnedRequest` |
| `backend/src/controllers/googleAuth.controller.js` | `createGoogleAuthController` | `createGoogleAuthController`<br>`handler` |
| `backend/src/controllers/jobMatching.controller.js` | `MIN_SCORE`<br>`SCHEMA_VERSION`<br>`TOP_K`<br>`createCandidateSources`<br>`createCandidateText`<br>`createJobMatchingHandler`<br>`enrichMatches`<br>`getMyJobMatches`<br>`getMyJobMatchingSource`<br>`listPublishedJobs`<br>`normalizeJobs`<br>`readStudentResume`<br>`validateNlpResponse` | `normalizedText`<br>`cleanCandidatePart`<br>`createCandidateSources`<br>`createCandidateText`<br>`readStudentResume`<br>`toPlainJob`<br>`normalizeJobs`<br>`validateNlpResponse`<br>`enrichMatches`<br>`createJobMatchingHandler`<br>`getMyJobMatches`<br>`listPublishedJobs`<br>`getMyJobMatchingSource` |
| `backend/src/controllers/jobSubmission.controller.js` | `createJobSubmission`<br>`createJobSubmissionHandler`<br>`createResendVerificationHandler`<br>`createVerifyEmailHandler`<br>`resendJobSubmissionVerification`<br>`verifyJobSubmissionEmail` | `createJobSubmissionHandler`<br>`createJobSubmission`<br>`createVerifyEmailHandler`<br>`verifyJobSubmissionEmail`<br>`createResendVerificationHandler`<br>`resendJobSubmissionVerification` |
| `backend/src/controllers/mentor.controller.js` | `createMentor`<br>`deleteMyMentor`<br>`getMyMentor`<br>`updateMyMentor` | `sendVerificationForMentor` |
| `backend/src/controllers/mentorVerification.controller.js` | `confirmMentor`<br>`updateMentorProfile`<br>`verifyMentorToken` | `findValidVerification`<br>`verifyMentorToken`<br>`updateMentorProfile`<br>`confirmMentor` |
| `backend/src/controllers/roleWorkflow.controller.js` | `createRoleWorkflowController` | `handler`<br>`createRoleWorkflowController` |
| `backend/src/controllers/staffAuth.controller.js` | `createStaffLoginHandler`<br>`loginDepartmentStaff` | `createStaffLoginHandler`<br>`loginDepartmentStaff` |
| `backend/src/controllers/staffTeachers.controller.js` | `createStaffTeachersController` | `createStaffTeachersController` |
| `backend/src/controllers/studentProfile.controller.js` | `getMyProfile`<br>`getProfileImage`<br>`getStudentProfile`<br>`updateMyProfile`<br>`updateStudentInfo`<br>`uploadProfileImage`<br>`uploadResume`<br>`upsertStudentProfile` | — |
| `backend/src/controllers/studentProfileAggregate.controller.js` | `children`<br>`deleteDocument`<br>`deleteImage`<br>`downloadDocument`<br>`getImage`<br>`getProfile`<br>`listDocuments`<br>`patchDocument`<br>`requireRevision`<br>`saveAggregate`<br>`saveProfile`<br>`saveStudent`<br>`uploadDocument`<br>`uploadImage` | `errorResponse`<br>`handler`<br>`children`<br>`requireRevision`<br>`getImage`<br>`downloadDocument` |
| `backend/src/controllers/studentProfilePdfImport.controller.js` | `commit`<br>`history`<br>`preview`<br>`review`<br>`status` | `respond` |
| `backend/src/controllers/teacher.controller.js` | `getTeachers` | — |
| `backend/src/controllers/teacherAuth.controller.js` | `createTeacherLoginHandler` | `createTeacherLoginHandler` |
| `backend/src/controllers/teacherPassword.controller.js` | `createTeacherPasswordController` | `createTeacherPasswordController` |
| `backend/src/controllers/unifiedAuth.controller.js` | `createUnifiedLoginHandler` | `createUnifiedLoginHandler` |
| `backend/src/db/addCoopAcademicPeriods.js` | `applyAcademicPeriodSchema`<br>`periodSchemaState` | `periodSchemaState`<br>`applyAcademicPeriodSchema` |
| `backend/src/db/coopAcademicDevelopment.js` | `installAcademic` | `installAcademic`<br>`expression` |
| `backend/src/db/coopAcademicIntegrity.js` | `LEGACY_SNAPSHOT_GRADE_CHECK`<br>`SNAPSHOT_GRADE_CHECK`<br>`constraints`<br>`functionSpecs`<br>`functions`<br>`previousFunctionSpecs`<br>`triggerSpecs`<br>`triggers` | — |
| `backend/src/db/coopPrerequisiteCatalog.js` | `CHECKS`<br>`SNAPSHOT_CHECK`<br>`installCatalog` | `installCatalog`<br>`ensureCheck` |
| `backend/src/db/coopProjectLinksIntegrity.js` | `constraints`<br>`definition`<br>`name`<br>`type` | — |
| `backend/src/db/coopTopicExamDevelopment.js` | `activate`<br>`apply`<br>`checkEquivalent`<br>`equivalentSnapshot`<br>`inspect`<br>`preflight`<br>`preserved`<br>`preservedSchema`<br>`snapshot`<br>`target` | `target`<br>`snapshot`<br>`checkEquivalent`<br>`inspect`<br>`preflight`<br>`equivalentSnapshot`<br>`preserved`<br>`preservedSchema`<br>`apply`<br>`activate` |
| `backend/src/db/coopTopicExamIntegrity.js` | `constraints`<br>`functions`<br>`triggers` | — |
| `backend/src/db/coopTopicExamSchema.js` | `schemaSQL`<br>`tables` | `schemaSQL` |
| `backend/src/db/correctFocalSolutionDevelopment.js` | `correctFocalSolutionDevelopment` | `correctFocalSolutionDevelopment` |
| `backend/src/db/initialize.js` | `compareConstraintDefinitions`<br>`initialize`<br>`inspectColumns`<br>`normalizeDefinition`<br>`requireDevelopment` | `compareConstraintDefinitions`<br>`requireDevelopment`<br>`inspectColumns`<br>`applyIntegrity`<br>`verifyIntegrity`<br>`initialize`<br>`main` |
| `backend/src/db/inspectCo09Storage.js` | `inventory` | `inventory` |
| `backend/src/db/postgresIntegrity.js` | `definition`<br>`name`<br>`type` | — |
| `backend/src/db/prepareSuperAdminSchema.js` | `applySchema`<br>`localConnection`<br>`preflight`<br>`preservedAccounts`<br>`verifyBackupProof` | `localConnection`<br>`preflight`<br>`preservedAccounts`<br>`verifyBackupProof`<br>`applySchema`<br>`main` |
| `backend/src/db/prepareTeacherAdminSchema.js` | `applyMembershipSchema` | `applyMembershipSchema`<br>`main` |
| `backend/src/db/publishInternthDevelopment.js` | `publishInternthDevelopment` | `publishInternthDevelopment` |
| `backend/src/db/seedInternthDevelopment.js` | `SOURCE_COMPANIES`<br>`seedInternthDevelopment` | `seedInternthDevelopment`<br>`main` |
| `backend/src/db/seedJobMatchingDemo.js` | `DEMO_COMPANIES`<br>`assertDevelopmentEnvironment`<br>`seedJobMatchingDemo` | `normalize`<br>`assertDevelopmentEnvironment`<br>`seedJobMatchingDemo`<br>`main` |
| `backend/src/db/studentAddressMoo.js` | `applyAddressMoo` | `sameCheck`<br>`applyAddressMoo` |
| `backend/src/db/studentEducationStatus.js` | `applyEducationStatus`<br>`fingerprints` | `fingerprints`<br>`applyEducationStatus` |
| `backend/src/db/studentProfileDevelopment.js` | `applyDevelopment`<br>`digest`<br>`equivalentSchema`<br>`fingerprints`<br>`inspectDevelopment`<br>`isolatedName`<br>`schemaSnapshot`<br>`verifyProfile` | `sameReadOnlyCheck`<br>`equivalentSchema`<br>`target`<br>`schemaSnapshot`<br>`fingerprints`<br>`verifyProfile`<br>`ddlPlan`<br>`inspectDevelopment`<br>`applyDevelopment` |
| `backend/src/db/superAdminIntegrity.js` | `constraints`<br>`definition`<br>`name`<br>`type` | — |
| `backend/src/middlewares/auth.middleware.js` | `authenticateStudentToken`<br>`authenticateToken`<br>`createAuthenticateToken`<br>`createRequireDepartmentStaff`<br>`requireCoopStudent`<br>`requireDepartmentStaff`<br>`requireStudentActor` | `createAuthenticateToken`<br>`createRequireDepartmentStaff`<br>`requireStudentActor`<br>`authenticateStudentToken`<br>`requireCoopStudent` |
| `backend/src/middlewares/recruitmentRateLimit.middleware.js` | `createResendRateLimiter`<br>`createSubmissionRateLimiter` | `createRecruitmentRateLimiter`<br>`createSubmissionRateLimiter`<br>`createResendRateLimiter` |
| `backend/src/middlewares/teacherAuth.middleware.js` | `createRequireTeacher`<br>`requireDepartmentHead`<br>`requireTeacher` | `createRequireTeacher` |
| `backend/src/middlewares/upload.middleware.js` | `MIME_EXTENSIONS`<br>`RESUME_MIME_EXTENSIONS`<br>`createSingleFileUpload`<br>`profileImageUpload`<br>`resumeUpload` | — |
| `backend/src/models/index.js` | `db` | — |
| `backend/src/models/registerStudentProfileAggregate.js` | `registerStudentProfileAggregate` | `registerStudentProfileAggregate` |
| `backend/src/models/schemaIntegrity.js` | `registerSchemaIntegrity` | `registerSchemaIntegrity` |
| `backend/src/models/studentProfileAggregate.factories.js` | `associateRelations`<br>`defineRelationModels`<br>`extensionAttributes`<br>`preparedFileIndexes` | `attribute`<br>`extensionAttributes`<br>`defineRelationModels`<br>`associateRelations` |
| `backend/src/models/studentProfileAggregate.schema.js` | `existingFileTypes`<br>`extensions`<br>`newFileTypes`<br>`pendingAcknowledgementDesign`<br>`tables` | — |
| `backend/src/routes/auth.routes.js` | `router` | — |
| `backend/src/routes/coopActivities.routes.js` | `createCoopActivitiesRouter` | `createCoopActivitiesRouter` |
| `backend/src/routes/coopPrerequisiteCatalog.routes.js` | `createCatalogRouter` | `createCatalogRouter` |
| `backend/src/routes/coopRequest.routes.js` | `router` | `requireStudentActor` |
| `backend/src/routes/coopTopicExams.routes.js` | `createCoopTopicExamsRouter` | `createCoopTopicExamsRouter` |
| `backend/src/routes/googleAuth.routes.js` | `createGoogleAuthRouter` | `createGoogleAuthRouter` |
| `backend/src/routes/internshipLogs.routes.js` | `createInternshipLogsRouter` | `createInternshipLogsRouter` |
| `backend/src/routes/jobMatching.routes.js` | `requireStudentActor`<br>`router` | `requireStudentActor` |
| `backend/src/routes/jobSubmission.routes.js` | `createJobSubmissionRouter` | `requireRecruitmentSubmissionEnabled`<br>`createJobSubmissionRouter` |
| `backend/src/routes/mentor.routes.js` | `router` | — |
| `backend/src/routes/mentorVerification.routes.js` | `router` | — |
| `backend/src/routes/roleWorkflow.routes.js` | `createLoginRateLimiter`<br>`createRoleWorkflowRouter` | `createLoginRateLimiter`<br>`createRoleWorkflowRouter` |
| `backend/src/routes/staffAuth.routes.js` | `router` | — |
| `backend/src/routes/staffDocuments.routes.js` | `createStaffDocumentsRouter` | `createStaffDocumentsRouter`<br>`handler` |
| `backend/src/routes/studentCoop.routes.js` | `createStudentCoopRouter` | `createStudentCoopRouter` |
| `backend/src/routes/studentProfile.routes.js` | `router` | — |
| `backend/src/routes/superAdmin.routes.js` | `createSuperAdminRouter` | `createSuperAdminRouter` |
| `backend/src/routes/supervision.routes.js` | `createSupervisionRouter` | `createSupervisionRouter` |
| `backend/src/routes/teacher.routes.js` | `router` | — |
| `backend/src/routes/teacherDashboard.routes.js` | `createTeacherDashboardRouter` | `createTeacherDashboardRouter` |
| `backend/src/routes/teacherProfileImage.routes.js` | `createTeacherProfileImageRouter` | `createTeacherProfileImageRouter`<br>`error` |
| `backend/src/routes/teacherProjectDocuments.routes.js` | `createTeacherProjectDocumentsRouter` | `createTeacherProjectDocumentsRouter` |
| `backend/src/seeders/accountPreparation.data.js` | `staffInventory`<br>`studentFixtures`<br>`teacherInventory` | `teacherInventory`<br>`staffInventory`<br>`studentFixtures` |
| `backend/src/seeders/accountPreparation.fixtures.js` | `fixtureAssets`<br>`fixturePdf` | `fixturePdf`<br>`fixtureAssets` |
| `backend/src/seeders/accountPreparation.js` | `PreparationError`<br>`assertTarget`<br>`buildPlan`<br>`defineModels`<br>`digest`<br>`inventory`<br>`provisionDisposable` | `unique`<br>`inventory`<br>`buildPlan`<br>`assertTarget`<br>`defineModels`<br>`provisionDisposable` |
| `backend/src/seeders/accountPreparation.test.js` | — | `isolated`<br>`crc`<br>`terminal` |
| `backend/src/seeders/assignTeacherAdmin.js` | `AssignmentError`<br>`TARGET`<br>`assignTeacherAdmin`<br>`checkSchema`<br>`findTarget`<br>`main`<br>`reportFailure`<br>`safeError`<br>`validatePassword` | `safeError`<br>`atStage`<br>`reportFailure`<br>`validatePassword`<br>`checkEnvironment`<br>`checkSchema`<br>`findTarget`<br>`assignTeacherAdmin`<br>`main` |
| `backend/src/seeders/assignTeacherAdmin.test.js` | — | `code`<br>`terminal`<br>`fixture` |
| `backend/src/seeders/bootstrapSuperAdmin.js` | `bootstrap`<br>`hidden` | `hidden`<br>`bootstrap` |
| `backend/src/seeders/createDepartmentStaff.js` | — | `main` |
| `backend/src/seeders/devTeacherCredential.js` | `CredentialError`<br>`createTeacherCredentialManager` | `createTeacherCredentialManager`<br>`guard`<br>`provision`<br>`restore`<br>`main` |
| `backend/src/seeders/developmentAccountPreparation.js` | `assertDevelopmentTarget`<br>`buildDevelopmentPlan`<br>`credentialsFor`<br>`liveGuard`<br>`provisionDevelopment` | `buildDevelopmentPlan`<br>`credentialsFor`<br>`assertDevelopmentTarget`<br>`liveGuard`<br>`provisionDevelopment` |
| `backend/src/seeders/grantCoopCatalog.js` | `prepareCatalogGrant` | `prepareCatalogGrant` |
| `backend/src/seeders/prepareAccounts.js` | `main`<br>`readPassword` | `readPassword`<br>`main` |
| `backend/src/seeders/prepareDevelopmentAccounts.js` | `main`<br>`vaultPath`<br>`verifyAndFixtures` | `privateInput`<br>`request`<br>`verifyAndFixtures`<br>`main` |
| `backend/src/seeders/seedTeachers.js` | — | `seedTeachers` |
| `backend/src/seeders/setDepartmentHead.js` | — | `main` |
| `backend/src/seeders/teacherDashboardDemo.js` | `MARKER`<br>`buildPlan`<br>`cleanupReport`<br>`idFor`<br>`inspect`<br>`main` | `idFor`<br>`buildPlan`<br>`cleanupReport`<br>`inspect`<br>`main` |
| `backend/src/seeders/teacherDashboardDemoCompletion.js` | `run` | `completionPlan`<br>`readEntry`<br>`preserveOriginal`<br>`verifyReceiptRows`<br>`report`<br>`run` |
| `backend/src/seeders/teacherDashboardDemoSafety.js` | `UUID`<br>`activeTeacher`<br>`applyPlan`<br>`defineModels`<br>`digest`<br>`fail`<br>`fingerprint`<br>`liveTarget`<br>`loadConfig`<br>`persistedRow`<br>`receiptPath`<br>`verifyPlan` | `fail`<br>`canonical`<br>`loadConfig`<br>`liveTarget`<br>`receiptPath`<br>`defineModels`<br>`fingerprint`<br>`persistedRow`<br>`activeTeacher`<br>`applyPlan`<br>`verifyPlan` |
| `backend/src/seeders/teacherSearchDemo.js` | `MARKER`<br>`TEACHER`<br>`buildPlan`<br>`run` | `buildPlan`<br>`add`<br>`snapshot`<br>`preserve`<br>`stored`<br>`receiptRows`<br>`context`<br>`preflight`<br>`report`<br>`run` |
| `backend/src/seeders/verifyDevelopmentAccounts.js` | `verifyDevelopmentAccounts` | `verifyDevelopmentAccounts`<br>`api` |
| `backend/src/services/adminAccountAccess.service.js` | `accountControl`<br>`assertAccountAccess` | `accountControl`<br>`assertAccountAccess` |
| `backend/src/services/captcha.service.js` | `CaptchaVerificationError`<br>`verifyTurnstileToken` | `normalizeCaptchaToken`<br>`verifyTurnstileToken` |
| `backend/src/services/companyEvaluation.service.js` | `createCompanyEvaluationService`<br>`validateEvaluation` | `dateOnly`<br>`validateEvaluation`<br>`createCompanyEvaluationService`<br>`owner`<br>`currentMentor`<br>`currentPlacement`<br>`response`<br>`read`<br>`save` |
| `backend/src/services/companyResponseRules.js` | `fail`<br>`placementEligibility`<br>`responseValues` | `fail`<br>`responseValues`<br>`text`<br>`placementEligibility` |
| `backend/src/services/companyVerification.service.js` | `CompanyVerificationError`<br>`EMAIL_VERIFICATION_PURPOSE`<br>`generateVerificationToken`<br>`getResendableCompanyVerification`<br>`hashVerificationToken`<br>`issueEmailVerificationToken`<br>`recoverCompanyVerification`<br>`verifyCompanyEmail` | `generateVerificationToken`<br>`hashVerificationToken`<br>`validateRawToken`<br>`issueEmailVerificationToken`<br>`findUsableVerificationToken`<br>`verifyCompanyEmail`<br>`getResendableCompanyVerification`<br>`recoverCompanyVerification` |
| `backend/src/services/coopAcademic.rules.js` | `UPDATE_STATUSES`<br>`academicSummary`<br>`normalizeAcademicUpdate`<br>`updateWindow` | `updateWindow`<br>`normalizeAcademicUpdate`<br>`academicSummary` |
| `backend/src/services/coopAcademic.service.js` | `TABLES`<br>`createAcademicService` | `createAcademicService`<br>`ready`<br>`attach`<br>`owned`<br>`read`<br>`update` |
| `backend/src/services/coopActivity.service.js` | `createCoopActivityService` | `createCoopActivityService`<br>`schema`<br>`actor`<br>`audit`<br>`list`<br>`detail`<br>`create`<br>`update` |
| `backend/src/services/coopActivityRules.js` | `activityInput`<br>`body`<br>`categories`<br>`dateTime`<br>`fail`<br>`text`<br>`uuid`<br>`version` | `dateTime`<br>`activityInput`<br>`version` |
| `backend/src/services/coopClassAdvisor.service.js` | `requireClassAdvisor` | `requireClassAdvisor` |
| `backend/src/services/coopDepartmentHead.service.js` | `readDepartmentHead` | `readDepartmentHead` |
| `backend/src/services/coopDocumentTemplate.js` | `TEMPLATE_VERSION`<br>`TITLES`<br>`renderDevelopmentLetter` | `renderDevelopmentLetter` |
| `backend/src/services/coopPrerequisiteCatalog.service.js` | `PERMISSION`<br>`PROGRAMS`<br>`TABLES`<br>`createCatalogService`<br>`readStudentCatalog`<br>`schemaReady` | `program`<br>`schemaReady`<br>`readStudentCatalog`<br>`courseValues`<br>`createCatalogService`<br>`activeStaff`<br>`ready`<br>`scope`<br>`capabilities`<br>`list`<br>`save` |
| `backend/src/services/coopPrerequisites.js` | `CATALOG`<br>`GRADE_OPTIONS`<br>`normalizeNewCourseGrade`<br>`normalizePrerequisites`<br>`prerequisiteInclude` | `normalizeNewCourseGrade`<br>`normalizePrerequisites`<br>`prerequisiteInclude` |
| `backend/src/services/coopProjectAdvisor.service.js` | `createCoopProjectAdvisorService` | `createCoopProjectAdvisorService`<br>`student`<br>`teacher`<br>`teacherAccess`<br>`directory`<br>`read`<br>`select`<br>`list`<br>`hydrate`<br>`detail`<br>`decide` |
| `backend/src/services/coopTopicDocumentStorage.js` | `createTopicDocumentStorage` | `createTopicDocumentStorage`<br>`directory`<br>`inspect` |
| `backend/src/services/coopTopicExam.policy.js` | `CAPABILITY`<br>`assertManagerSession`<br>`manager`<br>`managerContext`<br>`revalidateManager` | `manager`<br>`managerContext`<br>`assertManagerSession`<br>`revalidateManager` |
| `backend/src/services/coopTopicExam.rules.js` | `EXAM_STATUSES`<br>`MAX_PDF_BYTES`<br>`REVIEW_STATUSES`<br>`TRANSITIONS`<br>`dateTime`<br>`fail`<br>`httpsUrl`<br>`object`<br>`overleafUrl`<br>`pdf`<br>`revision`<br>`schedule`<br>`text` | `fail`<br>`object`<br>`text`<br>`httpsUrl`<br>`revision`<br>`overleafUrl`<br>`dateTime`<br>`schedule`<br>`pdf` |
| `backend/src/services/coopTopicExam.service.js` | `createCoopTopicExamService` | `createCoopTopicExamService`<br>`tx`<br>`owner`<br>`examDTO`<br>`detail`<br>`saveDocument`<br>`review`<br>`saveSchedule`<br>`list`<br>`directory`<br>`file` |
| `backend/src/services/documentFonts.js` | `documentFontStyles` | `documentFontStyles` |
| `backend/src/services/email.service.js` | `buildCompanyVerificationUrl`<br>`sendCompanyVerificationEmail`<br>`sendMentorReviewEmail`<br>`sendMentorVerificationEmail`<br>`sendSupervisionEmail`<br>`verifyEmailConnection` | `getRequiredSmtpConfig`<br>`createTransporter`<br>`verifyEmailConnection`<br>`escapeHtml`<br>`buildVerificationUrl`<br>`sendMentorVerificationEmail`<br>`buildCompanyVerificationUrl`<br>`sendCompanyVerificationEmail`<br>`sendMentorReviewEmail`<br>`sendSupervisionEmail` |
| `backend/src/services/googleAuth.service.js` | `createGoogleAuthService`<br>`hash`<br>`studentIdFromEmail` | `englishNameFromClaim`<br>`createGoogleAuthService`<br>`enabled`<br>`ready`<br>`active`<br>`session`<br>`consume`<br>`previewLink`<br>`readReceipt`<br>`requireLink`<br>`unmapped`<br>`dashboardActor`<br>`dashboardBinding`<br>`teacherDashboardActor`<br>`teacherMapping`<br>`staffDashboardActor`<br>`staffMapping`<br>`studentLinkOnlyInDashboard`<br>`verifiedPayload` |
| `backend/src/services/googleStudentProfile.service.js` | `createGoogleStudentProfileService`<br>`googlePictureUrl` | `googlePictureUrl`<br>`createGoogleStudentProfileService`<br>`claims`<br>`bumpRevision`<br>`downloadPicture`<br>`stagePicture`<br>`fill` |
| `backend/src/services/googleToken.service.js` | `createGoogleTokenVerifier` | `createGoogleTokenVerifier`<br>`refresh`<br>`verify` |
| `backend/src/services/internshipLog.service.js` | `createInternshipLogService` | `createInternshipLogService`<br>`ready`<br>`student`<br>`period`<br>`verifiedMentor`<br>`overview`<br>`read`<br>`save`<br>`issueToken`<br>`submit`<br>`resend`<br>`scope`<br>`ownedWeek`<br>`review` |
| `backend/src/services/internshipLogRules.js` | `FIELDS`<br>`addDays`<br>`body`<br>`date`<br>`dates`<br>`entry`<br>`fail`<br>`text`<br>`today`<br>`week` | `fail`<br>`date`<br>`today`<br>`addDays`<br>`week`<br>`dates`<br>`body`<br>`text`<br>`entry` |
| `backend/src/services/internthDevelopmentData.js` | `COMPANY_IDS`<br>`COMPANY_KEYS`<br>`DEVELOPMENT_LABEL`<br>`FOCAL_PROVENANCE_LINE`<br>`FOCAL_SOURCE`<br>`JOB_IDS`<br>`JOB_SOURCE_IDS`<br>`companyAddressProvenance`<br>`companyId`<br>`companyRequestAddress`<br>`companyVisibilityWhere`<br>`decorateCompany`<br>`decorateDevelopmentJob`<br>`focalSourceInformation`<br>`isDevelopmentDatabase`<br>`jobDisplayInformation`<br>`jobId`<br>`sourceUrl`<br>`submissionId` | `sourceUuid`<br>`focalSourceInformation`<br>`isDevelopmentDatabase`<br>`companyVisibilityWhere`<br>`decorateCompany`<br>`companyAddressProvenance`<br>`companyRequestAddress`<br>`decorateDevelopmentJob`<br>`jobDisplayInformation` |
| `backend/src/services/jobEligibility.js` | `isPublishedJobAvailable`<br>`publishedJobWhere` | `publishedJobWhere`<br>`isPublishedJobAvailable` |
| `backend/src/services/jobMatchingExplanation.service.js` | `describeAnalysis`<br>`explainJob` | `containsLiteralName`<br>`describeAnalysis`<br>`explainJob` |
| `backend/src/services/jobMatchingProfile.service.js` | `matchingSource`<br>`readMatchingStudent` | `matchingSource`<br>`readMatchingStudent` |
| `backend/src/services/jobSearchFilters.js` | `CATEGORIES`<br>`SPECIALIZATIONS`<br>`jobSearchConditions`<br>`normalizeProvince`<br>`specializationPattern` | `specializationPattern`<br>`jobSearchConditions` |
| `backend/src/services/jobSubmission.service.js` | `createPublicJobSubmission` | `createPublicJobSubmission` |
| `backend/src/services/mentorToken.service.js` | `createMentorVerificationToken`<br>`generateVerificationToken`<br>`hashVerificationToken`<br>`withMentorVerification` | `generateVerificationToken`<br>`hashVerificationToken`<br>`createMentorVerificationToken`<br>`withMentorVerification` |
| `backend/src/services/nlpMatching.client.js` | `NlpMatchingConnectionError`<br>`NlpMatchingResponseError`<br>`NlpMatchingTimeoutError`<br>`requestJobMatches` | `requestJobMatches` |
| `backend/src/services/projectDocumentUrl.rules.js` | `MAX_URL_LENGTH`<br>`documentUrl` | `invalid`<br>`documentUrl` |
| `backend/src/services/recruitmentRecovery.service.js` | `issueRecoveryCapability`<br>`readRecoveryCapability`<br>`setRecoveryCookie` | `issueRecoveryCapability`<br>`readRecoveryCapability`<br>`setRecoveryCookie` |
| `backend/src/services/resumeOcr.client.js` | `extractResumeWithOcr` | `extractResumeWithOcr` |
| `backend/src/services/resumeText.service.js` | `extractResumeText`<br>`isUsableResumeText`<br>`normalizeExtractedText` | `normalizeExtractedText`<br>`isUsableResumeText`<br>`extractResumeText` |
| `backend/src/services/roleWorkflow.service.js` | `STAGES`<br>`createRoleWorkflowService` | `cancellationState`<br>`createRoleWorkflowService`<br>`actor`<br>`headStudentScope`<br>`authorizeRequest`<br>`studentInclude`<br>`reviewInclude`<br>`listRequests`<br>`requestDetail`<br>`reviewRequest`<br>`listJobs`<br>`jobDetail`<br>`reviewJob`<br>`listTeachers`<br>`staffTeacherScope`<br>`listStaffTeachers`<br>`staffTeacherDetail`<br>`updateOwnProfile`<br>`profileOptions`<br>`updateTeacher`<br>`assignProjectAdvisor`<br>`profile` |
| `backend/src/services/staffAuth.service.js` | `DEPARTMENT_STAFF_ACTOR_TYPE`<br>`DEPARTMENT_STAFF_ROLE`<br>`issueDepartmentStaffToken`<br>`toSafeDepartmentStaffProfile` | `issueDepartmentStaffToken`<br>`toSafeDepartmentStaffProfile` |
| `backend/src/services/staffDocuments.service.js` | `ELIGIBLE`<br>`createStaffDocumentsService`<br>`missing` | `fail`<br>`type`<br>`date`<br>`metadata`<br>`missing`<br>`requireComplete`<br>`createStaffDocumentsService`<br>`responseSchemaReady`<br>`requireResponseSchema`<br>`actor`<br>`lockedRequest`<br>`reviews`<br>`snapshot`<br>`list`<br>`detail`<br>`responseRead`<br>`getCompanyResponse`<br>`recordCompanyResponse`<br>`audit`<br>`mutate`<br>`content` |
| `backend/src/services/staffTeachers.service.js` | `createStaffTeachersService` | `createStaffTeachersService`<br>`session`<br>`ready`<br>`scope`<br>`transaction`<br>`target`<br>`majors`<br>`validateMajor`<br>`audit`<br>`options`<br>`create`<br>`update`<br>`deactivate`<br>`resetPassword` |
| `backend/src/services/studentCoopProject.service.js` | `FILE_POLICY`<br>`MAX_FILE_SIZE`<br>`createStudentCoopProjectService` | `fail`<br>`onlyTopic`<br>`publicFile`<br>`createStudentCoopProjectService`<br>`student`<br>`projectData`<br>`readProject`<br>`saveTopic`<br>`listFiles`<br>`ownedPath`<br>`cleanup`<br>`upload`<br>`preview` |
| `backend/src/services/studentIdentity.js` | `STUDENT_EMAIL_DOMAINS`<br>`studentIdFromEmail` | — |
| `backend/src/services/studentProfileAggregate.service.js` | `FILE_ATTRIBUTES`<br>`OWNER_ATTRIBUTES`<br>`PROFILE_ATTRIBUTES`<br>`aggregateRevision`<br>`createStudentProfileAggregateService`<br>`difference` | `difference`<br>`aggregateRevision`<br>`createStudentProfileAggregateService`<br>`owner`<br>`snapshot`<br>`read`<br>`mutate`<br>`writeProfile`<br>`writeStudent`<br>`ownedChild`<br>`relationAttributes`<br>`childOperation`<br>`saveProfile`<br>`saveStudent`<br>`saveChild`<br>`prepareAggregate`<br>`applyAggregate`<br>`saveAggregate` |
| `backend/src/services/studentProfileContacts.js` | `CONTACT_FIELDS`<br>`LEGACY_FRIEND_FIELDS`<br>`normalizeContact`<br>`normalizeFriendContact`<br>`safeFacebookUrl` | `safeFacebookUrl`<br>`normalizeFriendContact`<br>`validFacebook`<br>`normalizeContact` |
| `backend/src/services/studentProfileEnglishTitle.js` | `englishTitleColumnReady` | `englishTitleColumnReady` |
| `backend/src/services/studentProfileFiles.service.js` | `DOCUMENT_MIME`<br>`IMAGE_MIME`<br>`createStudentProfileFilesService`<br>`signature` | `signature`<br>`createStudentProfileFilesService`<br>`ownedPath`<br>`discardStaged`<br>`discardUnreferencedStaged`<br>`validateFile`<br>`upload`<br>`persistDocument`<br>`uploadImport`<br>`documentRecord`<br>`changeDocument`<br>`preview`<br>`uploadImage`<br>`image` |
| `backend/src/services/studentProfileIntegrity.js` | `PROFILE_FIELDS`<br>`isCalendarDate`<br>`profileRevision`<br>`todayInBangkok` | `isCalendarDate`<br>`todayInBangkok`<br>`profileRevision` |
| `backend/src/services/studentProfileNationalId.js` | `createNationalIdStorage`<br>`normalizeNationalId` | `unavailable`<br>`normalizeNationalId`<br>`createNationalIdStorage`<br>`loadKey` |
| `backend/src/services/studentProfilePdf.client.js` | `extractProfilePdf`<br>`localProcessorUrl` | `localProcessorUrl`<br>`extractProfilePdf` |
| `backend/src/services/studentProfilePdfImport.service.js` | `createStudentProfilePdfImportService`<br>`fileInfo`<br>`normalizeField`<br>`recordIdentity`<br>`safeExtraction`<br>`validateDuplicates` | `recordIdentity`<br>`validateDuplicates`<br>`fileInfo`<br>`numericValue`<br>`normalizeField`<br>`safeExtraction`<br>`createStudentProfilePdfImportService`<br>`sign`<br>`receipt`<br>`committed`<br>`preview`<br>`status`<br>`review`<br>`commit`<br>`history` |
| `backend/src/services/studentProfileValidation.js` | `EDITABLE_PROFILE_FIELDS`<br>`EXTRA_PROFILE_FIELDS`<br>`PRIVATE_PROFILE_FIELDS`<br>`RELATIONS`<br>`STUDENT_FIELDS`<br>`UUID`<br>`fail`<br>`normalizeChild`<br>`normalizeProfile`<br>`normalizeStudent`<br>`object`<br>`revision`<br>`text`<br>`validateProfileState` | `fail`<br>`object`<br>`text`<br>`phone`<br>`date`<br>`gpa`<br>`integer`<br>`normalizeProfile`<br>`validateProfileState`<br>`normalizeStudent`<br>`normalizeChild`<br>`revision` |
| `backend/src/services/studentProjectLinks.service.js` | `createStudentProjectLinksService` | `fail`<br>`category`<br>`createStudentProjectLinksService`<br>`owner`<br>`read`<br>`save` |
| `backend/src/services/superAdmin.policy.js` | `ALL_PERMISSIONS`<br>`GOVERNANCE`<br>`PERMISSIONS`<br>`SETTINGS`<br>`allowed`<br>`developmentOnly`<br>`fail`<br>`listQuery`<br>`object`<br>`permissions`<br>`privilegedBody`<br>`requirePermission`<br>`safeAdmin`<br>`settingValue`<br>`strongPassword`<br>`text`<br>`uuid` | `developmentOnly`<br>`permissions`<br>`allowed`<br>`requirePermission`<br>`strongPassword`<br>`settingValue`<br>`privilegedBody`<br>`listQuery` |
| `backend/src/services/superAdmin.service.js` | `ADMIN_LOCK`<br>`createSuperAdminService` | `createSuperAdminService`<br>`model`<br>`settingRows`<br>`pageSize`<br>`overview`<br>`accounts`<br>`detail`<br>`expected`<br>`audit`<br>`privileged`<br>`protectGovernance`<br>`update`<br>`status`<br>`changePermissions`<br>`settings`<br>`updateSetting`<br>`logs`<br>`ownPassword`<br>`logout`<br>`revokeTeacher`<br>`own`<br>`membershipStatus` |
| `backend/src/services/superAdminAuth.service.js` | `adminReady`<br>`superAdminSession` | `adminReady`<br>`superAdminSession` |
| `backend/src/services/supervision.service.js` | `createSupervisionService` | `createSupervisionService`<br>`ready`<br>`teacher`<br>`owner`<br>`context`<br>`listTeacher`<br>`detail`<br>`issue`<br>`event`<br>`save`<br>`live`<br>`resend`<br>`scope` |
| `backend/src/services/supervisionResult.service.js` | `createSupervisionResultService` | `createSupervisionResultService`<br>`ready`<br>`scope`<br>`view`<br>`read`<br>`save`<br>`complete`<br>`physical`<br>`image` |
| `backend/src/services/supervisionResultRules.js` | `MAX_IMAGE_SIZE`<br>`resultInput`<br>`validateImage` | `resultInput`<br>`validateImage` |
| `backend/src/services/supervisionRules.js` | `body`<br>`fail`<br>`schedule`<br>`text`<br>`uuid` | `body`<br>`uuid`<br>`text`<br>`schedule` |
| `backend/src/services/teacherAdminGrant.service.js` | `credentialStamp`<br>`membershipReady`<br>`passwordGrant`<br>`principal`<br>`resolveAdminPrincipal`<br>`stampMatches` | `credentialStamp`<br>`stampMatches`<br>`membershipReady`<br>`passwordGrant`<br>`principal`<br>`resolveAdminPrincipal` |
| `backend/src/services/teacherAuth.service.js` | `TEACHER_PROFILE_FIELDS`<br>`issueTeacherToken`<br>`toSafeTeacherProfile` | `toSafeTeacherProfile`<br>`issueTeacherToken` |
| `backend/src/services/teacherDashboard.service.js` | `createTeacherDashboardService` | `createTeacherDashboardService`<br>`read` |
| `backend/src/services/teacherPassword.policy.js` | `FIRST_PASSWORD_PAGE`<br>`INITIAL_TEACHER_PASSWORD`<br>`fail`<br>`mustChangePassword`<br>`passwordPayload`<br>`requireChangedPassword`<br>`requireRevocationStorage`<br>`revokeTeacherSessions` | `mustChangePassword`<br>`requireChangedPassword`<br>`requireRevocationStorage`<br>`revokeTeacherSessions`<br>`passwordPayload` |
| `backend/src/services/teacherPassword.service.js` | `createTeacherPasswordService` | `createTeacherPasswordService`<br>`session`<br>`work` |
| `backend/src/services/teacherProfileImage.service.js` | `MAX_IMAGE`<br>`createTeacherProfileImageService` | `createTeacherProfileImageService`<br>`ready`<br>`actor`<br>`directory`<br>`ownedPath`<br>`read`<br>`save`<br>`remove` |
| `backend/src/services/teacherProjectDocuments.service.js` | `createTeacherProjectDocumentsService` | `safeLink`<br>`createTeacherProjectDocumentsService`<br>`teacher`<br>`owner`<br>`ready`<br>`category`<br>`physical`<br>`document`<br>`page`<br>`detail`<br>`file` |
| `backend/src/services/teacherSearch.service.js` | `filters`<br>`teacherListPagination`<br>`teacherPage` | `teacherListPagination`<br>`filters`<br>`teacherPage` |
| `backend/src/services/unifiedAuth.service.js` | `applicationSession`<br>`authorizeActor`<br>`createUnifiedAuthService` | `authorizeActor`<br>`applicationSession`<br>`createUnifiedAuthService`<br>`resolveCredentials` |
| `backend/src/validators/jobSubmission.validator.js` | `JOB_CATEGORIES`<br>`JobSubmissionValidationError`<br>`MAX_JOB_POSTINGS_PER_SUBMISSION`<br>`WORK_MODES`<br>`validateJobSubmissionPayload` | `isPlainObject`<br>`createCollector`<br>`rejectUnknownFields`<br>`requiredText`<br>`optionalText`<br>`normalizeEmail`<br>`integerInRange`<br>`normalizeWorkModes`<br>`normalizeCompany`<br>`normalizeJobPosting`<br>`normalizeCompanyName`<br>`validateJobSubmissionPayload` |
| `backend/src/validators/personName.validator.js` | `MAX_PERSON_NAME_LENGTH`<br>`isThaiPersonName` | `isThaiPersonName` |
| `backend/src/validators/roleWorkflow.validator.js` | `WorkflowError`<br>`decisionPayload`<br>`object`<br>`page`<br>`teacherSelfProfile`<br>`teacherUpdate`<br>`text`<br>`uuid` | `uuid`<br>`object`<br>`text`<br>`decisionPayload`<br>`teacherUpdate`<br>`teacherSelfProfile`<br>`page` |
| `backend/src/validators/staffTeachers.validator.js` | `teacherValues` | `teacherValues` |
| `backend/test/companyJobFixes.test.js` | — | `isolated`<br>`matches`<br>`fixture`<br>`searchMatch` |
| `backend/test/coopAcademicPostgres.test.js` | — | `inventory` |
| `backend/test/coopSubmissionPostgres.test.js` | — | `fingerprints` |
| `backend/test/coopTopicExamsDevelopment.test.js` | — | `saveLedger`<br>`request`<br>`login` |
| `backend/test/coopTopicExamsPostgres.test.js` | — | `request` |
| `backend/test/helpers/coopTopicExamsBrowser.cjs` | `runBrowser` | `runBrowser`<br>`page`<br>`login`<br>`hardReload`<br>`click`<br>`fields`<br>`successful` |
| `backend/test/mentorVerificationEmail.test.js` | — | `isolated`<br>`emailHarness`<br>`fixture`<br>`assertMail` |
| `backend/test/phase1.test.js` | — | `isolated`<br>`response`<br>`authHarness`<br>`googleFixture`<br>`mentorFixture`<br>`lock`<br>`tx`<br>`row`<br>`hold`<br>`matchesWhere`<br>`jobFixture` |
| `backend/test/studentEducationTrainingPostgres.test.js` | — | `fixture`<br>`dom` |
| `backend/test/studentProfileContacts.test.js` | — | `isolated`<br>`fixture`<br>`request` |
| `backend/test/studentProfilePostgres.test.js` | — | `dom` |
| `backend/test/studentProfileSkillsPostgres.test.js` | — | `dom` |

## Association Inventory — preserve all model relationships

Static declaration evidence only; not a live constraint validation. Dynamic aggregate relations remain defined through factories/registry even when not present as *.model.js files.

| Model File | Association | Target Model Identifier | Source Line |
| --- | --- | --- | ---: |
| `backend/src/models/company.model.js` | `hasMany` | `JobSubmission` | 6 |
| `backend/src/models/company.model.js` | `hasMany` | `CoopRequest` | 12 |
| `backend/src/models/company.model.js` | `hasMany` | `JobPosting` | 13 |
| `backend/src/models/company.model.js` | `hasMany` | `CompanyAccessToken` | 19 |
| `backend/src/models/companyAccessToken.model.js` | `belongsTo` | `Company` | 14 |
| `backend/src/models/companyAccessToken.model.js` | `belongsTo` | `JobSubmission` | 20 |
| `backend/src/models/companyEvaluation.model.js` | `belongsTo` | `Student` | 6 |
| `backend/src/models/companyEvaluation.model.js` | `belongsTo` | `Mentor` | 7 |
| `backend/src/models/companyResponse.model.js` | `belongsTo` | `m` | 5 |
| `backend/src/models/companyResponse.model.js` | `hasOne` | `CompanyResponse` | 6 |
| `backend/src/models/companyResponse.model.js` | `belongsTo` | `m` | 7 |
| `backend/src/models/companyResponse.model.js` | `belongsTo` | `m` | 8 |
| `backend/src/models/companyResponse.model.js` | `hasMany` | `m` | 9 |
| `backend/src/models/companyResponseHistory.model.js` | `belongsTo` | `m` | 5 |
| `backend/src/models/companyResponseHistory.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/coopActivity.model.js` | `belongsTo` | `m` | 13 |
| `backend/src/models/coopActivity.model.js` | `belongsTo` | `m` | 14 |
| `backend/src/models/coopActivity.model.js` | `hasMany` | `m` | 15 |
| `backend/src/models/coopActivityHistory.model.js` | `belongsTo` | `m` | 10 |
| `backend/src/models/coopActivityHistory.model.js` | `belongsTo` | `m` | 11 |
| `backend/src/models/coopDocument.model.js` | `belongsTo` | `m` | 5 |
| `backend/src/models/coopDocument.model.js` | `hasMany` | `CoopDocument` | 6 |
| `backend/src/models/coopDocument.model.js` | `hasMany` | `m` | 7 |
| `backend/src/models/coopDocumentRevision.model.js` | `belongsTo` | `m` | 5 |
| `backend/src/models/coopDocumentRevision.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/coopPrerequisiteCatalogCourse.model.js` | `belongsTo` | `CoopPrerequisiteCatalogProgram` | 5 |
| `backend/src/models/coopPrerequisiteCatalogCourse.model.js` | `belongsTo` | `DepartmentStaff` | 6 |
| `backend/src/models/coopPrerequisiteCatalogGrant.model.js` | `belongsTo` | `DepartmentStaff` | 5 |
| `backend/src/models/coopPrerequisiteCatalogGrant.model.js` | `belongsTo` | `CoopPrerequisiteCatalogProgram` | 6 |
| `backend/src/models/coopProject.model.js` | `belongsTo` | `Student` | 6 |
| `backend/src/models/coopProjectAdvisorRequest.model.js` | `belongsTo` | `CoopAcademicPeriod` | 6 |
| `backend/src/models/coopProjectAdvisorRequest.model.js` | `belongsTo` | `Student` | 7 |
| `backend/src/models/coopProjectAdvisorRequest.model.js` | `belongsTo` | `Teacher` | 8 |
| `backend/src/models/coopProjectLink.model.js` | `belongsTo` | `Student` | 11 |
| `backend/src/models/coopRequest.model.js` | `belongsTo` | `CoopAcademicPeriod` | 6 |
| `backend/src/models/coopRequest.model.js` | `hasMany` | `CoopRequestPrerequisiteCourse` | 7 |
| `backend/src/models/coopRequest.model.js` | `hasMany` | `CoopRequestReview` | 8 |
| `backend/src/models/coopRequest.model.js` | `belongsTo` | `Student` | 9 |
| `backend/src/models/coopRequest.model.js` | `belongsTo` | `Company` | 15 |
| `backend/src/models/coopRequest.model.js` | `belongsTo` | `JobPosting` | 16 |
| `backend/src/models/coopRequest.model.js` | `hasMany` | `CoopRequestDeliveryMethod` | 18 |
| `backend/src/models/coopRequestAcademicHistory.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/coopRequestAcademicHistory.model.js` | `belongsTo` | `m` | 7 |
| `backend/src/models/coopRequestAcademicHistory.model.js` | `belongsTo` | `m` | 8 |
| `backend/src/models/coopRequestAcademicState.model.js` | `belongsTo` | `m` | 4 |
| `backend/src/models/coopRequestDeliveryMethod.model.js` | `belongsTo` | `CoopRequest` | 6 |
| `backend/src/models/coopRequestPrerequisiteCourse.model.js` | `belongsTo` | `CoopRequest` | 6 |
| `backend/src/models/coopRequestReview.model.js` | `belongsTo` | `Student` | 5 |
| `backend/src/models/coopRequestReview.model.js` | `belongsTo` | `CoopRequest` | 6 |
| `backend/src/models/coopRequestReview.model.js` | `belongsTo` | `Teacher` | 11 |
| `backend/src/models/coopRequestReview.model.js` | `belongsTo` | `DepartmentStaff` | 16 |
| `backend/src/models/coopTopicDocument.model.js` | `belongsTo` | `Student` | 14 |
| `backend/src/models/coopTopicExam.model.js` | `belongsTo` | `Student` | 19 |
| `backend/src/models/coopTopicExam.model.js` | `belongsTo` | `CoopProject` | 20 |
| `backend/src/models/coopTopicExam.model.js` | `hasMany` | `CoopTopicExamCommitteeMember` | 21 |
| `backend/src/models/coopTopicExam.model.js` | `hasMany` | `CoopTopicExamHistory` | 22 |
| `backend/src/models/coopTopicExamCommitteeMember.model.js` | `belongsTo` | `CoopTopicExam` | 11 |
| `backend/src/models/coopTopicExamCommitteeMember.model.js` | `belongsTo` | `Teacher` | 12 |
| `backend/src/models/coopTopicExamHistory.model.js` | `belongsTo` | `CoopTopicExam` | 9 |
| `backend/src/models/jobPosting.model.js` | `belongsTo` | `Company` | 22 |
| `backend/src/models/jobPosting.model.js` | `hasMany` | `CoopRequest` | 28 |
| `backend/src/models/jobPosting.model.js` | `belongsTo` | `JobSubmission` | 29 |
| `backend/src/models/jobPosting.model.js` | `hasMany` | `JobPostingWorkMode` | 35 |
| `backend/src/models/jobPostingReview.model.js` | `belongsTo` | `JobPosting` | 5 |
| `backend/src/models/jobPostingReview.model.js` | `belongsTo` | `DepartmentStaff` | 10 |
| `backend/src/models/jobPostingWorkMode.model.js` | `belongsTo` | `JobPosting` | 8 |
| `backend/src/models/jobSubmission.model.js` | `belongsTo` | `Company` | 13 |
| `backend/src/models/jobSubmission.model.js` | `hasMany` | `JobPosting` | 19 |
| `backend/src/models/jobSubmission.model.js` | `hasMany` | `CompanyAccessToken` | 25 |
| `backend/src/models/mentor.model.js` | `belongsTo` | `Student` | 14 |
| `backend/src/models/mentor.model.js` | `hasMany` | `MentorToken` | 28 |
| `backend/src/models/mentorToken.model.js` | `belongsTo` | `Mentor` | 29 |
| `backend/src/models/student.model.js` | `hasOne` | `StudentProfile` | 40 |
| `backend/src/models/student.model.js` | `hasMany` | `StudentFile` | 49 |
| `backend/src/models/student.model.js` | `hasMany` | `CoopRequest` | 58 |
| `backend/src/models/student.model.js` | `hasOne` | `Mentor` | 74 |
| `backend/src/models/student.model.js` | `belongsTo` | `Teacher` | 88 |
| `backend/src/models/student.model.js` | `belongsTo` | `Teacher` | 104 |
| `backend/src/models/studentFile.model.js` | `belongsTo` | `Student` | 6 |
| `backend/src/models/studentProfile.model.js` | `belongsTo` | `Student` | 6 |
| `backend/src/models/supervisionAppointment.model.js` | `belongsTo` | `target` | 13 |
| `backend/src/models/supervisionAppointment.model.js` | `hasMany` | `m` | 14 |
| `backend/src/models/supervisionAppointment.model.js` | `hasOne` | `m` | 15 |
| `backend/src/models/supervisionAppointment.model.js` | `hasMany` | `m` | 16 |
| `backend/src/models/supervisionEvent.model.js` | `belongsTo` | `m` | 9 |
| `backend/src/models/supervisionImage.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/supervisionResult.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/supervisionResult.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/supervisionResult.model.js` | `hasMany` | `m` | 6 |
| `backend/src/models/supervisionResultRevision.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/supervisionResultRevision.model.js` | `belongsTo` | `m` | 6 |
| `backend/src/models/supervisionToken.model.js` | `belongsTo` | `m` | 8 |
| `backend/src/models/teacher.model.js` | `hasMany` | `Student` | 47 |
| `backend/src/models/teacher.model.js` | `hasMany` | `Student` | 63 |

## Router Declarations

Router-local literal paths only; role-specific factory prefixes/nested routers may add path segments. No endpoint was requested by Codex.

| Router | Method | Local Path | Source Line |
| --- | --- | --- | ---: |
| `backend/src/routes/auth.routes.js` | USE | `/google` | 15 |
| `backend/src/routes/auth.routes.js` | POST | `/register` | 18 |
| `backend/src/routes/auth.routes.js` | POST | `/login` | 20 |
| `backend/src/routes/auth.routes.js` | POST | `/unified-login` | 21 |
| `backend/src/routes/auth.routes.js` | GET | `/me` | 23 |
| `backend/src/routes/coopActivities.routes.js` | USE | `/student` | 8 |
| `backend/src/routes/coopActivities.routes.js` | USE | `/student` | 10 |
| `backend/src/routes/coopActivities.routes.js` | GET | `/student` | 11 |
| `backend/src/routes/coopActivities.routes.js` | GET | `/student/:id` | 12 |
| `backend/src/routes/coopActivities.routes.js` | USE | `/staff` | 13 |
| `backend/src/routes/coopActivities.routes.js` | GET | `/staff` | 14 |
| `backend/src/routes/coopActivities.routes.js` | GET | `/staff/:id` | 15 |
| `backend/src/routes/coopActivities.routes.js` | POST | `/staff` | 16 |
| `backend/src/routes/coopActivities.routes.js` | PUT | `/staff/:id` | 17 |
| `backend/src/routes/coopActivities.routes.js` | POST | `/staff/:id/cancel` | 18 |
| `backend/src/routes/coopPrerequisiteCatalog.routes.js` | GET | `/permissions` | 14 |
| `backend/src/routes/coopPrerequisiteCatalog.routes.js` | GET | `/` | 15 |
| `backend/src/routes/coopPrerequisiteCatalog.routes.js` | POST | `/` | 16 |
| `backend/src/routes/coopPrerequisiteCatalog.routes.js` | PATCH | `/:id` | 17 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/companies/search` | 27 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/companies/duplicate-check` | 28 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/class-advisor` | 30 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/department-head` | 31 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/prerequisite-catalog` | 32 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/job-postings/:id` | 33 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/me` | 34 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/:id/academic-courses` | 36 |
| `backend/src/routes/coopRequest.routes.js` | PATCH | `/:id/academic-courses/:courseCode` | 37 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/:id/company-response` | 38 |
| `backend/src/routes/coopRequest.routes.js` | GET | `/:id` | 39 |
| `backend/src/routes/coopRequest.routes.js` | POST | `/` | 40 |
| `backend/src/routes/coopRequest.routes.js` | PATCH | `/:id/cancel` | 41 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/me` | 27 |
| `backend/src/routes/coopTopicExams.routes.js` | PUT | `/me/document-url` | 28 |
| `backend/src/routes/coopTopicExams.routes.js` | POST | `/me/document` | 30 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/me/document/preview` | 38 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/me/document/download` | 39 |
| `backend/src/routes/coopTopicExams.routes.js` | USE | `/manage` | 40 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/manage/students` | 41 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/manage/teachers` | 42 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/manage/students/:id` | 43 |
| `backend/src/routes/coopTopicExams.routes.js` | PUT | `/manage/students/:id/review` | 44 |
| `backend/src/routes/coopTopicExams.routes.js` | PUT | `/manage/students/:id/schedule` | 45 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/manage/students/:id/document/preview` | 46 |
| `backend/src/routes/coopTopicExams.routes.js` | GET | `/manage/students/:id/document/download` | 47 |
| `backend/src/routes/googleAuth.routes.js` | GET | `/config` | 10 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/challenge` | 11 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/login` | 12 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/link/verify` | 13 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/link/confirm` | 14 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/onboard` | 15 |
| `backend/src/routes/googleAuth.routes.js` | GET | `/student/status` | 16 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/student/challenge` | 17 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/student/link` | 18 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/student/link/confirm` | 19 |
| `backend/src/routes/googleAuth.routes.js` | GET | `/teacher/status` | 20 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/teacher/challenge` | 21 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/teacher/link` | 22 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/teacher/link/confirm` | 23 |
| `backend/src/routes/googleAuth.routes.js` | GET | `/staff/status` | 24 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/staff/challenge` | 25 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/staff/link` | 26 |
| `backend/src/routes/googleAuth.routes.js` | POST | `/staff/link/confirm` | 27 |
| `backend/src/routes/internshipLogs.routes.js` | GET | `/mentor/weeks` | 13 |
| `backend/src/routes/internshipLogs.routes.js` | GET | `/mentor/weeks/:id` | 14 |
| `backend/src/routes/internshipLogs.routes.js` | POST | `/mentor/weeks/:id/review` | 15 |
| `backend/src/routes/internshipLogs.routes.js` | GET | `/overview` | 17 |
| `backend/src/routes/internshipLogs.routes.js` | GET | `/days/:date` | 18 |
| `backend/src/routes/internshipLogs.routes.js` | POST | `/days/:date` | 19 |
| `backend/src/routes/internshipLogs.routes.js` | PUT | `/days/:date` | 20 |
| `backend/src/routes/internshipLogs.routes.js` | POST | `/weeks/:date/submit` | 21 |
| `backend/src/routes/internshipLogs.routes.js` | POST | `/mentor-link` | 22 |
| `backend/src/routes/jobMatching.routes.js` | POST | `/me` | 23 |
| `backend/src/routes/jobMatching.routes.js` | GET | `/me/source` | 24 |
| `backend/src/routes/jobMatching.routes.js` | GET | `/me/jobs` | 25 |
| `backend/src/routes/jobSubmission.routes.js` | POST | `/` | 27 |
| `backend/src/routes/jobSubmission.routes.js` | GET | `/verify-email` | 38 |
| `backend/src/routes/jobSubmission.routes.js` | POST | `/verify-email` | 39 |
| `backend/src/routes/jobSubmission.routes.js` | POST | `/resend-verification` | 40 |
| `backend/src/routes/mentor.routes.js` | GET | `/me` | 21 |
| `backend/src/routes/mentor.routes.js` | POST | `/` | 31 |
| `backend/src/routes/mentor.routes.js` | PUT | `/me` | 41 |
| `backend/src/routes/mentor.routes.js` | DELETE | `/me` | 51 |
| `backend/src/routes/mentorVerification.routes.js` | GET | `/verify` | 18 |
| `backend/src/routes/mentorVerification.routes.js` | PUT | `/profile` | 23 |
| `backend/src/routes/mentorVerification.routes.js` | POST | `/confirm` | 28 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/auth/login` | 37 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/me` | 55 |
| `backend/src/routes/roleWorkflow.routes.js` | PATCH | `/me` | 56 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/me/profile-options` | 58 |
| `backend/src/routes/roleWorkflow.routes.js` | USE | `/me/profile-image` | 59 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/account-security` | 64 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/account-security` | 65 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/account-security/logout` | 66 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/admin-access` | 67 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/project-advisor-requests` | 69 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/project-advisor-requests/:id` | 70 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/project-advisor-requests/:id/accept` | 71 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/project-advisor-requests/:id/reject` | 72 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/coop-requests` | 74 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/coop-requests/:id` | 75 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/coop-requests/:id/approve` | 76 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/coop-requests/:id/reject` | 80 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/teachers` | 87 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/teachers/options` | 88 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/teachers/:id` | 89 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/teachers` | 90 |
| `backend/src/routes/roleWorkflow.routes.js` | PATCH | `/teachers/:id` | 91 |
| `backend/src/routes/roleWorkflow.routes.js` | PATCH | `/teachers/:id/deactivate` | 92 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/teachers/:id/reset-password` | 93 |
| `backend/src/routes/roleWorkflow.routes.js` | USE | `/coop-prerequisite-catalog` | 94 |
| `backend/src/routes/roleWorkflow.routes.js` | USE | `/document-requests` | 95 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/coop-requests/:id/cancel` | 96 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/job-postings` | 97 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/job-postings/:id` | 98 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/job-postings/:id/publish` | 99 |
| `backend/src/routes/roleWorkflow.routes.js` | POST | `/job-postings/:id/reject` | 100 |
| `backend/src/routes/roleWorkflow.routes.js` | GET | `/teachers` | 103 |
| `backend/src/routes/roleWorkflow.routes.js` | PATCH | `/teachers/:id` | 104 |
| `backend/src/routes/roleWorkflow.routes.js` | PATCH | `/students/:id/coop-advisor` | 105 |
| `backend/src/routes/staffAuth.routes.js` | POST | `/login` | 9 |
| `backend/src/routes/staffAuth.routes.js` | GET | `/me` | 10 |
| `backend/src/routes/staffDocuments.routes.js` | GET | `/` | 14 |
| `backend/src/routes/staffDocuments.routes.js` | GET | `/:id` | 15 |
| `backend/src/routes/staffDocuments.routes.js` | GET | `/:id/company-response` | 16 |
| `backend/src/routes/staffDocuments.routes.js` | GET | `/:id/company-response/history` | 17 |
| `backend/src/routes/staffDocuments.routes.js` | POST | `/:id/company-response` | 18 |
| `backend/src/routes/staffDocuments.routes.js` | PUT | `/:id/company-response` | 19 |
| `backend/src/routes/staffDocuments.routes.js` | GET | `/:id/placement-eligibility` | 20 |
| `backend/src/routes/staffDocuments.routes.js` | GET | `/:id/documents/:type/` | 23 |
| `backend/src/routes/studentCoop.routes.js` | GET | `/company-evaluation` | 16 |
| `backend/src/routes/studentCoop.routes.js` | PUT | `/company-evaluation` | 17 |
| `backend/src/routes/studentCoop.routes.js` | GET | `/project-advisor-request` | 19 |
| `backend/src/routes/studentCoop.routes.js` | POST | `/project-advisor-request` | 20 |
| `backend/src/routes/studentCoop.routes.js` | GET | `/project-advisors` | 21 |
| `backend/src/routes/studentCoop.routes.js` | GET | `/project-links/:category` | 37 |
| `backend/src/routes/studentCoop.routes.js` | PUT | `/project-links/:category` | 38 |
| `backend/src/routes/studentCoop.routes.js` | GET | `/project` | 43 |
| `backend/src/routes/studentCoop.routes.js` | PUT | `/project` | 44 |
| `backend/src/routes/studentCoop.routes.js` | GET | `/project-files` | 45 |
| `backend/src/routes/studentCoop.routes.js` | POST | `/${endpoint}` | 51 |
| `backend/src/routes/studentCoop.routes.js` | GET | `/project-files/:id/preview` | 56 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/pdf-import/preview` | 37 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/pdf-import/commit` | 38 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/pdf-import/status` | 39 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/pdf-import/review` | 40 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/pdf-import/history` | 41 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/aggregate` | 43 |
| `backend/src/routes/studentProfile.routes.js` | PATCH | `/aggregate` | 44 |
| `backend/src/routes/studentProfile.routes.js` | PUT | `/aggregate` | 45 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/` | 47 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/` | 48 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/` | 49 |
| `backend/src/routes/studentProfile.routes.js` | PATCH | `/` | 50 |
| `backend/src/routes/studentProfile.routes.js` | DELETE | `/` | 51 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/documents` | 53 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/documents/:id/download` | 54 |
| `backend/src/routes/studentProfile.routes.js` | PATCH | `/documents/:id` | 55 |
| `backend/src/routes/studentProfile.routes.js` | DELETE | `/documents/:id` | 56 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/documents/:fileType` | 57 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/me` | 63 |
| `backend/src/routes/studentProfile.routes.js` | PUT | `/me` | 64 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/` | 66 |
| `backend/src/routes/studentProfile.routes.js` | GET | `/profile-image` | 68 |
| `backend/src/routes/studentProfile.routes.js` | DELETE | `/profile-image` | 69 |
| `backend/src/routes/studentProfile.routes.js` | PUT | `/student-info` | 71 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/profile-image` | 73 |
| `backend/src/routes/studentProfile.routes.js` | POST | `/resume` | 95 |
| `backend/src/routes/studentProfile.routes.js` | PUT | `/` | 117 |
| `backend/src/routes/superAdmin.routes.js` | GET | `/me` | 25 |
| `backend/src/routes/superAdmin.routes.js` | GET | `/overview` | 26 |
| `backend/src/routes/superAdmin.routes.js` | GET | `/accounts` | 27 |
| `backend/src/routes/superAdmin.routes.js` | GET | `/accounts/:type/:id` | 28 |
| `backend/src/routes/superAdmin.routes.js` | PATCH | `/accounts/:type/:id` | 29 |
| `backend/src/routes/superAdmin.routes.js` | POST | `/accounts/:type/:id/status` | 30 |
| `backend/src/routes/superAdmin.routes.js` | PUT | `/accounts/super_admin/:id/permissions` | 31 |
| `backend/src/routes/superAdmin.routes.js` | PUT | `/accounts/teacher/:id/permissions` | 32 |
| `backend/src/routes/superAdmin.routes.js` | POST | `/memberships/teacher/:id/status` | 33 |
| `backend/src/routes/superAdmin.routes.js` | GET | `/permissions` | 34 |
| `backend/src/routes/superAdmin.routes.js` | GET | `/settings` | 35 |
| `backend/src/routes/superAdmin.routes.js` | PUT | `/settings/:key` | 36 |
| `backend/src/routes/superAdmin.routes.js` | GET | `/audit` | 37 |
| `backend/src/routes/superAdmin.routes.js` | POST | `/me/password` | 38 |
| `backend/src/routes/superAdmin.routes.js` | POST | `/logout` | 39 |
| `backend/src/routes/supervision.routes.js` | USE | `/mentor` | 18 |
| `backend/src/routes/supervision.routes.js` | GET | `/mentor/appointment` | 19 |
| `backend/src/routes/supervision.routes.js` | POST | `/mentor/confirm` | 20 |
| `backend/src/routes/supervision.routes.js` | GET | `/student` | 21 |
| `backend/src/routes/supervision.routes.js` | GET | `/student/appointments/:appointment/visits/:visit/result` | 22 |
| `backend/src/routes/supervision.routes.js` | GET | `/student/appointments/:appointment/visits/:visit/result/images/:image` | 23 |
| `backend/src/routes/supervision.routes.js` | USE | `/teacher` | 27 |
| `backend/src/routes/supervision.routes.js` | POST | `${resultRoot}/complete` | 32 |
| `backend/src/routes/supervision.routes.js` | GET | `${resultRoot}/images/:image` | 33 |
| `backend/src/routes/supervision.routes.js` | GET | `/teacher/students` | 37 |
| `backend/src/routes/supervision.routes.js` | GET | `/teacher/students/:id` | 38 |
| `backend/src/routes/supervision.routes.js` | POST | `/teacher/students/:id/appointments/:appointment/link` | 43 |
| `backend/src/routes/teacher.routes.js` | GET | `/` | 13 |
| `backend/src/routes/teacherDashboard.routes.js` | GET | `/` | 11 |
| `backend/src/routes/teacherProfileImage.routes.js` | GET | `/` | 15 |
| `backend/src/routes/teacherProfileImage.routes.js` | POST | `/` | 19 |
| `backend/src/routes/teacherProfileImage.routes.js` | DELETE | `/` | 26 |
| `backend/src/routes/teacherProjectDocuments.routes.js` | GET | `/viewer-assets/:asset` | 26 |
| `backend/src/routes/teacherProjectDocuments.routes.js` | GET | `/viewer-assets/:group/:asset` | 27 |
| `backend/src/routes/teacherProjectDocuments.routes.js` | GET | `/students` | 40 |
| `backend/src/routes/teacherProjectDocuments.routes.js` | GET | `/students/:studentId` | 41 |
| `backend/src/routes/teacherProjectDocuments.routes.js` | GET | `/students/:studentId/documents/:category/files/:fileId/${action}` | 42 |

## Dependency Installation Inventory — 5,230 Paths

ตามข้อยกเว้นของงาน: ไม่อ่าน Package Source ทุกไฟล์. รายการทุก Path ด้านล่างสืบทอด Purpose/Owner/Status จากกลุ่ม npm package; ownership ไม่ได้แปลว่าไฟล์ทุกไฟล์เป็น Runtime import. Preserve native addons/platform assets/CLI shims/licenses and generated metadata.

### .bin — 27 files

**KEEP**. Purpose: npm CLI launchers. Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/.bin/node-gyp-build
backend/node_modules/.bin/node-gyp-build-optional
backend/node_modules/.bin/node-gyp-build-optional.cmd
backend/node_modules/.bin/node-gyp-build-optional.ps1
backend/node_modules/.bin/node-gyp-build-test
backend/node_modules/.bin/node-gyp-build-test.cmd
backend/node_modules/.bin/node-gyp-build-test.ps1
backend/node_modules/.bin/node-gyp-build.cmd
backend/node_modules/.bin/node-gyp-build.ps1
backend/node_modules/.bin/nodemon
backend/node_modules/.bin/nodemon.cmd
backend/node_modules/.bin/nodemon.ps1
backend/node_modules/.bin/nodetouch
backend/node_modules/.bin/nodetouch.cmd
backend/node_modules/.bin/nodetouch.ps1
backend/node_modules/.bin/pdf-parse
backend/node_modules/.bin/pdf-parse.cmd
backend/node_modules/.bin/pdf-parse.ps1
backend/node_modules/.bin/prettier
backend/node_modules/.bin/prettier.cmd
backend/node_modules/.bin/prettier.ps1
backend/node_modules/.bin/semver
backend/node_modules/.bin/semver.cmd
backend/node_modules/.bin/semver.ps1
backend/node_modules/.bin/uuid
backend/node_modules/.bin/uuid.cmd
backend/node_modules/.bin/uuid.ps1
```

### .package-lock.json — 1 files

**GENERATED — retained**. Purpose: npm-generated metadata/cache. Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/.package-lock.json
```

### @napi-rs/canvas — 8 files

**KEEP**. Purpose: npm package @napi-rs/canvas (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/@napi-rs/canvas/LICENSE
backend/node_modules/@napi-rs/canvas/README.md
backend/node_modules/@napi-rs/canvas/geometry.js
backend/node_modules/@napi-rs/canvas/index.d.ts
backend/node_modules/@napi-rs/canvas/index.js
backend/node_modules/@napi-rs/canvas/js-binding.js
backend/node_modules/@napi-rs/canvas/load-image.js
backend/node_modules/@napi-rs/canvas/package.json
```

### @napi-rs/canvas-win32-x64-msvc — 4 files

**KEEP**. Purpose: npm package @napi-rs/canvas-win32-x64-msvc (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/@napi-rs/canvas-win32-x64-msvc/README.md
backend/node_modules/@napi-rs/canvas-win32-x64-msvc/icudtl.dat
backend/node_modules/@napi-rs/canvas-win32-x64-msvc/package.json
backend/node_modules/@napi-rs/canvas-win32-x64-msvc/skia.win32-x64-msvc.node
```

### @types/debug — 4 files

**KEEP**. Purpose: npm package @types/debug (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/@types/debug/LICENSE
backend/node_modules/@types/debug/README.md
backend/node_modules/@types/debug/index.d.ts
backend/node_modules/@types/debug/package.json
```

### @types/ms — 4 files

**KEEP**. Purpose: npm package @types/ms (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/@types/ms/LICENSE
backend/node_modules/@types/ms/README.md
backend/node_modules/@types/ms/index.d.ts
backend/node_modules/@types/ms/package.json
```

### @types/node — 91 files

**KEEP**. Purpose: npm package @types/node (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/@types/node/LICENSE
backend/node_modules/@types/node/README.md
backend/node_modules/@types/node/assert.d.ts
backend/node_modules/@types/node/assert/strict.d.ts
backend/node_modules/@types/node/async_hooks.d.ts
backend/node_modules/@types/node/buffer.buffer.d.ts
backend/node_modules/@types/node/buffer.d.ts
backend/node_modules/@types/node/child_process.d.ts
backend/node_modules/@types/node/cluster.d.ts
backend/node_modules/@types/node/console.d.ts
backend/node_modules/@types/node/constants.d.ts
backend/node_modules/@types/node/crypto.d.ts
backend/node_modules/@types/node/dgram.d.ts
backend/node_modules/@types/node/diagnostics_channel.d.ts
backend/node_modules/@types/node/dns.d.ts
backend/node_modules/@types/node/dns/promises.d.ts
backend/node_modules/@types/node/domain.d.ts
backend/node_modules/@types/node/events.d.ts
backend/node_modules/@types/node/ffi.d.ts
backend/node_modules/@types/node/fs.d.ts
backend/node_modules/@types/node/fs/promises.d.ts
backend/node_modules/@types/node/globals.d.ts
backend/node_modules/@types/node/globals.typedarray.d.ts
backend/node_modules/@types/node/http.d.ts
backend/node_modules/@types/node/http2.d.ts
backend/node_modules/@types/node/https.d.ts
backend/node_modules/@types/node/index.d.ts
backend/node_modules/@types/node/inspector.d.ts
backend/node_modules/@types/node/inspector.generated.d.ts
backend/node_modules/@types/node/inspector/promises.d.ts
backend/node_modules/@types/node/module.d.ts
backend/node_modules/@types/node/net.d.ts
backend/node_modules/@types/node/os.d.ts
backend/node_modules/@types/node/package.json
backend/node_modules/@types/node/path.d.ts
backend/node_modules/@types/node/path/posix.d.ts
backend/node_modules/@types/node/path/win32.d.ts
backend/node_modules/@types/node/perf_hooks.d.ts
backend/node_modules/@types/node/process.d.ts
backend/node_modules/@types/node/punycode.d.ts
backend/node_modules/@types/node/querystring.d.ts
backend/node_modules/@types/node/quic.d.ts
backend/node_modules/@types/node/readline.d.ts
backend/node_modules/@types/node/readline/promises.d.ts
backend/node_modules/@types/node/repl.d.ts
backend/node_modules/@types/node/sea.d.ts
backend/node_modules/@types/node/sqlite.d.ts
backend/node_modules/@types/node/stream.d.ts
backend/node_modules/@types/node/stream/consumers.d.ts
backend/node_modules/@types/node/stream/iter.d.ts
backend/node_modules/@types/node/stream/promises.d.ts
backend/node_modules/@types/node/stream/web.d.ts
backend/node_modules/@types/node/string_decoder.d.ts
backend/node_modules/@types/node/test.d.ts
backend/node_modules/@types/node/test/reporters.d.ts
backend/node_modules/@types/node/timers.d.ts
backend/node_modules/@types/node/timers/promises.d.ts
backend/node_modules/@types/node/tls.d.ts
backend/node_modules/@types/node/trace_events.d.ts
backend/node_modules/@types/node/ts5.6/buffer.buffer.d.ts
backend/node_modules/@types/node/ts5.6/compatibility/float16array.d.ts
backend/node_modules/@types/node/ts5.6/globals.typedarray.d.ts
backend/node_modules/@types/node/ts5.6/index.d.ts
backend/node_modules/@types/node/ts5.7/compatibility/float16array.d.ts
backend/node_modules/@types/node/ts5.7/index.d.ts
backend/node_modules/@types/node/tty.d.ts
backend/node_modules/@types/node/url.d.ts
backend/node_modules/@types/node/util.d.ts
backend/node_modules/@types/node/util/types.d.ts
backend/node_modules/@types/node/v8.d.ts
backend/node_modules/@types/node/vm.d.ts
backend/node_modules/@types/node/wasi.d.ts
backend/node_modules/@types/node/web-globals/abortcontroller.d.ts
backend/node_modules/@types/node/web-globals/blob.d.ts
backend/node_modules/@types/node/web-globals/console.d.ts
backend/node_modules/@types/node/web-globals/crypto.d.ts
backend/node_modules/@types/node/web-globals/domexception.d.ts
backend/node_modules/@types/node/web-globals/encoding.d.ts
backend/node_modules/@types/node/web-globals/events.d.ts
backend/node_modules/@types/node/web-globals/fetch.d.ts
backend/node_modules/@types/node/web-globals/importmeta.d.ts
backend/node_modules/@types/node/web-globals/messaging.d.ts
backend/node_modules/@types/node/web-globals/navigator.d.ts
backend/node_modules/@types/node/web-globals/performance.d.ts
backend/node_modules/@types/node/web-globals/storage.d.ts
backend/node_modules/@types/node/web-globals/streams.d.ts
backend/node_modules/@types/node/web-globals/timers.d.ts
backend/node_modules/@types/node/web-globals/url.d.ts
backend/node_modules/@types/node/worker_threads.d.ts
backend/node_modules/@types/node/zlib.d.ts
backend/node_modules/@types/node/zlib/iter.d.ts
```

### @types/validator — 207 files

**KEEP**. Purpose: npm package @types/validator (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/@types/validator/LICENSE
backend/node_modules/@types/validator/README.md
backend/node_modules/@types/validator/es/lib/blacklist.d.ts
backend/node_modules/@types/validator/es/lib/contains.d.ts
backend/node_modules/@types/validator/es/lib/equals.d.ts
backend/node_modules/@types/validator/es/lib/escape.d.ts
backend/node_modules/@types/validator/es/lib/isAbaRouting.d.ts
backend/node_modules/@types/validator/es/lib/isAfter.d.ts
backend/node_modules/@types/validator/es/lib/isAlpha.d.ts
backend/node_modules/@types/validator/es/lib/isAlphanumeric.d.ts
backend/node_modules/@types/validator/es/lib/isAscii.d.ts
backend/node_modules/@types/validator/es/lib/isBIC.d.ts
backend/node_modules/@types/validator/es/lib/isBase32.d.ts
backend/node_modules/@types/validator/es/lib/isBase58.d.ts
backend/node_modules/@types/validator/es/lib/isBase64.d.ts
backend/node_modules/@types/validator/es/lib/isBefore.d.ts
backend/node_modules/@types/validator/es/lib/isBoolean.d.ts
backend/node_modules/@types/validator/es/lib/isBtcAddress.d.ts
backend/node_modules/@types/validator/es/lib/isByteLength.d.ts
backend/node_modules/@types/validator/es/lib/isCreditCard.d.ts
backend/node_modules/@types/validator/es/lib/isCurrency.d.ts
backend/node_modules/@types/validator/es/lib/isDataURI.d.ts
backend/node_modules/@types/validator/es/lib/isDate.d.ts
backend/node_modules/@types/validator/es/lib/isDecimal.d.ts
backend/node_modules/@types/validator/es/lib/isDivisibleBy.d.ts
backend/node_modules/@types/validator/es/lib/isEAN.d.ts
backend/node_modules/@types/validator/es/lib/isEmail.d.ts
backend/node_modules/@types/validator/es/lib/isEmpty.d.ts
backend/node_modules/@types/validator/es/lib/isEthereumAddress.d.ts
backend/node_modules/@types/validator/es/lib/isFQDN.d.ts
backend/node_modules/@types/validator/es/lib/isFloat.d.ts
backend/node_modules/@types/validator/es/lib/isFullWidth.d.ts
backend/node_modules/@types/validator/es/lib/isHSL.d.ts
backend/node_modules/@types/validator/es/lib/isHalfWidth.d.ts
backend/node_modules/@types/validator/es/lib/isHash.d.ts
backend/node_modules/@types/validator/es/lib/isHexColor.d.ts
backend/node_modules/@types/validator/es/lib/isHexadecimal.d.ts
backend/node_modules/@types/validator/es/lib/isIBAN.d.ts
backend/node_modules/@types/validator/es/lib/isIP.d.ts
backend/node_modules/@types/validator/es/lib/isIPRange.d.ts
backend/node_modules/@types/validator/es/lib/isISBN.d.ts
backend/node_modules/@types/validator/es/lib/isISIN.d.ts
backend/node_modules/@types/validator/es/lib/isISO15924.d.ts
backend/node_modules/@types/validator/es/lib/isISO31661Alpha2.d.ts
backend/node_modules/@types/validator/es/lib/isISO31661Alpha3.d.ts
backend/node_modules/@types/validator/es/lib/isISO31661Numeric.d.ts
backend/node_modules/@types/validator/es/lib/isISO4217.d.ts
backend/node_modules/@types/validator/es/lib/isISO6346.d.ts
backend/node_modules/@types/validator/es/lib/isISO6391.d.ts
backend/node_modules/@types/validator/es/lib/isISO8601.d.ts
backend/node_modules/@types/validator/es/lib/isISRC.d.ts
backend/node_modules/@types/validator/es/lib/isISSN.d.ts
backend/node_modules/@types/validator/es/lib/isIdentityCard.d.ts
backend/node_modules/@types/validator/es/lib/isIn.d.ts
backend/node_modules/@types/validator/es/lib/isInt.d.ts
backend/node_modules/@types/validator/es/lib/isJSON.d.ts
backend/node_modules/@types/validator/es/lib/isJWT.d.ts
backend/node_modules/@types/validator/es/lib/isLatLong.d.ts
backend/node_modules/@types/validator/es/lib/isLength.d.ts
backend/node_modules/@types/validator/es/lib/isLicensePlate.d.ts
backend/node_modules/@types/validator/es/lib/isLocale.d.ts
backend/node_modules/@types/validator/es/lib/isLowercase.d.ts
backend/node_modules/@types/validator/es/lib/isLuhnNumber.d.ts
backend/node_modules/@types/validator/es/lib/isMACAddress.d.ts
backend/node_modules/@types/validator/es/lib/isMD5.d.ts
backend/node_modules/@types/validator/es/lib/isMagnetURI.d.ts
backend/node_modules/@types/validator/es/lib/isMailtoURI.d.ts
backend/node_modules/@types/validator/es/lib/isMimeType.d.ts
backend/node_modules/@types/validator/es/lib/isMobilePhone.d.ts
backend/node_modules/@types/validator/es/lib/isMongoId.d.ts
backend/node_modules/@types/validator/es/lib/isMultibyte.d.ts
backend/node_modules/@types/validator/es/lib/isNumeric.d.ts
backend/node_modules/@types/validator/es/lib/isOctal.d.ts
backend/node_modules/@types/validator/es/lib/isPassportNumber.d.ts
backend/node_modules/@types/validator/es/lib/isPort.d.ts
backend/node_modules/@types/validator/es/lib/isPostalCode.d.ts
backend/node_modules/@types/validator/es/lib/isRFC3339.d.ts
backend/node_modules/@types/validator/es/lib/isRgbColor.d.ts
backend/node_modules/@types/validator/es/lib/isSemVer.d.ts
backend/node_modules/@types/validator/es/lib/isSlug.d.ts
backend/node_modules/@types/validator/es/lib/isStrongPassword.d.ts
backend/node_modules/@types/validator/es/lib/isSurrogatePair.d.ts
backend/node_modules/@types/validator/es/lib/isTaxID.d.ts
backend/node_modules/@types/validator/es/lib/isTime.d.ts
backend/node_modules/@types/validator/es/lib/isULID.d.ts
backend/node_modules/@types/validator/es/lib/isURL.d.ts
backend/node_modules/@types/validator/es/lib/isUUID.d.ts
backend/node_modules/@types/validator/es/lib/isUppercase.d.ts
backend/node_modules/@types/validator/es/lib/isVAT.d.ts
backend/node_modules/@types/validator/es/lib/isVariableWidth.d.ts
backend/node_modules/@types/validator/es/lib/isWhitelisted.d.ts
backend/node_modules/@types/validator/es/lib/ltrim.d.ts
backend/node_modules/@types/validator/es/lib/matches.d.ts
backend/node_modules/@types/validator/es/lib/normalizeEmail.d.ts
backend/node_modules/@types/validator/es/lib/rtrim.d.ts
backend/node_modules/@types/validator/es/lib/stripLow.d.ts
backend/node_modules/@types/validator/es/lib/toBoolean.d.ts
backend/node_modules/@types/validator/es/lib/toDate.d.ts
backend/node_modules/@types/validator/es/lib/toFloat.d.ts
backend/node_modules/@types/validator/es/lib/toInt.d.ts
backend/node_modules/@types/validator/es/lib/trim.d.ts
backend/node_modules/@types/validator/es/lib/unescape.d.ts
backend/node_modules/@types/validator/es/lib/whitelist.d.ts
backend/node_modules/@types/validator/index.d.ts
backend/node_modules/@types/validator/lib/blacklist.d.ts
backend/node_modules/@types/validator/lib/contains.d.ts
backend/node_modules/@types/validator/lib/equals.d.ts
backend/node_modules/@types/validator/lib/escape.d.ts
backend/node_modules/@types/validator/lib/isAbaRouting.d.ts
backend/node_modules/@types/validator/lib/isAfter.d.ts
backend/node_modules/@types/validator/lib/isAlpha.d.ts
backend/node_modules/@types/validator/lib/isAlphanumeric.d.ts
backend/node_modules/@types/validator/lib/isAscii.d.ts
backend/node_modules/@types/validator/lib/isBIC.d.ts
backend/node_modules/@types/validator/lib/isBase32.d.ts
backend/node_modules/@types/validator/lib/isBase58.d.ts
backend/node_modules/@types/validator/lib/isBase64.d.ts
backend/node_modules/@types/validator/lib/isBefore.d.ts
backend/node_modules/@types/validator/lib/isBoolean.d.ts
backend/node_modules/@types/validator/lib/isBtcAddress.d.ts
backend/node_modules/@types/validator/lib/isByteLength.d.ts
backend/node_modules/@types/validator/lib/isCreditCard.d.ts
backend/node_modules/@types/validator/lib/isCurrency.d.ts
backend/node_modules/@types/validator/lib/isDataURI.d.ts
backend/node_modules/@types/validator/lib/isDate.d.ts
backend/node_modules/@types/validator/lib/isDecimal.d.ts
backend/node_modules/@types/validator/lib/isDivisibleBy.d.ts
backend/node_modules/@types/validator/lib/isEAN.d.ts
backend/node_modules/@types/validator/lib/isEmail.d.ts
backend/node_modules/@types/validator/lib/isEmpty.d.ts
backend/node_modules/@types/validator/lib/isEthereumAddress.d.ts
backend/node_modules/@types/validator/lib/isFQDN.d.ts
backend/node_modules/@types/validator/lib/isFloat.d.ts
backend/node_modules/@types/validator/lib/isFullWidth.d.ts
backend/node_modules/@types/validator/lib/isHSL.d.ts
backend/node_modules/@types/validator/lib/isHalfWidth.d.ts
backend/node_modules/@types/validator/lib/isHash.d.ts
backend/node_modules/@types/validator/lib/isHexColor.d.ts
backend/node_modules/@types/validator/lib/isHexadecimal.d.ts
backend/node_modules/@types/validator/lib/isIBAN.d.ts
backend/node_modules/@types/validator/lib/isIMEI.d.ts
backend/node_modules/@types/validator/lib/isIP.d.ts
backend/node_modules/@types/validator/lib/isIPRange.d.ts
backend/node_modules/@types/validator/lib/isISBN.d.ts
backend/node_modules/@types/validator/lib/isISIN.d.ts
backend/node_modules/@types/validator/lib/isISO15924.d.ts
backend/node_modules/@types/validator/lib/isISO31661Alpha2.d.ts
backend/node_modules/@types/validator/lib/isISO31661Alpha3.d.ts
backend/node_modules/@types/validator/lib/isISO31661Numeric.d.ts
backend/node_modules/@types/validator/lib/isISO4217.d.ts
backend/node_modules/@types/validator/lib/isISO6346.d.ts
backend/node_modules/@types/validator/lib/isISO6391.d.ts
backend/node_modules/@types/validator/lib/isISO8601.d.ts
backend/node_modules/@types/validator/lib/isISRC.d.ts
backend/node_modules/@types/validator/lib/isISSN.d.ts
backend/node_modules/@types/validator/lib/isIdentityCard.d.ts
backend/node_modules/@types/validator/lib/isIn.d.ts
backend/node_modules/@types/validator/lib/isInt.d.ts
backend/node_modules/@types/validator/lib/isJSON.d.ts
backend/node_modules/@types/validator/lib/isJWT.d.ts
backend/node_modules/@types/validator/lib/isLatLong.d.ts
backend/node_modules/@types/validator/lib/isLength.d.ts
backend/node_modules/@types/validator/lib/isLicensePlate.d.ts
backend/node_modules/@types/validator/lib/isLocale.d.ts
backend/node_modules/@types/validator/lib/isLowercase.d.ts
backend/node_modules/@types/validator/lib/isLuhnNumber.d.ts
backend/node_modules/@types/validator/lib/isMACAddress.d.ts
backend/node_modules/@types/validator/lib/isMD5.d.ts
backend/node_modules/@types/validator/lib/isMagnetURI.d.ts
backend/node_modules/@types/validator/lib/isMailtoURI.d.ts
backend/node_modules/@types/validator/lib/isMimeType.d.ts
backend/node_modules/@types/validator/lib/isMobilePhone.d.ts
backend/node_modules/@types/validator/lib/isMongoId.d.ts
backend/node_modules/@types/validator/lib/isMultibyte.d.ts
backend/node_modules/@types/validator/lib/isNumeric.d.ts
backend/node_modules/@types/validator/lib/isOctal.d.ts
backend/node_modules/@types/validator/lib/isPassportNumber.d.ts
backend/node_modules/@types/validator/lib/isPort.d.ts
backend/node_modules/@types/validator/lib/isPostalCode.d.ts
backend/node_modules/@types/validator/lib/isRFC3339.d.ts
backend/node_modules/@types/validator/lib/isRgbColor.d.ts
backend/node_modules/@types/validator/lib/isSemVer.d.ts
backend/node_modules/@types/validator/lib/isSlug.d.ts
backend/node_modules/@types/validator/lib/isStrongPassword.d.ts
backend/node_modules/@types/validator/lib/isSurrogatePair.d.ts
backend/node_modules/@types/validator/lib/isTaxID.d.ts
backend/node_modules/@types/validator/lib/isTime.d.ts
backend/node_modules/@types/validator/lib/isULID.d.ts
backend/node_modules/@types/validator/lib/isURL.d.ts
backend/node_modules/@types/validator/lib/isUUID.d.ts
backend/node_modules/@types/validator/lib/isUppercase.d.ts
backend/node_modules/@types/validator/lib/isVAT.d.ts
backend/node_modules/@types/validator/lib/isVariableWidth.d.ts
backend/node_modules/@types/validator/lib/isWhitelisted.d.ts
backend/node_modules/@types/validator/lib/ltrim.d.ts
backend/node_modules/@types/validator/lib/matches.d.ts
backend/node_modules/@types/validator/lib/normalizeEmail.d.ts
backend/node_modules/@types/validator/lib/rtrim.d.ts
backend/node_modules/@types/validator/lib/stripLow.d.ts
backend/node_modules/@types/validator/lib/toBoolean.d.ts
backend/node_modules/@types/validator/lib/toDate.d.ts
backend/node_modules/@types/validator/lib/toFloat.d.ts
backend/node_modules/@types/validator/lib/toInt.d.ts
backend/node_modules/@types/validator/lib/trim.d.ts
backend/node_modules/@types/validator/lib/unescape.d.ts
backend/node_modules/@types/validator/lib/whitelist.d.ts
backend/node_modules/@types/validator/package.json
```

### accepts — 5 files

**KEEP**. Purpose: npm package accepts (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/accepts/HISTORY.md
backend/node_modules/accepts/LICENSE
backend/node_modules/accepts/README.md
backend/node_modules/accepts/index.js
backend/node_modules/accepts/package.json
```

### anymatch — 5 files

**KEEP**. Purpose: npm package anymatch (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/anymatch/LICENSE
backend/node_modules/anymatch/README.md
backend/node_modules/anymatch/index.d.ts
backend/node_modules/anymatch/index.js
backend/node_modules/anymatch/package.json
```

### append-field — 8 files

**KEEP**. Purpose: npm package append-field (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/append-field/.npmignore
backend/node_modules/append-field/LICENSE
backend/node_modules/append-field/README.md
backend/node_modules/append-field/index.js
backend/node_modules/append-field/lib/parse-path.js
backend/node_modules/append-field/lib/set-value.js
backend/node_modules/append-field/package.json
backend/node_modules/append-field/test/forms.js
```

### balanced-match — 13 files

**KEEP**. Purpose: npm package balanced-match (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/balanced-match/LICENSE.md
backend/node_modules/balanced-match/README.md
backend/node_modules/balanced-match/dist/commonjs/index.d.ts
backend/node_modules/balanced-match/dist/commonjs/index.d.ts.map
backend/node_modules/balanced-match/dist/commonjs/index.js
backend/node_modules/balanced-match/dist/commonjs/index.js.map
backend/node_modules/balanced-match/dist/commonjs/package.json
backend/node_modules/balanced-match/dist/esm/index.d.ts
backend/node_modules/balanced-match/dist/esm/index.d.ts.map
backend/node_modules/balanced-match/dist/esm/index.js
backend/node_modules/balanced-match/dist/esm/index.js.map
backend/node_modules/balanced-match/dist/esm/package.json
backend/node_modules/balanced-match/package.json
```

### bcrypt — 38 files

**KEEP**. Purpose: npm package bcrypt (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/bcrypt/.dockerignore
backend/node_modules/bcrypt/.editorconfig
backend/node_modules/bcrypt/.github/workflows/build-pack-publish.yml
backend/node_modules/bcrypt/.github/workflows/ci.yaml
backend/node_modules/bcrypt/CHANGELOG.md
backend/node_modules/bcrypt/Dockerfile
backend/node_modules/bcrypt/Dockerfile-alpine
backend/node_modules/bcrypt/ISSUE_TEMPLATE.md
backend/node_modules/bcrypt/LICENSE
backend/node_modules/bcrypt/Makefile
backend/node_modules/bcrypt/README.md
backend/node_modules/bcrypt/SECURITY.md
backend/node_modules/bcrypt/bcrypt.js
backend/node_modules/bcrypt/binding.gyp
backend/node_modules/bcrypt/build-all.sh
backend/node_modules/bcrypt/examples/async_compare.js
backend/node_modules/bcrypt/examples/forever_gen_salt.js
backend/node_modules/bcrypt/package.json
backend/node_modules/bcrypt/prebuilds/darwin-arm64/bcrypt.node
backend/node_modules/bcrypt/prebuilds/darwin-x64/bcrypt.node
backend/node_modules/bcrypt/prebuilds/linux-arm/bcrypt.glibc.node
backend/node_modules/bcrypt/prebuilds/linux-arm/bcrypt.musl.node
backend/node_modules/bcrypt/prebuilds/linux-arm64/bcrypt.glibc.node
backend/node_modules/bcrypt/prebuilds/linux-arm64/bcrypt.musl.node
backend/node_modules/bcrypt/prebuilds/linux-x64/bcrypt.glibc.node
backend/node_modules/bcrypt/prebuilds/linux-x64/bcrypt.musl.node
backend/node_modules/bcrypt/prebuilds/win32-arm64/bcrypt.node
backend/node_modules/bcrypt/prebuilds/win32-x64/bcrypt.node
backend/node_modules/bcrypt/promises.js
backend/node_modules/bcrypt/src/bcrypt.cc
backend/node_modules/bcrypt/src/bcrypt_node.cc
backend/node_modules/bcrypt/src/blowfish.cc
backend/node_modules/bcrypt/src/node_blf.h
backend/node_modules/bcrypt/test/async.test.js
backend/node_modules/bcrypt/test/implementation.test.js
backend/node_modules/bcrypt/test/promise.test.js
backend/node_modules/bcrypt/test/repetitions.test.js
backend/node_modules/bcrypt/test/sync.test.js
```

### binary-extensions — 7 files

**KEEP**. Purpose: npm package binary-extensions (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/binary-extensions/binary-extensions.json
backend/node_modules/binary-extensions/binary-extensions.json.d.ts
backend/node_modules/binary-extensions/index.d.ts
backend/node_modules/binary-extensions/index.js
backend/node_modules/binary-extensions/license
backend/node_modules/binary-extensions/package.json
backend/node_modules/binary-extensions/readme.md
```

### body-parser — 16 files

**KEEP**. Purpose: npm package body-parser (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/body-parser/LICENSE
backend/node_modules/body-parser/README.md
backend/node_modules/body-parser/index.js
backend/node_modules/body-parser/lib/read.js
backend/node_modules/body-parser/lib/types/json.js
backend/node_modules/body-parser/lib/types/raw.js
backend/node_modules/body-parser/lib/types/text.js
backend/node_modules/body-parser/lib/types/urlencoded.js
backend/node_modules/body-parser/lib/utils.js
backend/node_modules/body-parser/node_modules/content-type/LICENSE
backend/node_modules/body-parser/node_modules/content-type/README.md
backend/node_modules/body-parser/node_modules/content-type/dist/index.d.ts
backend/node_modules/body-parser/node_modules/content-type/dist/index.js
backend/node_modules/body-parser/node_modules/content-type/dist/index.js.map
backend/node_modules/body-parser/node_modules/content-type/package.json
backend/node_modules/body-parser/package.json
```

### brace-expansion — 13 files

**KEEP**. Purpose: npm package brace-expansion (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/brace-expansion/LICENSE
backend/node_modules/brace-expansion/README.md
backend/node_modules/brace-expansion/dist/commonjs/index.d.ts
backend/node_modules/brace-expansion/dist/commonjs/index.d.ts.map
backend/node_modules/brace-expansion/dist/commonjs/index.js
backend/node_modules/brace-expansion/dist/commonjs/index.js.map
backend/node_modules/brace-expansion/dist/commonjs/package.json
backend/node_modules/brace-expansion/dist/esm/index.d.ts
backend/node_modules/brace-expansion/dist/esm/index.d.ts.map
backend/node_modules/brace-expansion/dist/esm/index.js
backend/node_modules/brace-expansion/dist/esm/index.js.map
backend/node_modules/brace-expansion/dist/esm/package.json
backend/node_modules/brace-expansion/package.json
```

### braces — 10 files

**KEEP**. Purpose: npm package braces (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/braces/LICENSE
backend/node_modules/braces/README.md
backend/node_modules/braces/index.js
backend/node_modules/braces/lib/compile.js
backend/node_modules/braces/lib/constants.js
backend/node_modules/braces/lib/expand.js
backend/node_modules/braces/lib/parse.js
backend/node_modules/braces/lib/stringify.js
backend/node_modules/braces/lib/utils.js
backend/node_modules/braces/package.json
```

### buffer-equal-constant-time — 7 files

**KEEP**. Purpose: npm package buffer-equal-constant-time (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/buffer-equal-constant-time/.npmignore
backend/node_modules/buffer-equal-constant-time/.travis.yml
backend/node_modules/buffer-equal-constant-time/LICENSE.txt
backend/node_modules/buffer-equal-constant-time/README.md
backend/node_modules/buffer-equal-constant-time/index.js
backend/node_modules/buffer-equal-constant-time/package.json
backend/node_modules/buffer-equal-constant-time/test.js
```

### busboy — 22 files

**KEEP**. Purpose: npm package busboy (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/busboy/.eslintrc.js
backend/node_modules/busboy/.github/workflows/ci.yml
backend/node_modules/busboy/.github/workflows/lint.yml
backend/node_modules/busboy/LICENSE
backend/node_modules/busboy/README.md
backend/node_modules/busboy/bench/bench-multipart-fields-100mb-big.js
backend/node_modules/busboy/bench/bench-multipart-fields-100mb-small.js
backend/node_modules/busboy/bench/bench-multipart-files-100mb-big.js
backend/node_modules/busboy/bench/bench-multipart-files-100mb-small.js
backend/node_modules/busboy/bench/bench-urlencoded-fields-100pairs-small.js
backend/node_modules/busboy/bench/bench-urlencoded-fields-900pairs-small-alt.js
backend/node_modules/busboy/lib/index.js
backend/node_modules/busboy/lib/types/multipart.js
backend/node_modules/busboy/lib/types/urlencoded.js
backend/node_modules/busboy/lib/utils.js
backend/node_modules/busboy/package.json
backend/node_modules/busboy/test/common.js
backend/node_modules/busboy/test/test-types-multipart-charsets.js
backend/node_modules/busboy/test/test-types-multipart-stream-pause.js
backend/node_modules/busboy/test/test-types-multipart.js
backend/node_modules/busboy/test/test-types-urlencoded.js
backend/node_modules/busboy/test/test.js
```

### bytes — 5 files

**KEEP**. Purpose: npm package bytes (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/bytes/History.md
backend/node_modules/bytes/LICENSE
backend/node_modules/bytes/Readme.md
backend/node_modules/bytes/index.js
backend/node_modules/bytes/package.json
```

### call-bind-apply-helpers — 21 files

**KEEP**. Purpose: npm package call-bind-apply-helpers (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/call-bind-apply-helpers/.eslintrc
backend/node_modules/call-bind-apply-helpers/.github/FUNDING.yml
backend/node_modules/call-bind-apply-helpers/.nycrc
backend/node_modules/call-bind-apply-helpers/CHANGELOG.md
backend/node_modules/call-bind-apply-helpers/LICENSE
backend/node_modules/call-bind-apply-helpers/README.md
backend/node_modules/call-bind-apply-helpers/actualApply.d.ts
backend/node_modules/call-bind-apply-helpers/actualApply.js
backend/node_modules/call-bind-apply-helpers/applyBind.d.ts
backend/node_modules/call-bind-apply-helpers/applyBind.js
backend/node_modules/call-bind-apply-helpers/functionApply.d.ts
backend/node_modules/call-bind-apply-helpers/functionApply.js
backend/node_modules/call-bind-apply-helpers/functionCall.d.ts
backend/node_modules/call-bind-apply-helpers/functionCall.js
backend/node_modules/call-bind-apply-helpers/index.d.ts
backend/node_modules/call-bind-apply-helpers/index.js
backend/node_modules/call-bind-apply-helpers/package.json
backend/node_modules/call-bind-apply-helpers/reflectApply.d.ts
backend/node_modules/call-bind-apply-helpers/reflectApply.js
backend/node_modules/call-bind-apply-helpers/test/index.js
backend/node_modules/call-bind-apply-helpers/tsconfig.json
```

### call-bound — 11 files

**KEEP**. Purpose: npm package call-bound (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/call-bound/.eslintrc
backend/node_modules/call-bound/.github/FUNDING.yml
backend/node_modules/call-bound/.nycrc
backend/node_modules/call-bound/CHANGELOG.md
backend/node_modules/call-bound/LICENSE
backend/node_modules/call-bound/README.md
backend/node_modules/call-bound/index.d.ts
backend/node_modules/call-bound/index.js
backend/node_modules/call-bound/package.json
backend/node_modules/call-bound/test/index.js
backend/node_modules/call-bound/tsconfig.json
```

### chokidar — 8 files

**KEEP**. Purpose: npm package chokidar (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/chokidar/LICENSE
backend/node_modules/chokidar/README.md
backend/node_modules/chokidar/index.js
backend/node_modules/chokidar/lib/constants.js
backend/node_modules/chokidar/lib/fsevents-handler.js
backend/node_modules/chokidar/lib/nodefs-handler.js
backend/node_modules/chokidar/package.json
backend/node_modules/chokidar/types/index.d.ts
```

### content-disposition — 4 files

**KEEP**. Purpose: npm package content-disposition (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/content-disposition/LICENSE
backend/node_modules/content-disposition/README.md
backend/node_modules/content-disposition/index.js
backend/node_modules/content-disposition/package.json
```

### content-type — 5 files

**KEEP**. Purpose: npm package content-type (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/content-type/HISTORY.md
backend/node_modules/content-type/LICENSE
backend/node_modules/content-type/README.md
backend/node_modules/content-type/index.js
backend/node_modules/content-type/package.json
```

### cookie — 5 files

**KEEP**. Purpose: npm package cookie (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/cookie/LICENSE
backend/node_modules/cookie/README.md
backend/node_modules/cookie/SECURITY.md
backend/node_modules/cookie/index.js
backend/node_modules/cookie/package.json
```

### cookie-signature — 5 files

**KEEP**. Purpose: npm package cookie-signature (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/cookie-signature/History.md
backend/node_modules/cookie-signature/LICENSE
backend/node_modules/cookie-signature/Readme.md
backend/node_modules/cookie-signature/index.js
backend/node_modules/cookie-signature/package.json
```

### cors — 4 files

**KEEP**. Purpose: npm package cors (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/cors/LICENSE
backend/node_modules/cors/README.md
backend/node_modules/cors/lib/index.js
backend/node_modules/cors/package.json
```

### debug — 7 files

**KEEP**. Purpose: npm package debug (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/debug/LICENSE
backend/node_modules/debug/README.md
backend/node_modules/debug/package.json
backend/node_modules/debug/src/browser.js
backend/node_modules/debug/src/common.js
backend/node_modules/debug/src/index.js
backend/node_modules/debug/src/node.js
```

### depd — 6 files

**KEEP**. Purpose: npm package depd (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/depd/History.md
backend/node_modules/depd/LICENSE
backend/node_modules/depd/Readme.md
backend/node_modules/depd/index.js
backend/node_modules/depd/lib/browser/index.js
backend/node_modules/depd/package.json
```

### dotenv — 14 files

**KEEP**. Purpose: npm package dotenv (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/dotenv/CHANGELOG.md
backend/node_modules/dotenv/LICENSE
backend/node_modules/dotenv/README-es.md
backend/node_modules/dotenv/README.md
backend/node_modules/dotenv/SECURITY.md
backend/node_modules/dotenv/config.d.ts
backend/node_modules/dotenv/config.js
backend/node_modules/dotenv/lib/cli-options.js
backend/node_modules/dotenv/lib/env-options.js
backend/node_modules/dotenv/lib/main.d.ts
backend/node_modules/dotenv/lib/main.js
backend/node_modules/dotenv/package.json
backend/node_modules/dotenv/skills/dotenv/SKILL.md
backend/node_modules/dotenv/skills/dotenvx/SKILL.md
```

### dottie — 4 files

**KEEP**. Purpose: npm package dottie (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/dottie/LICENSE
backend/node_modules/dottie/README.md
backend/node_modules/dottie/dottie.js
backend/node_modules/dottie/package.json
```

### dunder-proto — 15 files

**KEEP**. Purpose: npm package dunder-proto (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/dunder-proto/.eslintrc
backend/node_modules/dunder-proto/.github/FUNDING.yml
backend/node_modules/dunder-proto/.nycrc
backend/node_modules/dunder-proto/CHANGELOG.md
backend/node_modules/dunder-proto/LICENSE
backend/node_modules/dunder-proto/README.md
backend/node_modules/dunder-proto/get.d.ts
backend/node_modules/dunder-proto/get.js
backend/node_modules/dunder-proto/package.json
backend/node_modules/dunder-proto/set.d.ts
backend/node_modules/dunder-proto/set.js
backend/node_modules/dunder-proto/test/get.js
backend/node_modules/dunder-proto/test/index.js
backend/node_modules/dunder-proto/test/set.js
backend/node_modules/dunder-proto/tsconfig.json
```

### ecdsa-sig-formatter — 7 files

**KEEP**. Purpose: npm package ecdsa-sig-formatter (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/ecdsa-sig-formatter/CODEOWNERS
backend/node_modules/ecdsa-sig-formatter/LICENSE
backend/node_modules/ecdsa-sig-formatter/README.md
backend/node_modules/ecdsa-sig-formatter/package.json
backend/node_modules/ecdsa-sig-formatter/src/ecdsa-sig-formatter.d.ts
backend/node_modules/ecdsa-sig-formatter/src/ecdsa-sig-formatter.js
backend/node_modules/ecdsa-sig-formatter/src/param-bytes-for-alg.js
```

### ee-first — 4 files

**KEEP**. Purpose: npm package ee-first (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/ee-first/LICENSE
backend/node_modules/ee-first/README.md
backend/node_modules/ee-first/index.js
backend/node_modules/ee-first/package.json
```

### encodeurl — 4 files

**KEEP**. Purpose: npm package encodeurl (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/encodeurl/LICENSE
backend/node_modules/encodeurl/README.md
backend/node_modules/encodeurl/index.js
backend/node_modules/encodeurl/package.json
```

### es-define-property — 11 files

**KEEP**. Purpose: npm package es-define-property (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/es-define-property/.eslintrc
backend/node_modules/es-define-property/.github/FUNDING.yml
backend/node_modules/es-define-property/.nycrc
backend/node_modules/es-define-property/CHANGELOG.md
backend/node_modules/es-define-property/LICENSE
backend/node_modules/es-define-property/README.md
backend/node_modules/es-define-property/index.d.ts
backend/node_modules/es-define-property/index.js
backend/node_modules/es-define-property/package.json
backend/node_modules/es-define-property/test/index.js
backend/node_modules/es-define-property/tsconfig.json
```

### es-errors — 22 files

**KEEP**. Purpose: npm package es-errors (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/es-errors/.eslintrc
backend/node_modules/es-errors/.github/FUNDING.yml
backend/node_modules/es-errors/CHANGELOG.md
backend/node_modules/es-errors/LICENSE
backend/node_modules/es-errors/README.md
backend/node_modules/es-errors/eval.d.ts
backend/node_modules/es-errors/eval.js
backend/node_modules/es-errors/index.d.ts
backend/node_modules/es-errors/index.js
backend/node_modules/es-errors/package.json
backend/node_modules/es-errors/range.d.ts
backend/node_modules/es-errors/range.js
backend/node_modules/es-errors/ref.d.ts
backend/node_modules/es-errors/ref.js
backend/node_modules/es-errors/syntax.d.ts
backend/node_modules/es-errors/syntax.js
backend/node_modules/es-errors/test/index.js
backend/node_modules/es-errors/tsconfig.json
backend/node_modules/es-errors/type.d.ts
backend/node_modules/es-errors/type.js
backend/node_modules/es-errors/uri.d.ts
backend/node_modules/es-errors/uri.js
```

### es-object-atoms — 16 files

**KEEP**. Purpose: npm package es-object-atoms (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/es-object-atoms/.eslintrc
backend/node_modules/es-object-atoms/.github/FUNDING.yml
backend/node_modules/es-object-atoms/CHANGELOG.md
backend/node_modules/es-object-atoms/LICENSE
backend/node_modules/es-object-atoms/README.md
backend/node_modules/es-object-atoms/RequireObjectCoercible.d.ts
backend/node_modules/es-object-atoms/RequireObjectCoercible.js
backend/node_modules/es-object-atoms/ToObject.d.ts
backend/node_modules/es-object-atoms/ToObject.js
backend/node_modules/es-object-atoms/index.d.ts
backend/node_modules/es-object-atoms/index.js
backend/node_modules/es-object-atoms/isObject.d.ts
backend/node_modules/es-object-atoms/isObject.js
backend/node_modules/es-object-atoms/package.json
backend/node_modules/es-object-atoms/test/index.js
backend/node_modules/es-object-atoms/tsconfig.json
```

### escape-html — 4 files

**KEEP**. Purpose: npm package escape-html (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/escape-html/LICENSE
backend/node_modules/escape-html/Readme.md
backend/node_modules/escape-html/index.js
backend/node_modules/escape-html/package.json
```

### etag — 5 files

**KEEP**. Purpose: npm package etag (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/etag/HISTORY.md
backend/node_modules/etag/LICENSE
backend/node_modules/etag/README.md
backend/node_modules/etag/index.js
backend/node_modules/etag/package.json
```

### express — 10 files

**KEEP**. Purpose: npm package express (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/express/LICENSE
backend/node_modules/express/Readme.md
backend/node_modules/express/index.js
backend/node_modules/express/lib/application.js
backend/node_modules/express/lib/express.js
backend/node_modules/express/lib/request.js
backend/node_modules/express/lib/response.js
backend/node_modules/express/lib/utils.js
backend/node_modules/express/lib/view.js
backend/node_modules/express/package.json
```

### express-rate-limit — 9 files

**KEEP**. Purpose: npm package express-rate-limit (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/express-rate-limit/dist/index.cjs
backend/node_modules/express-rate-limit/dist/index.d.cts
backend/node_modules/express-rate-limit/dist/index.d.mts
backend/node_modules/express-rate-limit/dist/index.d.ts
backend/node_modules/express-rate-limit/dist/index.mjs
backend/node_modules/express-rate-limit/license
backend/node_modules/express-rate-limit/package.json
backend/node_modules/express-rate-limit/readme.md
backend/node_modules/express-rate-limit/tsconfig.json
```

### fill-range — 4 files

**KEEP**. Purpose: npm package fill-range (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/fill-range/LICENSE
backend/node_modules/fill-range/README.md
backend/node_modules/fill-range/index.js
backend/node_modules/fill-range/package.json
```

### finalhandler — 5 files

**KEEP**. Purpose: npm package finalhandler (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/finalhandler/HISTORY.md
backend/node_modules/finalhandler/LICENSE
backend/node_modules/finalhandler/README.md
backend/node_modules/finalhandler/index.js
backend/node_modules/finalhandler/package.json
```

### forwarded — 5 files

**KEEP**. Purpose: npm package forwarded (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/forwarded/HISTORY.md
backend/node_modules/forwarded/LICENSE
backend/node_modules/forwarded/README.md
backend/node_modules/forwarded/index.js
backend/node_modules/forwarded/package.json
```

### fresh — 5 files

**KEEP**. Purpose: npm package fresh (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/fresh/HISTORY.md
backend/node_modules/fresh/LICENSE
backend/node_modules/fresh/README.md
backend/node_modules/fresh/index.js
backend/node_modules/fresh/package.json
```

### function-bind — 12 files

**KEEP**. Purpose: npm package function-bind (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/function-bind/.eslintrc
backend/node_modules/function-bind/.github/FUNDING.yml
backend/node_modules/function-bind/.github/SECURITY.md
backend/node_modules/function-bind/.nycrc
backend/node_modules/function-bind/CHANGELOG.md
backend/node_modules/function-bind/LICENSE
backend/node_modules/function-bind/README.md
backend/node_modules/function-bind/implementation.js
backend/node_modules/function-bind/index.js
backend/node_modules/function-bind/package.json
backend/node_modules/function-bind/test/.eslintrc
backend/node_modules/function-bind/test/index.js
```

### get-intrinsic — 9 files

**KEEP**. Purpose: npm package get-intrinsic (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/get-intrinsic/.eslintrc
backend/node_modules/get-intrinsic/.github/FUNDING.yml
backend/node_modules/get-intrinsic/.nycrc
backend/node_modules/get-intrinsic/CHANGELOG.md
backend/node_modules/get-intrinsic/LICENSE
backend/node_modules/get-intrinsic/README.md
backend/node_modules/get-intrinsic/index.js
backend/node_modules/get-intrinsic/package.json
backend/node_modules/get-intrinsic/test/GetIntrinsic.js
```

### get-proto — 15 files

**KEEP**. Purpose: npm package get-proto (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/get-proto/.eslintrc
backend/node_modules/get-proto/.github/FUNDING.yml
backend/node_modules/get-proto/.nycrc
backend/node_modules/get-proto/CHANGELOG.md
backend/node_modules/get-proto/LICENSE
backend/node_modules/get-proto/Object.getPrototypeOf.d.ts
backend/node_modules/get-proto/Object.getPrototypeOf.js
backend/node_modules/get-proto/README.md
backend/node_modules/get-proto/Reflect.getPrototypeOf.d.ts
backend/node_modules/get-proto/Reflect.getPrototypeOf.js
backend/node_modules/get-proto/index.d.ts
backend/node_modules/get-proto/index.js
backend/node_modules/get-proto/package.json
backend/node_modules/get-proto/test/index.js
backend/node_modules/get-proto/tsconfig.json
```

### glob-parent — 5 files

**KEEP**. Purpose: npm package glob-parent (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/glob-parent/CHANGELOG.md
backend/node_modules/glob-parent/LICENSE
backend/node_modules/glob-parent/README.md
backend/node_modules/glob-parent/index.js
backend/node_modules/glob-parent/package.json
```

### gopd — 12 files

**KEEP**. Purpose: npm package gopd (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/gopd/.eslintrc
backend/node_modules/gopd/.github/FUNDING.yml
backend/node_modules/gopd/CHANGELOG.md
backend/node_modules/gopd/LICENSE
backend/node_modules/gopd/README.md
backend/node_modules/gopd/gOPD.d.ts
backend/node_modules/gopd/gOPD.js
backend/node_modules/gopd/index.d.ts
backend/node_modules/gopd/index.js
backend/node_modules/gopd/package.json
backend/node_modules/gopd/test/index.js
backend/node_modules/gopd/tsconfig.json
```

### has-flag — 4 files

**KEEP**. Purpose: npm package has-flag (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/has-flag/index.js
backend/node_modules/has-flag/license
backend/node_modules/has-flag/package.json
backend/node_modules/has-flag/readme.md
```

### has-symbols — 16 files

**KEEP**. Purpose: npm package has-symbols (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/has-symbols/.eslintrc
backend/node_modules/has-symbols/.github/FUNDING.yml
backend/node_modules/has-symbols/.nycrc
backend/node_modules/has-symbols/CHANGELOG.md
backend/node_modules/has-symbols/LICENSE
backend/node_modules/has-symbols/README.md
backend/node_modules/has-symbols/index.d.ts
backend/node_modules/has-symbols/index.js
backend/node_modules/has-symbols/package.json
backend/node_modules/has-symbols/shams.d.ts
backend/node_modules/has-symbols/shams.js
backend/node_modules/has-symbols/test/index.js
backend/node_modules/has-symbols/test/shams/core-js.js
backend/node_modules/has-symbols/test/shams/get-own-property-symbols.js
backend/node_modules/has-symbols/test/tests.js
backend/node_modules/has-symbols/tsconfig.json
```

### hasown — 10 files

**KEEP**. Purpose: npm package hasown (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/hasown/.github/FUNDING.yml
backend/node_modules/hasown/.nycrc
backend/node_modules/hasown/CHANGELOG.md
backend/node_modules/hasown/LICENSE
backend/node_modules/hasown/README.md
backend/node_modules/hasown/eslint.config.mjs
backend/node_modules/hasown/index.d.ts
backend/node_modules/hasown/index.js
backend/node_modules/hasown/package.json
backend/node_modules/hasown/tsconfig.json
```

### http-errors — 5 files

**KEEP**. Purpose: npm package http-errors (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/http-errors/HISTORY.md
backend/node_modules/http-errors/LICENSE
backend/node_modules/http-errors/README.md
backend/node_modules/http-errors/index.js
backend/node_modules/http-errors/package.json
```

### iconv-lite — 27 files

**KEEP**. Purpose: npm package iconv-lite (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/iconv-lite/LICENSE
backend/node_modules/iconv-lite/README.md
backend/node_modules/iconv-lite/encodings/dbcs-codec.js
backend/node_modules/iconv-lite/encodings/dbcs-data.js
backend/node_modules/iconv-lite/encodings/index.js
backend/node_modules/iconv-lite/encodings/internal.js
backend/node_modules/iconv-lite/encodings/sbcs-codec.js
backend/node_modules/iconv-lite/encodings/sbcs-data-generated.js
backend/node_modules/iconv-lite/encodings/sbcs-data.js
backend/node_modules/iconv-lite/encodings/tables/big5-added.json
backend/node_modules/iconv-lite/encodings/tables/cp936.json
backend/node_modules/iconv-lite/encodings/tables/cp949.json
backend/node_modules/iconv-lite/encodings/tables/cp950.json
backend/node_modules/iconv-lite/encodings/tables/eucjp.json
backend/node_modules/iconv-lite/encodings/tables/gb18030-ranges.json
backend/node_modules/iconv-lite/encodings/tables/gbk-added.json
backend/node_modules/iconv-lite/encodings/tables/shiftjis.json
backend/node_modules/iconv-lite/encodings/utf16.js
backend/node_modules/iconv-lite/encodings/utf32.js
backend/node_modules/iconv-lite/encodings/utf7.js
backend/node_modules/iconv-lite/lib/bom-handling.js
backend/node_modules/iconv-lite/lib/helpers/merge-exports.js
backend/node_modules/iconv-lite/lib/index.d.ts
backend/node_modules/iconv-lite/lib/index.js
backend/node_modules/iconv-lite/lib/streams.js
backend/node_modules/iconv-lite/package.json
backend/node_modules/iconv-lite/types/encodings.d.ts
```

### ignore-by-default — 4 files

**KEEP**. Purpose: npm package ignore-by-default (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/ignore-by-default/LICENSE
backend/node_modules/ignore-by-default/README.md
backend/node_modules/ignore-by-default/index.js
backend/node_modules/ignore-by-default/package.json
```

### inflection — 7 files

**KEEP**. Purpose: npm package inflection (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/inflection/.vscode/settings.json
backend/node_modules/inflection/CHANGELOG.md
backend/node_modules/inflection/LICENSE
backend/node_modules/inflection/README.md
backend/node_modules/inflection/lib/inflection.js
backend/node_modules/inflection/package.json
backend/node_modules/inflection/vite.config.js
```

### inherits — 5 files

**KEEP**. Purpose: npm package inherits (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/inherits/LICENSE
backend/node_modules/inherits/README.md
backend/node_modules/inherits/inherits.js
backend/node_modules/inherits/inherits_browser.js
backend/node_modules/inherits/package.json
```

### ip-address — 30 files

**KEEP**. Purpose: npm package ip-address (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/ip-address/LICENSE
backend/node_modules/ip-address/README.md
backend/node_modules/ip-address/dist/address-error.d.ts
backend/node_modules/ip-address/dist/address-error.js
backend/node_modules/ip-address/dist/address-error.js.map
backend/node_modules/ip-address/dist/common.d.ts
backend/node_modules/ip-address/dist/common.js
backend/node_modules/ip-address/dist/common.js.map
backend/node_modules/ip-address/dist/ip-address.d.ts
backend/node_modules/ip-address/dist/ip-address.js
backend/node_modules/ip-address/dist/ip-address.js.map
backend/node_modules/ip-address/dist/ipv4.d.ts
backend/node_modules/ip-address/dist/ipv4.js
backend/node_modules/ip-address/dist/ipv4.js.map
backend/node_modules/ip-address/dist/ipv6.d.ts
backend/node_modules/ip-address/dist/ipv6.js
backend/node_modules/ip-address/dist/ipv6.js.map
backend/node_modules/ip-address/dist/v4/constants.d.ts
backend/node_modules/ip-address/dist/v4/constants.js
backend/node_modules/ip-address/dist/v4/constants.js.map
backend/node_modules/ip-address/dist/v6/constants.d.ts
backend/node_modules/ip-address/dist/v6/constants.js
backend/node_modules/ip-address/dist/v6/constants.js.map
backend/node_modules/ip-address/dist/v6/helpers.d.ts
backend/node_modules/ip-address/dist/v6/helpers.js
backend/node_modules/ip-address/dist/v6/helpers.js.map
backend/node_modules/ip-address/dist/v6/regular-expressions.d.ts
backend/node_modules/ip-address/dist/v6/regular-expressions.js
backend/node_modules/ip-address/dist/v6/regular-expressions.js.map
backend/node_modules/ip-address/package.json
```

### ipaddr.js — 6 files

**KEEP**. Purpose: npm package ipaddr.js (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/ipaddr.js/LICENSE
backend/node_modules/ipaddr.js/README.md
backend/node_modules/ipaddr.js/ipaddr.min.js
backend/node_modules/ipaddr.js/lib/ipaddr.js
backend/node_modules/ipaddr.js/lib/ipaddr.js.d.ts
backend/node_modules/ipaddr.js/package.json
```

### is-binary-path — 5 files

**KEEP**. Purpose: npm package is-binary-path (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/is-binary-path/index.d.ts
backend/node_modules/is-binary-path/index.js
backend/node_modules/is-binary-path/license
backend/node_modules/is-binary-path/package.json
backend/node_modules/is-binary-path/readme.md
```

### is-extglob — 4 files

**KEEP**. Purpose: npm package is-extglob (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/is-extglob/LICENSE
backend/node_modules/is-extglob/README.md
backend/node_modules/is-extglob/index.js
backend/node_modules/is-extglob/package.json
```

### is-glob — 4 files

**KEEP**. Purpose: npm package is-glob (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/is-glob/LICENSE
backend/node_modules/is-glob/README.md
backend/node_modules/is-glob/index.js
backend/node_modules/is-glob/package.json
```

### is-number — 4 files

**KEEP**. Purpose: npm package is-number (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/is-number/LICENSE
backend/node_modules/is-number/README.md
backend/node_modules/is-number/index.js
backend/node_modules/is-number/package.json
```

### is-promise — 6 files

**KEEP**. Purpose: npm package is-promise (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/is-promise/LICENSE
backend/node_modules/is-promise/index.d.ts
backend/node_modules/is-promise/index.js
backend/node_modules/is-promise/index.mjs
backend/node_modules/is-promise/package.json
backend/node_modules/is-promise/readme.md
```

### jsonwebtoken — 15 files

**KEEP**. Purpose: npm package jsonwebtoken (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/jsonwebtoken/LICENSE
backend/node_modules/jsonwebtoken/README.md
backend/node_modules/jsonwebtoken/decode.js
backend/node_modules/jsonwebtoken/index.js
backend/node_modules/jsonwebtoken/lib/JsonWebTokenError.js
backend/node_modules/jsonwebtoken/lib/NotBeforeError.js
backend/node_modules/jsonwebtoken/lib/TokenExpiredError.js
backend/node_modules/jsonwebtoken/lib/asymmetricKeyDetailsSupported.js
backend/node_modules/jsonwebtoken/lib/psSupported.js
backend/node_modules/jsonwebtoken/lib/rsaPssKeyDetailsSupported.js
backend/node_modules/jsonwebtoken/lib/timespan.js
backend/node_modules/jsonwebtoken/lib/validateAsymmetricKey.js
backend/node_modules/jsonwebtoken/package.json
backend/node_modules/jsonwebtoken/sign.js
backend/node_modules/jsonwebtoken/verify.js
```

### jwa — 5 files

**KEEP**. Purpose: npm package jwa (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/jwa/LICENSE
backend/node_modules/jwa/README.md
backend/node_modules/jwa/index.js
backend/node_modules/jwa/opslevel.yml
backend/node_modules/jwa/package.json
```

### jws — 10 files

**KEEP**. Purpose: npm package jws (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/jws/CHANGELOG.md
backend/node_modules/jws/LICENSE
backend/node_modules/jws/index.js
backend/node_modules/jws/lib/data-stream.js
backend/node_modules/jws/lib/sign-stream.js
backend/node_modules/jws/lib/tostring.js
backend/node_modules/jws/lib/verify-stream.js
backend/node_modules/jws/opslevel.yml
backend/node_modules/jws/package.json
backend/node_modules/jws/readme.md
```

### lodash — 1051 files

**KEEP**. Purpose: npm package lodash (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash/LICENSE
backend/node_modules/lodash/README.md
backend/node_modules/lodash/_DataView.js
backend/node_modules/lodash/_Hash.js
backend/node_modules/lodash/_LazyWrapper.js
backend/node_modules/lodash/_ListCache.js
backend/node_modules/lodash/_LodashWrapper.js
backend/node_modules/lodash/_Map.js
backend/node_modules/lodash/_MapCache.js
backend/node_modules/lodash/_Promise.js
backend/node_modules/lodash/_Set.js
backend/node_modules/lodash/_SetCache.js
backend/node_modules/lodash/_Stack.js
backend/node_modules/lodash/_Symbol.js
backend/node_modules/lodash/_Uint8Array.js
backend/node_modules/lodash/_WeakMap.js
backend/node_modules/lodash/_apply.js
backend/node_modules/lodash/_arrayAggregator.js
backend/node_modules/lodash/_arrayEach.js
backend/node_modules/lodash/_arrayEachRight.js
backend/node_modules/lodash/_arrayEvery.js
backend/node_modules/lodash/_arrayFilter.js
backend/node_modules/lodash/_arrayIncludes.js
backend/node_modules/lodash/_arrayIncludesWith.js
backend/node_modules/lodash/_arrayLikeKeys.js
backend/node_modules/lodash/_arrayMap.js
backend/node_modules/lodash/_arrayPush.js
backend/node_modules/lodash/_arrayReduce.js
backend/node_modules/lodash/_arrayReduceRight.js
backend/node_modules/lodash/_arraySample.js
backend/node_modules/lodash/_arraySampleSize.js
backend/node_modules/lodash/_arrayShuffle.js
backend/node_modules/lodash/_arraySome.js
backend/node_modules/lodash/_asciiSize.js
backend/node_modules/lodash/_asciiToArray.js
backend/node_modules/lodash/_asciiWords.js
backend/node_modules/lodash/_assignMergeValue.js
backend/node_modules/lodash/_assignValue.js
backend/node_modules/lodash/_assocIndexOf.js
backend/node_modules/lodash/_baseAggregator.js
backend/node_modules/lodash/_baseAssign.js
backend/node_modules/lodash/_baseAssignIn.js
backend/node_modules/lodash/_baseAssignValue.js
backend/node_modules/lodash/_baseAt.js
backend/node_modules/lodash/_baseClamp.js
backend/node_modules/lodash/_baseClone.js
backend/node_modules/lodash/_baseConforms.js
backend/node_modules/lodash/_baseConformsTo.js
backend/node_modules/lodash/_baseCreate.js
backend/node_modules/lodash/_baseDelay.js
backend/node_modules/lodash/_baseDifference.js
backend/node_modules/lodash/_baseEach.js
backend/node_modules/lodash/_baseEachRight.js
backend/node_modules/lodash/_baseEvery.js
backend/node_modules/lodash/_baseExtremum.js
backend/node_modules/lodash/_baseFill.js
backend/node_modules/lodash/_baseFilter.js
backend/node_modules/lodash/_baseFindIndex.js
backend/node_modules/lodash/_baseFindKey.js
backend/node_modules/lodash/_baseFlatten.js
backend/node_modules/lodash/_baseFor.js
backend/node_modules/lodash/_baseForOwn.js
backend/node_modules/lodash/_baseForOwnRight.js
backend/node_modules/lodash/_baseForRight.js
backend/node_modules/lodash/_baseFunctions.js
backend/node_modules/lodash/_baseGet.js
backend/node_modules/lodash/_baseGetAllKeys.js
backend/node_modules/lodash/_baseGetTag.js
backend/node_modules/lodash/_baseGt.js
backend/node_modules/lodash/_baseHas.js
backend/node_modules/lodash/_baseHasIn.js
backend/node_modules/lodash/_baseInRange.js
backend/node_modules/lodash/_baseIndexOf.js
backend/node_modules/lodash/_baseIndexOfWith.js
backend/node_modules/lodash/_baseIntersection.js
backend/node_modules/lodash/_baseInverter.js
backend/node_modules/lodash/_baseInvoke.js
backend/node_modules/lodash/_baseIsArguments.js
backend/node_modules/lodash/_baseIsArrayBuffer.js
backend/node_modules/lodash/_baseIsDate.js
backend/node_modules/lodash/_baseIsEqual.js
backend/node_modules/lodash/_baseIsEqualDeep.js
backend/node_modules/lodash/_baseIsMap.js
backend/node_modules/lodash/_baseIsMatch.js
backend/node_modules/lodash/_baseIsNaN.js
backend/node_modules/lodash/_baseIsNative.js
backend/node_modules/lodash/_baseIsRegExp.js
backend/node_modules/lodash/_baseIsSet.js
backend/node_modules/lodash/_baseIsTypedArray.js
backend/node_modules/lodash/_baseIteratee.js
backend/node_modules/lodash/_baseKeys.js
backend/node_modules/lodash/_baseKeysIn.js
backend/node_modules/lodash/_baseLodash.js
backend/node_modules/lodash/_baseLt.js
backend/node_modules/lodash/_baseMap.js
backend/node_modules/lodash/_baseMatches.js
backend/node_modules/lodash/_baseMatchesProperty.js
backend/node_modules/lodash/_baseMean.js
backend/node_modules/lodash/_baseMerge.js
backend/node_modules/lodash/_baseMergeDeep.js
backend/node_modules/lodash/_baseNth.js
backend/node_modules/lodash/_baseOrderBy.js
backend/node_modules/lodash/_basePick.js
backend/node_modules/lodash/_basePickBy.js
backend/node_modules/lodash/_baseProperty.js
backend/node_modules/lodash/_basePropertyDeep.js
backend/node_modules/lodash/_basePropertyOf.js
backend/node_modules/lodash/_basePullAll.js
backend/node_modules/lodash/_basePullAt.js
backend/node_modules/lodash/_baseRandom.js
backend/node_modules/lodash/_baseRange.js
backend/node_modules/lodash/_baseReduce.js
backend/node_modules/lodash/_baseRepeat.js
backend/node_modules/lodash/_baseRest.js
backend/node_modules/lodash/_baseSample.js
backend/node_modules/lodash/_baseSampleSize.js
backend/node_modules/lodash/_baseSet.js
backend/node_modules/lodash/_baseSetData.js
backend/node_modules/lodash/_baseSetToString.js
backend/node_modules/lodash/_baseShuffle.js
backend/node_modules/lodash/_baseSlice.js
backend/node_modules/lodash/_baseSome.js
backend/node_modules/lodash/_baseSortBy.js
backend/node_modules/lodash/_baseSortedIndex.js
backend/node_modules/lodash/_baseSortedIndexBy.js
backend/node_modules/lodash/_baseSortedUniq.js
backend/node_modules/lodash/_baseSum.js
backend/node_modules/lodash/_baseTimes.js
backend/node_modules/lodash/_baseToNumber.js
backend/node_modules/lodash/_baseToPairs.js
backend/node_modules/lodash/_baseToString.js
backend/node_modules/lodash/_baseTrim.js
backend/node_modules/lodash/_baseUnary.js
backend/node_modules/lodash/_baseUniq.js
backend/node_modules/lodash/_baseUnset.js
backend/node_modules/lodash/_baseUpdate.js
backend/node_modules/lodash/_baseValues.js
backend/node_modules/lodash/_baseWhile.js
backend/node_modules/lodash/_baseWrapperValue.js
backend/node_modules/lodash/_baseXor.js
backend/node_modules/lodash/_baseZipObject.js
backend/node_modules/lodash/_cacheHas.js
backend/node_modules/lodash/_castArrayLikeObject.js
backend/node_modules/lodash/_castFunction.js
backend/node_modules/lodash/_castPath.js
backend/node_modules/lodash/_castRest.js
backend/node_modules/lodash/_castSlice.js
backend/node_modules/lodash/_charsEndIndex.js
backend/node_modules/lodash/_charsStartIndex.js
backend/node_modules/lodash/_cloneArrayBuffer.js
backend/node_modules/lodash/_cloneBuffer.js
backend/node_modules/lodash/_cloneDataView.js
backend/node_modules/lodash/_cloneRegExp.js
backend/node_modules/lodash/_cloneSymbol.js
backend/node_modules/lodash/_cloneTypedArray.js
backend/node_modules/lodash/_compareAscending.js
backend/node_modules/lodash/_compareMultiple.js
backend/node_modules/lodash/_composeArgs.js
backend/node_modules/lodash/_composeArgsRight.js
backend/node_modules/lodash/_copyArray.js
backend/node_modules/lodash/_copyObject.js
backend/node_modules/lodash/_copySymbols.js
backend/node_modules/lodash/_copySymbolsIn.js
backend/node_modules/lodash/_coreJsData.js
backend/node_modules/lodash/_countHolders.js
backend/node_modules/lodash/_createAggregator.js
backend/node_modules/lodash/_createAssigner.js
backend/node_modules/lodash/_createBaseEach.js
backend/node_modules/lodash/_createBaseFor.js
backend/node_modules/lodash/_createBind.js
backend/node_modules/lodash/_createCaseFirst.js
backend/node_modules/lodash/_createCompounder.js
backend/node_modules/lodash/_createCtor.js
backend/node_modules/lodash/_createCurry.js
backend/node_modules/lodash/_createFind.js
backend/node_modules/lodash/_createFlow.js
backend/node_modules/lodash/_createHybrid.js
backend/node_modules/lodash/_createInverter.js
backend/node_modules/lodash/_createMathOperation.js
backend/node_modules/lodash/_createOver.js
backend/node_modules/lodash/_createPadding.js
backend/node_modules/lodash/_createPartial.js
backend/node_modules/lodash/_createRange.js
backend/node_modules/lodash/_createRecurry.js
backend/node_modules/lodash/_createRelationalOperation.js
backend/node_modules/lodash/_createRound.js
backend/node_modules/lodash/_createSet.js
backend/node_modules/lodash/_createToPairs.js
backend/node_modules/lodash/_createWrap.js
backend/node_modules/lodash/_customDefaultsAssignIn.js
backend/node_modules/lodash/_customDefaultsMerge.js
backend/node_modules/lodash/_customOmitClone.js
backend/node_modules/lodash/_deburrLetter.js
backend/node_modules/lodash/_defineProperty.js
backend/node_modules/lodash/_equalArrays.js
backend/node_modules/lodash/_equalByTag.js
backend/node_modules/lodash/_equalObjects.js
backend/node_modules/lodash/_escapeHtmlChar.js
backend/node_modules/lodash/_escapeStringChar.js
backend/node_modules/lodash/_flatRest.js
backend/node_modules/lodash/_freeGlobal.js
backend/node_modules/lodash/_getAllKeys.js
backend/node_modules/lodash/_getAllKeysIn.js
backend/node_modules/lodash/_getData.js
backend/node_modules/lodash/_getFuncName.js
backend/node_modules/lodash/_getHolder.js
backend/node_modules/lodash/_getMapData.js
backend/node_modules/lodash/_getMatchData.js
backend/node_modules/lodash/_getNative.js
backend/node_modules/lodash/_getPrototype.js
backend/node_modules/lodash/_getRawTag.js
backend/node_modules/lodash/_getSymbols.js
backend/node_modules/lodash/_getSymbolsIn.js
backend/node_modules/lodash/_getTag.js
backend/node_modules/lodash/_getValue.js
backend/node_modules/lodash/_getView.js
backend/node_modules/lodash/_getWrapDetails.js
backend/node_modules/lodash/_hasPath.js
backend/node_modules/lodash/_hasUnicode.js
backend/node_modules/lodash/_hasUnicodeWord.js
backend/node_modules/lodash/_hashClear.js
backend/node_modules/lodash/_hashDelete.js
backend/node_modules/lodash/_hashGet.js
backend/node_modules/lodash/_hashHas.js
backend/node_modules/lodash/_hashSet.js
backend/node_modules/lodash/_initCloneArray.js
backend/node_modules/lodash/_initCloneByTag.js
backend/node_modules/lodash/_initCloneObject.js
backend/node_modules/lodash/_insertWrapDetails.js
backend/node_modules/lodash/_isFlattenable.js
backend/node_modules/lodash/_isIndex.js
backend/node_modules/lodash/_isIterateeCall.js
backend/node_modules/lodash/_isKey.js
backend/node_modules/lodash/_isKeyable.js
backend/node_modules/lodash/_isLaziable.js
backend/node_modules/lodash/_isMaskable.js
backend/node_modules/lodash/_isMasked.js
backend/node_modules/lodash/_isPrototype.js
backend/node_modules/lodash/_isStrictComparable.js
backend/node_modules/lodash/_iteratorToArray.js
backend/node_modules/lodash/_lazyClone.js
backend/node_modules/lodash/_lazyReverse.js
backend/node_modules/lodash/_lazyValue.js
backend/node_modules/lodash/_listCacheClear.js
backend/node_modules/lodash/_listCacheDelete.js
backend/node_modules/lodash/_listCacheGet.js
backend/node_modules/lodash/_listCacheHas.js
backend/node_modules/lodash/_listCacheSet.js
backend/node_modules/lodash/_mapCacheClear.js
backend/node_modules/lodash/_mapCacheDelete.js
backend/node_modules/lodash/_mapCacheGet.js
backend/node_modules/lodash/_mapCacheHas.js
backend/node_modules/lodash/_mapCacheSet.js
backend/node_modules/lodash/_mapToArray.js
backend/node_modules/lodash/_matchesStrictComparable.js
backend/node_modules/lodash/_memoizeCapped.js
backend/node_modules/lodash/_mergeData.js
backend/node_modules/lodash/_metaMap.js
backend/node_modules/lodash/_nativeCreate.js
backend/node_modules/lodash/_nativeKeys.js
backend/node_modules/lodash/_nativeKeysIn.js
backend/node_modules/lodash/_nodeUtil.js
backend/node_modules/lodash/_objectToString.js
backend/node_modules/lodash/_overArg.js
backend/node_modules/lodash/_overRest.js
backend/node_modules/lodash/_parent.js
backend/node_modules/lodash/_reEscape.js
backend/node_modules/lodash/_reEvaluate.js
backend/node_modules/lodash/_reInterpolate.js
backend/node_modules/lodash/_realNames.js
backend/node_modules/lodash/_reorder.js
backend/node_modules/lodash/_replaceHolders.js
backend/node_modules/lodash/_root.js
backend/node_modules/lodash/_safeGet.js
backend/node_modules/lodash/_setCacheAdd.js
backend/node_modules/lodash/_setCacheHas.js
backend/node_modules/lodash/_setData.js
backend/node_modules/lodash/_setToArray.js
backend/node_modules/lodash/_setToPairs.js
backend/node_modules/lodash/_setToString.js
backend/node_modules/lodash/_setWrapToString.js
backend/node_modules/lodash/_shortOut.js
backend/node_modules/lodash/_shuffleSelf.js
backend/node_modules/lodash/_stackClear.js
backend/node_modules/lodash/_stackDelete.js
backend/node_modules/lodash/_stackGet.js
backend/node_modules/lodash/_stackHas.js
backend/node_modules/lodash/_stackSet.js
backend/node_modules/lodash/_strictIndexOf.js
backend/node_modules/lodash/_strictLastIndexOf.js
backend/node_modules/lodash/_stringSize.js
backend/node_modules/lodash/_stringToArray.js
backend/node_modules/lodash/_stringToPath.js
backend/node_modules/lodash/_toKey.js
backend/node_modules/lodash/_toSource.js
backend/node_modules/lodash/_trimmedEndIndex.js
backend/node_modules/lodash/_unescapeHtmlChar.js
backend/node_modules/lodash/_unicodeSize.js
backend/node_modules/lodash/_unicodeToArray.js
backend/node_modules/lodash/_unicodeWords.js
backend/node_modules/lodash/_updateWrapDetails.js
backend/node_modules/lodash/_wrapperClone.js
backend/node_modules/lodash/add.js
backend/node_modules/lodash/after.js
backend/node_modules/lodash/array.js
backend/node_modules/lodash/ary.js
backend/node_modules/lodash/assign.js
backend/node_modules/lodash/assignIn.js
backend/node_modules/lodash/assignInWith.js
backend/node_modules/lodash/assignWith.js
backend/node_modules/lodash/at.js
backend/node_modules/lodash/attempt.js
backend/node_modules/lodash/before.js
backend/node_modules/lodash/bind.js
backend/node_modules/lodash/bindAll.js
backend/node_modules/lodash/bindKey.js
backend/node_modules/lodash/camelCase.js
backend/node_modules/lodash/capitalize.js
backend/node_modules/lodash/castArray.js
backend/node_modules/lodash/ceil.js
backend/node_modules/lodash/chain.js
backend/node_modules/lodash/chunk.js
backend/node_modules/lodash/clamp.js
backend/node_modules/lodash/clone.js
backend/node_modules/lodash/cloneDeep.js
backend/node_modules/lodash/cloneDeepWith.js
backend/node_modules/lodash/cloneWith.js
backend/node_modules/lodash/collection.js
backend/node_modules/lodash/commit.js
backend/node_modules/lodash/compact.js
backend/node_modules/lodash/concat.js
backend/node_modules/lodash/cond.js
backend/node_modules/lodash/conforms.js
backend/node_modules/lodash/conformsTo.js
backend/node_modules/lodash/constant.js
backend/node_modules/lodash/core.js
backend/node_modules/lodash/core.min.js
backend/node_modules/lodash/countBy.js
backend/node_modules/lodash/create.js
backend/node_modules/lodash/curry.js
backend/node_modules/lodash/curryRight.js
backend/node_modules/lodash/date.js
backend/node_modules/lodash/debounce.js
backend/node_modules/lodash/deburr.js
backend/node_modules/lodash/defaultTo.js
backend/node_modules/lodash/defaults.js
backend/node_modules/lodash/defaultsDeep.js
backend/node_modules/lodash/defer.js
backend/node_modules/lodash/delay.js
backend/node_modules/lodash/difference.js
backend/node_modules/lodash/differenceBy.js
backend/node_modules/lodash/differenceWith.js
backend/node_modules/lodash/divide.js
backend/node_modules/lodash/drop.js
backend/node_modules/lodash/dropRight.js
backend/node_modules/lodash/dropRightWhile.js
backend/node_modules/lodash/dropWhile.js
backend/node_modules/lodash/each.js
backend/node_modules/lodash/eachRight.js
backend/node_modules/lodash/endsWith.js
backend/node_modules/lodash/entries.js
backend/node_modules/lodash/entriesIn.js
backend/node_modules/lodash/eq.js
backend/node_modules/lodash/escape.js
backend/node_modules/lodash/escapeRegExp.js
backend/node_modules/lodash/every.js
backend/node_modules/lodash/extend.js
backend/node_modules/lodash/extendWith.js
backend/node_modules/lodash/fill.js
backend/node_modules/lodash/filter.js
backend/node_modules/lodash/find.js
backend/node_modules/lodash/findIndex.js
backend/node_modules/lodash/findKey.js
backend/node_modules/lodash/findLast.js
backend/node_modules/lodash/findLastIndex.js
backend/node_modules/lodash/findLastKey.js
backend/node_modules/lodash/first.js
backend/node_modules/lodash/flatMap.js
backend/node_modules/lodash/flatMapDeep.js
backend/node_modules/lodash/flatMapDepth.js
backend/node_modules/lodash/flatten.js
backend/node_modules/lodash/flattenDeep.js
backend/node_modules/lodash/flattenDepth.js
backend/node_modules/lodash/flip.js
backend/node_modules/lodash/floor.js
backend/node_modules/lodash/flow.js
backend/node_modules/lodash/flowRight.js
backend/node_modules/lodash/forEach.js
backend/node_modules/lodash/forEachRight.js
backend/node_modules/lodash/forIn.js
backend/node_modules/lodash/forInRight.js
backend/node_modules/lodash/forOwn.js
backend/node_modules/lodash/forOwnRight.js
backend/node_modules/lodash/fp.js
backend/node_modules/lodash/fp/F.js
backend/node_modules/lodash/fp/T.js
backend/node_modules/lodash/fp/__.js
backend/node_modules/lodash/fp/_baseConvert.js
backend/node_modules/lodash/fp/_convertBrowser.js
backend/node_modules/lodash/fp/_falseOptions.js
backend/node_modules/lodash/fp/_mapping.js
backend/node_modules/lodash/fp/_util.js
backend/node_modules/lodash/fp/add.js
backend/node_modules/lodash/fp/after.js
backend/node_modules/lodash/fp/all.js
backend/node_modules/lodash/fp/allPass.js
backend/node_modules/lodash/fp/always.js
backend/node_modules/lodash/fp/any.js
backend/node_modules/lodash/fp/anyPass.js
backend/node_modules/lodash/fp/apply.js
backend/node_modules/lodash/fp/array.js
backend/node_modules/lodash/fp/ary.js
backend/node_modules/lodash/fp/assign.js
backend/node_modules/lodash/fp/assignAll.js
backend/node_modules/lodash/fp/assignAllWith.js
backend/node_modules/lodash/fp/assignIn.js
backend/node_modules/lodash/fp/assignInAll.js
backend/node_modules/lodash/fp/assignInAllWith.js
backend/node_modules/lodash/fp/assignInWith.js
backend/node_modules/lodash/fp/assignWith.js
backend/node_modules/lodash/fp/assoc.js
backend/node_modules/lodash/fp/assocPath.js
backend/node_modules/lodash/fp/at.js
backend/node_modules/lodash/fp/attempt.js
backend/node_modules/lodash/fp/before.js
backend/node_modules/lodash/fp/bind.js
backend/node_modules/lodash/fp/bindAll.js
backend/node_modules/lodash/fp/bindKey.js
backend/node_modules/lodash/fp/camelCase.js
backend/node_modules/lodash/fp/capitalize.js
backend/node_modules/lodash/fp/castArray.js
backend/node_modules/lodash/fp/ceil.js
backend/node_modules/lodash/fp/chain.js
backend/node_modules/lodash/fp/chunk.js
backend/node_modules/lodash/fp/clamp.js
backend/node_modules/lodash/fp/clone.js
backend/node_modules/lodash/fp/cloneDeep.js
backend/node_modules/lodash/fp/cloneDeepWith.js
backend/node_modules/lodash/fp/cloneWith.js
backend/node_modules/lodash/fp/collection.js
backend/node_modules/lodash/fp/commit.js
backend/node_modules/lodash/fp/compact.js
backend/node_modules/lodash/fp/complement.js
backend/node_modules/lodash/fp/compose.js
backend/node_modules/lodash/fp/concat.js
backend/node_modules/lodash/fp/cond.js
backend/node_modules/lodash/fp/conforms.js
backend/node_modules/lodash/fp/conformsTo.js
backend/node_modules/lodash/fp/constant.js
backend/node_modules/lodash/fp/contains.js
backend/node_modules/lodash/fp/convert.js
backend/node_modules/lodash/fp/countBy.js
backend/node_modules/lodash/fp/create.js
backend/node_modules/lodash/fp/curry.js
backend/node_modules/lodash/fp/curryN.js
backend/node_modules/lodash/fp/curryRight.js
backend/node_modules/lodash/fp/curryRightN.js
backend/node_modules/lodash/fp/date.js
backend/node_modules/lodash/fp/debounce.js
backend/node_modules/lodash/fp/deburr.js
backend/node_modules/lodash/fp/defaultTo.js
backend/node_modules/lodash/fp/defaults.js
backend/node_modules/lodash/fp/defaultsAll.js
backend/node_modules/lodash/fp/defaultsDeep.js
backend/node_modules/lodash/fp/defaultsDeepAll.js
backend/node_modules/lodash/fp/defer.js
backend/node_modules/lodash/fp/delay.js
backend/node_modules/lodash/fp/difference.js
backend/node_modules/lodash/fp/differenceBy.js
backend/node_modules/lodash/fp/differenceWith.js
backend/node_modules/lodash/fp/dissoc.js
backend/node_modules/lodash/fp/dissocPath.js
backend/node_modules/lodash/fp/divide.js
backend/node_modules/lodash/fp/drop.js
backend/node_modules/lodash/fp/dropLast.js
backend/node_modules/lodash/fp/dropLastWhile.js
backend/node_modules/lodash/fp/dropRight.js
backend/node_modules/lodash/fp/dropRightWhile.js
backend/node_modules/lodash/fp/dropWhile.js
backend/node_modules/lodash/fp/each.js
backend/node_modules/lodash/fp/eachRight.js
backend/node_modules/lodash/fp/endsWith.js
backend/node_modules/lodash/fp/entries.js
backend/node_modules/lodash/fp/entriesIn.js
backend/node_modules/lodash/fp/eq.js
backend/node_modules/lodash/fp/equals.js
backend/node_modules/lodash/fp/escape.js
backend/node_modules/lodash/fp/escapeRegExp.js
backend/node_modules/lodash/fp/every.js
backend/node_modules/lodash/fp/extend.js
backend/node_modules/lodash/fp/extendAll.js
backend/node_modules/lodash/fp/extendAllWith.js
backend/node_modules/lodash/fp/extendWith.js
backend/node_modules/lodash/fp/fill.js
backend/node_modules/lodash/fp/filter.js
backend/node_modules/lodash/fp/find.js
backend/node_modules/lodash/fp/findFrom.js
backend/node_modules/lodash/fp/findIndex.js
backend/node_modules/lodash/fp/findIndexFrom.js
backend/node_modules/lodash/fp/findKey.js
backend/node_modules/lodash/fp/findLast.js
backend/node_modules/lodash/fp/findLastFrom.js
backend/node_modules/lodash/fp/findLastIndex.js
backend/node_modules/lodash/fp/findLastIndexFrom.js
backend/node_modules/lodash/fp/findLastKey.js
backend/node_modules/lodash/fp/first.js
backend/node_modules/lodash/fp/flatMap.js
backend/node_modules/lodash/fp/flatMapDeep.js
backend/node_modules/lodash/fp/flatMapDepth.js
backend/node_modules/lodash/fp/flatten.js
backend/node_modules/lodash/fp/flattenDeep.js
backend/node_modules/lodash/fp/flattenDepth.js
backend/node_modules/lodash/fp/flip.js
backend/node_modules/lodash/fp/floor.js
backend/node_modules/lodash/fp/flow.js
backend/node_modules/lodash/fp/flowRight.js
backend/node_modules/lodash/fp/forEach.js
backend/node_modules/lodash/fp/forEachRight.js
backend/node_modules/lodash/fp/forIn.js
backend/node_modules/lodash/fp/forInRight.js
backend/node_modules/lodash/fp/forOwn.js
backend/node_modules/lodash/fp/forOwnRight.js
backend/node_modules/lodash/fp/fromPairs.js
backend/node_modules/lodash/fp/function.js
backend/node_modules/lodash/fp/functions.js
backend/node_modules/lodash/fp/functionsIn.js
backend/node_modules/lodash/fp/get.js
backend/node_modules/lodash/fp/getOr.js
backend/node_modules/lodash/fp/groupBy.js
backend/node_modules/lodash/fp/gt.js
backend/node_modules/lodash/fp/gte.js
backend/node_modules/lodash/fp/has.js
backend/node_modules/lodash/fp/hasIn.js
backend/node_modules/lodash/fp/head.js
backend/node_modules/lodash/fp/identical.js
backend/node_modules/lodash/fp/identity.js
backend/node_modules/lodash/fp/inRange.js
backend/node_modules/lodash/fp/includes.js
backend/node_modules/lodash/fp/includesFrom.js
backend/node_modules/lodash/fp/indexBy.js
backend/node_modules/lodash/fp/indexOf.js
backend/node_modules/lodash/fp/indexOfFrom.js
backend/node_modules/lodash/fp/init.js
backend/node_modules/lodash/fp/initial.js
backend/node_modules/lodash/fp/intersection.js
backend/node_modules/lodash/fp/intersectionBy.js
backend/node_modules/lodash/fp/intersectionWith.js
backend/node_modules/lodash/fp/invert.js
backend/node_modules/lodash/fp/invertBy.js
backend/node_modules/lodash/fp/invertObj.js
backend/node_modules/lodash/fp/invoke.js
backend/node_modules/lodash/fp/invokeArgs.js
backend/node_modules/lodash/fp/invokeArgsMap.js
backend/node_modules/lodash/fp/invokeMap.js
backend/node_modules/lodash/fp/isArguments.js
backend/node_modules/lodash/fp/isArray.js
backend/node_modules/lodash/fp/isArrayBuffer.js
backend/node_modules/lodash/fp/isArrayLike.js
backend/node_modules/lodash/fp/isArrayLikeObject.js
backend/node_modules/lodash/fp/isBoolean.js
backend/node_modules/lodash/fp/isBuffer.js
backend/node_modules/lodash/fp/isDate.js
backend/node_modules/lodash/fp/isElement.js
backend/node_modules/lodash/fp/isEmpty.js
backend/node_modules/lodash/fp/isEqual.js
backend/node_modules/lodash/fp/isEqualWith.js
backend/node_modules/lodash/fp/isError.js
backend/node_modules/lodash/fp/isFinite.js
backend/node_modules/lodash/fp/isFunction.js
backend/node_modules/lodash/fp/isInteger.js
backend/node_modules/lodash/fp/isLength.js
backend/node_modules/lodash/fp/isMap.js
backend/node_modules/lodash/fp/isMatch.js
backend/node_modules/lodash/fp/isMatchWith.js
backend/node_modules/lodash/fp/isNaN.js
backend/node_modules/lodash/fp/isNative.js
backend/node_modules/lodash/fp/isNil.js
backend/node_modules/lodash/fp/isNull.js
backend/node_modules/lodash/fp/isNumber.js
backend/node_modules/lodash/fp/isObject.js
backend/node_modules/lodash/fp/isObjectLike.js
backend/node_modules/lodash/fp/isPlainObject.js
backend/node_modules/lodash/fp/isRegExp.js
backend/node_modules/lodash/fp/isSafeInteger.js
backend/node_modules/lodash/fp/isSet.js
backend/node_modules/lodash/fp/isString.js
backend/node_modules/lodash/fp/isSymbol.js
backend/node_modules/lodash/fp/isTypedArray.js
backend/node_modules/lodash/fp/isUndefined.js
backend/node_modules/lodash/fp/isWeakMap.js
backend/node_modules/lodash/fp/isWeakSet.js
backend/node_modules/lodash/fp/iteratee.js
backend/node_modules/lodash/fp/join.js
backend/node_modules/lodash/fp/juxt.js
backend/node_modules/lodash/fp/kebabCase.js
backend/node_modules/lodash/fp/keyBy.js
backend/node_modules/lodash/fp/keys.js
backend/node_modules/lodash/fp/keysIn.js
backend/node_modules/lodash/fp/lang.js
backend/node_modules/lodash/fp/last.js
backend/node_modules/lodash/fp/lastIndexOf.js
backend/node_modules/lodash/fp/lastIndexOfFrom.js
backend/node_modules/lodash/fp/lowerCase.js
backend/node_modules/lodash/fp/lowerFirst.js
backend/node_modules/lodash/fp/lt.js
backend/node_modules/lodash/fp/lte.js
backend/node_modules/lodash/fp/map.js
backend/node_modules/lodash/fp/mapKeys.js
backend/node_modules/lodash/fp/mapValues.js
backend/node_modules/lodash/fp/matches.js
backend/node_modules/lodash/fp/matchesProperty.js
backend/node_modules/lodash/fp/math.js
backend/node_modules/lodash/fp/max.js
backend/node_modules/lodash/fp/maxBy.js
backend/node_modules/lodash/fp/mean.js
backend/node_modules/lodash/fp/meanBy.js
backend/node_modules/lodash/fp/memoize.js
backend/node_modules/lodash/fp/merge.js
backend/node_modules/lodash/fp/mergeAll.js
backend/node_modules/lodash/fp/mergeAllWith.js
backend/node_modules/lodash/fp/mergeWith.js
backend/node_modules/lodash/fp/method.js
backend/node_modules/lodash/fp/methodOf.js
backend/node_modules/lodash/fp/min.js
backend/node_modules/lodash/fp/minBy.js
backend/node_modules/lodash/fp/mixin.js
backend/node_modules/lodash/fp/multiply.js
backend/node_modules/lodash/fp/nAry.js
backend/node_modules/lodash/fp/negate.js
backend/node_modules/lodash/fp/next.js
backend/node_modules/lodash/fp/noop.js
backend/node_modules/lodash/fp/now.js
backend/node_modules/lodash/fp/nth.js
backend/node_modules/lodash/fp/nthArg.js
backend/node_modules/lodash/fp/number.js
backend/node_modules/lodash/fp/object.js
backend/node_modules/lodash/fp/omit.js
backend/node_modules/lodash/fp/omitAll.js
backend/node_modules/lodash/fp/omitBy.js
backend/node_modules/lodash/fp/once.js
backend/node_modules/lodash/fp/orderBy.js
backend/node_modules/lodash/fp/over.js
backend/node_modules/lodash/fp/overArgs.js
backend/node_modules/lodash/fp/overEvery.js
backend/node_modules/lodash/fp/overSome.js
backend/node_modules/lodash/fp/pad.js
backend/node_modules/lodash/fp/padChars.js
backend/node_modules/lodash/fp/padCharsEnd.js
backend/node_modules/lodash/fp/padCharsStart.js
backend/node_modules/lodash/fp/padEnd.js
backend/node_modules/lodash/fp/padStart.js
backend/node_modules/lodash/fp/parseInt.js
backend/node_modules/lodash/fp/partial.js
backend/node_modules/lodash/fp/partialRight.js
backend/node_modules/lodash/fp/partition.js
backend/node_modules/lodash/fp/path.js
backend/node_modules/lodash/fp/pathEq.js
backend/node_modules/lodash/fp/pathOr.js
backend/node_modules/lodash/fp/paths.js
backend/node_modules/lodash/fp/pick.js
backend/node_modules/lodash/fp/pickAll.js
backend/node_modules/lodash/fp/pickBy.js
backend/node_modules/lodash/fp/pipe.js
backend/node_modules/lodash/fp/placeholder.js
backend/node_modules/lodash/fp/plant.js
backend/node_modules/lodash/fp/pluck.js
backend/node_modules/lodash/fp/prop.js
backend/node_modules/lodash/fp/propEq.js
backend/node_modules/lodash/fp/propOr.js
backend/node_modules/lodash/fp/property.js
backend/node_modules/lodash/fp/propertyOf.js
backend/node_modules/lodash/fp/props.js
backend/node_modules/lodash/fp/pull.js
backend/node_modules/lodash/fp/pullAll.js
backend/node_modules/lodash/fp/pullAllBy.js
backend/node_modules/lodash/fp/pullAllWith.js
backend/node_modules/lodash/fp/pullAt.js
backend/node_modules/lodash/fp/random.js
backend/node_modules/lodash/fp/range.js
backend/node_modules/lodash/fp/rangeRight.js
backend/node_modules/lodash/fp/rangeStep.js
backend/node_modules/lodash/fp/rangeStepRight.js
backend/node_modules/lodash/fp/rearg.js
backend/node_modules/lodash/fp/reduce.js
backend/node_modules/lodash/fp/reduceRight.js
backend/node_modules/lodash/fp/reject.js
backend/node_modules/lodash/fp/remove.js
backend/node_modules/lodash/fp/repeat.js
backend/node_modules/lodash/fp/replace.js
backend/node_modules/lodash/fp/rest.js
backend/node_modules/lodash/fp/restFrom.js
backend/node_modules/lodash/fp/result.js
backend/node_modules/lodash/fp/reverse.js
backend/node_modules/lodash/fp/round.js
backend/node_modules/lodash/fp/sample.js
backend/node_modules/lodash/fp/sampleSize.js
backend/node_modules/lodash/fp/seq.js
backend/node_modules/lodash/fp/set.js
backend/node_modules/lodash/fp/setWith.js
backend/node_modules/lodash/fp/shuffle.js
backend/node_modules/lodash/fp/size.js
backend/node_modules/lodash/fp/slice.js
backend/node_modules/lodash/fp/snakeCase.js
backend/node_modules/lodash/fp/some.js
backend/node_modules/lodash/fp/sortBy.js
backend/node_modules/lodash/fp/sortedIndex.js
backend/node_modules/lodash/fp/sortedIndexBy.js
backend/node_modules/lodash/fp/sortedIndexOf.js
backend/node_modules/lodash/fp/sortedLastIndex.js
backend/node_modules/lodash/fp/sortedLastIndexBy.js
backend/node_modules/lodash/fp/sortedLastIndexOf.js
backend/node_modules/lodash/fp/sortedUniq.js
backend/node_modules/lodash/fp/sortedUniqBy.js
backend/node_modules/lodash/fp/split.js
backend/node_modules/lodash/fp/spread.js
backend/node_modules/lodash/fp/spreadFrom.js
backend/node_modules/lodash/fp/startCase.js
backend/node_modules/lodash/fp/startsWith.js
backend/node_modules/lodash/fp/string.js
backend/node_modules/lodash/fp/stubArray.js
backend/node_modules/lodash/fp/stubFalse.js
backend/node_modules/lodash/fp/stubObject.js
backend/node_modules/lodash/fp/stubString.js
backend/node_modules/lodash/fp/stubTrue.js
backend/node_modules/lodash/fp/subtract.js
backend/node_modules/lodash/fp/sum.js
backend/node_modules/lodash/fp/sumBy.js
backend/node_modules/lodash/fp/symmetricDifference.js
backend/node_modules/lodash/fp/symmetricDifferenceBy.js
backend/node_modules/lodash/fp/symmetricDifferenceWith.js
backend/node_modules/lodash/fp/tail.js
backend/node_modules/lodash/fp/take.js
backend/node_modules/lodash/fp/takeLast.js
backend/node_modules/lodash/fp/takeLastWhile.js
backend/node_modules/lodash/fp/takeRight.js
backend/node_modules/lodash/fp/takeRightWhile.js
backend/node_modules/lodash/fp/takeWhile.js
backend/node_modules/lodash/fp/tap.js
backend/node_modules/lodash/fp/template.js
backend/node_modules/lodash/fp/templateSettings.js
backend/node_modules/lodash/fp/throttle.js
backend/node_modules/lodash/fp/thru.js
backend/node_modules/lodash/fp/times.js
backend/node_modules/lodash/fp/toArray.js
backend/node_modules/lodash/fp/toFinite.js
backend/node_modules/lodash/fp/toInteger.js
backend/node_modules/lodash/fp/toIterator.js
backend/node_modules/lodash/fp/toJSON.js
backend/node_modules/lodash/fp/toLength.js
backend/node_modules/lodash/fp/toLower.js
backend/node_modules/lodash/fp/toNumber.js
backend/node_modules/lodash/fp/toPairs.js
backend/node_modules/lodash/fp/toPairsIn.js
backend/node_modules/lodash/fp/toPath.js
backend/node_modules/lodash/fp/toPlainObject.js
backend/node_modules/lodash/fp/toSafeInteger.js
backend/node_modules/lodash/fp/toString.js
backend/node_modules/lodash/fp/toUpper.js
backend/node_modules/lodash/fp/transform.js
backend/node_modules/lodash/fp/trim.js
backend/node_modules/lodash/fp/trimChars.js
backend/node_modules/lodash/fp/trimCharsEnd.js
backend/node_modules/lodash/fp/trimCharsStart.js
backend/node_modules/lodash/fp/trimEnd.js
backend/node_modules/lodash/fp/trimStart.js
backend/node_modules/lodash/fp/truncate.js
backend/node_modules/lodash/fp/unapply.js
backend/node_modules/lodash/fp/unary.js
backend/node_modules/lodash/fp/unescape.js
backend/node_modules/lodash/fp/union.js
backend/node_modules/lodash/fp/unionBy.js
backend/node_modules/lodash/fp/unionWith.js
backend/node_modules/lodash/fp/uniq.js
backend/node_modules/lodash/fp/uniqBy.js
backend/node_modules/lodash/fp/uniqWith.js
backend/node_modules/lodash/fp/uniqueId.js
backend/node_modules/lodash/fp/unnest.js
backend/node_modules/lodash/fp/unset.js
backend/node_modules/lodash/fp/unzip.js
backend/node_modules/lodash/fp/unzipWith.js
backend/node_modules/lodash/fp/update.js
backend/node_modules/lodash/fp/updateWith.js
backend/node_modules/lodash/fp/upperCase.js
backend/node_modules/lodash/fp/upperFirst.js
backend/node_modules/lodash/fp/useWith.js
backend/node_modules/lodash/fp/util.js
backend/node_modules/lodash/fp/value.js
backend/node_modules/lodash/fp/valueOf.js
backend/node_modules/lodash/fp/values.js
backend/node_modules/lodash/fp/valuesIn.js
backend/node_modules/lodash/fp/where.js
backend/node_modules/lodash/fp/whereEq.js
backend/node_modules/lodash/fp/without.js
backend/node_modules/lodash/fp/words.js
backend/node_modules/lodash/fp/wrap.js
backend/node_modules/lodash/fp/wrapperAt.js
backend/node_modules/lodash/fp/wrapperChain.js
backend/node_modules/lodash/fp/wrapperLodash.js
backend/node_modules/lodash/fp/wrapperReverse.js
backend/node_modules/lodash/fp/wrapperValue.js
backend/node_modules/lodash/fp/xor.js
backend/node_modules/lodash/fp/xorBy.js
backend/node_modules/lodash/fp/xorWith.js
backend/node_modules/lodash/fp/zip.js
backend/node_modules/lodash/fp/zipAll.js
backend/node_modules/lodash/fp/zipObj.js
backend/node_modules/lodash/fp/zipObject.js
backend/node_modules/lodash/fp/zipObjectDeep.js
backend/node_modules/lodash/fp/zipWith.js
backend/node_modules/lodash/fromPairs.js
backend/node_modules/lodash/function.js
backend/node_modules/lodash/functions.js
backend/node_modules/lodash/functionsIn.js
backend/node_modules/lodash/get.js
backend/node_modules/lodash/groupBy.js
backend/node_modules/lodash/gt.js
backend/node_modules/lodash/gte.js
backend/node_modules/lodash/has.js
backend/node_modules/lodash/hasIn.js
backend/node_modules/lodash/head.js
backend/node_modules/lodash/identity.js
backend/node_modules/lodash/inRange.js
backend/node_modules/lodash/includes.js
backend/node_modules/lodash/index.js
backend/node_modules/lodash/indexOf.js
backend/node_modules/lodash/initial.js
backend/node_modules/lodash/intersection.js
backend/node_modules/lodash/intersectionBy.js
backend/node_modules/lodash/intersectionWith.js
backend/node_modules/lodash/invert.js
backend/node_modules/lodash/invertBy.js
backend/node_modules/lodash/invoke.js
backend/node_modules/lodash/invokeMap.js
backend/node_modules/lodash/isArguments.js
backend/node_modules/lodash/isArray.js
backend/node_modules/lodash/isArrayBuffer.js
backend/node_modules/lodash/isArrayLike.js
backend/node_modules/lodash/isArrayLikeObject.js
backend/node_modules/lodash/isBoolean.js
backend/node_modules/lodash/isBuffer.js
backend/node_modules/lodash/isDate.js
backend/node_modules/lodash/isElement.js
backend/node_modules/lodash/isEmpty.js
backend/node_modules/lodash/isEqual.js
backend/node_modules/lodash/isEqualWith.js
backend/node_modules/lodash/isError.js
backend/node_modules/lodash/isFinite.js
backend/node_modules/lodash/isFunction.js
backend/node_modules/lodash/isInteger.js
backend/node_modules/lodash/isLength.js
backend/node_modules/lodash/isMap.js
backend/node_modules/lodash/isMatch.js
backend/node_modules/lodash/isMatchWith.js
backend/node_modules/lodash/isNaN.js
backend/node_modules/lodash/isNative.js
backend/node_modules/lodash/isNil.js
backend/node_modules/lodash/isNull.js
backend/node_modules/lodash/isNumber.js
backend/node_modules/lodash/isObject.js
backend/node_modules/lodash/isObjectLike.js
backend/node_modules/lodash/isPlainObject.js
backend/node_modules/lodash/isRegExp.js
backend/node_modules/lodash/isSafeInteger.js
backend/node_modules/lodash/isSet.js
backend/node_modules/lodash/isString.js
backend/node_modules/lodash/isSymbol.js
backend/node_modules/lodash/isTypedArray.js
backend/node_modules/lodash/isUndefined.js
backend/node_modules/lodash/isWeakMap.js
backend/node_modules/lodash/isWeakSet.js
backend/node_modules/lodash/iteratee.js
backend/node_modules/lodash/join.js
backend/node_modules/lodash/kebabCase.js
backend/node_modules/lodash/keyBy.js
backend/node_modules/lodash/keys.js
backend/node_modules/lodash/keysIn.js
backend/node_modules/lodash/lang.js
backend/node_modules/lodash/last.js
backend/node_modules/lodash/lastIndexOf.js
backend/node_modules/lodash/lodash.js
backend/node_modules/lodash/lodash.min.js
backend/node_modules/lodash/lowerCase.js
backend/node_modules/lodash/lowerFirst.js
backend/node_modules/lodash/lt.js
backend/node_modules/lodash/lte.js
backend/node_modules/lodash/map.js
backend/node_modules/lodash/mapKeys.js
backend/node_modules/lodash/mapValues.js
backend/node_modules/lodash/matches.js
backend/node_modules/lodash/matchesProperty.js
backend/node_modules/lodash/math.js
backend/node_modules/lodash/max.js
backend/node_modules/lodash/maxBy.js
backend/node_modules/lodash/mean.js
backend/node_modules/lodash/meanBy.js
backend/node_modules/lodash/memoize.js
backend/node_modules/lodash/merge.js
backend/node_modules/lodash/mergeWith.js
backend/node_modules/lodash/method.js
backend/node_modules/lodash/methodOf.js
backend/node_modules/lodash/min.js
backend/node_modules/lodash/minBy.js
backend/node_modules/lodash/mixin.js
backend/node_modules/lodash/multiply.js
backend/node_modules/lodash/negate.js
backend/node_modules/lodash/next.js
backend/node_modules/lodash/noop.js
backend/node_modules/lodash/now.js
backend/node_modules/lodash/nth.js
backend/node_modules/lodash/nthArg.js
backend/node_modules/lodash/number.js
backend/node_modules/lodash/object.js
backend/node_modules/lodash/omit.js
backend/node_modules/lodash/omitBy.js
backend/node_modules/lodash/once.js
backend/node_modules/lodash/orderBy.js
backend/node_modules/lodash/over.js
backend/node_modules/lodash/overArgs.js
backend/node_modules/lodash/overEvery.js
backend/node_modules/lodash/overSome.js
backend/node_modules/lodash/package.json
backend/node_modules/lodash/pad.js
backend/node_modules/lodash/padEnd.js
backend/node_modules/lodash/padStart.js
backend/node_modules/lodash/parseInt.js
backend/node_modules/lodash/partial.js
backend/node_modules/lodash/partialRight.js
backend/node_modules/lodash/partition.js
backend/node_modules/lodash/pick.js
backend/node_modules/lodash/pickBy.js
backend/node_modules/lodash/plant.js
backend/node_modules/lodash/property.js
backend/node_modules/lodash/propertyOf.js
backend/node_modules/lodash/pull.js
backend/node_modules/lodash/pullAll.js
backend/node_modules/lodash/pullAllBy.js
backend/node_modules/lodash/pullAllWith.js
backend/node_modules/lodash/pullAt.js
backend/node_modules/lodash/random.js
backend/node_modules/lodash/range.js
backend/node_modules/lodash/rangeRight.js
backend/node_modules/lodash/rearg.js
backend/node_modules/lodash/reduce.js
backend/node_modules/lodash/reduceRight.js
backend/node_modules/lodash/reject.js
backend/node_modules/lodash/remove.js
backend/node_modules/lodash/repeat.js
backend/node_modules/lodash/replace.js
backend/node_modules/lodash/rest.js
backend/node_modules/lodash/result.js
backend/node_modules/lodash/reverse.js
backend/node_modules/lodash/round.js
backend/node_modules/lodash/sample.js
backend/node_modules/lodash/sampleSize.js
backend/node_modules/lodash/seq.js
backend/node_modules/lodash/set.js
backend/node_modules/lodash/setWith.js
backend/node_modules/lodash/shuffle.js
backend/node_modules/lodash/size.js
backend/node_modules/lodash/slice.js
backend/node_modules/lodash/snakeCase.js
backend/node_modules/lodash/some.js
backend/node_modules/lodash/sortBy.js
backend/node_modules/lodash/sortedIndex.js
backend/node_modules/lodash/sortedIndexBy.js
backend/node_modules/lodash/sortedIndexOf.js
backend/node_modules/lodash/sortedLastIndex.js
backend/node_modules/lodash/sortedLastIndexBy.js
backend/node_modules/lodash/sortedLastIndexOf.js
backend/node_modules/lodash/sortedUniq.js
backend/node_modules/lodash/sortedUniqBy.js
backend/node_modules/lodash/split.js
backend/node_modules/lodash/spread.js
backend/node_modules/lodash/startCase.js
backend/node_modules/lodash/startsWith.js
backend/node_modules/lodash/string.js
backend/node_modules/lodash/stubArray.js
backend/node_modules/lodash/stubFalse.js
backend/node_modules/lodash/stubObject.js
backend/node_modules/lodash/stubString.js
backend/node_modules/lodash/stubTrue.js
backend/node_modules/lodash/subtract.js
backend/node_modules/lodash/sum.js
backend/node_modules/lodash/sumBy.js
backend/node_modules/lodash/tail.js
backend/node_modules/lodash/take.js
backend/node_modules/lodash/takeRight.js
backend/node_modules/lodash/takeRightWhile.js
backend/node_modules/lodash/takeWhile.js
backend/node_modules/lodash/tap.js
backend/node_modules/lodash/template.js
backend/node_modules/lodash/templateSettings.js
backend/node_modules/lodash/throttle.js
backend/node_modules/lodash/thru.js
backend/node_modules/lodash/times.js
backend/node_modules/lodash/toArray.js
backend/node_modules/lodash/toFinite.js
backend/node_modules/lodash/toInteger.js
backend/node_modules/lodash/toIterator.js
backend/node_modules/lodash/toJSON.js
backend/node_modules/lodash/toLength.js
backend/node_modules/lodash/toLower.js
backend/node_modules/lodash/toNumber.js
backend/node_modules/lodash/toPairs.js
backend/node_modules/lodash/toPairsIn.js
backend/node_modules/lodash/toPath.js
backend/node_modules/lodash/toPlainObject.js
backend/node_modules/lodash/toSafeInteger.js
backend/node_modules/lodash/toString.js
backend/node_modules/lodash/toUpper.js
backend/node_modules/lodash/transform.js
backend/node_modules/lodash/trim.js
backend/node_modules/lodash/trimEnd.js
backend/node_modules/lodash/trimStart.js
backend/node_modules/lodash/truncate.js
backend/node_modules/lodash/unary.js
backend/node_modules/lodash/unescape.js
backend/node_modules/lodash/union.js
backend/node_modules/lodash/unionBy.js
backend/node_modules/lodash/unionWith.js
backend/node_modules/lodash/uniq.js
backend/node_modules/lodash/uniqBy.js
backend/node_modules/lodash/uniqWith.js
backend/node_modules/lodash/uniqueId.js
backend/node_modules/lodash/unset.js
backend/node_modules/lodash/unzip.js
backend/node_modules/lodash/unzipWith.js
backend/node_modules/lodash/update.js
backend/node_modules/lodash/updateWith.js
backend/node_modules/lodash/upperCase.js
backend/node_modules/lodash/upperFirst.js
backend/node_modules/lodash/util.js
backend/node_modules/lodash/value.js
backend/node_modules/lodash/valueOf.js
backend/node_modules/lodash/values.js
backend/node_modules/lodash/valuesIn.js
backend/node_modules/lodash/without.js
backend/node_modules/lodash/words.js
backend/node_modules/lodash/wrap.js
backend/node_modules/lodash/wrapperAt.js
backend/node_modules/lodash/wrapperChain.js
backend/node_modules/lodash/wrapperLodash.js
backend/node_modules/lodash/wrapperReverse.js
backend/node_modules/lodash/wrapperValue.js
backend/node_modules/lodash/xor.js
backend/node_modules/lodash/xorBy.js
backend/node_modules/lodash/xorWith.js
backend/node_modules/lodash/zip.js
backend/node_modules/lodash/zipObject.js
backend/node_modules/lodash/zipObjectDeep.js
backend/node_modules/lodash/zipWith.js
```

### lodash.includes — 4 files

**KEEP**. Purpose: npm package lodash.includes (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash.includes/LICENSE
backend/node_modules/lodash.includes/README.md
backend/node_modules/lodash.includes/index.js
backend/node_modules/lodash.includes/package.json
```

### lodash.isboolean — 4 files

**KEEP**. Purpose: npm package lodash.isboolean (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash.isboolean/LICENSE
backend/node_modules/lodash.isboolean/README.md
backend/node_modules/lodash.isboolean/index.js
backend/node_modules/lodash.isboolean/package.json
```

### lodash.isinteger — 4 files

**KEEP**. Purpose: npm package lodash.isinteger (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash.isinteger/LICENSE
backend/node_modules/lodash.isinteger/README.md
backend/node_modules/lodash.isinteger/index.js
backend/node_modules/lodash.isinteger/package.json
```

### lodash.isnumber — 4 files

**KEEP**. Purpose: npm package lodash.isnumber (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash.isnumber/LICENSE
backend/node_modules/lodash.isnumber/README.md
backend/node_modules/lodash.isnumber/index.js
backend/node_modules/lodash.isnumber/package.json
```

### lodash.isplainobject — 4 files

**KEEP**. Purpose: npm package lodash.isplainobject (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash.isplainobject/LICENSE
backend/node_modules/lodash.isplainobject/README.md
backend/node_modules/lodash.isplainobject/index.js
backend/node_modules/lodash.isplainobject/package.json
```

### lodash.isstring — 4 files

**KEEP**. Purpose: npm package lodash.isstring (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash.isstring/LICENSE
backend/node_modules/lodash.isstring/README.md
backend/node_modules/lodash.isstring/index.js
backend/node_modules/lodash.isstring/package.json
```

### lodash.once — 4 files

**KEEP**. Purpose: npm package lodash.once (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/lodash.once/LICENSE
backend/node_modules/lodash.once/README.md
backend/node_modules/lodash.once/index.js
backend/node_modules/lodash.once/package.json
```

### math-intrinsics — 38 files

**KEEP**. Purpose: npm package math-intrinsics (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/math-intrinsics/.eslintrc
backend/node_modules/math-intrinsics/.github/FUNDING.yml
backend/node_modules/math-intrinsics/CHANGELOG.md
backend/node_modules/math-intrinsics/LICENSE
backend/node_modules/math-intrinsics/README.md
backend/node_modules/math-intrinsics/abs.d.ts
backend/node_modules/math-intrinsics/abs.js
backend/node_modules/math-intrinsics/constants/maxArrayLength.d.ts
backend/node_modules/math-intrinsics/constants/maxArrayLength.js
backend/node_modules/math-intrinsics/constants/maxSafeInteger.d.ts
backend/node_modules/math-intrinsics/constants/maxSafeInteger.js
backend/node_modules/math-intrinsics/constants/maxValue.d.ts
backend/node_modules/math-intrinsics/constants/maxValue.js
backend/node_modules/math-intrinsics/floor.d.ts
backend/node_modules/math-intrinsics/floor.js
backend/node_modules/math-intrinsics/isFinite.d.ts
backend/node_modules/math-intrinsics/isFinite.js
backend/node_modules/math-intrinsics/isInteger.d.ts
backend/node_modules/math-intrinsics/isInteger.js
backend/node_modules/math-intrinsics/isNaN.d.ts
backend/node_modules/math-intrinsics/isNaN.js
backend/node_modules/math-intrinsics/isNegativeZero.d.ts
backend/node_modules/math-intrinsics/isNegativeZero.js
backend/node_modules/math-intrinsics/max.d.ts
backend/node_modules/math-intrinsics/max.js
backend/node_modules/math-intrinsics/min.d.ts
backend/node_modules/math-intrinsics/min.js
backend/node_modules/math-intrinsics/mod.d.ts
backend/node_modules/math-intrinsics/mod.js
backend/node_modules/math-intrinsics/package.json
backend/node_modules/math-intrinsics/pow.d.ts
backend/node_modules/math-intrinsics/pow.js
backend/node_modules/math-intrinsics/round.d.ts
backend/node_modules/math-intrinsics/round.js
backend/node_modules/math-intrinsics/sign.d.ts
backend/node_modules/math-intrinsics/sign.js
backend/node_modules/math-intrinsics/test/index.js
backend/node_modules/math-intrinsics/tsconfig.json
```

### media-typer — 5 files

**KEEP**. Purpose: npm package media-typer (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/media-typer/HISTORY.md
backend/node_modules/media-typer/LICENSE
backend/node_modules/media-typer/README.md
backend/node_modules/media-typer/index.js
backend/node_modules/media-typer/package.json
```

### merge-descriptors — 5 files

**KEEP**. Purpose: npm package merge-descriptors (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/merge-descriptors/index.d.ts
backend/node_modules/merge-descriptors/index.js
backend/node_modules/merge-descriptors/license
backend/node_modules/merge-descriptors/package.json
backend/node_modules/merge-descriptors/readme.md
```

### mime-db — 6 files

**KEEP**. Purpose: npm package mime-db (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/mime-db/HISTORY.md
backend/node_modules/mime-db/LICENSE
backend/node_modules/mime-db/README.md
backend/node_modules/mime-db/db.json
backend/node_modules/mime-db/index.js
backend/node_modules/mime-db/package.json
```

### mime-types — 6 files

**KEEP**. Purpose: npm package mime-types (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/mime-types/HISTORY.md
backend/node_modules/mime-types/LICENSE
backend/node_modules/mime-types/README.md
backend/node_modules/mime-types/index.js
backend/node_modules/mime-types/mimeScore.js
backend/node_modules/mime-types/package.json
```

### minimatch — 53 files

**KEEP**. Purpose: npm package minimatch (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/minimatch/LICENSE.md
backend/node_modules/minimatch/README.md
backend/node_modules/minimatch/dist/commonjs/assert-valid-pattern.d.ts
backend/node_modules/minimatch/dist/commonjs/assert-valid-pattern.d.ts.map
backend/node_modules/minimatch/dist/commonjs/assert-valid-pattern.js
backend/node_modules/minimatch/dist/commonjs/assert-valid-pattern.js.map
backend/node_modules/minimatch/dist/commonjs/ast.d.ts
backend/node_modules/minimatch/dist/commonjs/ast.d.ts.map
backend/node_modules/minimatch/dist/commonjs/ast.js
backend/node_modules/minimatch/dist/commonjs/ast.js.map
backend/node_modules/minimatch/dist/commonjs/brace-expressions.d.ts
backend/node_modules/minimatch/dist/commonjs/brace-expressions.d.ts.map
backend/node_modules/minimatch/dist/commonjs/brace-expressions.js
backend/node_modules/minimatch/dist/commonjs/brace-expressions.js.map
backend/node_modules/minimatch/dist/commonjs/escape.d.ts
backend/node_modules/minimatch/dist/commonjs/escape.d.ts.map
backend/node_modules/minimatch/dist/commonjs/escape.js
backend/node_modules/minimatch/dist/commonjs/escape.js.map
backend/node_modules/minimatch/dist/commonjs/index.d.ts
backend/node_modules/minimatch/dist/commonjs/index.d.ts.map
backend/node_modules/minimatch/dist/commonjs/index.js
backend/node_modules/minimatch/dist/commonjs/index.js.map
backend/node_modules/minimatch/dist/commonjs/package.json
backend/node_modules/minimatch/dist/commonjs/unescape.d.ts
backend/node_modules/minimatch/dist/commonjs/unescape.d.ts.map
backend/node_modules/minimatch/dist/commonjs/unescape.js
backend/node_modules/minimatch/dist/commonjs/unescape.js.map
backend/node_modules/minimatch/dist/esm/assert-valid-pattern.d.ts
backend/node_modules/minimatch/dist/esm/assert-valid-pattern.d.ts.map
backend/node_modules/minimatch/dist/esm/assert-valid-pattern.js
backend/node_modules/minimatch/dist/esm/assert-valid-pattern.js.map
backend/node_modules/minimatch/dist/esm/ast.d.ts
backend/node_modules/minimatch/dist/esm/ast.d.ts.map
backend/node_modules/minimatch/dist/esm/ast.js
backend/node_modules/minimatch/dist/esm/ast.js.map
backend/node_modules/minimatch/dist/esm/brace-expressions.d.ts
backend/node_modules/minimatch/dist/esm/brace-expressions.d.ts.map
backend/node_modules/minimatch/dist/esm/brace-expressions.js
backend/node_modules/minimatch/dist/esm/brace-expressions.js.map
backend/node_modules/minimatch/dist/esm/escape.d.ts
backend/node_modules/minimatch/dist/esm/escape.d.ts.map
backend/node_modules/minimatch/dist/esm/escape.js
backend/node_modules/minimatch/dist/esm/escape.js.map
backend/node_modules/minimatch/dist/esm/index.d.ts
backend/node_modules/minimatch/dist/esm/index.d.ts.map
backend/node_modules/minimatch/dist/esm/index.js
backend/node_modules/minimatch/dist/esm/index.js.map
backend/node_modules/minimatch/dist/esm/package.json
backend/node_modules/minimatch/dist/esm/unescape.d.ts
backend/node_modules/minimatch/dist/esm/unescape.d.ts.map
backend/node_modules/minimatch/dist/esm/unescape.js
backend/node_modules/minimatch/dist/esm/unescape.js.map
backend/node_modules/minimatch/package.json
```

### moment — 545 files

**KEEP**. Purpose: npm package moment (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/moment/CHANGELOG.md
backend/node_modules/moment/LICENSE
backend/node_modules/moment/README.md
backend/node_modules/moment/dist/locale/af.js
backend/node_modules/moment/dist/locale/am-et.js
backend/node_modules/moment/dist/locale/ar-dz.js
backend/node_modules/moment/dist/locale/ar-kw.js
backend/node_modules/moment/dist/locale/ar-ly.js
backend/node_modules/moment/dist/locale/ar-ma.js
backend/node_modules/moment/dist/locale/ar-ps.js
backend/node_modules/moment/dist/locale/ar-sa.js
backend/node_modules/moment/dist/locale/ar-tn.js
backend/node_modules/moment/dist/locale/ar.js
backend/node_modules/moment/dist/locale/az.js
backend/node_modules/moment/dist/locale/be.js
backend/node_modules/moment/dist/locale/bg.js
backend/node_modules/moment/dist/locale/bm.js
backend/node_modules/moment/dist/locale/bn-bd.js
backend/node_modules/moment/dist/locale/bn.js
backend/node_modules/moment/dist/locale/bo.js
backend/node_modules/moment/dist/locale/br.js
backend/node_modules/moment/dist/locale/bs.js
backend/node_modules/moment/dist/locale/ca.js
backend/node_modules/moment/dist/locale/cs.js
backend/node_modules/moment/dist/locale/cv.js
backend/node_modules/moment/dist/locale/cy.js
backend/node_modules/moment/dist/locale/da.js
backend/node_modules/moment/dist/locale/de-at.js
backend/node_modules/moment/dist/locale/de-ch.js
backend/node_modules/moment/dist/locale/de.js
backend/node_modules/moment/dist/locale/dv.js
backend/node_modules/moment/dist/locale/el.js
backend/node_modules/moment/dist/locale/en-au.js
backend/node_modules/moment/dist/locale/en-ca.js
backend/node_modules/moment/dist/locale/en-gb.js
backend/node_modules/moment/dist/locale/en-ie.js
backend/node_modules/moment/dist/locale/en-il.js
backend/node_modules/moment/dist/locale/en-in.js
backend/node_modules/moment/dist/locale/en-nz.js
backend/node_modules/moment/dist/locale/en-sg.js
backend/node_modules/moment/dist/locale/eo.js
backend/node_modules/moment/dist/locale/es-do.js
backend/node_modules/moment/dist/locale/es-mx.js
backend/node_modules/moment/dist/locale/es-us.js
backend/node_modules/moment/dist/locale/es.js
backend/node_modules/moment/dist/locale/et.js
backend/node_modules/moment/dist/locale/eu.js
backend/node_modules/moment/dist/locale/fa.js
backend/node_modules/moment/dist/locale/fi.js
backend/node_modules/moment/dist/locale/fil.js
backend/node_modules/moment/dist/locale/fo.js
backend/node_modules/moment/dist/locale/fr-ca.js
backend/node_modules/moment/dist/locale/fr-ch.js
backend/node_modules/moment/dist/locale/fr.js
backend/node_modules/moment/dist/locale/fy.js
backend/node_modules/moment/dist/locale/ga.js
backend/node_modules/moment/dist/locale/gd.js
backend/node_modules/moment/dist/locale/gl.js
backend/node_modules/moment/dist/locale/gom-deva.js
backend/node_modules/moment/dist/locale/gom-latn.js
backend/node_modules/moment/dist/locale/gu.js
backend/node_modules/moment/dist/locale/he.js
backend/node_modules/moment/dist/locale/hi.js
backend/node_modules/moment/dist/locale/hr.js
backend/node_modules/moment/dist/locale/hu.js
backend/node_modules/moment/dist/locale/hy-am.js
backend/node_modules/moment/dist/locale/id.js
backend/node_modules/moment/dist/locale/is.js
backend/node_modules/moment/dist/locale/it-ch.js
backend/node_modules/moment/dist/locale/it.js
backend/node_modules/moment/dist/locale/ja.js
backend/node_modules/moment/dist/locale/jv.js
backend/node_modules/moment/dist/locale/ka.js
backend/node_modules/moment/dist/locale/kk.js
backend/node_modules/moment/dist/locale/km.js
backend/node_modules/moment/dist/locale/kn.js
backend/node_modules/moment/dist/locale/ko.js
backend/node_modules/moment/dist/locale/ku-kmr.js
backend/node_modules/moment/dist/locale/ku.js
backend/node_modules/moment/dist/locale/ky.js
backend/node_modules/moment/dist/locale/lb.js
backend/node_modules/moment/dist/locale/lo.js
backend/node_modules/moment/dist/locale/lt.js
backend/node_modules/moment/dist/locale/lv.js
backend/node_modules/moment/dist/locale/me.js
backend/node_modules/moment/dist/locale/mi.js
backend/node_modules/moment/dist/locale/mk.js
backend/node_modules/moment/dist/locale/ml.js
backend/node_modules/moment/dist/locale/mn.js
backend/node_modules/moment/dist/locale/mr.js
backend/node_modules/moment/dist/locale/ms-my.js
backend/node_modules/moment/dist/locale/ms.js
backend/node_modules/moment/dist/locale/mt.js
backend/node_modules/moment/dist/locale/my.js
backend/node_modules/moment/dist/locale/nb.js
backend/node_modules/moment/dist/locale/ne.js
backend/node_modules/moment/dist/locale/nl-be.js
backend/node_modules/moment/dist/locale/nl.js
backend/node_modules/moment/dist/locale/nn.js
backend/node_modules/moment/dist/locale/oc-lnc.js
backend/node_modules/moment/dist/locale/pa-in.js
backend/node_modules/moment/dist/locale/pl.js
backend/node_modules/moment/dist/locale/ps.js
backend/node_modules/moment/dist/locale/pt-br.js
backend/node_modules/moment/dist/locale/pt.js
backend/node_modules/moment/dist/locale/ro.js
backend/node_modules/moment/dist/locale/ru.js
backend/node_modules/moment/dist/locale/sd.js
backend/node_modules/moment/dist/locale/se.js
backend/node_modules/moment/dist/locale/si.js
backend/node_modules/moment/dist/locale/sk.js
backend/node_modules/moment/dist/locale/sl.js
backend/node_modules/moment/dist/locale/sq.js
backend/node_modules/moment/dist/locale/sr-cyrl.js
backend/node_modules/moment/dist/locale/sr.js
backend/node_modules/moment/dist/locale/ss.js
backend/node_modules/moment/dist/locale/sv.js
backend/node_modules/moment/dist/locale/sw.js
backend/node_modules/moment/dist/locale/ta.js
backend/node_modules/moment/dist/locale/te.js
backend/node_modules/moment/dist/locale/tet.js
backend/node_modules/moment/dist/locale/tg.js
backend/node_modules/moment/dist/locale/th.js
backend/node_modules/moment/dist/locale/tk.js
backend/node_modules/moment/dist/locale/tl-ph.js
backend/node_modules/moment/dist/locale/tlh.js
backend/node_modules/moment/dist/locale/tr.js
backend/node_modules/moment/dist/locale/tzl.js
backend/node_modules/moment/dist/locale/tzm-latn.js
backend/node_modules/moment/dist/locale/tzm.js
backend/node_modules/moment/dist/locale/ug-cn.js
backend/node_modules/moment/dist/locale/uk.js
backend/node_modules/moment/dist/locale/ur.js
backend/node_modules/moment/dist/locale/uz-latn.js
backend/node_modules/moment/dist/locale/uz.js
backend/node_modules/moment/dist/locale/vi.js
backend/node_modules/moment/dist/locale/x-pseudo.js
backend/node_modules/moment/dist/locale/yo.js
backend/node_modules/moment/dist/locale/zh-cn.js
backend/node_modules/moment/dist/locale/zh-hk.js
backend/node_modules/moment/dist/locale/zh-mo.js
backend/node_modules/moment/dist/locale/zh-tw.js
backend/node_modules/moment/dist/moment.js
backend/node_modules/moment/dojo.profile.js
backend/node_modules/moment/ender.js
backend/node_modules/moment/locale/af.js
backend/node_modules/moment/locale/am-et.js
backend/node_modules/moment/locale/ar-dz.js
backend/node_modules/moment/locale/ar-kw.js
backend/node_modules/moment/locale/ar-ly.js
backend/node_modules/moment/locale/ar-ma.js
backend/node_modules/moment/locale/ar-ps.js
backend/node_modules/moment/locale/ar-sa.js
backend/node_modules/moment/locale/ar-tn.js
backend/node_modules/moment/locale/ar.js
backend/node_modules/moment/locale/az.js
backend/node_modules/moment/locale/be.js
backend/node_modules/moment/locale/bg.js
backend/node_modules/moment/locale/bm.js
backend/node_modules/moment/locale/bn-bd.js
backend/node_modules/moment/locale/bn.js
backend/node_modules/moment/locale/bo.js
backend/node_modules/moment/locale/br.js
backend/node_modules/moment/locale/bs.js
backend/node_modules/moment/locale/ca.js
backend/node_modules/moment/locale/cs.js
backend/node_modules/moment/locale/cv.js
backend/node_modules/moment/locale/cy.js
backend/node_modules/moment/locale/da.js
backend/node_modules/moment/locale/de-at.js
backend/node_modules/moment/locale/de-ch.js
backend/node_modules/moment/locale/de.js
backend/node_modules/moment/locale/dv.js
backend/node_modules/moment/locale/el.js
backend/node_modules/moment/locale/en-au.js
backend/node_modules/moment/locale/en-ca.js
backend/node_modules/moment/locale/en-gb.js
backend/node_modules/moment/locale/en-ie.js
backend/node_modules/moment/locale/en-il.js
backend/node_modules/moment/locale/en-in.js
backend/node_modules/moment/locale/en-nz.js
backend/node_modules/moment/locale/en-sg.js
backend/node_modules/moment/locale/eo.js
backend/node_modules/moment/locale/es-do.js
backend/node_modules/moment/locale/es-mx.js
backend/node_modules/moment/locale/es-us.js
backend/node_modules/moment/locale/es.js
backend/node_modules/moment/locale/et.js
backend/node_modules/moment/locale/eu.js
backend/node_modules/moment/locale/fa.js
backend/node_modules/moment/locale/fi.js
backend/node_modules/moment/locale/fil.js
backend/node_modules/moment/locale/fo.js
backend/node_modules/moment/locale/fr-ca.js
backend/node_modules/moment/locale/fr-ch.js
backend/node_modules/moment/locale/fr.js
backend/node_modules/moment/locale/fy.js
backend/node_modules/moment/locale/ga.js
backend/node_modules/moment/locale/gd.js
backend/node_modules/moment/locale/gl.js
backend/node_modules/moment/locale/gom-deva.js
backend/node_modules/moment/locale/gom-latn.js
backend/node_modules/moment/locale/gu.js
backend/node_modules/moment/locale/he.js
backend/node_modules/moment/locale/hi.js
backend/node_modules/moment/locale/hr.js
backend/node_modules/moment/locale/hu.js
backend/node_modules/moment/locale/hy-am.js
backend/node_modules/moment/locale/id.js
backend/node_modules/moment/locale/is.js
backend/node_modules/moment/locale/it-ch.js
backend/node_modules/moment/locale/it.js
backend/node_modules/moment/locale/ja.js
backend/node_modules/moment/locale/jv.js
backend/node_modules/moment/locale/ka.js
backend/node_modules/moment/locale/kk.js
backend/node_modules/moment/locale/km.js
backend/node_modules/moment/locale/kn.js
backend/node_modules/moment/locale/ko.js
backend/node_modules/moment/locale/ku-kmr.js
backend/node_modules/moment/locale/ku.js
backend/node_modules/moment/locale/ky.js
backend/node_modules/moment/locale/lb.js
backend/node_modules/moment/locale/lo.js
backend/node_modules/moment/locale/lt.js
backend/node_modules/moment/locale/lv.js
backend/node_modules/moment/locale/me.js
backend/node_modules/moment/locale/mi.js
backend/node_modules/moment/locale/mk.js
backend/node_modules/moment/locale/ml.js
backend/node_modules/moment/locale/mn.js
backend/node_modules/moment/locale/mr.js
backend/node_modules/moment/locale/ms-my.js
backend/node_modules/moment/locale/ms.js
backend/node_modules/moment/locale/mt.js
backend/node_modules/moment/locale/my.js
backend/node_modules/moment/locale/nb.js
backend/node_modules/moment/locale/ne.js
backend/node_modules/moment/locale/nl-be.js
backend/node_modules/moment/locale/nl.js
backend/node_modules/moment/locale/nn.js
backend/node_modules/moment/locale/oc-lnc.js
backend/node_modules/moment/locale/pa-in.js
backend/node_modules/moment/locale/pl.js
backend/node_modules/moment/locale/ps.js
backend/node_modules/moment/locale/pt-br.js
backend/node_modules/moment/locale/pt.js
backend/node_modules/moment/locale/ro.js
backend/node_modules/moment/locale/ru.js
backend/node_modules/moment/locale/sd.js
backend/node_modules/moment/locale/se.js
backend/node_modules/moment/locale/si.js
backend/node_modules/moment/locale/sk.js
backend/node_modules/moment/locale/sl.js
backend/node_modules/moment/locale/sq.js
backend/node_modules/moment/locale/sr-cyrl.js
backend/node_modules/moment/locale/sr.js
backend/node_modules/moment/locale/ss.js
backend/node_modules/moment/locale/sv.js
backend/node_modules/moment/locale/sw.js
backend/node_modules/moment/locale/ta.js
backend/node_modules/moment/locale/te.js
backend/node_modules/moment/locale/tet.js
backend/node_modules/moment/locale/tg.js
backend/node_modules/moment/locale/th.js
backend/node_modules/moment/locale/tk.js
backend/node_modules/moment/locale/tl-ph.js
backend/node_modules/moment/locale/tlh.js
backend/node_modules/moment/locale/tr.js
backend/node_modules/moment/locale/tzl.js
backend/node_modules/moment/locale/tzm-latn.js
backend/node_modules/moment/locale/tzm.js
backend/node_modules/moment/locale/ug-cn.js
backend/node_modules/moment/locale/uk.js
backend/node_modules/moment/locale/ur.js
backend/node_modules/moment/locale/uz-latn.js
backend/node_modules/moment/locale/uz.js
backend/node_modules/moment/locale/vi.js
backend/node_modules/moment/locale/x-pseudo.js
backend/node_modules/moment/locale/yo.js
backend/node_modules/moment/locale/zh-cn.js
backend/node_modules/moment/locale/zh-hk.js
backend/node_modules/moment/locale/zh-mo.js
backend/node_modules/moment/locale/zh-tw.js
backend/node_modules/moment/min/locales.js
backend/node_modules/moment/min/locales.min.js
backend/node_modules/moment/min/locales.min.js.map
backend/node_modules/moment/min/moment-with-locales.js
backend/node_modules/moment/min/moment-with-locales.min.js
backend/node_modules/moment/min/moment-with-locales.min.js.map
backend/node_modules/moment/min/moment.min.js
backend/node_modules/moment/min/moment.min.js.map
backend/node_modules/moment/moment.d.ts
backend/node_modules/moment/moment.js
backend/node_modules/moment/package.json
backend/node_modules/moment/src/lib/create/check-overflow.js
backend/node_modules/moment/src/lib/create/date-from-array.js
backend/node_modules/moment/src/lib/create/from-anything.js
backend/node_modules/moment/src/lib/create/from-array.js
backend/node_modules/moment/src/lib/create/from-object.js
backend/node_modules/moment/src/lib/create/from-string-and-array.js
backend/node_modules/moment/src/lib/create/from-string-and-format.js
backend/node_modules/moment/src/lib/create/from-string.js
backend/node_modules/moment/src/lib/create/local.js
backend/node_modules/moment/src/lib/create/parsing-flags.js
backend/node_modules/moment/src/lib/create/utc.js
backend/node_modules/moment/src/lib/create/valid.js
backend/node_modules/moment/src/lib/duration/abs.js
backend/node_modules/moment/src/lib/duration/add-subtract.js
backend/node_modules/moment/src/lib/duration/as.js
backend/node_modules/moment/src/lib/duration/bubble.js
backend/node_modules/moment/src/lib/duration/clone.js
backend/node_modules/moment/src/lib/duration/constructor.js
backend/node_modules/moment/src/lib/duration/create.js
backend/node_modules/moment/src/lib/duration/duration.js
backend/node_modules/moment/src/lib/duration/get.js
backend/node_modules/moment/src/lib/duration/humanize.js
backend/node_modules/moment/src/lib/duration/iso-string.js
backend/node_modules/moment/src/lib/duration/prototype.js
backend/node_modules/moment/src/lib/duration/valid.js
backend/node_modules/moment/src/lib/format/format.js
backend/node_modules/moment/src/lib/locale/base-config.js
backend/node_modules/moment/src/lib/locale/calendar.js
backend/node_modules/moment/src/lib/locale/constructor.js
backend/node_modules/moment/src/lib/locale/en.js
backend/node_modules/moment/src/lib/locale/formats.js
backend/node_modules/moment/src/lib/locale/invalid.js
backend/node_modules/moment/src/lib/locale/lists.js
backend/node_modules/moment/src/lib/locale/locale.js
backend/node_modules/moment/src/lib/locale/locales.js
backend/node_modules/moment/src/lib/locale/ordinal.js
backend/node_modules/moment/src/lib/locale/pre-post-format.js
backend/node_modules/moment/src/lib/locale/prototype.js
backend/node_modules/moment/src/lib/locale/relative.js
backend/node_modules/moment/src/lib/locale/set.js
backend/node_modules/moment/src/lib/moment/add-subtract.js
backend/node_modules/moment/src/lib/moment/calendar.js
backend/node_modules/moment/src/lib/moment/clone.js
backend/node_modules/moment/src/lib/moment/compare.js
backend/node_modules/moment/src/lib/moment/constructor.js
backend/node_modules/moment/src/lib/moment/creation-data.js
backend/node_modules/moment/src/lib/moment/diff.js
backend/node_modules/moment/src/lib/moment/format.js
backend/node_modules/moment/src/lib/moment/from.js
backend/node_modules/moment/src/lib/moment/get-set.js
backend/node_modules/moment/src/lib/moment/locale.js
backend/node_modules/moment/src/lib/moment/min-max.js
backend/node_modules/moment/src/lib/moment/moment.js
backend/node_modules/moment/src/lib/moment/now.js
backend/node_modules/moment/src/lib/moment/prototype.js
backend/node_modules/moment/src/lib/moment/start-end-of.js
backend/node_modules/moment/src/lib/moment/to-type.js
backend/node_modules/moment/src/lib/moment/to.js
backend/node_modules/moment/src/lib/moment/valid.js
backend/node_modules/moment/src/lib/parse/regex.js
backend/node_modules/moment/src/lib/parse/token.js
backend/node_modules/moment/src/lib/units/aliases.js
backend/node_modules/moment/src/lib/units/constants.js
backend/node_modules/moment/src/lib/units/day-of-month.js
backend/node_modules/moment/src/lib/units/day-of-week.js
backend/node_modules/moment/src/lib/units/day-of-year.js
backend/node_modules/moment/src/lib/units/era.js
backend/node_modules/moment/src/lib/units/hour.js
backend/node_modules/moment/src/lib/units/millisecond.js
backend/node_modules/moment/src/lib/units/minute.js
backend/node_modules/moment/src/lib/units/month.js
backend/node_modules/moment/src/lib/units/offset.js
backend/node_modules/moment/src/lib/units/priorities.js
backend/node_modules/moment/src/lib/units/quarter.js
backend/node_modules/moment/src/lib/units/second.js
backend/node_modules/moment/src/lib/units/timestamp.js
backend/node_modules/moment/src/lib/units/timezone.js
backend/node_modules/moment/src/lib/units/units.js
backend/node_modules/moment/src/lib/units/week-calendar-utils.js
backend/node_modules/moment/src/lib/units/week-year.js
backend/node_modules/moment/src/lib/units/week.js
backend/node_modules/moment/src/lib/units/year.js
backend/node_modules/moment/src/lib/utils/abs-ceil.js
backend/node_modules/moment/src/lib/utils/abs-floor.js
backend/node_modules/moment/src/lib/utils/abs-round.js
backend/node_modules/moment/src/lib/utils/compare-arrays.js
backend/node_modules/moment/src/lib/utils/defaults.js
backend/node_modules/moment/src/lib/utils/deprecate.js
backend/node_modules/moment/src/lib/utils/extend.js
backend/node_modules/moment/src/lib/utils/has-own-prop.js
backend/node_modules/moment/src/lib/utils/hooks.js
backend/node_modules/moment/src/lib/utils/index-of.js
backend/node_modules/moment/src/lib/utils/is-array.js
backend/node_modules/moment/src/lib/utils/is-calendar-spec.js
backend/node_modules/moment/src/lib/utils/is-date.js
backend/node_modules/moment/src/lib/utils/is-function.js
backend/node_modules/moment/src/lib/utils/is-leap-year.js
backend/node_modules/moment/src/lib/utils/is-moment-input.js
backend/node_modules/moment/src/lib/utils/is-number.js
backend/node_modules/moment/src/lib/utils/is-object-empty.js
backend/node_modules/moment/src/lib/utils/is-object.js
backend/node_modules/moment/src/lib/utils/is-string.js
backend/node_modules/moment/src/lib/utils/is-undefined.js
backend/node_modules/moment/src/lib/utils/keys.js
backend/node_modules/moment/src/lib/utils/map.js
backend/node_modules/moment/src/lib/utils/mod.js
backend/node_modules/moment/src/lib/utils/some.js
backend/node_modules/moment/src/lib/utils/to-int.js
backend/node_modules/moment/src/lib/utils/zero-fill.js
backend/node_modules/moment/src/locale/af.js
backend/node_modules/moment/src/locale/am-et.js
backend/node_modules/moment/src/locale/ar-dz.js
backend/node_modules/moment/src/locale/ar-kw.js
backend/node_modules/moment/src/locale/ar-ly.js
backend/node_modules/moment/src/locale/ar-ma.js
backend/node_modules/moment/src/locale/ar-ps.js
backend/node_modules/moment/src/locale/ar-sa.js
backend/node_modules/moment/src/locale/ar-tn.js
backend/node_modules/moment/src/locale/ar.js
backend/node_modules/moment/src/locale/az.js
backend/node_modules/moment/src/locale/be.js
backend/node_modules/moment/src/locale/bg.js
backend/node_modules/moment/src/locale/bm.js
backend/node_modules/moment/src/locale/bn-bd.js
backend/node_modules/moment/src/locale/bn.js
backend/node_modules/moment/src/locale/bo.js
backend/node_modules/moment/src/locale/br.js
backend/node_modules/moment/src/locale/bs.js
backend/node_modules/moment/src/locale/ca.js
backend/node_modules/moment/src/locale/cs.js
backend/node_modules/moment/src/locale/cv.js
backend/node_modules/moment/src/locale/cy.js
backend/node_modules/moment/src/locale/da.js
backend/node_modules/moment/src/locale/de-at.js
backend/node_modules/moment/src/locale/de-ch.js
backend/node_modules/moment/src/locale/de.js
backend/node_modules/moment/src/locale/dv.js
backend/node_modules/moment/src/locale/el.js
backend/node_modules/moment/src/locale/en-au.js
backend/node_modules/moment/src/locale/en-ca.js
backend/node_modules/moment/src/locale/en-gb.js
backend/node_modules/moment/src/locale/en-ie.js
backend/node_modules/moment/src/locale/en-il.js
backend/node_modules/moment/src/locale/en-in.js
backend/node_modules/moment/src/locale/en-nz.js
backend/node_modules/moment/src/locale/en-sg.js
backend/node_modules/moment/src/locale/eo.js
backend/node_modules/moment/src/locale/es-do.js
backend/node_modules/moment/src/locale/es-mx.js
backend/node_modules/moment/src/locale/es-us.js
backend/node_modules/moment/src/locale/es.js
backend/node_modules/moment/src/locale/et.js
backend/node_modules/moment/src/locale/eu.js
backend/node_modules/moment/src/locale/fa.js
backend/node_modules/moment/src/locale/fi.js
backend/node_modules/moment/src/locale/fil.js
backend/node_modules/moment/src/locale/fo.js
backend/node_modules/moment/src/locale/fr-ca.js
backend/node_modules/moment/src/locale/fr-ch.js
backend/node_modules/moment/src/locale/fr.js
backend/node_modules/moment/src/locale/fy.js
backend/node_modules/moment/src/locale/ga.js
backend/node_modules/moment/src/locale/gd.js
backend/node_modules/moment/src/locale/gl.js
backend/node_modules/moment/src/locale/gom-deva.js
backend/node_modules/moment/src/locale/gom-latn.js
backend/node_modules/moment/src/locale/gu.js
backend/node_modules/moment/src/locale/he.js
backend/node_modules/moment/src/locale/hi.js
backend/node_modules/moment/src/locale/hr.js
backend/node_modules/moment/src/locale/hu.js
backend/node_modules/moment/src/locale/hy-am.js
backend/node_modules/moment/src/locale/id.js
backend/node_modules/moment/src/locale/is.js
backend/node_modules/moment/src/locale/it-ch.js
backend/node_modules/moment/src/locale/it.js
backend/node_modules/moment/src/locale/ja.js
backend/node_modules/moment/src/locale/jv.js
backend/node_modules/moment/src/locale/ka.js
backend/node_modules/moment/src/locale/kk.js
backend/node_modules/moment/src/locale/km.js
backend/node_modules/moment/src/locale/kn.js
backend/node_modules/moment/src/locale/ko.js
backend/node_modules/moment/src/locale/ku-kmr.js
backend/node_modules/moment/src/locale/ku.js
backend/node_modules/moment/src/locale/ky.js
backend/node_modules/moment/src/locale/lb.js
backend/node_modules/moment/src/locale/lo.js
backend/node_modules/moment/src/locale/lt.js
backend/node_modules/moment/src/locale/lv.js
backend/node_modules/moment/src/locale/me.js
backend/node_modules/moment/src/locale/mi.js
backend/node_modules/moment/src/locale/mk.js
backend/node_modules/moment/src/locale/ml.js
backend/node_modules/moment/src/locale/mn.js
backend/node_modules/moment/src/locale/mr.js
backend/node_modules/moment/src/locale/ms-my.js
backend/node_modules/moment/src/locale/ms.js
backend/node_modules/moment/src/locale/mt.js
backend/node_modules/moment/src/locale/my.js
backend/node_modules/moment/src/locale/nb.js
backend/node_modules/moment/src/locale/ne.js
backend/node_modules/moment/src/locale/nl-be.js
backend/node_modules/moment/src/locale/nl.js
backend/node_modules/moment/src/locale/nn.js
backend/node_modules/moment/src/locale/oc-lnc.js
backend/node_modules/moment/src/locale/pa-in.js
backend/node_modules/moment/src/locale/pl.js
backend/node_modules/moment/src/locale/ps.js
backend/node_modules/moment/src/locale/pt-br.js
backend/node_modules/moment/src/locale/pt.js
backend/node_modules/moment/src/locale/ro.js
backend/node_modules/moment/src/locale/ru.js
backend/node_modules/moment/src/locale/sd.js
backend/node_modules/moment/src/locale/se.js
backend/node_modules/moment/src/locale/si.js
backend/node_modules/moment/src/locale/sk.js
backend/node_modules/moment/src/locale/sl.js
backend/node_modules/moment/src/locale/sq.js
backend/node_modules/moment/src/locale/sr-cyrl.js
backend/node_modules/moment/src/locale/sr.js
backend/node_modules/moment/src/locale/ss.js
backend/node_modules/moment/src/locale/sv.js
backend/node_modules/moment/src/locale/sw.js
backend/node_modules/moment/src/locale/ta.js
backend/node_modules/moment/src/locale/te.js
backend/node_modules/moment/src/locale/tet.js
backend/node_modules/moment/src/locale/tg.js
backend/node_modules/moment/src/locale/th.js
backend/node_modules/moment/src/locale/tk.js
backend/node_modules/moment/src/locale/tl-ph.js
backend/node_modules/moment/src/locale/tlh.js
backend/node_modules/moment/src/locale/tr.js
backend/node_modules/moment/src/locale/tzl.js
backend/node_modules/moment/src/locale/tzm-latn.js
backend/node_modules/moment/src/locale/tzm.js
backend/node_modules/moment/src/locale/ug-cn.js
backend/node_modules/moment/src/locale/uk.js
backend/node_modules/moment/src/locale/ur.js
backend/node_modules/moment/src/locale/uz-latn.js
backend/node_modules/moment/src/locale/uz.js
backend/node_modules/moment/src/locale/vi.js
backend/node_modules/moment/src/locale/x-pseudo.js
backend/node_modules/moment/src/locale/yo.js
backend/node_modules/moment/src/locale/zh-cn.js
backend/node_modules/moment/src/locale/zh-hk.js
backend/node_modules/moment/src/locale/zh-mo.js
backend/node_modules/moment/src/locale/zh-tw.js
backend/node_modules/moment/src/moment.js
backend/node_modules/moment/ts3.1-typings/moment.d.ts
```

### moment-timezone — 22 files

**KEEP**. Purpose: npm package moment-timezone (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/moment-timezone/.editorconfig
backend/node_modules/moment-timezone/LICENSE
backend/node_modules/moment-timezone/README.md
backend/node_modules/moment-timezone/builds/moment-timezone-with-data-10-year-range.js
backend/node_modules/moment-timezone/builds/moment-timezone-with-data-10-year-range.min.js
backend/node_modules/moment-timezone/builds/moment-timezone-with-data-1970-2030.js
backend/node_modules/moment-timezone/builds/moment-timezone-with-data-1970-2030.min.js
backend/node_modules/moment-timezone/builds/moment-timezone-with-data-2012-2022.js
backend/node_modules/moment-timezone/builds/moment-timezone-with-data-2012-2022.min.js
backend/node_modules/moment-timezone/builds/moment-timezone-with-data.js
backend/node_modules/moment-timezone/builds/moment-timezone-with-data.min.js
backend/node_modules/moment-timezone/builds/moment-timezone.min.js
backend/node_modules/moment-timezone/changelog.md
backend/node_modules/moment-timezone/composer.json
backend/node_modules/moment-timezone/data/meta/latest.json
backend/node_modules/moment-timezone/data/packed/latest.json
backend/node_modules/moment-timezone/index.d.ts
backend/node_modules/moment-timezone/index.js
backend/node_modules/moment-timezone/moment-timezone-utils.d.ts
backend/node_modules/moment-timezone/moment-timezone-utils.js
backend/node_modules/moment-timezone/moment-timezone.js
backend/node_modules/moment-timezone/package.json
```

### ms — 4 files

**KEEP**. Purpose: npm package ms (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/ms/index.js
backend/node_modules/ms/license.md
backend/node_modules/ms/package.json
backend/node_modules/ms/readme.md
```

### multer — 33 files

**KEEP**. Purpose: npm package multer (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/multer/LICENSE
backend/node_modules/multer/README.md
backend/node_modules/multer/index.js
backend/node_modules/multer/lib/counter.js
backend/node_modules/multer/lib/file-appender.js
backend/node_modules/multer/lib/make-middleware.js
backend/node_modules/multer/lib/multer-error.js
backend/node_modules/multer/lib/remove-uploaded-files.js
backend/node_modules/multer/lib/validate-limits.js
backend/node_modules/multer/node_modules/media-typer/HISTORY.md
backend/node_modules/multer/node_modules/media-typer/LICENSE
backend/node_modules/multer/node_modules/media-typer/README.md
backend/node_modules/multer/node_modules/media-typer/index.js
backend/node_modules/multer/node_modules/media-typer/package.json
backend/node_modules/multer/node_modules/mime-db/HISTORY.md
backend/node_modules/multer/node_modules/mime-db/LICENSE
backend/node_modules/multer/node_modules/mime-db/README.md
backend/node_modules/multer/node_modules/mime-db/db.json
backend/node_modules/multer/node_modules/mime-db/index.js
backend/node_modules/multer/node_modules/mime-db/package.json
backend/node_modules/multer/node_modules/mime-types/HISTORY.md
backend/node_modules/multer/node_modules/mime-types/LICENSE
backend/node_modules/multer/node_modules/mime-types/README.md
backend/node_modules/multer/node_modules/mime-types/index.js
backend/node_modules/multer/node_modules/mime-types/package.json
backend/node_modules/multer/node_modules/type-is/HISTORY.md
backend/node_modules/multer/node_modules/type-is/LICENSE
backend/node_modules/multer/node_modules/type-is/README.md
backend/node_modules/multer/node_modules/type-is/index.js
backend/node_modules/multer/node_modules/type-is/package.json
backend/node_modules/multer/package.json
backend/node_modules/multer/storage/disk.js
backend/node_modules/multer/storage/memory.js
```

### negotiator — 15 files

**KEEP**. Purpose: npm package negotiator (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/negotiator/LICENSE
backend/node_modules/negotiator/README.md
backend/node_modules/negotiator/index.js
backend/node_modules/negotiator/lib/accept.js
backend/node_modules/negotiator/lib/charset.js
backend/node_modules/negotiator/lib/encoding.js
backend/node_modules/negotiator/lib/language.js
backend/node_modules/negotiator/lib/mediaType.js
backend/node_modules/negotiator/node_modules/content-type/LICENSE
backend/node_modules/negotiator/node_modules/content-type/README.md
backend/node_modules/negotiator/node_modules/content-type/dist/index.d.ts
backend/node_modules/negotiator/node_modules/content-type/dist/index.js
backend/node_modules/negotiator/node_modules/content-type/dist/index.js.map
backend/node_modules/negotiator/node_modules/content-type/package.json
backend/node_modules/negotiator/package.json
```

### node-addon-api — 18 files

**KEEP**. Purpose: npm package node-addon-api (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/node-addon-api/LICENSE.md
backend/node_modules/node-addon-api/README.md
backend/node_modules/node-addon-api/common.gypi
backend/node_modules/node-addon-api/except.gypi
backend/node_modules/node-addon-api/index.js
backend/node_modules/node-addon-api/napi-inl.deprecated.h
backend/node_modules/node-addon-api/napi-inl.h
backend/node_modules/node-addon-api/napi.h
backend/node_modules/node-addon-api/node_addon_api.gyp
backend/node_modules/node-addon-api/node_api.gyp
backend/node_modules/node-addon-api/noexcept.gypi
backend/node_modules/node-addon-api/nothing.c
backend/node_modules/node-addon-api/package-support.json
backend/node_modules/node-addon-api/package.json
backend/node_modules/node-addon-api/tools/README.md
backend/node_modules/node-addon-api/tools/check-napi.js
backend/node_modules/node-addon-api/tools/clang-format.js
backend/node_modules/node-addon-api/tools/conversion.js
```

### node-gyp-build — 9 files

**KEEP**. Purpose: npm package node-gyp-build (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/node-gyp-build/LICENSE
backend/node_modules/node-gyp-build/README.md
backend/node_modules/node-gyp-build/SECURITY.md
backend/node_modules/node-gyp-build/bin.js
backend/node_modules/node-gyp-build/build-test.js
backend/node_modules/node-gyp-build/index.js
backend/node_modules/node-gyp-build/node-gyp-build.js
backend/node_modules/node-gyp-build/optional.js
backend/node_modules/node-gyp-build/package.json
```

### nodemailer — 161 files

**KEEP**. Purpose: npm package nodemailer (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/nodemailer/CHANGELOG.md
backend/node_modules/nodemailer/LICENSE
backend/node_modules/nodemailer/README.md
backend/node_modules/nodemailer/SECURITY.md
backend/node_modules/nodemailer/SECURITY.txt
backend/node_modules/nodemailer/dist/cjs/addressparser/index.d.ts
backend/node_modules/nodemailer/dist/cjs/addressparser/index.js
backend/node_modules/nodemailer/dist/cjs/base64/index.d.ts
backend/node_modules/nodemailer/dist/cjs/base64/index.js
backend/node_modules/nodemailer/dist/cjs/dkim/index.d.ts
backend/node_modules/nodemailer/dist/cjs/dkim/index.js
backend/node_modules/nodemailer/dist/cjs/dkim/message-parser.d.ts
backend/node_modules/nodemailer/dist/cjs/dkim/message-parser.js
backend/node_modules/nodemailer/dist/cjs/dkim/relaxed-body.d.ts
backend/node_modules/nodemailer/dist/cjs/dkim/relaxed-body.js
backend/node_modules/nodemailer/dist/cjs/dkim/sign.d.ts
backend/node_modules/nodemailer/dist/cjs/dkim/sign.js
backend/node_modules/nodemailer/dist/cjs/errors.d.ts
backend/node_modules/nodemailer/dist/cjs/errors.js
backend/node_modules/nodemailer/dist/cjs/fetch/cookies.d.ts
backend/node_modules/nodemailer/dist/cjs/fetch/cookies.js
backend/node_modules/nodemailer/dist/cjs/fetch/index.d.ts
backend/node_modules/nodemailer/dist/cjs/fetch/index.js
backend/node_modules/nodemailer/dist/cjs/json-transport/index.d.ts
backend/node_modules/nodemailer/dist/cjs/json-transport/index.js
backend/node_modules/nodemailer/dist/cjs/mail-composer/index.d.ts
backend/node_modules/nodemailer/dist/cjs/mail-composer/index.js
backend/node_modules/nodemailer/dist/cjs/mailer/index.d.ts
backend/node_modules/nodemailer/dist/cjs/mailer/index.js
backend/node_modules/nodemailer/dist/cjs/mailer/mail-message.d.ts
backend/node_modules/nodemailer/dist/cjs/mailer/mail-message.js
backend/node_modules/nodemailer/dist/cjs/mime-funcs/index.d.ts
backend/node_modules/nodemailer/dist/cjs/mime-funcs/index.js
backend/node_modules/nodemailer/dist/cjs/mime-funcs/mime-types.d.ts
backend/node_modules/nodemailer/dist/cjs/mime-funcs/mime-types.js
backend/node_modules/nodemailer/dist/cjs/mime-node/index.d.ts
backend/node_modules/nodemailer/dist/cjs/mime-node/index.js
backend/node_modules/nodemailer/dist/cjs/mime-node/last-newline.d.ts
backend/node_modules/nodemailer/dist/cjs/mime-node/last-newline.js
backend/node_modules/nodemailer/dist/cjs/mime-node/le-unix.d.ts
backend/node_modules/nodemailer/dist/cjs/mime-node/le-unix.js
backend/node_modules/nodemailer/dist/cjs/mime-node/le-windows.d.ts
backend/node_modules/nodemailer/dist/cjs/mime-node/le-windows.js
backend/node_modules/nodemailer/dist/cjs/nodemailer.d.ts
backend/node_modules/nodemailer/dist/cjs/nodemailer.js
backend/node_modules/nodemailer/dist/cjs/package-info.d.ts
backend/node_modules/nodemailer/dist/cjs/package-info.js
backend/node_modules/nodemailer/dist/cjs/package.json
backend/node_modules/nodemailer/dist/cjs/punycode/index.d.ts
backend/node_modules/nodemailer/dist/cjs/punycode/index.js
backend/node_modules/nodemailer/dist/cjs/qp/index.d.ts
backend/node_modules/nodemailer/dist/cjs/qp/index.js
backend/node_modules/nodemailer/dist/cjs/sendmail-transport/index.d.ts
backend/node_modules/nodemailer/dist/cjs/sendmail-transport/index.js
backend/node_modules/nodemailer/dist/cjs/ses-transport/index.d.ts
backend/node_modules/nodemailer/dist/cjs/ses-transport/index.js
backend/node_modules/nodemailer/dist/cjs/shared/index.d.ts
backend/node_modules/nodemailer/dist/cjs/shared/index.js
backend/node_modules/nodemailer/dist/cjs/shared/objects.d.ts
backend/node_modules/nodemailer/dist/cjs/shared/objects.js
backend/node_modules/nodemailer/dist/cjs/shared/url.d.ts
backend/node_modules/nodemailer/dist/cjs/shared/url.js
backend/node_modules/nodemailer/dist/cjs/smtp-connection/data-stream.d.ts
backend/node_modules/nodemailer/dist/cjs/smtp-connection/data-stream.js
backend/node_modules/nodemailer/dist/cjs/smtp-connection/http-proxy-client.d.ts
backend/node_modules/nodemailer/dist/cjs/smtp-connection/http-proxy-client.js
backend/node_modules/nodemailer/dist/cjs/smtp-connection/index.d.ts
backend/node_modules/nodemailer/dist/cjs/smtp-connection/index.js
backend/node_modules/nodemailer/dist/cjs/smtp-pool/index.d.ts
backend/node_modules/nodemailer/dist/cjs/smtp-pool/index.js
backend/node_modules/nodemailer/dist/cjs/smtp-pool/pool-resource.d.ts
backend/node_modules/nodemailer/dist/cjs/smtp-pool/pool-resource.js
backend/node_modules/nodemailer/dist/cjs/smtp-transport/index.d.ts
backend/node_modules/nodemailer/dist/cjs/smtp-transport/index.js
backend/node_modules/nodemailer/dist/cjs/stream-transport/index.d.ts
backend/node_modules/nodemailer/dist/cjs/stream-transport/index.js
backend/node_modules/nodemailer/dist/cjs/well-known/index.d.ts
backend/node_modules/nodemailer/dist/cjs/well-known/index.js
backend/node_modules/nodemailer/dist/cjs/well-known/services.d.ts
backend/node_modules/nodemailer/dist/cjs/well-known/services.js
backend/node_modules/nodemailer/dist/cjs/xoauth2/index.d.ts
backend/node_modules/nodemailer/dist/cjs/xoauth2/index.js
backend/node_modules/nodemailer/dist/esm/addressparser/index.d.ts
backend/node_modules/nodemailer/dist/esm/addressparser/index.js
backend/node_modules/nodemailer/dist/esm/base64/index.d.ts
backend/node_modules/nodemailer/dist/esm/base64/index.js
backend/node_modules/nodemailer/dist/esm/dkim/index.d.ts
backend/node_modules/nodemailer/dist/esm/dkim/index.js
backend/node_modules/nodemailer/dist/esm/dkim/message-parser.d.ts
backend/node_modules/nodemailer/dist/esm/dkim/message-parser.js
backend/node_modules/nodemailer/dist/esm/dkim/relaxed-body.d.ts
backend/node_modules/nodemailer/dist/esm/dkim/relaxed-body.js
backend/node_modules/nodemailer/dist/esm/dkim/sign.d.ts
backend/node_modules/nodemailer/dist/esm/dkim/sign.js
backend/node_modules/nodemailer/dist/esm/errors.d.ts
backend/node_modules/nodemailer/dist/esm/errors.js
backend/node_modules/nodemailer/dist/esm/fetch/cookies.d.ts
backend/node_modules/nodemailer/dist/esm/fetch/cookies.js
backend/node_modules/nodemailer/dist/esm/fetch/index.d.ts
backend/node_modules/nodemailer/dist/esm/fetch/index.js
backend/node_modules/nodemailer/dist/esm/json-transport/index.d.ts
backend/node_modules/nodemailer/dist/esm/json-transport/index.js
backend/node_modules/nodemailer/dist/esm/mail-composer/index.d.ts
backend/node_modules/nodemailer/dist/esm/mail-composer/index.js
backend/node_modules/nodemailer/dist/esm/mailer/index.d.ts
backend/node_modules/nodemailer/dist/esm/mailer/index.js
backend/node_modules/nodemailer/dist/esm/mailer/mail-message.d.ts
backend/node_modules/nodemailer/dist/esm/mailer/mail-message.js
backend/node_modules/nodemailer/dist/esm/mime-funcs/index.d.ts
backend/node_modules/nodemailer/dist/esm/mime-funcs/index.js
backend/node_modules/nodemailer/dist/esm/mime-funcs/mime-types.d.ts
backend/node_modules/nodemailer/dist/esm/mime-funcs/mime-types.js
backend/node_modules/nodemailer/dist/esm/mime-node/index.d.ts
backend/node_modules/nodemailer/dist/esm/mime-node/index.js
backend/node_modules/nodemailer/dist/esm/mime-node/last-newline.d.ts
backend/node_modules/nodemailer/dist/esm/mime-node/last-newline.js
backend/node_modules/nodemailer/dist/esm/mime-node/le-unix.d.ts
backend/node_modules/nodemailer/dist/esm/mime-node/le-unix.js
backend/node_modules/nodemailer/dist/esm/mime-node/le-windows.d.ts
backend/node_modules/nodemailer/dist/esm/mime-node/le-windows.js
backend/node_modules/nodemailer/dist/esm/nodemailer.d.ts
backend/node_modules/nodemailer/dist/esm/nodemailer.js
backend/node_modules/nodemailer/dist/esm/package-info.d.ts
backend/node_modules/nodemailer/dist/esm/package-info.js
backend/node_modules/nodemailer/dist/esm/package.json
backend/node_modules/nodemailer/dist/esm/punycode/index.d.ts
backend/node_modules/nodemailer/dist/esm/punycode/index.js
backend/node_modules/nodemailer/dist/esm/qp/index.d.ts
backend/node_modules/nodemailer/dist/esm/qp/index.js
backend/node_modules/nodemailer/dist/esm/sendmail-transport/index.d.ts
backend/node_modules/nodemailer/dist/esm/sendmail-transport/index.js
backend/node_modules/nodemailer/dist/esm/ses-transport/index.d.ts
backend/node_modules/nodemailer/dist/esm/ses-transport/index.js
backend/node_modules/nodemailer/dist/esm/shared/index.d.ts
backend/node_modules/nodemailer/dist/esm/shared/index.js
backend/node_modules/nodemailer/dist/esm/shared/objects.d.ts
backend/node_modules/nodemailer/dist/esm/shared/objects.js
backend/node_modules/nodemailer/dist/esm/shared/url.d.ts
backend/node_modules/nodemailer/dist/esm/shared/url.js
backend/node_modules/nodemailer/dist/esm/smtp-connection/data-stream.d.ts
backend/node_modules/nodemailer/dist/esm/smtp-connection/data-stream.js
backend/node_modules/nodemailer/dist/esm/smtp-connection/http-proxy-client.d.ts
backend/node_modules/nodemailer/dist/esm/smtp-connection/http-proxy-client.js
backend/node_modules/nodemailer/dist/esm/smtp-connection/index.d.ts
backend/node_modules/nodemailer/dist/esm/smtp-connection/index.js
backend/node_modules/nodemailer/dist/esm/smtp-pool/index.d.ts
backend/node_modules/nodemailer/dist/esm/smtp-pool/index.js
backend/node_modules/nodemailer/dist/esm/smtp-pool/pool-resource.d.ts
backend/node_modules/nodemailer/dist/esm/smtp-pool/pool-resource.js
backend/node_modules/nodemailer/dist/esm/smtp-transport/index.d.ts
backend/node_modules/nodemailer/dist/esm/smtp-transport/index.js
backend/node_modules/nodemailer/dist/esm/stream-transport/index.d.ts
backend/node_modules/nodemailer/dist/esm/stream-transport/index.js
backend/node_modules/nodemailer/dist/esm/well-known/index.d.ts
backend/node_modules/nodemailer/dist/esm/well-known/index.js
backend/node_modules/nodemailer/dist/esm/well-known/services.d.ts
backend/node_modules/nodemailer/dist/esm/well-known/services.js
backend/node_modules/nodemailer/dist/esm/xoauth2/index.d.ts
backend/node_modules/nodemailer/dist/esm/xoauth2/index.js
backend/node_modules/nodemailer/dist/well-known/services.json
backend/node_modules/nodemailer/package.json
```

### nodemon — 42 files

**KEEP**. Purpose: npm package nodemon (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/nodemon/.prettierrc.json
backend/node_modules/nodemon/LICENSE
backend/node_modules/nodemon/README.md
backend/node_modules/nodemon/bin/nodemon.js
backend/node_modules/nodemon/bin/windows-kill.exe
backend/node_modules/nodemon/doc/cli/authors.txt
backend/node_modules/nodemon/doc/cli/config.txt
backend/node_modules/nodemon/doc/cli/help.txt
backend/node_modules/nodemon/doc/cli/logo.txt
backend/node_modules/nodemon/doc/cli/options.txt
backend/node_modules/nodemon/doc/cli/topics.txt
backend/node_modules/nodemon/doc/cli/usage.txt
backend/node_modules/nodemon/doc/cli/whoami.txt
backend/node_modules/nodemon/index.d.ts
backend/node_modules/nodemon/jsconfig.json
backend/node_modules/nodemon/lib/cli/index.js
backend/node_modules/nodemon/lib/cli/parse.js
backend/node_modules/nodemon/lib/config/command.js
backend/node_modules/nodemon/lib/config/defaults.js
backend/node_modules/nodemon/lib/config/exec.js
backend/node_modules/nodemon/lib/config/index.js
backend/node_modules/nodemon/lib/config/load.js
backend/node_modules/nodemon/lib/help/index.js
backend/node_modules/nodemon/lib/index.js
backend/node_modules/nodemon/lib/monitor/index.js
backend/node_modules/nodemon/lib/monitor/match.js
backend/node_modules/nodemon/lib/monitor/run.js
backend/node_modules/nodemon/lib/monitor/signals.js
backend/node_modules/nodemon/lib/monitor/watch.js
backend/node_modules/nodemon/lib/nodemon.js
backend/node_modules/nodemon/lib/rules/add.js
backend/node_modules/nodemon/lib/rules/index.js
backend/node_modules/nodemon/lib/rules/parse.js
backend/node_modules/nodemon/lib/spawn.js
backend/node_modules/nodemon/lib/utils/bus.js
backend/node_modules/nodemon/lib/utils/clone.js
backend/node_modules/nodemon/lib/utils/colour.js
backend/node_modules/nodemon/lib/utils/index.js
backend/node_modules/nodemon/lib/utils/log.js
backend/node_modules/nodemon/lib/utils/merge.js
backend/node_modules/nodemon/lib/version.js
backend/node_modules/nodemon/package.json
```

### normalize-path — 4 files

**KEEP**. Purpose: npm package normalize-path (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/normalize-path/LICENSE
backend/node_modules/normalize-path/README.md
backend/node_modules/normalize-path/index.js
backend/node_modules/normalize-path/package.json
```

### object-assign — 4 files

**KEEP**. Purpose: npm package object-assign (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/object-assign/index.js
backend/node_modules/object-assign/license
backend/node_modules/object-assign/package.json
backend/node_modules/object-assign/readme.md
```

### object-inspect — 34 files

**KEEP**. Purpose: npm package object-inspect (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/object-inspect/.eslintrc
backend/node_modules/object-inspect/.github/FUNDING.yml
backend/node_modules/object-inspect/.nycrc
backend/node_modules/object-inspect/CHANGELOG.md
backend/node_modules/object-inspect/LICENSE
backend/node_modules/object-inspect/example/all.js
backend/node_modules/object-inspect/example/circular.js
backend/node_modules/object-inspect/example/fn.js
backend/node_modules/object-inspect/example/inspect.js
backend/node_modules/object-inspect/index.js
backend/node_modules/object-inspect/package-support.json
backend/node_modules/object-inspect/package.json
backend/node_modules/object-inspect/readme.markdown
backend/node_modules/object-inspect/test-core-js.js
backend/node_modules/object-inspect/test/bigint.js
backend/node_modules/object-inspect/test/browser/dom.js
backend/node_modules/object-inspect/test/circular.js
backend/node_modules/object-inspect/test/deep.js
backend/node_modules/object-inspect/test/element.js
backend/node_modules/object-inspect/test/err.js
backend/node_modules/object-inspect/test/fakes.js
backend/node_modules/object-inspect/test/fn.js
backend/node_modules/object-inspect/test/global.js
backend/node_modules/object-inspect/test/has.js
backend/node_modules/object-inspect/test/holes.js
backend/node_modules/object-inspect/test/indent-option.js
backend/node_modules/object-inspect/test/inspect.js
backend/node_modules/object-inspect/test/lowbyte.js
backend/node_modules/object-inspect/test/number.js
backend/node_modules/object-inspect/test/quoteStyle.js
backend/node_modules/object-inspect/test/toStringTag.js
backend/node_modules/object-inspect/test/undef.js
backend/node_modules/object-inspect/test/values.js
backend/node_modules/object-inspect/util.inspect.js
```

### on-finished — 5 files

**KEEP**. Purpose: npm package on-finished (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/on-finished/HISTORY.md
backend/node_modules/on-finished/LICENSE
backend/node_modules/on-finished/README.md
backend/node_modules/on-finished/index.js
backend/node_modules/on-finished/package.json
```

### once — 4 files

**KEEP**. Purpose: npm package once (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/once/LICENSE
backend/node_modules/once/README.md
backend/node_modules/once/once.js
backend/node_modules/once/package.json
```

### parseurl — 5 files

**KEEP**. Purpose: npm package parseurl (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/parseurl/HISTORY.md
backend/node_modules/parseurl/LICENSE
backend/node_modules/parseurl/README.md
backend/node_modules/parseurl/index.js
backend/node_modules/parseurl/package.json
```

### path-to-regexp — 6 files

**KEEP**. Purpose: npm package path-to-regexp (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/path-to-regexp/LICENSE
backend/node_modules/path-to-regexp/Readme.md
backend/node_modules/path-to-regexp/dist/index.d.ts
backend/node_modules/path-to-regexp/dist/index.js
backend/node_modules/path-to-regexp/dist/index.js.map
backend/node_modules/path-to-regexp/package.json
```

### pdf-parse — 110 files

**KEEP**. Purpose: npm package pdf-parse (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pdf-parse/LICENSE
backend/node_modules/pdf-parse/README.md
backend/node_modules/pdf-parse/bin/cli.mjs
backend/node_modules/pdf-parse/bin/cli.test.mjs
backend/node_modules/pdf-parse/bin/minimist.mjs
backend/node_modules/pdf-parse/dist/node/cjs/index.cjs
backend/node_modules/pdf-parse/dist/node/cjs/index.cjs.map
backend/node_modules/pdf-parse/dist/node/cjs/index.d.cts
backend/node_modules/pdf-parse/dist/node/esm/getHeader.d.ts
backend/node_modules/pdf-parse/dist/node/esm/getHeader.d.ts.map
backend/node_modules/pdf-parse/dist/node/esm/getHeader.js
backend/node_modules/pdf-parse/dist/node/esm/getHeader.js.map
backend/node_modules/pdf-parse/dist/node/esm/index.d.ts
backend/node_modules/pdf-parse/dist/node/esm/index.d.ts.map
backend/node_modules/pdf-parse/dist/node/esm/index.js
backend/node_modules/pdf-parse/dist/node/esm/index.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/cjs/index.cjs
backend/node_modules/pdf-parse/dist/pdf-parse/cjs/index.cjs.map
backend/node_modules/pdf-parse/dist/pdf-parse/cjs/index.d.cts
backend/node_modules/pdf-parse/dist/pdf-parse/cjs/pdf.worker.mjs
backend/node_modules/pdf-parse/dist/pdf-parse/esm/Exception.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/Exception.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/Exception.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/Exception.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ImageResult.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ImageResult.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ImageResult.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ImageResult.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/InfoResult.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/InfoResult.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/InfoResult.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/InfoResult.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/LoadParameters.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/LoadParameters.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/LoadParameters.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/LoadParameters.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PDFParse.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PDFParse.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PDFParse.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PDFParse.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ParseParameters.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ParseParameters.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ParseParameters.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ParseParameters.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PathGeometry.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PathGeometry.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PathGeometry.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/PathGeometry.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ScreenshotResult.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ScreenshotResult.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ScreenshotResult.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/ScreenshotResult.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TableResult.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TableResult.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TableResult.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TableResult.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TextResult.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TextResult.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TextResult.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/TextResult.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Line.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Line.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Line.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Line.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/LineStore.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/LineStore.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/LineStore.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/LineStore.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Point.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Point.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Point.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Point.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Rectangle.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Rectangle.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Rectangle.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Rectangle.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Shape.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Shape.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Shape.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Shape.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Table.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Table.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Table.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/Table.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/TableData.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/TableData.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/TableData.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/TableData.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/index.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/index.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/index.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/geometry/index.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/index.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/esm/index.d.ts.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/index.js
backend/node_modules/pdf-parse/dist/pdf-parse/esm/index.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/esm/pdf.worker.mjs
backend/node_modules/pdf-parse/dist/pdf-parse/web/pdf-parse.es.d.ts
backend/node_modules/pdf-parse/dist/pdf-parse/web/pdf-parse.es.js
backend/node_modules/pdf-parse/dist/pdf-parse/web/pdf-parse.es.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/web/pdf-parse.umd.js
backend/node_modules/pdf-parse/dist/pdf-parse/web/pdf-parse.umd.js.map
backend/node_modules/pdf-parse/dist/pdf-parse/web/pdf.worker.mjs
backend/node_modules/pdf-parse/dist/pdf-parse/web/pdf.worker.mjs.map
backend/node_modules/pdf-parse/dist/worker/cjs/index.cjs
backend/node_modules/pdf-parse/dist/worker/cjs/index.d.cts
backend/node_modules/pdf-parse/dist/worker/esm/index.d.ts
backend/node_modules/pdf-parse/dist/worker/esm/index.js
backend/node_modules/pdf-parse/dist/worker/pdf.worker.mjs
backend/node_modules/pdf-parse/package.json
```

### pdfjs-dist — 387 files

**KEEP**. Purpose: npm package pdfjs-dist (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pdfjs-dist/CODE_OF_CONDUCT.md
backend/node_modules/pdfjs-dist/LICENSE
backend/node_modules/pdfjs-dist/README.md
backend/node_modules/pdfjs-dist/build/pdf.min.mjs
backend/node_modules/pdfjs-dist/build/pdf.mjs
backend/node_modules/pdfjs-dist/build/pdf.mjs.map
backend/node_modules/pdfjs-dist/build/pdf.sandbox.min.mjs
backend/node_modules/pdfjs-dist/build/pdf.sandbox.mjs
backend/node_modules/pdfjs-dist/build/pdf.sandbox.mjs.map
backend/node_modules/pdfjs-dist/build/pdf.worker.min.mjs
backend/node_modules/pdfjs-dist/build/pdf.worker.mjs
backend/node_modules/pdfjs-dist/build/pdf.worker.mjs.map
backend/node_modules/pdfjs-dist/cmaps/78-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/78-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/78-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/78-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/78-RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/78-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/78ms-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/78ms-RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/83pv-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/90ms-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/90ms-RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/90msp-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/90msp-RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/90pv-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/90pv-RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Add-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/Add-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/Add-RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Add-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-0.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-1.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-2.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-3.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-4.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-5.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-6.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-CNS1-UCS2.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-GB1-0.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-GB1-1.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-GB1-2.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-GB1-3.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-GB1-4.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-GB1-5.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-GB1-UCS2.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-0.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-1.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-2.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-3.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-4.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-5.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-6.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Japan1-UCS2.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Korea1-0.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Korea1-1.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Korea1-2.bcmap
backend/node_modules/pdfjs-dist/cmaps/Adobe-Korea1-UCS2.bcmap
backend/node_modules/pdfjs-dist/cmaps/B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/B5pc-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/B5pc-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/CNS-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/CNS-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/CNS1-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/CNS1-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/CNS2-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/CNS2-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/ETHK-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/ETHK-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/ETen-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/ETen-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/ETenms-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/ETenms-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Ext-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/Ext-RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/Ext-RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Ext-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GB-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GB-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GB-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GB-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBK-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBK-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBK2K-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBK2K-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBKp-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBKp-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBT-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBT-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBT-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBT-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBTpc-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBTpc-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBpc-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/GBpc-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/H.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKdla-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKdla-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKdlb-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKdlb-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKgccs-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKgccs-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKm314-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKm314-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKm471-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKm471-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKscs-B5-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/HKscs-B5-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Hankaku.bcmap
backend/node_modules/pdfjs-dist/cmaps/Hiragana.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSC-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSC-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSC-Johab-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSC-Johab-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSCms-UHC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSCms-UHC-HW-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSCms-UHC-HW-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSCms-UHC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSCpc-EUC-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/KSCpc-EUC-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Katakana.bcmap
backend/node_modules/pdfjs-dist/cmaps/LICENSE
backend/node_modules/pdfjs-dist/cmaps/NWP-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/NWP-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/RKSJ-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/RKSJ-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/Roman.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UCS2-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UCS2-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UTF16-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UTF16-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UTF32-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UTF32-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UTF8-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniCNS-UTF8-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UCS2-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UCS2-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UTF16-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UTF16-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UTF32-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UTF32-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UTF8-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniGB-UTF8-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UCS2-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UCS2-HW-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UCS2-HW-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UCS2-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UTF16-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UTF16-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UTF32-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UTF32-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UTF8-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS-UTF8-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS2004-UTF16-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS2004-UTF16-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS2004-UTF32-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS2004-UTF32-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS2004-UTF8-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJIS2004-UTF8-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJISPro-UCS2-HW-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJISPro-UCS2-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJISPro-UTF8-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJISX0213-UTF32-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJISX0213-UTF32-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJISX02132004-UTF32-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniJISX02132004-UTF32-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UCS2-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UCS2-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UTF16-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UTF16-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UTF32-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UTF32-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UTF8-H.bcmap
backend/node_modules/pdfjs-dist/cmaps/UniKS-UTF8-V.bcmap
backend/node_modules/pdfjs-dist/cmaps/V.bcmap
backend/node_modules/pdfjs-dist/cmaps/WP-Symbol.bcmap
backend/node_modules/pdfjs-dist/iccs/CGATS001Compat-v2-micro.icc
backend/node_modules/pdfjs-dist/iccs/LICENSE
backend/node_modules/pdfjs-dist/image_decoders/pdf.image_decoders.min.mjs
backend/node_modules/pdfjs-dist/image_decoders/pdf.image_decoders.mjs
backend/node_modules/pdfjs-dist/image_decoders/pdf.image_decoders.mjs.map
backend/node_modules/pdfjs-dist/legacy/build/pdf.d.mts
backend/node_modules/pdfjs-dist/legacy/build/pdf.min.mjs
backend/node_modules/pdfjs-dist/legacy/build/pdf.mjs
backend/node_modules/pdfjs-dist/legacy/build/pdf.mjs.map
backend/node_modules/pdfjs-dist/legacy/build/pdf.sandbox.min.mjs
backend/node_modules/pdfjs-dist/legacy/build/pdf.sandbox.mjs
backend/node_modules/pdfjs-dist/legacy/build/pdf.sandbox.mjs.map
backend/node_modules/pdfjs-dist/legacy/build/pdf.worker.min.mjs
backend/node_modules/pdfjs-dist/legacy/build/pdf.worker.mjs
backend/node_modules/pdfjs-dist/legacy/build/pdf.worker.mjs.map
backend/node_modules/pdfjs-dist/legacy/image_decoders/pdf.image_decoders.min.mjs
backend/node_modules/pdfjs-dist/legacy/image_decoders/pdf.image_decoders.mjs
backend/node_modules/pdfjs-dist/legacy/image_decoders/pdf.image_decoders.mjs.map
backend/node_modules/pdfjs-dist/legacy/web/images/altText_add.svg
backend/node_modules/pdfjs-dist/legacy/web/images/altText_disclaimer.svg
backend/node_modules/pdfjs-dist/legacy/web/images/altText_done.svg
backend/node_modules/pdfjs-dist/legacy/web/images/altText_spinner.svg
backend/node_modules/pdfjs-dist/legacy/web/images/altText_warning.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-check.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-comment.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-help.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-insert.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-key.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-newparagraph.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-noicon.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-note.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-paperclip.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-paragraph.svg
backend/node_modules/pdfjs-dist/legacy/web/images/annotation-pushpin.svg
backend/node_modules/pdfjs-dist/legacy/web/images/comment-actionsButton.svg
backend/node_modules/pdfjs-dist/legacy/web/images/comment-closeButton.svg
backend/node_modules/pdfjs-dist/legacy/web/images/comment-editButton.svg
backend/node_modules/pdfjs-dist/legacy/web/images/comment-popup-editButton.svg
backend/node_modules/pdfjs-dist/legacy/web/images/cursor-editorFreeHighlight.svg
backend/node_modules/pdfjs-dist/legacy/web/images/cursor-editorFreeText.svg
backend/node_modules/pdfjs-dist/legacy/web/images/cursor-editorInk.svg
backend/node_modules/pdfjs-dist/legacy/web/images/cursor-editorTextHighlight.svg
backend/node_modules/pdfjs-dist/legacy/web/images/editor-toolbar-delete.svg
backend/node_modules/pdfjs-dist/legacy/web/images/editor-toolbar-edit.svg
backend/node_modules/pdfjs-dist/legacy/web/images/loading-icon.gif
backend/node_modules/pdfjs-dist/legacy/web/images/messageBar_closingButton.svg
backend/node_modules/pdfjs-dist/legacy/web/images/messageBar_info.svg
backend/node_modules/pdfjs-dist/legacy/web/images/messageBar_warning.svg
backend/node_modules/pdfjs-dist/legacy/web/images/toolbarButton-editorHighlight.svg
backend/node_modules/pdfjs-dist/legacy/web/images/toolbarButton-menuArrow.svg
backend/node_modules/pdfjs-dist/legacy/web/pdf_viewer.css
backend/node_modules/pdfjs-dist/legacy/web/pdf_viewer.d.mts
backend/node_modules/pdfjs-dist/legacy/web/pdf_viewer.mjs
backend/node_modules/pdfjs-dist/legacy/web/pdf_viewer.mjs.map
backend/node_modules/pdfjs-dist/package.json
backend/node_modules/pdfjs-dist/standard_fonts/FoxitDingbats.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitFixed.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitFixedBold.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitFixedBoldItalic.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitFixedItalic.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitSerif.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitSerifBold.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitSerifBoldItalic.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitSerifItalic.pfb
backend/node_modules/pdfjs-dist/standard_fonts/FoxitSymbol.pfb
backend/node_modules/pdfjs-dist/standard_fonts/LICENSE_FOXIT
backend/node_modules/pdfjs-dist/standard_fonts/LICENSE_LIBERATION
backend/node_modules/pdfjs-dist/standard_fonts/LiberationSans-Bold.ttf
backend/node_modules/pdfjs-dist/standard_fonts/LiberationSans-BoldItalic.ttf
backend/node_modules/pdfjs-dist/standard_fonts/LiberationSans-Italic.ttf
backend/node_modules/pdfjs-dist/standard_fonts/LiberationSans-Regular.ttf
backend/node_modules/pdfjs-dist/types/src/display/annotation_layer.d.ts
backend/node_modules/pdfjs-dist/types/src/display/annotation_storage.d.ts
backend/node_modules/pdfjs-dist/types/src/display/api.d.ts
backend/node_modules/pdfjs-dist/types/src/display/api_utils.d.ts
backend/node_modules/pdfjs-dist/types/src/display/canvas.d.ts
backend/node_modules/pdfjs-dist/types/src/display/canvas_dependency_tracker.d.ts
backend/node_modules/pdfjs-dist/types/src/display/canvas_factory.d.ts
backend/node_modules/pdfjs-dist/types/src/display/cmap_reader_factory.d.ts
backend/node_modules/pdfjs-dist/types/src/display/content_disposition.d.ts
backend/node_modules/pdfjs-dist/types/src/display/display_utils.d.ts
backend/node_modules/pdfjs-dist/types/src/display/draw_layer.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/alt_text.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/annotation_editor_layer.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/color_picker.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/comment.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/draw.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/drawers/contour.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/drawers/freedraw.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/drawers/highlight.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/drawers/inkdraw.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/drawers/outline.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/drawers/signaturedraw.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/editor.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/freetext.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/highlight.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/ink.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/signature.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/stamp.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/toolbar.d.ts
backend/node_modules/pdfjs-dist/types/src/display/editor/tools.d.ts
backend/node_modules/pdfjs-dist/types/src/display/fetch_stream.d.ts
backend/node_modules/pdfjs-dist/types/src/display/filter_factory.d.ts
backend/node_modules/pdfjs-dist/types/src/display/font_loader.d.ts
backend/node_modules/pdfjs-dist/types/src/display/metadata.d.ts
backend/node_modules/pdfjs-dist/types/src/display/network.d.ts
backend/node_modules/pdfjs-dist/types/src/display/network_utils.d.ts
backend/node_modules/pdfjs-dist/types/src/display/node_stream.d.ts
backend/node_modules/pdfjs-dist/types/src/display/node_utils.d.ts
backend/node_modules/pdfjs-dist/types/src/display/optional_content_config.d.ts
backend/node_modules/pdfjs-dist/types/src/display/pattern_helper.d.ts
backend/node_modules/pdfjs-dist/types/src/display/pdf_objects.d.ts
backend/node_modules/pdfjs-dist/types/src/display/standard_fontdata_factory.d.ts
backend/node_modules/pdfjs-dist/types/src/display/svg_factory.d.ts
backend/node_modules/pdfjs-dist/types/src/display/text_layer.d.ts
backend/node_modules/pdfjs-dist/types/src/display/touch_manager.d.ts
backend/node_modules/pdfjs-dist/types/src/display/transport_stream.d.ts
backend/node_modules/pdfjs-dist/types/src/display/wasm_factory.d.ts
backend/node_modules/pdfjs-dist/types/src/display/worker_options.d.ts
backend/node_modules/pdfjs-dist/types/src/display/xfa_layer.d.ts
backend/node_modules/pdfjs-dist/types/src/display/xfa_text.d.ts
backend/node_modules/pdfjs-dist/types/src/interfaces.d.ts
backend/node_modules/pdfjs-dist/types/src/pdf.d.ts
backend/node_modules/pdfjs-dist/types/src/shared/image_utils.d.ts
backend/node_modules/pdfjs-dist/types/src/shared/message_handler.d.ts
backend/node_modules/pdfjs-dist/types/src/shared/murmurhash3.d.ts
backend/node_modules/pdfjs-dist/types/src/shared/obj-bin-transform.d.ts
backend/node_modules/pdfjs-dist/types/src/shared/scripting_utils.d.ts
backend/node_modules/pdfjs-dist/types/src/shared/util.d.ts
backend/node_modules/pdfjs-dist/types/web/annotation_editor_layer_builder.d.ts
backend/node_modules/pdfjs-dist/types/web/annotation_layer_builder.d.ts
backend/node_modules/pdfjs-dist/types/web/app_options.d.ts
backend/node_modules/pdfjs-dist/types/web/autolinker.d.ts
backend/node_modules/pdfjs-dist/types/web/base_pdf_page_view.d.ts
backend/node_modules/pdfjs-dist/types/web/comment_manager.d.ts
backend/node_modules/pdfjs-dist/types/web/download_manager.d.ts
backend/node_modules/pdfjs-dist/types/web/draw_layer_builder.d.ts
backend/node_modules/pdfjs-dist/types/web/event_utils.d.ts
backend/node_modules/pdfjs-dist/types/web/generic_scripting.d.ts
backend/node_modules/pdfjs-dist/types/web/genericl10n.d.ts
backend/node_modules/pdfjs-dist/types/web/interfaces.d.ts
backend/node_modules/pdfjs-dist/types/web/l10n.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_find_controller.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_find_utils.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_history.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_link_service.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_page_detail_view.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_page_view.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_rendering_queue.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_scripting_manager.component.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_scripting_manager.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_single_page_viewer.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_thumbnail_view.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_thumbnail_viewer.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_viewer.component.d.ts
backend/node_modules/pdfjs-dist/types/web/pdf_viewer.d.ts
backend/node_modules/pdfjs-dist/types/web/struct_tree_layer_builder.d.ts
backend/node_modules/pdfjs-dist/types/web/text_accessibility.d.ts
backend/node_modules/pdfjs-dist/types/web/text_highlighter.d.ts
backend/node_modules/pdfjs-dist/types/web/text_layer_builder.d.ts
backend/node_modules/pdfjs-dist/types/web/ui_utils.d.ts
backend/node_modules/pdfjs-dist/types/web/xfa_layer_builder.d.ts
backend/node_modules/pdfjs-dist/wasm/LICENSE_OPENJPEG
backend/node_modules/pdfjs-dist/wasm/LICENSE_PDFJS_OPENJPEG
backend/node_modules/pdfjs-dist/wasm/LICENSE_PDFJS_QCMS
backend/node_modules/pdfjs-dist/wasm/LICENSE_QCMS
backend/node_modules/pdfjs-dist/wasm/openjpeg.wasm
backend/node_modules/pdfjs-dist/wasm/openjpeg_nowasm_fallback.js
backend/node_modules/pdfjs-dist/wasm/qcms_bg.wasm
backend/node_modules/pdfjs-dist/web/images/altText_add.svg
backend/node_modules/pdfjs-dist/web/images/altText_disclaimer.svg
backend/node_modules/pdfjs-dist/web/images/altText_done.svg
backend/node_modules/pdfjs-dist/web/images/altText_spinner.svg
backend/node_modules/pdfjs-dist/web/images/altText_warning.svg
backend/node_modules/pdfjs-dist/web/images/annotation-check.svg
backend/node_modules/pdfjs-dist/web/images/annotation-comment.svg
backend/node_modules/pdfjs-dist/web/images/annotation-help.svg
backend/node_modules/pdfjs-dist/web/images/annotation-insert.svg
backend/node_modules/pdfjs-dist/web/images/annotation-key.svg
backend/node_modules/pdfjs-dist/web/images/annotation-newparagraph.svg
backend/node_modules/pdfjs-dist/web/images/annotation-noicon.svg
backend/node_modules/pdfjs-dist/web/images/annotation-note.svg
backend/node_modules/pdfjs-dist/web/images/annotation-paperclip.svg
backend/node_modules/pdfjs-dist/web/images/annotation-paragraph.svg
backend/node_modules/pdfjs-dist/web/images/annotation-pushpin.svg
backend/node_modules/pdfjs-dist/web/images/comment-actionsButton.svg
backend/node_modules/pdfjs-dist/web/images/comment-closeButton.svg
backend/node_modules/pdfjs-dist/web/images/comment-editButton.svg
backend/node_modules/pdfjs-dist/web/images/comment-popup-editButton.svg
backend/node_modules/pdfjs-dist/web/images/cursor-editorFreeHighlight.svg
backend/node_modules/pdfjs-dist/web/images/cursor-editorFreeText.svg
backend/node_modules/pdfjs-dist/web/images/cursor-editorInk.svg
backend/node_modules/pdfjs-dist/web/images/cursor-editorTextHighlight.svg
backend/node_modules/pdfjs-dist/web/images/editor-toolbar-delete.svg
backend/node_modules/pdfjs-dist/web/images/editor-toolbar-edit.svg
backend/node_modules/pdfjs-dist/web/images/loading-icon.gif
backend/node_modules/pdfjs-dist/web/images/messageBar_closingButton.svg
backend/node_modules/pdfjs-dist/web/images/messageBar_info.svg
backend/node_modules/pdfjs-dist/web/images/messageBar_warning.svg
backend/node_modules/pdfjs-dist/web/images/toolbarButton-editorHighlight.svg
backend/node_modules/pdfjs-dist/web/images/toolbarButton-menuArrow.svg
backend/node_modules/pdfjs-dist/web/pdf_viewer.css
backend/node_modules/pdfjs-dist/web/pdf_viewer.d.mts
backend/node_modules/pdfjs-dist/web/pdf_viewer.mjs
backend/node_modules/pdfjs-dist/web/pdf_viewer.mjs.map
backend/node_modules/pdfjs-dist/webpack.mjs
```

### pg — 20 files

**KEEP**. Purpose: npm package pg (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg/LICENSE
backend/node_modules/pg/README.md
backend/node_modules/pg/esm/index.mjs
backend/node_modules/pg/lib/client.js
backend/node_modules/pg/lib/connection-parameters.js
backend/node_modules/pg/lib/connection.js
backend/node_modules/pg/lib/crypto/cert-signatures.js
backend/node_modules/pg/lib/crypto/sasl.js
backend/node_modules/pg/lib/crypto/utils.js
backend/node_modules/pg/lib/defaults.js
backend/node_modules/pg/lib/index.js
backend/node_modules/pg/lib/native/client.js
backend/node_modules/pg/lib/native/index.js
backend/node_modules/pg/lib/native/query.js
backend/node_modules/pg/lib/query.js
backend/node_modules/pg/lib/result.js
backend/node_modules/pg/lib/stream.js
backend/node_modules/pg/lib/type-overrides.js
backend/node_modules/pg/lib/utils.js
backend/node_modules/pg/package.json
```

### pg-cloudflare — 13 files

**KEEP**. Purpose: npm package pg-cloudflare (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg-cloudflare/LICENSE
backend/node_modules/pg-cloudflare/README.md
backend/node_modules/pg-cloudflare/dist/empty.d.ts
backend/node_modules/pg-cloudflare/dist/empty.js
backend/node_modules/pg-cloudflare/dist/empty.js.map
backend/node_modules/pg-cloudflare/dist/index.d.ts
backend/node_modules/pg-cloudflare/dist/index.js
backend/node_modules/pg-cloudflare/dist/index.js.map
backend/node_modules/pg-cloudflare/esm/index.mjs
backend/node_modules/pg-cloudflare/package.json
backend/node_modules/pg-cloudflare/src/empty.ts
backend/node_modules/pg-cloudflare/src/index.ts
backend/node_modules/pg-cloudflare/src/types.d.ts
```

### pg-connection-string — 6 files

**KEEP**. Purpose: npm package pg-connection-string (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg-connection-string/LICENSE
backend/node_modules/pg-connection-string/README.md
backend/node_modules/pg-connection-string/esm/index.mjs
backend/node_modules/pg-connection-string/index.d.ts
backend/node_modules/pg-connection-string/index.js
backend/node_modules/pg-connection-string/package.json
```

### pg-hstore — 10 files

**KEEP**. Purpose: npm package pg-hstore (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg-hstore/.jshintrc
backend/node_modules/pg-hstore/.travis.yml
backend/node_modules/pg-hstore/LICENSE
backend/node_modules/pg-hstore/README.md
backend/node_modules/pg-hstore/lib/index.js
backend/node_modules/pg-hstore/package.json
backend/node_modules/pg-hstore/test/index.js
backend/node_modules/pg-hstore/test/mocha.opts
backend/node_modules/pg-hstore/test/parse.js
backend/node_modules/pg-hstore/test/stringify.js
```

### pg-int8 — 4 files

**KEEP**. Purpose: npm package pg-int8 (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg-int8/LICENSE
backend/node_modules/pg-int8/README.md
backend/node_modules/pg-int8/index.js
backend/node_modules/pg-int8/package.json
```

### pg-pool — 5 files

**KEEP**. Purpose: npm package pg-pool (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg-pool/LICENSE
backend/node_modules/pg-pool/README.md
backend/node_modules/pg-pool/esm/index.mjs
backend/node_modules/pg-pool/index.js
backend/node_modules/pg-pool/package.json
```

### pg-protocol — 42 files

**KEEP**. Purpose: npm package pg-protocol (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg-protocol/LICENSE
backend/node_modules/pg-protocol/README.md
backend/node_modules/pg-protocol/dist/b.d.ts
backend/node_modules/pg-protocol/dist/b.js
backend/node_modules/pg-protocol/dist/b.js.map
backend/node_modules/pg-protocol/dist/buffer-reader.d.ts
backend/node_modules/pg-protocol/dist/buffer-reader.js
backend/node_modules/pg-protocol/dist/buffer-reader.js.map
backend/node_modules/pg-protocol/dist/buffer-writer.d.ts
backend/node_modules/pg-protocol/dist/buffer-writer.js
backend/node_modules/pg-protocol/dist/buffer-writer.js.map
backend/node_modules/pg-protocol/dist/inbound-parser.test.d.ts
backend/node_modules/pg-protocol/dist/inbound-parser.test.js
backend/node_modules/pg-protocol/dist/inbound-parser.test.js.map
backend/node_modules/pg-protocol/dist/index.d.ts
backend/node_modules/pg-protocol/dist/index.js
backend/node_modules/pg-protocol/dist/index.js.map
backend/node_modules/pg-protocol/dist/messages.d.ts
backend/node_modules/pg-protocol/dist/messages.js
backend/node_modules/pg-protocol/dist/messages.js.map
backend/node_modules/pg-protocol/dist/outbound-serializer.test.d.ts
backend/node_modules/pg-protocol/dist/outbound-serializer.test.js
backend/node_modules/pg-protocol/dist/outbound-serializer.test.js.map
backend/node_modules/pg-protocol/dist/parser.d.ts
backend/node_modules/pg-protocol/dist/parser.js
backend/node_modules/pg-protocol/dist/parser.js.map
backend/node_modules/pg-protocol/dist/serializer.d.ts
backend/node_modules/pg-protocol/dist/serializer.js
backend/node_modules/pg-protocol/dist/serializer.js.map
backend/node_modules/pg-protocol/esm/index.js
backend/node_modules/pg-protocol/package.json
backend/node_modules/pg-protocol/src/b.ts
backend/node_modules/pg-protocol/src/buffer-reader.ts
backend/node_modules/pg-protocol/src/buffer-writer.ts
backend/node_modules/pg-protocol/src/inbound-parser.test.ts
backend/node_modules/pg-protocol/src/index.ts
backend/node_modules/pg-protocol/src/messages.ts
backend/node_modules/pg-protocol/src/outbound-serializer.test.ts
backend/node_modules/pg-protocol/src/parser.ts
backend/node_modules/pg-protocol/src/serializer.ts
backend/node_modules/pg-protocol/src/testing/buffer-list.ts
backend/node_modules/pg-protocol/src/testing/test-buffers.ts
```

### pg-types — 13 files

**KEEP**. Purpose: npm package pg-types (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pg-types/.travis.yml
backend/node_modules/pg-types/Makefile
backend/node_modules/pg-types/README.md
backend/node_modules/pg-types/index.d.ts
backend/node_modules/pg-types/index.js
backend/node_modules/pg-types/index.test-d.ts
backend/node_modules/pg-types/lib/arrayParser.js
backend/node_modules/pg-types/lib/binaryParsers.js
backend/node_modules/pg-types/lib/builtins.js
backend/node_modules/pg-types/lib/textParsers.js
backend/node_modules/pg-types/package.json
backend/node_modules/pg-types/test/index.js
backend/node_modules/pg-types/test/types.js
```

### pgpass — 4 files

**KEEP**. Purpose: npm package pgpass (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pgpass/README.md
backend/node_modules/pgpass/lib/helper.js
backend/node_modules/pgpass/lib/index.js
backend/node_modules/pgpass/package.json
```

### picomatch — 9 files

**KEEP**. Purpose: npm package picomatch (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/picomatch/LICENSE
backend/node_modules/picomatch/README.md
backend/node_modules/picomatch/index.js
backend/node_modules/picomatch/lib/constants.js
backend/node_modules/picomatch/lib/parse.js
backend/node_modules/picomatch/lib/picomatch.js
backend/node_modules/picomatch/lib/scan.js
backend/node_modules/picomatch/lib/utils.js
backend/node_modules/picomatch/package.json
```

### postgres-array — 5 files

**KEEP**. Purpose: npm package postgres-array (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/postgres-array/index.d.ts
backend/node_modules/postgres-array/index.js
backend/node_modules/postgres-array/license
backend/node_modules/postgres-array/package.json
backend/node_modules/postgres-array/readme.md
```

### postgres-bytea — 4 files

**KEEP**. Purpose: npm package postgres-bytea (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/postgres-bytea/index.js
backend/node_modules/postgres-bytea/license
backend/node_modules/postgres-bytea/package.json
backend/node_modules/postgres-bytea/readme.md
```

### postgres-date — 4 files

**KEEP**. Purpose: npm package postgres-date (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/postgres-date/index.js
backend/node_modules/postgres-date/license
backend/node_modules/postgres-date/package.json
backend/node_modules/postgres-date/readme.md
```

### postgres-interval — 5 files

**KEEP**. Purpose: npm package postgres-interval (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/postgres-interval/index.d.ts
backend/node_modules/postgres-interval/index.js
backend/node_modules/postgres-interval/license
backend/node_modules/postgres-interval/package.json
backend/node_modules/postgres-interval/readme.md
```

### prettier — 56 files

**KEEP**. Purpose: npm package prettier (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/prettier/LICENSE
backend/node_modules/prettier/README.md
backend/node_modules/prettier/THIRD-PARTY-NOTICES.md
backend/node_modules/prettier/bin/prettier.cjs
backend/node_modules/prettier/doc.d.ts
backend/node_modules/prettier/doc.js
backend/node_modules/prettier/doc.mjs
backend/node_modules/prettier/index.cjs
backend/node_modules/prettier/index.d.ts
backend/node_modules/prettier/index.mjs
backend/node_modules/prettier/internal/experimental-cli-worker.mjs
backend/node_modules/prettier/internal/experimental-cli.mjs
backend/node_modules/prettier/internal/legacy-cli.mjs
backend/node_modules/prettier/package.json
backend/node_modules/prettier/plugins/acorn.d.ts
backend/node_modules/prettier/plugins/acorn.js
backend/node_modules/prettier/plugins/acorn.mjs
backend/node_modules/prettier/plugins/angular.d.ts
backend/node_modules/prettier/plugins/angular.js
backend/node_modules/prettier/plugins/angular.mjs
backend/node_modules/prettier/plugins/babel.d.ts
backend/node_modules/prettier/plugins/babel.js
backend/node_modules/prettier/plugins/babel.mjs
backend/node_modules/prettier/plugins/estree.d.ts
backend/node_modules/prettier/plugins/estree.js
backend/node_modules/prettier/plugins/estree.mjs
backend/node_modules/prettier/plugins/flow.d.ts
backend/node_modules/prettier/plugins/flow.js
backend/node_modules/prettier/plugins/flow.mjs
backend/node_modules/prettier/plugins/glimmer.d.ts
backend/node_modules/prettier/plugins/glimmer.js
backend/node_modules/prettier/plugins/glimmer.mjs
backend/node_modules/prettier/plugins/graphql.d.ts
backend/node_modules/prettier/plugins/graphql.js
backend/node_modules/prettier/plugins/graphql.mjs
backend/node_modules/prettier/plugins/html.d.ts
backend/node_modules/prettier/plugins/html.js
backend/node_modules/prettier/plugins/html.mjs
backend/node_modules/prettier/plugins/markdown.d.ts
backend/node_modules/prettier/plugins/markdown.js
backend/node_modules/prettier/plugins/markdown.mjs
backend/node_modules/prettier/plugins/meriyah.d.ts
backend/node_modules/prettier/plugins/meriyah.js
backend/node_modules/prettier/plugins/meriyah.mjs
backend/node_modules/prettier/plugins/postcss.d.ts
backend/node_modules/prettier/plugins/postcss.js
backend/node_modules/prettier/plugins/postcss.mjs
backend/node_modules/prettier/plugins/typescript.d.ts
backend/node_modules/prettier/plugins/typescript.js
backend/node_modules/prettier/plugins/typescript.mjs
backend/node_modules/prettier/plugins/yaml.d.ts
backend/node_modules/prettier/plugins/yaml.js
backend/node_modules/prettier/plugins/yaml.mjs
backend/node_modules/prettier/standalone.d.ts
backend/node_modules/prettier/standalone.js
backend/node_modules/prettier/standalone.mjs
```

### proxy-addr — 5 files

**KEEP**. Purpose: npm package proxy-addr (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/proxy-addr/HISTORY.md
backend/node_modules/proxy-addr/LICENSE
backend/node_modules/proxy-addr/README.md
backend/node_modules/proxy-addr/index.js
backend/node_modules/proxy-addr/package.json
```

### pstree.remy — 11 files

**KEEP**. Purpose: npm package pstree.remy (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/pstree.remy/.travis.yml
backend/node_modules/pstree.remy/LICENSE
backend/node_modules/pstree.remy/README.md
backend/node_modules/pstree.remy/lib/index.js
backend/node_modules/pstree.remy/lib/tree.js
backend/node_modules/pstree.remy/lib/utils.js
backend/node_modules/pstree.remy/package.json
backend/node_modules/pstree.remy/tests/fixtures/index.js
backend/node_modules/pstree.remy/tests/fixtures/out1
backend/node_modules/pstree.remy/tests/fixtures/out2
backend/node_modules/pstree.remy/tests/index.test.js
```

### qs — 20 files

**KEEP**. Purpose: npm package qs (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/qs/.editorconfig
backend/node_modules/qs/.github/FUNDING.yml
backend/node_modules/qs/.github/SECURITY.md
backend/node_modules/qs/.github/THREAT_MODEL.md
backend/node_modules/qs/.nycrc
backend/node_modules/qs/CHANGELOG.md
backend/node_modules/qs/LICENSE.md
backend/node_modules/qs/README.md
backend/node_modules/qs/dist/qs.js
backend/node_modules/qs/eslint.config.mjs
backend/node_modules/qs/lib/formats.js
backend/node_modules/qs/lib/index.js
backend/node_modules/qs/lib/parse.js
backend/node_modules/qs/lib/stringify.js
backend/node_modules/qs/lib/utils.js
backend/node_modules/qs/package.json
backend/node_modules/qs/test/empty-keys-cases.js
backend/node_modules/qs/test/parse.js
backend/node_modules/qs/test/stringify.js
backend/node_modules/qs/test/utils.js
```

### range-parser — 5 files

**KEEP**. Purpose: npm package range-parser (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/range-parser/HISTORY.md
backend/node_modules/range-parser/LICENSE
backend/node_modules/range-parser/README.md
backend/node_modules/range-parser/index.js
backend/node_modules/range-parser/package.json
```

### raw-body — 5 files

**KEEP**. Purpose: npm package raw-body (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/raw-body/LICENSE
backend/node_modules/raw-body/README.md
backend/node_modules/raw-body/index.d.ts
backend/node_modules/raw-body/index.js
backend/node_modules/raw-body/package.json
```

### readdirp — 5 files

**KEEP**. Purpose: npm package readdirp (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/readdirp/LICENSE
backend/node_modules/readdirp/README.md
backend/node_modules/readdirp/index.d.ts
backend/node_modules/readdirp/index.js
backend/node_modules/readdirp/package.json
```

### retry-as-promised — 9 files

**KEEP**. Purpose: npm package retry-as-promised (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/retry-as-promised/.travis.yml
backend/node_modules/retry-as-promised/LICENSE
backend/node_modules/retry-as-promised/README.md
backend/node_modules/retry-as-promised/dist/index.d.ts
backend/node_modules/retry-as-promised/dist/index.js
backend/node_modules/retry-as-promised/index.ts
backend/node_modules/retry-as-promised/package.json
backend/node_modules/retry-as-promised/test/promise.test.js
backend/node_modules/retry-as-promised/tsconfig.json
```

### router — 7 files

**KEEP**. Purpose: npm package router (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/router/HISTORY.md
backend/node_modules/router/LICENSE
backend/node_modules/router/README.md
backend/node_modules/router/index.js
backend/node_modules/router/lib/layer.js
backend/node_modules/router/lib/route.js
backend/node_modules/router/package.json
```

### safe-buffer — 5 files

**KEEP**. Purpose: npm package safe-buffer (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/safe-buffer/LICENSE
backend/node_modules/safe-buffer/README.md
backend/node_modules/safe-buffer/index.d.ts
backend/node_modules/safe-buffer/index.js
backend/node_modules/safe-buffer/package.json
```

### safer-buffer — 7 files

**KEEP**. Purpose: npm package safer-buffer (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/safer-buffer/LICENSE
backend/node_modules/safer-buffer/Porting-Buffer.md
backend/node_modules/safer-buffer/Readme.md
backend/node_modules/safer-buffer/dangerous.js
backend/node_modules/safer-buffer/package.json
backend/node_modules/safer-buffer/safer.js
backend/node_modules/safer-buffer/tests.js
```

### semver — 53 files

**KEEP**. Purpose: npm package semver (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/semver/LICENSE
backend/node_modules/semver/README.md
backend/node_modules/semver/bin/semver.js
backend/node_modules/semver/classes/comparator.js
backend/node_modules/semver/classes/index.js
backend/node_modules/semver/classes/range.js
backend/node_modules/semver/classes/semver.js
backend/node_modules/semver/functions/clean.js
backend/node_modules/semver/functions/cmp.js
backend/node_modules/semver/functions/coerce.js
backend/node_modules/semver/functions/compare-build.js
backend/node_modules/semver/functions/compare-loose.js
backend/node_modules/semver/functions/compare.js
backend/node_modules/semver/functions/diff.js
backend/node_modules/semver/functions/eq.js
backend/node_modules/semver/functions/gt.js
backend/node_modules/semver/functions/gte.js
backend/node_modules/semver/functions/inc.js
backend/node_modules/semver/functions/lt.js
backend/node_modules/semver/functions/lte.js
backend/node_modules/semver/functions/major.js
backend/node_modules/semver/functions/minor.js
backend/node_modules/semver/functions/neq.js
backend/node_modules/semver/functions/parse.js
backend/node_modules/semver/functions/patch.js
backend/node_modules/semver/functions/prerelease.js
backend/node_modules/semver/functions/rcompare.js
backend/node_modules/semver/functions/rsort.js
backend/node_modules/semver/functions/satisfies.js
backend/node_modules/semver/functions/sort.js
backend/node_modules/semver/functions/truncate.js
backend/node_modules/semver/functions/valid.js
backend/node_modules/semver/index.js
backend/node_modules/semver/internal/constants.js
backend/node_modules/semver/internal/debug.js
backend/node_modules/semver/internal/identifiers.js
backend/node_modules/semver/internal/lrucache.js
backend/node_modules/semver/internal/parse-options.js
backend/node_modules/semver/internal/re.js
backend/node_modules/semver/package.json
backend/node_modules/semver/preload.js
backend/node_modules/semver/range.bnf
backend/node_modules/semver/ranges/gtr.js
backend/node_modules/semver/ranges/intersects.js
backend/node_modules/semver/ranges/ltr.js
backend/node_modules/semver/ranges/max-satisfying.js
backend/node_modules/semver/ranges/min-satisfying.js
backend/node_modules/semver/ranges/min-version.js
backend/node_modules/semver/ranges/outside.js
backend/node_modules/semver/ranges/simplify.js
backend/node_modules/semver/ranges/subset.js
backend/node_modules/semver/ranges/to-comparators.js
backend/node_modules/semver/ranges/valid.js
```

### send — 4 files

**KEEP**. Purpose: npm package send (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/send/LICENSE
backend/node_modules/send/README.md
backend/node_modules/send/index.js
backend/node_modules/send/package.json
```

### sequelize — 300 files

**KEEP**. Purpose: npm package sequelize (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/sequelize/LICENSE
backend/node_modules/sequelize/README.md
backend/node_modules/sequelize/index.js
backend/node_modules/sequelize/lib/associations/base.js
backend/node_modules/sequelize/lib/associations/base.js.map
backend/node_modules/sequelize/lib/associations/belongs-to-many.js
backend/node_modules/sequelize/lib/associations/belongs-to-many.js.map
backend/node_modules/sequelize/lib/associations/belongs-to.js
backend/node_modules/sequelize/lib/associations/belongs-to.js.map
backend/node_modules/sequelize/lib/associations/has-many.js
backend/node_modules/sequelize/lib/associations/has-many.js.map
backend/node_modules/sequelize/lib/associations/has-one.js
backend/node_modules/sequelize/lib/associations/has-one.js.map
backend/node_modules/sequelize/lib/associations/helpers.js
backend/node_modules/sequelize/lib/associations/helpers.js.map
backend/node_modules/sequelize/lib/associations/index.js
backend/node_modules/sequelize/lib/associations/index.js.map
backend/node_modules/sequelize/lib/associations/mixin.js
backend/node_modules/sequelize/lib/associations/mixin.js.map
backend/node_modules/sequelize/lib/data-types.js
backend/node_modules/sequelize/lib/data-types.js.map
backend/node_modules/sequelize/lib/deferrable.js
backend/node_modules/sequelize/lib/deferrable.js.map
backend/node_modules/sequelize/lib/dialects/abstract/connection-manager.js
backend/node_modules/sequelize/lib/dialects/abstract/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/abstract/index.js
backend/node_modules/sequelize/lib/dialects/abstract/index.js.map
backend/node_modules/sequelize/lib/dialects/abstract/query-generator.js
backend/node_modules/sequelize/lib/dialects/abstract/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/abstract/query-generator/operators.js
backend/node_modules/sequelize/lib/dialects/abstract/query-generator/operators.js.map
backend/node_modules/sequelize/lib/dialects/abstract/query-generator/transaction.js
backend/node_modules/sequelize/lib/dialects/abstract/query-generator/transaction.js.map
backend/node_modules/sequelize/lib/dialects/abstract/query-interface.js
backend/node_modules/sequelize/lib/dialects/abstract/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/abstract/query.js
backend/node_modules/sequelize/lib/dialects/abstract/query.js.map
backend/node_modules/sequelize/lib/dialects/db2/connection-manager.js
backend/node_modules/sequelize/lib/dialects/db2/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/db2/data-types.js
backend/node_modules/sequelize/lib/dialects/db2/data-types.js.map
backend/node_modules/sequelize/lib/dialects/db2/index.js
backend/node_modules/sequelize/lib/dialects/db2/index.js.map
backend/node_modules/sequelize/lib/dialects/db2/query-generator.js
backend/node_modules/sequelize/lib/dialects/db2/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/db2/query-interface.js
backend/node_modules/sequelize/lib/dialects/db2/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/db2/query.js
backend/node_modules/sequelize/lib/dialects/db2/query.js.map
backend/node_modules/sequelize/lib/dialects/mariadb/connection-manager.js
backend/node_modules/sequelize/lib/dialects/mariadb/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/mariadb/data-types.js
backend/node_modules/sequelize/lib/dialects/mariadb/data-types.js.map
backend/node_modules/sequelize/lib/dialects/mariadb/index.js
backend/node_modules/sequelize/lib/dialects/mariadb/index.js.map
backend/node_modules/sequelize/lib/dialects/mariadb/query-generator.js
backend/node_modules/sequelize/lib/dialects/mariadb/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/mariadb/query.js
backend/node_modules/sequelize/lib/dialects/mariadb/query.js.map
backend/node_modules/sequelize/lib/dialects/mssql/async-queue.js
backend/node_modules/sequelize/lib/dialects/mssql/async-queue.js.map
backend/node_modules/sequelize/lib/dialects/mssql/connection-manager.js
backend/node_modules/sequelize/lib/dialects/mssql/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/mssql/data-types.js
backend/node_modules/sequelize/lib/dialects/mssql/data-types.js.map
backend/node_modules/sequelize/lib/dialects/mssql/index.js
backend/node_modules/sequelize/lib/dialects/mssql/index.js.map
backend/node_modules/sequelize/lib/dialects/mssql/query-generator.js
backend/node_modules/sequelize/lib/dialects/mssql/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/mssql/query-interface.js
backend/node_modules/sequelize/lib/dialects/mssql/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/mssql/query.js
backend/node_modules/sequelize/lib/dialects/mssql/query.js.map
backend/node_modules/sequelize/lib/dialects/mysql/connection-manager.js
backend/node_modules/sequelize/lib/dialects/mysql/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/mysql/data-types.js
backend/node_modules/sequelize/lib/dialects/mysql/data-types.js.map
backend/node_modules/sequelize/lib/dialects/mysql/index.js
backend/node_modules/sequelize/lib/dialects/mysql/index.js.map
backend/node_modules/sequelize/lib/dialects/mysql/query-generator.js
backend/node_modules/sequelize/lib/dialects/mysql/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/mysql/query-interface.js
backend/node_modules/sequelize/lib/dialects/mysql/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/mysql/query.js
backend/node_modules/sequelize/lib/dialects/mysql/query.js.map
backend/node_modules/sequelize/lib/dialects/oracle/connection-manager.js
backend/node_modules/sequelize/lib/dialects/oracle/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/oracle/data-types.js
backend/node_modules/sequelize/lib/dialects/oracle/data-types.js.map
backend/node_modules/sequelize/lib/dialects/oracle/index.js
backend/node_modules/sequelize/lib/dialects/oracle/index.js.map
backend/node_modules/sequelize/lib/dialects/oracle/query-generator.js
backend/node_modules/sequelize/lib/dialects/oracle/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/oracle/query-interface.js
backend/node_modules/sequelize/lib/dialects/oracle/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/oracle/query.js
backend/node_modules/sequelize/lib/dialects/oracle/query.js.map
backend/node_modules/sequelize/lib/dialects/parserStore.js
backend/node_modules/sequelize/lib/dialects/parserStore.js.map
backend/node_modules/sequelize/lib/dialects/postgres/connection-manager.js
backend/node_modules/sequelize/lib/dialects/postgres/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/postgres/data-types.js
backend/node_modules/sequelize/lib/dialects/postgres/data-types.js.map
backend/node_modules/sequelize/lib/dialects/postgres/hstore.js
backend/node_modules/sequelize/lib/dialects/postgres/hstore.js.map
backend/node_modules/sequelize/lib/dialects/postgres/index.js
backend/node_modules/sequelize/lib/dialects/postgres/index.js.map
backend/node_modules/sequelize/lib/dialects/postgres/query-generator.js
backend/node_modules/sequelize/lib/dialects/postgres/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/postgres/query-interface.js
backend/node_modules/sequelize/lib/dialects/postgres/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/postgres/query.js
backend/node_modules/sequelize/lib/dialects/postgres/query.js.map
backend/node_modules/sequelize/lib/dialects/postgres/range.js
backend/node_modules/sequelize/lib/dialects/postgres/range.js.map
backend/node_modules/sequelize/lib/dialects/snowflake/connection-manager.js
backend/node_modules/sequelize/lib/dialects/snowflake/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/snowflake/data-types.js
backend/node_modules/sequelize/lib/dialects/snowflake/data-types.js.map
backend/node_modules/sequelize/lib/dialects/snowflake/index.js
backend/node_modules/sequelize/lib/dialects/snowflake/index.js.map
backend/node_modules/sequelize/lib/dialects/snowflake/query-generator.js
backend/node_modules/sequelize/lib/dialects/snowflake/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/snowflake/query-interface.js
backend/node_modules/sequelize/lib/dialects/snowflake/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/snowflake/query.js
backend/node_modules/sequelize/lib/dialects/snowflake/query.js.map
backend/node_modules/sequelize/lib/dialects/sqlite/connection-manager.js
backend/node_modules/sequelize/lib/dialects/sqlite/connection-manager.js.map
backend/node_modules/sequelize/lib/dialects/sqlite/data-types.js
backend/node_modules/sequelize/lib/dialects/sqlite/data-types.js.map
backend/node_modules/sequelize/lib/dialects/sqlite/index.js
backend/node_modules/sequelize/lib/dialects/sqlite/index.js.map
backend/node_modules/sequelize/lib/dialects/sqlite/query-generator.js
backend/node_modules/sequelize/lib/dialects/sqlite/query-generator.js.map
backend/node_modules/sequelize/lib/dialects/sqlite/query-interface.js
backend/node_modules/sequelize/lib/dialects/sqlite/query-interface.js.map
backend/node_modules/sequelize/lib/dialects/sqlite/query.js
backend/node_modules/sequelize/lib/dialects/sqlite/query.js.map
backend/node_modules/sequelize/lib/dialects/sqlite/sqlite-utils.js
backend/node_modules/sequelize/lib/dialects/sqlite/sqlite-utils.js.map
backend/node_modules/sequelize/lib/errors/aggregate-error.js
backend/node_modules/sequelize/lib/errors/aggregate-error.js.map
backend/node_modules/sequelize/lib/errors/association-error.js
backend/node_modules/sequelize/lib/errors/association-error.js.map
backend/node_modules/sequelize/lib/errors/base-error.js
backend/node_modules/sequelize/lib/errors/base-error.js.map
backend/node_modules/sequelize/lib/errors/bulk-record-error.js
backend/node_modules/sequelize/lib/errors/bulk-record-error.js.map
backend/node_modules/sequelize/lib/errors/connection-error.js
backend/node_modules/sequelize/lib/errors/connection-error.js.map
backend/node_modules/sequelize/lib/errors/connection/access-denied-error.js
backend/node_modules/sequelize/lib/errors/connection/access-denied-error.js.map
backend/node_modules/sequelize/lib/errors/connection/connection-acquire-timeout-error.js
backend/node_modules/sequelize/lib/errors/connection/connection-acquire-timeout-error.js.map
backend/node_modules/sequelize/lib/errors/connection/connection-refused-error.js
backend/node_modules/sequelize/lib/errors/connection/connection-refused-error.js.map
backend/node_modules/sequelize/lib/errors/connection/connection-timed-out-error.js
backend/node_modules/sequelize/lib/errors/connection/connection-timed-out-error.js.map
backend/node_modules/sequelize/lib/errors/connection/host-not-found-error.js
backend/node_modules/sequelize/lib/errors/connection/host-not-found-error.js.map
backend/node_modules/sequelize/lib/errors/connection/host-not-reachable-error.js
backend/node_modules/sequelize/lib/errors/connection/host-not-reachable-error.js.map
backend/node_modules/sequelize/lib/errors/connection/invalid-connection-error.js
backend/node_modules/sequelize/lib/errors/connection/invalid-connection-error.js.map
backend/node_modules/sequelize/lib/errors/database-error.js
backend/node_modules/sequelize/lib/errors/database-error.js.map
backend/node_modules/sequelize/lib/errors/database/exclusion-constraint-error.js
backend/node_modules/sequelize/lib/errors/database/exclusion-constraint-error.js.map
backend/node_modules/sequelize/lib/errors/database/foreign-key-constraint-error.js
backend/node_modules/sequelize/lib/errors/database/foreign-key-constraint-error.js.map
backend/node_modules/sequelize/lib/errors/database/timeout-error.js
backend/node_modules/sequelize/lib/errors/database/timeout-error.js.map
backend/node_modules/sequelize/lib/errors/database/unknown-constraint-error.js
backend/node_modules/sequelize/lib/errors/database/unknown-constraint-error.js.map
backend/node_modules/sequelize/lib/errors/eager-loading-error.js
backend/node_modules/sequelize/lib/errors/eager-loading-error.js.map
backend/node_modules/sequelize/lib/errors/empty-result-error.js
backend/node_modules/sequelize/lib/errors/empty-result-error.js.map
backend/node_modules/sequelize/lib/errors/index.js
backend/node_modules/sequelize/lib/errors/index.js.map
backend/node_modules/sequelize/lib/errors/instance-error.js
backend/node_modules/sequelize/lib/errors/instance-error.js.map
backend/node_modules/sequelize/lib/errors/optimistic-lock-error.js
backend/node_modules/sequelize/lib/errors/optimistic-lock-error.js.map
backend/node_modules/sequelize/lib/errors/query-error.js
backend/node_modules/sequelize/lib/errors/query-error.js.map
backend/node_modules/sequelize/lib/errors/sequelize-scope-error.js
backend/node_modules/sequelize/lib/errors/sequelize-scope-error.js.map
backend/node_modules/sequelize/lib/errors/validation-error.js
backend/node_modules/sequelize/lib/errors/validation-error.js.map
backend/node_modules/sequelize/lib/errors/validation/unique-constraint-error.js
backend/node_modules/sequelize/lib/errors/validation/unique-constraint-error.js.map
backend/node_modules/sequelize/lib/generic/falsy.js
backend/node_modules/sequelize/lib/generic/falsy.js.map
backend/node_modules/sequelize/lib/generic/sql-fragment.js
backend/node_modules/sequelize/lib/generic/sql-fragment.js.map
backend/node_modules/sequelize/lib/hooks.js
backend/node_modules/sequelize/lib/hooks.js.map
backend/node_modules/sequelize/lib/index-hints.js
backend/node_modules/sequelize/lib/index-hints.js.map
backend/node_modules/sequelize/lib/index.js
backend/node_modules/sequelize/lib/index.js.map
backend/node_modules/sequelize/lib/index.mjs
backend/node_modules/sequelize/lib/instance-validator.js
backend/node_modules/sequelize/lib/instance-validator.js.map
backend/node_modules/sequelize/lib/model-manager.js
backend/node_modules/sequelize/lib/model-manager.js.map
backend/node_modules/sequelize/lib/model.js
backend/node_modules/sequelize/lib/model.js.map
backend/node_modules/sequelize/lib/operators.js
backend/node_modules/sequelize/lib/operators.js.map
backend/node_modules/sequelize/lib/query-types.js
backend/node_modules/sequelize/lib/query-types.js.map
backend/node_modules/sequelize/lib/sequelize.js
backend/node_modules/sequelize/lib/sequelize.js.map
backend/node_modules/sequelize/lib/sql-string.js
backend/node_modules/sequelize/lib/sql-string.js.map
backend/node_modules/sequelize/lib/table-hints.js
backend/node_modules/sequelize/lib/table-hints.js.map
backend/node_modules/sequelize/lib/transaction.js
backend/node_modules/sequelize/lib/transaction.js.map
backend/node_modules/sequelize/lib/utils.js
backend/node_modules/sequelize/lib/utils.js.map
backend/node_modules/sequelize/lib/utils/class-to-invokable.js
backend/node_modules/sequelize/lib/utils/class-to-invokable.js.map
backend/node_modules/sequelize/lib/utils/deprecations.js
backend/node_modules/sequelize/lib/utils/deprecations.js.map
backend/node_modules/sequelize/lib/utils/join-sql-fragments.js
backend/node_modules/sequelize/lib/utils/join-sql-fragments.js.map
backend/node_modules/sequelize/lib/utils/logger.js
backend/node_modules/sequelize/lib/utils/logger.js.map
backend/node_modules/sequelize/lib/utils/sql.js
backend/node_modules/sequelize/lib/utils/sql.js.map
backend/node_modules/sequelize/lib/utils/validator-extras.js
backend/node_modules/sequelize/lib/utils/validator-extras.js.map
backend/node_modules/sequelize/package.json
backend/node_modules/sequelize/types/associations/base.d.ts
backend/node_modules/sequelize/types/associations/belongs-to-many.d.ts
backend/node_modules/sequelize/types/associations/belongs-to.d.ts
backend/node_modules/sequelize/types/associations/has-many.d.ts
backend/node_modules/sequelize/types/associations/has-one.d.ts
backend/node_modules/sequelize/types/associations/index.d.ts
backend/node_modules/sequelize/types/data-types.d.ts
backend/node_modules/sequelize/types/deferrable.d.ts
backend/node_modules/sequelize/types/dialects/abstract/connection-manager.d.ts
backend/node_modules/sequelize/types/dialects/abstract/index.d.ts
backend/node_modules/sequelize/types/dialects/abstract/query-interface.d.ts
backend/node_modules/sequelize/types/dialects/abstract/query.d.ts
backend/node_modules/sequelize/types/dialects/mssql/async-queue.d.ts
backend/node_modules/sequelize/types/dialects/sqlite/sqlite-utils.d.ts
backend/node_modules/sequelize/types/errors/aggregate-error.d.ts
backend/node_modules/sequelize/types/errors/association-error.d.ts
backend/node_modules/sequelize/types/errors/base-error.d.ts
backend/node_modules/sequelize/types/errors/bulk-record-error.d.ts
backend/node_modules/sequelize/types/errors/connection-error.d.ts
backend/node_modules/sequelize/types/errors/connection/access-denied-error.d.ts
backend/node_modules/sequelize/types/errors/connection/connection-acquire-timeout-error.d.ts
backend/node_modules/sequelize/types/errors/connection/connection-refused-error.d.ts
backend/node_modules/sequelize/types/errors/connection/connection-timed-out-error.d.ts
backend/node_modules/sequelize/types/errors/connection/host-not-found-error.d.ts
backend/node_modules/sequelize/types/errors/connection/host-not-reachable-error.d.ts
backend/node_modules/sequelize/types/errors/connection/invalid-connection-error.d.ts
backend/node_modules/sequelize/types/errors/database-error.d.ts
backend/node_modules/sequelize/types/errors/database/exclusion-constraint-error.d.ts
backend/node_modules/sequelize/types/errors/database/foreign-key-constraint-error.d.ts
backend/node_modules/sequelize/types/errors/database/timeout-error.d.ts
backend/node_modules/sequelize/types/errors/database/unknown-constraint-error.d.ts
backend/node_modules/sequelize/types/errors/eager-loading-error.d.ts
backend/node_modules/sequelize/types/errors/empty-result-error.d.ts
backend/node_modules/sequelize/types/errors/index.d.ts
backend/node_modules/sequelize/types/errors/instance-error.d.ts
backend/node_modules/sequelize/types/errors/optimistic-lock-error.d.ts
backend/node_modules/sequelize/types/errors/query-error.d.ts
backend/node_modules/sequelize/types/errors/sequelize-scope-error.d.ts
backend/node_modules/sequelize/types/errors/validation-error.d.ts
backend/node_modules/sequelize/types/errors/validation/unique-constraint-error.d.ts
backend/node_modules/sequelize/types/generic/falsy.d.ts
backend/node_modules/sequelize/types/generic/sql-fragment.d.ts
backend/node_modules/sequelize/types/hooks.d.ts
backend/node_modules/sequelize/types/index-hints.d.ts
backend/node_modules/sequelize/types/index.d.ts
backend/node_modules/sequelize/types/instance-validator.d.ts
backend/node_modules/sequelize/types/model-manager.d.ts
backend/node_modules/sequelize/types/model.d.ts
backend/node_modules/sequelize/types/operators.d.ts
backend/node_modules/sequelize/types/query-types.d.ts
backend/node_modules/sequelize/types/query.d.ts
backend/node_modules/sequelize/types/sequelize.d.ts
backend/node_modules/sequelize/types/sql-string.d.ts
backend/node_modules/sequelize/types/table-hints.d.ts
backend/node_modules/sequelize/types/transaction.d.ts
backend/node_modules/sequelize/types/utils.d.ts
backend/node_modules/sequelize/types/utils/class-to-invokable.d.ts
backend/node_modules/sequelize/types/utils/deprecations.d.ts
backend/node_modules/sequelize/types/utils/join-sql-fragments.d.ts
backend/node_modules/sequelize/types/utils/logger.d.ts
backend/node_modules/sequelize/types/utils/set-required.d.ts
backend/node_modules/sequelize/types/utils/sql.d.ts
backend/node_modules/sequelize/types/utils/validator-extras.d.ts
```

### sequelize-pool — 19 files

**KEEP**. Purpose: npm package sequelize-pool (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/sequelize-pool/CHANGELOG.md
backend/node_modules/sequelize-pool/LICENSE
backend/node_modules/sequelize-pool/README.md
backend/node_modules/sequelize-pool/lib/AggregateError.js
backend/node_modules/sequelize-pool/lib/AggregateError.js.map
backend/node_modules/sequelize-pool/lib/Deferred.js
backend/node_modules/sequelize-pool/lib/Deferred.js.map
backend/node_modules/sequelize-pool/lib/Pool.js
backend/node_modules/sequelize-pool/lib/Pool.js.map
backend/node_modules/sequelize-pool/lib/TimeoutError.js
backend/node_modules/sequelize-pool/lib/TimeoutError.js.map
backend/node_modules/sequelize-pool/lib/index.js
backend/node_modules/sequelize-pool/lib/index.js.map
backend/node_modules/sequelize-pool/package.json
backend/node_modules/sequelize-pool/types/AggregateError.d.ts
backend/node_modules/sequelize-pool/types/Deferred.d.ts
backend/node_modules/sequelize-pool/types/Pool.d.ts
backend/node_modules/sequelize-pool/types/TimeoutError.d.ts
backend/node_modules/sequelize-pool/types/index.d.ts
```

### serve-static — 4 files

**KEEP**. Purpose: npm package serve-static (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/serve-static/LICENSE
backend/node_modules/serve-static/README.md
backend/node_modules/serve-static/index.js
backend/node_modules/serve-static/package.json
```

### setprototypeof — 6 files

**KEEP**. Purpose: npm package setprototypeof (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/setprototypeof/LICENSE
backend/node_modules/setprototypeof/README.md
backend/node_modules/setprototypeof/index.d.ts
backend/node_modules/setprototypeof/index.js
backend/node_modules/setprototypeof/package.json
backend/node_modules/setprototypeof/test/index.js
```

### side-channel — 12 files

**KEEP**. Purpose: npm package side-channel (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/side-channel/.editorconfig
backend/node_modules/side-channel/.eslintrc
backend/node_modules/side-channel/.github/FUNDING.yml
backend/node_modules/side-channel/.nycrc
backend/node_modules/side-channel/CHANGELOG.md
backend/node_modules/side-channel/LICENSE
backend/node_modules/side-channel/README.md
backend/node_modules/side-channel/index.d.ts
backend/node_modules/side-channel/index.js
backend/node_modules/side-channel/package.json
backend/node_modules/side-channel/test/index.js
backend/node_modules/side-channel/tsconfig.json
```

### side-channel-list — 13 files

**KEEP**. Purpose: npm package side-channel-list (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/side-channel-list/.editorconfig
backend/node_modules/side-channel-list/.eslintrc
backend/node_modules/side-channel-list/.github/FUNDING.yml
backend/node_modules/side-channel-list/.nycrc
backend/node_modules/side-channel-list/CHANGELOG.md
backend/node_modules/side-channel-list/LICENSE
backend/node_modules/side-channel-list/README.md
backend/node_modules/side-channel-list/index.d.ts
backend/node_modules/side-channel-list/index.js
backend/node_modules/side-channel-list/list.d.ts
backend/node_modules/side-channel-list/package.json
backend/node_modules/side-channel-list/test/index.js
backend/node_modules/side-channel-list/tsconfig.json
```

### side-channel-map — 12 files

**KEEP**. Purpose: npm package side-channel-map (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/side-channel-map/.editorconfig
backend/node_modules/side-channel-map/.eslintrc
backend/node_modules/side-channel-map/.github/FUNDING.yml
backend/node_modules/side-channel-map/.nycrc
backend/node_modules/side-channel-map/CHANGELOG.md
backend/node_modules/side-channel-map/LICENSE
backend/node_modules/side-channel-map/README.md
backend/node_modules/side-channel-map/index.d.ts
backend/node_modules/side-channel-map/index.js
backend/node_modules/side-channel-map/package.json
backend/node_modules/side-channel-map/test/index.js
backend/node_modules/side-channel-map/tsconfig.json
```

### side-channel-weakmap — 12 files

**KEEP**. Purpose: npm package side-channel-weakmap (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/side-channel-weakmap/.editorconfig
backend/node_modules/side-channel-weakmap/.eslintrc
backend/node_modules/side-channel-weakmap/.github/FUNDING.yml
backend/node_modules/side-channel-weakmap/.nycrc
backend/node_modules/side-channel-weakmap/CHANGELOG.md
backend/node_modules/side-channel-weakmap/LICENSE
backend/node_modules/side-channel-weakmap/README.md
backend/node_modules/side-channel-weakmap/index.d.ts
backend/node_modules/side-channel-weakmap/index.js
backend/node_modules/side-channel-weakmap/package.json
backend/node_modules/side-channel-weakmap/test/index.js
backend/node_modules/side-channel-weakmap/tsconfig.json
```

### simple-update-notifier — 16 files

**KEEP**. Purpose: npm package simple-update-notifier (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/simple-update-notifier/LICENSE
backend/node_modules/simple-update-notifier/README.md
backend/node_modules/simple-update-notifier/build/index.d.ts
backend/node_modules/simple-update-notifier/build/index.js
backend/node_modules/simple-update-notifier/package.json
backend/node_modules/simple-update-notifier/src/borderedText.ts
backend/node_modules/simple-update-notifier/src/cache.spec.ts
backend/node_modules/simple-update-notifier/src/cache.ts
backend/node_modules/simple-update-notifier/src/getDistVersion.spec.ts
backend/node_modules/simple-update-notifier/src/getDistVersion.ts
backend/node_modules/simple-update-notifier/src/hasNewVersion.spec.ts
backend/node_modules/simple-update-notifier/src/hasNewVersion.ts
backend/node_modules/simple-update-notifier/src/index.spec.ts
backend/node_modules/simple-update-notifier/src/index.ts
backend/node_modules/simple-update-notifier/src/isNpmOrYarn.ts
backend/node_modules/simple-update-notifier/src/types.ts
```

### split2 — 6 files

**KEEP**. Purpose: npm package split2 (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/split2/LICENSE
backend/node_modules/split2/README.md
backend/node_modules/split2/bench.js
backend/node_modules/split2/index.js
backend/node_modules/split2/package.json
backend/node_modules/split2/test.js
```

### statuses — 6 files

**KEEP**. Purpose: npm package statuses (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/statuses/HISTORY.md
backend/node_modules/statuses/LICENSE
backend/node_modules/statuses/README.md
backend/node_modules/statuses/codes.json
backend/node_modules/statuses/index.js
backend/node_modules/statuses/package.json
```

### streamsearch — 8 files

**KEEP**. Purpose: npm package streamsearch (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/streamsearch/.eslintrc.js
backend/node_modules/streamsearch/.github/workflows/ci.yml
backend/node_modules/streamsearch/.github/workflows/lint.yml
backend/node_modules/streamsearch/LICENSE
backend/node_modules/streamsearch/README.md
backend/node_modules/streamsearch/lib/sbmh.js
backend/node_modules/streamsearch/package.json
backend/node_modules/streamsearch/test/test.js
```

### supports-color — 5 files

**KEEP**. Purpose: npm package supports-color (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/supports-color/browser.js
backend/node_modules/supports-color/index.js
backend/node_modules/supports-color/license
backend/node_modules/supports-color/package.json
backend/node_modules/supports-color/readme.md
```

### to-regex-range — 4 files

**KEEP**. Purpose: npm package to-regex-range (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/to-regex-range/LICENSE
backend/node_modules/to-regex-range/README.md
backend/node_modules/to-regex-range/index.js
backend/node_modules/to-regex-range/package.json
```

### toidentifier — 5 files

**KEEP**. Purpose: npm package toidentifier (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/toidentifier/HISTORY.md
backend/node_modules/toidentifier/LICENSE
backend/node_modules/toidentifier/README.md
backend/node_modules/toidentifier/index.js
backend/node_modules/toidentifier/package.json
```

### toposort-class — 13 files

**KEEP**. Purpose: npm package toposort-class (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/toposort-class/.eslintrc
backend/node_modules/toposort-class/.gitattributes
backend/node_modules/toposort-class/.npmignore
backend/node_modules/toposort-class/LICENSE
backend/node_modules/toposort-class/README.md
backend/node_modules/toposort-class/benchmark/0.3.1/toposort.js
backend/node_modules/toposort-class/benchmark/README.md
backend/node_modules/toposort-class/benchmark/general.js
backend/node_modules/toposort-class/benchmark/results.csv
backend/node_modules/toposort-class/build/toposort.js
backend/node_modules/toposort-class/build/toposort.min.js
backend/node_modules/toposort-class/index.js
backend/node_modules/toposort-class/package.json
```

### touch — 5 files

**KEEP**. Purpose: npm package touch (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/touch/LICENSE
backend/node_modules/touch/README.md
backend/node_modules/touch/bin/nodetouch.js
backend/node_modules/touch/index.js
backend/node_modules/touch/package.json
```

### type-is — 11 files

**KEEP**. Purpose: npm package type-is (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/type-is/HISTORY.md
backend/node_modules/type-is/LICENSE
backend/node_modules/type-is/README.md
backend/node_modules/type-is/index.js
backend/node_modules/type-is/node_modules/content-type/LICENSE
backend/node_modules/type-is/node_modules/content-type/README.md
backend/node_modules/type-is/node_modules/content-type/dist/index.d.ts
backend/node_modules/type-is/node_modules/content-type/dist/index.js
backend/node_modules/type-is/node_modules/content-type/dist/index.js.map
backend/node_modules/type-is/node_modules/content-type/package.json
backend/node_modules/type-is/package.json
```

### undefsafe — 9 files

**KEEP**. Purpose: npm package undefsafe (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/undefsafe/.github/workflows/release.yml
backend/node_modules/undefsafe/.jscsrc
backend/node_modules/undefsafe/.jshintrc
backend/node_modules/undefsafe/.travis.yml
backend/node_modules/undefsafe/LICENSE
backend/node_modules/undefsafe/README.md
backend/node_modules/undefsafe/example.js
backend/node_modules/undefsafe/lib/undefsafe.js
backend/node_modules/undefsafe/package.json
```

### underscore — 505 files

**KEEP**. Purpose: npm package underscore (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/underscore/LICENSE
backend/node_modules/underscore/README.md
backend/node_modules/underscore/amd/_baseCreate.js
backend/node_modules/underscore/amd/_baseIteratee.js
backend/node_modules/underscore/amd/_cb.js
backend/node_modules/underscore/amd/_chainResult.js
backend/node_modules/underscore/amd/_collectNonEnumProps.js
backend/node_modules/underscore/amd/_createAssigner.js
backend/node_modules/underscore/amd/_createEscaper.js
backend/node_modules/underscore/amd/_createIndexFinder.js
backend/node_modules/underscore/amd/_createPredicateIndexFinder.js
backend/node_modules/underscore/amd/_createReduce.js
backend/node_modules/underscore/amd/_createSizePropertyCheck.js
backend/node_modules/underscore/amd/_deepGet.js
backend/node_modules/underscore/amd/_escapeMap.js
backend/node_modules/underscore/amd/_executeBound.js
backend/node_modules/underscore/amd/_flatten.js
backend/node_modules/underscore/amd/_getByteLength.js
backend/node_modules/underscore/amd/_getLength.js
backend/node_modules/underscore/amd/_group.js
backend/node_modules/underscore/amd/_has.js
backend/node_modules/underscore/amd/_hasObjectTag.js
backend/node_modules/underscore/amd/_isArrayLike.js
backend/node_modules/underscore/amd/_isBufferLike.js
backend/node_modules/underscore/amd/_keyInObj.js
backend/node_modules/underscore/amd/_methodFingerprint.js
backend/node_modules/underscore/amd/_optimizeCb.js
backend/node_modules/underscore/amd/_setup.js
backend/node_modules/underscore/amd/_shallowProperty.js
backend/node_modules/underscore/amd/_stringTagBug.js
backend/node_modules/underscore/amd/_tagTester.js
backend/node_modules/underscore/amd/_toBufferView.js
backend/node_modules/underscore/amd/_toPath.js
backend/node_modules/underscore/amd/_unescapeMap.js
backend/node_modules/underscore/amd/after.js
backend/node_modules/underscore/amd/allKeys.js
backend/node_modules/underscore/amd/before.js
backend/node_modules/underscore/amd/bind.js
backend/node_modules/underscore/amd/bindAll.js
backend/node_modules/underscore/amd/chain.js
backend/node_modules/underscore/amd/chunk.js
backend/node_modules/underscore/amd/clone.js
backend/node_modules/underscore/amd/compact.js
backend/node_modules/underscore/amd/compose.js
backend/node_modules/underscore/amd/constant.js
backend/node_modules/underscore/amd/contains.js
backend/node_modules/underscore/amd/countBy.js
backend/node_modules/underscore/amd/create.js
backend/node_modules/underscore/amd/debounce.js
backend/node_modules/underscore/amd/defaults.js
backend/node_modules/underscore/amd/defer.js
backend/node_modules/underscore/amd/delay.js
backend/node_modules/underscore/amd/difference.js
backend/node_modules/underscore/amd/each.js
backend/node_modules/underscore/amd/escape.js
backend/node_modules/underscore/amd/every.js
backend/node_modules/underscore/amd/extend.js
backend/node_modules/underscore/amd/extendOwn.js
backend/node_modules/underscore/amd/filter.js
backend/node_modules/underscore/amd/find.js
backend/node_modules/underscore/amd/findIndex.js
backend/node_modules/underscore/amd/findKey.js
backend/node_modules/underscore/amd/findLastIndex.js
backend/node_modules/underscore/amd/findWhere.js
backend/node_modules/underscore/amd/first.js
backend/node_modules/underscore/amd/flatten.js
backend/node_modules/underscore/amd/functions.js
backend/node_modules/underscore/amd/get.js
backend/node_modules/underscore/amd/groupBy.js
backend/node_modules/underscore/amd/has.js
backend/node_modules/underscore/amd/identity.js
backend/node_modules/underscore/amd/index-default.js
backend/node_modules/underscore/amd/index.js
backend/node_modules/underscore/amd/indexBy.js
backend/node_modules/underscore/amd/indexOf.js
backend/node_modules/underscore/amd/initial.js
backend/node_modules/underscore/amd/intersection.js
backend/node_modules/underscore/amd/invert.js
backend/node_modules/underscore/amd/invoke.js
backend/node_modules/underscore/amd/isArguments.js
backend/node_modules/underscore/amd/isArray.js
backend/node_modules/underscore/amd/isArrayBuffer.js
backend/node_modules/underscore/amd/isBoolean.js
backend/node_modules/underscore/amd/isDataView.js
backend/node_modules/underscore/amd/isDate.js
backend/node_modules/underscore/amd/isElement.js
backend/node_modules/underscore/amd/isEmpty.js
backend/node_modules/underscore/amd/isEqual.js
backend/node_modules/underscore/amd/isError.js
backend/node_modules/underscore/amd/isFinite.js
backend/node_modules/underscore/amd/isFunction.js
backend/node_modules/underscore/amd/isMap.js
backend/node_modules/underscore/amd/isMatch.js
backend/node_modules/underscore/amd/isNaN.js
backend/node_modules/underscore/amd/isNull.js
backend/node_modules/underscore/amd/isNumber.js
backend/node_modules/underscore/amd/isObject.js
backend/node_modules/underscore/amd/isRegExp.js
backend/node_modules/underscore/amd/isSet.js
backend/node_modules/underscore/amd/isString.js
backend/node_modules/underscore/amd/isSymbol.js
backend/node_modules/underscore/amd/isTypedArray.js
backend/node_modules/underscore/amd/isUndefined.js
backend/node_modules/underscore/amd/isWeakMap.js
backend/node_modules/underscore/amd/isWeakSet.js
backend/node_modules/underscore/amd/iteratee.js
backend/node_modules/underscore/amd/keys.js
backend/node_modules/underscore/amd/last.js
backend/node_modules/underscore/amd/lastIndexOf.js
backend/node_modules/underscore/amd/map.js
backend/node_modules/underscore/amd/mapObject.js
backend/node_modules/underscore/amd/matcher.js
backend/node_modules/underscore/amd/max.js
backend/node_modules/underscore/amd/memoize.js
backend/node_modules/underscore/amd/min.js
backend/node_modules/underscore/amd/mixin.js
backend/node_modules/underscore/amd/negate.js
backend/node_modules/underscore/amd/noop.js
backend/node_modules/underscore/amd/now.js
backend/node_modules/underscore/amd/object.js
backend/node_modules/underscore/amd/omit.js
backend/node_modules/underscore/amd/once.js
backend/node_modules/underscore/amd/pairs.js
backend/node_modules/underscore/amd/partial.js
backend/node_modules/underscore/amd/partition.js
backend/node_modules/underscore/amd/pick.js
backend/node_modules/underscore/amd/pipe.js
backend/node_modules/underscore/amd/pluck.js
backend/node_modules/underscore/amd/property.js
backend/node_modules/underscore/amd/propertyOf.js
backend/node_modules/underscore/amd/random.js
backend/node_modules/underscore/amd/range.js
backend/node_modules/underscore/amd/reduce.js
backend/node_modules/underscore/amd/reduceRight.js
backend/node_modules/underscore/amd/reject.js
backend/node_modules/underscore/amd/rest.js
backend/node_modules/underscore/amd/restArguments.js
backend/node_modules/underscore/amd/result.js
backend/node_modules/underscore/amd/sample.js
backend/node_modules/underscore/amd/shuffle.js
backend/node_modules/underscore/amd/size.js
backend/node_modules/underscore/amd/some.js
backend/node_modules/underscore/amd/sortBy.js
backend/node_modules/underscore/amd/sortedIndex.js
backend/node_modules/underscore/amd/tap.js
backend/node_modules/underscore/amd/template.js
backend/node_modules/underscore/amd/templateSettings.js
backend/node_modules/underscore/amd/throttle.js
backend/node_modules/underscore/amd/times.js
backend/node_modules/underscore/amd/toArray.js
backend/node_modules/underscore/amd/toPath.js
backend/node_modules/underscore/amd/underscore-array-methods.js
backend/node_modules/underscore/amd/underscore.js
backend/node_modules/underscore/amd/unescape.js
backend/node_modules/underscore/amd/union.js
backend/node_modules/underscore/amd/uniq.js
backend/node_modules/underscore/amd/uniqueId.js
backend/node_modules/underscore/amd/unzip.js
backend/node_modules/underscore/amd/values.js
backend/node_modules/underscore/amd/where.js
backend/node_modules/underscore/amd/without.js
backend/node_modules/underscore/amd/wrap.js
backend/node_modules/underscore/amd/zip.js
backend/node_modules/underscore/cjs/_baseCreate.js
backend/node_modules/underscore/cjs/_baseIteratee.js
backend/node_modules/underscore/cjs/_cb.js
backend/node_modules/underscore/cjs/_chainResult.js
backend/node_modules/underscore/cjs/_collectNonEnumProps.js
backend/node_modules/underscore/cjs/_createAssigner.js
backend/node_modules/underscore/cjs/_createEscaper.js
backend/node_modules/underscore/cjs/_createIndexFinder.js
backend/node_modules/underscore/cjs/_createPredicateIndexFinder.js
backend/node_modules/underscore/cjs/_createReduce.js
backend/node_modules/underscore/cjs/_createSizePropertyCheck.js
backend/node_modules/underscore/cjs/_deepGet.js
backend/node_modules/underscore/cjs/_escapeMap.js
backend/node_modules/underscore/cjs/_executeBound.js
backend/node_modules/underscore/cjs/_flatten.js
backend/node_modules/underscore/cjs/_getByteLength.js
backend/node_modules/underscore/cjs/_getLength.js
backend/node_modules/underscore/cjs/_group.js
backend/node_modules/underscore/cjs/_has.js
backend/node_modules/underscore/cjs/_hasObjectTag.js
backend/node_modules/underscore/cjs/_isArrayLike.js
backend/node_modules/underscore/cjs/_isBufferLike.js
backend/node_modules/underscore/cjs/_keyInObj.js
backend/node_modules/underscore/cjs/_methodFingerprint.js
backend/node_modules/underscore/cjs/_optimizeCb.js
backend/node_modules/underscore/cjs/_setup.js
backend/node_modules/underscore/cjs/_shallowProperty.js
backend/node_modules/underscore/cjs/_stringTagBug.js
backend/node_modules/underscore/cjs/_tagTester.js
backend/node_modules/underscore/cjs/_toBufferView.js
backend/node_modules/underscore/cjs/_toPath.js
backend/node_modules/underscore/cjs/_unescapeMap.js
backend/node_modules/underscore/cjs/after.js
backend/node_modules/underscore/cjs/allKeys.js
backend/node_modules/underscore/cjs/before.js
backend/node_modules/underscore/cjs/bind.js
backend/node_modules/underscore/cjs/bindAll.js
backend/node_modules/underscore/cjs/chain.js
backend/node_modules/underscore/cjs/chunk.js
backend/node_modules/underscore/cjs/clone.js
backend/node_modules/underscore/cjs/compact.js
backend/node_modules/underscore/cjs/compose.js
backend/node_modules/underscore/cjs/constant.js
backend/node_modules/underscore/cjs/contains.js
backend/node_modules/underscore/cjs/countBy.js
backend/node_modules/underscore/cjs/create.js
backend/node_modules/underscore/cjs/debounce.js
backend/node_modules/underscore/cjs/defaults.js
backend/node_modules/underscore/cjs/defer.js
backend/node_modules/underscore/cjs/delay.js
backend/node_modules/underscore/cjs/difference.js
backend/node_modules/underscore/cjs/each.js
backend/node_modules/underscore/cjs/escape.js
backend/node_modules/underscore/cjs/every.js
backend/node_modules/underscore/cjs/extend.js
backend/node_modules/underscore/cjs/extendOwn.js
backend/node_modules/underscore/cjs/filter.js
backend/node_modules/underscore/cjs/find.js
backend/node_modules/underscore/cjs/findIndex.js
backend/node_modules/underscore/cjs/findKey.js
backend/node_modules/underscore/cjs/findLastIndex.js
backend/node_modules/underscore/cjs/findWhere.js
backend/node_modules/underscore/cjs/first.js
backend/node_modules/underscore/cjs/flatten.js
backend/node_modules/underscore/cjs/functions.js
backend/node_modules/underscore/cjs/get.js
backend/node_modules/underscore/cjs/groupBy.js
backend/node_modules/underscore/cjs/has.js
backend/node_modules/underscore/cjs/identity.js
backend/node_modules/underscore/cjs/index-default.js
backend/node_modules/underscore/cjs/index.js
backend/node_modules/underscore/cjs/indexBy.js
backend/node_modules/underscore/cjs/indexOf.js
backend/node_modules/underscore/cjs/initial.js
backend/node_modules/underscore/cjs/intersection.js
backend/node_modules/underscore/cjs/invert.js
backend/node_modules/underscore/cjs/invoke.js
backend/node_modules/underscore/cjs/isArguments.js
backend/node_modules/underscore/cjs/isArray.js
backend/node_modules/underscore/cjs/isArrayBuffer.js
backend/node_modules/underscore/cjs/isBoolean.js
backend/node_modules/underscore/cjs/isDataView.js
backend/node_modules/underscore/cjs/isDate.js
backend/node_modules/underscore/cjs/isElement.js
backend/node_modules/underscore/cjs/isEmpty.js
backend/node_modules/underscore/cjs/isEqual.js
backend/node_modules/underscore/cjs/isError.js
backend/node_modules/underscore/cjs/isFinite.js
backend/node_modules/underscore/cjs/isFunction.js
backend/node_modules/underscore/cjs/isMap.js
backend/node_modules/underscore/cjs/isMatch.js
backend/node_modules/underscore/cjs/isNaN.js
backend/node_modules/underscore/cjs/isNull.js
backend/node_modules/underscore/cjs/isNumber.js
backend/node_modules/underscore/cjs/isObject.js
backend/node_modules/underscore/cjs/isRegExp.js
backend/node_modules/underscore/cjs/isSet.js
backend/node_modules/underscore/cjs/isString.js
backend/node_modules/underscore/cjs/isSymbol.js
backend/node_modules/underscore/cjs/isTypedArray.js
backend/node_modules/underscore/cjs/isUndefined.js
backend/node_modules/underscore/cjs/isWeakMap.js
backend/node_modules/underscore/cjs/isWeakSet.js
backend/node_modules/underscore/cjs/iteratee.js
backend/node_modules/underscore/cjs/keys.js
backend/node_modules/underscore/cjs/last.js
backend/node_modules/underscore/cjs/lastIndexOf.js
backend/node_modules/underscore/cjs/map.js
backend/node_modules/underscore/cjs/mapObject.js
backend/node_modules/underscore/cjs/matcher.js
backend/node_modules/underscore/cjs/max.js
backend/node_modules/underscore/cjs/memoize.js
backend/node_modules/underscore/cjs/min.js
backend/node_modules/underscore/cjs/mixin.js
backend/node_modules/underscore/cjs/negate.js
backend/node_modules/underscore/cjs/noop.js
backend/node_modules/underscore/cjs/now.js
backend/node_modules/underscore/cjs/object.js
backend/node_modules/underscore/cjs/omit.js
backend/node_modules/underscore/cjs/once.js
backend/node_modules/underscore/cjs/pairs.js
backend/node_modules/underscore/cjs/partial.js
backend/node_modules/underscore/cjs/partition.js
backend/node_modules/underscore/cjs/pick.js
backend/node_modules/underscore/cjs/pipe.js
backend/node_modules/underscore/cjs/pluck.js
backend/node_modules/underscore/cjs/property.js
backend/node_modules/underscore/cjs/propertyOf.js
backend/node_modules/underscore/cjs/random.js
backend/node_modules/underscore/cjs/range.js
backend/node_modules/underscore/cjs/reduce.js
backend/node_modules/underscore/cjs/reduceRight.js
backend/node_modules/underscore/cjs/reject.js
backend/node_modules/underscore/cjs/rest.js
backend/node_modules/underscore/cjs/restArguments.js
backend/node_modules/underscore/cjs/result.js
backend/node_modules/underscore/cjs/sample.js
backend/node_modules/underscore/cjs/shuffle.js
backend/node_modules/underscore/cjs/size.js
backend/node_modules/underscore/cjs/some.js
backend/node_modules/underscore/cjs/sortBy.js
backend/node_modules/underscore/cjs/sortedIndex.js
backend/node_modules/underscore/cjs/tap.js
backend/node_modules/underscore/cjs/template.js
backend/node_modules/underscore/cjs/templateSettings.js
backend/node_modules/underscore/cjs/throttle.js
backend/node_modules/underscore/cjs/times.js
backend/node_modules/underscore/cjs/toArray.js
backend/node_modules/underscore/cjs/toPath.js
backend/node_modules/underscore/cjs/underscore-array-methods.js
backend/node_modules/underscore/cjs/underscore.js
backend/node_modules/underscore/cjs/unescape.js
backend/node_modules/underscore/cjs/union.js
backend/node_modules/underscore/cjs/uniq.js
backend/node_modules/underscore/cjs/uniqueId.js
backend/node_modules/underscore/cjs/unzip.js
backend/node_modules/underscore/cjs/values.js
backend/node_modules/underscore/cjs/where.js
backend/node_modules/underscore/cjs/without.js
backend/node_modules/underscore/cjs/wrap.js
backend/node_modules/underscore/cjs/zip.js
backend/node_modules/underscore/modules/.eslintrc
backend/node_modules/underscore/modules/_baseCreate.js
backend/node_modules/underscore/modules/_baseIteratee.js
backend/node_modules/underscore/modules/_cb.js
backend/node_modules/underscore/modules/_chainResult.js
backend/node_modules/underscore/modules/_collectNonEnumProps.js
backend/node_modules/underscore/modules/_createAssigner.js
backend/node_modules/underscore/modules/_createEscaper.js
backend/node_modules/underscore/modules/_createIndexFinder.js
backend/node_modules/underscore/modules/_createPredicateIndexFinder.js
backend/node_modules/underscore/modules/_createReduce.js
backend/node_modules/underscore/modules/_createSizePropertyCheck.js
backend/node_modules/underscore/modules/_deepGet.js
backend/node_modules/underscore/modules/_escapeMap.js
backend/node_modules/underscore/modules/_executeBound.js
backend/node_modules/underscore/modules/_flatten.js
backend/node_modules/underscore/modules/_getByteLength.js
backend/node_modules/underscore/modules/_getLength.js
backend/node_modules/underscore/modules/_group.js
backend/node_modules/underscore/modules/_has.js
backend/node_modules/underscore/modules/_hasObjectTag.js
backend/node_modules/underscore/modules/_isArrayLike.js
backend/node_modules/underscore/modules/_isBufferLike.js
backend/node_modules/underscore/modules/_keyInObj.js
backend/node_modules/underscore/modules/_methodFingerprint.js
backend/node_modules/underscore/modules/_optimizeCb.js
backend/node_modules/underscore/modules/_setup.js
backend/node_modules/underscore/modules/_shallowProperty.js
backend/node_modules/underscore/modules/_stringTagBug.js
backend/node_modules/underscore/modules/_tagTester.js
backend/node_modules/underscore/modules/_toBufferView.js
backend/node_modules/underscore/modules/_toPath.js
backend/node_modules/underscore/modules/_unescapeMap.js
backend/node_modules/underscore/modules/after.js
backend/node_modules/underscore/modules/allKeys.js
backend/node_modules/underscore/modules/before.js
backend/node_modules/underscore/modules/bind.js
backend/node_modules/underscore/modules/bindAll.js
backend/node_modules/underscore/modules/chain.js
backend/node_modules/underscore/modules/chunk.js
backend/node_modules/underscore/modules/clone.js
backend/node_modules/underscore/modules/compact.js
backend/node_modules/underscore/modules/compose.js
backend/node_modules/underscore/modules/constant.js
backend/node_modules/underscore/modules/contains.js
backend/node_modules/underscore/modules/countBy.js
backend/node_modules/underscore/modules/create.js
backend/node_modules/underscore/modules/debounce.js
backend/node_modules/underscore/modules/defaults.js
backend/node_modules/underscore/modules/defer.js
backend/node_modules/underscore/modules/delay.js
backend/node_modules/underscore/modules/difference.js
backend/node_modules/underscore/modules/each.js
backend/node_modules/underscore/modules/escape.js
backend/node_modules/underscore/modules/every.js
backend/node_modules/underscore/modules/extend.js
backend/node_modules/underscore/modules/extendOwn.js
backend/node_modules/underscore/modules/filter.js
backend/node_modules/underscore/modules/find.js
backend/node_modules/underscore/modules/findIndex.js
backend/node_modules/underscore/modules/findKey.js
backend/node_modules/underscore/modules/findLastIndex.js
backend/node_modules/underscore/modules/findWhere.js
backend/node_modules/underscore/modules/first.js
backend/node_modules/underscore/modules/flatten.js
backend/node_modules/underscore/modules/functions.js
backend/node_modules/underscore/modules/get.js
backend/node_modules/underscore/modules/groupBy.js
backend/node_modules/underscore/modules/has.js
backend/node_modules/underscore/modules/identity.js
backend/node_modules/underscore/modules/index-all.js
backend/node_modules/underscore/modules/index-default.js
backend/node_modules/underscore/modules/index.js
backend/node_modules/underscore/modules/indexBy.js
backend/node_modules/underscore/modules/indexOf.js
backend/node_modules/underscore/modules/initial.js
backend/node_modules/underscore/modules/intersection.js
backend/node_modules/underscore/modules/invert.js
backend/node_modules/underscore/modules/invoke.js
backend/node_modules/underscore/modules/isArguments.js
backend/node_modules/underscore/modules/isArray.js
backend/node_modules/underscore/modules/isArrayBuffer.js
backend/node_modules/underscore/modules/isBoolean.js
backend/node_modules/underscore/modules/isDataView.js
backend/node_modules/underscore/modules/isDate.js
backend/node_modules/underscore/modules/isElement.js
backend/node_modules/underscore/modules/isEmpty.js
backend/node_modules/underscore/modules/isEqual.js
backend/node_modules/underscore/modules/isError.js
backend/node_modules/underscore/modules/isFinite.js
backend/node_modules/underscore/modules/isFunction.js
backend/node_modules/underscore/modules/isMap.js
backend/node_modules/underscore/modules/isMatch.js
backend/node_modules/underscore/modules/isNaN.js
backend/node_modules/underscore/modules/isNull.js
backend/node_modules/underscore/modules/isNumber.js
backend/node_modules/underscore/modules/isObject.js
backend/node_modules/underscore/modules/isRegExp.js
backend/node_modules/underscore/modules/isSet.js
backend/node_modules/underscore/modules/isString.js
backend/node_modules/underscore/modules/isSymbol.js
backend/node_modules/underscore/modules/isTypedArray.js
backend/node_modules/underscore/modules/isUndefined.js
backend/node_modules/underscore/modules/isWeakMap.js
backend/node_modules/underscore/modules/isWeakSet.js
backend/node_modules/underscore/modules/iteratee.js
backend/node_modules/underscore/modules/keys.js
backend/node_modules/underscore/modules/last.js
backend/node_modules/underscore/modules/lastIndexOf.js
backend/node_modules/underscore/modules/map.js
backend/node_modules/underscore/modules/mapObject.js
backend/node_modules/underscore/modules/matcher.js
backend/node_modules/underscore/modules/max.js
backend/node_modules/underscore/modules/memoize.js
backend/node_modules/underscore/modules/min.js
backend/node_modules/underscore/modules/mixin.js
backend/node_modules/underscore/modules/negate.js
backend/node_modules/underscore/modules/noop.js
backend/node_modules/underscore/modules/now.js
backend/node_modules/underscore/modules/object.js
backend/node_modules/underscore/modules/omit.js
backend/node_modules/underscore/modules/once.js
backend/node_modules/underscore/modules/package.json
backend/node_modules/underscore/modules/pairs.js
backend/node_modules/underscore/modules/partial.js
backend/node_modules/underscore/modules/partition.js
backend/node_modules/underscore/modules/pick.js
backend/node_modules/underscore/modules/pluck.js
backend/node_modules/underscore/modules/property.js
backend/node_modules/underscore/modules/propertyOf.js
backend/node_modules/underscore/modules/random.js
backend/node_modules/underscore/modules/range.js
backend/node_modules/underscore/modules/reduce.js
backend/node_modules/underscore/modules/reduceRight.js
backend/node_modules/underscore/modules/reject.js
backend/node_modules/underscore/modules/rest.js
backend/node_modules/underscore/modules/restArguments.js
backend/node_modules/underscore/modules/result.js
backend/node_modules/underscore/modules/sample.js
backend/node_modules/underscore/modules/shuffle.js
backend/node_modules/underscore/modules/size.js
backend/node_modules/underscore/modules/some.js
backend/node_modules/underscore/modules/sortBy.js
backend/node_modules/underscore/modules/sortedIndex.js
backend/node_modules/underscore/modules/tap.js
backend/node_modules/underscore/modules/template.js
backend/node_modules/underscore/modules/templateSettings.js
backend/node_modules/underscore/modules/throttle.js
backend/node_modules/underscore/modules/times.js
backend/node_modules/underscore/modules/toArray.js
backend/node_modules/underscore/modules/toPath.js
backend/node_modules/underscore/modules/underscore-array-methods.js
backend/node_modules/underscore/modules/underscore.js
backend/node_modules/underscore/modules/unescape.js
backend/node_modules/underscore/modules/union.js
backend/node_modules/underscore/modules/uniq.js
backend/node_modules/underscore/modules/uniqueId.js
backend/node_modules/underscore/modules/unzip.js
backend/node_modules/underscore/modules/values.js
backend/node_modules/underscore/modules/where.js
backend/node_modules/underscore/modules/without.js
backend/node_modules/underscore/modules/wrap.js
backend/node_modules/underscore/modules/zip.js
backend/node_modules/underscore/package.json
backend/node_modules/underscore/underscore-esm-min.js
backend/node_modules/underscore/underscore-esm-min.js.map
backend/node_modules/underscore/underscore-esm.js
backend/node_modules/underscore/underscore-esm.js.map
backend/node_modules/underscore/underscore-min.js
backend/node_modules/underscore/underscore-min.js.map
backend/node_modules/underscore/underscore-node-f.cjs
backend/node_modules/underscore/underscore-node-f.cjs.map
backend/node_modules/underscore/underscore-node.cjs
backend/node_modules/underscore/underscore-node.cjs.map
backend/node_modules/underscore/underscore-node.mjs
backend/node_modules/underscore/underscore-node.mjs.map
backend/node_modules/underscore/underscore-umd-min.js
backend/node_modules/underscore/underscore-umd-min.js.map
backend/node_modules/underscore/underscore-umd.js
backend/node_modules/underscore/underscore-umd.js.map
backend/node_modules/underscore/underscore.js
```

### undici-types — 48 files

**KEEP**. Purpose: npm package undici-types (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/undici-types/LICENSE
backend/node_modules/undici-types/README.md
backend/node_modules/undici-types/agent.d.ts
backend/node_modules/undici-types/api.d.ts
backend/node_modules/undici-types/balanced-pool.d.ts
backend/node_modules/undici-types/cache-interceptor.d.ts
backend/node_modules/undici-types/cache.d.ts
backend/node_modules/undici-types/client-stats.d.ts
backend/node_modules/undici-types/client.d.ts
backend/node_modules/undici-types/connector.d.ts
backend/node_modules/undici-types/content-type.d.ts
backend/node_modules/undici-types/cookies.d.ts
backend/node_modules/undici-types/diagnostics-channel.d.ts
backend/node_modules/undici-types/dispatcher.d.ts
backend/node_modules/undici-types/dispatcher1-wrapper.d.ts
backend/node_modules/undici-types/env-http-proxy-agent.d.ts
backend/node_modules/undici-types/errors.d.ts
backend/node_modules/undici-types/eventsource.d.ts
backend/node_modules/undici-types/fetch.d.ts
backend/node_modules/undici-types/formdata.d.ts
backend/node_modules/undici-types/global-dispatcher.d.ts
backend/node_modules/undici-types/global-origin.d.ts
backend/node_modules/undici-types/h2c-client.d.ts
backend/node_modules/undici-types/handlers.d.ts
backend/node_modules/undici-types/header.d.ts
backend/node_modules/undici-types/index.d.ts
backend/node_modules/undici-types/interceptors.d.ts
backend/node_modules/undici-types/mock-agent.d.ts
backend/node_modules/undici-types/mock-call-history.d.ts
backend/node_modules/undici-types/mock-client.d.ts
backend/node_modules/undici-types/mock-errors.d.ts
backend/node_modules/undici-types/mock-interceptor.d.ts
backend/node_modules/undici-types/mock-pool.d.ts
backend/node_modules/undici-types/package.json
backend/node_modules/undici-types/patch.d.ts
backend/node_modules/undici-types/pool-stats.d.ts
backend/node_modules/undici-types/pool.d.ts
backend/node_modules/undici-types/proxy-agent.d.ts
backend/node_modules/undici-types/readable.d.ts
backend/node_modules/undici-types/retry-agent.d.ts
backend/node_modules/undici-types/retry-handler.d.ts
backend/node_modules/undici-types/round-robin-pool.d.ts
backend/node_modules/undici-types/snapshot-agent.d.ts
backend/node_modules/undici-types/socks5-proxy-agent.d.ts
backend/node_modules/undici-types/util.d.ts
backend/node_modules/undici-types/utility.d.ts
backend/node_modules/undici-types/webidl.d.ts
backend/node_modules/undici-types/websocket.d.ts
```

### unpipe — 5 files

**KEEP**. Purpose: npm package unpipe (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/unpipe/HISTORY.md
backend/node_modules/unpipe/LICENSE
backend/node_modules/unpipe/README.md
backend/node_modules/unpipe/index.js
backend/node_modules/unpipe/package.json
```

### uuid — 66 files

**KEEP**. Purpose: npm package uuid (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/uuid/CHANGELOG.md
backend/node_modules/uuid/CONTRIBUTING.md
backend/node_modules/uuid/LICENSE.md
backend/node_modules/uuid/README.md
backend/node_modules/uuid/dist/bin/uuid
backend/node_modules/uuid/dist/esm-browser/index.js
backend/node_modules/uuid/dist/esm-browser/md5.js
backend/node_modules/uuid/dist/esm-browser/nil.js
backend/node_modules/uuid/dist/esm-browser/parse.js
backend/node_modules/uuid/dist/esm-browser/regex.js
backend/node_modules/uuid/dist/esm-browser/rng.js
backend/node_modules/uuid/dist/esm-browser/sha1.js
backend/node_modules/uuid/dist/esm-browser/stringify.js
backend/node_modules/uuid/dist/esm-browser/v1.js
backend/node_modules/uuid/dist/esm-browser/v3.js
backend/node_modules/uuid/dist/esm-browser/v35.js
backend/node_modules/uuid/dist/esm-browser/v4.js
backend/node_modules/uuid/dist/esm-browser/v5.js
backend/node_modules/uuid/dist/esm-browser/validate.js
backend/node_modules/uuid/dist/esm-browser/version.js
backend/node_modules/uuid/dist/esm-node/index.js
backend/node_modules/uuid/dist/esm-node/md5.js
backend/node_modules/uuid/dist/esm-node/nil.js
backend/node_modules/uuid/dist/esm-node/parse.js
backend/node_modules/uuid/dist/esm-node/regex.js
backend/node_modules/uuid/dist/esm-node/rng.js
backend/node_modules/uuid/dist/esm-node/sha1.js
backend/node_modules/uuid/dist/esm-node/stringify.js
backend/node_modules/uuid/dist/esm-node/v1.js
backend/node_modules/uuid/dist/esm-node/v3.js
backend/node_modules/uuid/dist/esm-node/v35.js
backend/node_modules/uuid/dist/esm-node/v4.js
backend/node_modules/uuid/dist/esm-node/v5.js
backend/node_modules/uuid/dist/esm-node/validate.js
backend/node_modules/uuid/dist/esm-node/version.js
backend/node_modules/uuid/dist/index.js
backend/node_modules/uuid/dist/md5-browser.js
backend/node_modules/uuid/dist/md5.js
backend/node_modules/uuid/dist/nil.js
backend/node_modules/uuid/dist/parse.js
backend/node_modules/uuid/dist/regex.js
backend/node_modules/uuid/dist/rng-browser.js
backend/node_modules/uuid/dist/rng.js
backend/node_modules/uuid/dist/sha1-browser.js
backend/node_modules/uuid/dist/sha1.js
backend/node_modules/uuid/dist/stringify.js
backend/node_modules/uuid/dist/umd/uuid.min.js
backend/node_modules/uuid/dist/umd/uuidNIL.min.js
backend/node_modules/uuid/dist/umd/uuidParse.min.js
backend/node_modules/uuid/dist/umd/uuidStringify.min.js
backend/node_modules/uuid/dist/umd/uuidValidate.min.js
backend/node_modules/uuid/dist/umd/uuidVersion.min.js
backend/node_modules/uuid/dist/umd/uuidv1.min.js
backend/node_modules/uuid/dist/umd/uuidv3.min.js
backend/node_modules/uuid/dist/umd/uuidv4.min.js
backend/node_modules/uuid/dist/umd/uuidv5.min.js
backend/node_modules/uuid/dist/uuid-bin.js
backend/node_modules/uuid/dist/v1.js
backend/node_modules/uuid/dist/v3.js
backend/node_modules/uuid/dist/v35.js
backend/node_modules/uuid/dist/v4.js
backend/node_modules/uuid/dist/v5.js
backend/node_modules/uuid/dist/validate.js
backend/node_modules/uuid/dist/version.js
backend/node_modules/uuid/package.json
backend/node_modules/uuid/wrapper.mjs
```

### validator — 233 files

**KEEP**. Purpose: npm package validator (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/validator/LICENSE
backend/node_modules/validator/README.md
backend/node_modules/validator/es/index.js
backend/node_modules/validator/es/lib/alpha.js
backend/node_modules/validator/es/lib/blacklist.js
backend/node_modules/validator/es/lib/contains.js
backend/node_modules/validator/es/lib/equals.js
backend/node_modules/validator/es/lib/escape.js
backend/node_modules/validator/es/lib/isAbaRouting.js
backend/node_modules/validator/es/lib/isAfter.js
backend/node_modules/validator/es/lib/isAlpha.js
backend/node_modules/validator/es/lib/isAlphanumeric.js
backend/node_modules/validator/es/lib/isAscii.js
backend/node_modules/validator/es/lib/isBIC.js
backend/node_modules/validator/es/lib/isBase32.js
backend/node_modules/validator/es/lib/isBase58.js
backend/node_modules/validator/es/lib/isBase64.js
backend/node_modules/validator/es/lib/isBefore.js
backend/node_modules/validator/es/lib/isBoolean.js
backend/node_modules/validator/es/lib/isBtcAddress.js
backend/node_modules/validator/es/lib/isByteLength.js
backend/node_modules/validator/es/lib/isCreditCard.js
backend/node_modules/validator/es/lib/isCurrency.js
backend/node_modules/validator/es/lib/isDataURI.js
backend/node_modules/validator/es/lib/isDate.js
backend/node_modules/validator/es/lib/isDecimal.js
backend/node_modules/validator/es/lib/isDivisibleBy.js
backend/node_modules/validator/es/lib/isEAN.js
backend/node_modules/validator/es/lib/isEmail.js
backend/node_modules/validator/es/lib/isEmpty.js
backend/node_modules/validator/es/lib/isEthereumAddress.js
backend/node_modules/validator/es/lib/isFQDN.js
backend/node_modules/validator/es/lib/isFloat.js
backend/node_modules/validator/es/lib/isFullWidth.js
backend/node_modules/validator/es/lib/isHSL.js
backend/node_modules/validator/es/lib/isHalfWidth.js
backend/node_modules/validator/es/lib/isHash.js
backend/node_modules/validator/es/lib/isHexColor.js
backend/node_modules/validator/es/lib/isHexadecimal.js
backend/node_modules/validator/es/lib/isIBAN.js
backend/node_modules/validator/es/lib/isIMEI.js
backend/node_modules/validator/es/lib/isIP.js
backend/node_modules/validator/es/lib/isIPRange.js
backend/node_modules/validator/es/lib/isISBN.js
backend/node_modules/validator/es/lib/isISIN.js
backend/node_modules/validator/es/lib/isISO15924.js
backend/node_modules/validator/es/lib/isISO31661Alpha2.js
backend/node_modules/validator/es/lib/isISO31661Alpha3.js
backend/node_modules/validator/es/lib/isISO31661Numeric.js
backend/node_modules/validator/es/lib/isISO4217.js
backend/node_modules/validator/es/lib/isISO6346.js
backend/node_modules/validator/es/lib/isISO6391.js
backend/node_modules/validator/es/lib/isISO8601.js
backend/node_modules/validator/es/lib/isISRC.js
backend/node_modules/validator/es/lib/isISSN.js
backend/node_modules/validator/es/lib/isIdentityCard.js
backend/node_modules/validator/es/lib/isIn.js
backend/node_modules/validator/es/lib/isInt.js
backend/node_modules/validator/es/lib/isJSON.js
backend/node_modules/validator/es/lib/isJWT.js
backend/node_modules/validator/es/lib/isLatLong.js
backend/node_modules/validator/es/lib/isLength.js
backend/node_modules/validator/es/lib/isLicensePlate.js
backend/node_modules/validator/es/lib/isLocale.js
backend/node_modules/validator/es/lib/isLowercase.js
backend/node_modules/validator/es/lib/isLuhnNumber.js
backend/node_modules/validator/es/lib/isMACAddress.js
backend/node_modules/validator/es/lib/isMD5.js
backend/node_modules/validator/es/lib/isMagnetURI.js
backend/node_modules/validator/es/lib/isMailtoURI.js
backend/node_modules/validator/es/lib/isMimeType.js
backend/node_modules/validator/es/lib/isMobilePhone.js
backend/node_modules/validator/es/lib/isMongoId.js
backend/node_modules/validator/es/lib/isMultibyte.js
backend/node_modules/validator/es/lib/isNumeric.js
backend/node_modules/validator/es/lib/isOctal.js
backend/node_modules/validator/es/lib/isPassportNumber.js
backend/node_modules/validator/es/lib/isPort.js
backend/node_modules/validator/es/lib/isPostalCode.js
backend/node_modules/validator/es/lib/isRFC3339.js
backend/node_modules/validator/es/lib/isRgbColor.js
backend/node_modules/validator/es/lib/isSemVer.js
backend/node_modules/validator/es/lib/isSlug.js
backend/node_modules/validator/es/lib/isStrongPassword.js
backend/node_modules/validator/es/lib/isSurrogatePair.js
backend/node_modules/validator/es/lib/isTaxID.js
backend/node_modules/validator/es/lib/isTime.js
backend/node_modules/validator/es/lib/isULID.js
backend/node_modules/validator/es/lib/isURL.js
backend/node_modules/validator/es/lib/isUUID.js
backend/node_modules/validator/es/lib/isUppercase.js
backend/node_modules/validator/es/lib/isVAT.js
backend/node_modules/validator/es/lib/isVariableWidth.js
backend/node_modules/validator/es/lib/isWhitelisted.js
backend/node_modules/validator/es/lib/ltrim.js
backend/node_modules/validator/es/lib/matches.js
backend/node_modules/validator/es/lib/normalizeEmail.js
backend/node_modules/validator/es/lib/rtrim.js
backend/node_modules/validator/es/lib/stripLow.js
backend/node_modules/validator/es/lib/toBoolean.js
backend/node_modules/validator/es/lib/toDate.js
backend/node_modules/validator/es/lib/toFloat.js
backend/node_modules/validator/es/lib/toInt.js
backend/node_modules/validator/es/lib/trim.js
backend/node_modules/validator/es/lib/unescape.js
backend/node_modules/validator/es/lib/util/algorithms.js
backend/node_modules/validator/es/lib/util/assertString.js
backend/node_modules/validator/es/lib/util/checkHost.js
backend/node_modules/validator/es/lib/util/includesArray.js
backend/node_modules/validator/es/lib/util/includesString.js
backend/node_modules/validator/es/lib/util/merge.js
backend/node_modules/validator/es/lib/util/multilineRegex.js
backend/node_modules/validator/es/lib/util/nullUndefinedCheck.js
backend/node_modules/validator/es/lib/util/toString.js
backend/node_modules/validator/es/lib/util/typeOf.js
backend/node_modules/validator/es/lib/whitelist.js
backend/node_modules/validator/index.js
backend/node_modules/validator/lib/alpha.js
backend/node_modules/validator/lib/blacklist.js
backend/node_modules/validator/lib/contains.js
backend/node_modules/validator/lib/equals.js
backend/node_modules/validator/lib/escape.js
backend/node_modules/validator/lib/isAbaRouting.js
backend/node_modules/validator/lib/isAfter.js
backend/node_modules/validator/lib/isAlpha.js
backend/node_modules/validator/lib/isAlphanumeric.js
backend/node_modules/validator/lib/isAscii.js
backend/node_modules/validator/lib/isBIC.js
backend/node_modules/validator/lib/isBase32.js
backend/node_modules/validator/lib/isBase58.js
backend/node_modules/validator/lib/isBase64.js
backend/node_modules/validator/lib/isBefore.js
backend/node_modules/validator/lib/isBoolean.js
backend/node_modules/validator/lib/isBtcAddress.js
backend/node_modules/validator/lib/isByteLength.js
backend/node_modules/validator/lib/isCreditCard.js
backend/node_modules/validator/lib/isCurrency.js
backend/node_modules/validator/lib/isDataURI.js
backend/node_modules/validator/lib/isDate.js
backend/node_modules/validator/lib/isDecimal.js
backend/node_modules/validator/lib/isDivisibleBy.js
backend/node_modules/validator/lib/isEAN.js
backend/node_modules/validator/lib/isEmail.js
backend/node_modules/validator/lib/isEmpty.js
backend/node_modules/validator/lib/isEthereumAddress.js
backend/node_modules/validator/lib/isFQDN.js
backend/node_modules/validator/lib/isFloat.js
backend/node_modules/validator/lib/isFullWidth.js
backend/node_modules/validator/lib/isHSL.js
backend/node_modules/validator/lib/isHalfWidth.js
backend/node_modules/validator/lib/isHash.js
backend/node_modules/validator/lib/isHexColor.js
backend/node_modules/validator/lib/isHexadecimal.js
backend/node_modules/validator/lib/isIBAN.js
backend/node_modules/validator/lib/isIMEI.js
backend/node_modules/validator/lib/isIP.js
backend/node_modules/validator/lib/isIPRange.js
backend/node_modules/validator/lib/isISBN.js
backend/node_modules/validator/lib/isISIN.js
backend/node_modules/validator/lib/isISO15924.js
backend/node_modules/validator/lib/isISO31661Alpha2.js
backend/node_modules/validator/lib/isISO31661Alpha3.js
backend/node_modules/validator/lib/isISO31661Numeric.js
backend/node_modules/validator/lib/isISO4217.js
backend/node_modules/validator/lib/isISO6346.js
backend/node_modules/validator/lib/isISO6391.js
backend/node_modules/validator/lib/isISO8601.js
backend/node_modules/validator/lib/isISRC.js
backend/node_modules/validator/lib/isISSN.js
backend/node_modules/validator/lib/isIdentityCard.js
backend/node_modules/validator/lib/isIn.js
backend/node_modules/validator/lib/isInt.js
backend/node_modules/validator/lib/isJSON.js
backend/node_modules/validator/lib/isJWT.js
backend/node_modules/validator/lib/isLatLong.js
backend/node_modules/validator/lib/isLength.js
backend/node_modules/validator/lib/isLicensePlate.js
backend/node_modules/validator/lib/isLocale.js
backend/node_modules/validator/lib/isLowercase.js
backend/node_modules/validator/lib/isLuhnNumber.js
backend/node_modules/validator/lib/isMACAddress.js
backend/node_modules/validator/lib/isMD5.js
backend/node_modules/validator/lib/isMagnetURI.js
backend/node_modules/validator/lib/isMailtoURI.js
backend/node_modules/validator/lib/isMimeType.js
backend/node_modules/validator/lib/isMobilePhone.js
backend/node_modules/validator/lib/isMongoId.js
backend/node_modules/validator/lib/isMultibyte.js
backend/node_modules/validator/lib/isNumeric.js
backend/node_modules/validator/lib/isOctal.js
backend/node_modules/validator/lib/isPassportNumber.js
backend/node_modules/validator/lib/isPort.js
backend/node_modules/validator/lib/isPostalCode.js
backend/node_modules/validator/lib/isRFC3339.js
backend/node_modules/validator/lib/isRgbColor.js
backend/node_modules/validator/lib/isSemVer.js
backend/node_modules/validator/lib/isSlug.js
backend/node_modules/validator/lib/isStrongPassword.js
backend/node_modules/validator/lib/isSurrogatePair.js
backend/node_modules/validator/lib/isTaxID.js
backend/node_modules/validator/lib/isTime.js
backend/node_modules/validator/lib/isULID.js
backend/node_modules/validator/lib/isURL.js
backend/node_modules/validator/lib/isUUID.js
backend/node_modules/validator/lib/isUppercase.js
backend/node_modules/validator/lib/isVAT.js
backend/node_modules/validator/lib/isVariableWidth.js
backend/node_modules/validator/lib/isWhitelisted.js
backend/node_modules/validator/lib/ltrim.js
backend/node_modules/validator/lib/matches.js
backend/node_modules/validator/lib/normalizeEmail.js
backend/node_modules/validator/lib/rtrim.js
backend/node_modules/validator/lib/stripLow.js
backend/node_modules/validator/lib/toBoolean.js
backend/node_modules/validator/lib/toDate.js
backend/node_modules/validator/lib/toFloat.js
backend/node_modules/validator/lib/toInt.js
backend/node_modules/validator/lib/trim.js
backend/node_modules/validator/lib/unescape.js
backend/node_modules/validator/lib/util/algorithms.js
backend/node_modules/validator/lib/util/assertString.js
backend/node_modules/validator/lib/util/checkHost.js
backend/node_modules/validator/lib/util/includesArray.js
backend/node_modules/validator/lib/util/includesString.js
backend/node_modules/validator/lib/util/merge.js
backend/node_modules/validator/lib/util/multilineRegex.js
backend/node_modules/validator/lib/util/nullUndefinedCheck.js
backend/node_modules/validator/lib/util/toString.js
backend/node_modules/validator/lib/util/typeOf.js
backend/node_modules/validator/lib/whitelist.js
backend/node_modules/validator/package.json
backend/node_modules/validator/validator.js
backend/node_modules/validator/validator.min.js
```

### vary — 5 files

**KEEP**. Purpose: npm package vary (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/vary/HISTORY.md
backend/node_modules/vary/LICENSE
backend/node_modules/vary/README.md
backend/node_modules/vary/index.js
backend/node_modules/vary/package.json
```

### wkx — 20 files

**KEEP**. Purpose: npm package wkx (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/wkx/LICENSE.txt
backend/node_modules/wkx/README.md
backend/node_modules/wkx/dist/wkx.js
backend/node_modules/wkx/dist/wkx.min.js
backend/node_modules/wkx/lib/binaryreader.js
backend/node_modules/wkx/lib/binarywriter.js
backend/node_modules/wkx/lib/geometry.js
backend/node_modules/wkx/lib/geometrycollection.js
backend/node_modules/wkx/lib/linestring.js
backend/node_modules/wkx/lib/multilinestring.js
backend/node_modules/wkx/lib/multipoint.js
backend/node_modules/wkx/lib/multipolygon.js
backend/node_modules/wkx/lib/point.js
backend/node_modules/wkx/lib/polygon.js
backend/node_modules/wkx/lib/types.js
backend/node_modules/wkx/lib/wktparser.js
backend/node_modules/wkx/lib/wkx.d.ts
backend/node_modules/wkx/lib/wkx.js
backend/node_modules/wkx/lib/zigzag.js
backend/node_modules/wkx/package.json
```

### wrappy — 4 files

**KEEP**. Purpose: npm package wrappy (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/wrappy/LICENSE
backend/node_modules/wrappy/README.md
backend/node_modules/wrappy/package.json
backend/node_modules/wrappy/wrappy.js
```

### xtend — 7 files

**KEEP**. Purpose: npm package xtend (sources/assets/licences/transitive dependencies). Owner/consumer: `backend/package.json` / `backend/package-lock.json` dependency tree; package source/runtime integrity not tested.

```text
backend/node_modules/xtend/.jshintrc
backend/node_modules/xtend/LICENSE
backend/node_modules/xtend/README.md
backend/node_modules/xtend/immutable.js
backend/node_modules/xtend/mutable.js
backend/node_modules/xtend/package.json
backend/node_modules/xtend/test.js
```

## Final Scope / Git / Remaining Issues

UPDATED FILES — this task:

```text
 M backend/src/services/coopTopicExam.service.js
 M backend/src/services/superAdmin.service.js
 M HANDOFF_fitm-intern.md
?? backend/BACKEND_CLEANUP_AUDIT.md
```

No file or directory deleted. Full Git status includes unchanged Frontend baseline: before **2M/3D/1U**, after **5M/3D/2U** when including this task. Baseline Frontend report/import changes/deleted legacy modules remain owned by previous task. No Index/Commit/Push/Reset/Stash/Clean action.

RULES APPLIED: AGENTS.md / fitm-intern-workflow / current Backend-only authorization. Preserve all API/Auth/RBAC/Models/Associations/PostgreSQL Integrity/Seeder contracts and private user data.

NOT MODIFIED: Frontend (including dist and prior cleanup report), README, Docker/Compose, Root Config, AGENTS/Skill, Environment/Secrets/Vault, Package files/lock/dependencies, Database/Schema/SQL/Models/Account data/Stored Files. Handoff updated only to record actual work.

TESTS: **NOT RUN — USER-OWNED TESTING**. No Tests/Build/Lint/Typecheck/Syntax/Browser/Health/API/Database/CLI execution or automated runtime validation. Git Diff/content/status review only.

PENDING DECISIONS / REMAINING ISSUES: retirement of three historical cleanup scripts and their pending file-step continuity; review of four manual/preview SQL files and two stale Prepared READMEs; original immutable-history retention policy remains pending. No tool-permission blocker encountered for authorized Source work. Private receipts/Storage/Database were not accessed to settle retirement.

NEXT TASK: ผู้ใช้ตรวจ Login/Unified/Google/Session/RBAC, CO-09 schedule/review/documents, Admin account/settings/permissions และ workflow regression ตาม Manual Acceptance เดิม. ตรวจเฉพาะผลจริงแล้วมอบหมาย Confirmed Bugs; ไม่เริ่ม DB cleanup/SQL/Provisioning/retirement policy เอง.

Final Source/Git Review — 22 November 2026 (Asia/Bangkok):

- อ่าน Diff ของสอง Services แล้ว มีเฉพาะ Named Require Bindings ที่ระบุ; Module load และ Function/Export bodies คงเดิม.
- อ่าน Handoff Diff แล้ว เพิ่ม Current section รอบนี้และเปลี่ยนหัวข้อ Current เดิมเป็น Previous โดยรักษาเนื้อหาประวัติเดิม.
- `git diff --name-status` / `git status --short --untracked-files=all`: ตรงกับ Baseline Frontend เดิมและไฟล์รอบนี้ 4 Paths; ไม่มีการลบ/Rename รอบนี้หรือเปลี่ยนไฟล์นอก Backend/Handoff.
- อ่านรายงานและ Handoff กลับด้วย UTF-8 แล้วเนื้อหาภาษาไทยแสดงถูกต้อง. ไม่รัน Lint/Syntax/Typecheck/Test/Build/Health/Database validation แทนการอ่าน Diff.
