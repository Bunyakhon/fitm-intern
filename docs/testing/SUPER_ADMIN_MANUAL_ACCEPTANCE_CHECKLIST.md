# Super Admin — Manual Acceptance Checklist

วันที่เตรียม/ขยาย Full Access และ Business Gap Completion: **22 พฤศจิกายน 2026 (Asia/Bangkok)**. Target: `/src/super_admin/super_admin.html`. รวม **107 กรณี**; SA54–SA65 ตามD02, SA66–SA71 D01/Readercompatibility, SA72–SA75 Migration/Snapshot, SA76–SA80 Preflight/Preservation, SA81–SA85 ApprovedPoliciesIntegration, SA86–SA95 User Management Directory, SA96–SA107 Tabbed Accounts / Student CRUD. **D01/D02/Append-onlyHistory/OfficialDelegation/D08Planning APPROVED** แต่ไม่มีexecution/testing/activationauthorization. ทุกกรณีรอผู้ใช้และการอนุญาตเฉพาะงาน ไม่ใช่คำสั่งให้Codexรันหรือเปิดสิทธิ์รอบนี้.

**Status: PENDING USER RESULTS. Tests: NOT RUN — USER-OWNED TESTING.** ไม่มีผลทดสอบจาก Codex ในเอกสารนี้ ช่องผลจริงสำหรับผู้ใช้กรอกเอง ไม่ใช้ผล Cleanup หรือผลทดสอบเก่าเป็นผลรับรอง UI/API รอบนี้

ใช้บริการ Development และบัญชีที่มีสิทธิ์อยู่แล้ว Login ผ่าน `/login.html` ตาม workflow เดิม; Teacher-linked Admin เข้า Teacher Dashboard แล้วเลือกเข้าสู่ระบบผู้ดูแล ห้ามเพิ่มสิทธิ์ สร้างบัญชี รีเซ็ตฐานข้อมูล หรือรัน Cleanup เพื่อเตรียมรายการนี้ ไม่บันทึกรหัสผ่าน JWT หรือข้อมูลบัญชีส่วนบุคคลลงผลตรวจ

| ID | ผู้ใช้ตรวจ | พฤติกรรมที่คาดหวัง | ผลจริง / หมายเหตุ |
| --- | --- | --- | --- |
| SA01 | Desktop 1440 และ 1280 px | Sidebar 248px, เนื้อหาใช้พื้นที่ที่เหลือ; การ์ด 4 คอลัมน์ที่ความกว้างตั้งแต่ 1200px; ไม่มี page overflow | |
| SA02 | Tablet 1024 และ 768 px | ที่ 1024 Sidebar คงอยู่และการ์ด 2 คอลัมน์; ที่ 768 ใช้ Drawer และการ์ด 2 คอลัมน์ | |
| SA03 | Mobile 390 และ 320 px | การ์ด 1 คอลัมน์, Branding สองบรรทัด, ฟอร์มและปุ่มแตะได้; ตารางเลื่อนเฉพาะกรอบ ไม่มี page overflow | |
| SA04 | Keyboard เปิด/ปิด Drawer | ปุ่มเมนูมี expanded state; Tab อยู่ใน Drawer, Shift+Tab วนกลับ, Escape/คลิกฉากหลังปิดแล้วคืน Focus; เนื้อหาด้านหลังไม่รับ Focus | |
| SA05 | Drawer เลือกเมนูและเปลี่ยนขนาดจอ | เลือกแล้ว Drawer ปิด, Focus เข้าเนื้อหา, Active/Breadcrumb/Title ตรงหน้า; ขยายกลับ Desktop ไม่เหลือ backdrop หรือ inert ที่ผิด | |
| SA06 | Branding และ Navigation 7 เมนู | โลโก้เดิมและชื่อกลับ `/index.html`; Title เป็น `ชื่อหน้า | CWIE-IT CoopConnect`; Back/Forward และ Refresh fragment เปิดหน้าที่ถูกต้อง | |
| SA07 | เปิดด้วยบัญชีมีสิทธิ์บางส่วนที่มีอยู่แล้ว | ซ่อนเมนู/ทางลัดที่ไม่มีสิทธิ์; เข้า fragment ที่ห้ามแล้วแสดงไม่มีสิทธิ์ ไม่โหลดข้อมูลนั้น; กรณีไม่มี overview เริ่มที่บัญชีของฉัน | |
| SA08 | บัญชีไม่มี Admin grant / Guest / หมดอายุ | Backend ปฏิเสธตาม live RBAC เดิม; ไม่เปิดข้อมูลจาก cache/Frontend flags; กลับ Login หรือพื้นที่อาจารย์ตาม guard เดิม | |
| SA09 | Dashboard ข้อมูลจริง | `/api/admin/overview` ส่งยอดจากฐานจริง; 0 แสดงเป็น 0, โหลดผิดพลาดไม่แปลงเป็น 0; ไม่ใช้ Baseline ในเอกสารเป็นจำนวนปัจจุบัน | |
| SA10 | ความหมายยอดบัญชี | Teachers รวม Head; สิทธิ์ Admin บนอาจารย์ไม่เพิ่ม total; Distribution ใช้นักศึกษา/อาจารย์/เจ้าหน้าที่/standalone Admin; Active+Inactive=total ของ snapshot นั้น | |
| SA11 | คำร้องและบริษัท | จำนวนบริษัท/คำร้องเป็น aggregate เท่านั้น; pending รวม submitted, staff_review, advisor_review, department_head_review; ระบุว่าไม่ใช่คิวอนุมัติส่วนตัว | |
| SA12 | Pending และ Recent ว่าง | ไม่มีคำร้องรอ/ไม่มี Audit แสดง Empty State ตามจริง ไม่มีกราฟหรือตัวเลขตัวอย่างและไม่มีรายการจำลอง | |
| SA13 | สรุปโหลดได้ แต่ Audit โหลดไม่ได้ | ยังเห็นยอดสรุป; Recent แสดงข้อผิดพลาด/ไม่มีสิทธิ์ตามจริง; Retry โหลดใหม่ได้; 401 ยังจบ Session ตามเดิม | |
| SA14 | Network failure / Slow network / Retry | แต่ละหน้ามี Loading, Error และ Retry; ไม่ค้าง skeleton; ผล request เก่าไม่ทับหน้า/ตัวกรองที่เลือกใหม่; ไม่แสดงบันทึกสำเร็จเมื่อไม่ได้บันทึก | |
| SA15 | ค้นหา/บทบาท/สถานะบัญชี | ใช้ API บัญชีเดิมพร้อมตัวกรอง; ล้างตัวกรองกลับหน้า 1; Empty State และปุ่มแบ่งหน้าตรง total/limit | |
| SA16 | รายละเอียดบัญชี | แสดงข้อมูลพื้นฐานตามสิทธิ์; ไม่มี credential fields; Student แก้ได้เฉพาะชื่อไทยพร้อมเพิ่ม Profile Revision ส่วน Profile อื่นใช้ owner workflow; การกดดูเร็วหลายบัญชีไม่สลับรายละเอียดผิด | |
| SA17 | บทบาทและสิทธิ์ | รายชื่อบทบาทจาก `/permissions`; Matrix บัญชีปัจจุบันอ่านอย่างเดียวเพื่อกัน self-demotion; ส่วนจัดการบัญชีค้นหาและให้/ถอดบทบาท/แก้สิทธิ์จริงผ่าน Backend ได้; ไม่เพิ่ม Dynamic RBAC ใหม่ | |
| SA18 | จัดการข้อมูลระบบ | ลิงก์นักศึกษา/อาจารย์/เจ้าหน้าที่ใช้หน้าบัญชีเดิมพร้อม role filter; บริษัท/คำร้องเป็นยอดสรุป; Teacher workspace เปิดเฉพาะ Teacher identity | |
| SA19 | ขอบเขตสหกิจที่รอรองรับ | อ่านเอกสาร/หนังสือ/ผลนิเทศได้ใน Admin Workspace เมื่อมีสิทธิ์รวม; การอนุมัติ/ออกหนังสือ/บันทึกผลด้วย Admin และสอบจบ100% แสดงข้อจำกัด Schema/โมดูลตามจริง ไม่สวม Staff หรือ Teacher | |
| SA20 | CO-09 มี/ไม่มี capability | ไม่มี `topic-exams.manage` ไม่เรียก manage API; มีสิทธิ์แล้วเปิดเมนูข้อมูลจึงโหลด widget เดิม; ตรวจเอกสาร/ตารางยังผ่าน server guard; แสดง schema/network error ตามจริง | |
| SA21 | ร่าง CO-09 | เลือกรายการและแก้ฟอร์มค้างไว้ → เปลี่ยนเมนู/กลับมา/โหลดข้อมูลผู้ดูแลอีกครั้ง; ไม่ remount หรือทับร่าง; BFCache กลับมาใน Session เดิมต้องตรวจสิทธิ์ใหม่ก่อนแสดงร่าง; Logout/cross-tab/เพิกถอนสิทธิ์เคลียร์ข้อมูลตามเดิม | |
| SA22 | Settings | เห็นเฉพาะ `admin.page_size` ตาม API จริง; ค่าอยู่นอก 10–100 ถูกปฏิเสธ; ไม่มี Secrets หรือ `.env` editor | |
| SA23 | Audit filters และ Pagination | กรอง action/target type และล้างแล้วกลับหน้า 1; รูปแบบ row คงครบ เวลา/Action/Actor ID/Target ID/ชื่อฟิลด์ที่เปลี่ยน/ผลบันทึก; เวลา Asia/Bangkok | |
| SA24 | Audit privacy และผล | ไม่มี Raw JSON หรือ before/after PII บนหน้า; ผล “บันทึกแล้ว” หมายถึง committed Central Audit เท่านั้น ไม่สร้างประวัติ failure; ไม่มีแก้/ลบ Audit | |
| SA25 | My Account | ชื่อ/อีเมล/บทบาท/สถานะจาก `/me`; Teacher-linked แสดง Teacher + Super Admin; ใช้เปลี่ยนรหัสผ่านเดิม ไม่มี OAuth password flow ใหม่ | |
| SA26 | Confirmation เดิม (ยกเลิกก่อนบันทึกได้) | คำสั่งแก้บัญชี/สถานะ/สิทธิ์/Settings ยังมี current password + Shared Confirmation; ยกเลิกไม่ส่ง write; Backend ยังตรวจ If-Match/live permissions/last-admin guard | |
| SA27 | Regression ของ Session | Remember Me/JWT expiry/logout/cross-tab/BFCache และการกลับ Teacher ทำงานตามเดิม; revoked session ไม่แสดงข้อมูลหรือส่งคำสั่งต่อ | |
| SA28 | เพิ่มนักศึกษา | ใช้กฎชื่อไทยและ Student Email/ID derivation เดิม; Provisioning Password อย่างน้อย14ตัวและไม่เกิน72 UTF-8 bytes; ไม่มี ID/Role จาก Client ถูกเชื่อถือ; ไม่เปลี่ยน Admin Session ไปเป็น Student | |
| SA29 | เพิ่มอาจารย์ | อีเมลบุคลากร/ชื่อไทย/ภาควิชาตาม Backend; ใช้ Initial Credential และ Forced Password Change เดิม ไม่มี Credential ใน response/Audit/UI; ไม่สร้าง Head/Admin ให้อัตโนมัติ | |
| SA30 | เพิ่มเจ้าหน้าที่ | ชื่อ/อีเมล/ภาควิชา/รหัสผ่านผ่าน Model และ Validation; ใช้ Login เดิม; ไม่มี Google linking หรือ Token ของบัญชีใหม่ใน Admin response | |
| SA31 | Validation และสิทธิ์เพิ่มบัญชี | ชื่อ/อีเมล/ประเภท/รหัสไม่ถูกต้องถูกปฏิเสธ; อีเมลซ้ำข้าม Actor ไม่สร้างเพิ่ม; ต้องมี accounts.read + accounts.write + permissions.write, current password และ confirmed | |
| SA32 | แก้ชื่อไทยนักศึกษา | ต้องมี If-Match; เพิ่ม profile_data_revision ภายใต้ Student row lock; owner draft เก่าได้รับ Conflict; ไม่เปลี่ยนรหัสนักศึกษา/Email/Snapshot/ข้อมูล Profile อื่น | |
| SA33 | ให้ / ถอด Head | ใช้ Teacher flag จริงและภาควิชา; ไม่แทนที่ Head เดิมอัตโนมัติ; ปฏิเสธ Initial Credential / Active Admin grant / ถอด Head ที่มีคำร้องรอ; เพิกถอน Teacher Session | |
| SA34 | ให้ / ถอด Admin membership | ใช้ Teacher เดิมที่ Active ไม่เป็น Head; การให้สิทธิ์ต้องยืนยันรหัสเจ้าของ Teacher ที่แข็งแรง; ไม่สร้าง credentials ซ้ำ; Membership ใหม่มี permissions=[] แล้วกำหนดแยก; ไม่รับ token เก่า | |
| SA35 | จัดการ Permissions จริง | ค้นหาบัญชีในหน้าสิทธิ์ แสดง Assigned Permissions ใน Editor; เปลี่ยนเฉพาะ allowlist, ต้อง If-Match/current password/Shared Confirmation; มี Audit และ Session เดิมถูกปฏิเสธ | |
| SA36 | Self / Last Admin protection | UI ซ่อนคำสั่งระงับ/ลบ/ลดสิทธิ์บัญชีตนเอง; Backend ปฏิเสธคำสั่งตรง; ถ้าการเปลี่ยนเป้าหมายทำให้ไม่เหลือผู้ดูแล Governance ต้อง Rollback | |
| SA37 | ที่ปรึกษาและตัวกรอง | Project Advisor filter อิง students.coop_advisor_teacher_id จริง ไม่ใช่ JWT role ใหม่; กำหนดที่ปรึกษาชั้นเรียนได้เฉพาะเมื่อไม่มีคำร้องที่ใช้งานและเพิ่ม Profile Revision; Project Advisor ยังต้อง Student request + Teacher acceptance | |
| SA38 | Preflight ก่อนลบ | แสดงชื่อ/EmailหรือID/Role/ผลกระทบ; ต้องมีสิทธิ์ read+write+status+permissions.write; GET ไม่เปลี่ยนข้อมูล; มี FK/Profile/คำร้อง/ประวัติ/ไฟล์ที่ต้องเก็บต้องแสดงเหตุผลและไม่เปิดปุ่มลบถาวร | |
| SA39 | ยืนยันการลบ | เฉพาะบัญชี Development ที่ผู้ใช้อนุญาตและไม่มีข้อมูลผูกพัน: ต้องพิมพ์ identifier ตรง, current password, confirmed และ If-Match; ยกเลิก/พิมพ์ผิด/รหัสผิด/Versionเก่าไม่ลบ | |
| SA40 | Dependency race / Schema / Storage | ถ้ามีข้อมูลอ้างอิงเพิ่มหลัง Preflight ต้องถูกปฏิเสธตอน DELETE; missing Model FK, Delete Trigger, Storage unavailable/symlink/ไฟล์ค้างต้องปฏิเสธ; ไม่มี Cascade/Trigger bypass/ลบไฟล์ | |
| SA41 | ผลลบและ Audit | ถ้าผู้ใช้ยืนยันลบบัญชีที่เข้าเงื่อนไข: ลบเฉพาะ Actor แถวเดียว, เก็บ Account Control tombstone/Audit เดิม, เพิ่ม Audit account.delete ใน Transaction; ไม่ลบบริษัท/เอกสาร/ไฟล์/ประวัติอื่น | |
| SA42 | Workspace Switcher | สลับ Teacher / Project Advisor / Head / Staff / Chair ได้ด้วย JWT/principal เดิม; แสดง Identity Admin; ไม่มี Role rewrite/impersonation/Staff session ปลอม | |
| SA43 | Workspace Authorization | ต้องมี accounts.read และ overview.read ทั้งสองอย่าง; basic accounts.read เพียงอย่างเดียวไม่อ่านเอกสารข้ามบทบาท; Endpoint/Module ที่ไม่อยู่ใน allowlistถูกปฏิเสธ; เพิกถอน/หมดอายุระหว่างโหลดไม่แสดงข้อมูล | |
| SA44 | Workspace เอกสารจริง | ค้นหา/แบ่งหน้า/ดูคำร้อง โครงงาน บริษัท บุคลากร นัด/ผลนิเทศ; เอกสารโครงงานใช้ Service เดิมพร้อม revision/MIME/ownership-path guards; หนังสือฉบับที่สร้างแล้วอยู่ใน iframe sandbox/CSP ไม่รัน script | |
| SA45 | Error / Pending / Regression | Workspace มี loading/empty/error/retry และไม่ทับกันเมื่อสลับเร็ว; ธุรกิจที่ติด Actor FK ไม่มีปุ่มบันทึกสำเร็จ; CO-09 capability เดิมยังใช้ได้; Teacher/Head/Staff ปกติไม่ถูกขยาย scope จาก Client flag | |
| SA46 | คำขอที่ปรึกษาโครงการ | Teacher / Project Advisor / Head / Chair อ่านคำขอ pending/confirmed/rejected/superseded พร้อมผู้รับคำขอและวันที่/เหตุผล; Search/Pagination ไม่ซ้ำ; ไม่มีการ Accept/Reject แทนอาจารย์หรือเขียน Advisor อัตโนมัติ | |
| SA47 | ผลประเมินสถานประกอบการ | Project Advisor / Head / Staff / Chair อ่านคะแนน 5 ข้อ รวม /50 เฉลี่ย /10 และข้อเสนอแนะตามข้อมูลเดิม; ไม่มีผลประเมินแสดง Empty; ไม่ใช้คะแนนนี้เป็นคะแนนวิชาการหรือผลสอบจบ | |
| SA48 | ประกาศรับสมัคร | Staff / Chair อ่านทุกสถานะพร้อมบริษัท รายละเอียดงาน จำนวนรับ ค่าตอบแทน วันที่ และเหตุผลที่ไม่อนุมัติ; ไม่มี Publish/Reject ในนาม Staff ปลอม | |
| SA49 | กิจกรรม | Staff / Chair อ่าน draft/published/canceled พร้อมเวลา สถานที่ หมายเหตุภายใน Revision และ Staff IDs เดิม; ไม่เปลี่ยนสถานะหรือสร้างประวัติจากการอ่าน | |
| SA50 | Catalog | Staff / Chair ค้นหาและแบ่งหน้า IT/INE ทั้งรายวิชาเปิด/ปิดได้; เมื่อ Schema ไม่พร้อมแสดงข้อผิดพลาดจริง ไม่ติดตั้ง Schema/Grant/Fallback ให้เอง; ไม่มีปุ่มแก้เกณฑ์ | |
| SA51 | ประวัติหนังสือและผลตอบกลับ | รายละเอียดหนังสือแสดง revision/action/Staff ID จริง ผลตอบกลับบริษัทและเงื่อนไขหนังสือส่งตัวจาก Service เดิม; ข้อมูลพร้อมไม่หมายถึง Admin มีสิทธิ์เขียน; การอ่านไม่สร้าง Revision | |
| SA52 | ตัวตนผู้บันทึกผลนิเทศ | รายละเอียดแสดง author_id ของ Teacher, Revision และวันที่ Complete เดิม; ไม่แทน author_id ด้วย Admin grant และไม่เปลี่ยนผล Completed/Appointment | |
| SA53 | Regression ของช่องอ่านใหม่ | ต้องมี accounts.read + overview.read และ live Admin ทุกช่อง; Client flag ไม่ขยายสิทธิ์ Teacher/Head/Staff; หมดอายุ/เพิกถอนระหว่างอ่านไม่คืนข้อมูล; Dashboard/User/Role/Deletion UI เดิมและ CO-09 topic-exams.manage คงเดิม | |
| SA54 | สถานะปิดก่อน Activation | รายละเอียดคำร้องแสดงสองขั้นแยกพร้อมผู้ทำจริง/เวลา/สถานะรอ และแจ้ง Admin write ยังไม่เปิด; ไม่มีการส่ง POST/ผลสำเร็จจำลองจากการเปิดรายละเอียด | |
| SA55 | Admin คนเดียวอนุมัติสองขั้น | หลัง Activation ที่อนุมัติแล้ว ใช้ Command/operation ID/Request/Transaction คนละชุดสำหรับขั้น 1 และ 2; ขั้น 1 จบที่ department_head_review และขั้น 2 จึง approved; มี Business Review และ Central Audit แยกกัน | |
| SA56 | ขั้น 2 ก่อนขั้น 1 | ปฏิเสธเมื่อไม่มีผลอนุมัติขั้น 1 หรือ current state/precondition ไม่ตรง ไม่มี status/review/audit สำเร็จเพิ่ม | |
| SA57 | กดขั้นเดิมซ้ำ | operation ID เดิม payload เดิมคืน receipt เดิมหลัง reauthorize โดยไม่สร้าง side effects; payload ต่างหรือ operation ID ใหม่สำหรับขั้นที่จบแล้วได้ conflict ไม่เกิดการอนุมัติขั้นถัดไปเอง | |
| SA58 | Concurrent Approval | สองคำสั่งแข่งกันในขั้นเดียว ผ่านการเปลี่ยนสถานะได้ครั้งเดียว อีกคำสั่ง replay หรือ conflict; ไม่มีสอง review/audit สำเร็จสำหรับผลข้างเคียงเดียว | |
| SA59 | Audit รายขั้น | แต่ละขั้นมี actor principal/grant จริง, authenticated identity, stage/decision/from/to/time และ operation/review ID; ไม่มี Password/Token; การอ่านไม่เพิ่ม Audit | |
| SA60 | Audit Write ล้มเหลว | ตรวจภายหลังบน environment ที่อนุญาต: Request update และ Business Review ต้อง rollback ร่วมกับ Audit; ไม่มี partial success หรือ final approved ค้าง | |
| SA61 | ไม่มีสิทธิ์/นอก scope/Client Actor injection | ตรวจแต่ละ approve/reject/history operation ตาม D01 ที่อนุมัติ; accounts.write หรือ workspace access ไม่แทน Business permission และ Client ส่ง Teacher/Staff/Admin ID มาเปลี่ยนผู้ทำไม่ได้ | |
| SA62 | Teacher/Head compatibility | Workflow/payload/ownership/department scope เดิมคงอยู่; history สอง actor types อ่านได้ และการอนุมัติแต่ละขั้นไม่ข้ามไปขั้นถัดไปโดยอัตโนมัติ | |
| SA63 | เหตุผลตาม D02 | Admin คนเดียว approve สองขั้นไม่ถูกบังคับเหตุผลเพราะเป็นคนเดียวกัน; reject ยังต้องมีเหตุผลตาม contract เดิม; override กรณีอื่นใช้ policy เฉพาะ ไม่ force status | |
| SA64 | Expiry/revocation/stale/uncertain commit | หมดอายุ/ถอนสิทธิ์ขณะรอ lock ปฏิเสธ; stale request ได้ conflict; commit ไม่แน่ชัดให้ reconcile operation เดิมก่อน retry และไม่รายงาน rollback/success โดยเดา | |
| SA65 | Schema/เอกสาร/Audit preservation | ก่อนเปิด writer ต้องตรวจ FK/CHECK/Model/legacy readers และ approval snapshot สำหรับเอกสาร; เก็บตัวตนและ assignment เดิม ไม่ใส่ Admin ID ใน Teacher FK ไม่ออกหนังสือก่อนครบเงื่อนไข และไม่แก้ประวัติ immutable | |
| SA66 | Legacy schema reader | ผู้ใช้ตรวจใน environment ที่อนุญาต: Role detail/Head list/Staff document history อ่าน schema ที่ไม่มี Admin review columns ได้ โดยไม่เกิด missing-column error และ fields/guards เดิมคงอยู่ | |
| SA67 | Expanded schema reader | หลังอนุญาตเตรียม Schema แยกในอนาคต optional Admin ID/stage อ่านผ่าน projection เดียวกัน ไม่ default-join ไป Teacher แทน Admin และไม่แสดง credential/digest | |
| SA68 | Actor reference interpretation | Head มี actual_actor.type=teacher พร้อม authority_role=department_head; Staff/Student/Admin แยกตาม typed references; unknown/mixed/malformed แสดง unresolved ไม่เลือก Actor ให้เอง | |
| SA69 | Snapshot preservation | Reader แปล legacy snapshot โดยไม่ rewrite ชื่อ/Actor/เวลาหรือ checksum; pure v2 evidence ต้องครบสองขั้นและไม่กำกวม แต่ยังไม่ถูกใช้ generate จนอนุมัติ policy/template | |
| SA70 | Signatory separation | Signer มาจาก saved metadata ตามเดิม ไม่เติมชื่อ Admin ผู้อนุมัติ/ผู้สร้างลงเป็น signer; projection ไม่อ้างว่า metadata พิสูจน์อำนาจลงนาม และไม่เปลี่ยน HTML/print เดิม | |
| SA71 | D01 principle vs activation | หลักการ D01 approved ไม่เปิด write endpoint/permission grant; ต้องครบรายละเอียด scope/Matrix, schema/audit/snapshot และผลตรวจที่ผู้ใช้อนุญาตก่อน activation; current policy/scope/schema gates ยังปฏิเสธ | |
| SA72 | Prepared migration isolation | ผู้ใช้ตรวจ Source ภายหลัง: draft ไม่มี runner/connection/startup import; Active Models/associations/permission allowlist ยังไม่เพิ่ม และ deploymentReady=false; ห้ามรันเพื่อทดสอบก่อนมีงานอนุญาตแยก | |
| SA73 | Future expansion / preservation | หลังอนุญาต deployment/checks แยก: exact preflight ต้องปฏิเสธ drift/partial schema/invalid legacy โดยไม่แก้ข้อมูล; replacement CHECK validate ก่อนแทนเดิม; nullable FK/index/guards ถูกต้อง และ retained digests/assignments/snapshots/HTML/checksums/Audit คงเดิม | |
| SA74 | Future rollback / recovery | ภายใต้งานที่อนุญาต: error ก่อน commit rollback ทั้ง transaction; down หลัง commit ต้องปฏิเสธ typed history/metadata/receipts หรือ unknown dependencies; เมื่อมี typed rows ใช้ compatible release รักษา Actor/Audit ไม่แปลงเป็น Teacher/Staff และไม่ลบทิ้ง | |
| SA75 | Snapshot v2 subject binding | ผู้ใช้ตรวจ pure builder ภายหลัง: request/Student/history IDs ต้องตรง มี approve สองขั้นอย่างละหนึ่ง IDs ต่าง/เวลาขั้น 2 ไม่ย้อน ไม่มี reject/cancel/mixed evidence; same Admin สองขั้นยังได้; builder ไม่ generate/ไม่แตะ checksum/signer เดิม | |
| SA76 | Read-only exact preflight | ในงานตรวจที่อนุญาตแยก ผู้ใช้ตรวจ generators/assessor ทั้ง legacy/expanded: target/source metadata/dependency/ACL drift ปฏิเสธ; ขาดหลักฐาน/permission/query error/deparser ambiguity ต้อง NOT VERIFIED ไม่เป็น PASS; ไม่เกิด DDL/DML/temp/lock/advisory side effects | |
| SA77 | Keyed preservation / limits | ภายหลังอนุญาต: equal counts แต่ row/key/actor/ownership/checksum เปลี่ยนต้องตรวจพบ; ละเฉพาะสี่ NULL fields ของ legacy Review หลัง expansion; missing/duplicate/truncated/over-cap evidence ไม่ PASS และไม่ใช้จำนวน Students จากประวัติเป็น baseline ถาวร | |
| SA78 | Cleanup / accounts / Audit | ใช้ frozen before capture จริง: ตรวจ all-table inventory/RLS/rules, student-owned row references, Teacher/Staff/Admin credentials/status/permissions fingerprints, central Audit และ Review↔receipt integrity โดยไม่พิมพ์ raw account/fingerprint/SQL error และไม่รัน cleanup ซ้ำ | |
| SA79 | Document preservation readiness | ในงานอนุญาต ผู้ใช้ตรวจ current/revision HTML SHA-256/snapshot/metadata/subject/recorder/cooperation references; v2/unsupported evidence ต้องไม่อ้าง signatory acceptance อัตโนมัติ; signer/history/responsibility เดิมไม่ rewrite | |
| SA80 | Read-only capture / recovery boundary | ภายหลังอนุญาต: captures อยู่ READ ONLY/REPEATABLE READ คนละก่อน–หลังที่ identity/formatตรงและหยุด writesจริง; ไม่อ้างว่าเห็น uncommitted DDL ข้ามsession; typed history ห้าม destructive down ต้อง compatible rollback/forward repair หรือ authorized recovery/reconciliation | |
| SA81 | Approved policy / disabled activation | ผู้ใช้ตรวจภายหลังอนุญาต: 5operationkeysเดิมได้รับอนุมัติpolicyแต่ไม่auto-grant/เปิดroute; executeถูกclosedactivationguardก่อนDB แม้policyapproved; Workspace actionsยัง unavailableและnoticeไม่อ้างpolicyPending | |
| SA82 | Department authority / request binding | ภายหลังอนุญาต ตรวจpointer request→Student→classadvisor/department, missing/mixed/malformed context, crossdepartment, principal/registry/grant IDs+active/version; ไม่มีstoreต้องfailclosed ไม่มีmajor/email/Frontend/Teacher-membership/globalfallback | |
| SA83 | Explicit operation / live identity / audit | เมื่อschema/scope/grantsพร้อมและอนุญาตตรวจแล้ว แต่ละ5operationต้องมีkeyตรงและliveNative/Teacherprincipal/session; Auditwriteมีpermission/policy/scopeprovenanceในtransactionเดียวกัน; newhistoryreadมีscopeและไม่สร้างsuccessAuditจากGET; legacyreadscopeintegrationต้องตรวจแยกก่อนactivation | |
| SA84 | Official delegation / preserved documents | ผู้ใช้ตรวจcontractภายหลัง: signer≠actualactorโดยอัตโนมัติ, signerต้องตรงdelegatee มีdelegator/authority/evidence/scope/type/status/validity; structuralDTOไม่ให้สิทธิ์sign; noauthoritystoreต้อง503สำหรับdelegatedsigning ขณะที่legacyreads/snapshots/HTML/checksum/signerเดิมคงอยู่ | |
| SA85 | Append-only / compensating-event boundary | ภายหลังได้รับอนุญาตติดตั้ง/ตรวจschema guards: UPDATE/DELETE/TRUNCATEประวัติต้องถูกปฏิเสธ โดยTeacher/Head/Staff normalflowยังappendได้; ไม่มีcorrection/force-statusผ่าน5keysเดิม การชดเชยต้องnewauthorizedeventไม่แก้/ลบReviewหรือAuditเก่า | |

หากต้องตรวจการบันทึกจริงใน SA20/SA22/SA25/SA26 ให้ผู้ใช้เลือกข้อมูล Development ที่ตนอนุญาตและรับผิดชอบเอง; Checklist นี้ไม่ได้สั่งให้แก้บัญชีจริงเพียงเพื่อให้ผ่าน ไม่เพิ่ม flags/สิทธิ์ และไม่รัน SQL Cleanup ซ้ำ

SA28–SA41 ที่มีการเปลี่ยนข้อมูลเป็นรายการให้ผู้ใช้พิจารณาทดสอบเองภายหลังกับข้อมูลที่ตนอนุญาตเท่านั้น Codex ไม่ได้สร้าง/ลบ/เปลี่ยนบัญชีหรือทดลอง SQL ในรอบนี้ ห้ามใช้ `deleteTwoStudents.sql` หรือ Seed/Cleanup เพื่อเตรียมผลให้ผ่าน

ขอบเขตนี้เป็น Checklist เพิ่มสำหรับ Super Admin ไม่แทน [รายการตรวจรับคำร้องเดิม 59 กรณี](COOP_REQUEST_MANUAL_TEST_CHECKLIST.md). ข้อเสนอ Schema สำหรับผู้บันทึก Admin และการคง Teacher acceptance/สอบจบ100% อยู่ใน Handoff; ยังไม่ Apply Schema และไม่ถือว่า Full Business Write Access เสร็จแล้ว

## User Management Directory — 22 November 2026

**PENDING USER RESULTS — ยังไม่ยืนยัน Runtime.** ใช้ข้อมูล/สภาพแวดล้อมที่ผู้ใช้อนุญาตเท่านั้น; รายการด้านล่างไม่ใช่คำสั่งให้ Codex รันทดสอบหรือเปลี่ยนข้อมูลจริง

| ID | ผู้ใช้ตรวจ | พฤติกรรมที่คาดหวัง | ผลจริง / หมายเหตุ |
| --- | --- | --- | --- |
| SA86 | เปิด #accounts บน Desktop 1440/1280, Tablet 1024/768, Mobile 390/320 | Header/Breadcrumb/จำนวนจาก API และ Add ตาม Tab เรียงตามพื้นที่; ไม่มี Refresh เฉพาะ Accounts; Filter กระชับ; Desktop เป็นตาราง 5 คอลัมน์ Mobile เป็น Cards; ไม่มี page overflow; ทั้ง 7 เมนู/Branding เดิมอยู่ครบ | |
| SA87 | Initial/Refresh/Search loading และ Empty | มี feedback และ busy state; pagination ไม่กดซ้ำระหว่างโหลด; โหลดสำเร็จจึงแสดงจำนวนจริง; Empty แสดงเฉพาะ response สำเร็จที่ rows ว่าง ไม่ใช้แทน error | |
| SA88 | ค้นหาชื่อ นามสกุล อีเมล รหัสนักศึกษา และอักขระ % _ ! | GET /accounts ใช้ search/role/active/page ตาม contract; คำค้นหาเป็น literal ผ่าน bound replacements; clear ล้างค่าจริง คืนหน้าแรกและโหลดใหม่; Filter indication แสดงเงื่อนไขที่ส่ง | |
| SA89 | เปลี่ยน filter/หน้าเร็ว และบัญชีถูกเพิ่ม/ลบโดยผู้ดูแลอื่น | Response เก่าไม่ทับใหม่; count กับ rows มาจาก read-only snapshot เดียวกัน; หน้าที่เกินยอดใหม่ถูกปรับไปหน้าสุดท้าย; เรียง deterministic; ไม่ค้าง loading หลัง error | |
| SA90 | เปิดรายละเอียด ปิดด้วยปุ่ม/Escape/backdrop แล้วเปิดบัญชีอื่น | Shared content Drawer ดัก Tab/Shift+Tab, พื้นหลัง inert, คืน Focus; ใช้รายละเอียด/Actor/Role/สถานะ/Membership/สิทธิ์จาก API จริง; response ที่กลับหลังปิดถูกละทิ้ง; detail failure มี Retry ตามชนิด error | |
| SA91 | จำลอง 401/403/404/409/429/500/503/Network ด้วยวิธีที่ผู้ใช้อนุญาต | 401 ใช้ logout/redirect เดิม; 403 ไม่แสดงเป็น Empty; สถานะอื่นแยกข้อความและ Recovery; 500/503 มี reference ที่ตรง log template-route/category/SQLSTATE เท่านั้น ไม่มี SQL/stack/body/Secrets/PII; ไม่มี Schema auto-fix | |
| SA92 | /me สำเร็จ แต่ /permissions ล้มเหลวแบบ non-authentication | รายการบัญชียังเรียก API ด้วย live accounts.read; มี warning และ reference ถ้ามี; แก้ Permissions ไม่ได้จน catalogue พร้อม; /permissions คืน 401/403 ไม่เดินหน้าต่อด้วยข้อมูลเก่า; Search/Retry โหลด catalogue ใหม่ได้โดยไม่ต้องมี Refresh ใน Accounts | |
| SA93 | Create/Edit/Enable/Disable ด้วยสิทธิ์เดิม บนข้อมูลที่อนุญาต | ใช้ endpoint เดิมและ Shared Confirmation + password re-authentication; If-Match สำหรับการแก้ของเดิม; live Backend RBAC/transaction/Audit/last-admin/ความสัมพันธ์ยังบังคับ; ไม่มี success เมื่อ API ปฏิเสธ และไม่ส่ง Write ซ้ำจาก double submit | |
| SA94 | Assign/Revoke permissions, Student class advisor และ Delete | ปุ่มตาม permission จริง; Student assignment ต้องมี accounts.write เพิ่มจาก permissions.write; ห้ามเปลี่ยนสิทธิ์/ระงับ/ลบตนเอง; Delete ตรวจผลกระทบก่อน + confirmation identifier + If-Match และตรวจซ้ำใน transaction; ข้อมูลผูกพันปฏิเสธโดยไม่ Cascade; ไม่เปลี่ยน Project Advisor acceptance | |
| SA95 | Session เปลี่ยนข้ามแท็บ/BFCache และกลับไปเมนูอื่น | คง Application Admin Token/Authorization/expiry/revocation/logout เดิม; ไม่ใช้ Student token แทน; ล้างบัญชีเก่า/Drawer; เมนูอื่น/Teacher-Staff workflows ยังอยู่; Admin Approval Write/Typed FK Migration ยังไม่เปิดและไม่ถูกรัน | |

## Tabbed Accounts / Student CRUD — 22 November 2026

**PENDING USER RESULTS. Tests: NOT RUN — USER-OWNED TESTING.** ตรวจเฉพาะข้อมูล Development และการเปลี่ยนข้อมูลที่ผู้ใช้อนุญาตเอง ห้ามใช้รายการนี้เป็นคำสั่งรัน Tests/SQL/Cleanup หรือสร้างตัวอย่างบัญชีเพื่อให้ผ่าน. ช่องว่างคือยังไม่มีผล ไม่ใช่ PASS

| ID | ผู้ใช้ตรวจ | พฤติกรรมที่คาดหวัง | ผลจริง / หมายเหตุ |
| --- | --- | --- | --- |
| SA96 | เปิด Accounts ครั้งแรกและกลับไปเมนูอื่น | Default Tab นักศึกษา; ปุ่ม Refresh ซ่อนเฉพาะ Accounts โดย element/callers เดิมยังอยู่; Dashboard/Settings/Audit มี Refresh ตามเดิม; Add เปลี่ยนตาม Tab/สิทธิ์ ไม่มี hardcoded count | |
| SA97 | สลับครบทั้ง 5 Tabs และดู Network | student/teacher/department_staff/super_admin/all ส่ง actor filter ฝั่ง Server; Teacher รวม Head เมื่อ role=all; Admin รวม native + Teacher membership ที่ active/ระงับตามจริงโดยไม่มีสำเนา identity ใน All; API เดิมที่ไม่มี actor ยังมีความหมายเดิม | |
| SA98 | Student Search/Major/Year/Status/Clear | ค้นชื่อ/นามสกุล/อีเมล/รหัสนักศึกษาได้; major=IT/INE ตรงค่าที่เก็บจริง ไม่เดา alias/ภาควิชา; year=1–4 ตาม Model; null/ค่าอื่นไม่ถูกเติมเองและอ่านได้เมื่อไม่กรอง; Clear ล้างค่าจริงแต่คง Tab คืนหน้าแรกและโหลดใหม่ | |
| SA99 | Teacher Department/Role และ Staff Department/Position | ตัวกรองเฉพาะ Tab ส่ง Backend จริง; ภาควิชา/ตำแหน่งค้นข้อความตามจริง; role=department_head/project_advisor ใช้ flag/assignment เดิม; `% _ !` เป็น literal ในข้อความค้นหา; unknown/array/overlength/invalid actor-major-year ถูก Backend ปฏิเสธ | |
| SA100 | Keyboard และ Responsive | Tab/Shift+Tab, ArrowLeft/Right, Home/End มี active state/roving tabindex/tabpanel label; สลับ Tab ล้าง Filters และ reset page; Tabs เลื่อนภายในบน Mobile, Cards/Drawer ใช้งานได้ที่ 320/390/768/1280 px ไม่มี horizontal page overflow; Skeleton ไม่ประกาศเป็นข้อมูลบัญชี | |
| SA101 | สลับ Tab/Filters เร็ว, Error และ Retry | delayed response จาก Tab เก่าไม่ทับ Tab ใหม่; boot/read เดิมไม่ปิด busy ของ Request ใหม่; Count/Empty/Error ตรง Tab; API failure ไม่กลายเป็น Empty; Retry/Search ใช้ Tab/Filters ปัจจุบันและกู้ catalogue ได้; 401/403/session guards เดิม | |
| SA102 | Student Detail / Edit บนข้อมูลที่อนุญาต | แสดง ID/email/major/year/account state/Advisor IDs ที่อนุญาต; แก้ชื่อไทยเท่านั้นพร้อม If-Match/Profile revision; ไม่เปลี่ยน academic/profile/Advisor/ownership; เมื่อ stale ได้ 409 และไม่มี partial write | |
| SA103 | Create Student ด้วยสิทธิ์เดิม | ฟอร์มตรึง Student, แสดง derived ID จากอีเมล s+13 หลัก เฉพาะ preview; ส่งชื่อไทย/email/password ไป endpoint เดิม Backend derive ID ใหม่ ไม่รับ preview เป็น identity; email/ID ซ้ำ รวมต่างโดเมนนักศึกษาที่ ID เดียวกัน ต้องปฏิเสธ; credential validation/unique hooks คงเดิม | |
| SA104 | Create Student: Confirmation / Audit / Credentials | ยืนยันเป้าหมายและ re-authenticate ด้วยรหัส Admin, new password + confirm ตาม policy; pending/co_op ตามเดิม ไม่มี Profile/major/year/Google auto-link หรือ academic certification เพิ่ม; สำเร็จหลัง Backend เท่านั้น Audit อยู่ transaction เดียวกัน ไม่ส่ง password/hash/token คืน; Double Submit ไม่สร้างซ้ำ | |
| SA105 | Student Disable / Enable | Confirmation + password + If-Match/live permissions/transaction/Audit ตามเดิม; Session เดิมถูก revoke; ไม่ลบ Student/Profile/ประวัติ/ไฟล์/Advisor; เปิดใหม่ไม่ทำให้ session เก่ากลับใช้ได้ | |
| SA106 | Delete Preview / Blockers / Guarded Delete บนข้อมูลที่อนุญาต | แสดงเป้าหมายและ Student ID พร้อม dependencies จริง; Profile/Requests/History/Documents/Evaluations/Files/unknown FK/trigger/storage proof/Advisor assignment ขัดขวาง Hard Delete; มีปุ่มระงับแทนเมื่อทำได้; ถ้าลบได้ต้อง exact identifier+re-auth+If-Match และตรวจซ้ำใต้ locks/transaction/Audit; Audit/revocation tombstone คงไว้ ไม่มี Cascade/cleanup SQL | |
| SA107 | Other Actor CRUD / Permissions / หลังบันทึก | Teacher/Staff ฟอร์มตาม Actor เดิม (Teacher ไม่มีช่องตั้งรหัสใหม่, Staff มี); All เปลี่ยนชนิดแล้วปรับ required fields/passwords; Admin Add พาเลือก Teacher เดิม ไม่สร้าง native Admin; supported edits/status/grant/revoke/delete ตรวจ Backend/self/last-admin; หลังสำเร็จโหลดเฉพาะรายการ Tab ปัจจุบัน คง filters/page ตามยอดจริง ไม่ reload ทั้ง Dashboard และไม่เปิด Approval Gate | |
