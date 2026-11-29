# F05 Targeted UI Fix — W2-F05-008–013

29 พฤศจิกายน 2026 (Asia/Bangkok) · Shared Staff / Genuine Super Admin Staff Workspace

**008–012: Implemented / Manual Acceptance Pending. 013: Backend capability blocker. Tests: NOT RUN — USER-OWNED TESTING.**

## Root Cause / Fixed Tasks

| Task | Source cause / change |
| --- | --- |
| 008 Rename | เปลี่ยน Section/Tab/Caption/Related Labels เป็นประกาศรับสมัครนักศึกษาสหกิจศึกษา; Job Modal Title ตาม Prompt. ไม่เปลี่ยน API/Route/Hash/Identifiers |
| 009 Company Modal | `openCompany()` เดิม Append Recommendation Summary ลง `dialog.body` นอก Tab Content และ Return จาก Recommendations ก่อนอัปเดต Active State. เอา Summary นอก Tab ออก, เลือก Active ก่อนทุก Branch, Dispose Published View/Invalidate Subrequest เมื่อเปลี่ยน Tab/ปิด Modal. ข้อความ Threshold แสดงเฉพาะ Published Recommendations Tab ตาม API เดิม |
| 009 Empty Students | ใช้ Icon/Title/Description “ยังไม่มีนักศึกษาสหกิจ” และอธิบายว่าเฉพาะคำร้องที่เชื่อมกับบริษัทในสิทธิ์ของผู้ใช้. ไม่เปลี่ยน Scope/Query และไม่สร้าง Pagination สำหรับ Empty List |
| 010 Job Modal | เดิม Job Description/Fields ทั้งหมดอยู่ใน Key-value Grid เดียว. แยก Title/Company/Category/Status, 4 Metric Cards (จำนวนที่รับ/ข้อความค่าตอบแทนจริง/วันต่อสัปดาห์/รูปแบบงาน), Submission/Expiry, Job Description, Siblings, Review History และ Rejection Reason. Plain Text + Line Break; ไม่เติมหน่วยค่าตอบแทน ไม่อ้างจำนวนว่างคงเหลือ |
| 011 Modal Table/Pager | เดิม Company Jobs มี 9 Columns และสืบทอด min-width960px; Pager Styles เฉพาะ `.f05-workspace` ไม่ตรง Modal ที่อยู่ใน Portal. ลดเป็น 5 Columns: Title-Category40% / Quota10% / Compensation22% / Status18% / Action10%, min680px. ฟิลด์ที่ย้ายออกยังอยู่ Job Detail. Modal max1120px ภายใน Viewport; Result Count ซ้าย/Pager ขวา/Current Navy; Empty List Return ก่อนสร้าง Pager |
| 012 Scoped CSS | Header มี Outline Icon/Title/Company Context/Close Icon, 4 Detail Tabs ใช้ Indicator/ARIA/Keyboard, Header/Footer อยู่นอก Body ที่ Scroll และ Sticky Chrome, White Section Cards/Light Body/Wrap/Responsive. ไม่แก้ Global Table/Buttons หรือ Dashboard อื่น |

เมนู Compact38px ใน Company Modal Reuse `mountStaffTeacherActions` ผ่าน optional `portalRoot=dialog.panel`: อยู่ภายใน Focus Trap และไม่ถูก Inert แบบ Portal ใน document.body. Default ของทุก Caller เดิมยังเป็น document.body; Keyboard/Outside/Escape/Position/Scroll-close เดิม. Menu ถูก Close เมื่อเปลี่ยน Tab/Modal และ Dispose พร้อม Workspace. Shared Modal Controller/Focus Trap/Body Scroll Lock/Draft/Review Confirmation เดิมไม่เปลี่ยน.

## Updated Files

- `frontend/src/pages/companyDirectory.js` — Rename/Company Tab Isolation/Empty/Pager/5-column Modal Table/Job Cards; ต่อจาก Baseline Modified.
- `frontend/src/pages/companyDirectoryUi.js` — F05 Modal Header Adapter/Context และ companyJobs Colgroup; เดิม Untracked จาก 007 ไม่ใช่ไฟล์เพิ่มใหม่รอบนี้.
- `frontend/src/styles/company_directory.css` — Scoped Modal Width/Chrome/Tabs/Cards/Table/Pager/Responsive; เดิม Untracked จาก 007.
- `frontend/src/pages/staffTeacherActions.js` — เพิ่ม optional Portal Root เพียงจุดเชื่อมที่จำเป็น; Default/Workflow เดิม.
- `README.md`, `HANDOFF_fitm-intern.md` — Usage/Current Delivery/Blocker โดยเก็บประวัติเดิม.
- Added: `docs/testing/WEEK2_F05_MODAL_TARGETED_FIX_REPORT.md` ตาม Prompt นี้. ไม่มีไฟล์ลบ/รายงานหรือชุดทดสอบเพิ่มอื่น.

## Delete Capability / Blocker — W2-F05-013

**Backend Delete บริษัท/ประกาศสำหรับ Staff/Admin ยังไม่ได้ Implement; ไม่สร้างปุ่มที่ใช้งานไม่ได้.** ตรวจ Actual Factory `coopWorkspace.routes.js` ที่ Mount ใน `/api/staff/companies` และ `/api/admin/f05`, Legacy Staff Job Routes และ `companyDirectory.service.js`: มี Read/Create/Patch/Review แต่ไม่มี Delete/Archive/Withdraw สำหรับ Actor เหล่านี้. `POST /api/company-management/jobs/:id/withdraw` ที่มีอยู่ใช้ HttpOnly Company Session/Company Ownership/Version; ไม่ใช่ Staff/Admin Contract จึงไม่เรียกแทนและไม่เรียก Withdraw ว่าลบถาวร. Account Delete ของ Admin ไม่ใช่ Company/Job Delete.

Source Dependencies ที่ตรวจ: Company → Jobs/Submissions/Access Tokens ใช้ RESTRICT; Recommendations → Company และ Review → Job ใช้ RESTRICT; Coop Requests → Company/Job ใช้ SET NULL ซึ่งยังต้องรักษา Canonical References/Snapshots ไม่ใช่อาศัย FK ให้ลบได้. S20 Location/Recommendation/Review History ผูก Request และมี Retention/RESTRICT; Tokens/Verification Records ผูก Company + Submission. Job ทุกแถวมี submission_id; การลบอาจเปลี่ยนหลักฐานชุดประกาศ/Verification แม้ไม่มี Request. ไม่ Cascade/Delete/เปลี่ยนข้อมูลใดระหว่างงานนี้.

Minimal Backend Proposal (ยังไม่ Implement/Apply; ต้องอนุมัติแยก):

1. ใช้ Shared Staff/Admin Workspace Authorization/Live Genuine Principal เดิม. Company Removal อาจใช้ companies.manage หลังอนุมัติ; สิทธิ์ Job Removal/Withdraw ต้องตกลงแยก ไม่ถือ job-postings.review เป็นสิทธิ์ลบอัตโนมัติและไม่ Auto Grant.
2. Transaction + Lock Principal/Company/Job และตรวจ Expected Version; ตรวจ Referencing Requests/Placements/Reviews/Recommendations/Submissions/Verification/Access Records ซ้ำบน Server. บริษัทหรือประกาศที่มีประวัติ/References ต้องปฏิเสธการ Hard Delete ด้วย Conflict; ไม่ลบ Dependents เพื่อให้ผ่านและไม่พึ่ง Client can_delete เพียงอย่างเดียว.
3. อนุมัติ Retention/Withdrawal Policy ก่อน: Published Job ควรใช้ชื่อ “ถอนประกาศ” เมื่อมี Staff/Admin Endpoint ที่ตรวจสิทธิ์จริงและใช้ status/withdrawn_at ที่มีอยู่. Company Archive ไม่มี Workflow ที่พบใน F05; หากต้องเพิ่ม Field/Schema ต้องขออนุมัติแยก. Job ที่ผูก Submission/Verification ต้องคงหลักฐาน ไม่ถือว่าไม่มี Request แล้วลบได้ทันที.
4. Audit ต้องรองรับ Genuine Staff/Admin แบบ Atomic พร้อม Mutation และเก็บชื่อ/Target/เหตุผลที่จำเป็นตามนโยบายข้อมูล. Review History ปัจจุบันเป็น Approve/Reject ไม่ควร Fake Decision เพื่อบันทึก Delete/Withdraw; Retention/Audit Contract สำหรับสอง Actor ต้องกำหนดก่อนเปิด Endpoint. หากต้อง Schema เพิ่มให้เสนอแยก ไม่ทำใน Task นี้.
5. หลัง Backend Contract ได้รับอนุมัติ/Implement แล้วค่อยเชื่อม Row/Detail Danger Actions + Shared Confirmation ระบุชื่อ + Refresh Summary/Table/Pagination. รอบนี้ยังไม่มี Action ดังกล่าว.

## Validation Results / Remaining Risks

- Executed เฉพาะ `node --check` สำหรับ companyDirectory.js/companyDirectoryUi.js/staffTeacherActions.js: Exit0 ไม่มี Parse Error. Source/Diff/UTF-8 อ่านเฉพาะส่วนที่เกี่ยวข้อง; ไม่ถือ Syntax เป็นผล Behavior/Visual/Security Acceptance.
- **Tests: NOT RUN — USER-OWNED TESTING.** ไม่รัน Automated Tests/Build/Browser/Integration/API/DB/Health; ไม่มี Email/Provider/DB Writes/Restart/Rebuild/Dependencies/Tracker/Commit/Push/PR. ไม่แก้ Backend/API/Models/Schema/Secrets/Login/RBAC/Policy.
- ยังต้องตรวจ Modal Layout/Viewport/Scroll/Focus/Menu/Async Tab Races/Permissions/Review จริง. Shared Portal Option Default คงเดิมจาก Source; F07/O02 Regression ยังไม่ได้ทดสอบ. W2-LOGIC-006/S19/S20 และงานก่อนหน้าคงอยู่ ไม่ยกผลเก่ามาเป็นผลใหม่.

## Manual Retest Instructions

ทุกกรณี **NOT RUN / PENDING USER RESULTS**; ใช้บัญชี/ข้อมูลจริงตามสิทธิ์และปิด PII/Cookie/Token/เหตุผลส่วนตัวใน Screenshot.

| Scope / steps | Expected result / evidence |
| --- | --- |
| Staff/Admin เปิด Jobs Tab/Company Menu/Job Detail (008) | ชื่อประกาศตาม Prompt; Route/Hash/Search/Filters เดิม. ภาพ Section/Tab/Modal Title |
| เปิด Company Detail แล้วสลับครบ4Tabsอย่างรวดเร็ว/ระหว่างโหลด; เปิด Comments แล้วกลับ Info/Jobs/Students (009) | Active Indicator ตรง Tab; ไม่มีข้อความ Threshold/Comments ค้างข้าม Tab; Stale Response ไม่ทับ View. ภาพ/Recording |
| บริษัทไม่มีนักศึกษา/ไม่มีประกาศในสิทธิ์ (009/011) | Empty Icon/Title/Description เข้าใจง่าย, ไม่มี Pager ว่าง, ไม่เพิ่ม Scope. ภาพ Empty States |
| Company Jobs หลายหน้า: Next/Previous/First/Last; เปิด More Menu แถวท้าย (011) | 5 Columns, Desktop ไม่บังคับ Scroll960px, Action38pxไม่ถูกตัด, Countซ้าย/Pagerขวา/Current Navy, PageSize/Server Query เดิม. ภาพ/Recording |
| เปิด Job ที่มี Description หลายบรรทัด/Compensation ข้อความ/Work Modes/Siblings/Reviews (010) | Cards ครบ, Plain Text/Line Break, ไม่เติมต่อวัน/เดือน, จำนวนรับไม่ใช่ที่ว่าง. ภาพ Cards/History โดยปิดข้อมูลส่วนบุคคล |
| Authorized Staff/Admin Approve/Reject และลองสิทธิ์ไม่พอ/ข้อมูลเปลี่ยนผ่าน Workflow เดิม (010) | can_review/Live Guard/Reject Reason/Genuine Actor/Audit เดิม; ข้อมูลเปลี่ยนหลัง Backend Confirm เท่านั้น. Sanitized Status/History |
| Desktop1366/Tablet768/Mobile390: Scroll Body/Tab/Nav/Menu; Keyboard Arrow/Home/End/Tab/Escape/Close/Cancel Draft (012) | Header/Footer อยู่, Table Scroll ภายในเมื่อจำเป็น, No Page Overflow, Menuอยู่ใน Focus Trap/ไม่ Inert, Return Focus/Body Lock Cleanup เดิม. ภาพแต่ละขนาด |
| ตรวจ Staff/Admin Row/Detail และทวน O02/F07/Student Tabs (013/Regression) | ไม่มีปุ่ม Delete/Staff Withdraw ที่ไม่มี Backend; ไม่ยืม Company Session; UI/สิทธิ์เดิมและงานก่อนหน้าคงอยู่. Delete Retest รอ Backend Approval แยก |

## Git Status

HEAD `f64308d64cf49eb608cfa6c0c9086594c9d144b7`, Branch main. Baseline **18 Modified + 7 Untracked / 0 Deleted** (25 Files). หลังงาน **19 Modified + 8 Untracked / 0 Deleted** (27 Files).

รอบนี้แก้6ไฟล์ที่มีอยู่ (5ไฟล์ใน Baseline + staffTeacherActions.js เดิม Clean) และเพิ่ม Report1ไฟล์; Baseline อีก20ไฟล์ไม่แตะ. ไม่มี Reset/Restore/Revert/Stash/Clean/Commit/Push; HEAD ไม่เปลี่ยน. เอกสารรายงานก่อนหน้าคงประวัติไม่เขียนทับ.

**NEXT TASK:** รอผู้ใช้ Manual Acceptance ของ008–012; 013 รออนุมัติ Backend Authorization/Retention/Audit Contract แยกก่อน Implement. ไม่เริ่ม Week3/ไม่ประกาศ Week2 Completed. Dev Source Mount/Reload เดิมแล้ว Refresh Browser; ไม่มี Migration/Runtime Restart เพิ่มที่จำเป็นในงานนี้.
