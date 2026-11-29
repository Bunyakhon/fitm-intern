# F05 + T03 + Super Admin — Manual Acceptance

อัปเดต 29 พฤศจิกายน 2026 (Asia/Bangkok). ที่มา: MASTER TASK ของผู้ใช้รอบนี้.

**Tests: NOT RUN — USER-OWNED TESTING.** ทุกกรณีด้านล่าง **NOT TESTED — PENDING USER RESULTS**. ไม่มีผลทดสอบจาก Codex.

**ข้อจำกัด Implementation ที่ต้องแยกจากผลทดสอบ:** SA-07/SA-08 และส่วน Super Admin Actor ของ SA-09 ยังไม่เปิดใช้งาน เพราะรออนุมัติ Review Actor Schema/Source Integration. การอนุมัติ/ปฏิเสธโดย Staff ใช้ Transaction/Row Lock/JobPostingReview เดิม. ห้ามนับส่วนนี้เป็น Super Admin Integration ที่เสร็จสมบูรณ์.

ก่อนตรวจ F05/T03 ของ Super Admin ให้ใช้บัญชี Development ที่ Active และได้รับ Permission ผ่าน Workflow เดิมโดยผู้มีสิทธิ์: companies.read, companies.manage และ coop-search.read ตามงานที่จะตรวจ. job-postings.review ไม่เปิด Review จนแก้ Blocker; ไม่ Auto Grant ให้บัญชีจริง. เก็บ Development-only Guard เดิม.

ตรวจเพิ่มเติมร่วมกับรายการที่ได้รับมอบหมาย: Legacy #staffJobs เปิด Tab ประกาศ, O02/F05 แก้บริษัทพร้อมกันต้องได้ Conflict โดยไม่ทับข้อมูล, Summary แยกนักศึกษาไม่ซ้ำจากจำนวนคำร้อง/รอบในผลค้นหา, Historical Snapshot ไม่รวมด้วยชื่อ, Address เก่าที่ไม่ตรง Dataset ต้องไม่ถูกล้าง, Stale Response/Workspace Switch/Logout/BFCache ไม่แสดงข้อมูล Scope เดิม และ Responsive 1280/390/320 px.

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

ห้าม Codex ระบุ PASS/FAIL เอง

---

