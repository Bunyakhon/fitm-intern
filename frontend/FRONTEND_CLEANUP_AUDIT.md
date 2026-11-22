# Frontend File Audit & Safe Cleanup — FITM-INTERN

## CURRENT UPDATE — Remaining Frontend Source Issues Closed — 22 November 2026

**SOURCE CLEANUP COMPLETE — MANUAL TESTING PENDING.** ส่วนนี้แทนสถานะค้างของสามประเด็นที่มอบหมายในรอบปิดงาน: Broken Search Links, Job Matching Explanation และ Source/Build separation. Inventory/ผล Audit รอบแรกด้านล่างเป็น Baseline/ประวัติ ไม่ใช่ผล Runtime ใหม่. งาน Backend Cleanup จากรอบล่าสุดคงเดิมทั้งหมด.

**UPDATED FILES — รอบนี้แก้ 7 Paths ที่มีอยู่แล้ว; เพิ่ม 0 / ลบ 0:**

- `frontend/index.html` — แก้ Search navigation และ All jobs link.
- `frontend/src/recruit_student/recruit_student.html` — แก้ Search navigation.
- `frontend/src/pages/student_coop.js` — เปิด Job Search panel จาก Fixed Fragment หลังตรวจบัญชี/Session เดิมสำเร็จ และส่งต่อ Fixed Login Intent เมื่อยังไม่เข้าสู่ระบบ.
- `frontend/src/auth/loginSession.js` — หลังตรวจ Backend role/actor/redirect/JWT และบันทึก Session ตามเดิมแล้ว เพิ่ม Fragment ให้เฉพาะ Student ที่มี Fixed Intent.
- `frontend/src/pages/login.js` — แสดงคำแนะนำสำหรับเส้นทางค้นหาประกาศใน Login Message เดิม; ไม่เพิ่ม Role Selector.
- `frontend/FRONTEND_CLEANUP_AUDIT.md` — อัปเดตรายงานเดิมนี้ ไม่มีรายงานซ้ำ.
- `HANDOFF_fitm-intern.md` — บันทึก Frontend รอบแรก, Backend ล่าสุด และการปิด Source รอบนี้ โดยรักษาประวัติเดิม.

### BROKEN LINKS — Source Changes Complete

Local ไม่มี `frontend/search_company.html`; Existing Job Browser อยู่ใน Student Dashboard เมนู `panel-job-matching` มี Search/Filters/Pagination/Company details จริง และใช้ `GET /api/job-matches/me/jobs` ที่ Backend บังคับ Student actor/JWT เดิม. จึงใช้หน้าที่มีอยู่ ไม่สร้าง Public Search API หรือ Hardcoded Results page.

| จุดเดิม | ปลายทางใหม่ | ผู้ใช้/พฤติกรรมตาม Source |
| --- | --- | --- |
| `frontend/index.html:41` — ค้นหาสถานประกอบการ | `/src/student_coop/student_coop.html#panel-job-matching` | Student สหกิจที่ผ่าน Live Account/Session guard เปิด Search panel เดิม |
| `frontend/index.html:125` — ดูตำแหน่งงานทั้งหมด | `/src/student_coop/student_coop.html#panel-job-matching` | เปิด Job Browser ที่มีบริษัท/ตำแหน่ง/ทักษะ/สายงาน/จังหวัดและ Pagination เดิม |
| `frontend/src/recruit_student/recruit_student.html:26` — ค้นหาสถานประกอบการ | `/src/student_coop/student_coop.html#panel-job-matching` | ใช้สิทธิ์และ Navigation แบบเดียวกัน ไม่เปิดข้อมูล Protected ให้ผู้ใช้ทั่วไป |

- Guest/Expired Student Session: Existing Dashboard guard ส่งไป `/login.html?next=student-job-search`. หน้า Login แจ้งว่าต้องใช้บัญชีนักศึกษาสหกิจศึกษาและบทบาทอื่นยังเข้าพื้นที่งานตามสิทธิ์เดิม.
- Email/Password และ Google ใช้ `acceptLoginSession` เดิมร่วมกัน. หลัง Backend ยืนยันบัญชีจริงและ Frontend ตรวจ Actor/Role/Redirect/JWT ตามเดิมแล้ว เฉพาะ `role=student` พร้อม `next=student-job-search` จึงได้ Dashboard URL เดิมต่อท้าย `#panel-job-matching`. ไม่มี URL จาก Query ถูกใช้เป็นปลายทาง; ค่า `next` อื่นไม่มีผล.
- Teacher/Head/Staff/Admin ยังคงปลายทางของ Role เดิม; Forced Teacher First Password Change ไม่ถูกเปลี่ยนด้วย Search Intent. ไม่ใช้ Frontend Intent หรือ Token shape เป็นหลักฐานสิทธิ์แทน Backend.
- Dashboard รอ `checkAuthentication()` สำเร็จและ Token เดิมยังตรง/ยังไม่ Logout แล้วคลิก Sidebar button เดิม จึงรักษา `canOpenStudentPanel`, API guards และ Shared Draft Confirmation. Consume เฉพาะ Fragment ที่รู้จักด้วย `history.replaceState` เพื่อไม่สั่งเปลี่ยน Panel ซ้ำเมื่อ BFCache/Retry. Network error ใช้ Shared Retry เดิมและยังไม่เปิด Search โดยอาศัย Cache.
- Source HTML ทั้งสามจุดไม่มี `search_company.html` แล้ว และปลายทางมี Source/Build Input ปัจจุบัน. นี่คือ Source/Reference evidence; การคลิกจริง/Network/Browser ยังรอผู้ใช้ตรวจ.

### JOB MATCHING — KEEP, REVIEW Closed

**`frontend/src/pages/jobMatchingExplanation.js`: KEEP.** มีหลักฐานเจาะจงจาก Handoff หัวข้อ “Top 10 / Development Publication / Recommendation UI — 8 November 2026”: ข้อ `UX/UI / Technical Noise` ระบุให้เอาสูตร/Raw Input/รายละเอียดเทคนิคออกจาก UI ทั่วไป แต่ **คง Backend Explanation metadata และ Technical renderer เดิมไว้ โดยหน้าไม่ Import**; รายการ Files Changed ระบุให้รักษา Technical renderer เดิมด้วย. จึงเป็นการแยก UI โดยตั้งใจ ไม่ใช่ Source ที่อนุญาตให้ทิ้ง.

Source ปัจจุบันตรงกับข้อตกลง: `student_coop.js` Import Summary/Card renderer จาก `studentJobRecommendations.js`; `jobMatchingExplanation.js` ไม่มี Runtime/Dynamic caller ที่พบ แต่เก็บ Detailed Analysis/Source Inputs/Exact Skill Evidence/Algorithm Limitations ตามเจตนาเดิม. Backend ยังสร้าง `matching_analysis` และ `explanation` ผ่าน `describeAnalysis`/`explainJob`; CSS ของ Detailed renderer ยังอยู่. Renderer สองตัวต่างพฤติกรรม จึงไม่รวม/Import กลับสู่ UI ทั่วไปหรือเปลี่ยน API/Score/Ranking. คำเตือนคะแนนไม่ใช่โอกาสได้งาน/ผลตรวจคุณสมบัติและระดับทักษะไม่ใช้เป็น Weight ใน Summary ปัจจุบันคงเดิม. **ไม่มี Source deletion หรือ UX expansion สำหรับประเด็นนี้.**

### DIST / BUILD — Source Ready — Build Pending User Deployment

ตรวจ Source `frontend/src/teacher_coop/first_password_change.html`: ใช้ Branding/Main styles/Teacher Password module เดิม. `frontend/vite.config.js:16` มี `teacherFirstPassword` Input ชี้ไฟล์นี้แล้ว. ไม่จำเป็นต้องแก้ Source/Vite config เพิ่ม.

ผู้ใช้ยืนยันรอบนี้ว่าไม่ต้องยุ่ง `frontend/dist/` ระหว่างพัฒนา: **ไม่ลบ/แก้ dist, ไม่ Build และไม่รัน vite preview**. ไม่อ้างว่าหน้า First Password Change มีใน dist แล้ว; Generated snapshot เก่ายังคงเดิม. ก่อน Deploy ผู้ใช้รันเอง:

```sh
cd frontend && npm run build
```

### LOGIN CLEANUP / BASELINE / SCOPE

Static Source references ไม่พบ Import/Script ที่ชี้ `teacherLogin.js`, `departmentHeadLogin.js`, `staffLogin.js` ที่ลบในรอบแรก. คง Redirect HTML ทั้งสาม/`legacyLogin.js`, Unified Login/Google/Session Storage/RBAC/Remember Me/First Password flow. ไม่มีการแก้ Header/Logo/Branding/CSS/Responsive layout.

Baseline รอบนี้ **5 Modified / 3 Deleted / 2 Untracked**; หลังงาน **10 Modified / 3 Deleted / 2 Untracked**. เพิ่ม Modified tracked files 5 Paths; Handoff และ Untracked Frontend Report แก้ต่อจาก Baseline ที่มีอยู่. Deleted 3 Paths ยังเป็นงาน Frontend รอบแรก ไม่ใช่การลบรอบนี้. Backend Services/Backend Report, Frontend Import cleanup เดิม และ Secrets/Package/Tests/Dist คงเดิม. ไม่ Commit/Push/Reset/Clean/Stash.

### TESTS / MANUAL ACCEPTANCE / FINAL STATUS

**Tests: NOT RUN — USER-OWNED TESTING.** Source/File/Git/References reads เท่านั้น; ไม่ Tests/Browser/API/DB/Build/Lint/Typecheck/Syntax/Health Checks และไม่มีผล Runtime/Manual Acceptance ใหม่.

ผู้ใช้ควรตรวจเอง:

1. คลิกทั้งสามลิงก์เมื่อเป็น Guest และเมื่อมี Student Co-op Session; Login กลับมาที่ Job Search panel, Search/Filter/Pagination/Contact/Empty/Error/Retry ใช้ Flow เดิม.
2. Email/Password/Google Login ของ Student และทุกบทบาท; Teacher/Head/Staff/Admin คง Dashboard เดิม ไม่มี Role Selector; `next` ที่ไม่ใช่ Fixed Intent ไม่มีผลต่อปลายทาง.
3. Google disabled ยังคงปุ่ม/Toast และไม่โหลด GIS/Challenge/Login; เมื่อ Enabled ตรวจ Provider callback/Cancel/Error/สำเร็จจริงโดยผู้ใช้.
4. Token expiry, Remember Me, Logout, cross-tab revocation, Network Retry และ BFCache; Pending/Unsaved Profile/Project Draft ยังใช้ Shared Confirmation/Preservation เดิม.
5. Matching Summary/Skill Chips/ข้อจำกัดคะแนน/Resume และ CO-op request actions คงเดิม; Detailed renderer ถูกเก็บแต่ไม่ปรากฏเพิ่มใน UI ปกติ.
6. Teacher First Password Change ผ่านปลายทางเดิมและหลังผู้ใช้ Build/Deploy เอง; ตรวจ Responsive 1280/390/320px. ไม่ใช้ dist เก่าเป็นหลักฐานว่า Source ใหม่ถูก Deploy แล้ว.

**FINAL STATUS: SOURCE CLEANUP COMPLETE / MANUAL TESTING PENDING / BUILD PENDING USER DEPLOYMENT.** ไม่มี Source blocker สำหรับสามประเด็นที่มอบหมายรอบนี้. Review symbols อื่นใน Original Inventory เป็น Historical notes นอกการแก้ Links/Explanation/Build separation รอบนี้ ไม่ได้ลบหรือเปลี่ยน Feature เพิ่มเอง.

## ORIGINAL AUDIT SNAPSHOT — Before Source Closure

อัปเดต: **22 พฤศจิกายน 2026 (Asia/Bangkok)**. Repository `Bunyakhon/fitm-intern`. ตรวจ GitHub `main` ก่อนสำรวจ Local และใช้ Local Working Tree เป็นข้อมูลหลัก.

## ผลงาน / หลักฐาน / ขอบเขต

- ลบ Legacy Login JS **3 ไฟล์**; ลบ Named Import ที่ไม่ใช้งาน **2 จุด**; ลบ Empty Directory **1 แห่ง**. คง UI, Feature logic, API/Identity/Session contracts เดิม.
- เก็บ `frontend/dist/` **86 ไฟล์**: `frontend/package.json:11` มี `preview: vite preview` ซึ่งอ่าน Default Output นี้ จึงไม่เข้าเงื่อนไข “ไม่มี Script ใช้”. ไม่รัน Preview/Build/Docker เพื่อพิสูจน์การใช้งาน.
- เก็บ `frontend/node_modules/` **2,534 ไฟล์** รวม npm/Vite caches ตามคำสั่ง; ไม่ติดตั้ง/ล้าง Dependencies.
- สำรวจ Paths จริงทั้งหมดรวม Hidden/Ignored/Untracked. Source/Config ที่เป็นข้อความ **172 ไฟล์**อ่านเต็มเนื้อหาเพื่อเก็บ References/Symbols; Binary อ่านชนิด/ขนาดและเปรียบเทียบเนื้อหา. `.env` ตรวจเฉพาะ Metadata ไม่อ่านค่า. Dependencies ยกเว้นการอ่าน Source ตามคำสั่ง จึงตรวจ Paths/Directory status เท่านั้น.
- แยก Inventory / Full-text Reference Scan / Targeted Source Review ออกจาก Runtime Evidence. Text/Regex graph ไม่ใช่ semantic proof ของทุก Dynamic branch; รายการที่หลักฐานไม่พอเก็บ REVIEW.
- คำสั่งรอบนี้ห้ามแก้นอก `frontend/` มีลำดับเหนือกฎ Handoff ทั่วไป: **ไม่แก้ `HANDOFF_fitm-intern.md`, README, Backend, Docker หรือ Root Config**; บันทึกความต่อเนื่องของงานนี้ไว้ในรายงานที่ผู้ใช้ขอฉบับเดียว.

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่รัน tests, Browser Automation, API/DB tests, Build, Docker, Lint/Typecheck/Syntax หรือ Health Checks. ทำ File/Source/Git reads และ Static Reference Inspection/`git diff --check` ตามที่งานนี้ระบุเท่านั้น; ไม่สร้างผล PASS/FAIL ของระบบ.

## Baseline / GitHub / Local

- GitHub recursive Tree API อ่านครบ (`truncated=false`): **930 repository files / 177 frontend files**; Snapshot `b491653830d5e36c83408b586d184d1e9c20f3f5` ตรงกับ Local HEAD และ `origin/main`.
- Index blob identities ของ Frontend ตรง Remote Snapshot ทั้ง 177 Paths (ต่าง 0); ไม่ Fetch/Pull/Checkout/Restore มาเขียนทับ Local. Manifest GitHub ทั้ง Repository อยู่ Appendix; Frontend Paths อยู่ในตาราง Source ครบ.
- Baseline `git status --short --untracked-files=all` **สะอาด**: Modified=0, Deleted=0, Untracked=0. สถานะ 32 Modified/15 Untracked ใน Handoff เป็นประวัติต่าง Revision ไม่ใช่ Baseline นี้.
- Local-only ignored: `.env`, `package-lock.json`, `dist/`, `node_modules/`. ไม่พบ Untracked Source หรือการเปลี่ยน/ลบ/Rename ของ Source ก่อนเริ่ม. `.env` และ Local Lock ต้องเก็บสำหรับ Development.

| กลุ่ม | ก่อน (Files) | ลบจริง | หลัง (Files) |
| --- | ---: | ---: | ---: |
| Source / Config / Test / Dataset / Assets / local metadata | 179 | 3 | 177 (รวมรายงานใหม่ 1) |
| Generated dist | 86 | 0 | 86 |
| Dependencies / npm caches | 2,534 | 0 | 2,534 |
| **รวม** | **2,799** | **3** | **2,797** |

Before bytes: Source/Config/Assets 5,072,614; dist 6,413,180. Before Inventory ไม่รวมรายงานใหม่; Empty Directories ไม่รวมใน File Count.

## ลบจริง / แก้ไขจริง

| Path | สถานะ | หลักฐาน |
| --- | --- | --- |
| `frontend/src/pages/teacherLogin.js` | DELETE — removed | มี caller เฉพาะ departmentHeadLogin.js; ทั้งกลุ่มไม่มี Entry/Test/Backend root; teacherLoginForm ไม่มีใช้งานนอกไฟล์เก่า |
| `frontend/src/pages/departmentHeadLogin.js` | DELETE — removed | ไม่มี Entry/Test/Backend caller; เรียก teacherLogin.js ในกลุ่มเดียวกัน; Head Redirect HTML ใช้ legacyLogin.js |
| `frontend/src/pages/staffLogin.js` | DELETE — removed | ไม่มี Entry/Test/Backend caller หรือ staffLoginForm ภายนอก; Staff Redirect HTML ใช้ legacyLogin.js |

อ่านเนื้อหาทั้งสามไฟล์และตรวจ Static/Dynamic imports, Script tags, Vite inputs, Form IDs, Export callers, Tests/Backend/Deployment references อีกครั้งก่อนลบ. Historical docs กล่าวถึงชื่อไฟล์ได้แต่ไม่ใช่ Runtime caller; ไม่แก้เอกสารนอกขอบเขต. ไม่ลบ API ที่โมดูลเก่า import.

| Path ที่แก้ | สิ่งที่ลบ | เหตุผล / สิ่งที่รักษา |
| --- | --- | --- |
| `frontend/src/auth/googleSession.js:1` | Named import `destinations` | ไม่ถูกใช้; คง import `acceptLoginSession` จาก Module เดิมและ Guard/Redirect ทุกเงื่อนไข |
| `frontend/src/pages/studentProfileWorkspace.js:2` | Named import `deleteStudentProfileRecord` | ไม่ถูกใช้; คง API module/export และ `deleteStudentProfileDocument` ที่ถูกเรียกจริง; ไม่แก้ Profile logic |

ลบ `frontend/test/helpers/` ซึ่งว่างจริง ด้วย non-recursive directory removal. ไม่ลบ Source/Dependency Directory แบบเหมารวม. ไม่มี Import หรือ Entry ที่ต้องเปลี่ยนปลายทางหลังลบ.

## Dependency Graph / Entry Points

กราฟหลัง Cleanup: **17 HTML Inputs**, 154 Source/Asset/License Paths เชื่อมถึงจาก Entry ตาม Text Graph; 622 Reference/Workflow edges (รวม Edge ซ้ำต่างชนิด). Development/Test/Config roots พิจารณาแยก ไม่ลบเพราะไม่อยู่ Browser Graph.

| HTML Build Input | Direct scripts/modules |
| --- | --- | --- |
| `frontend/department-head-login.html` | `frontend/src/pages/legacyLogin.js` |
| `frontend/index.html` | `frontend/src/pages/index.js` |
| `frontend/login.html` | `frontend/src/pages/googleLogin.js`<br>`frontend/src/pages/login.js` |
| `frontend/privacy.html` | — |
| `frontend/register.html` | `frontend/src/pages/googleLogin.js`<br>`frontend/src/pages/register.js` |
| `frontend/src/department_head/department_head.html` | `frontend/src/pages/departmentHead.js` |
| `frontend/src/department_staff/department_staff.html` | `frontend/src/pages/coopActivities.js`<br>`frontend/src/pages/coopTopicExams.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/staffDocuments.js`<br>`frontend/src/pages/staffPrerequisiteCatalog.js` |
| `frontend/src/mentor_coop/mentor_verify_user.html` | `frontend/src/pages/mentor.js` |
| `frontend/src/recruit_student/recruit_student.html` | `frontend/src/pages/recruitStudent.js` |
| `frontend/src/recruit_student/recruit_verify_email.html` | `frontend/src/pages/recruitVerifyEmail.js` |
| `frontend/src/student_coop/student_coop.html` | `frontend/src/pages/student_coop.js` |
| `frontend/src/super_admin/super_admin.html` | `frontend/src/pages/coopTopicExams.js`<br>`frontend/src/pages/superAdmin.js` |
| `frontend/src/teacher_coop/first_password_change.html` | `frontend/src/pages/teacherPassword.js` |
| `frontend/src/teacher_coop/teacher_coop.html` | `frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherDashboard.js`<br>`frontend/src/pages/teacherNavigation.js`<br>`frontend/src/pages/teacherProjectDocuments.js`<br>`frontend/src/pages/teacherSupervision.js` |
| `frontend/staff-login.html` | `frontend/src/pages/legacyLogin.js` |
| `frontend/teacher-login.html` | `frontend/src/pages/legacyLogin.js` |
| `frontend/terms.html` | — |

- Login → `login.js` → `auth.api.js:loginAccount` → `POST /api/auth/unified-login` → Backend `unifiedAuth.service.js` → `loginSession.js` → Dashboard เดิมทุกบทบาท. Backend ตรวจบัญชีจริง/Head flag/ambiguity; ไม่เปลี่ยน Role Selector หรือ Identity policy.
- Legacy Login HTML 3 หน้า → Meta Refresh/Link/`legacyLogin.js` → `/login.html`; Redirects ยังอยู่ใน Build Inputs.
- Google → `googleLogin.js` → Google Auth API + GIS เมื่อ Gate อนุญาต → `googleSession.js` → Unified Session Guards. Source มีปุ่ม Google เหนือ Email/Password; ไม่เปลี่ยน Flags/Linking/Hosted-domain policy.
- Workspace HTML → Page modules → API wrappers → Shared Client/Auth Storage; CSS และ Shared Toast/Modal เชื่อมจาก callers ในตาราง.
- Address → JSON imports ของ `areas.json`/`metadata.json`; Dataset README → Vendor CLI → Dataset/Licenses. Vendor เป็น Development Tool ที่ต้องเก็บ; ไม่รัน Download/Rewrite.
- `main.css`/Redirect/Diagnostic HTML → Noto fonts.css → Sarabun fonts.css/TTFs และ Noto TTF. `%20` decode เป็น Space ในชื่อไฟล์จริง; ไม่ใช่ Broken Font URL.
- `teacherPdfPreview.js` dynamic import `${assets}pdf.mjs` และ worker/cmaps/standard_fonts ใช้ Backend `/api/teachers/project-documents/viewer-assets/`; `backend/src/routes/teacherProjectDocuments.routes.js` allowlists assets จาก `pdfjs-dist`. ไม่ใช่ Missing Frontend Module. ไม่รัน Endpoint.
- Dynamic DOM: `index.js` สร้าง Login/Register links โดยใช้ Document Base `index.html`; Blob URLs, Project HTTPS links, Company links และ Capability URLs ไม่ใช่ Local File imports. Static/Dynamic module references ที่อ่านมี Target ตามประเภทนี้; ไม่พบ `srcset` reference จากการค้นข้อความ.

## Broken References / Generated Limitations

| Source / Line | Missing Target | การดำเนินการ |
| --- | --- | --- |
| `frontend/index.html:41` | `search_company.html` → `frontend/search_company.html` | ไม่มี Local/Remote; รายงานไว้ ไม่เดาปลายทาง/สร้างหน้า/ลบเมนู |
| `frontend/index.html:125` | `search_company.html` → `frontend/search_company.html` | ไม่มี Local/Remote; รายงานไว้ ไม่เดาปลายทาง/สร้างหน้า/ลบเมนู |
| `frontend/src/recruit_student/recruit_student.html:26` | `/search_company.html` → `frontend/search_company.html` | ไม่มี Local/Remote; รายงานไว้ ไม่เดาปลายทาง/สร้างหน้า/ลบเมนู |

- Source Broken Links ที่ยืนยัน: **3 ตำแหน่ง → 1 Missing Page**. ไม่พบ Missing Static Module Import เพิ่มจากการลบ; HTML Scripts/CSS URLs ที่ resolve ในกราฟหลังงานยังมี Target. เป็น Source/Filesystem evidence เท่านั้น ไม่ใช่ผล Build/Runtime.
- `frontend/dist/src/teacher_coop/first_password_change.html` ไม่มีใน Generated snapshot ทั้งที่มี Source และ Vite Input. Preview forced-password route จึงอาจใช้ไม่ได้จนผู้ใช้สร้าง Build ใหม่; ไม่ Build/เขียนทับในงานนี้.
- Dockerfile/Compose ใช้ `npm run dev`; `.dockerignore` กัน dist. ไม่พบ Deployment manifest อื่นที่ต้องแก้ แต่ `preview` ที่ยังมีอยู่เป็น consumer เพียงพอให้เก็บ dist ทั้งชุด. ไม่อ้างว่า Preview กำลังทำงานหรือไม่มี External Deployment เพราะไม่ได้ตรวจ Processes/Network.
- False Positives ที่อ่านแล้วคัดออก: Meta refresh `0;url=/login.html`, encoded font spaces, file-picker accept list `.pdf,.jpg,.jpeg,.png`, synthetic `x.png`, Vendor upstream JSON/output base URLs, และ Document-relative Login/Register links.
- Remote CDN/Google/Company/Project URLs และ API response/Dynamic URL values ไม่ได้ตรวจ Network/Runtime; ไม่มี Provider/Deployment evidence ใหม่.

ผลต่อ Historical Documentation นอกขอบเขต: Markdown links ด้านล่างชี้ Source ที่ลบแล้ว จึงต้องอ่านเทียบ Revision เก่าแทน Current Tree. คงเอกสารวันที่ 10 ตุลาคมตามคำสั่งห้ามแก้นอก `frontend/`; ไม่มี Runtime caller ผ่านลิงก์เหล่านี้. รวม **6 ตำแหน่ง / 8 Markdown links** (Inventory สองแถวมีลิงก์ซ้ำแถวละสองครั้ง).

| Historical Source / Line | Target ที่ลบ | สถานะ |
| --- | --- | --- |
| `docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:125` | `frontend/src/pages/staffLogin.js` | Archived link; not rewritten |
| `docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md:126` | `frontend/src/pages/teacherLogin.js` | Archived link; not rewritten |
| `docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:135` | `frontend/src/pages/staffLogin.js` (2 links) | Archived links; not rewritten |
| `docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md:136` | `frontend/src/pages/teacherLogin.js` (2 links) | Archived links; not rewritten |
| `docs/audits/FITM_MANUAL_TEST_CHECKLIST_2026-10-10.md:2026` | `frontend/src/pages/staffLogin.js` | Archived link; not rewritten |
| `docs/audits/FITM_MANUAL_TEST_CHECKLIST_2026-10-10.md:2060` | `frontend/src/pages/teacherLogin.js` | Archived link; not rewritten |

## REVIEW / Remaining Dead-code Candidates

| Path / Symbol | สถานะ | เหตุผลที่เก็บ |
| --- | --- | --- |
| `frontend/src/pages/jobMatchingExplanation.js` | KEEP — resolved in source closure | Handoff 8 November, Top 10 / Technical Noise ระบุชัดให้เก็บ Technical renderer/Backend metadata แม้หน้าใช้ Summary และไม่ Import ตัวนี้; ดู Current Update ด้านบน |
| `frontend/oauth-hd-diagnostic.html` | KEEP | Backend diagnostic script:126 และ README:11 ระบุ Direct URL; การไม่อยู่ Build Inputs เป็น Development-only workflow |
| `frontend/dist/` | GENERATED — retained | `frontend/package.json:11` มี Vite Preview consumer; ไม่ prune hashed chunks ที่ไม่รู้ Build provenance |
| `frontend/node_modules/` | KEEP / GENERATED — retained | ผู้ใช้ระบุให้เก็บ รวม `.vite`, `.cache`, `.vite-temp` |
| `auth.api.js:loginStudent`, `departmentHead.api.js:loginDepartmentHead`, `staffDocuments.api.js:loginStaff`, `teacherProjectAdvisor.api.js:loginTeacher` | REVIEW symbols / KEEP files | ไม่มี Frontend caller หลัง Cleanup แต่รักษา Compatibility API exports/Backend contracts; ไม่ลบ Authentication API เพียงเพราะหน้าใหม่ใช้ Unified Login |
| `frontend/src/pages/student_coop.js:1026` `saveStudentInfo` | REVIEW symbol / KEEP file | Test Source Extraction ใช้ชื่อเป็น boundary (`studentProfileContacts.test.js:1025`); รักษา Test Source Contract |
| `frontend/src/pages/student_coop.js:1350` `formatProfileDate` | REVIEW symbol / KEEP file | มีเพียง Declaration ใน Module ตาม Text Scan; Legacy Profile/Matching Progress ยังมี UI/State หรืออาจเตรียมไว้ ไม่มีหลักฐานเลิก Requirement จึงเก็บ REVIEW |
| `frontend/src/pages/student_coop.js:1698` `saveStudentProfile` | REVIEW symbol / KEEP file | มีเพียง Declaration ใน Module ตาม Text Scan; Legacy Profile/Matching Progress ยังมี UI/State หรืออาจเตรียมไว้ ไม่มีหลักฐานเลิก Requirement จึงเก็บ REVIEW |
| `frontend/src/pages/student_coop.js:2119` `startJobMatchingProgress` | REVIEW symbol / KEEP file | มีเพียง Declaration ใน Module ตาม Text Scan; Legacy Profile/Matching Progress ยังมี UI/State หรืออาจเตรียมไว้ ไม่มีหลักฐานเลิก Requirement จึงเก็บ REVIEW |
| `frontend/src/pages/student_coop.js:2136` `waitForJobMatchingProgressMinimum` | REVIEW symbol / KEEP file | มีเพียง Declaration ใน Module ตาม Text Scan; Legacy Profile/Matching Progress ยังมี UI/State หรืออาจเตรียมไว้ ไม่มีหลักฐานเลิก Requirement จึงเก็บ REVIEW |
| `frontend/src/pages/student_coop.js:2149` `completeJobMatchingProgress` | REVIEW symbol / KEEP file | มีเพียง Declaration ใน Module ตาม Text Scan; Legacy Profile/Matching Progress ยังมี UI/State หรืออาจเตรียมไว้ ไม่มีหลักฐานเลิก Requirement จึงเก็บ REVIEW |

รายการ Export ที่ไม่พบชื่อในไฟล์ Frontend อื่นจาก Text Scan: ไม่ถือว่า unused โดยอัตโนมัติ เพราะมี Auto-mount/Internal callers/Public helpers; ไม่ลบ exports เหล่านี้.

| Path | Symbol | Action |
| --- | --- | --- |
| `frontend/src/api/auth.api.js` | `loginStudent` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/api/departmentHead.api.js` | `loginDepartmentHead` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/api/googleAuth.api.js` | `googleVerifyLink` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/api/staffDocuments.api.js` | `loginStaff` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/api/studentProfile.api.js` | `getStudentProfileRecords` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/api/studentProfile.api.js` | `getStudentProfileDocuments` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/api/teacherProjectAdvisor.api.js` | `loginTeacher` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/auth/roleAuthStorage.js` | `createRoleAuthStorage` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/auth/roleAuthStorage.js` | `watchRoleSession` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/coopAcademicCourses.js` | `COURSE_STATUS_LABELS` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/coopActivityView.js` | `categoryLabels` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/departmentHead.js` | `mountDepartmentHead` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/googleLogin.js` | `mountGoogleLogin` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/jobMatchingExplanation.js` | `createJobExplanation` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/recruitStudent.js` | `buildRecruitPayload` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/roleAccount.js` | `mountRoleAccount` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/staffCoopRequests.js` | `mountStaffCoopRequests` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/staffDocuments.js` | `mountStaffDocuments` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/studentProfileAddress.js` | `addressKeys` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/studentProfilePdfDraft.js` | `importIdentityKeys` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/studentProfileWorkspaceDraft.js` | `proficiencyOptions` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/superAdmin.js` | `mountSuperAdmin` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/supervisionView.js` | `appointmentStatus` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/supervisionView.js` | `appointmentDate` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/teacherAdminNavigation.js` | `mountTeacherAdminNavigation` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/teacherCoop.js` | `mountTeacherCoop` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/teacherDashboard.js` | `mountTeacherDashboard` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/teacherNavigation.js` | `mountTeacherNavigation` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/teacherProjectDocuments.js` | `mountTeacherProjectDocuments` | KEEP; review public/auto-mount semantics before changing |
| `frontend/src/pages/teacherSupervision.js` | `mountTeacherSupervision` | KEEP; review public/auto-mount semantics before changing |

ลบ Named Imports ที่ยืนยันไม่ถูกใช้แล้ว 2 จุด. ไม่ลบ Side-effect imports; Module ต้นทางยังถูก Import อยู่ทั้งสองกรณี. Mock Jobs/Chatbot/Search/Filters ใน `index.js` มี DOM/Event/Render callers จริง จึงเก็บตามข้อห้ามลบ Feature ที่กำลังพัฒนา. ไม่ยืนยันว่าได้กำจัด dead symbols ทุกชนิดจากทุก Dynamic branch.

## Duplicate Files / Functions / CSS

เปรียบเทียบ Source และ Generated ทั้งไฟล์ด้วย SHA-256 ในหน่วยความจำ; ไม่อ่าน/Hash `.env` หรือ Package source. กลุ่มที่เหมือนทุก byte:

| Paths | Action / Reason |
| --- | --- |
| `frontend/department-head-login.html`<br>`frontend/staff-login.html`<br>`frontend/teacher-login.html` | KEEP: intentionally identical redirect content, different compatibility URLs/build inputs |
| `frontend/dist/assets/NotoSansThai-Variable-BmKSpygy.ttf`<br>`frontend/dist/fonts/noto-sans-thai/NotoSansThai-Variable.ttf`<br>`frontend/public/fonts/noto-sans-thai/NotoSansThai-Variable.ttf` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/assets/THSarabunNew Bold-DqtAi7V8.ttf`<br>`frontend/dist/fonts/th-sarabun-new/THSarabunNew Bold.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew Bold.ttf` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/assets/THSarabunNew BoldItalic-C3najX08.ttf`<br>`frontend/dist/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/assets/THSarabunNew Italic-AiCVEhQS.ttf`<br>`frontend/dist/fonts/th-sarabun-new/THSarabunNew Italic.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew Italic.ttf` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/assets/THSarabunNew-COwRCkXB.ttf`<br>`frontend/dist/fonts/th-sarabun-new/THSarabunNew.ttf`<br>`frontend/public/fonts/th-sarabun-new/THSarabunNew.ttf` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/assets/logo_kiwi-Dov6wizJ.png`<br>`frontend/images/logo_kiwi.png` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/department-head-login.html`<br>`frontend/dist/staff-login.html`<br>`frontend/dist/teacher-login.html` | KEEP: intentionally identical redirect content, different compatibility URLs/build inputs |
| `frontend/dist/fonts/noto-sans-thai/OFL.txt`<br>`frontend/public/fonts/noto-sans-thai/OFL.txt` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/fonts/noto-sans-thai/fonts.css`<br>`frontend/public/fonts/noto-sans-thai/fonts.css` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/fonts/th-sarabun-new/GPL-2.0.txt`<br>`frontend/public/fonts/th-sarabun-new/GPL-2.0.txt` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/fonts/th-sarabun-new/LICENSE.txt`<br>`frontend/public/fonts/th-sarabun-new/LICENSE.txt` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |
| `frontend/dist/fonts/th-sarabun-new/fonts.css`<br>`frontend/public/fonts/th-sarabun-new/fonts.css` | KEEP: public source/license and generated hashed/copied assets; preserve dist preview snapshot |

ไม่พบ Source JS/CSS สองไฟล์ที่เหมือนกันทั้งไฟล์. `renderMatchingAnalysis` ใน Explanation กับ Recommendation ต่างพฤติกรรม จึงไม่รวม. `node`/`element` helpers, Teacher/Staff request wrappers และ Account Linking flows มี Document/Role/Token contexts ต่างกัน; ไม่ Refactor รวมจากชื่อที่เหมือนกัน. CSS ทุกไฟล์มี caller และใช้ Shared Cascade/Role overrides/Dynamic classes; ไม่ลบ selectors จากผลค้นชื่อครั้งเดียว.

## Source / Config / Tests / Assets — 179 Before Paths

ทุก Path เป็น Repository-relative. Source rows มีใน GitHub ทั้งหมด ยกเว้น `.env`/`package-lock.json`. Caller เป็น Direct Reference หรือ Workflow Root ที่ระบุ; สถานะ DELETE คือ Before Path ที่ลบจริง.

| Path | Type / Purpose | Caller / Workflow Root | Status | Reason |
| --- | --- | --- | --- | --- |
| `frontend/.dockerignore` | Docker context exclusions: node_modules/dist/.env | `Docker build context` | KEEP | Development/configuration/license root; absence of runtime import is not deletion proof |
| `frontend/.env` | Private local environment; metadata only, values not read | `docker-compose.yml / Vite environment` | KEEP | Ignored local configuration; preserve secrets without reading values |
| `frontend/.env.example` | Environment example; values omitted | `docker-compose.yml / Vite environment` | KEEP | Development/configuration/license root; absence of runtime import is not deletion proof |
| `frontend/.env.staging.example` | Environment example; values omitted | `docker-compose.yml / Vite environment` | KEEP | Development/configuration/license root; absence of runtime import is not deletion proof |
| `frontend/Dockerfile` | Node 22 development container; npm run dev | `docker-compose.yml` | KEEP | Development/configuration/license root; absence of runtime import is not deletion proof |
| `frontend/department-head-login.html` | Direct URL compatibility redirect | `frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/images/logo_kiwi.png` | Primary brand logo image | `frontend/index.html`<br>`frontend/login.html`<br>`frontend/privacy.html`<br>`frontend/register.html`<br>`frontend/src/department_head/department_head.html`<br>`frontend/src/department_staff/department_staff.html`<br>`frontend/src/mentor_coop/mentor_verify_user.html`<br>`frontend/src/recruit_student/recruit_student.html`<br>`frontend/src/recruit_student/recruit_verify_email.html`<br>`frontend/src/student_coop/student_coop.html`<br>`frontend/src/super_admin/super_admin.html`<br>`frontend/src/teacher_coop/first_password_change.html`<br>`frontend/src/teacher_coop/teacher_coop.html`<br>`frontend/terms.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/index.html` | HTML entry: index.html | `frontend/index.html`<br>`frontend/login.html`<br>`frontend/privacy.html`<br>`frontend/register.html`<br>`frontend/src/department_head/department_head.html`<br>`frontend/src/department_staff/department_staff.html`<br>`frontend/src/mentor_coop/mentor_verify_user.html`<br>`frontend/src/pages/index.js`<br>`frontend/src/recruit_student/recruit_student.html`<br>`frontend/src/recruit_student/recruit_verify_email.html`<br>`frontend/src/student_coop/student_coop.html`<br>`frontend/src/super_admin/super_admin.html`<br>`frontend/src/teacher_coop/first_password_change.html`<br>`frontend/src/teacher_coop/teacher_coop.html`<br>`frontend/terms.html`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/login.html` | HTML entry: login.html | `frontend/department-head-login.html`<br>`frontend/register.html`<br>`frontend/src/auth/roleAuthStorage.js`<br>`frontend/src/department_head/department_head.html`<br>`frontend/src/pages/departmentHead.js`<br>`frontend/src/pages/index.js`<br>`frontend/src/pages/legacyLogin.js`<br>`frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/staffDocuments.js`<br>`frontend/src/pages/staffTeachers.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/src/pages/superAdmin.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/src/recruit_student/recruit_student.html`<br>`frontend/src/teacher_coop/teacher_coop.html`<br>`frontend/staff-login.html`<br>`frontend/teacher-login.html`<br>`frontend/test/phase1.test.js`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/oauth-hd-diagnostic.html` | Development Google hosted-domain diagnostic | `backend/scripts/googleOAuthDiagnostic.js`<br>`backend/scripts/googleOAuthDiagnostic.README.md` | KEEP | Backend script and README explicitly reference its direct development URL |
| `frontend/package-lock.json` | Local npm lockfile v3; 106 package records | `frontend/Dockerfile / npm CLI` | KEEP | Ignored but needed for local dependency reproducibility |
| `frontend/package.json` | npm scripts and dependency metadata | `frontend/Dockerfile / npm CLI` | KEEP | Development/configuration/license root; absence of runtime import is not deletion proof |
| `frontend/privacy.html` | HTML entry: privacy.html | `frontend/terms.html`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/public/fonts/noto-sans-thai/NotoSansThai-Variable.ttf` | Font binary asset | `frontend/public/fonts/noto-sans-thai/fonts.css` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/public/fonts/noto-sans-thai/OFL.txt` | Font license/embedding exception notice | `frontend/public/fonts/noto-sans-thai/fonts.css` | KEEP | Required dataset/font license and attribution |
| `frontend/public/fonts/noto-sans-thai/fonts.css` | Font-face/print stylesheet | `frontend/department-head-login.html`<br>`frontend/oauth-hd-diagnostic.html`<br>`frontend/src/styles/main.css`<br>`frontend/staff-login.html`<br>`frontend/teacher-login.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/public/fonts/th-sarabun-new/GPL-2.0.txt` | Font license/embedding exception notice | `frontend/public/fonts/th-sarabun-new/LICENSE.txt` | KEEP | Required dataset/font license and attribution |
| `frontend/public/fonts/th-sarabun-new/LICENSE.txt` | Font license/embedding exception notice | `frontend/public/fonts/th-sarabun-new/fonts.css` | KEEP | Required dataset/font license and attribution |
| `frontend/public/fonts/th-sarabun-new/THSarabunNew Bold.ttf` | Font binary asset | `frontend/public/fonts/th-sarabun-new/fonts.css` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/public/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf` | Font binary asset | `frontend/public/fonts/th-sarabun-new/fonts.css` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/public/fonts/th-sarabun-new/THSarabunNew Italic.ttf` | Font binary asset | `frontend/public/fonts/th-sarabun-new/fonts.css` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/public/fonts/th-sarabun-new/THSarabunNew.ttf` | Font binary asset | `frontend/public/fonts/th-sarabun-new/fonts.css` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/public/fonts/th-sarabun-new/fonts.css` | Font-face/print stylesheet | `frontend/public/fonts/noto-sans-thai/fonts.css` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/register.html` | HTML entry: register.html | `frontend/login.html`<br>`frontend/privacy.html`<br>`frontend/src/pages/index.js`<br>`frontend/src/recruit_student/recruit_student.html`<br>`frontend/terms.html`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/scripts/vendorThaiAddresses.mjs` | Development vendor tool generating data/metadata/licenses | `frontend/src/data/thai-addresses/README.md` | KEEP | Dataset README documents explicit CLI; development root |
| `frontend/src/api/auth.api.js` | API client: auth | `frontend/src/pages/index.js`<br>`frontend/src/pages/login.js`<br>`frontend/src/pages/register.js`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/client.js` | API client: client | `frontend/src/api/auth.api.js`<br>`frontend/src/api/coopActivities.api.js`<br>`frontend/src/api/coopRequest.api.js`<br>`frontend/src/api/coopTopicExams.api.js`<br>`frontend/src/api/departmentHead.api.js`<br>`frontend/src/api/googleAuth.api.js`<br>`frontend/src/api/internshipLogs.api.js`<br>`frontend/src/api/jobMatching.api.js`<br>`frontend/src/api/mentor.api.js`<br>`frontend/src/api/mentorVerification.api.js`<br>`frontend/src/api/recruitStudent.api.js`<br>`frontend/src/api/staffDocuments.api.js`<br>`frontend/src/api/studentCoop.api.js`<br>`frontend/src/api/studentProfile.api.js`<br>`frontend/src/api/superAdmin.api.js`<br>`frontend/src/api/supervision.api.js`<br>`frontend/src/api/teacher.api.js`<br>`frontend/src/api/teacherProjectAdvisor.api.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/src/pages/teacherPdfPreview.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/coopActivities.api.js` | API client: coopActivities | `frontend/src/pages/coopActivities.js`<br>`frontend/src/pages/staffDocuments.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/coopPrerequisiteCatalog.api.js` | API client: coopPrerequisiteCatalog | `frontend/src/pages/staffPrerequisiteCatalog.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/coopRequest.api.js` | API client: coopRequest | `frontend/src/pages/coopAcademicCourses.js`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/coopTopicExams.api.js` | API client: coopTopicExams | `frontend/src/pages/coopTopicExams.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/departmentHead.api.js` | API client: departmentHead | `frontend/src/pages/departmentHead.js`<br>`frontend/src/pages/departmentHeadTeachers.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/googleAuth.api.js` | API client: googleAuth | `frontend/src/pages/googleLogin.js`<br>`frontend/src/pages/staffGoogleAccount.js`<br>`frontend/src/pages/studentGoogleAccount.js`<br>`frontend/src/pages/teacherGoogleAccount.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/internshipLogs.api.js` | API client: internshipLogs | `frontend/src/pages/mentorInternshipReview.js`<br>`frontend/src/pages/studentInternshipLog.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/jobMatching.api.js` | API client: jobMatching | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/mentor.api.js` | API client: mentor | `frontend/src/pages/studentInternshipLog.js`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/mentorVerification.api.js` | API client: mentorVerification | `frontend/src/pages/mentor.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/recruitStudent.api.js` | API client: recruitStudent | `frontend/src/pages/recruitStudent.js`<br>`frontend/src/pages/recruitVerifyEmail.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/staffCoopRequests.api.js` | API client: staffCoopRequests | `frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/staffDocuments.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/staffDocuments.api.js` | API client: staffDocuments | `frontend/src/api/coopActivities.api.js`<br>`frontend/src/api/coopPrerequisiteCatalog.api.js`<br>`frontend/src/api/googleAuth.api.js`<br>`frontend/src/api/staffCoopRequests.api.js`<br>`frontend/src/api/staffTeachers.api.js`<br>`frontend/src/pages/coopActivities.js`<br>`frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/staffDocuments.js`<br>`frontend/src/pages/staffTeachers.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/staffTeachers.api.js` | API client: staffTeachers | `frontend/src/pages/staffTeachers.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/studentCoop.api.js` | API client: studentCoop | `frontend/src/pages/studentProjectLinks.js`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/studentProfile.api.js` | API client: studentProfile | `frontend/src/pages/studentProfilePdfImport.js`<br>`frontend/src/pages/studentProfileWorkspace.js`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/superAdmin.api.js` | API client: superAdmin | `frontend/src/pages/superAdmin.js`<br>`frontend/src/pages/teacherAdminNavigation.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/supervision.api.js` | API client: supervision | `frontend/src/pages/mentorSupervision.js`<br>`frontend/src/pages/studentSupervision.js`<br>`frontend/src/pages/supervisionResult.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/teacher.api.js` | API client: teacher | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/teacherDashboard.api.js` | API client: teacherDashboard | `frontend/src/pages/teacherDashboard.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/teacherProjectAdvisor.api.js` | API client: teacherProjectAdvisor | `frontend/src/api/departmentHead.api.js`<br>`frontend/src/api/googleAuth.api.js`<br>`frontend/src/api/supervision.api.js`<br>`frontend/src/api/teacherDashboard.api.js`<br>`frontend/src/api/teacherProjectDocuments.api.js`<br>`frontend/src/pages/departmentHead.js`<br>`frontend/src/pages/departmentHeadTeachers.js`<br>`frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherNavigation.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/api/teacherProjectDocuments.api.js` | API client: teacherProjectDocuments | `frontend/src/pages/teacherProjectDocuments.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/auth/googleSession.js` | Google to unified session handoff | `frontend/src/pages/googleLogin.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/auth/loginSession.js` | Actor/role/redirect/token shape/session guards | `frontend/src/auth/googleSession.js`<br>`frontend/src/pages/login.js`<br>`frontend/src/pages/register.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/auth/roleAuthStorage.js` | Role sessions/expiry/generation/cross-tab revocation | `frontend/src/api/client.js`<br>`frontend/src/api/coopTopicExams.api.js`<br>`frontend/src/api/staffDocuments.api.js`<br>`frontend/src/api/superAdmin.api.js`<br>`frontend/src/api/teacherProjectAdvisor.api.js`<br>`frontend/src/auth/loginSession.js`<br>`frontend/src/pages/coopActivities.js`<br>`frontend/src/pages/departmentHead.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/staffDocuments.js`<br>`frontend/src/pages/superAdmin.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherDashboard.js`<br>`frontend/src/pages/teacherNavigation.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/src/pages/teacherProjectDocuments.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/auth/studentAuthStorage.js` | Student sessions/Remember Me/expiry/cross-tab revocation | `frontend/src/api/client.js`<br>`frontend/src/api/coopRequest.api.js`<br>`frontend/src/api/coopTopicExams.api.js`<br>`frontend/src/api/studentCoop.api.js`<br>`frontend/src/auth/loginSession.js`<br>`frontend/src/auth/roleAuthStorage.js`<br>`frontend/src/pages/googleLogin.js`<br>`frontend/src/pages/index.js`<br>`frontend/src/pages/studentGoogleAccount.js`<br>`frontend/src/pages/studentSupervision.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/test/phase1.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/data/thai-addresses/README.md` | Dataset usage/licensing/update workflow | `frontend/scripts/vendorThaiAddresses.mjs / dataset provenance` | KEEP | Required dataset provenance/generation documentation |
| `frontend/src/data/thai-addresses/areas.json` | Local Thai address JSON dataset | `frontend/scripts/vendorThaiAddresses.mjs`<br>`frontend/src/pages/studentProfileAddress.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/data/thai-addresses/earthchie.LICENSE` | Dataset license/attribution | `frontend/scripts/vendorThaiAddresses.mjs` | KEEP | Required dataset/font license and attribution |
| `frontend/src/data/thai-addresses/kongvut.LICENSE` | Dataset license/attribution | `frontend/scripts/vendorThaiAddresses.mjs` | KEEP | Required dataset/font license and attribution |
| `frontend/src/data/thai-addresses/metadata.json` | Dataset provenance/revisions/counts/hashes | `frontend/scripts/vendorThaiAddresses.mjs`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Required dataset provenance/generation documentation |
| `frontend/src/department_head/department_head.html` | HTML entry: src/department_head/department_head.html | `frontend/src/auth/loginSession.js`<br>`frontend/src/pages/teacherNavigation.js`<br>`frontend/src/teacher_coop/teacher_coop.html`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/department_staff/department_staff.html` | HTML entry: src/department_staff/department_staff.html | `frontend/src/auth/loginSession.js`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/mentor_coop/mentor_verify_user.html` | HTML entry: src/mentor_coop/mentor_verify_user.html | `frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/pages/coopAcademicCourses.js` | Academic eligibility and prerequisite course views | `frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/src/pages/teacherCoopRequests.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/coopActivities.js` | Co-op activity workflow | `frontend/src/department_staff/department_staff.html`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/coopActivityView.js` | Activity calendar/detail rendering | `frontend/src/pages/coopActivities.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/coopTopicExamView.js` | Topic exam detail/status rendering | `frontend/src/pages/coopTopicExams.js`<br>`frontend/src/pages/studentCoopProjectView.js`<br>`frontend/test/coopTopicExams.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/coopTopicExams.js` | CO-09 topic exam workflow | `frontend/src/department_staff/department_staff.html`<br>`frontend/src/pages/student_coop.js`<br>`frontend/src/super_admin/super_admin.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/departmentHead.js` | Department Head workspace | `frontend/src/department_head/department_head.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/departmentHeadLogin.js` | Retired Head login module | — | DELETE — removed | No entry/test/backend caller; teacherLogin only called by deleted departmentHeadLogin; redirects use legacyLogin.js |
| `frontend/src/pages/departmentHeadTeachers.js` | Head department-scoped teacher directory | `frontend/src/pages/departmentHead.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/googleLogin.js` | Google config/GIS/challenge/error feedback/link confirmation | `frontend/login.html`<br>`frontend/register.html`<br>`frontend/src/pages/staffGoogleAccount.js`<br>`frontend/src/pages/studentGoogleAccount.js`<br>`frontend/src/pages/teacherGoogleAccount.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/index.js` | Landing page, navbar, search/filter mockup, job carousel and chatbot mockup | `frontend/index.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/internshipLogView.js` | Internship log/history rendering | `frontend/src/pages/mentorInternshipReview.js`<br>`frontend/src/pages/studentInternshipLog.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/jobMatchingExplanation.js` | Retained detailed matching explanation renderer | Intentionally not imported by normal Student UI; Handoff 8 November retention directive | KEEP | Explicit continuity requirement retains detailed renderer/Backend explanation while ordinary UI uses a separate summary |
| `frontend/src/pages/legacyLogin.js` | Compatibility redirect to /login.html | `frontend/department-head-login.html`<br>`frontend/staff-login.html`<br>`frontend/teacher-login.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/login.js` | Unified email/password login form | `frontend/login.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/mentor.js` | Mentor capability verification/profile | `frontend/src/mentor_coop/mentor_verify_user.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/mentorInternshipReview.js` | Mentor internship log review | `frontend/src/pages/mentor.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/mentorSupervision.js` | Mentor supervision appointment confirmation | `frontend/src/pages/mentor.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/recruitStudent.js` | Company recruitment submission | `frontend/src/recruit_student/recruit_student.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/recruitVerifyEmail.js` | Recruitment email verification | `frontend/src/recruit_student/recruit_verify_email.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/register.js` | Student registration/Google entry | `frontend/register.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/roleAccount.js` | Teacher/Head/Staff own-account workspace | `frontend/src/department_staff/department_staff.html`<br>`frontend/src/pages/departmentHead.js`<br>`frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/staffCoopRequests.js` | Staff co-op request management | `frontend/src/department_staff/department_staff.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/staffDocuments.js` | Staff document queue/navigation | `frontend/src/department_staff/department_staff.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/staffGoogleAccount.js` | Staff Google account linking | `frontend/src/pages/roleAccount.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/staffLogin.js` | Retired Staff login module | — | DELETE — removed | No entry/test/backend caller; teacherLogin only called by deleted departmentHeadLogin; redirects use legacyLogin.js |
| `frontend/src/pages/staffPrerequisiteCatalog.js` | Staff prerequisite course catalog | `frontend/src/department_staff/department_staff.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/staffTeachers.js` | Staff teacher account management | `frontend/src/pages/staffDocuments.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentAccountOverview.js` | Account/profile completeness summary | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentCompanyEvaluation.js` | Student company evaluation | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentCoopProjectView.js` | Student project/topic exam presentation | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentDashboardAccess.js` | Co-op access and panel guards | `frontend/src/pages/studentOverview.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/test/phase1.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentGoogleAccount.js` | Student Google linking/profile refresh | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentInternshipLog.js` | Student internship logs | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentJobRecommendations.js` | Matching summary, job cards/contact details | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentMentorSync.js` | Mentor capability/status synchronization | `frontend/src/pages/student_coop.js`<br>`frontend/test/mentorVerification.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentOverview.js` | Student request overview | `frontend/src/pages/student_coop.js`<br>`frontend/test/phase1.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfileAddress.js` | Local Thai address search | `frontend/src/pages/studentProfileWorkspace.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/test/jobMatching.test.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfileAdvisors.js` | Advisor presentation | `frontend/src/pages/student_coop.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfileBirthCalendar.js` | Profile birthdate calendar | `frontend/src/pages/studentProfileWorkspace.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfileDraft.js` | Legacy profile draft preservation | `frontend/src/pages/studentAccountOverview.js`<br>`frontend/src/pages/studentProfilePdfDraft.js`<br>`frontend/src/pages/studentProfileWorkspaceDraft.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfileFeedback.js` | Shared profile validation/feedback/focus | `frontend/src/pages/studentProfilePdfImport.js`<br>`frontend/src/pages/studentProfileWorkspace.js`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfilePdfDraft.js` | PDF import draft normalization/comparison | `frontend/src/pages/studentProfilePdfImport.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfilePdfImport.js` | PDF import preview/review/commit | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfileWorkspace.js` | Profile revision/aggregate save/document workspace | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProfileWorkspaceDraft.js` | Section drafts/normalization/document rules | `frontend/src/pages/studentAccountOverview.js`<br>`frontend/src/pages/studentProfilePdfDraft.js`<br>`frontend/src/pages/studentProfileWorkspace.js`<br>`frontend/test/studentProfileContacts.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentProjectLinks.js` | Project document links | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/studentSupervision.js` | Student supervision appointments/results | `frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/student_coop.js` | Student co-op dashboard/main workflow | `frontend/src/student_coop/student_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/superAdmin.js` | Application admin workspace | `frontend/src/super_admin/super_admin.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/supervisionResult.js` | Supervision result/image editing | `frontend/src/pages/studentSupervision.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/supervisionView.js` | Supervision detail/history rendering | `frontend/src/pages/mentorSupervision.js`<br>`frontend/src/pages/studentSupervision.js`<br>`frontend/src/pages/supervisionResult.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherAccountEditor.js` | Teacher own-account editing | `frontend/src/pages/roleAccount.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherAdminNavigation.js` | Teacher admin capability navigation | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherCoop.js` | Teacher project advisor workspace | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherCoopRequests.js` | Advisor/Head request review/decisions | `frontend/src/pages/departmentHead.js`<br>`frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherDashboard.js` | Teacher work queue overview | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherGoogleAccount.js` | Teacher Google account linking | `frontend/src/pages/teacherAccountEditor.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherListPresentation.js` | Teacher list presentation preference | `frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherProjectDocuments.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherListView.js` | Shared teacher tables/list views | `frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherProjectDocuments.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherLogin.js` | Retired Teacher login module | `frontend/src/pages/departmentHeadLogin.js` | DELETE — removed | No entry/test/backend caller; teacherLogin only called by deleted departmentHeadLogin; redirects use legacyLogin.js |
| `frontend/src/pages/teacherNavigation.js` | Teacher workspace navigation | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherPassword.js` | Forced first-password change/own-account password | `frontend/src/pages/teacherAccountEditor.js`<br>`frontend/src/teacher_coop/first_password_change.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherPdfPreview.js` | Dynamic PDF.js viewer via backend assets | `frontend/src/pages/teacherProjectDocuments.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherProfileImage.js` | Teacher profile image lifecycle | `frontend/src/pages/teacherAccountEditor.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherProjectDocuments.js` | Teacher assigned project documents | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherSearchToolbar.js` | Teacher search/filter toolbar | `frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherProjectDocuments.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherStatus.js` | Shared teacher status badges/tones | `frontend/src/pages/departmentHead.js`<br>`frontend/src/pages/departmentHeadTeachers.js`<br>`frontend/src/pages/staffTeachers.js`<br>`frontend/src/pages/supervisionView.js`<br>`frontend/src/pages/teacherAccountEditor.js`<br>`frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherDashboard.js`<br>`frontend/src/pages/teacherGoogleAccount.js`<br>`frontend/src/pages/teacherProjectDocuments.js`<br>`frontend/src/pages/teacherSupervision.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/pages/teacherSupervision.js` | Teacher supervision workflow | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/recruit_student/recruit_student.html` | HTML entry: src/recruit_student/recruit_student.html | `frontend/index.html`<br>`frontend/src/recruit_student/recruit_student.html`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/recruit_student/recruit_verify_email.html` | HTML entry: src/recruit_student/recruit_verify_email.html | `frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/student_coop/student_coop.html` | HTML entry: src/student_coop/student_coop.html | `frontend/src/auth/loginSession.js`<br>`frontend/test/jobMatching.test.js`<br>`frontend/test/phase1.test.js`<br>`frontend/test/studentProfileContacts.test.js`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/styles/account_overview.css` | Stylesheet: account_overview; loaded by listed HTML/JS callers | `frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/studentAccountOverview.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/auth.css` | Stylesheet: auth; loaded by listed HTML/JS callers | `frontend/login.html`<br>`frontend/register.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/coop_academic.css` | Stylesheet: coop_academic; loaded by listed HTML/JS callers | `frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/src/pages/teacherCoopRequests.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/coop_activities.css` | Stylesheet: coop_activities; loaded by listed HTML/JS callers | `frontend/src/department_staff/department_staff.html`<br>`frontend/src/student_coop/student_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/coop_prerequisite_catalog.css` | Stylesheet: coop_prerequisite_catalog; loaded by listed HTML/JS callers | `frontend/src/department_staff/department_staff.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/coop_topic_exams.css` | Stylesheet: coop_topic_exams; loaded by listed HTML/JS callers | `frontend/src/pages/coopTopicExams.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/department_head.css` | Stylesheet: department_head; loaded by listed HTML/JS callers | `frontend/src/department_head/department_head.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/index.css` | Stylesheet: index; loaded by listed HTML/JS callers | `frontend/index.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/internship_log.css` | Stylesheet: internship_log; loaded by listed HTML/JS callers | `frontend/src/mentor_coop/mentor_verify_user.html`<br>`frontend/src/student_coop/student_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/legal.css` | Stylesheet: legal; loaded by listed HTML/JS callers | `frontend/privacy.html`<br>`frontend/terms.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/main.css` | Stylesheet: main; loaded by listed HTML/JS callers | `frontend/index.html`<br>`frontend/login.html`<br>`frontend/privacy.html`<br>`frontend/register.html`<br>`frontend/src/department_head/department_head.html`<br>`frontend/src/department_staff/department_staff.html`<br>`frontend/src/mentor_coop/mentor_verify_user.html`<br>`frontend/src/recruit_student/recruit_student.html`<br>`frontend/src/recruit_student/recruit_verify_email.html`<br>`frontend/src/student_coop/student_coop.html`<br>`frontend/src/super_admin/super_admin.html`<br>`frontend/src/teacher_coop/first_password_change.html`<br>`frontend/src/teacher_coop/teacher_coop.html`<br>`frontend/terms.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/mentor.css` | Stylesheet: mentor; loaded by listed HTML/JS callers | `frontend/src/mentor_coop/mentor_verify_user.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/recruit.css` | Stylesheet: recruit; loaded by listed HTML/JS callers | `frontend/src/recruit_student/recruit_student.html`<br>`frontend/src/recruit_student/recruit_verify_email.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/staff_documents.css` | Stylesheet: staff_documents; loaded by listed HTML/JS callers | `frontend/src/department_staff/department_staff.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/staff_teachers.css` | Stylesheet: staff_teachers; loaded by listed HTML/JS callers | `frontend/src/pages/staffTeachers.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/student_coop.css` | Stylesheet: student_coop; loaded by listed HTML/JS callers | `frontend/src/department_head/department_head.html`<br>`frontend/src/department_staff/department_staff.html`<br>`frontend/src/student_coop/student_coop.html`<br>`frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/student_coop_project.css` | Stylesheet: student_coop_project; loaded by listed HTML/JS callers | `frontend/src/pages/studentCoopProjectView.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/student_profile.css` | Stylesheet: student_profile; loaded by listed HTML/JS callers | `frontend/src/student_coop/student_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/super_admin.css` | Stylesheet: super_admin; loaded by listed HTML/JS callers | `frontend/src/super_admin/super_admin.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/supervision.css` | Stylesheet: supervision; loaded by listed HTML/JS callers | `frontend/src/mentor_coop/mentor_verify_user.html`<br>`frontend/src/student_coop/student_coop.html`<br>`frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_account.css` | Stylesheet: teacher_account; loaded by listed HTML/JS callers | `frontend/src/pages/teacherAccountEditor.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_coop.css` | Stylesheet: teacher_coop; loaded by listed HTML/JS callers | `frontend/src/department_head/department_head.html`<br>`frontend/src/department_staff/department_staff.html`<br>`frontend/src/teacher_coop/first_password_change.html`<br>`frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_dashboard.css` | Stylesheet: teacher_dashboard; loaded by listed HTML/JS callers | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_design.css` | Stylesheet: teacher_design; loaded by listed HTML/JS callers | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_list_view.css` | Stylesheet: teacher_list_view; loaded by listed HTML/JS callers | `frontend/src/pages/teacherListView.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_password.css` | Stylesheet: teacher_password; loaded by listed HTML/JS callers | `frontend/src/pages/teacherPassword.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_project_documents.css` | Stylesheet: teacher_project_documents; loaded by listed HTML/JS callers | `frontend/src/pages/teacherProjectDocuments.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_search.css` | Stylesheet: teacher_search; loaded by listed HTML/JS callers | `frontend/src/pages/teacherSearchToolbar.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/styles/teacher_workspace.css` | Stylesheet: teacher_workspace; loaded by listed HTML/JS callers | `frontend/src/teacher_coop/teacher_coop.html` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/super_admin/super_admin.html` | HTML entry: src/super_admin/super_admin.html | `frontend/src/auth/loginSession.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherNavigation.js`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/teacher_coop/first_password_change.html` | HTML entry: src/teacher_coop/first_password_change.html | `frontend/src/api/client.js`<br>`frontend/src/auth/loginSession.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/teacher_coop/teacher_coop.html` | HTML entry: src/teacher_coop/teacher_coop.html | `frontend/src/auth/loginSession.js`<br>`frontend/src/department_head/department_head.html`<br>`frontend/src/pages/superAdmin.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/src/super_admin/super_admin.html`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/src/ui/feedback.js` | Shared toast/modal/confirm/loading/focus | `frontend/src/pages/coopAcademicCourses.js`<br>`frontend/src/pages/coopActivities.js`<br>`frontend/src/pages/coopTopicExams.js`<br>`frontend/src/pages/departmentHead.js`<br>`frontend/src/pages/departmentHeadTeachers.js`<br>`frontend/src/pages/googleLogin.js`<br>`frontend/src/pages/login.js`<br>`frontend/src/pages/mentor.js`<br>`frontend/src/pages/mentorInternshipReview.js`<br>`frontend/src/pages/mentorSupervision.js`<br>`frontend/src/pages/recruitStudent.js`<br>`frontend/src/pages/register.js`<br>`frontend/src/pages/roleAccount.js`<br>`frontend/src/pages/staffCoopRequests.js`<br>`frontend/src/pages/staffDocuments.js`<br>`frontend/src/pages/staffGoogleAccount.js`<br>`frontend/src/pages/staffPrerequisiteCatalog.js`<br>`frontend/src/pages/staffTeachers.js`<br>`frontend/src/pages/studentCoopProjectView.js`<br>`frontend/src/pages/studentGoogleAccount.js`<br>`frontend/src/pages/studentInternshipLog.js`<br>`frontend/src/pages/studentProfilePdfImport.js`<br>`frontend/src/pages/studentProfileWorkspace.js`<br>`frontend/src/pages/studentProjectLinks.js`<br>`frontend/src/pages/student_coop.js`<br>`frontend/src/pages/superAdmin.js`<br>`frontend/src/pages/supervisionResult.js`<br>`frontend/src/pages/teacherAccountEditor.js`<br>`frontend/src/pages/teacherAdminNavigation.js`<br>`frontend/src/pages/teacherCoop.js`<br>`frontend/src/pages/teacherCoopRequests.js`<br>`frontend/src/pages/teacherDashboard.js`<br>`frontend/src/pages/teacherGoogleAccount.js`<br>`frontend/src/pages/teacherPassword.js`<br>`frontend/src/pages/teacherProfileImage.js`<br>`frontend/src/pages/teacherProjectDocuments.js`<br>`frontend/src/pages/teacherSupervision.js`<br>`frontend/test/mentorVerification.test.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/ui/navigationScroll.js` | Navigation scroll visibility helper | `frontend/src/pages/student_coop.js`<br>`frontend/src/pages/superAdmin.js`<br>`frontend/src/pages/teacherNavigation.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/validators/personName.js` | Thai person-name validator | `frontend/src/pages/register.js`<br>`frontend/src/pages/student_coop.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/src/validators/projectDocumentUrl.js` | HTTPS project document URL/provider validator | `frontend/src/pages/coopTopicExams.js`<br>`frontend/src/pages/studentCoopProjectView.js`<br>`frontend/src/pages/studentProjectLinks.js`<br>`frontend/src/pages/teacherProjectDocuments.js` | KEEP | Reachable through entry/module/script/CSS/asset/workflow graph |
| `frontend/staff-login.html` | Direct URL compatibility redirect | `frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/teacher-login.html` | Direct URL compatibility redirect | `frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/terms.html` | HTML entry: terms.html | `frontend/privacy.html`<br>`frontend/vite.config.js` | KEEP | Vite input/direct URL or documented diagnostic workflow |
| `frontend/test/coopAcademic.test.js` | Node test source/fixtures/source extraction: coopAcademic.test; not executed | `Node test root / manual invocation (not executed)` | KEEP | Test root; source extraction/fixtures are required despite no browser import |
| `frontend/test/coopRequestReadiness.test.js` | Node test source/fixtures/source extraction: coopRequestReadiness.test; not executed | `Node test root / manual invocation (not executed)` | KEEP | Test root; source extraction/fixtures are required despite no browser import |
| `frontend/test/coopTopicExams.test.js` | Node test source/fixtures/source extraction: coopTopicExams.test; not executed | `Node test root / manual invocation (not executed)` | KEEP | Test root; source extraction/fixtures are required despite no browser import |
| `frontend/test/jobMatching.test.js` | Node test source/fixtures/source extraction: jobMatching.test; not executed | `Node test root / manual invocation (not executed)` | KEEP | Test root; source extraction/fixtures are required despite no browser import |
| `frontend/test/mentorVerification.test.js` | Node test source/fixtures/source extraction: mentorVerification.test; not executed | `Node test root / manual invocation (not executed)` | KEEP | Test root; source extraction/fixtures are required despite no browser import |
| `frontend/test/phase1.test.js` | Node test source/fixtures/source extraction: phase1.test; not executed | `Node test root / manual invocation (not executed)` | KEEP | Test root; source extraction/fixtures are required despite no browser import |
| `frontend/test/studentProfileContacts.test.js` | Node test source/fixtures/source extraction: studentProfileContacts.test; not executed | `Node test root / manual invocation (not executed)` | KEEP | Test root; source extraction/fixtures are required despite no browser import |
| `frontend/vite.config.js` | Vite/Tailwind configuration and 17 HTML build inputs | `frontend/package.json → Vite` | KEEP | Development/configuration/license root; absence of runtime import is not deletion proof |

New after inventory: `frontend/FRONTEND_CLEANUP_AUDIT.md` — KEEP; user-requested report, not a Runtime Entry.

## Module Exports / API Endpoint Evidence

Symbols และ Endpoint literals/templates เป็น Source evidence ไม่ใช่การเรียก API. ตารางนี้คง Export contracts ทั้งหมดของไฟล์ที่ยังอยู่.

| Module | Export Symbols | API Endpoint Literals / Templates |
| --- | --- | --- |
| `frontend/src/api/auth.api.js` | `loginAccount`, `loginStudent`, `registerStudent`, `getCurrentStudent` | `/api/auth/login`<br>`/api/auth/me`<br>`/api/auth/register`<br>`/api/auth/unified-login` |
| `frontend/src/api/client.js` | `API_BASE_URL`, `apiRequest` | — |
| `frontend/src/api/coopActivities.api.js` | `listActivities`, `getActivity`, `createActivity`, `editActivity`, `cancelActivity` | `${root}/staff`<br>`${root}/staff/${encodeURIComponent(id)}`<br>`${root}/staff/${encodeURIComponent(id)}/cancel` |
| `frontend/src/api/coopPrerequisiteCatalog.api.js` | `getCatalogPermissions`, `getStaffPrerequisiteCatalog`, `saveStaffPrerequisiteCourse` | — |
| `frontend/src/api/coopRequest.api.js` | `updateCoopAcademicCourse`, `getCoopPrerequisiteCatalog`, `getClassAdvisorReadiness`, `getDepartmentHead`, `getMyCoopRequests`, `getCoopRequestById`, `createCoopRequest`, `searchCompanies`, `checkCompanyDuplicate`, `getPublishedJobPostingForCoopRequest`, `cancelCoopRequest` | `/api/coop-requests`<br>`/api/coop-requests/me`<br>`/api/coop-requests/class-advisor`<br>`/api/coop-requests/department-head`<br>`/api/coop-requests/prerequisite-catalog`<br>`/api/coop-requests/${encodeURIComponent(id)}`<br>`/api/coop-requests/${encodeURIComponent(id)}/academic-courses/${encodeURIComponent(code)}`<br>`/api/coop-requests/${encodeURIComponent(id)}/cancel`<br>`/api/coop-requests/companies/duplicate-check?name=${encodeURIComponent(name)}`<br>`/api/coop-requests/companies/search?q=${encodeURIComponent(query)}`<br>`/api/coop-requests/job-postings/${encodeURIComponent(id)}` |
| `frontend/src/api/coopTopicExams.api.js` | `topicExamClient` | — |
| `frontend/src/api/departmentHead.api.js` | `loginDepartmentHead`, `getCurrentDepartmentHead`, `getHeadCoopRequests`, `getHeadCoopRequest`, `decideHeadCoopRequest`, `getHeadTeachers`, `updateHeadTeacher` | `/api/department-head/auth/login`<br>`/api/department-head/me`<br>`/api/department-head/coop-requests/${encodeURIComponent(id)}`<br>`/api/department-head/coop-requests/${encodeURIComponent(id)}/${decision}`<br>`/api/department-head/coop-requests?${new URLSearchParams({ status, offset, limit })}`<br>`/api/department-head/teachers/${encodeURIComponent(id)}`<br>`/api/department-head/teachers?${query}` |
| `frontend/src/api/googleAuth.api.js` | `googleConfig`, `googleChallenge`, `googleAuthenticate`, `googleVerifyLink`, `googleConfirmLink`, `googleStudentStatus`, `googleStudentChallenge`, `googleStudentLink`, `googleStudentConfirm`, `googleTeacherStatus`, `googleTeacherChallenge`, `googleTeacherLink`, `googleTeacherConfirm`, `googleStaffStatus`, `googleStaffChallenge`, `googleStaffLink`, `googleStaffConfirm` | `/api/auth/google/challenge`<br>`/api/auth/google/config`<br>`/api/auth/google/link/confirm`<br>`/api/auth/google/link/verify`<br>`/api/auth/google/login`<br>`/api/auth/google/student/challenge`<br>`/api/auth/google/student/link`<br>`/api/auth/google/student/link/confirm`<br>`/api/auth/google/student/status`<br>`/api/auth/google/staff/challenge`<br>`/api/auth/google/staff/link`<br>`/api/auth/google/staff/link/confirm`<br>`/api/auth/google/staff/status`<br>`/api/auth/google/teacher/challenge`<br>`/api/auth/google/teacher/link`<br>`/api/auth/google/teacher/link/confirm`<br>`/api/auth/google/teacher/status` |
| `frontend/src/api/internshipLogs.api.js` | `getLogOverview`, `saveDailyLog`, `submitLogWeek`, `resendMentorLink`, `getMentorWeeks`, `getMentorWeek`, `reviewMentorWeek` | `${root}/days/${encodeURIComponent(date)}`<br>`${root}/mentor-link`<br>`${root}/mentor/weeks`<br>`${root}/mentor/weeks/${encodeURIComponent(id)}`<br>`${root}/mentor/weeks/${encodeURIComponent(id)}/review`<br>`${root}/overview?${new URLSearchParams({ date })}`<br>`${root}/weeks/${date}/submit` |
| `frontend/src/api/jobMatching.api.js` | `getMyJobMatchingSource`, `getPublishedJobs`, `getMyJobMatches` | `/api/job-matches/me/source`<br>`/api/job-matches/me${queryString ? `<br>`/api/job-matches/me/jobs?${query}` |
| `frontend/src/api/mentor.api.js` | `getMyMentor`, `createMentor`, `updateMyMentor`, `deleteMyMentor` | `/api/mentors`<br>`/api/mentors/me` |
| `frontend/src/api/mentorVerification.api.js` | `verifyMentorToken`, `updateMentorProfile`, `confirmMentorVerification` | `/api/mentor-verification/confirm`<br>`/api/mentor-verification/profile`<br>`/api/mentor-verification/verify?${query.toString()}` |
| `frontend/src/api/recruitStudent.api.js` | `submitRecruitment`, `verifyRecruitmentEmail`, `resendRecruitmentVerification` | `/api/job-submissions`<br>`/api/job-submissions/resend-verification`<br>`/api/job-submissions/verify-email` |
| `frontend/src/api/staffCoopRequests.api.js` | `getStaffCoopRequests`, `getStaffCoopRequest`, `cancelStaffCoopRequest` | `/api/staff/coop-requests/${encodeURIComponent(id)}`<br>`/api/staff/coop-requests/${encodeURIComponent(id)}/cancel`<br>`/api/staff/coop-requests?${new URLSearchParams(query)}` |
| `frontend/src/api/staffDocuments.api.js` | `STAFF_TOKEN_KEY`, `staffRequest`, `loginStaff`, `getCurrentStaff`, `getDocumentQueue`, `getDocumentRequest`, `saveCompanyResponse`, `saveStaffDocument`, `getStaffDocumentContent` | `/api/staff/auth/login`<br>`/api/staff/me`<br>`/api/staff/document-requests/${encodeURIComponent(id)}`<br>`/api/staff/document-requests/${encodeURIComponent(id)}/company-response`<br>`/api/staff/document-requests/${encodeURIComponent(id)}/documents/${type}/${mode}${version ? `<br>`/api/staff/document-requests?${new URLSearchParams(query)}` |
| `frontend/src/api/staffTeachers.api.js` | `getStaffTeachers`, `getStaffTeacher`, `getStaffTeacherOptions`, `createStaffTeacher`, `updateStaffTeacher`, `deactivateStaffTeacher`, `resetStaffTeacherPassword` | `/api/staff/teachers`<br>`/api/staff/teachers/options`<br>`/api/staff/teachers/${encodeURIComponent(id)}`<br>`/api/staff/teachers/${encodeURIComponent(id)}/deactivate`<br>`/api/staff/teachers/${encodeURIComponent(id)}/reset-password`<br>`/api/staff/teachers?${query}` |
| `frontend/src/api/studentCoop.api.js` | `getMyCompanyEvaluation`, `saveMyCompanyEvaluation`, `getMyCoopProject`, `saveMyCoopProject`, `getMyProjectAdvisorRequest`, `getProjectAdvisorTeachers`, `requestMyProjectAdvisor`, `getMyCoopProjectFiles`, `uploadMyCoopProjectFile`, `previewMyCoopProjectFile`, `getMyProjectLink`, `saveMyProjectLink` | `/api/student-coop/company-evaluation` |
| `frontend/src/api/studentProfile.api.js` | `getMyStudentProfile`, `updateMyStudentProfile`, `getStudentProfileImage`, `uploadStudentProfileImage`, `uploadStudentResume`, `updateStudentInfo`, `updateStudentProfileAggregate`, `getStudentProfileRecords`, `createStudentProfileRecord`, `updateStudentProfileRecord`, `deleteStudentProfileRecord`, `getStudentProfileDocuments`, `uploadStudentProfileDocument`, `updateStudentProfileDocument`, `deleteStudentProfileDocument`, `downloadStudentProfileDocument`, `previewStudentProfilePdf`, `commitStudentProfilePdf`, `getStudentProfilePdfImportStatus`, `reviewStudentProfilePdfImport`, `getStudentProfilePdfImportHistory` | `/api/student-profile/aggregate`<br>`/api/student-profile/documents`<br>`/api/student-profile/documents/`<br>`/api/student-profile/me`<br>`/api/student-profile/pdf-import/commit`<br>`/api/student-profile/pdf-import/history`<br>`/api/student-profile/pdf-import/preview`<br>`/api/student-profile/pdf-import/review`<br>`/api/student-profile/pdf-import/status`<br>`/api/student-profile/profile-image`<br>`/api/student-profile/resume`<br>`/api/student-profile/student-info` |
| `frontend/src/api/superAdmin.api.js` | `adminRequest` | `/api/admin` |
| `frontend/src/api/supervision.api.js` | `listSupervisionStudents`, `getSupervisionStudent`, `saveSupervision`, `resendSupervisionLink`, `getStudentSupervision`, `getMentorAppointment`, `confirmMentorAppointment`, `getSupervisionResult`, `saveSupervisionResult`, `completeSupervisionResult`, `getSupervisionImage` | `${resultPath(student, row)}/complete`<br>`${root}/mentor/appointment`<br>`${root}/mentor/confirm`<br>`${root}/student`<br>`${root}/teacher/students/${encodeURIComponent(id)}`<br>`${root}/teacher/students/${encodeURIComponent(id)}/appointments/${encodeURIComponent(appointment)}/link`<br>`${root}/teacher/students/${encodeURIComponent(id)}/visits/${visit}`<br>`${root}/teacher/students?${new URLSearchParams({ offset, ...(filters.page_size === undefined ? { limit: 10 } : {}), ...filters })}` |
| `frontend/src/api/teacher.api.js` | `getTeachers` | `/api/teachers` |
| `frontend/src/api/teacherDashboard.api.js` | `getTeacherDashboard` | `/api/teachers/dashboard?${new URLSearchParams(query)}` |
| `frontend/src/api/teacherProjectAdvisor.api.js` | `TEACHER_TOKEN_KEY`, `teacherRequest`, `loginTeacher`, `getCurrentTeacher`, `getTeacherAdvisorRequests`, `getTeacherAdvisorRequest`, `decideTeacherAdvisorRequest`, `getTeacherCoopRequests`, `getTeacherCoopRequest`, `decideTeacherCoopRequest` | `/api/teachers/auth/login`<br>`/api/teachers/me`<br>`/api/teachers/coop-requests/${encodeURIComponent(id)}`<br>`/api/teachers/coop-requests/${encodeURIComponent(id)}/${decision}`<br>`/api/teachers/coop-requests?${listQuery(query)}`<br>`/api/teachers/project-advisor-requests/${encodeURIComponent(id)}`<br>`/api/teachers/project-advisor-requests/${encodeURIComponent(id)}/${decision}`<br>`/api/teachers/project-advisor-requests?${listQuery(query)}` |
| `frontend/src/api/teacherProjectDocuments.api.js` | `listTeacherProjectDocuments`, `readTeacherProjectDocuments`, `readTeacherProjectFile` | `${root}/${encodeURIComponent(id)}/documents/${encodeURIComponent(category)}/files/${encodeURIComponent(file.id)}/${action}?${new URLSearchParams({ revision: file.revision })}`<br>`${root}/${encodeURIComponent(id)}?${new URLSearchParams(query)}`<br>`${root}?${new URLSearchParams(query)}` |
| `frontend/src/auth/googleSession.js` | `acceptGoogleSession` | — |
| `frontend/src/auth/loginSession.js` | `destinations`, `acceptLoginSession` | — |
| `frontend/src/auth/roleAuthStorage.js` | `roleClaims`, `createRoleAuthStorage`, `getRoleToken`, `getApplicationAdminToken`, `clearApplicationAdminSession`, `saveRoleSession`, `clearRoleSession`, `roleSessionStorage`, `watchRoleSession` | — |
| `frontend/src/auth/studentAuthStorage.js` | `STUDENT_AUTH_EVENT_KEY`, `createStudentAuthStorage`, `getStudentToken`, `saveStudentSession`, `clearStudentSession`, `updateStoredStudent`, `subscribeStudentSession` | — |
| `frontend/src/pages/coopAcademicCourses.js` | `COURSE_STATUS_LABELS`, `courseResult`, `academicSummaryNode`, `mountAcademicCourses` | — |
| `frontend/src/pages/coopActivities.js` | `mountCoopActivities` | — |
| `frontend/src/pages/coopActivityView.js` | `categoryLabels`, `statusLabels`, `bangkokLocal`, `activityDate`, `monthRange`, `calendarDays`, `node`, `renderActivity` | — |
| `frontend/src/pages/coopTopicExamView.js` | `reviewLabels`, `examLabels`, `roleLabels`, `transitions`, `name`, `bangkokInput`, `bangkokISO`, `date`, `node`, `safeLink`, `renderDetail` | — |
| `frontend/src/pages/coopTopicExams.js` | `mountTopicExams` | — |
| `frontend/src/pages/departmentHead.js` | `mountDepartmentHead` | — |
| `frontend/src/pages/departmentHeadTeachers.js` | `mountDepartmentHeadTeachers` | — |
| `frontend/src/pages/googleLogin.js` | `googleErrorMessage`, `confirmGoogleLink`, `loadGoogleProvider`, `mountGoogleLogin` | — |
| `frontend/src/pages/internshipLogView.js` | `labels`, `fields`, `displayDate`, `renderEntries`, `renderHistory` | — |
| `frontend/src/pages/jobMatchingExplanation.js` | `renderMatchingAnalysis`, `createJobExplanation` | — |
| `frontend/src/pages/mentorInternshipReview.js` | `initMentorInternshipReview` | — |
| `frontend/src/pages/mentorSupervision.js` | `initMentorSupervision` | — |
| `frontend/src/pages/recruitStudent.js` | `buildRecruitPayload` | — |
| `frontend/src/pages/roleAccount.js` | `mountRoleAccount` | — |
| `frontend/src/pages/staffCoopRequests.js` | `mountStaffCoopRequests` | — |
| `frontend/src/pages/staffDocuments.js` | `mountStaffDocuments` | — |
| `frontend/src/pages/staffGoogleAccount.js` | `mountStaffGoogleAccount` | — |
| `frontend/src/pages/staffTeachers.js` | `mountStaffTeachers` | — |
| `frontend/src/pages/studentAccountOverview.js` | `accountProfileState`, `renderAccountProfile` | — |
| `frontend/src/pages/studentCompanyEvaluation.js` | `initCompanyEvaluation` | — |
| `frontend/src/pages/studentCoopProjectView.js` | `studentTopicExamView`, `renderStudentTopicExam` | — |
| `frontend/src/pages/studentDashboardAccess.js` | `supportsStudentDashboard`, `canUseCoopFeatures`, `canOpenStudentPanel`, `applyStudentDashboardAccess` | — |
| `frontend/src/pages/studentGoogleAccount.js` | `mountStudentGoogleAccount` | — |
| `frontend/src/pages/studentInternshipLog.js` | `initStudentInternshipLog` | — |
| `frontend/src/pages/studentJobRecommendations.js` | `renderMatchingAnalysis`, `createJobCard` | — |
| `frontend/src/pages/studentMentorSync.js` | `createMentorStatusSync` | — |
| `frontend/src/pages/studentOverview.js` | `selectOverviewRequest`, `mountStudentOverview` | — |
| `frontend/src/pages/studentProfileAddress.js` | `addressKeys`, `addressContext`, `addressOptions`, `selectAddress`, `mountProfileAddressSearch` | — |
| `frontend/src/pages/studentProfileAdvisors.js` | `renderProfileAdvisors` | — |
| `frontend/src/pages/studentProfileBirthCalendar.js` | `profileCalendarToday`, `mountProfileBirthCalendar` | — |
| `frontend/src/pages/studentProfileDraft.js` | `PROFILE_INPUTS`, `readProfileInputs`, `writeProfileInputs`, `validateProfileBirthDate`, `StudentProfileDraft` | — |
| `frontend/src/pages/studentProfileFeedback.js` | `notifyProfileChange`, `profileMessage`, `clearProfileFieldError`, `profileFieldError`, `clearProfileErrors`, `profileModalFocus` | — |
| `frontend/src/pages/studentProfilePdfDraft.js` | `pdfFieldSpecs`, `importIdentityKeys`, `importRecordIdentity`, `normalizeImportField`, `buildProfilePdfChanges` | — |
| `frontend/src/pages/studentProfilePdfImport.js` | `mountStudentProfilePdfImport` | — |
| `frontend/src/pages/studentProfileWorkspace.js` | `mountStudentProfileWorkspace` | — |
| `frontend/src/pages/studentProfileWorkspaceDraft.js` | `profileGenderForPrefix`, `proficiencyOptions`, `workspaceFields`, `safeFriendFacebookUrl`, `canonicalWorkspaceValue`, `ProfileSectionDraft`, `validateProfileDocument` | — |
| `frontend/src/pages/studentProjectLinks.js` | `mountStudentProjectLinks` | — |
| `frontend/src/pages/studentSupervision.js` | `initStudentSupervision` | — |
| `frontend/src/pages/superAdmin.js` | `mountSuperAdmin` | — |
| `frontend/src/pages/supervisionResult.js` | `mountSupervisionResult` | — |
| `frontend/src/pages/supervisionView.js` | `appointmentStatus`, `appointmentDate`, `bangkokInputs`, `element`, `renderAppointment`, `renderAppointmentHistory` | — |
| `frontend/src/pages/teacherAccountEditor.js` | `mountTeacherAccountEditor` | — |
| `frontend/src/pages/teacherAdminNavigation.js` | `mountTeacherAdminNavigation` | — |
| `frontend/src/pages/teacherCoop.js` | `mountTeacherCoop` | — |
| `frontend/src/pages/teacherCoopRequests.js` | `mountTeacherCoopRequests` | — |
| `frontend/src/pages/teacherDashboard.js` | `mountTeacherDashboard` | — |
| `frontend/src/pages/teacherGoogleAccount.js` | `mountTeacherGoogleAccount` | — |
| `frontend/src/pages/teacherListPresentation.js` | `createTeacherListPresentation` | — |
| `frontend/src/pages/teacherListView.js` | `mountTeacherListView`, `academicPeriodText`, `studentIdentity`, `createTeacherTable`, `appendTeacherTableRow` | — |
| `frontend/src/pages/teacherNavigation.js` | `mountTeacherNavigation` | — |
| `frontend/src/pages/teacherPassword.js` | `mountTeacherPassword` | — |
| `frontend/src/pages/teacherPdfPreview.js` | `mountTeacherPdfPreview` | — |
| `frontend/src/pages/teacherProfileImage.js` | `mountTeacherProfileImage` | — |
| `frontend/src/pages/teacherProjectDocuments.js` | `mountTeacherProjectDocuments` | — |
| `frontend/src/pages/teacherSearchToolbar.js` | `mountTeacherSearchToolbar` | — |
| `frontend/src/pages/teacherStatus.js` | `teacherStatusTone`, `teacherStatusBadge` | — |
| `frontend/src/pages/teacherSupervision.js` | `mountTeacherSupervision` | — |
| `frontend/src/ui/feedback.js` | `mountContentModal`, `showToast`, `showActionModal`, `setButtonLoading`, `showConfirmModal` | — |
| `frontend/src/ui/navigationScroll.js` | `revealNavigationItem` | — |
| `frontend/src/validators/personName.js` | `MAX_PERSON_NAME_LENGTH`, `isThaiPersonName` | — |
| `frontend/src/validators/projectDocumentUrl.js` | `httpsDocumentUrl`, `documentUrl` | — |
| `frontend/test/studentProfileContacts.test.js` | `mountStudentProfileWorkspace` | — |

## Generated dist — 86 Paths, all retained

Root consumer: `frontend/package.json` → `vite preview`; Build source: `frontend/vite.config.js`. Caller ใช้ Document Root ของ dist. ไม่พบ Direct Caller ไม่ใช่หลักฐานให้ prune chunks.

| Path | Type | Generated Caller / Root | Status / Reason |
| --- | --- | --- | --- |
| `frontend/dist/assets/NotoSansThai-Variable-BmKSpygy.ttf` | Generated ttf | `frontend/dist/assets/main-CrlXhtWl.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/THSarabunNew Bold-DqtAi7V8.ttf` | Generated ttf | `frontend/dist/assets/main-CrlXhtWl.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/THSarabunNew BoldItalic-C3najX08.ttf` | Generated ttf | `frontend/dist/assets/main-CrlXhtWl.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/THSarabunNew Italic-AiCVEhQS.ttf` | Generated ttf | `frontend/dist/assets/main-CrlXhtWl.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/THSarabunNew-COwRCkXB.ttf` | Generated ttf | `frontend/dist/assets/main-CrlXhtWl.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/account_overview-BDTKn5Uq.css` | Generated css | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/auth-DAYBYi5g.css` | Generated css | `frontend/dist/login.html`<br>`frontend/dist/register.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/auth.api-BEPMBYrw.js` | Generated js | `frontend/dist/assets/index-CbNGos1g.js`<br>`frontend/dist/assets/login-B9TH6RZt.js`<br>`frontend/dist/assets/register-CTw6344T.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/index.html`<br>`frontend/dist/login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/client-BBFxzhne.js` | Generated js | `frontend/dist/assets/auth.api-BEPMBYrw.js`<br>`frontend/dist/assets/coopActivities-ZFvHBbln.js`<br>`frontend/dist/assets/coopTopicExams-9LXv28Js.js`<br>`frontend/dist/assets/coop_academic-BXZLqElm.js`<br>`frontend/dist/assets/departmentHead-CKrUKeoO.js`<br>`frontend/dist/assets/departmentHead-x3mW4VDL.js`<br>`frontend/dist/assets/googleLogin-kPsudntB.js`<br>`frontend/dist/assets/index-CbNGos1g.js`<br>`frontend/dist/assets/internshipLogView-vvqZDJF6.js`<br>`frontend/dist/assets/mentorVerifyUser-Batg-5pC.js`<br>`frontend/dist/assets/recruitStudent.api-CADBwqw7.js`<br>`frontend/dist/assets/roleAccount-BViVzevH.js`<br>`frontend/dist/assets/roleAccount-DYXUOzkb.js`<br>`frontend/dist/assets/roleAuthStorage-BwDdbvXL.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/superAdmin.api-Cu77mLwn.js`<br>`frontend/dist/assets/supervisionView-C-qY6M5Q.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/assets/teacherProjectAdvisor.api-DLwE4l7N.js`<br>`frontend/dist/index.html`<br>`frontend/dist/login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/recruit_student/recruit_verify_email.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/coopActivities-BsfkTfoW.css` | Generated css | `frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/coopActivities-ZFvHBbln.js` | Generated js | `frontend/dist/assets/departmentStaff-CbXbz-6I.js`<br>`frontend/dist/assets/departmentStaff-YEgXujdX.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/coopTopicExams-9LXv28Js.js` | Generated js | `frontend/dist/assets/departmentStaff-CbXbz-6I.js`<br>`frontend/dist/assets/departmentStaff-YEgXujdX.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/superAdmin-B1cBYxPy.js`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/coopTopicExams-BEwVuIcE.css` | Generated css | `frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/coop_academic-BXZLqElm.js` | Generated js | `frontend/dist/assets/departmentHead-CKrUKeoO.js`<br>`frontend/dist/assets/departmentStaff-YEgXujdX.js`<br>`frontend/dist/assets/roleAccount-BViVzevH.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/assets/teacherCoopRequests-DQif2_tf.js`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/coop_academic-Bm_G5clL.css` | Generated css | `frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/departmentHead-CKrUKeoO.js` | Generated js | `frontend/dist/src/department_head/department_head.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/departmentHead-x3mW4VDL.js` | Generated js | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/departmentStaff-CbXbz-6I.js` | Generated js | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/departmentStaff-DtIzqrYn.css` | Generated css | `frontend/dist/src/department_staff/department_staff.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/departmentStaff-YEgXujdX.js` | Generated js | `frontend/dist/src/department_staff/department_staff.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/feedback-CUQPlHFG.js` | Generated js | `frontend/dist/assets/coopActivities-ZFvHBbln.js`<br>`frontend/dist/assets/coopTopicExams-9LXv28Js.js`<br>`frontend/dist/assets/coop_academic-BXZLqElm.js`<br>`frontend/dist/assets/departmentStaff-CbXbz-6I.js`<br>`frontend/dist/assets/departmentStaff-YEgXujdX.js`<br>`frontend/dist/assets/googleLogin-kPsudntB.js`<br>`frontend/dist/assets/login-B9TH6RZt.js`<br>`frontend/dist/assets/mentorVerifyUser-Batg-5pC.js`<br>`frontend/dist/assets/recruitStudent-DZv9rvW9.js`<br>`frontend/dist/assets/register-CTw6344T.js`<br>`frontend/dist/assets/roleAccount-BViVzevH.js`<br>`frontend/dist/assets/roleAccount-DYXUOzkb.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/superAdmin-B1cBYxPy.js`<br>`frontend/dist/assets/supervisionResult-CrV4MBKb.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/assets/teacherCoopRequests-DQif2_tf.js`<br>`frontend/dist/assets/teacherCoopRequests-DrMb64Em.js`<br>`frontend/dist/login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/googleLogin-kPsudntB.js` | Generated js | `frontend/dist/assets/login-B9TH6RZt.js`<br>`frontend/dist/assets/register-CTw6344T.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/index-CU_y3Czm.css` | Generated css | `frontend/dist/index.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/index-CbNGos1g.js` | Generated js | `frontend/dist/index.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/internshipLogView-B3GCZmoM.css` | Generated css | `frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/internshipLogView-vvqZDJF6.js` | Generated js | `frontend/dist/assets/mentorVerifyUser-Batg-5pC.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/legacyLogin-vPSw1SY_.js` | Generated js | `frontend/dist/department-head-login.html`<br>`frontend/dist/staff-login.html`<br>`frontend/dist/teacher-login.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/legal-BR9UptIC.css` | Generated css | `frontend/dist/privacy.html`<br>`frontend/dist/terms.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/login-B9TH6RZt.js` | Generated js | `frontend/dist/login.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/logo_kiwi-Dov6wizJ.png` | Generated png | `frontend/dist/index.html`<br>`frontend/dist/login.html`<br>`frontend/dist/privacy.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/recruit_student/recruit_verify_email.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html`<br>`frontend/dist/terms.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/main-CrlXhtWl.css` | Generated css | `frontend/dist/index.html`<br>`frontend/dist/login.html`<br>`frontend/dist/privacy.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/recruit_student/recruit_verify_email.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html`<br>`frontend/dist/terms.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/mentorVerifyUser-Batg-5pC.js` | Generated js | `frontend/dist/src/mentor_coop/mentor_verify_user.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/mentorVerifyUser-Bs0zFtrR.css` | Generated css | `frontend/dist/src/mentor_coop/mentor_verify_user.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/modulepreload-polyfill-P2Xu9kJm.js` | Generated js | `frontend/dist/assets/departmentHead-CKrUKeoO.js`<br>`frontend/dist/assets/departmentHead-x3mW4VDL.js`<br>`frontend/dist/assets/departmentStaff-CbXbz-6I.js`<br>`frontend/dist/assets/departmentStaff-YEgXujdX.js`<br>`frontend/dist/assets/index-CbNGos1g.js`<br>`frontend/dist/assets/login-B9TH6RZt.js`<br>`frontend/dist/assets/mentorVerifyUser-Batg-5pC.js`<br>`frontend/dist/assets/recruitStudent-DZv9rvW9.js`<br>`frontend/dist/assets/recruitVerifyEmail-B_1cvdrl.js`<br>`frontend/dist/assets/register-CTw6344T.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/superAdmin-B1cBYxPy.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/department-head-login.html`<br>`frontend/dist/index.html`<br>`frontend/dist/login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/recruit_student/recruit_verify_email.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html`<br>`frontend/dist/staff-login.html`<br>`frontend/dist/teacher-login.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/navigationScroll-Cf-rrMR7.js` | Generated js | `frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/superAdmin-B1cBYxPy.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/personName-D7Hpy79g.js` | Generated js | `frontend/dist/assets/register-CTw6344T.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/register.html`<br>`frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/recruitStudent-DZv9rvW9.js` | Generated js | `frontend/dist/src/recruit_student/recruit_student.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/recruitStudent-nKaVZNSp.css` | Generated css | `frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/recruit_student/recruit_verify_email.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/recruitStudent.api-CADBwqw7.js` | Generated js | `frontend/dist/assets/recruitStudent-DZv9rvW9.js`<br>`frontend/dist/assets/recruitVerifyEmail-B_1cvdrl.js`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/recruit_student/recruit_verify_email.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/recruitVerifyEmail-B_1cvdrl.js` | Generated js | `frontend/dist/src/recruit_student/recruit_verify_email.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/register-CTw6344T.js` | Generated js | `frontend/dist/register.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/roleAccount-BViVzevH.js` | Generated js | `frontend/dist/assets/departmentHead-CKrUKeoO.js`<br>`frontend/dist/assets/departmentStaff-YEgXujdX.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/roleAccount-DStkGYTQ.css` | Generated css | `frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/roleAccount-DYXUOzkb.js` | Generated js | `frontend/dist/assets/departmentHead-x3mW4VDL.js`<br>`frontend/dist/assets/departmentStaff-CbXbz-6I.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/roleAuthStorage-BwDdbvXL.js` | Generated js | `frontend/dist/assets/coopActivities-ZFvHBbln.js`<br>`frontend/dist/assets/coopTopicExams-9LXv28Js.js`<br>`frontend/dist/assets/departmentHead-CKrUKeoO.js`<br>`frontend/dist/assets/departmentHead-x3mW4VDL.js`<br>`frontend/dist/assets/departmentStaff-CbXbz-6I.js`<br>`frontend/dist/assets/departmentStaff-YEgXujdX.js`<br>`frontend/dist/assets/googleLogin-kPsudntB.js`<br>`frontend/dist/assets/roleAccount-BViVzevH.js`<br>`frontend/dist/assets/roleAccount-DYXUOzkb.js`<br>`frontend/dist/assets/superAdmin-B1cBYxPy.js`<br>`frontend/dist/assets/superAdmin.api-Cu77mLwn.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/assets/teacherCoopRequests-DQif2_tf.js`<br>`frontend/dist/assets/teacherCoopRequests-DrMb64Em.js`<br>`frontend/dist/assets/teacherProjectAdvisor.api-DLwE4l7N.js`<br>`frontend/dist/login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/studentCoop-BZ7BRePJ.js` | Generated js | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/studentCoop-BZcUVlvi.css` | Generated css | `frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/studentCoop-D3m7pQU1.js` | Generated js | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/studentCoop-D_WmHjmJ.js` | Generated js | `frontend/dist/src/student_coop/student_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/superAdmin-B1cBYxPy.js` | Generated js | `frontend/dist/src/super_admin/super_admin.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/superAdmin-BC6KgXhf.css` | Generated css | `frontend/dist/src/super_admin/super_admin.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/superAdmin.api-Cu77mLwn.js` | Generated js | `frontend/dist/assets/superAdmin-B1cBYxPy.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/supervisionResult-CrV4MBKb.js` | Generated js | `frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/supervisionView-C-qY6M5Q.js` | Generated js | `frontend/dist/assets/mentorVerifyUser-Batg-5pC.js`<br>`frontend/dist/assets/studentCoop-BZ7BRePJ.js`<br>`frontend/dist/assets/studentCoop-D3m7pQU1.js`<br>`frontend/dist/assets/studentCoop-D_WmHjmJ.js`<br>`frontend/dist/assets/supervisionResult-CrV4MBKb.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/supervisionView-CUXkqgLo.css` | Generated css | `frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/teacherCoop-3ZG5Oavf.js` | Generated js | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/teacherCoop-DwSryh2E.js` | Generated js | `frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/teacherCoopRequests-DQif2_tf.js` | Generated js | `frontend/dist/assets/departmentHead-CKrUKeoO.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/teacherCoopRequests-DrMb64Em.js` | Generated js | `frontend/dist/assets/departmentHead-x3mW4VDL.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/assets/teacherProjectAdvisor.api-DLwE4l7N.js` | Generated js | `frontend/dist/assets/departmentHead-CKrUKeoO.js`<br>`frontend/dist/assets/departmentHead-x3mW4VDL.js`<br>`frontend/dist/assets/supervisionView-C-qY6M5Q.js`<br>`frontend/dist/assets/teacherCoop-3ZG5Oavf.js`<br>`frontend/dist/assets/teacherCoop-DwSryh2E.js`<br>`frontend/dist/assets/teacherCoopRequests-DQif2_tf.js`<br>`frontend/dist/assets/teacherCoopRequests-DrMb64Em.js`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/mentor_coop/mentor_verify_user.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/department-head-login.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/noto-sans-thai/NotoSansThai-Variable.ttf` | Generated ttf | `frontend/dist/fonts/noto-sans-thai/fonts.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/noto-sans-thai/OFL.txt` | Generated txt | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/noto-sans-thai/fonts.css` | Generated css | `frontend/dist/department-head-login.html`<br>`frontend/dist/staff-login.html`<br>`frontend/dist/teacher-login.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/th-sarabun-new/GPL-2.0.txt` | Generated txt | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/th-sarabun-new/LICENSE.txt` | Generated txt | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/th-sarabun-new/THSarabunNew Bold.ttf` | Generated ttf | `frontend/dist/fonts/th-sarabun-new/fonts.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf` | Generated ttf | `frontend/dist/fonts/th-sarabun-new/fonts.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/th-sarabun-new/THSarabunNew Italic.ttf` | Generated ttf | `frontend/dist/fonts/th-sarabun-new/fonts.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/th-sarabun-new/THSarabunNew.ttf` | Generated ttf | `frontend/dist/fonts/th-sarabun-new/fonts.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/fonts/th-sarabun-new/fonts.css` | Generated css | `frontend/dist/fonts/noto-sans-thai/fonts.css` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/index.html` | Generated html | `frontend/dist/index.html`<br>`frontend/dist/login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/department_staff/department_staff.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/recruit_student/recruit_verify_email.html`<br>`frontend/dist/src/student_coop/student_coop.html`<br>`frontend/dist/src/super_admin/super_admin.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/login.html` | Generated html | `frontend/dist/department-head-login.html`<br>`frontend/dist/register.html`<br>`frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/src/teacher_coop/teacher_coop.html`<br>`frontend/dist/staff-login.html`<br>`frontend/dist/teacher-login.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/privacy.html` | Generated html | `frontend/dist/terms.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/register.html` | Generated html | `frontend/dist/login.html`<br>`frontend/dist/privacy.html`<br>`frontend/dist/src/recruit_student/recruit_student.html`<br>`frontend/dist/terms.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/department_head/department_head.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/department_staff/department_staff.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/mentor_coop/mentor_verify_user.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/recruit_student/recruit_student.html` | Generated html | `frontend/dist/index.html`<br>`frontend/dist/src/recruit_student/recruit_student.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/recruit_student/recruit_verify_email.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/student_coop/student_coop.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/super_admin/super_admin.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/src/teacher_coop/teacher_coop.html` | Generated html | `frontend/dist/src/department_head/department_head.html`<br>`frontend/dist/src/super_admin/super_admin.html` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/staff-login.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/teacher-login.html` | Generated html | `frontend/package.json → vite preview / generated bundle set` | GENERATED — retained; Preview consumer / snapshot coherence |
| `frontend/dist/terms.html` | Generated html | `frontend/dist/privacy.html` | GENERATED — retained; Preview consumer / snapshot coherence |

## Dependencies / npm Caches — 2,534 Paths, all retained

ตามข้อยกเว้นของงาน อ่านเฉพาะ File/Directory status ไม่อ่าน Source ทุก Package. กลุ่มต่อไปนี้ให้ Purpose/Owner/Status ร่วมกันและแสดง Path เต็มทุกไฟล์. ไม่ใช่ผลยืนยัน Dependency integrity/tests. Root direct packages: axios, vite, tailwindcss, @tailwindcss/vite. Transitives/Windows binaries/CLI shims/licenses คงไว้ทั้งหมด.

### .bin — 12 files

**KEEP**. Purpose: npm CLI launchers. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/.bin/jiti
frontend/node_modules/.bin/jiti.cmd
frontend/node_modules/.bin/jiti.ps1
frontend/node_modules/.bin/nanoid
frontend/node_modules/.bin/nanoid.cmd
frontend/node_modules/.bin/nanoid.ps1
frontend/node_modules/.bin/rolldown
frontend/node_modules/.bin/rolldown.cmd
frontend/node_modules/.bin/rolldown.ps1
frontend/node_modules/.bin/vite
frontend/node_modules/.bin/vite.cmd
frontend/node_modules/.bin/vite.ps1
```

### .cache — 1515 files

**GENERATED — retained**. Purpose: npm/Vite-generated cache/metadata. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/.cache/fitm-friend-name-current/HANDOFF_fitm-intern.md
frontend/node_modules/.cache/fitm-friend-name-current/frontend__src__pages__studentProfileWorkspace.js
frontend/node_modules/.cache/fitm-friend-name-current/frontend__src__pages__studentProfileWorkspaceDraft.js
frontend/node_modules/.cache/fitm-friend-name-current/frontend__test__studentProfileContacts.test.js
frontend/node_modules/.cache/fitm-friend-name-current/hashes.json
frontend/node_modules/.cache/fitm-friend-name-current/status.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/HANDOFF_fitm-intern.md
frontend/node_modules/.cache/fitm-friend-nickname-current/backend__test__studentProfileContacts.test.js
frontend/node_modules/.cache/fitm-friend-nickname-current/browser.cjs
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ActorSafetyLists/9.8200.9609/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ActorSafetyLists/9.8200.9609/listdata.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ActorSafetyLists/9.8200.9609/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/AmountExtractionHeuristicRegexes/4/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/AmountExtractionHeuristicRegexes/4/heuristic_regexes.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/AmountExtractionHeuristicRegexes/4/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/BrowserMetrics-spare.pma
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CaptchaProviders/8.5419.4434/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CaptchaProviders/8.5419.4434/captcha_providers.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CaptchaProviders/8.5419.4434/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CertificateRevocation/10882/LICENSE
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CertificateRevocation/10882/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CertificateRevocation/10882/crl-set
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CertificateRevocation/10882/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Crashpad/metadata
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Crashpad/settings.dat
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/CrashpadMetrics-active.pma
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Crowd Deny/2026.11.2.137/Preload Data
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Crowd Deny/2026.11.2.137/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Crowd Deny/2026.11.2.137/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Account Web Data
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Account Web Data-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Affiliation Database
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Affiliation Database-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/AutofillAiModelCache/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/AutofillAiModelCache/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/AutofillStrikeDatabase/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/AutofillStrikeDatabase/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/BookmarkMergedSurfaceOrdering
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/BudgetDatabase/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/BudgetDatabase/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000002
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000003
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000004
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000005
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000006
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000007
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000008
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000009
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_00000a
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_00000b
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_00000c
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_00000d
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_00000e
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_00000f
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/f_000010
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/Cache_Data/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/No_Vary_Search/journal.baj
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Cache/No_Vary_Search/snapshot.baf
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/ClientCertificates/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/ClientCertificates/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/073419d4c16807d1_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/12ac66db8ea8e4f2_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/140115195b0efd8c_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/152c03911faa61aa_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/1ac7b0957b813d87_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/246c3e805aedf893_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/27a62eb1e1196377_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/425b229c4387e694_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/4e695079179c3e71_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/6470308c63c1f9b5_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/6f58780c3c33421a_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/7053558c83418126_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/7aa12ce28ba1f951_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/896eb496fb4868bf_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/adee48db22e7c03c_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/ba678a2fbd8c358c_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/bea1ec46d4e6d387_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/c83aa8e4ea199e6b_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/d252202e1d4f2774_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/ddf72aa892c19569_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/e050efcd2e471ed3_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/e9e14cfb91823db9_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/js/index-dir/the-real-index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/wasm/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Code Cache/wasm/index-dir/the-real-index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DIPS
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnGraphiteCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnGraphiteCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnGraphiteCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnGraphiteCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnGraphiteCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnWebGPUCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnWebGPUCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnWebGPUCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnWebGPUCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/DawnWebGPUCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Download Service/EntryDB/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Download Service/EntryDB/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Rules/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Rules/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Rules/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Rules/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Rules/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Scripts/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Scripts/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Scripts/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Scripts/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension Scripts/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension State/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension State/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension State/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension State/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extension State/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/af/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/am/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ar/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/as/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/az/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/be/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/bg/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/bn/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ca/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/cs/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/cy/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/da/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/de/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/el/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en_CA/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en_GB/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en_US/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/es/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/es_419/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/et/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/eu/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fa/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fi/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fil/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fr_CA/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/gl/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/gu/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hi/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hu/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hy/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/id/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/is/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/it/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/iw/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ja/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ka/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/kk/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/km/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/kn/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ko/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/lo/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/lt/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/lv/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/mk/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ml/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/mn/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/mr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ms/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/my/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ne/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/nl/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/no/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/or/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pa/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pl/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pt_BR/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pt_PT/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ro/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ru/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/si/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sk/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sl/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sq/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sv/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sw/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ta/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/te/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/th/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/tr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/uk/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ur/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/uz/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/vi/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zh_CN/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zh_HK/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zh_TW/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zu/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_metadata/computed_hashes.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/dasherSettingSchema.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/offscreendocument.html
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/offscreendocument_main.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/page_embed_script.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/service_worker_bin_prod.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/bg/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ca/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/cs/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/da/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/de/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/el/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/en/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/en_GB/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/es/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/es_419/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/et/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/fi/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/fil/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/fr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/hi/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/hr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/hu/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/id/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/it/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ja/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ko/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/lt/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/lv/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/nb/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/nl/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/pl/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/pt_BR/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/pt_PT/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ro/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ru/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sk/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sl/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sv/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/th/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/tr/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/uk/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/vi/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/zh_CN/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/zh_TW/messages.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_metadata/computed_hashes.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/craw_background.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/craw_window.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/css/craw_window.css
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/html/craw_window.html
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/flapper.gif
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/icon_128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/icon_16.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_close.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_hover.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_maximize.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_pressed.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Favicons
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Favicons-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GCM Store/Encryption/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GCM Store/Encryption/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GCM Store/Encryption/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GCM Store/Encryption/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GCM Store/Encryption/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GPUCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GPUCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GPUCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GPUCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/GPUCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/History
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/History-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Storage/leveldb/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Storage/leveldb/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Storage/leveldb/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Storage/leveldb/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Local Storage/leveldb/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Login Data
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Login Data For Account
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Login Data For Account-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Login Data-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network Action Predictor
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network Action Predictor-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Cookies
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Cookies-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Device Bound Sessions
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Device Bound Sessions-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Network Persistent State
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/NetworkDataMigrated
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Reporting and NEL
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Reporting and NEL-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/TransportSecurity
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Trust Tokens
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Network/Trust Tokens-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/PersistentOriginTrials/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/PersistentOriginTrials/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Preferences
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/PreferredApps
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/README
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Safe Browsing Network/NetworkDataMigrated
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Secure Preferences
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Segmentation Platform/SegmentInfoDB/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Segmentation Platform/SegmentInfoDB/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Segmentation Platform/SignalDB/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Segmentation Platform/SignalDB/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Segmentation Platform/SignalStorageConfigDB/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Segmentation Platform/SignalStorageConfigDB/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/ServerCertificate
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/ServerCertificate-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/Database/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/Database/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/Database/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/Database/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/Database/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/ScriptCache/2cc80dabc69f58b6_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/ScriptCache/4cb013792b196a35_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/ScriptCache/4cb013792b196a35_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/ScriptCache/f1cdccba37924bda_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/ScriptCache/f1cdccba37924bda_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/ScriptCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Service Worker/ScriptCache/index-dir/the-real-index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Session Storage/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Session Storage/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Session Storage/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Session Storage/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Session Storage/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sessions/Session_13438326799600629
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sessions/Tabs_13438327010877494
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sessions_Encrypted/Session_13438326799605537
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sessions_Encrypted/Tabs_13438327010879559
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Shared Dictionary/cache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Shared Dictionary/cache/index-dir/the-real-index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Shared Dictionary/db
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Shared Dictionary/db-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Shortcuts
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Shortcuts-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Site Characteristics Database/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Site Characteristics Database/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Site Characteristics Database/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Site Characteristics Database/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Site Characteristics Database/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/js/5dea14b9816ec6d9_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/js/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/js/index-dir/the-real-index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/wasm/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/wasm/index-dir/the-real-index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Device Bound Sessions
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Device Bound Sessions-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Network Persistent State
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/NetworkDataMigrated
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Trust Tokens
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Trust Tokens-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/cache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/cache/index-dir/the-real-index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/db
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/db-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/declarative_performance_observer.db
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/declarative_performance_observer.db-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sync Data/LevelDB/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sync Data/LevelDB/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sync Data/LevelDB/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sync Data/LevelDB/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Sync Data/LevelDB/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Top Sites
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Top Sites-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Data
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/Web Data-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/WebStorage/QuotaManager
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/WebStorage/QuotaManager-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/chrome_cart_db/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/chrome_cart_db/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/commerce_subscription_db/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/commerce_subscription_db/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/declarative_performance_observer.db
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/declarative_performance_observer.db-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/discount_infos_db/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/discount_infos_db/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/discounts_db/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/discounts_db/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/heavy_ad_intervention_opt_out.db
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/heavy_ad_intervention_opt_out.db-journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/optimization_guide_hint_cache_store/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/optimization_guide_hint_cache_store/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/parcel_tracking_db/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/parcel_tracking_db/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/metadata/000003.log
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/metadata/CURRENT
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/metadata/LOCK
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/metadata/LOG
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Default/shared_proto_db/metadata/MANIFEST-000001
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/FileTypePolicies/145.0.7584.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/FileTypePolicies/145.0.7584.0/download_file_types.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/FileTypePolicies/145.0.7584.0/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/FirstPartySetsPreloaded/2025.7.24.0/LICENSE
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/FirstPartySetsPreloaded/2025.7.24.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/FirstPartySetsPreloaded/2025.7.24.0/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/FirstPartySetsPreloaded/2025.7.24.0/sets.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.db
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.db-wal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.journal
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GrShaderCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GrShaderCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GrShaderCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GrShaderCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/GrShaderCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Last Browser
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Last Version
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Local State
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/MEIPreload/1.1.0.3/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/MEIPreload/1.1.0.3/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/MEIPreload/1.1.0.3/preloaded_data.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OnDeviceHeadSuggestModel/20251024.824731831.14/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OnDeviceHeadSuggestModel/20251024.824731831.14/cr_th_500000_index.bin
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OnDeviceHeadSuggestModel/20251024.824731831.14/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/laya_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/manifest.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/prompt_gemma4_12b_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/prompt_gemma4_4b_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/prompt_gemma4_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/prompt_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/proofreader_small_expert_model_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/scam_detection_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/speech_recognition_small_expert_model_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/summarizer_gemma4_12b_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/summarizer_gemma4_4b_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/summarizer_gemma4_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/summarizer_nano_v3_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/summarizer_small_expert_model_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_gemma4_12b_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_gemma4_4b_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_gemma4_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_solution_config.binarypb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationHints/773/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationHints/773/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/OptimizationHints/773/optimization-hints.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PKIMetadata/1825/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PKIMetadata/1825/crs.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PKIMetadata/1825/ct_config.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PKIMetadata/1825/kp_pinslist.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PKIMetadata/1825/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PKIMetadata/1825/mtc_config.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PrivacySandboxAttestationsPreloaded/2025.6.16.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PrivacySandboxAttestationsPreloaded/2025.6.16.0/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/PrivacySandboxAttestationsPreloaded/2025.6.16.0/privacy-sandbox-attestations.dat
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/SSLErrorAssistant/7/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/SSLErrorAssistant/7/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/SSLErrorAssistant/7/ssl_error_assistant.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/ChromeExtMalware.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/ChromeExtMalware.store.32_13438326934987635
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlBilling.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlBilling.store.4_13438326934981662
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlCsdAllowlist.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlCsdAllowlist.store.32_13438326934970695
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlCsdAllowlist.store.4_13438326934969890
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlCsdDownloadAllowlist.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlCsdDownloadAllowlist.store.32_13438326934976898
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlHighConfidenceAllowlist.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlHighConfidenceAllowlist.store.32_13438326935045584
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlMalBin.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlMalBin.store.4_13438326935004992
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlMalware.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlMalware.store.4_13438326935026245
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlSoceng.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlSoceng.store.4_13438326935404369
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlSubresourceFilter.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlSubresourceFilter.store.4_13438326934950185
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlSuspiciousSite.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlSuspiciousSite.store.4_13438326935008738
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlUws.store
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Safe Browsing/UrlUws.store.4_13438326935012812
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/SafetyTips/3092/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/SafetyTips/3092/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/SafetyTips/3092/safety_tips.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ShaderCache/data_0
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ShaderCache/data_1
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ShaderCache/data_2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ShaderCache/data_3
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ShaderCache/index
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Subresource Filter/Indexed Rules/38/9.73.1/Ruleset Data
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Subresource Filter/Unindexed Rules/9.73.1/Filtering Rules
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Subresource Filter/Unindexed Rules/9.73.1/LICENSE.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Subresource Filter/Unindexed Rules/9.73.1/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Subresource Filter/Unindexed Rules/9.73.1/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/TrustTokenKeyCommitments/2026.10.12.1/LICENSE
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/TrustTokenKeyCommitments/2026.10.12.1/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/TrustTokenKeyCommitments/2026.10.12.1/keys.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/TrustTokenKeyCommitments/2026.10.12.1/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/Variations
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/VariationsSafeSeedV2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/VariationsSeedV2
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/background_compiled.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/bindings_main.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/bindings_main.wasm
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/offscreen.html
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/offscreen_compiled.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/streaming_worklet_processor.js
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/voices.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/WasmTtsEngine/20261016.1/wasm_tts_manifest_v3.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/english_wikipedia.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/female_names.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/male_names.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/passwords.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/ranked_dicts
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/surnames.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/ZxcvbnData/3/us_tv_and_film.txt
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/152a543fab548ee3391ce32577f9ede7dc4d6deb637bde157ee42b704a0a4885
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/261bea60d22ebca3a95ce335c03ec751a0b58b2b7bdbd6ea51dfa54381b07775
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/2a975965b3cb0d72523ce38d4858784c7cff7cfd30d0a22cedf851ddd9fac293
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/37d183b933697a62791bf4d91eef0f197685818a1d70405561412344dad3e0a9
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/38c89b12bb20a8f2751c9c7cd2e31c173a47af08c115e1ecccc2f5151a2cf2c6
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/3b1293b1cd2b0b9ebc8c64bf5c6a0407ffad78a0364bbac71c5fe7d3e1bd7657
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/3eb16d6c28b502ac4cfee8f4a148df05f4d93229fa36a71db8b08d06329ff18a
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/52f4029c0cd6b809031122251e28ae95275e6a9f9493e599c379150d6cf69f62
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/545666a4efd056351597bb386aea1368105ededc976ed5650d8682daab9f37ff
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/56c21927faa028be6ce18c931660eec37e41da4bfbfd47cafa48350f828c0dbd
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/7b05c14dba04ed522210b733f004cb0e74d7679a653b19bd029f9bc0e6b19903
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/85daef3a7c36299d39d45219b6d1276396c584376c683798c184b5490e7bc773
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/abd93867c038d4d17c101ace2226d7e21303d984d7097271392bae6be478495b
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/ae216724654f3e52d3c502328caf83f773e66cc5818c38850165864005a35169
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/bbab50a2d04d1ae9ba615ed9ccf1bb91f50f947c0e888ce9af208c0d8a7a355f
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/bc0f153d7ae7d4e4acda32bcaaccd4588dd798c17037b06a803cf567915cef27
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/c1d06372335775cfd1512f62e8a0464d08f5058a6a622904f2357fb2c3aa6b09
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/c47b0c441faac9da22d85f7979b70fa7432786c8b7ec7ac0ed4760a9168fc0df
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/c52c62a7c50daf7d3f73ec16977cd4b0ea401710807d5dbe3850941dd1b73a70
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/d3d7173b45515677b8bdc6bb426086249f99d9e7dbd40987f76709589d5ba687
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/component_crx_cache/metadata.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/en-US-10-2.bdic
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/extensions_crx_cache/metadata.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-af.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-as.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-be.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-bg.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-bn.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-cs.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-cu.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-cy.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-da.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-de-1901.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-de-1996.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-de-ch-1901.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-el.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-en-gb.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-en-us.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-es.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-et.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-eu.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-fr.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-ga.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-gl.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-gu.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-hi.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-hr.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-hu.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-hy.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-it.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-ka.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-kn.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-la.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-lt.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-lv.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-ml.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-mn-cyrl.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-mr.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-mul-ethi.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-nb.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-nl.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-nn.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-or.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-pa.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-pt.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-ru.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-sk.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-sl.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-sq.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-sv.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-ta.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-te.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-tk.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-uk.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/hyph-und-ethi.hyb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/hyphen-data/120.0.6050.0/manifest.json
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/2/3C328637DEEB4DFB/8E198FA12C14EDA5/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/2/3C328637DEEB4DFB/8E198FA12C14EDA5/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/20/3C328637DEEB4DFB/8D33887302E19485/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/20/3C328637DEEB4DFB/8D33887302E19485/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/25/3C328637DEEB4DFB/95428CA6279612AC/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/25/3C328637DEEB4DFB/95428CA6279612AC/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/25/3C328637DEEB4DFB/95428CA6279612AC/visual_model_desktop.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/26/3C328637DEEB4DFB/2767EE358FE6ED29/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/26/3C328637DEEB4DFB/2767EE358FE6ED29/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/43/3C328637DEEB4DFB/B3C585DEE21003C7/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/43/3C328637DEEB4DFB/B3C585DEE21003C7/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/43/3C328637DEEB4DFB/B3C585DEE21003C7/sentencepiece.model
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/45/3C328637DEEB4DFB/B3381D9EB82FB3B8/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/45/3C328637DEEB4DFB/B3381D9EB82FB3B8/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/58/3C328637DEEB4DFB/1E5E78297E67ACB9/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/58/3C328637DEEB4DFB/1E5E78297E67ACB9/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/9/3C328637DEEB4DFB/5CDB78DD3B59CEF9/model-info.pb
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/optimization_guide_model_store/9/3C328637DEEB4DFB/5CDB78DD3B59CEF9/model.tflite
frontend/node_modules/.cache/fitm-friend-nickname-current/chrome/segmentation_platform/ukm_db
frontend/node_modules/.cache/fitm-friend-nickname-current/friends-390.png
frontend/node_modules/.cache/fitm-friend-nickname-current/frontend__src__pages__studentProfileWorkspace.js
frontend/node_modules/.cache/fitm-friend-nickname-current/frontend__src__pages__studentProfileWorkspaceDraft.js
frontend/node_modules/.cache/fitm-friend-nickname-current/frontend__test__studentProfileContacts.test.js
frontend/node_modules/.cache/fitm-friend-nickname-current/hashes.json
frontend/node_modules/.cache/fitm-friend-nickname-current/status.txt
frontend/node_modules/.cache/fitm-generated-address-current/HANDOFF_fitm-intern.md
frontend/node_modules/.cache/fitm-generated-address-current/README.md
frontend/node_modules/.cache/fitm-generated-address-current/address-1280.png
frontend/node_modules/.cache/fitm-generated-address-current/address-390.png
frontend/node_modules/.cache/fitm-generated-address-current/browser.cjs
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ActorSafetyLists/9.8200.9609/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ActorSafetyLists/9.8200.9609/listdata.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ActorSafetyLists/9.8200.9609/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/AmountExtractionHeuristicRegexes/4/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/AmountExtractionHeuristicRegexes/4/heuristic_regexes.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/AmountExtractionHeuristicRegexes/4/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/BrowserMetrics-spare.pma
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CaptchaProviders/8.5419.4434/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CaptchaProviders/8.5419.4434/captcha_providers.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CaptchaProviders/8.5419.4434/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CertificateRevocation/10882/LICENSE
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CertificateRevocation/10882/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CertificateRevocation/10882/crl-set
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CertificateRevocation/10882/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Crashpad/metadata
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Crashpad/settings.dat
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/CrashpadMetrics-active.pma
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Crowd Deny/2026.11.2.137/Preload Data
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Crowd Deny/2026.11.2.137/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Crowd Deny/2026.11.2.137/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Account Web Data
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Account Web Data-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Affiliation Database
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Affiliation Database-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/AutofillAiModelCache/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/AutofillAiModelCache/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/AutofillStrikeDatabase/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/AutofillStrikeDatabase/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/BookmarkMergedSurfaceOrdering
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/BudgetDatabase/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/BudgetDatabase/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000002
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000003
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000005
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000006
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000007
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000008
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000009
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_00000a
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_00000b
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_00000c
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_00000d
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_00000e
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_00000f
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000010
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/f_000012
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/Cache_Data/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/No_Vary_Search/journal.baj
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Cache/No_Vary_Search/snapshot.baf
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/ClientCertificates/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/ClientCertificates/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/0d70223608aea2a8_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/12ac66db8ea8e4f2_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/181296a0a1f49da6_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/246c3e805aedf893_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/4e695079179c3e71_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/56ec8cf4ae70c9ac_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/5b1a5c7dca52392b_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/63d7ad2ae5ce000a_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/668dddfe70bb44ad_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/6c1fbfcfc10b4fa8_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/7aa12ce28ba1f951_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/80f6dddb5e2d61f6_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/ad5f229918a0be42_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/adee48db22e7c03c_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/ae5c6107122a2663_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/b0391458dddaf68a_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/ba678a2fbd8c358c_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/bea1ec46d4e6d387_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/c83aa8e4ea199e6b_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/e050efcd2e471ed3_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/e9e14cfb91823db9_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/f2a6c607ab895c32_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/js/index-dir/the-real-index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/wasm/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Code Cache/wasm/index-dir/the-real-index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DIPS
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnGraphiteCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnGraphiteCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnGraphiteCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnGraphiteCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnGraphiteCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnWebGPUCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnWebGPUCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnWebGPUCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnWebGPUCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/DawnWebGPUCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Download Service/EntryDB/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Download Service/EntryDB/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Rules/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Rules/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Rules/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Rules/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Rules/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Scripts/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Scripts/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Scripts/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Scripts/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension Scripts/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension State/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension State/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension State/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension State/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extension State/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/af/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/am/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ar/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/as/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/az/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/be/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/bg/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/bn/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ca/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/cs/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/cy/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/da/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/de/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/el/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en_CA/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en_GB/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/en_US/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/es/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/es_419/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/et/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/eu/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fa/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fi/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fil/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/fr_CA/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/gl/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/gu/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hi/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hu/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/hy/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/id/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/is/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/it/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/iw/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ja/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ka/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/kk/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/km/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/kn/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ko/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/lo/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/lt/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/lv/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/mk/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ml/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/mn/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/mr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ms/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/my/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ne/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/nl/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/no/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/or/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pa/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pl/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pt_BR/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/pt_PT/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ro/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ru/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/si/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sk/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sl/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sq/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sv/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/sw/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ta/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/te/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/th/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/tr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/uk/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/ur/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/uz/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/vi/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zh_CN/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zh_HK/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zh_TW/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_locales/zu/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_metadata/computed_hashes.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/dasherSettingSchema.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/offscreendocument.html
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/offscreendocument_main.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/page_embed_script.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/ghbmnnjooekpmoecnnnilnnbdlolhkhi/1.111.1_0/service_worker_bin_prod.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/bg/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ca/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/cs/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/da/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/de/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/el/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/en/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/en_GB/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/es/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/es_419/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/et/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/fi/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/fil/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/fr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/hi/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/hr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/hu/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/id/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/it/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ja/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ko/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/lt/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/lv/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/nb/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/nl/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/pl/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/pt_BR/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/pt_PT/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ro/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/ru/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sk/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sl/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/sv/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/th/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/tr/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/uk/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/vi/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/zh_CN/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_locales/zh_TW/messages.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_metadata/computed_hashes.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/craw_background.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/craw_window.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/css/craw_window.css
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/html/craw_window.html
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/flapper.gif
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/icon_128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/icon_16.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_close.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_hover.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_maximize.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/images/topbar_floating_button_pressed.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Extensions/nmmhkkegccagdldgiimedpiccmgmieda/1.0.0.6_0/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Favicons
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Favicons-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GCM Store/Encryption/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GCM Store/Encryption/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GCM Store/Encryption/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GCM Store/Encryption/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GCM Store/Encryption/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GPUCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GPUCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GPUCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GPUCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/GPUCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/History
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/History-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Extension Settings/ghbmnnjooekpmoecnnnilnnbdlolhkhi/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Storage/leveldb/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Storage/leveldb/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Storage/leveldb/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Storage/leveldb/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Local Storage/leveldb/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Login Data
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Login Data For Account
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Login Data For Account-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Login Data-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network Action Predictor
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network Action Predictor-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Cookies
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Cookies-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Device Bound Sessions
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Device Bound Sessions-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Network Persistent State
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/NetworkDataMigrated
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Reporting and NEL
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Reporting and NEL-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/TransportSecurity
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Trust Tokens
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Network/Trust Tokens-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/PersistentOriginTrials/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/PersistentOriginTrials/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Preferences
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/PreferredApps
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/README
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Safe Browsing Network/NetworkDataMigrated
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Secure Preferences
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Segmentation Platform/SegmentInfoDB/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Segmentation Platform/SegmentInfoDB/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Segmentation Platform/SignalDB/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Segmentation Platform/SignalDB/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Segmentation Platform/SignalStorageConfigDB/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Segmentation Platform/SignalStorageConfigDB/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/ServerCertificate
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/ServerCertificate-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/Database/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/Database/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/Database/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/Database/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/Database/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/ScriptCache/2cc80dabc69f58b6_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/ScriptCache/4cb013792b196a35_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/ScriptCache/4cb013792b196a35_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/ScriptCache/f1cdccba37924bda_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/ScriptCache/f1cdccba37924bda_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/ScriptCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Service Worker/ScriptCache/index-dir/the-real-index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Session Storage/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Session Storage/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Session Storage/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Session Storage/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Session Storage/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sessions/Session_13438325562279124
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sessions/Tabs_13438325880400664
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sessions_Encrypted/Session_13438325562280432
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sessions_Encrypted/Tabs_13438325880402212
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Shared Dictionary/cache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Shared Dictionary/cache/index-dir/the-real-index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Shared Dictionary/db
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Shared Dictionary/db-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Shortcuts
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Shortcuts-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Site Characteristics Database/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Site Characteristics Database/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Site Characteristics Database/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Site Characteristics Database/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Site Characteristics Database/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/js/5dea14b9816ec6d9_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/js/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/js/index-dir/the-real-index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/wasm/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Code Cache/wasm/index-dir/the-real-index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnGraphiteCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/DawnWebGPUCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/GPUCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Local Storage/leveldb/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Device Bound Sessions
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Device Bound Sessions-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/NetworkDataMigrated
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Trust Tokens
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Network/Trust Tokens-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Session Storage/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/cache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/cache/index-dir/the-real-index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/db
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/Shared Dictionary/db-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/declarative_performance_observer.db
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Storage/ext/nmmhkkegccagdldgiimedpiccmgmieda/def/declarative_performance_observer.db-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sync Data/LevelDB/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sync Data/LevelDB/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sync Data/LevelDB/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sync Data/LevelDB/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Sync Data/LevelDB/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Top Sites
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Top Sites-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/aghbiahbpaijignceidepookljebhfak/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/agimnkijcaahngcdmfeangaknmldooml/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fhihpiojkbmbpdjeoajapmgkhlnakfjf/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/fmgjjmmmlfnkbppncabfkddbjimcfncm/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/kefjledonklijopmnomlcbpllchaibag/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/mpnpojknpmmopombnjdcgaaiekajbnjb/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/128.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/192.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/256.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/32.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/48.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/64.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Applications/Manifest Resources/pommaclcbfghclhalboakcipcmmndhcj/Trusted Icons/Icons/96.png
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Data
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/Web Data-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/WebStorage/QuotaManager
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/WebStorage/QuotaManager-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/chrome_cart_db/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/chrome_cart_db/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/commerce_subscription_db/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/commerce_subscription_db/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/declarative_performance_observer.db
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/declarative_performance_observer.db-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/discount_infos_db/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/discount_infos_db/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/discounts_db/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/discounts_db/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/heavy_ad_intervention_opt_out.db
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/heavy_ad_intervention_opt_out.db-journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/optimization_guide_hint_cache_store/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/optimization_guide_hint_cache_store/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/parcel_tracking_db/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/parcel_tracking_db/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/metadata/000003.log
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/metadata/CURRENT
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/metadata/LOCK
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/metadata/LOG
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Default/shared_proto_db/metadata/MANIFEST-000001
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/FileTypePolicies/145.0.7584.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/FileTypePolicies/145.0.7584.0/download_file_types.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/FileTypePolicies/145.0.7584.0/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/FirstPartySetsPreloaded/2025.7.24.0/LICENSE
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/FirstPartySetsPreloaded/2025.7.24.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/FirstPartySetsPreloaded/2025.7.24.0/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/FirstPartySetsPreloaded/2025.7.24.0/sets.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.db
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.db-wal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GrShaderCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GrShaderCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GrShaderCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GrShaderCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/GrShaderCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Last Browser
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Last Version
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Local State
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/MEIPreload/1.1.0.3/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/MEIPreload/1.1.0.3/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/MEIPreload/1.1.0.3/preloaded_data.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OnDeviceHeadSuggestModel/20251024.824731831.14/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OnDeviceHeadSuggestModel/20251024.824731831.14/cr_th_500000_index.bin
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OnDeviceHeadSuggestModel/20251024.824731831.14/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/laya_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/manifest.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/prompt_gemma4_12b_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/prompt_gemma4_4b_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/prompt_gemma4_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/prompt_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/proofreader_small_expert_model_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/scam_detection_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/speech_recognition_small_expert_model_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/summarizer_gemma4_12b_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/summarizer_gemma4_4b_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/summarizer_gemma4_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/summarizer_nano_v3_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/summarizer_small_expert_model_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_gemma4_12b_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_gemma4_4b_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_gemma4_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationGuideModelsManifest/1.20261018.2/writing_assistance_solution_config.binarypb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationHints/773/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationHints/773/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/OptimizationHints/773/optimization-hints.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PKIMetadata/1825/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PKIMetadata/1825/crs.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PKIMetadata/1825/ct_config.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PKIMetadata/1825/kp_pinslist.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PKIMetadata/1825/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PKIMetadata/1825/mtc_config.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PrivacySandboxAttestationsPreloaded/2025.6.16.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PrivacySandboxAttestationsPreloaded/2025.6.16.0/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/PrivacySandboxAttestationsPreloaded/2025.6.16.0/privacy-sandbox-attestations.dat
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/SSLErrorAssistant/7/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/SSLErrorAssistant/7/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/SSLErrorAssistant/7/ssl_error_assistant.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/ChromeExtMalware.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/ChromeExtMalware.store.32_13438325767743777
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlBilling.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlBilling.store.4_13438325767732831
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlCsdAllowlist.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlCsdAllowlist.store.32_13438325767717048
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlCsdAllowlist.store.4_13438325767713757
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlCsdDownloadAllowlist.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlCsdDownloadAllowlist.store.32_13438325767723804
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlHighConfidenceAllowlist.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlHighConfidenceAllowlist.store.32_13438325767860675
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlMalBin.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlMalBin.store.4_13438325767779838
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlMalware.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlMalware.store.4_13438325767825791
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlSoceng.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlSoceng.store.4_13438325768368497
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlSubresourceFilter.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlSubresourceFilter.store.4_13438325767686248
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlSuspiciousSite.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlSuspiciousSite.store.4_13438325767789735
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlUws.store
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Safe Browsing/UrlUws.store.4_13438325767799867
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/SafetyTips/3092/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/SafetyTips/3092/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/SafetyTips/3092/safety_tips.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ShaderCache/data_0
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ShaderCache/data_1
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ShaderCache/data_2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ShaderCache/data_3
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ShaderCache/index
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Subresource Filter/Indexed Rules/38/9.73.1/Ruleset Data
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Subresource Filter/Unindexed Rules/9.73.1/Filtering Rules
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Subresource Filter/Unindexed Rules/9.73.1/LICENSE.txt
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Subresource Filter/Unindexed Rules/9.73.1/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Subresource Filter/Unindexed Rules/9.73.1/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/TrustTokenKeyCommitments/2026.10.12.1/LICENSE
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/TrustTokenKeyCommitments/2026.10.12.1/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/TrustTokenKeyCommitments/2026.10.12.1/keys.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/TrustTokenKeyCommitments/2026.10.12.1/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/Variations
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/VariationsSafeSeedV2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/VariationsSeedV2
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/background_compiled.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/bindings_main.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/bindings_main.wasm
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/offscreen.html
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/offscreen_compiled.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/streaming_worklet_processor.js
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/voices.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/WasmTtsEngine/20261016.1/wasm_tts_manifest_v3.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/english_wikipedia.txt
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/female_names.txt
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/male_names.txt
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/passwords.txt
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/ranked_dicts
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/surnames.txt
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/ZxcvbnData/3/us_tv_and_film.txt
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/152a543fab548ee3391ce32577f9ede7dc4d6deb637bde157ee42b704a0a4885
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/261bea60d22ebca3a95ce335c03ec751a0b58b2b7bdbd6ea51dfa54381b07775
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/2a975965b3cb0d72523ce38d4858784c7cff7cfd30d0a22cedf851ddd9fac293
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/37d183b933697a62791bf4d91eef0f197685818a1d70405561412344dad3e0a9
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/38c89b12bb20a8f2751c9c7cd2e31c173a47af08c115e1ecccc2f5151a2cf2c6
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/3b1293b1cd2b0b9ebc8c64bf5c6a0407ffad78a0364bbac71c5fe7d3e1bd7657
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/3eb16d6c28b502ac4cfee8f4a148df05f4d93229fa36a71db8b08d06329ff18a
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/52f4029c0cd6b809031122251e28ae95275e6a9f9493e599c379150d6cf69f62
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/545666a4efd056351597bb386aea1368105ededc976ed5650d8682daab9f37ff
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/56c21927faa028be6ce18c931660eec37e41da4bfbfd47cafa48350f828c0dbd
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/7b05c14dba04ed522210b733f004cb0e74d7679a653b19bd029f9bc0e6b19903
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/85daef3a7c36299d39d45219b6d1276396c584376c683798c184b5490e7bc773
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/abd93867c038d4d17c101ace2226d7e21303d984d7097271392bae6be478495b
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/ae216724654f3e52d3c502328caf83f773e66cc5818c38850165864005a35169
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/bbab50a2d04d1ae9ba615ed9ccf1bb91f50f947c0e888ce9af208c0d8a7a355f
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/bc0f153d7ae7d4e4acda32bcaaccd4588dd798c17037b06a803cf567915cef27
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/c1d06372335775cfd1512f62e8a0464d08f5058a6a622904f2357fb2c3aa6b09
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/c47b0c441faac9da22d85f7979b70fa7432786c8b7ec7ac0ed4760a9168fc0df
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/c52c62a7c50daf7d3f73ec16977cd4b0ea401710807d5dbe3850941dd1b73a70
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/d3d7173b45515677b8bdc6bb426086249f99d9e7dbd40987f76709589d5ba687
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/component_crx_cache/metadata.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/en-US-10-2.bdic
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/extensions_crx_cache/metadata.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/_metadata/verified_contents.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-af.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-as.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-be.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-bg.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-bn.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-cs.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-cu.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-cy.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-da.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-de-1901.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-de-1996.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-de-ch-1901.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-el.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-en-gb.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-en-us.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-es.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-et.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-eu.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-fr.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-ga.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-gl.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-gu.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-hi.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-hr.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-hu.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-hy.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-it.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-ka.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-kn.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-la.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-lt.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-lv.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-ml.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-mn-cyrl.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-mr.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-mul-ethi.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-nb.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-nl.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-nn.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-or.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-pa.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-pt.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-ru.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-sk.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-sl.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-sq.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-sv.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-ta.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-te.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-tk.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-uk.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/hyph-und-ethi.hyb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/hyphen-data/120.0.6050.0/manifest.json
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/2/3C328637DEEB4DFB/52767E7F465FA220/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/2/3C328637DEEB4DFB/52767E7F465FA220/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/20/3C328637DEEB4DFB/27FBF63C9A4E2305/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/20/3C328637DEEB4DFB/27FBF63C9A4E2305/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/25/3C328637DEEB4DFB/E0A979A03ABFB0F3/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/25/3C328637DEEB4DFB/E0A979A03ABFB0F3/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/25/3C328637DEEB4DFB/E0A979A03ABFB0F3/visual_model_desktop.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/26/3C328637DEEB4DFB/5D675F87A34450F3/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/26/3C328637DEEB4DFB/5D675F87A34450F3/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/43/3C328637DEEB4DFB/DE6E797D2449917E/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/43/3C328637DEEB4DFB/DE6E797D2449917E/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/43/3C328637DEEB4DFB/DE6E797D2449917E/sentencepiece.model
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/45/3C328637DEEB4DFB/7F72198BA5DA386A/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/45/3C328637DEEB4DFB/7F72198BA5DA386A/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/58/3C328637DEEB4DFB/2CAFDEF40615A40D/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/58/3C328637DEEB4DFB/2CAFDEF40615A40D/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/9/3C328637DEEB4DFB/D402CDE92A6A07BD/model-info.pb
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/optimization_guide_model_store/9/3C328637DEEB4DFB/D402CDE92A6A07BD/model.tflite
frontend/node_modules/.cache/fitm-generated-address-current/chrome-external/segmentation_platform/ukm_db
frontend/node_modules/.cache/fitm-generated-address-current/chrome/Crashpad/metadata
frontend/node_modules/.cache/fitm-generated-address-current/chrome/Crashpad/reports/8703f065-12fe-413d-afac-c96322a37532.dmp
frontend/node_modules/.cache/fitm-generated-address-current/chrome/Crashpad/settings.dat
frontend/node_modules/.cache/fitm-generated-address-current/chrome/CrashpadMetrics-active.pma
frontend/node_modules/.cache/fitm-generated-address-current/chrome/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.db
frontend/node_modules/.cache/fitm-generated-address-current/chrome/GPUPersistentCache/DawnGraphiteCache/VUIMOGEQSLQ64H7PBD4SBP3YY7MWDE7S/cache.journal
frontend/node_modules/.cache/fitm-generated-address-current/chrome/Local State
frontend/node_modules/.cache/fitm-generated-address-current/chrome/Variations
frontend/node_modules/.cache/fitm-generated-address-current/chrome/VariationsSafeSeedV2
frontend/node_modules/.cache/fitm-generated-address-current/chrome/VariationsSeedV2
frontend/node_modules/.cache/fitm-generated-address-current/current-1280.png
frontend/node_modules/.cache/fitm-generated-address-current/current-390.png
frontend/node_modules/.cache/fitm-generated-address-current/frontend__src__pages__studentProfileWorkspace.js
frontend/node_modules/.cache/fitm-generated-address-current/frontend__src__pages__student_coop.js
frontend/node_modules/.cache/fitm-generated-address-current/frontend__src__student_coop__student_coop.html
frontend/node_modules/.cache/fitm-generated-address-current/frontend__test__studentProfileContacts.test.js
frontend/node_modules/.cache/fitm-generated-address-current/hashes.json
frontend/node_modules/.cache/fitm-generated-address-current/status.txt
```

### .package-lock.json — 1 files

**GENERATED — retained**. Purpose: npm/Vite-generated cache/metadata. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/.package-lock.json
```

### .vite — 4 files

**GENERATED — retained**. Purpose: npm/Vite-generated cache/metadata. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/.vite/deps/_metadata.json
frontend/node_modules/.vite/deps/axios.js
frontend/node_modules/.vite/deps/axios.js.map
frontend/node_modules/.vite/deps/package.json
```

### @jridgewell/gen-mapping — 31 files

**KEEP**. Purpose: npm package @jridgewell/gen-mapping sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@jridgewell/gen-mapping/LICENSE
frontend/node_modules/@jridgewell/gen-mapping/README.md
frontend/node_modules/@jridgewell/gen-mapping/dist/gen-mapping.mjs
frontend/node_modules/@jridgewell/gen-mapping/dist/gen-mapping.mjs.map
frontend/node_modules/@jridgewell/gen-mapping/dist/gen-mapping.umd.js
frontend/node_modules/@jridgewell/gen-mapping/dist/gen-mapping.umd.js.map
frontend/node_modules/@jridgewell/gen-mapping/dist/types/gen-mapping.d.ts
frontend/node_modules/@jridgewell/gen-mapping/dist/types/set-array.d.ts
frontend/node_modules/@jridgewell/gen-mapping/dist/types/sourcemap-segment.d.ts
frontend/node_modules/@jridgewell/gen-mapping/dist/types/types.d.ts
frontend/node_modules/@jridgewell/gen-mapping/package.json
frontend/node_modules/@jridgewell/gen-mapping/src/gen-mapping.ts
frontend/node_modules/@jridgewell/gen-mapping/src/set-array.ts
frontend/node_modules/@jridgewell/gen-mapping/src/sourcemap-segment.ts
frontend/node_modules/@jridgewell/gen-mapping/src/types.ts
frontend/node_modules/@jridgewell/gen-mapping/types/gen-mapping.d.cts
frontend/node_modules/@jridgewell/gen-mapping/types/gen-mapping.d.cts.map
frontend/node_modules/@jridgewell/gen-mapping/types/gen-mapping.d.mts
frontend/node_modules/@jridgewell/gen-mapping/types/gen-mapping.d.mts.map
frontend/node_modules/@jridgewell/gen-mapping/types/set-array.d.cts
frontend/node_modules/@jridgewell/gen-mapping/types/set-array.d.cts.map
frontend/node_modules/@jridgewell/gen-mapping/types/set-array.d.mts
frontend/node_modules/@jridgewell/gen-mapping/types/set-array.d.mts.map
frontend/node_modules/@jridgewell/gen-mapping/types/sourcemap-segment.d.cts
frontend/node_modules/@jridgewell/gen-mapping/types/sourcemap-segment.d.cts.map
frontend/node_modules/@jridgewell/gen-mapping/types/sourcemap-segment.d.mts
frontend/node_modules/@jridgewell/gen-mapping/types/sourcemap-segment.d.mts.map
frontend/node_modules/@jridgewell/gen-mapping/types/types.d.cts
frontend/node_modules/@jridgewell/gen-mapping/types/types.d.cts.map
frontend/node_modules/@jridgewell/gen-mapping/types/types.d.mts
frontend/node_modules/@jridgewell/gen-mapping/types/types.d.mts.map
```

### @jridgewell/remapping — 32 files

**KEEP**. Purpose: npm package @jridgewell/remapping sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@jridgewell/remapping/LICENSE
frontend/node_modules/@jridgewell/remapping/README.md
frontend/node_modules/@jridgewell/remapping/dist/remapping.mjs
frontend/node_modules/@jridgewell/remapping/dist/remapping.mjs.map
frontend/node_modules/@jridgewell/remapping/dist/remapping.umd.js
frontend/node_modules/@jridgewell/remapping/dist/remapping.umd.js.map
frontend/node_modules/@jridgewell/remapping/package.json
frontend/node_modules/@jridgewell/remapping/src/build-source-map-tree.ts
frontend/node_modules/@jridgewell/remapping/src/remapping.ts
frontend/node_modules/@jridgewell/remapping/src/source-map-tree.ts
frontend/node_modules/@jridgewell/remapping/src/source-map.ts
frontend/node_modules/@jridgewell/remapping/src/types.ts
frontend/node_modules/@jridgewell/remapping/types/build-source-map-tree.d.cts
frontend/node_modules/@jridgewell/remapping/types/build-source-map-tree.d.cts.map
frontend/node_modules/@jridgewell/remapping/types/build-source-map-tree.d.mts
frontend/node_modules/@jridgewell/remapping/types/build-source-map-tree.d.mts.map
frontend/node_modules/@jridgewell/remapping/types/remapping.d.cts
frontend/node_modules/@jridgewell/remapping/types/remapping.d.cts.map
frontend/node_modules/@jridgewell/remapping/types/remapping.d.mts
frontend/node_modules/@jridgewell/remapping/types/remapping.d.mts.map
frontend/node_modules/@jridgewell/remapping/types/source-map-tree.d.cts
frontend/node_modules/@jridgewell/remapping/types/source-map-tree.d.cts.map
frontend/node_modules/@jridgewell/remapping/types/source-map-tree.d.mts
frontend/node_modules/@jridgewell/remapping/types/source-map-tree.d.mts.map
frontend/node_modules/@jridgewell/remapping/types/source-map.d.cts
frontend/node_modules/@jridgewell/remapping/types/source-map.d.cts.map
frontend/node_modules/@jridgewell/remapping/types/source-map.d.mts
frontend/node_modules/@jridgewell/remapping/types/source-map.d.mts.map
frontend/node_modules/@jridgewell/remapping/types/types.d.cts
frontend/node_modules/@jridgewell/remapping/types/types.d.cts.map
frontend/node_modules/@jridgewell/remapping/types/types.d.mts
frontend/node_modules/@jridgewell/remapping/types/types.d.mts.map
```

### @jridgewell/resolve-uri — 8 files

**KEEP**. Purpose: npm package @jridgewell/resolve-uri sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@jridgewell/resolve-uri/LICENSE
frontend/node_modules/@jridgewell/resolve-uri/README.md
frontend/node_modules/@jridgewell/resolve-uri/dist/resolve-uri.mjs
frontend/node_modules/@jridgewell/resolve-uri/dist/resolve-uri.mjs.map
frontend/node_modules/@jridgewell/resolve-uri/dist/resolve-uri.umd.js
frontend/node_modules/@jridgewell/resolve-uri/dist/resolve-uri.umd.js.map
frontend/node_modules/@jridgewell/resolve-uri/dist/types/resolve-uri.d.ts
frontend/node_modules/@jridgewell/resolve-uri/package.json
```

### @jridgewell/sourcemap-codec — 27 files

**KEEP**. Purpose: npm package @jridgewell/sourcemap-codec sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@jridgewell/sourcemap-codec/LICENSE
frontend/node_modules/@jridgewell/sourcemap-codec/README.md
frontend/node_modules/@jridgewell/sourcemap-codec/dist/sourcemap-codec.mjs
frontend/node_modules/@jridgewell/sourcemap-codec/dist/sourcemap-codec.mjs.map
frontend/node_modules/@jridgewell/sourcemap-codec/dist/sourcemap-codec.umd.js
frontend/node_modules/@jridgewell/sourcemap-codec/dist/sourcemap-codec.umd.js.map
frontend/node_modules/@jridgewell/sourcemap-codec/package.json
frontend/node_modules/@jridgewell/sourcemap-codec/src/scopes.ts
frontend/node_modules/@jridgewell/sourcemap-codec/src/sourcemap-codec.ts
frontend/node_modules/@jridgewell/sourcemap-codec/src/strings.ts
frontend/node_modules/@jridgewell/sourcemap-codec/src/vlq.ts
frontend/node_modules/@jridgewell/sourcemap-codec/types/scopes.d.cts
frontend/node_modules/@jridgewell/sourcemap-codec/types/scopes.d.cts.map
frontend/node_modules/@jridgewell/sourcemap-codec/types/scopes.d.mts
frontend/node_modules/@jridgewell/sourcemap-codec/types/scopes.d.mts.map
frontend/node_modules/@jridgewell/sourcemap-codec/types/sourcemap-codec.d.cts
frontend/node_modules/@jridgewell/sourcemap-codec/types/sourcemap-codec.d.cts.map
frontend/node_modules/@jridgewell/sourcemap-codec/types/sourcemap-codec.d.mts
frontend/node_modules/@jridgewell/sourcemap-codec/types/sourcemap-codec.d.mts.map
frontend/node_modules/@jridgewell/sourcemap-codec/types/strings.d.cts
frontend/node_modules/@jridgewell/sourcemap-codec/types/strings.d.cts.map
frontend/node_modules/@jridgewell/sourcemap-codec/types/strings.d.mts
frontend/node_modules/@jridgewell/sourcemap-codec/types/strings.d.mts.map
frontend/node_modules/@jridgewell/sourcemap-codec/types/vlq.d.cts
frontend/node_modules/@jridgewell/sourcemap-codec/types/vlq.d.cts.map
frontend/node_modules/@jridgewell/sourcemap-codec/types/vlq.d.mts
frontend/node_modules/@jridgewell/sourcemap-codec/types/vlq.d.mts.map
```

### @jridgewell/trace-mapping — 52 files

**KEEP**. Purpose: npm package @jridgewell/trace-mapping sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@jridgewell/trace-mapping/LICENSE
frontend/node_modules/@jridgewell/trace-mapping/README.md
frontend/node_modules/@jridgewell/trace-mapping/dist/trace-mapping.mjs
frontend/node_modules/@jridgewell/trace-mapping/dist/trace-mapping.mjs.map
frontend/node_modules/@jridgewell/trace-mapping/dist/trace-mapping.umd.js
frontend/node_modules/@jridgewell/trace-mapping/dist/trace-mapping.umd.js.map
frontend/node_modules/@jridgewell/trace-mapping/package.json
frontend/node_modules/@jridgewell/trace-mapping/src/binary-search.ts
frontend/node_modules/@jridgewell/trace-mapping/src/by-source.ts
frontend/node_modules/@jridgewell/trace-mapping/src/flatten-map.ts
frontend/node_modules/@jridgewell/trace-mapping/src/resolve.ts
frontend/node_modules/@jridgewell/trace-mapping/src/sort.ts
frontend/node_modules/@jridgewell/trace-mapping/src/sourcemap-segment.ts
frontend/node_modules/@jridgewell/trace-mapping/src/strip-filename.ts
frontend/node_modules/@jridgewell/trace-mapping/src/trace-mapping.ts
frontend/node_modules/@jridgewell/trace-mapping/src/types.ts
frontend/node_modules/@jridgewell/trace-mapping/types/binary-search.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/binary-search.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/binary-search.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/binary-search.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/by-source.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/by-source.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/by-source.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/by-source.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/flatten-map.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/flatten-map.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/flatten-map.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/flatten-map.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/resolve.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/resolve.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/resolve.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/resolve.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/sort.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/sort.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/sort.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/sort.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/sourcemap-segment.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/sourcemap-segment.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/sourcemap-segment.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/sourcemap-segment.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/strip-filename.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/strip-filename.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/strip-filename.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/strip-filename.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/trace-mapping.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/trace-mapping.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/trace-mapping.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/trace-mapping.d.mts.map
frontend/node_modules/@jridgewell/trace-mapping/types/types.d.cts
frontend/node_modules/@jridgewell/trace-mapping/types/types.d.cts.map
frontend/node_modules/@jridgewell/trace-mapping/types/types.d.mts
frontend/node_modules/@jridgewell/trace-mapping/types/types.d.mts.map
```

### @oxc-project/types — 4 files

**KEEP**. Purpose: npm package @oxc-project/types sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@oxc-project/types/LICENSE
frontend/node_modules/@oxc-project/types/README.md
frontend/node_modules/@oxc-project/types/package.json
frontend/node_modules/@oxc-project/types/types.d.ts
```

### @rolldown/binding-win32-x64-msvc — 3 files

**KEEP**. Purpose: npm package @rolldown/binding-win32-x64-msvc sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@rolldown/binding-win32-x64-msvc/README.md
frontend/node_modules/@rolldown/binding-win32-x64-msvc/package.json
frontend/node_modules/@rolldown/binding-win32-x64-msvc/rolldown-binding.win32-x64-msvc.node
```

### @rolldown/pluginutils — 8 files

**KEEP**. Purpose: npm package @rolldown/pluginutils sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@rolldown/pluginutils/LICENSE
frontend/node_modules/@rolldown/pluginutils/README.md
frontend/node_modules/@rolldown/pluginutils/dist/filter-B_mD-HGz.mjs
frontend/node_modules/@rolldown/pluginutils/dist/filter/index.d.mts
frontend/node_modules/@rolldown/pluginutils/dist/filter/index.mjs
frontend/node_modules/@rolldown/pluginutils/dist/index.d.mts
frontend/node_modules/@rolldown/pluginutils/dist/index.mjs
frontend/node_modules/@rolldown/pluginutils/package.json
```

### @tailwindcss/node — 11 files

**KEEP**. Purpose: npm package @tailwindcss/node sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@tailwindcss/node/LICENSE
frontend/node_modules/@tailwindcss/node/README.md
frontend/node_modules/@tailwindcss/node/dist/esm-cache.loader.d.mts
frontend/node_modules/@tailwindcss/node/dist/esm-cache.loader.mjs
frontend/node_modules/@tailwindcss/node/dist/index.d.mts
frontend/node_modules/@tailwindcss/node/dist/index.d.ts
frontend/node_modules/@tailwindcss/node/dist/index.js
frontend/node_modules/@tailwindcss/node/dist/index.mjs
frontend/node_modules/@tailwindcss/node/dist/require-cache.d.ts
frontend/node_modules/@tailwindcss/node/dist/require-cache.js
frontend/node_modules/@tailwindcss/node/package.json
```

### @tailwindcss/oxide — 4 files

**KEEP**. Purpose: npm package @tailwindcss/oxide sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@tailwindcss/oxide/LICENSE
frontend/node_modules/@tailwindcss/oxide/index.d.ts
frontend/node_modules/@tailwindcss/oxide/index.js
frontend/node_modules/@tailwindcss/oxide/package.json
```

### @tailwindcss/oxide-win32-x64-msvc — 4 files

**KEEP**. Purpose: npm package @tailwindcss/oxide-win32-x64-msvc sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@tailwindcss/oxide-win32-x64-msvc/LICENSE
frontend/node_modules/@tailwindcss/oxide-win32-x64-msvc/README.md
frontend/node_modules/@tailwindcss/oxide-win32-x64-msvc/package.json
frontend/node_modules/@tailwindcss/oxide-win32-x64-msvc/tailwindcss-oxide.win32-x64-msvc.node
```

### @tailwindcss/vite — 5 files

**KEEP**. Purpose: npm package @tailwindcss/vite sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/@tailwindcss/vite/LICENSE
frontend/node_modules/@tailwindcss/vite/README.md
frontend/node_modules/@tailwindcss/vite/dist/index.d.mts
frontend/node_modules/@tailwindcss/vite/dist/index.mjs
frontend/node_modules/@tailwindcss/vite/package.json
```

### agent-base — 10 files

**KEEP**. Purpose: npm package agent-base sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/agent-base/README.md
frontend/node_modules/agent-base/dist/src/index.d.ts
frontend/node_modules/agent-base/dist/src/index.js
frontend/node_modules/agent-base/dist/src/index.js.map
frontend/node_modules/agent-base/dist/src/promisify.d.ts
frontend/node_modules/agent-base/dist/src/promisify.js
frontend/node_modules/agent-base/dist/src/promisify.js.map
frontend/node_modules/agent-base/package.json
frontend/node_modules/agent-base/src/index.ts
frontend/node_modules/agent-base/src/promisify.ts
```

### asynckit — 20 files

**KEEP**. Purpose: npm package asynckit sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/asynckit/LICENSE
frontend/node_modules/asynckit/README.md
frontend/node_modules/asynckit/bench.js
frontend/node_modules/asynckit/index.js
frontend/node_modules/asynckit/lib/abort.js
frontend/node_modules/asynckit/lib/async.js
frontend/node_modules/asynckit/lib/defer.js
frontend/node_modules/asynckit/lib/iterate.js
frontend/node_modules/asynckit/lib/readable_asynckit.js
frontend/node_modules/asynckit/lib/readable_parallel.js
frontend/node_modules/asynckit/lib/readable_serial.js
frontend/node_modules/asynckit/lib/readable_serial_ordered.js
frontend/node_modules/asynckit/lib/state.js
frontend/node_modules/asynckit/lib/streamify.js
frontend/node_modules/asynckit/lib/terminator.js
frontend/node_modules/asynckit/package.json
frontend/node_modules/asynckit/parallel.js
frontend/node_modules/asynckit/serial.js
frontend/node_modules/asynckit/serialOrdered.js
frontend/node_modules/asynckit/stream.js
```

### axios — 87 files

**KEEP**. Purpose: npm package axios sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/axios/CHANGELOG.md
frontend/node_modules/axios/LICENSE
frontend/node_modules/axios/MIGRATION_GUIDE.md
frontend/node_modules/axios/README.md
frontend/node_modules/axios/dist/axios.js
frontend/node_modules/axios/dist/axios.min.js
frontend/node_modules/axios/dist/axios.min.js.map
frontend/node_modules/axios/dist/browser/axios.cjs
frontend/node_modules/axios/dist/esm/axios.js
frontend/node_modules/axios/dist/esm/axios.min.js
frontend/node_modules/axios/dist/esm/axios.min.js.map
frontend/node_modules/axios/dist/node/axios.cjs
frontend/node_modules/axios/index.d.cts
frontend/node_modules/axios/index.d.ts
frontend/node_modules/axios/index.js
frontend/node_modules/axios/lib/adapters/README.md
frontend/node_modules/axios/lib/adapters/adapters.js
frontend/node_modules/axios/lib/adapters/fetch.js
frontend/node_modules/axios/lib/adapters/http.js
frontend/node_modules/axios/lib/adapters/xhr.js
frontend/node_modules/axios/lib/axios.js
frontend/node_modules/axios/lib/cancel/CancelToken.js
frontend/node_modules/axios/lib/cancel/CanceledError.js
frontend/node_modules/axios/lib/cancel/isCancel.js
frontend/node_modules/axios/lib/core/Axios.js
frontend/node_modules/axios/lib/core/AxiosError.js
frontend/node_modules/axios/lib/core/AxiosHeaders.js
frontend/node_modules/axios/lib/core/InterceptorManager.js
frontend/node_modules/axios/lib/core/README.md
frontend/node_modules/axios/lib/core/buildFullPath.js
frontend/node_modules/axios/lib/core/dispatchRequest.js
frontend/node_modules/axios/lib/core/mergeConfig.js
frontend/node_modules/axios/lib/core/setFormDataHeaders.js
frontend/node_modules/axios/lib/core/settle.js
frontend/node_modules/axios/lib/core/transformData.js
frontend/node_modules/axios/lib/defaults/index.js
frontend/node_modules/axios/lib/defaults/transitional.js
frontend/node_modules/axios/lib/env/README.md
frontend/node_modules/axios/lib/env/classes/FormData.js
frontend/node_modules/axios/lib/env/data.js
frontend/node_modules/axios/lib/helpers/AxiosTransformStream.js
frontend/node_modules/axios/lib/helpers/AxiosURLSearchParams.js
frontend/node_modules/axios/lib/helpers/Http2Sessions.js
frontend/node_modules/axios/lib/helpers/HttpStatusCode.js
frontend/node_modules/axios/lib/helpers/README.md
frontend/node_modules/axios/lib/helpers/ZlibHeaderTransformStream.js
frontend/node_modules/axios/lib/helpers/bind.js
frontend/node_modules/axios/lib/helpers/buildURL.js
frontend/node_modules/axios/lib/helpers/callbackify.js
frontend/node_modules/axios/lib/helpers/combineURLs.js
frontend/node_modules/axios/lib/helpers/composeSignals.js
frontend/node_modules/axios/lib/helpers/cookies.js
frontend/node_modules/axios/lib/helpers/deprecatedMethod.js
frontend/node_modules/axios/lib/helpers/estimateDataURLDecodedBytes.js
frontend/node_modules/axios/lib/helpers/formDataToJSON.js
frontend/node_modules/axios/lib/helpers/formDataToStream.js
frontend/node_modules/axios/lib/helpers/fromDataURI.js
frontend/node_modules/axios/lib/helpers/isAbsoluteURL.js
frontend/node_modules/axios/lib/helpers/isAxiosError.js
frontend/node_modules/axios/lib/helpers/isURLSameOrigin.js
frontend/node_modules/axios/lib/helpers/null.js
frontend/node_modules/axios/lib/helpers/parseHeaders.js
frontend/node_modules/axios/lib/helpers/parseProtocol.js
frontend/node_modules/axios/lib/helpers/progressEventReducer.js
frontend/node_modules/axios/lib/helpers/readBlob.js
frontend/node_modules/axios/lib/helpers/resolveConfig.js
frontend/node_modules/axios/lib/helpers/sanitizeHeaderValue.js
frontend/node_modules/axios/lib/helpers/shouldBypassProxy.js
frontend/node_modules/axios/lib/helpers/speedometer.js
frontend/node_modules/axios/lib/helpers/spread.js
frontend/node_modules/axios/lib/helpers/throttle.js
frontend/node_modules/axios/lib/helpers/toFormData.js
frontend/node_modules/axios/lib/helpers/toURLEncodedForm.js
frontend/node_modules/axios/lib/helpers/trackStream.js
frontend/node_modules/axios/lib/helpers/validator.js
frontend/node_modules/axios/lib/platform/browser/classes/Blob.js
frontend/node_modules/axios/lib/platform/browser/classes/FormData.js
frontend/node_modules/axios/lib/platform/browser/classes/URLSearchParams.js
frontend/node_modules/axios/lib/platform/browser/index.js
frontend/node_modules/axios/lib/platform/common/utils.js
frontend/node_modules/axios/lib/platform/index.js
frontend/node_modules/axios/lib/platform/node/classes/Buffer.js
frontend/node_modules/axios/lib/platform/node/classes/FormData.js
frontend/node_modules/axios/lib/platform/node/classes/URLSearchParams.js
frontend/node_modules/axios/lib/platform/node/index.js
frontend/node_modules/axios/lib/utils.js
frontend/node_modules/axios/package.json
```

### call-bind-apply-helpers — 21 files

**KEEP**. Purpose: npm package call-bind-apply-helpers sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/call-bind-apply-helpers/.eslintrc
frontend/node_modules/call-bind-apply-helpers/.github/FUNDING.yml
frontend/node_modules/call-bind-apply-helpers/.nycrc
frontend/node_modules/call-bind-apply-helpers/CHANGELOG.md
frontend/node_modules/call-bind-apply-helpers/LICENSE
frontend/node_modules/call-bind-apply-helpers/README.md
frontend/node_modules/call-bind-apply-helpers/actualApply.d.ts
frontend/node_modules/call-bind-apply-helpers/actualApply.js
frontend/node_modules/call-bind-apply-helpers/applyBind.d.ts
frontend/node_modules/call-bind-apply-helpers/applyBind.js
frontend/node_modules/call-bind-apply-helpers/functionApply.d.ts
frontend/node_modules/call-bind-apply-helpers/functionApply.js
frontend/node_modules/call-bind-apply-helpers/functionCall.d.ts
frontend/node_modules/call-bind-apply-helpers/functionCall.js
frontend/node_modules/call-bind-apply-helpers/index.d.ts
frontend/node_modules/call-bind-apply-helpers/index.js
frontend/node_modules/call-bind-apply-helpers/package.json
frontend/node_modules/call-bind-apply-helpers/reflectApply.d.ts
frontend/node_modules/call-bind-apply-helpers/reflectApply.js
frontend/node_modules/call-bind-apply-helpers/test/index.js
frontend/node_modules/call-bind-apply-helpers/tsconfig.json
```

### combined-stream — 5 files

**KEEP**. Purpose: npm package combined-stream sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/combined-stream/License
frontend/node_modules/combined-stream/Readme.md
frontend/node_modules/combined-stream/lib/combined_stream.js
frontend/node_modules/combined-stream/package.json
frontend/node_modules/combined-stream/yarn.lock
```

### debug — 7 files

**KEEP**. Purpose: npm package debug sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/debug/LICENSE
frontend/node_modules/debug/README.md
frontend/node_modules/debug/package.json
frontend/node_modules/debug/src/browser.js
frontend/node_modules/debug/src/common.js
frontend/node_modules/debug/src/index.js
frontend/node_modules/debug/src/node.js
```

### delayed-stream — 6 files

**KEEP**. Purpose: npm package delayed-stream sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/delayed-stream/.npmignore
frontend/node_modules/delayed-stream/License
frontend/node_modules/delayed-stream/Makefile
frontend/node_modules/delayed-stream/Readme.md
frontend/node_modules/delayed-stream/lib/delayed_stream.js
frontend/node_modules/delayed-stream/package.json
```

### detect-libc — 8 files

**KEEP**. Purpose: npm package detect-libc sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/detect-libc/LICENSE
frontend/node_modules/detect-libc/README.md
frontend/node_modules/detect-libc/index.d.ts
frontend/node_modules/detect-libc/lib/detect-libc.js
frontend/node_modules/detect-libc/lib/elf.js
frontend/node_modules/detect-libc/lib/filesystem.js
frontend/node_modules/detect-libc/lib/process.js
frontend/node_modules/detect-libc/package.json
```

### dunder-proto — 15 files

**KEEP**. Purpose: npm package dunder-proto sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/dunder-proto/.eslintrc
frontend/node_modules/dunder-proto/.github/FUNDING.yml
frontend/node_modules/dunder-proto/.nycrc
frontend/node_modules/dunder-proto/CHANGELOG.md
frontend/node_modules/dunder-proto/LICENSE
frontend/node_modules/dunder-proto/README.md
frontend/node_modules/dunder-proto/get.d.ts
frontend/node_modules/dunder-proto/get.js
frontend/node_modules/dunder-proto/package.json
frontend/node_modules/dunder-proto/set.d.ts
frontend/node_modules/dunder-proto/set.js
frontend/node_modules/dunder-proto/test/get.js
frontend/node_modules/dunder-proto/test/index.js
frontend/node_modules/dunder-proto/test/set.js
frontend/node_modules/dunder-proto/tsconfig.json
```

### enhanced-resolve — 58 files

**KEEP**. Purpose: npm package enhanced-resolve sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/enhanced-resolve/LICENSE
frontend/node_modules/enhanced-resolve/README.md
frontend/node_modules/enhanced-resolve/lib/AliasFieldPlugin.js
frontend/node_modules/enhanced-resolve/lib/AliasPlugin.js
frontend/node_modules/enhanced-resolve/lib/AliasUtils.js
frontend/node_modules/enhanced-resolve/lib/AppendPlugin.js
frontend/node_modules/enhanced-resolve/lib/CachedInputFileSystem.js
frontend/node_modules/enhanced-resolve/lib/CloneBasenamePlugin.js
frontend/node_modules/enhanced-resolve/lib/ConditionalPlugin.js
frontend/node_modules/enhanced-resolve/lib/DescriptionFilePlugin.js
frontend/node_modules/enhanced-resolve/lib/DescriptionFileUtils.js
frontend/node_modules/enhanced-resolve/lib/DirectoryExistsPlugin.js
frontend/node_modules/enhanced-resolve/lib/ExportsFieldPlugin.js
frontend/node_modules/enhanced-resolve/lib/ExtensionAliasPlugin.js
frontend/node_modules/enhanced-resolve/lib/FileExistsPlugin.js
frontend/node_modules/enhanced-resolve/lib/ImportsFieldPlugin.js
frontend/node_modules/enhanced-resolve/lib/JoinRequestPartPlugin.js
frontend/node_modules/enhanced-resolve/lib/JoinRequestPlugin.js
frontend/node_modules/enhanced-resolve/lib/LogInfoPlugin.js
frontend/node_modules/enhanced-resolve/lib/MainFieldPlugin.js
frontend/node_modules/enhanced-resolve/lib/ModulesInHierachicDirectoriesPlugin.js
frontend/node_modules/enhanced-resolve/lib/ModulesInHierarchicalDirectoriesPlugin.js
frontend/node_modules/enhanced-resolve/lib/ModulesInRootPlugin.js
frontend/node_modules/enhanced-resolve/lib/ModulesUtils.js
frontend/node_modules/enhanced-resolve/lib/NextPlugin.js
frontend/node_modules/enhanced-resolve/lib/ParsePlugin.js
frontend/node_modules/enhanced-resolve/lib/PnpPlugin.js
frontend/node_modules/enhanced-resolve/lib/Resolver.js
frontend/node_modules/enhanced-resolve/lib/ResolverFactory.js
frontend/node_modules/enhanced-resolve/lib/RestrictionsPlugin.js
frontend/node_modules/enhanced-resolve/lib/ResultPlugin.js
frontend/node_modules/enhanced-resolve/lib/RootsPlugin.js
frontend/node_modules/enhanced-resolve/lib/SelfReferencePlugin.js
frontend/node_modules/enhanced-resolve/lib/SymlinkPlugin.js
frontend/node_modules/enhanced-resolve/lib/SyncAsyncFileSystemDecorator.js
frontend/node_modules/enhanced-resolve/lib/TryNextPlugin.js
frontend/node_modules/enhanced-resolve/lib/TsconfigPathsPlugin.js
frontend/node_modules/enhanced-resolve/lib/UnsafeCachePlugin.js
frontend/node_modules/enhanced-resolve/lib/UseFilePlugin.js
frontend/node_modules/enhanced-resolve/lib/createInnerContext.js
frontend/node_modules/enhanced-resolve/lib/forEachBail.js
frontend/node_modules/enhanced-resolve/lib/getInnerRequest.js
frontend/node_modules/enhanced-resolve/lib/getPaths.js
frontend/node_modules/enhanced-resolve/lib/index.js
frontend/node_modules/enhanced-resolve/lib/util/entrypoints.js
frontend/node_modules/enhanced-resolve/lib/util/fileURLToPath.js
frontend/node_modules/enhanced-resolve/lib/util/fs.js
frontend/node_modules/enhanced-resolve/lib/util/graceful-fs-browser.js
frontend/node_modules/enhanced-resolve/lib/util/identifier.js
frontend/node_modules/enhanced-resolve/lib/util/memoize.js
frontend/node_modules/enhanced-resolve/lib/util/module-browser.js
frontend/node_modules/enhanced-resolve/lib/util/path-browser.js
frontend/node_modules/enhanced-resolve/lib/util/path.js
frontend/node_modules/enhanced-resolve/lib/util/process-browser.js
frontend/node_modules/enhanced-resolve/lib/util/strip-json-comments.js
frontend/node_modules/enhanced-resolve/lib/util/url-browser.js
frontend/node_modules/enhanced-resolve/package.json
frontend/node_modules/enhanced-resolve/types.d.ts
```

### es-define-property — 11 files

**KEEP**. Purpose: npm package es-define-property sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/es-define-property/.eslintrc
frontend/node_modules/es-define-property/.github/FUNDING.yml
frontend/node_modules/es-define-property/.nycrc
frontend/node_modules/es-define-property/CHANGELOG.md
frontend/node_modules/es-define-property/LICENSE
frontend/node_modules/es-define-property/README.md
frontend/node_modules/es-define-property/index.d.ts
frontend/node_modules/es-define-property/index.js
frontend/node_modules/es-define-property/package.json
frontend/node_modules/es-define-property/test/index.js
frontend/node_modules/es-define-property/tsconfig.json
```

### es-errors — 22 files

**KEEP**. Purpose: npm package es-errors sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/es-errors/.eslintrc
frontend/node_modules/es-errors/.github/FUNDING.yml
frontend/node_modules/es-errors/CHANGELOG.md
frontend/node_modules/es-errors/LICENSE
frontend/node_modules/es-errors/README.md
frontend/node_modules/es-errors/eval.d.ts
frontend/node_modules/es-errors/eval.js
frontend/node_modules/es-errors/index.d.ts
frontend/node_modules/es-errors/index.js
frontend/node_modules/es-errors/package.json
frontend/node_modules/es-errors/range.d.ts
frontend/node_modules/es-errors/range.js
frontend/node_modules/es-errors/ref.d.ts
frontend/node_modules/es-errors/ref.js
frontend/node_modules/es-errors/syntax.d.ts
frontend/node_modules/es-errors/syntax.js
frontend/node_modules/es-errors/test/index.js
frontend/node_modules/es-errors/tsconfig.json
frontend/node_modules/es-errors/type.d.ts
frontend/node_modules/es-errors/type.js
frontend/node_modules/es-errors/uri.d.ts
frontend/node_modules/es-errors/uri.js
```

### es-object-atoms — 16 files

**KEEP**. Purpose: npm package es-object-atoms sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/es-object-atoms/.eslintrc
frontend/node_modules/es-object-atoms/.github/FUNDING.yml
frontend/node_modules/es-object-atoms/CHANGELOG.md
frontend/node_modules/es-object-atoms/LICENSE
frontend/node_modules/es-object-atoms/README.md
frontend/node_modules/es-object-atoms/RequireObjectCoercible.d.ts
frontend/node_modules/es-object-atoms/RequireObjectCoercible.js
frontend/node_modules/es-object-atoms/ToObject.d.ts
frontend/node_modules/es-object-atoms/ToObject.js
frontend/node_modules/es-object-atoms/index.d.ts
frontend/node_modules/es-object-atoms/index.js
frontend/node_modules/es-object-atoms/isObject.d.ts
frontend/node_modules/es-object-atoms/isObject.js
frontend/node_modules/es-object-atoms/package.json
frontend/node_modules/es-object-atoms/test/index.js
frontend/node_modules/es-object-atoms/tsconfig.json
```

### es-set-tostringtag — 10 files

**KEEP**. Purpose: npm package es-set-tostringtag sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/es-set-tostringtag/.eslintrc
frontend/node_modules/es-set-tostringtag/.nycrc
frontend/node_modules/es-set-tostringtag/CHANGELOG.md
frontend/node_modules/es-set-tostringtag/LICENSE
frontend/node_modules/es-set-tostringtag/README.md
frontend/node_modules/es-set-tostringtag/index.d.ts
frontend/node_modules/es-set-tostringtag/index.js
frontend/node_modules/es-set-tostringtag/package.json
frontend/node_modules/es-set-tostringtag/test/index.js
frontend/node_modules/es-set-tostringtag/tsconfig.json
```

### fdir — 7 files

**KEEP**. Purpose: npm package fdir sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/fdir/LICENSE
frontend/node_modules/fdir/README.md
frontend/node_modules/fdir/dist/index.cjs
frontend/node_modules/fdir/dist/index.d.cts
frontend/node_modules/fdir/dist/index.d.mts
frontend/node_modules/fdir/dist/index.mjs
frontend/node_modules/fdir/package.json
```

### follow-redirects — 7 files

**KEEP**. Purpose: npm package follow-redirects sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/follow-redirects/LICENSE
frontend/node_modules/follow-redirects/README.md
frontend/node_modules/follow-redirects/debug.js
frontend/node_modules/follow-redirects/http.js
frontend/node_modules/follow-redirects/https.js
frontend/node_modules/follow-redirects/index.js
frontend/node_modules/follow-redirects/package.json
```

### form-data — 8 files

**KEEP**. Purpose: npm package form-data sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/form-data/CHANGELOG.md
frontend/node_modules/form-data/License
frontend/node_modules/form-data/README.md
frontend/node_modules/form-data/index.d.ts
frontend/node_modules/form-data/lib/browser.js
frontend/node_modules/form-data/lib/form_data.js
frontend/node_modules/form-data/lib/populate.js
frontend/node_modules/form-data/package.json
```

### function-bind — 12 files

**KEEP**. Purpose: npm package function-bind sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/function-bind/.eslintrc
frontend/node_modules/function-bind/.github/FUNDING.yml
frontend/node_modules/function-bind/.github/SECURITY.md
frontend/node_modules/function-bind/.nycrc
frontend/node_modules/function-bind/CHANGELOG.md
frontend/node_modules/function-bind/LICENSE
frontend/node_modules/function-bind/README.md
frontend/node_modules/function-bind/implementation.js
frontend/node_modules/function-bind/index.js
frontend/node_modules/function-bind/package.json
frontend/node_modules/function-bind/test/.eslintrc
frontend/node_modules/function-bind/test/index.js
```

### get-intrinsic — 9 files

**KEEP**. Purpose: npm package get-intrinsic sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/get-intrinsic/.eslintrc
frontend/node_modules/get-intrinsic/.github/FUNDING.yml
frontend/node_modules/get-intrinsic/.nycrc
frontend/node_modules/get-intrinsic/CHANGELOG.md
frontend/node_modules/get-intrinsic/LICENSE
frontend/node_modules/get-intrinsic/README.md
frontend/node_modules/get-intrinsic/index.js
frontend/node_modules/get-intrinsic/package.json
frontend/node_modules/get-intrinsic/test/GetIntrinsic.js
```

### get-proto — 15 files

**KEEP**. Purpose: npm package get-proto sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/get-proto/.eslintrc
frontend/node_modules/get-proto/.github/FUNDING.yml
frontend/node_modules/get-proto/.nycrc
frontend/node_modules/get-proto/CHANGELOG.md
frontend/node_modules/get-proto/LICENSE
frontend/node_modules/get-proto/Object.getPrototypeOf.d.ts
frontend/node_modules/get-proto/Object.getPrototypeOf.js
frontend/node_modules/get-proto/README.md
frontend/node_modules/get-proto/Reflect.getPrototypeOf.d.ts
frontend/node_modules/get-proto/Reflect.getPrototypeOf.js
frontend/node_modules/get-proto/index.d.ts
frontend/node_modules/get-proto/index.js
frontend/node_modules/get-proto/package.json
frontend/node_modules/get-proto/test/index.js
frontend/node_modules/get-proto/tsconfig.json
```

### gopd — 12 files

**KEEP**. Purpose: npm package gopd sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/gopd/.eslintrc
frontend/node_modules/gopd/.github/FUNDING.yml
frontend/node_modules/gopd/CHANGELOG.md
frontend/node_modules/gopd/LICENSE
frontend/node_modules/gopd/README.md
frontend/node_modules/gopd/gOPD.d.ts
frontend/node_modules/gopd/gOPD.js
frontend/node_modules/gopd/index.d.ts
frontend/node_modules/gopd/index.js
frontend/node_modules/gopd/package.json
frontend/node_modules/gopd/test/index.js
frontend/node_modules/gopd/tsconfig.json
```

### graceful-fs — 7 files

**KEEP**. Purpose: npm package graceful-fs sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/graceful-fs/LICENSE
frontend/node_modules/graceful-fs/README.md
frontend/node_modules/graceful-fs/clone.js
frontend/node_modules/graceful-fs/graceful-fs.js
frontend/node_modules/graceful-fs/legacy-streams.js
frontend/node_modules/graceful-fs/package.json
frontend/node_modules/graceful-fs/polyfills.js
```

### has-symbols — 16 files

**KEEP**. Purpose: npm package has-symbols sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/has-symbols/.eslintrc
frontend/node_modules/has-symbols/.github/FUNDING.yml
frontend/node_modules/has-symbols/.nycrc
frontend/node_modules/has-symbols/CHANGELOG.md
frontend/node_modules/has-symbols/LICENSE
frontend/node_modules/has-symbols/README.md
frontend/node_modules/has-symbols/index.d.ts
frontend/node_modules/has-symbols/index.js
frontend/node_modules/has-symbols/package.json
frontend/node_modules/has-symbols/shams.d.ts
frontend/node_modules/has-symbols/shams.js
frontend/node_modules/has-symbols/test/index.js
frontend/node_modules/has-symbols/test/shams/core-js.js
frontend/node_modules/has-symbols/test/shams/get-own-property-symbols.js
frontend/node_modules/has-symbols/test/tests.js
frontend/node_modules/has-symbols/tsconfig.json
```

### has-tostringtag — 16 files

**KEEP**. Purpose: npm package has-tostringtag sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/has-tostringtag/.eslintrc
frontend/node_modules/has-tostringtag/.github/FUNDING.yml
frontend/node_modules/has-tostringtag/.nycrc
frontend/node_modules/has-tostringtag/CHANGELOG.md
frontend/node_modules/has-tostringtag/LICENSE
frontend/node_modules/has-tostringtag/README.md
frontend/node_modules/has-tostringtag/index.d.ts
frontend/node_modules/has-tostringtag/index.js
frontend/node_modules/has-tostringtag/package.json
frontend/node_modules/has-tostringtag/shams.d.ts
frontend/node_modules/has-tostringtag/shams.js
frontend/node_modules/has-tostringtag/test/index.js
frontend/node_modules/has-tostringtag/test/shams/core-js.js
frontend/node_modules/has-tostringtag/test/shams/get-own-property-symbols.js
frontend/node_modules/has-tostringtag/test/tests.js
frontend/node_modules/has-tostringtag/tsconfig.json
```

### hasown — 10 files

**KEEP**. Purpose: npm package hasown sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/hasown/.github/FUNDING.yml
frontend/node_modules/hasown/.nycrc
frontend/node_modules/hasown/CHANGELOG.md
frontend/node_modules/hasown/LICENSE
frontend/node_modules/hasown/README.md
frontend/node_modules/hasown/eslint.config.mjs
frontend/node_modules/hasown/index.d.ts
frontend/node_modules/hasown/index.js
frontend/node_modules/hasown/package.json
frontend/node_modules/hasown/tsconfig.json
```

### https-proxy-agent — 11 files

**KEEP**. Purpose: npm package https-proxy-agent sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/https-proxy-agent/README.md
frontend/node_modules/https-proxy-agent/dist/agent.d.ts
frontend/node_modules/https-proxy-agent/dist/agent.js
frontend/node_modules/https-proxy-agent/dist/agent.js.map
frontend/node_modules/https-proxy-agent/dist/index.d.ts
frontend/node_modules/https-proxy-agent/dist/index.js
frontend/node_modules/https-proxy-agent/dist/index.js.map
frontend/node_modules/https-proxy-agent/dist/parse-proxy-response.d.ts
frontend/node_modules/https-proxy-agent/dist/parse-proxy-response.js
frontend/node_modules/https-proxy-agent/dist/parse-proxy-response.js.map
frontend/node_modules/https-proxy-agent/package.json
```

### jiti — 16 files

**KEEP**. Purpose: npm package jiti sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/jiti/LICENSE
frontend/node_modules/jiti/README.md
frontend/node_modules/jiti/dist/babel.cjs
frontend/node_modules/jiti/dist/jiti.cjs
frontend/node_modules/jiti/lib/jiti-cli.mjs
frontend/node_modules/jiti/lib/jiti-hooks.mjs
frontend/node_modules/jiti/lib/jiti-native.mjs
frontend/node_modules/jiti/lib/jiti-register.d.mts
frontend/node_modules/jiti/lib/jiti-register.mjs
frontend/node_modules/jiti/lib/jiti-static.mjs
frontend/node_modules/jiti/lib/jiti.cjs
frontend/node_modules/jiti/lib/jiti.d.cts
frontend/node_modules/jiti/lib/jiti.d.mts
frontend/node_modules/jiti/lib/jiti.mjs
frontend/node_modules/jiti/lib/types.d.ts
frontend/node_modules/jiti/package.json
```

### lightningcss — 14 files

**KEEP**. Purpose: npm package lightningcss sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/lightningcss/LICENSE
frontend/node_modules/lightningcss/README.md
frontend/node_modules/lightningcss/node/ast.d.ts
frontend/node_modules/lightningcss/node/ast.js.flow
frontend/node_modules/lightningcss/node/browserslistToTargets.js
frontend/node_modules/lightningcss/node/composeVisitors.js
frontend/node_modules/lightningcss/node/flags.js
frontend/node_modules/lightningcss/node/index.d.ts
frontend/node_modules/lightningcss/node/index.js
frontend/node_modules/lightningcss/node/index.js.flow
frontend/node_modules/lightningcss/node/index.mjs
frontend/node_modules/lightningcss/node/targets.d.ts
frontend/node_modules/lightningcss/node/targets.js.flow
frontend/node_modules/lightningcss/package.json
```

### lightningcss-win32-x64-msvc — 4 files

**KEEP**. Purpose: npm package lightningcss-win32-x64-msvc sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/lightningcss-win32-x64-msvc/LICENSE
frontend/node_modules/lightningcss-win32-x64-msvc/README.md
frontend/node_modules/lightningcss-win32-x64-msvc/lightningcss.win32-x64-msvc.node
frontend/node_modules/lightningcss-win32-x64-msvc/package.json
```

### magic-string — 11 files

**KEEP**. Purpose: npm package magic-string sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/magic-string/LICENSE
frontend/node_modules/magic-string/README.md
frontend/node_modules/magic-string/dist/magic-string.cjs.d.ts
frontend/node_modules/magic-string/dist/magic-string.cjs.js
frontend/node_modules/magic-string/dist/magic-string.cjs.js.map
frontend/node_modules/magic-string/dist/magic-string.es.d.mts
frontend/node_modules/magic-string/dist/magic-string.es.mjs
frontend/node_modules/magic-string/dist/magic-string.es.mjs.map
frontend/node_modules/magic-string/dist/magic-string.umd.js
frontend/node_modules/magic-string/dist/magic-string.umd.js.map
frontend/node_modules/magic-string/package.json
```

### math-intrinsics — 38 files

**KEEP**. Purpose: npm package math-intrinsics sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/math-intrinsics/.eslintrc
frontend/node_modules/math-intrinsics/.github/FUNDING.yml
frontend/node_modules/math-intrinsics/CHANGELOG.md
frontend/node_modules/math-intrinsics/LICENSE
frontend/node_modules/math-intrinsics/README.md
frontend/node_modules/math-intrinsics/abs.d.ts
frontend/node_modules/math-intrinsics/abs.js
frontend/node_modules/math-intrinsics/constants/maxArrayLength.d.ts
frontend/node_modules/math-intrinsics/constants/maxArrayLength.js
frontend/node_modules/math-intrinsics/constants/maxSafeInteger.d.ts
frontend/node_modules/math-intrinsics/constants/maxSafeInteger.js
frontend/node_modules/math-intrinsics/constants/maxValue.d.ts
frontend/node_modules/math-intrinsics/constants/maxValue.js
frontend/node_modules/math-intrinsics/floor.d.ts
frontend/node_modules/math-intrinsics/floor.js
frontend/node_modules/math-intrinsics/isFinite.d.ts
frontend/node_modules/math-intrinsics/isFinite.js
frontend/node_modules/math-intrinsics/isInteger.d.ts
frontend/node_modules/math-intrinsics/isInteger.js
frontend/node_modules/math-intrinsics/isNaN.d.ts
frontend/node_modules/math-intrinsics/isNaN.js
frontend/node_modules/math-intrinsics/isNegativeZero.d.ts
frontend/node_modules/math-intrinsics/isNegativeZero.js
frontend/node_modules/math-intrinsics/max.d.ts
frontend/node_modules/math-intrinsics/max.js
frontend/node_modules/math-intrinsics/min.d.ts
frontend/node_modules/math-intrinsics/min.js
frontend/node_modules/math-intrinsics/mod.d.ts
frontend/node_modules/math-intrinsics/mod.js
frontend/node_modules/math-intrinsics/package.json
frontend/node_modules/math-intrinsics/pow.d.ts
frontend/node_modules/math-intrinsics/pow.js
frontend/node_modules/math-intrinsics/round.d.ts
frontend/node_modules/math-intrinsics/round.js
frontend/node_modules/math-intrinsics/sign.d.ts
frontend/node_modules/math-intrinsics/sign.js
frontend/node_modules/math-intrinsics/test/index.js
frontend/node_modules/math-intrinsics/tsconfig.json
```

### mime-db — 6 files

**KEEP**. Purpose: npm package mime-db sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/mime-db/HISTORY.md
frontend/node_modules/mime-db/LICENSE
frontend/node_modules/mime-db/README.md
frontend/node_modules/mime-db/db.json
frontend/node_modules/mime-db/index.js
frontend/node_modules/mime-db/package.json
```

### mime-types — 5 files

**KEEP**. Purpose: npm package mime-types sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/mime-types/HISTORY.md
frontend/node_modules/mime-types/LICENSE
frontend/node_modules/mime-types/README.md
frontend/node_modules/mime-types/index.js
frontend/node_modules/mime-types/package.json
```

### ms — 4 files

**KEEP**. Purpose: npm package ms sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/ms/index.js
frontend/node_modules/ms/license.md
frontend/node_modules/ms/package.json
frontend/node_modules/ms/readme.md
```

### nanoid — 25 files

**KEEP**. Purpose: npm package nanoid sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/nanoid/LICENSE
frontend/node_modules/nanoid/README.md
frontend/node_modules/nanoid/async/index.browser.cjs
frontend/node_modules/nanoid/async/index.browser.js
frontend/node_modules/nanoid/async/index.cjs
frontend/node_modules/nanoid/async/index.d.ts
frontend/node_modules/nanoid/async/index.js
frontend/node_modules/nanoid/async/index.native.js
frontend/node_modules/nanoid/async/package.json
frontend/node_modules/nanoid/bin/nanoid.cjs
frontend/node_modules/nanoid/index.browser.cjs
frontend/node_modules/nanoid/index.browser.js
frontend/node_modules/nanoid/index.cjs
frontend/node_modules/nanoid/index.d.cts
frontend/node_modules/nanoid/index.d.ts
frontend/node_modules/nanoid/index.js
frontend/node_modules/nanoid/nanoid.js
frontend/node_modules/nanoid/non-secure/index.cjs
frontend/node_modules/nanoid/non-secure/index.d.ts
frontend/node_modules/nanoid/non-secure/index.js
frontend/node_modules/nanoid/non-secure/package.json
frontend/node_modules/nanoid/package.json
frontend/node_modules/nanoid/url-alphabet/index.cjs
frontend/node_modules/nanoid/url-alphabet/index.js
frontend/node_modules/nanoid/url-alphabet/package.json
```

### picocolors — 7 files

**KEEP**. Purpose: npm package picocolors sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/picocolors/LICENSE
frontend/node_modules/picocolors/README.md
frontend/node_modules/picocolors/package.json
frontend/node_modules/picocolors/picocolors.browser.js
frontend/node_modules/picocolors/picocolors.d.ts
frontend/node_modules/picocolors/picocolors.js
frontend/node_modules/picocolors/types.d.ts
```

### picomatch — 10 files

**KEEP**. Purpose: npm package picomatch sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/picomatch/LICENSE
frontend/node_modules/picomatch/README.md
frontend/node_modules/picomatch/index.js
frontend/node_modules/picomatch/lib/constants.js
frontend/node_modules/picomatch/lib/parse.js
frontend/node_modules/picomatch/lib/picomatch.js
frontend/node_modules/picomatch/lib/scan.js
frontend/node_modules/picomatch/lib/utils.js
frontend/node_modules/picomatch/package.json
frontend/node_modules/picomatch/posix.js
```

### postcss — 55 files

**KEEP**. Purpose: npm package postcss sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/postcss/LICENSE
frontend/node_modules/postcss/README.md
frontend/node_modules/postcss/lib/at-rule.d.ts
frontend/node_modules/postcss/lib/at-rule.js
frontend/node_modules/postcss/lib/comment.d.ts
frontend/node_modules/postcss/lib/comment.js
frontend/node_modules/postcss/lib/container.d.ts
frontend/node_modules/postcss/lib/container.js
frontend/node_modules/postcss/lib/css-syntax-error.d.ts
frontend/node_modules/postcss/lib/css-syntax-error.js
frontend/node_modules/postcss/lib/declaration.d.ts
frontend/node_modules/postcss/lib/declaration.js
frontend/node_modules/postcss/lib/document.d.ts
frontend/node_modules/postcss/lib/document.js
frontend/node_modules/postcss/lib/fromJSON.d.ts
frontend/node_modules/postcss/lib/fromJSON.js
frontend/node_modules/postcss/lib/input.d.ts
frontend/node_modules/postcss/lib/input.js
frontend/node_modules/postcss/lib/lazy-result.d.ts
frontend/node_modules/postcss/lib/lazy-result.js
frontend/node_modules/postcss/lib/list.d.ts
frontend/node_modules/postcss/lib/list.js
frontend/node_modules/postcss/lib/map-generator.js
frontend/node_modules/postcss/lib/no-work-result.d.ts
frontend/node_modules/postcss/lib/no-work-result.js
frontend/node_modules/postcss/lib/node.d.ts
frontend/node_modules/postcss/lib/node.js
frontend/node_modules/postcss/lib/parse.d.ts
frontend/node_modules/postcss/lib/parse.js
frontend/node_modules/postcss/lib/parser.js
frontend/node_modules/postcss/lib/postcss.d.mts
frontend/node_modules/postcss/lib/postcss.d.ts
frontend/node_modules/postcss/lib/postcss.js
frontend/node_modules/postcss/lib/postcss.mjs
frontend/node_modules/postcss/lib/previous-map.d.ts
frontend/node_modules/postcss/lib/previous-map.js
frontend/node_modules/postcss/lib/processor.d.ts
frontend/node_modules/postcss/lib/processor.js
frontend/node_modules/postcss/lib/result.d.ts
frontend/node_modules/postcss/lib/result.js
frontend/node_modules/postcss/lib/root.d.ts
frontend/node_modules/postcss/lib/root.js
frontend/node_modules/postcss/lib/rule.d.ts
frontend/node_modules/postcss/lib/rule.js
frontend/node_modules/postcss/lib/stringifier.d.ts
frontend/node_modules/postcss/lib/stringifier.js
frontend/node_modules/postcss/lib/stringify.d.ts
frontend/node_modules/postcss/lib/stringify.js
frontend/node_modules/postcss/lib/symbols.js
frontend/node_modules/postcss/lib/terminal-highlight.js
frontend/node_modules/postcss/lib/tokenize.js
frontend/node_modules/postcss/lib/warn-once.js
frontend/node_modules/postcss/lib/warning.d.ts
frontend/node_modules/postcss/lib/warning.js
frontend/node_modules/postcss/package.json
```

### proxy-from-env — 5 files

**KEEP**. Purpose: npm package proxy-from-env sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/proxy-from-env/LICENSE
frontend/node_modules/proxy-from-env/README.md
frontend/node_modules/proxy-from-env/index.cjs
frontend/node_modules/proxy-from-env/index.js
frontend/node_modules/proxy-from-env/package.json
```

### rolldown — 54 files

**KEEP**. Purpose: npm package rolldown sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/rolldown/LICENSE
frontend/node_modules/rolldown/README.md
frontend/node_modules/rolldown/THIRD-PARTY-LICENSE
frontend/node_modules/rolldown/bin/cli.mjs
frontend/node_modules/rolldown/dist/cli.d.mts
frontend/node_modules/rolldown/dist/cli.mjs
frontend/node_modules/rolldown/dist/config.d.mts
frontend/node_modules/rolldown/dist/config.mjs
frontend/node_modules/rolldown/dist/experimental-default-runtime.mjs
frontend/node_modules/rolldown/dist/experimental-index.d.mts
frontend/node_modules/rolldown/dist/experimental-index.mjs
frontend/node_modules/rolldown/dist/experimental-runtime-base.mjs
frontend/node_modules/rolldown/dist/experimental-runtime-types.d.ts
frontend/node_modules/rolldown/dist/experimental-runtime.d.ts
frontend/node_modules/rolldown/dist/experimental-runtime.mjs
frontend/node_modules/rolldown/dist/filter-index.d.mts
frontend/node_modules/rolldown/dist/filter-index.mjs
frontend/node_modules/rolldown/dist/get-log-filter.d.mts
frontend/node_modules/rolldown/dist/get-log-filter.mjs
frontend/node_modules/rolldown/dist/index.d.mts
frontend/node_modules/rolldown/dist/index.mjs
frontend/node_modules/rolldown/dist/parallel-plugin-worker.d.mts
frontend/node_modules/rolldown/dist/parallel-plugin-worker.mjs
frontend/node_modules/rolldown/dist/parallel-plugin.d.mts
frontend/node_modules/rolldown/dist/parallel-plugin.mjs
frontend/node_modules/rolldown/dist/parse-ast-index.d.mts
frontend/node_modules/rolldown/dist/parse-ast-index.mjs
frontend/node_modules/rolldown/dist/plugins-index.d.mts
frontend/node_modules/rolldown/dist/plugins-index.mjs
frontend/node_modules/rolldown/dist/shared/binding-Bvw14S3g.d.mts
frontend/node_modules/rolldown/dist/shared/binding-C__LJDBG.mjs
frontend/node_modules/rolldown/dist/shared/bindingify-input-options-COG1sboO.mjs
frontend/node_modules/rolldown/dist/shared/constructors-CRumnw21.d.mts
frontend/node_modules/rolldown/dist/shared/constructors-DklcHr18.mjs
frontend/node_modules/rolldown/dist/shared/create-bundler-option-Cj0juyCQ.mjs
frontend/node_modules/rolldown/dist/shared/define-config-Demdg3_4.mjs
frontend/node_modules/rolldown/dist/shared/define-config-DwTNhgWB.d.mts
frontend/node_modules/rolldown/dist/shared/dist-DKbukT1H.mjs
frontend/node_modules/rolldown/dist/shared/error-NcRuXAVN.mjs
frontend/node_modules/rolldown/dist/shared/get-log-filter-AjBknEEO.d.mts
frontend/node_modules/rolldown/dist/shared/load-config-CLrSp_LC.mjs
frontend/node_modules/rolldown/dist/shared/logging-xuHO4mAy.d.mts
frontend/node_modules/rolldown/dist/shared/logs-DmYCAKcW.mjs
frontend/node_modules/rolldown/dist/shared/misc-DOSKtd97.mjs
frontend/node_modules/rolldown/dist/shared/normalize-string-or-regex-CFtim40S.mjs
frontend/node_modules/rolldown/dist/shared/parse-HzGoFgdF.mjs
frontend/node_modules/rolldown/dist/shared/prompt-CH6TK0bC.mjs
frontend/node_modules/rolldown/dist/shared/resolve-tsconfig-D2vSIIkR.mjs
frontend/node_modules/rolldown/dist/shared/rolldown-vcii7mEa.mjs
frontend/node_modules/rolldown/dist/shared/transform--WSMLt1x.d.mts
frontend/node_modules/rolldown/dist/shared/watch-olxWZPOn.mjs
frontend/node_modules/rolldown/dist/utils-index.d.mts
frontend/node_modules/rolldown/dist/utils-index.mjs
frontend/node_modules/rolldown/package.json
```

### source-map-js — 18 files

**KEEP**. Purpose: npm package source-map-js sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/source-map-js/LICENSE
frontend/node_modules/source-map-js/README.md
frontend/node_modules/source-map-js/lib/array-set.js
frontend/node_modules/source-map-js/lib/base64-vlq.js
frontend/node_modules/source-map-js/lib/base64.js
frontend/node_modules/source-map-js/lib/binary-search.js
frontend/node_modules/source-map-js/lib/mapping-list.js
frontend/node_modules/source-map-js/lib/quick-sort.js
frontend/node_modules/source-map-js/lib/source-map-consumer.d.ts
frontend/node_modules/source-map-js/lib/source-map-consumer.js
frontend/node_modules/source-map-js/lib/source-map-generator.d.ts
frontend/node_modules/source-map-js/lib/source-map-generator.js
frontend/node_modules/source-map-js/lib/source-node.d.ts
frontend/node_modules/source-map-js/lib/source-node.js
frontend/node_modules/source-map-js/lib/util.js
frontend/node_modules/source-map-js/package.json
frontend/node_modules/source-map-js/source-map.d.ts
frontend/node_modules/source-map-js/source-map.js
```

### tailwindcss — 34 files

**KEEP**. Purpose: npm package tailwindcss sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/tailwindcss/LICENSE
frontend/node_modules/tailwindcss/README.md
frontend/node_modules/tailwindcss/dist/chunk-5JIJA4QV.mjs
frontend/node_modules/tailwindcss/dist/chunk-C2OYBFIH.mjs
frontend/node_modules/tailwindcss/dist/chunk-DCG7AFIE.mjs
frontend/node_modules/tailwindcss/dist/colors-C__qRT83.d.ts
frontend/node_modules/tailwindcss/dist/colors.d.mts
frontend/node_modules/tailwindcss/dist/colors.d.ts
frontend/node_modules/tailwindcss/dist/colors.js
frontend/node_modules/tailwindcss/dist/colors.mjs
frontend/node_modules/tailwindcss/dist/default-theme.d.mts
frontend/node_modules/tailwindcss/dist/default-theme.d.ts
frontend/node_modules/tailwindcss/dist/default-theme.js
frontend/node_modules/tailwindcss/dist/default-theme.mjs
frontend/node_modules/tailwindcss/dist/flatten-color-palette.d.mts
frontend/node_modules/tailwindcss/dist/flatten-color-palette.d.ts
frontend/node_modules/tailwindcss/dist/flatten-color-palette.js
frontend/node_modules/tailwindcss/dist/flatten-color-palette.mjs
frontend/node_modules/tailwindcss/dist/lib.d.mts
frontend/node_modules/tailwindcss/dist/lib.d.ts
frontend/node_modules/tailwindcss/dist/lib.js
frontend/node_modules/tailwindcss/dist/lib.mjs
frontend/node_modules/tailwindcss/dist/plugin.d.mts
frontend/node_modules/tailwindcss/dist/plugin.d.ts
frontend/node_modules/tailwindcss/dist/plugin.js
frontend/node_modules/tailwindcss/dist/plugin.mjs
frontend/node_modules/tailwindcss/dist/resolve-config-B4yBzhca.d.ts
frontend/node_modules/tailwindcss/dist/resolve-config-QUZ9b-Gn.d.mts
frontend/node_modules/tailwindcss/dist/types-DWdTiksJ.d.mts
frontend/node_modules/tailwindcss/index.css
frontend/node_modules/tailwindcss/package.json
frontend/node_modules/tailwindcss/preflight.css
frontend/node_modules/tailwindcss/theme.css
frontend/node_modules/tailwindcss/utilities.css
```

### tapable — 20 files

**KEEP**. Purpose: npm package tapable sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/tapable/LICENSE
frontend/node_modules/tapable/README.md
frontend/node_modules/tapable/lib/AsyncParallelBailHook.js
frontend/node_modules/tapable/lib/AsyncParallelHook.js
frontend/node_modules/tapable/lib/AsyncSeriesBailHook.js
frontend/node_modules/tapable/lib/AsyncSeriesHook.js
frontend/node_modules/tapable/lib/AsyncSeriesLoopHook.js
frontend/node_modules/tapable/lib/AsyncSeriesWaterfallHook.js
frontend/node_modules/tapable/lib/Hook.js
frontend/node_modules/tapable/lib/HookCodeFactory.js
frontend/node_modules/tapable/lib/HookMap.js
frontend/node_modules/tapable/lib/MultiHook.js
frontend/node_modules/tapable/lib/SyncBailHook.js
frontend/node_modules/tapable/lib/SyncHook.js
frontend/node_modules/tapable/lib/SyncLoopHook.js
frontend/node_modules/tapable/lib/SyncWaterfallHook.js
frontend/node_modules/tapable/lib/index.js
frontend/node_modules/tapable/lib/util-browser.js
frontend/node_modules/tapable/package.json
frontend/node_modules/tapable/tapable.d.ts
```

### tinyglobby — 7 files

**KEEP**. Purpose: npm package tinyglobby sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/tinyglobby/LICENSE
frontend/node_modules/tinyglobby/README.md
frontend/node_modules/tinyglobby/dist/index.cjs
frontend/node_modules/tinyglobby/dist/index.d.cts
frontend/node_modules/tinyglobby/dist/index.d.mts
frontend/node_modules/tinyglobby/dist/index.mjs
frontend/node_modules/tinyglobby/package.json
```

### vite — 54 files

**KEEP**. Purpose: npm package vite sources/assets/licenses/tooling. Owner/consumer: npm dependency tree of `frontend/package.json` / `frontend/package-lock.json`; package ownership does not mean every file is a Runtime import.

```text
frontend/node_modules/vite/LICENSE.md
frontend/node_modules/vite/README.md
frontend/node_modules/vite/bin/openChrome.js
frontend/node_modules/vite/bin/vite.js
frontend/node_modules/vite/client.d.ts
frontend/node_modules/vite/dist/client/bundledDevClient.mjs
frontend/node_modules/vite/dist/client/client.mjs
frontend/node_modules/vite/dist/client/env.mjs
frontend/node_modules/vite/dist/node/chunks/build.js
frontend/node_modules/vite/dist/node/chunks/dist.js
frontend/node_modules/vite/dist/node/chunks/lib.js
frontend/node_modules/vite/dist/node/chunks/moduleRunnerTransport.d.ts
frontend/node_modules/vite/dist/node/chunks/node.js
frontend/node_modules/vite/dist/node/chunks/postcss-import.js
frontend/node_modules/vite/dist/node/cli.js
frontend/node_modules/vite/dist/node/index.d.ts
frontend/node_modules/vite/dist/node/index.js
frontend/node_modules/vite/dist/node/internal.d.ts
frontend/node_modules/vite/dist/node/internal.js
frontend/node_modules/vite/dist/node/module-runner.d.ts
frontend/node_modules/vite/dist/node/module-runner.js
frontend/node_modules/vite/misc/false.js
frontend/node_modules/vite/misc/true.js
frontend/node_modules/vite/node_modules/lightningcss-win32-x64-msvc/LICENSE
frontend/node_modules/vite/node_modules/lightningcss-win32-x64-msvc/README.md
frontend/node_modules/vite/node_modules/lightningcss-win32-x64-msvc/lightningcss.win32-x64-msvc.node
frontend/node_modules/vite/node_modules/lightningcss-win32-x64-msvc/package.json
frontend/node_modules/vite/node_modules/lightningcss/LICENSE
frontend/node_modules/vite/node_modules/lightningcss/README.md
frontend/node_modules/vite/node_modules/lightningcss/node/ast.d.ts
frontend/node_modules/vite/node_modules/lightningcss/node/ast.js.flow
frontend/node_modules/vite/node_modules/lightningcss/node/browserslistToTargets.js
frontend/node_modules/vite/node_modules/lightningcss/node/composeVisitors.js
frontend/node_modules/vite/node_modules/lightningcss/node/flags.js
frontend/node_modules/vite/node_modules/lightningcss/node/index.d.ts
frontend/node_modules/vite/node_modules/lightningcss/node/index.js
frontend/node_modules/vite/node_modules/lightningcss/node/index.js.flow
frontend/node_modules/vite/node_modules/lightningcss/node/index.mjs
frontend/node_modules/vite/node_modules/lightningcss/node/targets.d.ts
frontend/node_modules/vite/node_modules/lightningcss/node/targets.js.flow
frontend/node_modules/vite/node_modules/lightningcss/package.json
frontend/node_modules/vite/package.json
frontend/node_modules/vite/types/customEvent.d.ts
frontend/node_modules/vite/types/hmrPayload.d.ts
frontend/node_modules/vite/types/hot.d.ts
frontend/node_modules/vite/types/import-meta.d.ts
frontend/node_modules/vite/types/importGlob.d.ts
frontend/node_modules/vite/types/importMeta.d.ts
frontend/node_modules/vite/types/internal/cssPreprocessorOptions.d.ts
frontend/node_modules/vite/types/internal/esbuildOptions.d.ts
frontend/node_modules/vite/types/internal/lightningcssOptions.d.ts
frontend/node_modules/vite/types/internal/rollupTypeCompat.d.ts
frontend/node_modules/vite/types/internal/terserOptions.d.ts
frontend/node_modules/vite/types/metadata.d.ts
```

## Git / Contracts / Handoff / Next Task

UPDATED FILES: เพิ่มรายงาน 1, แก้ Import 2 ไฟล์, ลบ JS 3 ไฟล์; Empty Directory 1 ไม่อยู่ใน Git. Baseline สะอาด ไม่มีงานค้างถูกเขียนทับ.

```text
 M frontend/src/auth/googleSession.js
 D frontend/src/pages/departmentHeadLogin.js
 D frontend/src/pages/staffLogin.js
 M frontend/src/pages/studentProfileWorkspace.js
 D frontend/src/pages/teacherLogin.js
?? frontend/FRONTEND_CLEANUP_AUDIT.md
```

RULES APPLIED: AGENTS.md / Project Skill และคำสั่ง Frontend Audit รอบนี้. รักษา Header/Branding/Logo/Layout/Colors, Unified Login/Legacy URLs, JWT expiry/Remember Me/cross-tab Logout/live Backend RBAC, Draft/Revision/Google Linking และ Workflow ทุกบทบาท.

NOT MODIFIED: Backend/DB/Models/Schema/ข้อมูลบัญชี, Docker/Compose, Root Config/.gitignore, README/Handoff/AGENTS/Skill, Secrets/Environment, Package Metadata/Lock/Dependencies, HTML/CSS/Fonts/Licenses/Datasets/Validators และ Feature logic; dist คงทุกไฟล์. API exports/endpoints เดิมยังอยู่.

TESTS: **NOT RUN — USER-OWNED TESTING / AS INSTRUCTED**. Source/File/Git inspection เท่านั้น. ไม่สร้างผล Runtime/Provider/Responsive/Manual Acceptance ใหม่.

PENDING DECISIONS / BLOCKERS: ปลายทาง Public Company Search ที่ถูกต้อง; เจตนาเก็บ/เลิก Detail Matching Explanation, Dormant Profile/Progress functions และ Compatibility API exports. dist มี Preview consumer แต่ขาด First-password output. ไม่มี Permission Blocker สำหรับขั้นตอนที่ทำ. ข้อจำกัด Runtime ยังคงอยู่; ไม่เริ่ม Deployment/Database work.

NEXT TASK: ผู้ใช้ตรวจ Legacy URLs ทั้งสาม → Unified Login ทุกบทบาท/Google disabled, Session/Remember Me/Logout/cross-tab, Student Profile save/draft/documents หลัง Import cleanup และ Responsive 1280/390/320px. แก้ Broken Company Search/REVIEW เฉพาะเมื่อได้รับ Requirement ที่มีหลักฐานเพิ่ม; ไม่เริ่มงานถัดไปหรือ Build เอง.

Final Git/Content Review — 22 November 2026 (Asia/Bangkok):

- `git diff --check`: exit 0, ไม่มีข้อความรายงาน Whitespace problem ของ Tracked Diff; ไม่ใช่ผลทดสอบระบบ.
- `git diff --name-status` / `git status --short --untracked-files=all`: ตรงรายการ 2 Modified / 3 Deleted / 1 Untracked report ข้างต้น; ทุก Path อยู่ใน `frontend/`, ไม่มี Rename และไม่แก้ Index/Commit/Push.
- อ่าน Diff ของ Import changes พบเฉพาะสอง Named Imports ที่ระบุ; Export definitions/Feature code คงเดิม. อ่านรายงานกลับด้วย UTF-8 แล้วภาษาไทยแสดงถูกต้อง.
- Report ใหม่มี Inventory ทุก Before Path รวม Dependencies และ Remote Tree Manifest; ไม่อ้างผล Automated Test/Build/Provider/Manual Acceptance.

## Appendix — GitHub main Repository File Manifest

Snapshot tree ไม่ truncated; เป็น Path/Metadata ทั้ง Repository ไม่ใช่การ Audit Source นอก Frontend.

Remote commit: `b491653830d5e36c83408b586d184d1e9c20f3f5`; 930 file Paths.

```text
.agents/skills/fitm-intern-workflow/SKILL.md
.env.example
.gitignore
AGENTS.md
HANDOFF_fitm-intern.md
README.md
backend/.dockerignore
backend/.env.example
backend/Dockerfile
backend/package-lock.json
backend/package.json
backend/scripts/analyzeSyntheticCleanup.cjs
backend/scripts/finalDevelopmentCleanup.cjs
backend/scripts/googleOAuthDiagnostic.README.md
backend/scripts/googleOAuthDiagnostic.js
backend/scripts/prepareSyntheticCleanup.cjs
backend/scripts/studentDataCleanup.cjs
backend/src/app.js
backend/src/assets/fonts/th-sarabun-new/GPL-2.0.txt
backend/src/assets/fonts/th-sarabun-new/LICENSE.txt
backend/src/assets/fonts/th-sarabun-new/THSarabunNew Bold.ttf
backend/src/assets/fonts/th-sarabun-new/THSarabunNew Bold.woff2
backend/src/assets/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf
backend/src/assets/fonts/th-sarabun-new/THSarabunNew BoldItalic.woff2
backend/src/assets/fonts/th-sarabun-new/THSarabunNew Italic.ttf
backend/src/assets/fonts/th-sarabun-new/THSarabunNew Italic.woff2
backend/src/assets/fonts/th-sarabun-new/THSarabunNew.ttf
backend/src/assets/fonts/th-sarabun-new/THSarabunNew.woff2
backend/src/config/allowedOrigins.js
backend/src/config/database.js
backend/src/config/env.js
backend/src/config/nlp.js
backend/src/config/oauth.js
backend/src/config/recruitment.js
backend/src/config/storage.js
backend/src/controllers/auth.controller.js
backend/src/controllers/companyEvaluation.controller.js
backend/src/controllers/companyResponse.controller.js
backend/src/controllers/coopAcademic.controller.js
backend/src/controllers/coopProjectAdvisor.controller.js
backend/src/controllers/coopRequest.controller.js
backend/src/controllers/googleAuth.controller.js
backend/src/controllers/jobMatching.controller.js
backend/src/controllers/jobSubmission.controller.js
backend/src/controllers/mentor.controller.js
backend/src/controllers/mentorVerification.controller.js
backend/src/controllers/roleWorkflow.controller.js
backend/src/controllers/staffAuth.controller.js
backend/src/controllers/staffTeachers.controller.js
backend/src/controllers/studentProfile.controller.js
backend/src/controllers/studentProfileAggregate.controller.js
backend/src/controllers/studentProfilePdfImport.controller.js
backend/src/controllers/teacher.controller.js
backend/src/controllers/teacherAuth.controller.js
backend/src/controllers/teacherPassword.controller.js
backend/src/controllers/unifiedAuth.controller.js
backend/src/db/addCoopAcademicPeriods.js
backend/src/db/coopAcademicDevelopment.js
backend/src/db/coopAcademicIntegrity.js
backend/src/db/coopPrerequisiteCatalog.js
backend/src/db/coopProjectLinks.down.sql
backend/src/db/coopProjectLinks.up.sql
backend/src/db/coopProjectLinksIntegrity.js
backend/src/db/coopTopicExam.preview.sql
backend/src/db/coopTopicExamDevelopment.js
backend/src/db/coopTopicExamIntegrity.js
backend/src/db/coopTopicExamSchema.js
backend/src/db/correctFocalSolutionDevelopment.js
backend/src/db/developmentAccountColumns.sql
backend/src/db/initialize.js
backend/src/db/inspectCo09Storage.js
backend/src/db/postgresIntegrity.js
backend/src/db/prepareSuperAdmin.ps1
backend/src/db/prepareSuperAdminSchema.js
backend/src/db/prepareTeacherAdminSchema.js
backend/src/db/prepared/google-oauth/README.md
backend/src/db/prepared/student-profile-phase2a/README.md
backend/src/db/publishInternthDevelopment.js
backend/src/db/seedInternthDevelopment.js
backend/src/db/seedJobMatchingDemo.js
backend/src/db/studentAddressMoo.js
backend/src/db/studentEducationStatus.js
backend/src/db/studentProfileDevelopment.js
backend/src/db/studentProfileEnglishTitle.preview.sql
backend/src/db/superAdminDevelopment.sql
backend/src/db/superAdminIntegrity.js
backend/src/db/teacherAdminMembership.sql
backend/src/db/teacherProfileImage.sql
backend/src/middlewares/auth.middleware.js
backend/src/middlewares/recruitmentRateLimit.middleware.js
backend/src/middlewares/teacherAuth.middleware.js
backend/src/middlewares/upload.middleware.js
backend/src/models/adminAccountControl.model.js
backend/src/models/adminAuditLog.model.js
backend/src/models/company.model.js
backend/src/models/companyAccessToken.model.js
backend/src/models/companyEvaluation.model.js
backend/src/models/companyResponse.model.js
backend/src/models/companyResponseHistory.model.js
backend/src/models/coopAcademicPeriod.model.js
backend/src/models/coopActivity.model.js
backend/src/models/coopActivityHistory.model.js
backend/src/models/coopDocument.model.js
backend/src/models/coopDocumentRevision.model.js
backend/src/models/coopPrerequisiteCatalogCourse.model.js
backend/src/models/coopPrerequisiteCatalogGrant.model.js
backend/src/models/coopPrerequisiteCatalogProgram.model.js
backend/src/models/coopProject.model.js
backend/src/models/coopProjectAdvisorRequest.model.js
backend/src/models/coopProjectLink.model.js
backend/src/models/coopRequest.model.js
backend/src/models/coopRequestAcademicHistory.model.js
backend/src/models/coopRequestAcademicState.model.js
backend/src/models/coopRequestDeliveryMethod.model.js
backend/src/models/coopRequestPrerequisiteCourse.model.js
backend/src/models/coopRequestReview.model.js
backend/src/models/coopTopicDocument.model.js
backend/src/models/coopTopicExam.model.js
backend/src/models/coopTopicExamCommitteeMember.model.js
backend/src/models/coopTopicExamHistory.model.js
backend/src/models/departmentStaff.model.js
backend/src/models/googleAuthRequest.model.js
backend/src/models/googleIdentity.model.js
backend/src/models/index.js
backend/src/models/internshipDailyLog.model.js
backend/src/models/internshipReviewToken.model.js
backend/src/models/internshipWeek.model.js
backend/src/models/internshipWeekEvent.model.js
backend/src/models/jobPosting.model.js
backend/src/models/jobPostingReview.model.js
backend/src/models/jobPostingWorkMode.model.js
backend/src/models/jobSubmission.model.js
backend/src/models/mentor.model.js
backend/src/models/mentorToken.model.js
backend/src/models/registerStudentProfileAggregate.js
backend/src/models/schemaIntegrity.js
backend/src/models/student.model.js
backend/src/models/studentFile.model.js
backend/src/models/studentProfile.model.js
backend/src/models/studentProfileAggregate.factories.js
backend/src/models/studentProfileAggregate.schema.js
backend/src/models/superAdmin.model.js
backend/src/models/supervisionAppointment.model.js
backend/src/models/supervisionEvent.model.js
backend/src/models/supervisionImage.model.js
backend/src/models/supervisionResult.model.js
backend/src/models/supervisionResultRevision.model.js
backend/src/models/supervisionToken.model.js
backend/src/models/systemSetting.model.js
backend/src/models/teacher.model.js
backend/src/routes/auth.routes.js
backend/src/routes/coopActivities.routes.js
backend/src/routes/coopPrerequisiteCatalog.routes.js
backend/src/routes/coopRequest.routes.js
backend/src/routes/coopTopicExams.routes.js
backend/src/routes/googleAuth.routes.js
backend/src/routes/internshipLogs.routes.js
backend/src/routes/jobMatching.routes.js
backend/src/routes/jobSubmission.routes.js
backend/src/routes/mentor.routes.js
backend/src/routes/mentorVerification.routes.js
backend/src/routes/roleWorkflow.routes.js
backend/src/routes/staffAuth.routes.js
backend/src/routes/staffDocuments.routes.js
backend/src/routes/studentCoop.routes.js
backend/src/routes/studentProfile.routes.js
backend/src/routes/superAdmin.routes.js
backend/src/routes/supervision.routes.js
backend/src/routes/teacher.routes.js
backend/src/routes/teacherDashboard.routes.js
backend/src/routes/teacherProfileImage.routes.js
backend/src/routes/teacherProjectDocuments.routes.js
backend/src/seeders/ACCOUNT_PREPARATION.md
backend/src/seeders/accountPreparation.data.js
backend/src/seeders/accountPreparation.fixtures.js
backend/src/seeders/accountPreparation.js
backend/src/seeders/accountPreparation.test.js
backend/src/seeders/assignTeacherAdmin.js
backend/src/seeders/assignTeacherAdmin.test.js
backend/src/seeders/bootstrapSuperAdmin.js
backend/src/seeders/createDepartmentStaff.js
backend/src/seeders/devTeacherCredential.js
backend/src/seeders/developmentAccountPreparation.js
backend/src/seeders/developmentCredentialVault.ps1
backend/src/seeders/grantCoopCatalog.js
backend/src/seeders/prepareAccounts.js
backend/src/seeders/prepareDevelopmentAccounts.js
backend/src/seeders/prepareDevelopmentAccounts.ps1
backend/src/seeders/seedTeachers.js
backend/src/seeders/setDepartmentHead.js
backend/src/seeders/teacherDashboardDemo.js
backend/src/seeders/teacherDashboardDemoCompletion.js
backend/src/seeders/teacherDashboardDemoSafety.js
backend/src/seeders/teacherSearchDemo.js
backend/src/seeders/verifyDevelopmentAccounts.js
backend/src/services/adminAccountAccess.service.js
backend/src/services/captcha.service.js
backend/src/services/companyEvaluation.service.js
backend/src/services/companyResponseRules.js
backend/src/services/companyVerification.service.js
backend/src/services/coopAcademic.rules.js
backend/src/services/coopAcademic.service.js
backend/src/services/coopActivity.service.js
backend/src/services/coopActivityRules.js
backend/src/services/coopClassAdvisor.service.js
backend/src/services/coopDepartmentHead.service.js
backend/src/services/coopDocumentTemplate.js
backend/src/services/coopPrerequisiteCatalog.service.js
backend/src/services/coopPrerequisites.js
backend/src/services/coopProjectAdvisor.service.js
backend/src/services/coopTopicDocumentStorage.js
backend/src/services/coopTopicExam.policy.js
backend/src/services/coopTopicExam.rules.js
backend/src/services/coopTopicExam.service.js
backend/src/services/documentFonts.js
backend/src/services/email.service.js
backend/src/services/googleAuth.service.js
backend/src/services/googleStudentProfile.service.js
backend/src/services/googleToken.service.js
backend/src/services/internshipLog.service.js
backend/src/services/internshipLogRules.js
backend/src/services/internthDevelopmentData.js
backend/src/services/jobEligibility.js
backend/src/services/jobMatchingExplanation.service.js
backend/src/services/jobMatchingProfile.service.js
backend/src/services/jobSearchFilters.js
backend/src/services/jobSubmission.service.js
backend/src/services/mentorToken.service.js
backend/src/services/nlpMatching.client.js
backend/src/services/projectDocumentUrl.rules.js
backend/src/services/recruitmentRecovery.service.js
backend/src/services/resumeOcr.client.js
backend/src/services/resumeText.service.js
backend/src/services/roleWorkflow.service.js
backend/src/services/staffAuth.service.js
backend/src/services/staffDocuments.service.js
backend/src/services/staffTeachers.service.js
backend/src/services/studentCoopProject.service.js
backend/src/services/studentIdentity.js
backend/src/services/studentProfileAggregate.service.js
backend/src/services/studentProfileContacts.js
backend/src/services/studentProfileEnglishTitle.js
backend/src/services/studentProfileFiles.service.js
backend/src/services/studentProfileIntegrity.js
backend/src/services/studentProfileNationalId.js
backend/src/services/studentProfilePdf.client.js
backend/src/services/studentProfilePdfImport.service.js
backend/src/services/studentProfileValidation.js
backend/src/services/studentProjectLinks.service.js
backend/src/services/superAdmin.policy.js
backend/src/services/superAdmin.service.js
backend/src/services/superAdmin.test.js
backend/src/services/superAdminAuth.service.js
backend/src/services/supervision.service.js
backend/src/services/supervisionResult.service.js
backend/src/services/supervisionResultRules.js
backend/src/services/supervisionRules.js
backend/src/services/teacherAdminGrant.service.js
backend/src/services/teacherAdminGrant.test.js
backend/src/services/teacherAuth.service.js
backend/src/services/teacherDashboard.service.js
backend/src/services/teacherPassword.policy.js
backend/src/services/teacherPassword.service.js
backend/src/services/teacherProfileImage.service.js
backend/src/services/teacherProjectDocuments.service.js
backend/src/services/teacherSearch.service.js
backend/src/services/unifiedAuth.service.js
backend/src/validators/jobSubmission.validator.js
backend/src/validators/personName.validator.js
backend/src/validators/roleWorkflow.validator.js
backend/src/validators/staffTeachers.validator.js
backend/test/companyJobFixes.test.js
backend/test/coopAcademic.test.js
backend/test/coopAcademicPostgres.test.js
backend/test/coopPrerequisiteCatalogPostgres.test.js
backend/test/coopSubmissionPostgres.test.js
backend/test/coopTopicExams.test.js
backend/test/coopTopicExamsDevelopment.test.js
backend/test/coopTopicExamsPostgres.test.js
backend/test/helpers/coopTopicExamsBrowser.cjs
backend/test/mentorVerificationEmail.test.js
backend/test/phase1.test.js
backend/test/securityWaveA.test.js
backend/test/studentAddressMooPostgres.test.js
backend/test/studentEducationTrainingPostgres.test.js
backend/test/studentProfileContacts.test.js
backend/test/studentProfilePostgres.test.js
backend/test/studentProfileSkillsPostgres.test.js
deploy.sh
dev-env-manager/README.md
dev-env-manager/package.json
dev-env-manager/public/app.js
dev-env-manager/public/index.html
dev-env-manager/public/style.css
dev-env-manager/src/auth.js
dev-env-manager/src/cli.js
dev-env-manager/src/env-document.js
dev-env-manager/src/errors.js
dev-env-manager/src/files.js
dev-env-manager/src/paths.js
dev-env-manager/src/server.js
dev-env-manager/src/store.js
dev-env-manager/src/windows-io.ps1
dev-env-manager/test/browser-smoke.js
dev-env-manager/test/console.test.js
docker-compose.yml
docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md
docs/COMPANY_RESPONSE_POSTGRES_BROWSER_VERIFICATION.md
docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md
docs/DEPARTMENT_HEAD_COOP_REQUEST_MANUAL_ACCEPTANCE.md
docs/NEXT_DAY_DEVELOPMENT_REVIEW.md
docs/PROJECT_FULL_AUDIT.md
docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md
docs/STAFF_DOCUMENT_PROCESSING_ACCEPTANCE.md
docs/TEACHER_CLASS_ADVISOR_MANUAL_ACCEPTANCE.md
docs/TEACHER_PROJECT_ADVISOR_MANUAL_ACCEPTANCE.md
docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md
docs/audits/FITM_API_DATABASE_INVENTORY_2026-10-10.md
docs/audits/FITM_AUDIT_COVERAGE_2026-10-10.md
docs/audits/FITM_AUTH_PHASE2_REMEMBER_ME.md
docs/audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md
docs/audits/FITM_FILE_INVENTORY_2026-10-10.csv
docs/audits/FITM_FULL_FEATURE_INVENTORY_2026-10-10.md
docs/audits/FITM_FULL_PROJECT_AUDIT_2026-10-10.md
docs/audits/FITM_GAP_AND_PRIORITY_REPORT_2026-10-10.md
docs/audits/FITM_GOOGLE_DEV_LINKING_READINESS_2026-10-14.md
docs/audits/FITM_GOOGLE_OAUTH_026_DEVELOPMENT_INSTALLATION.md
docs/audits/FITM_GOOGLE_OAUTH_026_INSTALLATION_READINESS.md
docs/audits/FITM_GOOGLE_OAUTH_ALL_ROLES_IMPLEMENTATION.md
docs/audits/FITM_GOOGLE_OAUTH_BACKEND_TESTS.txt
docs/audits/FITM_GOOGLE_OAUTH_BUILD.txt
docs/audits/FITM_GOOGLE_OAUTH_DATABASE_READONLY.txt
docs/audits/FITM_GOOGLE_OAUTH_DEVELOPMENT_CONFIGURATION_READINESS.md
docs/audits/FITM_GOOGLE_OAUTH_FRONTEND_TESTS.txt
docs/audits/FITM_GOOGLE_OAUTH_GIT_AFTER.txt
docs/audits/FITM_GOOGLE_OAUTH_GIT_BEFORE.txt
docs/audits/FITM_GOOGLE_OAUTH_POSTGRES_TESTS.txt
docs/audits/FITM_GOOGLE_VERIFIED_HOSTED_DOMAIN_CONFIGURATION_2026-10-14.md
docs/audits/FITM_GOOGLE_WORKSPACE_HOSTED_DOMAIN_DIAGNOSTIC.md
docs/audits/FITM_MANUAL_TEST_CHECKLIST_2026-10-10.md
docs/audits/FITM_MANUAL_WORKFLOW_UXUI_2026-10-10.md
docs/audits/FITM_MORNING_UXUI_TEST_CHECKLIST_2026-10-10.md
docs/audits/FITM_NEXT_DEVELOPMENT_PRIORITY_2026-10-10.md
docs/audits/FITM_SCOPE_TRACEABILITY_2026-10-10.md
docs/audits/FITM_STUDENT_PROFILE_DATABASE_DESIGN.md
docs/audits/FITM_STUDENT_PROFILE_FIELD_MAPPING.md
docs/audits/FITM_STUDENT_PROFILE_MISSING_FIELDS.md
docs/audits/FITM_STUDENT_PROFILE_PDF_FIELD_INVENTORY.md
docs/audits/FITM_STUDENT_PROFILE_PHASE1_IMPLEMENTATION.md
docs/audits/FITM_STUDENT_PROFILE_PHASE2A_FIELD_COVERAGE.md
docs/audits/FITM_STUDENT_PROFILE_PHASE2A_PREPARATION.md
docs/audits/FITM_STUDENT_PROFILE_PHASE2A_SCHEMA_SNAPSHOT.json
docs/audits/FITM_STUDENT_PROFILE_PHASE2B1_POSTGRES_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE2B1_PREFLIGHT.md
docs/audits/FITM_STUDENT_PROFILE_PHASE2B2_INSTALLATION.md
docs/audits/FITM_STUDENT_PROFILE_PHASE2B2_POST_INSTALL.json
docs/audits/FITM_STUDENT_PROFILE_PHASE2B2_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE3A_DATABASE_VERIFICATION.json
docs/audits/FITM_STUDENT_PROFILE_PHASE3A_IMPLEMENTATION.md
docs/audits/FITM_STUDENT_PROFILE_PHASE3A_POSTGRES_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE3B_BROWSER_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE3B_CHECK_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE3B_DATABASE_VERIFICATION.json
docs/audits/FITM_STUDENT_PROFILE_PHASE3B_IMPLEMENTATION.md
docs/audits/FITM_STUDENT_PROFILE_PHASE4_BACKEND_TEST_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_BROWSER_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_BUILD_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_DATABASE_VERIFICATION.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_FRONTEND_TEST_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_NLP_TEST_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_PDF_IMPORT.md
docs/audits/FITM_STUDENT_PROFILE_PHASE4_PRESERVATION.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_PROCESSOR_CONNECTIVITY.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_SYNTAX_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE4_TEMPLATE_VERIFICATION.json
docs/audits/FITM_STUDENT_PROFILE_PHASE5_BROWSER_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE5_CAPACITY_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE5_CHECK_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE5_DATABASE_VERIFICATION.json
docs/audits/FITM_STUDENT_PROFILE_PHASE5_FINAL_ACCEPTANCE.md
docs/audits/FITM_STUDENT_PROFILE_PHASE5_NLP_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE5_SYNTAX_RESULTS.json
docs/audits/FITM_STUDENT_PROFILE_PHASE5_TEMPLATE_VERIFICATION.json
docs/audits/FITM_STUDENT_PROFILE_RESTORE_VERIFICATION.json
docs/audits/FITM_STUDENT_PROFILE_UXUI_PLAN.md
docs/audits/STUDENT_COOP_REQUEST_AUDIT_2026-11-06.md
docs/audits/TEACHER_BUGFIX_ROUND1_2026-11-11.md
docs/audits/TEACHER_BUGFIX_ROUND2_2026-11-11.md
docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md
docs/audits/TEACHER_UX_COLOR_ROUND3_2026-11-11.md
docs/audits/evidence/audit_inventory.py
docs/audits/evidence/baseline.json
docs/audits/evidence/contracts.cjs
docs/audits/evidence/contracts.json
docs/audits/evidence/final-validation.json
docs/audits/evidence/frontend-build/assets/auth-CcCOMD7V.css
docs/audits/evidence/frontend-build/assets/auth.api-DwOJUyKR.js
docs/audits/evidence/frontend-build/assets/client-CBlW_4jl.css
docs/audits/evidence/frontend-build/assets/client-DPLsZUU1.js
docs/audits/evidence/frontend-build/assets/coopActivities-6TAXVOJl.css
docs/audits/evidence/frontend-build/assets/coopActivities-BtArZkKp.js
docs/audits/evidence/frontend-build/assets/departmentHead-DdYkgB_j.js
docs/audits/evidence/frontend-build/assets/departmentHead.api-3Qqnk5xX.js
docs/audits/evidence/frontend-build/assets/departmentHeadLogin-C7ZcRrRi.js
docs/audits/evidence/frontend-build/assets/departmentStaff-3mUlRs5i.js
docs/audits/evidence/frontend-build/assets/departmentStaff-Db_jc1zR.css
docs/audits/evidence/frontend-build/assets/feedback-CUQPlHFG.js
docs/audits/evidence/frontend-build/assets/index-DVZnr_Gx.css
docs/audits/evidence/frontend-build/assets/index-DZc75NlC.js
docs/audits/evidence/frontend-build/assets/internshipLogView-C7hHljZQ.js
docs/audits/evidence/frontend-build/assets/internshipLogView-DiDgYmpn.css
docs/audits/evidence/frontend-build/assets/login-BO_6SM_Y.js
docs/audits/evidence/frontend-build/assets/logo_kiwi-Dov6wizJ.png
docs/audits/evidence/frontend-build/assets/mentorVerifyUser-4YS1UOsn.js
docs/audits/evidence/frontend-build/assets/mentorVerifyUser-BBkHjUMY.css
docs/audits/evidence/frontend-build/assets/recruitStudent-D5wYXNsj.css
docs/audits/evidence/frontend-build/assets/recruitStudent-DMgYq551.js
docs/audits/evidence/frontend-build/assets/recruitStudent.api-CiyfI2r3.js
docs/audits/evidence/frontend-build/assets/recruitVerifyEmail-EnxpkFmg.js
docs/audits/evidence/frontend-build/assets/register-C2vMX--G.js
docs/audits/evidence/frontend-build/assets/staffDocuments.api-BG6CZlPB.js
docs/audits/evidence/frontend-build/assets/staffLogin-DLRJ07Iy.js
docs/audits/evidence/frontend-build/assets/studentCoop-DdVyyul0.js
docs/audits/evidence/frontend-build/assets/student_coop-BaBnPiAX.css
docs/audits/evidence/frontend-build/assets/supervisionResult-CyxBxgLm.js
docs/audits/evidence/frontend-build/assets/supervisionView-CjQk7BTf.css
docs/audits/evidence/frontend-build/assets/supervisionView-D4v5i-La.js
docs/audits/evidence/frontend-build/assets/teacherCoop-Dd5WalNT.js
docs/audits/evidence/frontend-build/assets/teacherCoopRequests-DbH1hsyA.js
docs/audits/evidence/frontend-build/assets/teacherLogin-CkzqApbi.js
docs/audits/evidence/frontend-build/assets/teacherProjectAdvisor.api-CSEFIC3z.js
docs/audits/evidence/frontend-build/assets/teacher_coop-XYGncfZ7.css
docs/audits/evidence/frontend-build/department-head-login.html
docs/audits/evidence/frontend-build/index.html
docs/audits/evidence/frontend-build/login.html
docs/audits/evidence/frontend-build/register.html
docs/audits/evidence/frontend-build/src/department_head/department_head.html
docs/audits/evidence/frontend-build/src/department_staff/department_staff.html
docs/audits/evidence/frontend-build/src/mentor_coop/mentor_verify_user.html
docs/audits/evidence/frontend-build/src/recruit_student/recruit_student.html
docs/audits/evidence/frontend-build/src/recruit_student/recruit_verify_email.html
docs/audits/evidence/frontend-build/src/student_coop/student_coop.html
docs/audits/evidence/frontend-build/src/teacher_coop/teacher_coop.html
docs/audits/evidence/frontend-build/staff-login.html
docs/audits/evidence/frontend-build/teacher-login.html
docs/audits/evidence/google-dev-linking-readiness-20261014/backend-tests.json
docs/audits/evidence/google-dev-linking-readiness-20261014/backup-acl.json
docs/audits/evidence/google-dev-linking-readiness-20261014/backup-preparation.json
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/browser-results.json
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/department_head-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/department_head-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/department_staff-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/department_staff-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/student-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/student-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/teacher-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-live-disabled/teacher-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/browser-results.json
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/department_head-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/department_head-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/department_staff-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/department_staff-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/student-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/student-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/teacher-1440.png
docs/audits/evidence/google-dev-linking-readiness-20261014/browser-mock/teacher-390.png
docs/audits/evidence/google-dev-linking-readiness-20261014/config-validation.json
docs/audits/evidence/google-dev-linking-readiness-20261014/development-port-bindings.json
docs/audits/evidence/google-dev-linking-readiness-20261014/frontend-build.json
docs/audits/evidence/google-dev-linking-readiness-20261014/frontend-tests.json
docs/audits/evidence/google-dev-linking-readiness-20261014/git-after.txt
docs/audits/evidence/google-dev-linking-readiness-20261014/git-before.txt
docs/audits/evidence/google-dev-linking-readiness-20261014/health.json
docs/audits/evidence/google-dev-linking-readiness-20261014/linking-guards-tests.json
docs/audits/evidence/google-dev-linking-readiness-20261014/local-configuration.json
docs/audits/evidence/google-dev-linking-readiness-20261014/prepare-backup.cjs
docs/audits/evidence/google-dev-linking-readiness-20261014/preservation.json
docs/audits/evidence/google-dev-linking-readiness-20261014/protected-api-readiness.json
docs/audits/evidence/google-dev-linking-readiness-20261014/readiness-summary.json
docs/audits/evidence/google-dev-linking-readiness-20261014/regression-guard.json
docs/audits/evidence/google-dev-linking-readiness-20261014/runtime-after.json
docs/audits/evidence/google-dev-linking-readiness-20261014/runtime-before.json
docs/audits/evidence/google-dev-linking-readiness-20261014/source-before.json
docs/audits/evidence/google-dev-linking-readiness-20261014/source-files-before.json
docs/audits/evidence/google-hosted-domain-config-20261014/backend-tests.json
docs/audits/evidence/google-hosted-domain-config-20261014/config-validation.json
docs/audits/evidence/google-hosted-domain-config-20261014/configuration-change.json
docs/audits/evidence/google-hosted-domain-config-20261014/container-refresh.json
docs/audits/evidence/google-hosted-domain-config-20261014/frontend-tests.json
docs/audits/evidence/google-hosted-domain-config-20261014/git-after.txt
docs/audits/evidence/google-hosted-domain-config-20261014/git-before.txt
docs/audits/evidence/google-hosted-domain-config-20261014/http-readiness.json
docs/audits/evidence/google-hosted-domain-config-20261014/preservation.json
docs/audits/evidence/google-hosted-domain-config-20261014/regression-guard.json
docs/audits/evidence/google-hosted-domain-config-20261014/runtime-after.json
docs/audits/evidence/google-hosted-domain-config-20261014/runtime-before.json
docs/audits/evidence/google-hosted-domain-config-20261014/source-before.json
docs/audits/evidence/google-hosted-domain-config-20261014/source-files-before.json
docs/audits/evidence/google-oauth-026-development/activity-before.json
docs/audits/evidence/google-oauth-026-development/backup-acl.json
docs/audits/evidence/google-oauth-026-development/backup-evidence.json
docs/audits/evidence/google-oauth-026-development/backup-location.json
docs/audits/evidence/google-oauth-026-development/baseline-comparison.json
docs/audits/evidence/google-oauth-026-development/cleanup.json
docs/audits/evidence/google-oauth-026-development/final-integrity.json
docs/audits/evidence/google-oauth-026-development/final-postflight.json
docs/audits/evidence/google-oauth-026-development/final-runtime-check.json
docs/audits/evidence/google-oauth-026-development/git-after.txt
docs/audits/evidence/google-oauth-026-development/git-before.txt
docs/audits/evidence/google-oauth-026-development/git-preservation.json
docs/audits/evidence/google-oauth-026-development/google-empty-check.json
docs/audits/evidence/google-oauth-026-development/immediate-preinstall-guard.json
docs/audits/evidence/google-oauth-026-development/installation.json
docs/audits/evidence/google-oauth-026-development/maintenance-after.json
docs/audits/evidence/google-oauth-026-development/maintenance-before.json
docs/audits/evidence/google-oauth-026-development/postflight.json
docs/audits/evidence/google-oauth-026-development/preflight.json
docs/audits/evidence/google-oauth-026-development/process-check.json
docs/audits/evidence/google-oauth-026-development/regression-environment.json
docs/audits/evidence/google-oauth-026-development/regression-tests.txt
docs/audits/evidence/google-oauth-026-development/result.json
docs/audits/evidence/google-oauth-026-development/runtime-flags-after.json
docs/audits/evidence/google-oauth-026-development/runtime-flags-before.json
docs/audits/evidence/google-oauth-026-development/source-before.json
docs/audits/evidence/google-oauth-026-development/status-after.txt
docs/audits/evidence/google-oauth-026-development/verification.json
docs/audits/evidence/google-oauth-026/backend-tests.txt
docs/audits/evidence/google-oauth-026/before.json
docs/audits/evidence/google-oauth-026/cleanup.json
docs/audits/evidence/google-oauth-026/development-after.json
docs/audits/evidence/google-oauth-026/development-before.json
docs/audits/evidence/google-oauth-026/development-final.json
docs/audits/evidence/google-oauth-026/development-preservation.json
docs/audits/evidence/google-oauth-026/development-status-after.txt
docs/audits/evidence/google-oauth-026/development-status-before.txt
docs/audits/evidence/google-oauth-026/git-after.txt
docs/audits/evidence/google-oauth-026/git-before.txt
docs/audits/evidence/google-oauth-026/git-preservation.json
docs/audits/evidence/google-oauth-026/oauth-postgres-tests.txt
docs/audits/evidence/google-oauth-026/postgres-tests.txt
docs/audits/evidence/google-oauth-026/postgres.json
docs/audits/evidence/google-oauth-026/readiness.json
docs/audits/evidence/google-oauth-development-config/backend-tests.json
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/browser-results.json
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/department_head-1440.png
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/department_head-390.png
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/department_staff-1440.png
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/department_staff-390.png
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/student-1440.png
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/student-390.png
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/teacher-1440.png
docs/audits/evidence/google-oauth-development-config/browser-live-disabled/teacher-390.png
docs/audits/evidence/google-oauth-development-config/browser-mock/browser-results.json
docs/audits/evidence/google-oauth-development-config/browser-mock/department_head-1440.png
docs/audits/evidence/google-oauth-development-config/browser-mock/department_head-390.png
docs/audits/evidence/google-oauth-development-config/browser-mock/department_staff-1440.png
docs/audits/evidence/google-oauth-development-config/browser-mock/department_staff-390.png
docs/audits/evidence/google-oauth-development-config/browser-mock/student-1440.png
docs/audits/evidence/google-oauth-development-config/browser-mock/student-390.png
docs/audits/evidence/google-oauth-development-config/browser-mock/teacher-1440.png
docs/audits/evidence/google-oauth-development-config/browser-mock/teacher-390.png
docs/audits/evidence/google-oauth-development-config/configuration-change.json
docs/audits/evidence/google-oauth-development-config/docker-environment.json
docs/audits/evidence/google-oauth-development-config/final-verification.json
docs/audits/evidence/google-oauth-development-config/frontend-build.json
docs/audits/evidence/google-oauth-development-config/frontend-tests.json
docs/audits/evidence/google-oauth-development-config/git-after.txt
docs/audits/evidence/google-oauth-development-config/git-before.txt
docs/audits/evidence/google-oauth-development-config/git-preservation.json
docs/audits/evidence/google-oauth-development-config/http-readiness.json
docs/audits/evidence/google-oauth-development-config/regression-guard.json
docs/audits/evidence/google-oauth-development-config/runtime-after.json
docs/audits/evidence/google-oauth-development-config/runtime-before.json
docs/audits/evidence/google-oauth-development-config/source-before.json
docs/audits/evidence/google-oauth-development-config/source-files-before.json
docs/audits/evidence/google-oauth-hd-diagnostic/cleanup.json
docs/audits/evidence/google-oauth-hd-diagnostic/database-after.json
docs/audits/evidence/google-oauth-hd-diagnostic/database-before.json
docs/audits/evidence/google-oauth-hd-diagnostic/git-after.txt
docs/audits/evidence/google-oauth-hd-diagnostic/git-before.txt
docs/audits/evidence/google-oauth-hd-diagnostic/preservation.json
docs/audits/evidence/google-oauth-hd-diagnostic/production-build-check.json
docs/audits/evidence/google-oauth-hd-diagnostic/provider-result.json
docs/audits/evidence/google-oauth-hd-diagnostic/security-tests.json
docs/audits/evidence/google-oauth-hd-diagnostic/source-before.json
docs/audits/evidence/google-oauth-hd-diagnostic/source-files-before.json
docs/audits/evidence/google-oauth/browser-results.json
docs/audits/evidence/google-oauth/department_head-1440.png
docs/audits/evidence/google-oauth/department_head-390.png
docs/audits/evidence/google-oauth/department_staff-1440.png
docs/audits/evidence/google-oauth/department_staff-390.png
docs/audits/evidence/google-oauth/student-1440.png
docs/audits/evidence/google-oauth/student-390.png
docs/audits/evidence/google-oauth/teacher-1440.png
docs/audits/evidence/google-oauth/teacher-390.png
docs/audits/evidence/historical-evidence-hashes.json
docs/audits/evidence/historical-evidence-review.json
docs/audits/evidence/polish_reports.py
docs/audits/evidence/powershell-syntax.json
docs/audits/evidence/requirement-matrix.json
docs/audits/evidence/review-depth.json
docs/audits/evidence/static-scan.json
docs/audits/evidence/static-verification.json
docs/audits/evidence/student-profile-phase3b/1366-account.png
docs/audits/evidence/student-profile-phase3b/1366-contact.png
docs/audits/evidence/student-profile-phase3b/1366-documents.png
docs/audits/evidence/student-profile-phase3b/1366-education.png
docs/audits/evidence/student-profile-phase3b/1366-personal.png
docs/audits/evidence/student-profile-phase3b/1440-account.png
docs/audits/evidence/student-profile-phase3b/1440-contact.png
docs/audits/evidence/student-profile-phase3b/1440-documents.png
docs/audits/evidence/student-profile-phase3b/1440-education.png
docs/audits/evidence/student-profile-phase3b/1440-personal.png
docs/audits/evidence/student-profile-phase3b/390-account.png
docs/audits/evidence/student-profile-phase3b/390-contact.png
docs/audits/evidence/student-profile-phase3b/390-documents.png
docs/audits/evidence/student-profile-phase3b/390-education.png
docs/audits/evidence/student-profile-phase3b/390-personal.png
docs/audits/evidence/student-profile-phase3b/768-account.png
docs/audits/evidence/student-profile-phase3b/768-contact.png
docs/audits/evidence/student-profile-phase3b/768-documents.png
docs/audits/evidence/student-profile-phase3b/768-education.png
docs/audits/evidence/student-profile-phase3b/768-personal.png
docs/audits/evidence/student-profile-phase3b/before-status-fix-browser-results.json
docs/audits/evidence/student-profile-phase3b/expanded-browser-results.json
docs/audits/evidence/student-profile-phase3b/initial-browser-results.json
docs/audits/evidence/student-profile-phase3b/pre-final-browser-results.json
docs/audits/evidence/student-profile-phase3b/second-browser-results.json
docs/audits/evidence/student-profile-phase3b/third-browser-results.json
docs/audits/evidence/student-profile-phase4/1366-account.png
docs/audits/evidence/student-profile-phase4/1366-contact.png
docs/audits/evidence/student-profile-phase4/1366-documents.png
docs/audits/evidence/student-profile-phase4/1366-education.png
docs/audits/evidence/student-profile-phase4/1366-pdf-preview.png
docs/audits/evidence/student-profile-phase4/1366-personal.png
docs/audits/evidence/student-profile-phase4/1440-account.png
docs/audits/evidence/student-profile-phase4/1440-contact.png
docs/audits/evidence/student-profile-phase4/1440-documents.png
docs/audits/evidence/student-profile-phase4/1440-education.png
docs/audits/evidence/student-profile-phase4/1440-pdf-preview.png
docs/audits/evidence/student-profile-phase4/1440-personal.png
docs/audits/evidence/student-profile-phase4/390-account.png
docs/audits/evidence/student-profile-phase4/390-contact.png
docs/audits/evidence/student-profile-phase4/390-documents.png
docs/audits/evidence/student-profile-phase4/390-education.png
docs/audits/evidence/student-profile-phase4/390-pdf-preview.png
docs/audits/evidence/student-profile-phase4/390-personal.png
docs/audits/evidence/student-profile-phase4/768-account.png
docs/audits/evidence/student-profile-phase4/768-contact.png
docs/audits/evidence/student-profile-phase4/768-documents.png
docs/audits/evidence/student-profile-phase4/768-education.png
docs/audits/evidence/student-profile-phase4/768-pdf-preview.png
docs/audits/evidence/student-profile-phase4/768-personal.png
docs/audits/evidence/student-profile-phase4/source-baseline.json
docs/audits/evidence/student-profile-phase5/1366-account.png
docs/audits/evidence/student-profile-phase5/1366-contact.png
docs/audits/evidence/student-profile-phase5/1366-documents.png
docs/audits/evidence/student-profile-phase5/1366-education.png
docs/audits/evidence/student-profile-phase5/1366-pdf-preview.png
docs/audits/evidence/student-profile-phase5/1366-personal.png
docs/audits/evidence/student-profile-phase5/1440-account.png
docs/audits/evidence/student-profile-phase5/1440-contact.png
docs/audits/evidence/student-profile-phase5/1440-documents.png
docs/audits/evidence/student-profile-phase5/1440-education.png
docs/audits/evidence/student-profile-phase5/1440-pdf-preview.png
docs/audits/evidence/student-profile-phase5/1440-personal.png
docs/audits/evidence/student-profile-phase5/390-account.png
docs/audits/evidence/student-profile-phase5/390-contact.png
docs/audits/evidence/student-profile-phase5/390-documents.png
docs/audits/evidence/student-profile-phase5/390-education.png
docs/audits/evidence/student-profile-phase5/390-pdf-preview.png
docs/audits/evidence/student-profile-phase5/390-personal.png
docs/audits/evidence/student-profile-phase5/768-account.png
docs/audits/evidence/student-profile-phase5/768-contact.png
docs/audits/evidence/student-profile-phase5/768-documents.png
docs/audits/evidence/student-profile-phase5/768-education.png
docs/audits/evidence/student-profile-phase5/768-pdf-preview.png
docs/audits/evidence/student-profile-phase5/768-personal.png
docs/audits/evidence/student-profile-phase5/attempt-1.json
docs/audits/evidence/student-profile-phase5/attempt-2.json
docs/audits/evidence/student-profile-phase5/attempt-3.json
docs/audits/evidence/student-profile-phase5/attempt-4-progress.json
docs/audits/evidence/student-profile-phase5/attempt-4.json
docs/audits/evidence/student-profile-phase5/attempt-5.json
docs/audits/evidence/student-profile-phase5/attempt-6-headless-pass.json
docs/audits/evidence/student-profile-phase5/attempt-7-native-pass.json
docs/audits/evidence/student-profile-phase5/attempt-8-navigation-harness.json
docs/audits/evidence/student-profile-phase5/attempt-9-academic-bootstrap-bug.json
docs/audits/evidence/student-profile-phase5/check-before-vm-fixture-update.json
docs/audits/evidence/student-profile-phase5/nlp-before-label-fix.json
docs/audits/evidence/student-profile-phase5/source-baseline.json
docs/audits/evidence/write_coverage.py
docs/audits/evidence/write_traceability.py
docs/database/DATABASE_AUDIT_2026-11-08.md
docs/database/FITM_SYNTHETIC_DATA_CLEANUP_PLAN.md
docs/database/STUDENT_PROJECT_LINKS_SCHEMA.md
docs/development/TEACHER_COLOR_DESIGN_SYSTEM.md
docs/development/TEACHER_DASHBOARD_ACTION_CENTER.md
docs/development/TEACHER_DASHBOARD_DEMO.md
docs/requirements/profile.pdf
docs/testing/COOP_REQUEST_MANUAL_TEST_CHECKLIST.md
docs/testing/JOB_MATCHING_MANUAL_RETEST.md
docs/testing/STUDENT_COOP_TARGETED_FIX_MANUAL_RETEST.md
docs/testing/STUDENT_PROJECT_LINKS_MANUAL_RETEST.md
docs/testing/TEACHER_BUGFIX_ROUND1_MANUAL_RETEST.md
docs/testing/TEACHER_BUGFIX_ROUND2_MANUAL_RETEST.md
docs/testing/TEACHER_CARD_TABLE_MANUAL_ACCEPTANCE.md
docs/testing/TEACHER_DASHBOARD_ACTION_CENTER_MANUAL_ACCEPTANCE.md
docs/testing/TEACHER_PROJECT_DOCUMENTS_MANUAL_ACCEPTANCE.md
docs/testing/TEACHER_UX_COLOR_ROUND3_MANUAL_RETEST.md
frontend/.dockerignore
frontend/.env.example
frontend/.env.staging.example
frontend/Dockerfile
frontend/department-head-login.html
frontend/images/logo_kiwi.png
frontend/index.html
frontend/login.html
frontend/oauth-hd-diagnostic.html
frontend/package.json
frontend/privacy.html
frontend/public/fonts/noto-sans-thai/NotoSansThai-Variable.ttf
frontend/public/fonts/noto-sans-thai/OFL.txt
frontend/public/fonts/noto-sans-thai/fonts.css
frontend/public/fonts/th-sarabun-new/GPL-2.0.txt
frontend/public/fonts/th-sarabun-new/LICENSE.txt
frontend/public/fonts/th-sarabun-new/THSarabunNew Bold.ttf
frontend/public/fonts/th-sarabun-new/THSarabunNew BoldItalic.ttf
frontend/public/fonts/th-sarabun-new/THSarabunNew Italic.ttf
frontend/public/fonts/th-sarabun-new/THSarabunNew.ttf
frontend/public/fonts/th-sarabun-new/fonts.css
frontend/register.html
frontend/scripts/vendorThaiAddresses.mjs
frontend/src/api/auth.api.js
frontend/src/api/client.js
frontend/src/api/coopActivities.api.js
frontend/src/api/coopPrerequisiteCatalog.api.js
frontend/src/api/coopRequest.api.js
frontend/src/api/coopTopicExams.api.js
frontend/src/api/departmentHead.api.js
frontend/src/api/googleAuth.api.js
frontend/src/api/internshipLogs.api.js
frontend/src/api/jobMatching.api.js
frontend/src/api/mentor.api.js
frontend/src/api/mentorVerification.api.js
frontend/src/api/recruitStudent.api.js
frontend/src/api/staffCoopRequests.api.js
frontend/src/api/staffDocuments.api.js
frontend/src/api/staffTeachers.api.js
frontend/src/api/studentCoop.api.js
frontend/src/api/studentProfile.api.js
frontend/src/api/superAdmin.api.js
frontend/src/api/supervision.api.js
frontend/src/api/teacher.api.js
frontend/src/api/teacherDashboard.api.js
frontend/src/api/teacherProjectAdvisor.api.js
frontend/src/api/teacherProjectDocuments.api.js
frontend/src/auth/googleSession.js
frontend/src/auth/loginSession.js
frontend/src/auth/roleAuthStorage.js
frontend/src/auth/studentAuthStorage.js
frontend/src/data/thai-addresses/README.md
frontend/src/data/thai-addresses/areas.json
frontend/src/data/thai-addresses/earthchie.LICENSE
frontend/src/data/thai-addresses/kongvut.LICENSE
frontend/src/data/thai-addresses/metadata.json
frontend/src/department_head/department_head.html
frontend/src/department_staff/department_staff.html
frontend/src/mentor_coop/mentor_verify_user.html
frontend/src/pages/coopAcademicCourses.js
frontend/src/pages/coopActivities.js
frontend/src/pages/coopActivityView.js
frontend/src/pages/coopTopicExamView.js
frontend/src/pages/coopTopicExams.js
frontend/src/pages/departmentHead.js
frontend/src/pages/departmentHeadLogin.js
frontend/src/pages/departmentHeadTeachers.js
frontend/src/pages/googleLogin.js
frontend/src/pages/index.js
frontend/src/pages/internshipLogView.js
frontend/src/pages/jobMatchingExplanation.js
frontend/src/pages/legacyLogin.js
frontend/src/pages/login.js
frontend/src/pages/mentor.js
frontend/src/pages/mentorInternshipReview.js
frontend/src/pages/mentorSupervision.js
frontend/src/pages/recruitStudent.js
frontend/src/pages/recruitVerifyEmail.js
frontend/src/pages/register.js
frontend/src/pages/roleAccount.js
frontend/src/pages/staffCoopRequests.js
frontend/src/pages/staffDocuments.js
frontend/src/pages/staffGoogleAccount.js
frontend/src/pages/staffLogin.js
frontend/src/pages/staffPrerequisiteCatalog.js
frontend/src/pages/staffTeachers.js
frontend/src/pages/studentAccountOverview.js
frontend/src/pages/studentCompanyEvaluation.js
frontend/src/pages/studentCoopProjectView.js
frontend/src/pages/studentDashboardAccess.js
frontend/src/pages/studentGoogleAccount.js
frontend/src/pages/studentInternshipLog.js
frontend/src/pages/studentJobRecommendations.js
frontend/src/pages/studentMentorSync.js
frontend/src/pages/studentOverview.js
frontend/src/pages/studentProfileAddress.js
frontend/src/pages/studentProfileAdvisors.js
frontend/src/pages/studentProfileBirthCalendar.js
frontend/src/pages/studentProfileDraft.js
frontend/src/pages/studentProfileFeedback.js
frontend/src/pages/studentProfilePdfDraft.js
frontend/src/pages/studentProfilePdfImport.js
frontend/src/pages/studentProfileWorkspace.js
frontend/src/pages/studentProfileWorkspaceDraft.js
frontend/src/pages/studentProjectLinks.js
frontend/src/pages/studentSupervision.js
frontend/src/pages/student_coop.js
frontend/src/pages/superAdmin.js
frontend/src/pages/supervisionResult.js
frontend/src/pages/supervisionView.js
frontend/src/pages/teacherAccountEditor.js
frontend/src/pages/teacherAdminNavigation.js
frontend/src/pages/teacherCoop.js
frontend/src/pages/teacherCoopRequests.js
frontend/src/pages/teacherDashboard.js
frontend/src/pages/teacherGoogleAccount.js
frontend/src/pages/teacherListPresentation.js
frontend/src/pages/teacherListView.js
frontend/src/pages/teacherLogin.js
frontend/src/pages/teacherNavigation.js
frontend/src/pages/teacherPassword.js
frontend/src/pages/teacherPdfPreview.js
frontend/src/pages/teacherProfileImage.js
frontend/src/pages/teacherProjectDocuments.js
frontend/src/pages/teacherSearchToolbar.js
frontend/src/pages/teacherStatus.js
frontend/src/pages/teacherSupervision.js
frontend/src/recruit_student/recruit_student.html
frontend/src/recruit_student/recruit_verify_email.html
frontend/src/student_coop/student_coop.html
frontend/src/styles/account_overview.css
frontend/src/styles/auth.css
frontend/src/styles/coop_academic.css
frontend/src/styles/coop_activities.css
frontend/src/styles/coop_prerequisite_catalog.css
frontend/src/styles/coop_topic_exams.css
frontend/src/styles/department_head.css
frontend/src/styles/index.css
frontend/src/styles/internship_log.css
frontend/src/styles/legal.css
frontend/src/styles/main.css
frontend/src/styles/mentor.css
frontend/src/styles/recruit.css
frontend/src/styles/staff_documents.css
frontend/src/styles/staff_teachers.css
frontend/src/styles/student_coop.css
frontend/src/styles/student_coop_project.css
frontend/src/styles/student_profile.css
frontend/src/styles/super_admin.css
frontend/src/styles/supervision.css
frontend/src/styles/teacher_account.css
frontend/src/styles/teacher_coop.css
frontend/src/styles/teacher_dashboard.css
frontend/src/styles/teacher_design.css
frontend/src/styles/teacher_list_view.css
frontend/src/styles/teacher_password.css
frontend/src/styles/teacher_project_documents.css
frontend/src/styles/teacher_search.css
frontend/src/styles/teacher_workspace.css
frontend/src/super_admin/super_admin.html
frontend/src/teacher_coop/first_password_change.html
frontend/src/teacher_coop/teacher_coop.html
frontend/src/ui/feedback.js
frontend/src/ui/navigationScroll.js
frontend/src/validators/personName.js
frontend/src/validators/projectDocumentUrl.js
frontend/staff-login.html
frontend/teacher-login.html
frontend/terms.html
frontend/test/coopAcademic.test.js
frontend/test/coopRequestReadiness.test.js
frontend/test/coopTopicExams.test.js
frontend/test/jobMatching.test.js
frontend/test/mentorVerification.test.js
frontend/test/phase1.test.js
frontend/test/studentProfileContacts.test.js
frontend/vite.config.js
nlp-service/Dockerfile
nlp-service/README.md
nlp-service/app/__init__.py
nlp-service/app/api/__init__.py
nlp-service/app/api/v1/__init__.py
nlp-service/app/api/v1/chatbot.py
nlp-service/app/api/v1/job_matching.py
nlp-service/app/api/v1/profile_pdf.py
nlp-service/app/api/v1/resume_matching.py
nlp-service/app/api/v1/resume_ocr.py
nlp-service/app/core/__init__.py
nlp-service/app/core/config.py
nlp-service/app/core/logging.py
nlp-service/app/main.py
nlp-service/app/nlp/__init__.py
nlp-service/app/nlp/chatbot/__init__.py
nlp-service/app/nlp/chatbot/intent_classifier.py
nlp-service/app/nlp/chatbot/response_selector.py
nlp-service/app/nlp/common/__init__.py
nlp-service/app/nlp/common/preprocessing.py
nlp-service/app/nlp/matching/__init__.py
nlp-service/app/nlp/matching/feature_extraction.py
nlp-service/app/nlp/matching/similarity.py
nlp-service/app/schemas/__init__.py
nlp-service/app/schemas/chatbot.py
nlp-service/app/schemas/job_matching.py
nlp-service/app/schemas/resume_matching.py
nlp-service/app/services/__init__.py
nlp-service/app/services/chatbot_service.py
nlp-service/app/services/job_matching_service.py
nlp-service/app/services/matching_service.py
nlp-service/app/services/profile_pdf.py
nlp-service/app/utils/__init__.py
nlp-service/app/utils/file_io.py
nlp-service/data/embeddings/.gitkeep
nlp-service/data/models/.gitkeep
nlp-service/data/models/chatbot/.gitkeep
nlp-service/data/models/matching/.gitkeep
nlp-service/data/processed/.gitkeep
nlp-service/data/processed/chatbot/faq_seed.json
nlp-service/data/raw/.gitkeep
nlp-service/requirements.txt
nlp-service/tests/test_resume_matching.py
```
