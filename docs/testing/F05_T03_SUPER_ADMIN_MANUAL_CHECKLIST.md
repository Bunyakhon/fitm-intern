# F05 + T03 + Super Admin — Final Activation Acceptance

## W2-F05-UI-007 — Manual Acceptance

29 พฤศจิกายน 2026 (Asia/Bangkok) · Requirements F05/C03/S19 · **Implemented / Manual Acceptance Pending**.

**Tests: NOT RUN — USER-OWNED TESTING · PENDING USER RESULTS.** Source/Diff/Syntax เท่านั้นสำหรับงานนี้; ไม่ใช้สิทธิ์ Testing/Migration หรือผลเก่าด้านล่างแทนผลใหม่. เพิ่ม F05-UI 27 Cases แยกจาก 78 Cases เดิมและ ACT/Student Checklists; ไม่เปลี่ยนผลประวัติ. [Preconditions/Steps/Evidence/Report](WEEK2_F05_UI_DATATABLE_REFINEMENT_REPORT.md#i-manual-retest).

ใช้ Staff Account และ Genuine Super Admin ที่มีสิทธิ์เดิม พร้อม Company/Jobs/Consented Recommendations ตาม Workflow จริง. ไม่ Seed/Fake Actor/เพิ่มสิทธิ์/แก้ข้อมูลเพื่อให้ผ่าน; หลักฐานต้องปิด PII/Email จริง/Cookie/Token/Private Reason ตามความเหมาะสม.

| ID | Expected Result | Status |
| --- | --- | --- |
| F05-UI-01 | Summary Cards แสดงยอด Global จาก Backend ไม่ใช่จำนวนแถวในหน้า | NOT RUN |
| F05-UI-02 | Active Tab มี Navy Text/Bottom Indicator; Default/Refresh/Back/Forward/#staffJobs ถูกต้อง | NOT RUN |
| F05-UI-03 | Company Column 28% และ Row Number 5% ไม่บีบชื่อผิดปกติ | NOT RUN |
| F05-UI-04 | CYBER PAY TECHNOLOGY/ชื่อภาษาอังกฤษยาวตัดตามคำในความกว้างที่เหมาะสม | NOT RUN |
| F05-UI-05 | อีเมล/โทรศัพท์แยกบรรทัดและอ่านข้อมูลเต็มได้ | NOT RUN |
| F05-UI-06 | ปุ่มจัดการขนาด 38px มีชื่อที่เข้าถึงได้/Focus State | NOT RUN |
| F05-UI-07 | Floating Menu ไม่ถูกตัดในแถวแรก/สุดท้าย; Outside/Escape/Focus/Scroll/Resize ตามเดิม | NOT RUN |
| F05-UI-08 | Search Parameters/ผลค้นหาตาม Contract เดิม | NOT RUN |
| F05-UI-09 | Province/Verified/Job Category/Status และ Moderation q/status ทำงานตามเดิม | NOT RUN |
| F05-UI-10 | Server Pagination 5/5/12; ลำดับข้ามหน้า/First/Last/Zero/Clamp/Refresh ถูกต้อง | NOT RUN |
| F05-UI-11 | Create/Edit/Detail/Student Roster Modals คง Validation/Draft/Focus/Scroll/Cancel | NOT RUN |
| F05-UI-12 | Job Table อ่าน Title/Company/Category/Quota/Submitted Date และเปิด Compensation/Expiry/History ได้ | NOT RUN |
| F05-UI-13 | Job Status Badges ทั้ง 6 ค่าตรง Backend | NOT RUN |
| F05-UI-14 | Approve/Reject ยังคง Live Guard/Confirmation/Reason/Transaction และ W2-LOGIC-006 | NOT RUN |
| F05-UI-15 | Recommendation Table อ่าน Choice/Plain Text Preview/Updated Date/Status/Detail ได้ | NOT RUN |
| F05-UI-16 | ไม่เผย Private Opinion; Consent/Revision/Moderation/5 Distinct Students เดิม | NOT RUN |
| F05-UI-17 | Empty Directory/Search/Job/Pending Moderation/Other Filter มีข้อความตาม Context และ Action ที่อนุญาต | NOT RUN |
| F05-UI-18 | Loading ก่อนผล; Network Error/Retry/Summary Error/Auth แยกจาก Empty | NOT RUN |
| F05-UI-19 | Desktop 1920/1440/1366 ใช้พื้นที่ Content และ Summary 4 Columns เหมาะสม | NOT RUN |
| F05-UI-20 | Tablet 1024/768 Summary 2 Columns/Toolbar Wrap/Internal Table Scroll ถูกต้อง | NOT RUN |
| F05-UI-21 | Mobile 390 ไม่มี Page-level Horizontal Overflow; Modal อยู่ในจอ | NOT RUN |
| F05-UI-22 | ชื่อบริษัทภาษาไทย/อังกฤษและอีเมลยาวไม่ทำ Layout แตก/ข้อมูลสูญหาย | NOT RUN |
| F05-UI-23 | Tab/Arrow/Home/End/Enter/Space/Menu/Modal Keyboard และ Visible Focus ใช้ได้ | NOT RUN |
| F05-UI-24 | Super Admin Staff Workspace ใช้ Shared F05 UI เดียวกับ Staff | NOT RUN |
| F05-UI-25 | Permissions/Genuine Actor/Admin Audit/No Auto Grant คงเดิม | NOT RUN |
| F05-UI-26 | F07/O02/T03/S16/Student/Staff/Admin ส่วนอื่นไม่รับ CSS Regression; F05 Scope ถูกล้างเมื่อ Dispose | NOT RUN |
| F05-UI-27 | งาน Week 2 Refinement ทั้ง 6 รายการรอบก่อนยังคงอยู่ | NOT RUN |

---

Current amendment — 29 พฤศจิกายน 2026 (Asia/Bangkok): หลัง UX/UI & Logic Refinement ให้ Retest F05/Staff/Super Admin Approve และ Reject **ประกาศใหม่ที่เพิ่มผ่าน Authorized Company Management Session**: Job ต้อง pending_review, Submission verified โดยอ้าง Company.email_verified_at จริง, ไม่มี Recruitment Email/Token ใหม่ และยังผ่าน Shared Review Guards/Live Permission/Audit เดิม. Public/ประกาศเก่าที่ยัง pending_email_verification ต้องไม่ข้าม Guard. T03/Teacher Scope/Super Admin Parity เดิมต้องคงอยู่. [ขั้นตอนและหลักฐาน](WEEK2_UX_UI_LOGIC_REFINEMENT_REPORT.md#j-manual-retest-instructions). **Tests: NOT RUN — USER-OWNED TESTING; PENDING USER RESULTS.** สิทธิ์ Tests/Migration ในประวัติด้านล่างไม่ใช่สิทธิ์รอบ Refinement.

อัปเดต 29 พฤศจิกายน 2026 (Asia/Bangkok). MASTER TASK WEEK 2 FINAL ACTIVATION อนุญาต Testing/Migration รอบนี้ชัดเจน แทนข้อจำกัดเดิมเฉพาะงานนี้. **ห้ามถือ 78 Manual Cases เป็น PASS จาก Source/Fixtures.** ผลรายกรณีและ Dependencies อยู่ใน [Final Activation Report](WEEK2_FINAL_ACTIVATION_REPORT_2026-11-29.md).

F05 Review Actor Schema ติดตั้งจริงแล้ว พร้อม Shared Staff/Admin Review, Genuine Actor/Audit และ Source UI. SA-07/08/09 ไม่ติดข้อจำกัด Schema เดิมแล้ว แต่ยังต้องใช้บัญชีที่ได้รับสิทธิ์และ Eligible Job สำหรับ Runtime Acceptance. ไม่ Auto Grant, ไม่ปลอม Actor, ไม่เปลี่ยน Production Guard.

Permissions: companies.read สำหรับ F05 Read, companies.manage สำหรับ Company Create/Edit และ S19 Moderation, job-postings.review สำหรับ Admin Job Review, coop-search.read สำหรับ T03. Staff ใช้ Active Account/Scope เดิม. บัญชี/ข้อมูลจริงและ Browser Acceptance ที่ยังไม่มีหลักฐานให้คง NOT RUN หรือ BLOCKED ตาม Report.

78 Cases เดิมคงไว้; เพิ่ม 20 Activation Cases ใน Checklist S16/S20/S19 ชุดแยก รวม Manual Cases 203. รายการด้านล่างไม่ใช่ผลของ Automated Tests. ประวัติการพัก Phase 1 และห้ามทดสอบเดิมอยู่ใน Previous Handoff และถูกแทนที่เฉพาะ Task นี้.

---
# PART F — MANUAL ACCEPTANCE CHECKLIST

## 35. F05 ACCEPTANCE

ผู้ใช้เป็นผู้ทดสอบจริง

- F05-01: เปิดเมนูจัดการสถานประกอบการได้
- F05-02: Summary Cards ตรงกับข้อมูลจริง
- F05-03: ค้นหาชื่อบริษัทได้
- F05-04: ค้นหาอีเมลและเบอร์โทรศัพท์ได้
- F05-05: กรองจังหวัดได้
- F05-06: กรองสถานะยืนยันอีเมลได้
- F05-07: Pagination ไม่เกิน 5 รายการต่อหน้า
- F05-08: Search/Filter ครอบคลุมข้อมูลทุกหน้า
- F05-09: เพิ่มสถานประกอบการได้
- F05-10: บริษัทที่สร้างใหม่ไม่ถูก Fake Verify
- F05-11: Email เดียวกันหลายบริษัทไม่ถูก Auto Merge
- F05-12: Address Combobox ทำงานถูกต้อง
- F05-13: แก้ไขข้อมูลบริษัทได้
- F05-14: Email เดิมไม่ถูกแก้ไข
- F05-15: เปิด Company Detail ได้
- F05-16: ดูประกาศของแต่ละบริษัทได้
- F05-17: ดูนักศึกษาที่เกี่ยวข้องตาม Scope ได้
- F05-18: Job Search/Filter/Pagination ถูกต้อง
- F05-19: อนุมัติประกาศที่ผ่านเงื่อนไขได้
- F05-20: ปฏิเสธประกาศพร้อมเหตุผลได้
- F05-21: ประกาศที่ยังไม่ยืนยันอีเมลไม่สามารถอนุมัติได้
- F05-22: ประกาศที่หมดอายุไม่สามารถอนุมัติได้
- F05-23: ไม่สามารถ Review ซ้ำหรือ Concurrent Review ซ้ำได้
- F05-24: Review History ถูกต้อง
- F05-25: Historical Snapshots ไม่ถูกแก้ไข
- F05-26: ไม่มี Hard Delete ที่ทำลายข้อมูล
- F05-27: Modal และ Floating Action Menu ใช้งานได้
- F05-28: Desktop/Mobile Responsive ถูกต้อง

## 36. T03 ACCEPTANCE

- T03-01: เปิดหน้าค้นหาข้อมูลสหกิจศึกษาได้
- T03-02: Summary Cards ถูกต้องตาม Scope
- T03-03: ค้นหาชื่อนักศึกษาได้
- T03-04: ค้นหาชื่อ-นามสกุลได้
- T03-05: ค้นหารหัสนักศึกษาได้
- T03-06: ค้นหาชื่อสถานประกอบการได้
- T03-07: ค้นหาตำแหน่งงานตาม Scope ได้
- T03-08: กรองปีการศึกษาได้
- T03-09: กรองภาคเรียนได้
- T03-10: กรองสาขา IT/INE ได้
- T03-11: Pagination 10/25/50 ถูกต้อง
- T03-12: Count ไม่ซ้ำเมื่อนักศึกษามีหลายคำร้อง
- T03-13: Academic Period ตรงกับคำร้องที่เกี่ยวข้อง
- T03-14: เปิด Student Detail ได้
- T03-15: เปิด Company Detail ได้
- T03-16: Company Student List แสดงเฉพาะนักศึกษาที่ได้รับสิทธิ์
- T03-17: ไม่สามารถเรียก Detail ของนักศึกษานอก Scope
- T03-18: ไม่เปิดเผย Sensitive Student Data
- T03-19: Empty State และ Error State ถูกต้อง
- T03-20: Desktop/Mobile Responsive ถูกต้อง

## 37. SUPER ADMIN ACCEPTANCE

- SA-01: เปิด Department Staff Workspace ได้
- SA-02: เปิด F05 ได้
- SA-03: ค้นหาสถานประกอบการได้
- SA-04: เพิ่มสถานประกอบการได้
- SA-05: แก้ไขสถานประกอบการได้
- SA-06: ดูประกาศงานได้
- SA-07: อนุมัติประกาศได้ด้วย Super Admin Actor จริง
- SA-08: ปฏิเสธประกาศได้ด้วย Super Admin Actor จริง
- SA-09: Review History แสดง Actor จริง
- SA-10: Admin Audit Log ถูกต้อง
- SA-11: เปิด Teacher Workspace ได้
- SA-12: เปิด T03 ได้
- SA-13: ค้นหานักศึกษาสหกิจศึกษาตาม Authorized System Scope ได้
- SA-14: ค้นหาสถานประกอบการได้
- SA-15: Search/Filters/Pagination ถูกต้อง
- SA-16: บัญชีที่ไม่มี Permission ไม่สามารถเรียก Write API ได้
- SA-17: Revoked/Inactive Admin ไม่สามารถดำเนินงานได้
- SA-18: ไม่เกิด Identity Impersonation
- SA-19: ไม่เกิดข้อมูลรั่วระหว่าง Workspace
- SA-20: Existing Admin Modules ไม่เกิด Regression

## 38. REGRESSION ACCEPTANCE

- RG-01: O01 Public Recruitment ยังคงทำงาน
- RG-02: O03 Email Verification ยังคงทำงาน
- RG-03: O02 Company Management ยังคงทำงาน
- RG-04: Magic Link Email Template ใหม่ยังคงแสดงถูกต้อง
- RG-05: Company Magic Link Ownership คงเดิม
- RG-06: Company Management Pagination 5 รายการคงเดิม
- RG-07: F07 Teacher Management คงเดิม
- RG-08: Existing Teacher Search Pages คงเดิม
- RG-09: Existing Staff Document Workflows คงเดิม
- RG-10: Existing Super Admin Authorization คงเดิมนอกขอบเขต Task

Acceptance Status ทั้งหมด:

NOT TESTED — PENDING USER RESULTS

ผลตรวจจริงต้องแยกประเภทหลักฐานและบันทึกใน Final Activation Report; ห้ามสร้างผลจากสิ่งที่ยังไม่รัน

---

