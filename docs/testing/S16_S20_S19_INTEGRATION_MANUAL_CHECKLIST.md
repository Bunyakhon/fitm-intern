# S16 / S20 / S19 / Integration — Final Activation Acceptance

## Current navigation amendment — UX/UI Refinement, 29 พฤศจิกายน 2026

คำสั่ง Refinement ใหม่แทนเฉพาะ Navigation: S19 อยู่ Tab **แนะนำสถานประกอบการ** ภายใน **ประเมินสถานประกอบการ** (S12 Default); S20 อยู่ Tab **สถานที่ปฏิบัติงาน** ภายใน **บันทึกการปฏิบัติงาน** (S11 Default). ไม่มี Sidebar Entry แยก S19/S20 แต่ Module/API/Eligibility/Consent/Moderation/Privacy/Schema เดิมคงไว้. Header ของ Final Activation ด้านล่างเป็นบริบทและสิทธิ์จากงานก่อน ไม่ใช่สิทธิ์รัน Tests/Migration ของรอบนี้.

**Tests: NOT RUN — USER-OWNED TESTING · PENDING USER RESULTS.** เพิ่มขั้นตอนตรวจรับทั้ง 6 งานและ Coverage Navigation/State/O01–O03/Regression ใน [Refinement Report ส่วน J](WEEK2_UX_UI_LOGIC_REFINEMENT_REPORT.md#j-manual-retest-instructions). ไม่เปลี่ยนผลประวัติและจำนวน Case IDs เดิม; ผล Syntax Check แยกจาก Automated/Manual Acceptance.

อัปเดต 29 พฤศจิกายน 2026 (Asia/Bangkok). Task นี้อนุญาต Tests/Migration ชัดเจน. Schema F05/S20/S19 Apply แล้วและ Active Models/Readiness ตรงกัน. S19 ใช้ Development Policy ที่อนุมัติ: เริ่มงานจริง/อยู่ในช่วงฝึกงาน, Required Reason 2,000 Unicode Characters, หนึ่งความคิดเห็นต่อ Placement, Consent Optional, Moderation ผูก Revision และ Threshold อย่างน้อย 5 Distinct Students. ไม่ใช่นโยบายมหาวิทยาลัยอย่างเป็นทางการ.

คง S16 24 + S20 24 + S19 29 + INT 13 + RG 15 = 105 Cases เดิม และเพิ่ม ACT 20 = **125 Manual Cases**. รวม Checklist F05/T03 78 เป็น **203 Manual Cases**. Automated/SQL Fixtures ไม่ใช่ผลรับรอง Manual Acceptance ทั้งชุด. ผล/Dependencies รายกรณีอยู่ใน [Final Activation Report](WEEK2_FINAL_ACTIVATION_REPORT_2026-11-29.md).

S16 ใช้เฉพาะบริษัทที่มี Eligible Published Jobs; all/open Scope เดียวกันตาม Policy รอบนี้. S20 และ S19 Runtime Owner Flows ยังต้องมีบัญชีและ Placement จริง (Actual requests=0 ณ Preflight/Postflight). ห้าม Seed/แก้ Status/started_at/Permissions เพื่อให้ผ่าน. ทดสอบ SQL Business Logic ด้วย TEMP Fixtures ที่ Rollback ไม่สร้างข้อมูลใน public tables.

ข้อจำกัดเดิมเรื่อง Phase 1 พัก/Schema ไม่ Apply/Policy ไม่อนุมัติ ถูกแทนที่เฉพาะ Task นี้; ประวัติยังอยู่ใน Handoff. Checklist คำร้อง 59 กรณียังคงแยก. Runtime/Browser/Account Acceptance ที่ยังไม่มีหลักฐานห้ามถือเป็น PASS.

---
# PART G — MANUAL ACCEPTANCE CHECKLIST

## 45. S16 ACCEPTANCE

- S16-01: เปิดเมนูค้นหาสถานประกอบการได้
- S16-02: มี 3 Tabs ในหน้าเดียวกัน
- S16-03: Matching เดิมยังใช้งานได้
- S16-04: Matching Algorithm ไม่เปลี่ยน
- S16-05: เปลี่ยน Tab แล้วไม่สูญเสียผล Matching โดยไม่จำเป็น
- S16-06: Company Directory แสดงหนึ่งรายการต่อ Company ID
- S16-07: ค้นหาชื่อบริษัทได้
- S16-08: กรองจังหวัดได้
- S16-09: กรองหมวดหมู่งานได้
- S16-10: กรองสถานะเปิดรับได้ตาม Visibility Policy
- S16-11: Summary Cards ตรงกับ Backend
- S16-12: Server-side Pagination ถูกต้อง
- S16-13: Search ครอบคลุมข้อมูลทุกหน้า
- S16-14: Company Detail แสดงข้อมูลถูกต้อง
- S16-15: เปิดดูประกาศของบริษัทได้
- S16-16: ไม่แสดง Pending/Rejected/Withdrawn Jobs
- S16-17: ไม่แสดงประกาศหมดอายุ
- S16-18: ไม่เปิดเผย Internal Company Records ที่ไม่ได้รับสิทธิ์
- S16-19: Job Browser เดิมยังทำงานได้
- S16-20: เชื่อมการยื่นคำร้องเดิมได้
- S16-21: Recommendation Summary แยกจาก Match Score
- S16-22: S16 ยังใช้งานได้เมื่อ S19 Schema ไม่พร้อม
- S16-23: Empty/Error/Loading State ถูกต้อง
- S16-24: Desktop/Mobile Responsive ถูกต้อง

## 46. S20 ACCEPTANCE

- S20-01: เปิด Tab สถานที่ปฏิบัติงานภายในเมนูบันทึกการปฏิบัติงานได้; ไม่มี Sidebar Entry แยก และยังแยก Workflow จากคำร้อง
- S20-02: แสดงบริษัทตามรอบฝึกงานจริง
- S20-03: นักศึกษาที่ไม่เข้าเงื่อนไขไม่สามารถบันทึกได้
- S20-04: บันทึก HTTPS Google Maps Link ได้
- S20-05: รองรับ Google Maps Short Link ที่อนุญาต
- S20-06: รองรับที่อยู่เพิ่มเติมแบบ Optional
- S20-07: ปฏิเสธ HTTP/JavaScript/Data URLs
- S20-08: ปฏิเสธ Fake Google Hostname
- S20-09: ปฏิเสธ URL ที่มี Userinfo หรือ Port ไม่อนุญาต
- S20-10: เปิด Google Maps ใน Tab ใหม่ได้อย่างปลอดภัย
- S20-11: Refresh แล้วข้อมูลยังอยู่
- S20-12: แก้ไขข้อมูลได้
- S20-13: ยกเลิกการแก้ไขแล้วคืนค่าเดิม
- S20-14: ไม่สร้างข้อมูลซ้ำจาก Double Submit
- S20-15: นักศึกษาแก้ข้อมูลของคนอื่นไม่ได้
- S20-16: ไม่แก้ข้อมูลคำร้องย้อนหลัง
- S20-17: ไม่แก้ข้อมูล Company Master
- S20-18: รอบฝึกงานใหม่ไม่เขียนทับสถานที่รอบเดิม
- S20-19: อาจารย์ที่รับผิดชอบเปิดดูได้
- S20-20: อาจารย์นอก Scope เปิดดูไม่ได้
- S20-21: Super Admin เปิดดูได้ตาม Permission
- S20-22: Schema Not Ready ไม่ทำให้ระบบเดิม Crash
- S20-23: ไม่ต้องใช้ Google Maps API Key
- S20-24: Desktop/Mobile Responsive ถูกต้อง

## 47. S19 ACCEPTANCE

- S19-01: เปิด Tab แนะนำสถานประกอบการภายในเมนูประเมินสถานประกอบการได้; ไม่มี Sidebar Entry แยก
- S19-02: แยกจากระบบประเมิน S12
- S19-03: แสดงตัวเลือกทั้ง 3 รูปแบบ
- S19-04: เลือกแนะนำได้
- S19-05: เลือกไม่แนะนำได้
- S19-06: เลือกไม่แน่ใจได้
- S19-07: กรอกเหตุผลได้
- S19-08: ตรวจ Required Reason ตามนโยบายที่อนุมัติ
- S19-09: ตรวจความยาวเหตุผล
- S19-10: ไม่รับ Whitespace-only Reason
- S19-11: ไม่รับ Recommendation Value นอก Allowlist
- S19-12: นักศึกษาที่ไม่เข้า Eligibility ไม่สามารถ Vote ได้
- S19-13: Vote ได้เฉพาะบริษัทที่สัมพันธ์กับ Placement จริง
- S19-14: ไม่สามารถปลอม Company ID
- S19-15: ไม่เกิด Duplicate Recommendation
- S19-16: โหลดความคิดเห็นเดิมกลับมาได้
- S19-17: แก้ไขความคิดเห็นตนเองได้ตามนโยบาย
- S19-18: Update แล้วจำนวนความคิดเห็นไม่เพิ่มซ้ำ
- S19-19: แก้ไขความคิดเห็นผู้อื่นไม่ได้
- S19-20: Aggregate Count ถูกต้อง
- S19-21: เปอร์เซ็นต์ทั้งสามตัวเลือกถูกต้อง
- S19-22: ไม่มีความคิดเห็นแล้วไม่เกิด Division by Zero
- S19-23: ไม่เปิดเผยชื่อและรหัสนักศึกษาใน Student Directory
- S19-24: เหตุผลแสดงเป็น Plain Text
- S19-25: ไม่เกิด Stored XSS
- S19-26: Publication Policy ทำงานตามที่อนุมัติ
- S19-27: S12 Evaluation ไม่เปลี่ยนแปลง
- S19-28: Schema Not Ready ไม่ทำให้ระบบเดิม Crash
- S19-29: Desktop/Mobile Responsive ถูกต้อง

## 48. INTEGRATION ACCEPTANCE

- INT-01: Matching Job เปิด Company Detail ได้
- INT-02: Company Directory เปิด Job Browser ตามบริษัทได้
- INT-03: S19 Summary แสดงใน S16 ตาม Visibility Policy
- INT-04: Matching Score ไม่รวม Recommendation Score
- INT-05: S20 แสดงใน T03 ตาม Teacher Scope
- INT-06: S20 แสดงใน Supervision Detail ตามสิทธิ์
- INT-07: Super Admin เปิด Work Location ได้ตาม Permission
- INT-08: Staff เปิด Work Location ได้ตาม Scope ที่อนุมัติ
- INT-09: Super Admin ไม่สามารถ Vote แทนนักศึกษา
- INT-10: Super Admin ไม่สามารถปลอม Student Actor
- INT-11: Student Logout ล้าง Sensitive UI State
- INT-12: Workspace Switch ไม่ทำให้ข้อมูลรั่ว
- INT-13: F05 Super Admin Review ใช้ Genuine Actor/Live Permission/Schema Readiness ตาม Final Activation

## 49. REGRESSION ACCEPTANCE

- RG-01: O01 Public Recruitment ทำงานเหมือนเดิม
- RG-02: O02 Company Management ทำงานเหมือนเดิม
- RG-03: O03 Email Verification ทำงานเหมือนเดิม
- RG-04: Magic Link Email Template คงเดิม
- RG-05: Company Ownership คงเดิม
- RG-06: F05 Company Directory คงเดิม
- RG-07: F05 Staff Job Review คงเดิม
- RG-08: T03 Teacher Search คงเดิม
- RG-09: F07 Teacher Management คงเดิม
- RG-10: S12 Company Evaluation คงเดิม
- RG-11: Student Coop Request Workflow คงเดิม
- RG-12: Supervision Workflow คงเดิม
- RG-13: Existing Login/OAuth/RBAC คงเดิม
- RG-14: Existing Super Admin Permissions คงเดิมนอกขอบเขต
- RG-15: F05/S20/S19 Migration แยก Transaction และไม่เปลี่ยนข้อมูลเดิมตาม Final Activation ที่อนุมัติ

Checklist ทั้งหมด:

NOT TESTED — PENDING USER RESULTS

อ้างผลตรวจจริงและประเภทหลักฐานใน Final Activation Report ไม่สร้างผลของกรณีที่ยังไม่รัน

หากกรณีใดติด Schema หรือ Policy ให้ระบุว่า Acceptance ยังไม่สามารถเริ่มได้ พร้อม Dependency โดยไม่สร้างผล Runtime Test ขึ้นเอง

รักษา Checklist 78 กรณีเดิมของ F05/T03 แยกจาก Checklist ชุดใหม่นี้

## Final Activation Cases (20)

กรณี SQL/TEMP ระบุขอบเขตชัดเจน ไม่ใช้แทน Runtime Acceptance ด้วยบัญชีจริง. อ้างผลรายกรณีใน Final Activation Report.

- ACT-01: Browser ตรวจ Consent Checkbox เริ่มต้นไม่เลือก และไม่บังคับยินยอม
- ACT-02: Owner API ด้วยบัญชีจริงบันทึก Private Recommendation และ Refresh กลับมาได้
- ACT-03: SQL/TEMP ยินยอมแล้วเข้า Pending Review ไม่เผยแพร่อัตโนมัติ
- ACT-04: SQL/TEMP Staff Approve/Reject ผูก Revision และไม่เปลี่ยนความคิดเห็น/เหตุผล
- ACT-05: SQL/TEMP Genuine Admin Moderation บันทึก Admin FK/Audit ใน Transaction เดียวกัน
- ACT-06: SQL/TEMP ถอน Consent หลังหมด Edit Window แล้วกลับ Private/หยุดเผยแพร่
- ACT-07: SQL/TEMP แก้ Reason/Choice แล้ว Approval เดิมใช้ไม่ได้และ Stale Version ถูกปฏิเสธ
- ACT-08: Concurrent Edit/Moderation หลาย Connection ไม่เผยแพร่ Revision ที่ยังไม่ตรวจ
- ACT-09: SQL/TEMP แก้ความคิดเห็นใช้แถวเดิมและไม่เพิ่มจำนวน Vote ซ้ำ
- ACT-10: SQL/TEMP อย่างน้อย 5 Distinct Students จึงคืน Aggregate/Published Reasons จริง
- ACT-11: SQL/TEMP หลายความคิดเห็นจากเพียง 4 คนยังไม่ถึง Threshold และไม่ส่ง Hidden Counts
- ACT-12: SQL/TEMP Choice Filter ที่เหลือน้อยกว่า 5 คนไม่ส่ง Counts/Reasons
- ACT-13: SQL/TEMP Request เปลี่ยน Company ID ไม่ Relink Snapshot และหยุด Publication
- ACT-14: Browser แสดง Reason เป็น Plain Text ไม่มี Stored XSS
- ACT-15: SQL/TEMP Request Delete/Student Cascade ถูก RESTRICT โดยไม่ทำลายประวัติ และ Audit History แก้/ลบไม่ได้
- ACT-16: Runtime T03/Supervision/F05/Admin อ่าน Work Location ตาม Scope และไม่มี Student Write Parity
- ACT-17: Actual Schema Readiness/Model Columns-Defaults ตรง และจำลอง Drift แล้วปิด Feature
- ACT-18: SQL/TEMP F05 Staff/Admin ใช้ Exactly One Actor และ Audit Failure Rollback Job/Review
- ACT-19: Isolated Live Permission Policy ปฏิเสธ Missing Permission/Inactive Admin/Teacher Moderation
- ACT-20: Browser 1280/390/320 px, Logout/Cross-tab/BFCache/Unsaved Draft และ Workspace Cleanup

---

