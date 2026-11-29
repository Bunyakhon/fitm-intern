# W2-F05-UI-007 — Staff Company Management & Data Table

29 พฤศจิกายน 2026 · Asia/Bangkok · CWIE-IT CoopConnect · Requirements F05 / C03 / S19

**Status: Implemented / Manual Acceptance Pending. Tests: NOT RUN — USER-OWNED TESTING.**

## A. Executive Summary

ปรับ Shared Frontend ของ Staff และ Super Admin Staff Workspace ทั้ง 3 Tabs: ข้อมูลสถานประกอบการ, ประกาศรับสมัครงาน, ความคิดเห็นนักศึกษา. เพิ่ม Breadcrumb/Header/Summary Hierarchy/White Main Card/Active Tab Indicator/Grouped Toolbar/Result Count; แก้ Column Sizing/Name Wrapping/Contact Lines/38px Action Button/Badges/Pagination/Modal Presentation และ Contextual Loading/Empty/Error/Retry. ใช้ API/Live Permissions/Review/Moderation/Consent/Audit เดิม; งาน Refinement 6 รายการรอบก่อนคงอยู่.

Source พร้อมให้ผู้ใช้ตรวจรับ ไม่ใช่ผล Visual/Runtime Acceptance และไม่ประกาศ F05/C03/S19 หรือ Week 2 Completed.

## B. Root Cause

| Problem | Actual source evidence | Fix |
| --- | --- | --- |
| Company Name แคบ/Row Number กว้าง | `companyDirectory.js` เรียก `workspaceUi.table()` → `teacherListView.createTeacherTable()` สร้าง `.teacher-data-table`; `teacher_list_view.css` กำหนด `.teacher-page .teacher-data-table th:first-child {width:18%}` และ `th:nth-child(2) {width:6%}` ซึ่งเป็น Student List Preset | ใช้ Shared Table Constructors เดิมแต่เปลี่ยนเป็น `.f05-data-table`/`.f05-table-scroll` พร้อม Colgroup เฉพาะ F05 |
| ข้อความอังกฤษ/ไทยแตกผิดจังหวะ | `.teacher-page .teacher-data-table th,td` ใน `teacher_list_view.css` และ `.coop-workspace .teacher-data-table :is(th,td)` ใน `coop_workspaces.css` มี `overflow-wrap:anywhere` เมื่อ Company Column เหลือ 6% | Company Column 28%, `word-break:normal; overflow-wrap:break-word; white-space:normal`; ไม่ Ellipsis ชื่อบริษัท และเปิดชื่อเต็มใน Detail ได้ |
| ปุ่มจัดการเกือบเต็ม Cell | `.teacher-page .teacher-data-table .teacher-button {width:100%}` ใน `teacher_list_view.css`; Row Menu เดิมใช้ `.teacher-button` | F05 ใช้ Table Class ของตนเองและ `.f05-icon-button` กำหนด 38×38px พร้อม Icon/Accessible Name |
| Table Layout ไม่เหมาะกับ F05 | `.teacher-page .teacher-data-table` กำหนด fixed/min-width 900px และ 7 Student-column Widths; Company Directory ไม่มี Colgroup ของตัวเอง, Jobs ใช้ 8 Columns; Shared Mobile Rules เปลี่ยน Table เป็น Block | แต่ละ Main Table มี Fixed Layout/Colgroup/Min-width 960px และ Internal Horizontal Scroll ทุก Breakpoint; Modal Tables ใช้ Auto Layout ภายใน Scroller |
| Contact ติดกัน | `companyDirectory.js` เดิมส่งหนึ่ง String `${email} / ${phone}` เป็น Cell | แยก DOM คนละบรรทัด มี Mail/Phone Outline Icons; Long Email Wrap ภายใน Cell |
| Tabs/Summary/States เรียบและไม่สอดคล้อง | Company Directory ใช้ Generic Tabs/Summary; เมื่อเข้า Moderation ล้าง Summary; รายการว่างมีข้อความเดียว | Scoped F05 Structure/Icons/Active Indicator/Global Summary ทุก Tab/State Cards ตาม Context |

หลักฐานนี้เป็น Source/CSS Inspection ของ Current Baseline ไม่ใช่การวัด Computed Styles หรือ Screenshot จาก Browser รอบนี้. ไม่มีการแก้ Shared Teacher Table CSS เพื่อแก้ F05.

## C. Before / After

| Area | Before | After |
| --- | --- | --- |
| Page Header | Title + คำอธิบายสั้น | Breadcrumb พื้นที่เจ้าหน้าที่ / จัดการสถานประกอบการ, Building Icon, Title/Description ตาม Prompt |
| Summary Cards | Label/Value เรียบ; หายเมื่อเข้า Moderation | 4 Cards/Icons/ตัวเลขเด่น/Amber Pending/Green Published; Global `/summary` ทุก Tab; Retry แยกจาก List |
| Tabs | Generic Filled Button | White Main Card, Outline Icons, Navy Text/Bottom Indicator, Roving Focus/ARIA/Arrow/Home/End |
| Search Toolbar | Controls + Add ปะปน | Tab Header/Description + Add ด้านขวาเมื่อมีสิทธิ์; Search กว้างกว่า Filters, Search/Clear อยู่กลุ่มเดียวกัน |
| Result Count | รวมอยู่กับ Pagination | Filtered Total + Page Size ชัดเจน แยก Global Summary และ Page Range |
| Tables | Student Preset/Contact บรรทัดเดียว/Full-width Button | F05 Colgroups/Company Name Wrap/Contact แยกบรรทัด/Compact Menu/Row Divider/Hover |
| Job Table | Company แยกอีก Column/8 Columns | Title + Company + Submitted Date ใน Cell เดียว; 6 Columns; Compensation/Expiry/Review History อยู่ Detail ครบ |
| Recommendation Table | 5 Columns ไม่มี Preview | 7 Columns/Choice Tone/Plain-text Reason Preview/Updated Date/Moderation Badge/Full Detail |
| Status Badges | Company Verification เป็นข้อความ; Job Generic Badge | True Server State + Status Tones/Icons; Values/Existing Thai Mapping เดิม |
| Floating Menu | Shared Portal เดิมแต่ปุ่มยืด | Shared Portal เดิมพร้อม 38px Trigger/Accessible Name; Max-height/Scroll อยู่ใน Viewport |
| Pagination | Generic Controls | Existing Pager + Compact Outline/Current Navy/Disabled State; Server Pagination เดิม |
| Modals | Generic UI | Scoped Header/Grid/Sections/Controls/Tables/Long Text Wrap; Shared Modal Lifecycle เดิม |
| Responsive | สืบทอด Student Table Mobile Block | Scroller เฉพาะ Table, Summary 4/2/1–2 Columns, Toolbar/Tabs Wrap; ข้อมูลยังเข้าถึงครบ |
| Empty/Error | ข้อความรวมตามตัวกรอง | Empty Directory/Search/Jobs/Pending Moderation/Other Filter/Loading/Network Error/Retry/Auth แยกกัน |

Tab Default ยังเป็น Companies; Job Status Default ยัง pending_review; Search/Filters/Apply/Clear เดิมและ Reset Page 1 ตามเดิม. Persist เฉพาะ Tab ใน Page Query `f05_tab=companies|jobs|recommendations` (ไม่มี API Parameter ใหม่). `#staffJobs` ยังเลือก Jobs; เมื่อเลือก Tab จาก Legacy Hash จะ Normalize กลับ `#staffCompanies` พร้อม Query. Refresh/Back/Forward ใช้ Existing Staff/Admin Routers ร่วมกับ Local Popstate Listener; ไม่เลือก Tab ที่ไม่มี Permission. Modal/Busy Guard ป้องกัน History Switch ระหว่างมีหน้าต่าง/กำลังโหลด. เลือก Tab เดิมไม่ยิง List ซ้ำ; SetActive/History มี Same-route Guard และ Dispose ยกเลิก Listener.

Summary/Error แยกจาก List จึงไม่มีการเอาจำนวนแถวใน Page มาแสดงแทน Global Count. ตัวเลข Placeholder เป็น “—” ระหว่างโหลด/ผิดพลาด ไม่ Fake Zero หรือ Hardcode Totals.

## D. Final Column Widths

Main Tables ใช้ `width:100%; table-layout:fixed; min-width:960px`. `colgroup` อยู่ใน `companyDirectoryUi.js` และไม่ใช้ Student `nth-child` Presets. ไม่มี Fixed Width บน Page/Content Container.

| Table | Columns / Actual widths | Page size |
| --- | --- | --- |
| Company Directory | ลำดับ 5% / สถานประกอบการ 28% / อีเมล-โทรศัพท์ 24% / จังหวัด 15% / จำนวนประกาศ 8% / ยืนยันอีเมล 14% / จัดการ 6% | 5 (เดิม) |
| Job Postings | ลำดับ 5% / ตำแหน่ง-บริษัท 35% / หมวดหมู่ 22% / จำนวนรับ 10% / สถานะ 20% / จัดการ 8% | 5 (เดิม) |
| Recommendations | ลำดับ 5% / สถานประกอบการ 28% / ความคิดเห็น 17% / เหตุผล-สรุป 20% / แก้ไขล่าสุด 10% / สถานะ 14% / จัดการ 6% | 12 (เดิม) |

ลำดับใช้ `(page-1)*pageSize + index + 1` จาก Pagination จริง. Row Height ปล่อยตามเนื้อหา, Cell Padding 14×12px, Action Cell Padding แนวนอน 6px เพื่อให้ปุ่ม 38px พอดีที่ความกว้างขั้นต่ำ. Header ประมาณ 48px, Font 13px/Body 14px. Names/Province ตัดตามคำ; Long Email/Reason Wrap; Reason Preview สูงสุด 180 Unicode Code Points มีป้ายให้อ่านฉบับเต็มใน Detail (ไม่เปลี่ยนข้อมูลจริง).

Adaptation ตาม Contract จริง: Moderation List ส่ง `updated_at` จึงใช้หัวข้อ “แก้ไขล่าสุด” แทนวันที่ส่ง; Backend รองรับ q/status ไม่มี Choice Filter จึงไม่เพิ่ม Filter ประเภทความคิดเห็น. วันที่ส่งประกาศยังแสดงใน Job Cell ตาม `created_at` ของ List DTO เดิม และ Detail ใช้ submitted_at เดิม. Compensation/Expiry/Review Preconditions ยังอยู่ใน Detail เดิม. ไม่มี Backend Blocker ที่ต้องแก้เพื่อทำ UI ตามขอบเขตนี้.

## E. Shared Components

- Staff `staffDocuments.js` และ Super Admin `superAdminWorkspaces.js` เรียก `mountCompanyDirectory()` เดิม. เพิ่ม `companyDirectoryUi.js`/`company_directory.css` ชุดเดียว ไม่มี Staff/Admin Implementation ซ้ำ.
- Reuse `workspaceUi` สำหรับ Field/Button/Grid/Pager/Modal และ `createTeacherTable`/`appendTeacherTableRow` สำหรับ Table DOM/Semantics; เปลี่ยนเฉพาะ Presentation Classes/Colgroup ใน F05.
- ใช้ `organizationIcon`/Staff-Head Outline Renderer เดิม และ Phone Path เฉพาะ F05; ไม่แก้ Icon System ของหน้าอื่น.
- `mountStaffTeacherActions` Portal เดิมใช้ร่วมกับ Company/Job/Recommendation Row; เมนูแสดงเฉพาะ Actions ที่มีอยู่. Job/Moderation Approve/Reject ยังอยู่ใน Detail ตาม Permission/Server Response เดิม. ไม่เพิ่ม Delete.
- `workspaceUi.modal`/Shared Feedback/Confirmation คง Focus Trap/Escape/Return Focus/Body Scroll Lock/Draft/Saving/Validation. เพิ่ม `.f05-modal` เฉพาะหน้าต่างของ F05.
- Styles จำกัด `.f05-workspace`/`.f05-modal`/F05 Table/Portal Classes. Dispose ลบ `.f05-workspace` จาก Shared Root ก่อนสลับไป T03 และ Abort Local History Listener; ไม่เปลี่ยน Shared Global Table/Buttons.

## F. File Changes

Baseline เดิมมี 20 Uncommitted Files (16 Modified + 4 Untracked); งานนี้แตะเพิ่ม/ต่อยอด **8 Files** เท่านั้น.

| Type | File | Reason / baseline |
| --- | --- | --- |
| Modified | frontend/src/pages/companyDirectory.js | Shared F05 Structure/Tabs/Summary/Table Rows/Feedback/History; เดิม Clean |
| Modified | frontend/src/pages/recommendationModeration.js | Toolbar/Table/State/Row Actions Presentation; Moderation Mutation เดิม; เดิม Clean |
| Added | frontend/src/pages/companyDirectoryUi.js | Scoped Adapter สำหรับ Shared UI/Table/Badges/Icons/State/Compact Trigger |
| Added | frontend/src/styles/company_directory.css | F05-only Columns/Layout/Controls/Responsive/Modal/Portal Presentation |
| Modified | README.md | Usage/Tab Persistence/Table Contracts; ต่อจาก Baseline รอบก่อน |
| Modified | HANDOFF_fitm-intern.md | Current Task/ผลจริง/ข้อจำกัด/Next Task; เก็บประวัติรอบก่อน |
| Modified | docs/testing/F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md | เพิ่ม 27 F05-UI Cases โดยรักษา Case IDs/ผลเดิม; ต่อจาก Baseline |
| Added | docs/testing/WEEK2_F05_UI_DATATABLE_REFINEMENT_REPORT.md | Final Report ตาม Prompt นี้ |

Deleted Files: ไม่มี. Baseline อีก 17 Files คงเดิม รวม Backend/Email/Management Logic/Student Tabs/Styles/Tests/Previous Refinement Report. ไม่แก้ Active .env หรือข้อมูลบัญชี.

## G. Regression Review

Source/Diff Review เท่านั้น: API URLs/Envelope/Query Allowlist/Server Pagination/Company CRUD/Validation/Expected Version/Canonical Company Relations เดิม. การแสดงชื่อบริษัทเป็น Detail Button ใช้ Existing openCompany; Row More ใช้ Actions เดิม. อีเมล/โทรศัพท์ยังแสดงตาม Staff Permission เดิม ไม่เพิ่ม Contact Fields/Identity Disclosure.

Job Review ใช้ Existing can_review จาก Detail/Live Backend Guard/Confirmation/Reject Reason/Transaction/Genuine Staff-Super Admin Actor/Audit. W2-LOGIC-006 เดิมใน Baseline ไม่ถูกแก้: Authorized Verified Company Create เข้า pending_review ไม่มี Recruitment Email/Token ซ้ำ และยังไม่ Publish เอง.

S19 อ่าน Consented List เดิมและ Reason ที่ API คืนตาม companies.manage; Render ทุกค่า/Preview ด้วย textContent ไม่ใช้ innerHTML. ไม่มี Private Query/Student Impersonation/Owner Reason or Choice Edit. Consent/Approved Revision/Moderation/Publication Threshold 5 Distinct Students/Audit เดิม. ไม่มี Summary Aggregate สมมติของ Moderation.

S20 Read Projection/Student Roster/T03 Scope คงเดิม; F07/O02/Teacher/Student/S16/S11-S20/S12-S19 Styles/Workflows ไม่แก้. ไม่มี Global Overrides ของ table/th/td/button/card/btn; F05 Class Cleanup ป้องกัน Style ค้างบน Root ที่ Super Admin Reuse. Auth/JWT/Logout/Cross-tab/Production Permissions/Feature Flags/Backend/DB/Secrets ไม่แก้. ข้อความ “คงเดิม” เป็นผลอ่าน Source/Diff ไม่ใช่ Regression Test PASS.

## H. Validation

**Tests: NOT RUN — USER-OWNED TESTING.** Prompt นี้อนุญาต Source Inspection/Relevant Diff/Static/Syntax เท่านั้น; ไม่ใช้สิทธิ์จากงานก่อนรัน Automated/Build/Browser/Integration รอบใหม่.

- Executed: `node --check` 3 Files (`companyDirectory.js`, `companyDirectoryUi.js`, `recommendationModeration.js`) Exit 0 ไม่มี Parse Error; ไม่ Execute Module/DOM/API/Test.
- Static review: ตรวจ Constructors/Callers/Shared Modal-Menu Lifecycle/Staff-Admin Mount Paths/Backend Read Contracts/Widths/CSS Specificity/Scope/UTF-8 จากเนื้อหาและ Relevant Diff. ไม่วัด Layout/Computed Styles จริงและไม่อ้าง Pixel/Accessibility Acceptance ว่าผ่าน.
- Tests Executed: ไม่มี. ไม่มี Test Infrastructure เฉพาะ F05 UI ใน Source Tests ที่ค้นพบ; ไม่เพิ่ม Automated Test Suite ในงานที่ให้เขียน Manual Cases นี้.
- Not run: Automated Tests ทั้งเก่า/ใหม่, Frontend Build, Browser Testing/Automation/Playwright, Integration/API/DB/Health, Provider/SMTP, Restart/Rebuild. ไม่สร้าง Fixture/Seed/บัญชี/Permission/Data เพื่อให้ผ่าน.
- Remaining risks: Visual 6 Viewports/Long Names/Thai Word Boundaries/Touch/Table Scroll/Menu/Keyboard/History/Focus/Real Permission Changes/Parallel Requests/Modals ต้องตรวจ Browser จริง. Syntax ไม่ยืนยัน Behavior หรือ Security. Source guards/lifecycle เป็น Implementation ไม่ใช่ผล Runtime.
- Blockers: ไม่พบ Backend/Schema Change ที่จำเป็นจาก Source. ไม่เติม Choice Filter/Submitted Date ของ Moderation ที่ Contract ไม่มี; ใช้ Existing Fields ตามส่วน D.

คำสั่งที่ผู้ใช้สามารถรันเองเพื่อ Build ภายหลัง (Windows CMD, จาก Repository Root; Codex **ไม่ได้รัน**):

```cmd
cd frontend
npm run build -- --configLoader native
```

Native Config Loader เป็นทางเลือกจากข้อจำกัด Default Loader ในประวัติ ไม่ถือว่า Build รอบนี้ผ่าน. ไม่มี Lint/Typecheck Script ใน frontend/package.json ที่อ่าน และไม่สมมติคำสั่ง Browser/Integration Suite ที่ไม่มีอยู่. Manual Cases ครบ 27 อยู่ใน Checklist; ผู้ใช้บันทึก PASS/FAIL/BLOCKED/NOT RUN พร้อมหลักฐาน/วันที่เอง.

## I. Manual Retest

Preconditions: Services Dev เดิมทำงาน, Staff Active Account; Genuine Super Admin มี companies.read และสิทธิ์ manage/review ตามงานที่ตรวจจริง. ใช้ข้อมูลที่เกิดจาก Workflow ปกติ; ชุดทดสอบสร้าง/แก้/Review เป็นงานของผู้ใช้ที่มีสิทธิ์. ไม่ Fake Actor/Placement/Verification/Opinion หรือเปิด Permission เพื่อทดสอบผ่าน. หากยังไม่มี Data/Permission ให้ผู้ใช้บันทึกข้อจำกัด ไม่ถือ Empty UI เป็นผลตรวจ Behavior ทั้งหมด.

| Steps / scope | Expected result | Screenshot / evidence |
| --- | --- | --- |
| เปิด Staff → จัดการสถานประกอบการ (F05-UI-01–06) ตรวจ Header/Summary/Tabs/ชื่อ CYBER PAY TECHNOLOGY หรือชื่อยาวที่มีอยู่/Contact/Action Trigger | Default Company, 4 Global Cards, Column Sizing 5/28/24/15/8/14/6, Name Wrap ตามคำ, Contact แยกบรรทัด, Trigger 38px | ภาพเต็มหน้า + Table Detail ปิด PII |
| เปิด Menu แถวแรก/ท้าย; ลอง Click Outside/Escape/Tab/Arrow/Home/End, Resize/Scroll (07/23) | Portal ไม่ถูก Clip, Position Clamp, Escape/Return Focus ตามเดิม; Scroll ปิด Menu ตาม Existing Implementation; ไม่มี Menu/Listeners ซ้ำ | Screen Recording ปิดข้อมูลส่วนตัว |
| Search/Province/Verified/Category/Status/Clear และไปหน้าแรก/ท้าย/Zero/Out-of-range ตามปกติ (08–10) | q/Filters เดิม; Apply Reset Page1; Page Clamp; Global Summary ไม่เปลี่ยนตาม Page; Filtered Total/Page Range แยก | ก่อน/หลัง Filter + Sanitized Request Paths/Pagination |
| Create/Edit Company, Cancel Draft/Save/Validation/Conflict; เปิด Detail/Student Roster/S20 Read (11) | Modal Scroll/Focus Trap/Return Focus/Unsaved Protection/Version/Readonly Email/Scope เดิม; ไม่มี Raw UUID เป็นหัวข้อหลัก | ภาพ Modal/ผล Save หรือ Validation ที่ลบ PII |
| เลือก Jobs, เปิด Direct #staffJobs, Refresh/Back/Forward/สลับ Tabs หลายครั้ง (02/12) | Jobs Tab ตรง URL; f05_tab ไม่ใช่ API Filter; Default Pending Review เดิม; แสดง Title/Company/Submitted Date; ไม่มี Duplicate List Request ต่อการเปลี่ยน Tab | ภาพ URL ที่ไม่มี Token + Network Path/Count |
| ดู Job Status ทั้ง 6 ตามข้อมูลจริง; Detail Compensation/Expiry/History; Staff/Admin Approve/Reject ตามสิทธิ์ (13/14/25) | Badge ตาม Server; Detail ครบ; can_review/Reject Reason/Genuine Actor/Transaction/Audit เดิม; Authorized Company Job ยัง pending_review ก่อน Review | ภาพ Status/Review Confirmation/History ที่ปิด PII |
| เลือกความคิดเห็นนักศึกษา ค้น q/กรอง Pending/Approved/Rejected/All; เปิด Preview/Full Detail/History/Approve/Reject Revision (15/16) | Reason Plain Text/ไม่มี Script, Preview อ่านเต็มได้ผ่าน Detail, updated_at ไม่อ้างเป็น Submitted Date; Consented Rows เท่านั้น; Policy/5 Distinct Students เดิม; Page12 | ภาพ List/Detail/Filter/History โดยปิดเหตุผลส่วนตัว |
| ทำ Zero/Filtered/Loading/Offline/Retry และ Session หมดอายุตามปกติ (17/18) | Empty ตาม Context; Pending Moderation มี Title เฉพาะ; Loading ก่อนผล; Network/Auth ไม่เป็น Empty; Summary Error แยกจาก List; Retry ได้ | ภาพแต่ละ State/HTTP Code ไม่แนบ Credential |
| ตรวจ 1920×1080, 1440×900, 1366×768, 1024×768, 768×1024, 390×844 พร้อมชื่อ/อีเมล/เหตุผลยาว (19–22) | Desktop4/Tablet2/Mobile1–2 Summary; Toolbar/Tabs Wrap; Internal Table Scroll; No Page Overflow/No Hidden Essential Columns; Modal อยู่ในจอ | ภาพทั้ง 6 ขนาด + Scroll Recording |
| Keyboard เข้าทุก Tab/Filters/Table Scroller/Menu/Modal (23) | ARIA Selected/Labelledby/Controls/Roving Focus/Arrow/Home/End/Native Enter-Space/Visible Focus ทำงานจริง | Keyboard Checklist/Recording |
| เปิด Super Admin Staff Workspace → F05; สลับไป T03/โมดูลอื่นและกลับ (24–26) | Shared UI เหมือน Staff; Permission-specific Actions; Genuine Actor/Audit เดิม; F05 Scope/Listener/Portal Cleanup; Teacher/F07/O02/S16/Student/Staff Dashboard อื่นไม่เปลี่ยน | ภาพ Staff เทียบ Admin/หน้า Regression |
| ทวน Refinement ทั้ง 6 งานรอบก่อนตาม Report เดิม (27) | Email Branding/Public Verification/No-repeat Management Verification/Student Tabs/States/Drafts เดิมคงอยู่ | ผลผู้ใช้วันที่ใหม่อ้าง REF IDs เดิม |

[Acceptance Matrix 27 Cases](F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md#w2-f05-ui-007--manual-acceptance): ทั้งหมด **NOT RUN / PENDING USER RESULTS** ในงานนี้. Checklist 78 Cases เดิม/ACT/Student Cases และผลเก่าคงแยก; ไม่ยกเป็น Manual PASS รอบนี้.

## J. Runtime Instructions

ไม่ต้องรันคำสั่ง Runtime เพิ่มสำหรับ Dev Compose เดิมที่ Mount Source และ Vite Hot Reload. เมื่อ Source Reload ตามปกติ ให้ Refresh หน้า Staff/Super Admin แล้วตรวจตามส่วน I. ไม่มี Docker Restart/Rebuild/Restart PostgreSQL/Migration/DB Init/Dependency Update/Deploy ในงานนี้. คำสั่ง Optional Build สำหรับผู้ใช้แสดงในส่วน H และไม่ใช่ขั้นตอนที่ Codex Execute.

## K. Git Status

- Initial HEAD: `f64308d64cf49eb608cfa6c0c9086594c9d144b7`, Branch main.
- Initial Status: **16 Modified + 4 Untracked / 0 Deleted**, ทั้งหมดจาก Refinement รอบก่อน. ไม่ใช่ Clean; Relevant Diff/Reports/Current Source อ่านก่อนทำ.
- Final Status: **18 Modified + 7 Untracked / 0 Deleted** (25 Files รวม Baseline).
- งานรอบนี้: **5 Modified** (2 Source เดิม Clean + 3 Documentation ที่อยู่ใน Baseline) และ **3 Added/Untracked**; อีก 17 Baseline Files ไม่แตะ. รายชื่อครบในส่วน F. ไม่ Reset/Restore/Revert/Stash/Clean/Commit/Push/PR; HEAD ไม่เปลี่ยน.
- Handoff/README/Checklist ต่อจากเนื้อหาเดิมและเก็บประวัติ 6 งาน/Final Activation. ไม่แก้ Baseline Backend/Student/O02/Email Source หรือ Untracked Tests/Report เดิม.

## L. Final Declaration

No Git Commit · No Git Push · No PR · No Database Changes · No Backend API Changes · No Unauthorized Security Changes · No Project Tracker Update · No Week 3 Implementation. ไม่แก้ .env/Secrets/SMTP/Login/OAuth/RBAC/Models/SQL/Dependencies/Historical Data/Real Accounts; ไม่มี Email/Provider/Database Side Effects.

Pending Decisions: ไม่มี Policy Decision ใหม่; ใช้ Contract เดิมตามข้อจำกัด Fields/Filters ที่ระบุ. Remaining Issues: Manual Visual/Browser/History/Modal/Menu/Live Permissions/Regression และ Build ยังไม่ได้ดำเนินการโดย Codex. **NEXT TASK: รอผลผู้ใช้จาก F05-UI-01–27 และแก้เฉพาะปัญหาที่ได้รับยืนยัน; Week 2 ยังไม่ Completed.**
