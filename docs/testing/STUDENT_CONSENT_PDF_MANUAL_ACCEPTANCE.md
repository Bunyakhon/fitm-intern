# Student Revision Hide / Card Cleanup — Focused Acceptance · 4 December 2026

**SOURCE COMPLETE / MANUAL ACCEPTANCE PENDING USER RESULTS. Tests: NOT RUN — USER-OWNED TESTING.** ใช้ข้อมูลจริงที่มีสิทธิ์ตรวจเท่านั้น ไม่ seed/mock/Apply SQL. รอบนี้เป็น hide-only จากประวัตินักศึกษา ไม่ใช่ลบเอกสารหรือหลักฐาน:

| กรณี | สิ่งที่ผู้ใช้ต้องตรวจ | ผล |
|---|---|---|
| H01 Disclosure | การ์ดหลักไม่มี inline unverified notice; Viewer/รายละเอียดและ signed revision metadata ยังระบุว่าไม่ยืนยันตัวตนผู้ปกครอง | PENDING USER RESULTS |
| H02 Allowed/Protected | ปุ่มลบแสดงเฉพาะ older filled ของเจ้าของ ไม่ใช่ latest ไม่ใช่ signed และไม่ใช่ source ของ signed; Backend ปฏิเสธ protected revisions แม้เรียกตรง | PENDING USER RESULTS |
| H03 Confirm/Refresh | Cancel ไม่ส่ง hide; Confirm แจ้งว่าเก็บหลักฐานไว้ หลังสำเร็จรายการหาย/จำนวนตรง/ประวัติยังขยายตามเดิม; Viewer/download ฉบับอื่นและ current document ทำงานเดิม | PENDING USER RESULTS |
| H04 Scope | Direct API ข้ามเจ้าของ/Teacher/Staff/Admin/expired/revoked session ถูกปฏิเสธ; Staff/Advisor/Admin ที่มีสิทธิ์ยังเห็น revision ที่นักศึกษาซ่อน | PENDING USER RESULTS |
| H05 Persistence/Race | Refresh/restart ใช้ private storage เดิมแล้วยังซ่อน; retry ไม่เขียนทับ receipt; stale expected_revision ปฏิเสธและโหลดฉบับใหม่; Save/Sign/hide พร้อมกันไม่เปลี่ยน latest/revision chain | PENDING USER RESULTS |
| H06 Preservation | ไม่ลบ/UPDATE document row หรือ PDF; private receipt เก็บ actor/time/revision/hash; signed/source evidence/SQL guards เดิมคงอยู่; hide ไม่ใช่เพิกถอนสิทธิ์อ่านไฟล์ของเจ้าของ | PENDING USER RESULTS |

# Guardian Selection / Profile Auto Fill — Focused Acceptance · 4 December 2026

ผู้ใช้แจ้ง Source/Dependencies/SQL Activation/Docker rebuild เสร็จแล้ว; แทนสถานะ Pending Activation ในบันทึกเดิมด้านล่าง แต่ไม่ใช่ Manual Acceptance PASS. **Tests: NOT RUN — USER-OWNED TESTING.** กรณีต่อไปนี้เตรียมไว้ให้ผู้ใช้ตรวจเท่านั้น:

| กรณี | สิ่งที่ผู้ใช้ต้องตรวจ | ผล |
|---|---|---|
| G01 เอกสารใหม่ | แสดงบิดา/มารดา/ผู้ปกครองอื่นพร้อมชื่อจริง ไม่มีค่าเริ่มต้น/ไม่เลือกอื่น ๆ เอง; ต้องเลือกก่อนบันทึก | PENDING USER RESULTS |
| G02 บิดา | ชื่อจาก father_name/โทรศัพท์ father_phone; PDF เลือกเฉพาะบิดา/ล้างความสัมพันธ์อื่น; ชื่อผู้ลงนามในหน้าลงนามเติมจากชื่อผู้ปกครองที่บันทึก | PENDING USER RESULTS |
| G03 มารดา | ชื่อจาก mother_name/โทรศัพท์ mother_phone; เลือกเฉพาะมารดา ไม่ใช้ข้อมูลบิดาปน | PENDING USER RESULTS |
| G04 เปลี่ยนผู้ปกครอง | Father→Mother→Other และ Checkbox บน PDF ต้องให้ UI/ข้อมูลตรงกันทันที; ชื่อ/รหัสนักศึกษาคงเดิม; ล้างชื่อ/โทรศัพท์/อีเมล/ที่อยู่คนเดิมที่ไม่มีค่าทดแทน | PENDING USER RESULTS |
| G05 ค่าที่แก้เอง | พิมพ์/ล้างช่องผู้ปกครองแล้วสลับ ต้องมี Shared Confirmation; Cancel คงร่าง/ตัวเลือก/Checkbox เดิม; Confirm จึงแทนค่า; Undo/Redo และการสลับที่ zoom ปัจจุบันยังถูกต้อง | PENDING USER RESULTS |
| G06 ที่อยู่ | เติมส่วนบ้านเลขที่/หมู่/ถนน/ตำบล/อำเภอ/จังหวัด/รหัสไปรษณีย์เฉพาะ parent address ที่ตรงรูปแบบข้อความคัดลอกจาก registered address เดิมอย่างครบถ้วน; ข้อความอื่นแสดงอ้างอิงและช่องว่างยังแก้ได้ ไม่เดา/ใช้ current residence แทน | PENDING USER RESULTS |
| G07 ข้อมูลขาด/Other | ช่องที่ไม่มีจริงยังว่าง; Other ไม่ใช้ emergency contact อัตโนมัติ เว้นแต่ relation ระบุ ผู้ปกครอง ชัดเจน; ต้องระบุความสัมพันธ์; ไม่ใช้ parent_phone หรือ parent_contact_address ที่ไม่ระบุบุคคลแทน | PENDING USER RESULTS |
| G08 Save/Reopen/Refresh | บันทึกแล้วเปิดใหม่คืน relationship/ค่าที่บันทึกไว้ ไม่เติมทับข้อมูลผู้ปกครองเมื่อ refresh ปกติ; ปุ่มเติมข้อมูลเติมเฉพาะช่องว่าง; ไม่เขียนกลับ Profile | PENDING USER RESULTS |
| G09 Signed / Access | แก้เอกสารลงนามแล้วต้องสร้าง revision ใหม่และเซ็นใหม่ ประวัติ/ไฟล์ Signed เดิมคงเดิม; identity ยัง unverified; Card/Stepper/auto refresh/Staff/Advisor/Admin scope เดิม | PENDING USER RESULTS |

ข้อมูลที่ไม่มีแหล่งแยกใน Schema ปัจจุบัน: คำนำหน้าบิดา/มารดาแยกจากชื่อ, อีเมลผู้ปกครอง, หมู่บ้าน/ซอยของผู้ปกครอง และ structured parent address โดยตรง. ชื่อที่บันทึกคำนำหน้ารวมไว้อยู่แล้วใช้ทั้งข้อความ ไม่เติมคำนำหน้าเอง; ไม่แยก arbitrary free text.

# IT-FITM-CO-03-1 — PDF Editor / Fill / Sign / Private Documents (Implementation history)

4 ธันวาคม 2026 · Asia/Bangkok

**SOURCE IMPLEMENTED · DEPENDENCY / LOCKFILE ACTIVATION PENDING · SQL ACTIVATION REQUIRED · MANUAL ACCEPTANCE PENDING USER RESULTS.**

**Tests: NOT RUN — USER-OWNED TESTING.** Codex ไม่ Execute Runtime/Integration/E2E/Browser/build/health/SQL Apply หรือ Backup. การตรวจ PDF ต้นฉบับและ Static/Syntax ด้านล่างไม่ใช่ผลรับรอง Filled/Signed PDF หรือ Thai rendering ของ PDF ที่สร้างใหม่.

## Template และหลักฐานที่ตรวจจริง

- Source: `docs/requirements/IT-FITM-CO-03-1 (หนังสือยินยอมของผู้ปกครอง).pdf` คงเดิม.
- Runtime copy: `backend/resources/pdf-templates/IT-FITM-CO-03-1.v1.pdf`.
- SHA-256 ทั้งคู่: `e7a1c9f783f2392c22416c78eb7b0b36855ee3914fc34626ac58b68a2a0bb2bd`.
- PDF inspection ผ่าน PDF.js ที่มีอยู่ใน Backend: 1 หน้า, MediaBox/CropBox `[0,0,595.32,841.92]`, rotation0, ไม่มี AcroForm. อ่านตำแหน่งข้อความและดูภาพ render ต้นฉบับจริงก่อนทำ mapping. PDF.js แจ้ง `TT: undefined function: 32` จากฟอนต์เดิมของต้นฉบับ; ภาพตรวจต้นฉบับแสดงเนื้อหาได้ แต่ไม่ใช่ผลตรวจทุก browser.
- `template_version=1` คือเวอร์ชัน resource ของระบบ ไม่เปลี่ยนข้อความ “แก้ไขครั้งที่ 2” บนแบบฟอร์มทางการ.
- Registry/mapping: `backend/src/services/studentConsentTemplate.js`; 15 text fields + 3 checkbox positions + signature/name/date areas. พิกัด PDF points; x/y ของข้อความเป็น baseline. Client รับ metadata ที่ไม่รวม filesystem path และส่งได้เฉพาะ fields/font sizes ที่ allowlist ไม่รับ drawing commands.

## Dependency / Docker activation

| ตำแหน่ง | Dependencies ที่ประกาศแบบ exact | สถานะ |
|---|---|---|
| Backend | `pdf-lib@1.17.1`, `@pdf-lib/fontkit@1.1.1` | NOT INSTALLED BY CODEX — npm ENOTCACHED |
| Frontend | `pdfjs-dist@5.4.296`, `signature_pad@5.0.4` | NOT INSTALLED BY CODEX — npm ENOTCACHED |

npm ภายใต้สิทธิ์เครื่องมือใช้ offline cache และไม่มี package ที่ต้องใช้ จึงติดตั้งไม่สำเร็จ; **lockfiles เดิมไม่ได้ถูกแก้หรือสร้างข้อมูล integrity สมมติ**. ผู้ใช้ต้องติดตั้งตาม package.json และสร้าง/ทบทวน package-lock.json ทั้งสองชุดให้ครบก่อน build/deploy. ไม่มี dependency อื่นถูก upgrade โดย Codex.

```powershell
npm.cmd install --prefix backend --ignore-scripts --no-audit --no-fund
npm.cmd install --prefix frontend --ignore-scripts --no-audit --no-fund
```

คำสั่งข้างต้นเป็นขั้นตอนให้ผู้ใช้ดำเนินการใน environment ที่มีสิทธิ์และเข้าถึง registry ได้ ไม่ใช่ผล Execute สำเร็จของ Codex. PDF.js5.4.296 ระบุ Node >=20.16.0 หรือ >=22.3.0; Backend Docker ใช้ Node20 และ Frontend Node22 ตาม Dockerfile เดิม. worker ใช้ `pdfjs-dist/build/pdf.worker.min.mjs?url` ให้ Vite package asset ภายใน ไม่ใช้ CDN. PDF Viewer/Signature dependencies โหลดผ่านโมดูลแยกเมื่อเปิดเครื่องมือ เพื่อไม่ให้หน้าเดิมพึ่งการโหลดเครื่องมือ PDF ตั้งแต่ต้น.

Dockerfile Backend `COPY . .` และ bind mount `./backend:/app` เดิมรวม resources/fonts ถูกตำแหน่ง; `.dockerignore` ไม่ตัด resources. ใช้ private `STORAGE_ROOT` เดิม ค่าเริ่มต้น `/app/storage`; Compose มี `intern_storage:/app/storage` อยู่แล้ว จึงไม่เพิ่ม volume หรือ bind docs/requirements. ผู้ใช้ต้อง rebuild/ติดตั้ง dependencies ใน container ตาม workflow เดิม และตรวจค่า STORAGE_ROOT จริงว่าอยู่บน persistent volume. Codex ไม่ restart/build container หรืออ่าน secrets.

ใช้ฟอนต์ `backend/src/assets/fonts/th-sarabun-new/THSarabunNew.ttf` เดิม พร้อม LICENSE/GPL-2.0 และ font embedding exception เดิม. Backend ใช้ fontkit shaping/GPOS metrics และวาง glyph ด้วย offset จริงเพื่อคงสระ/วรรณยุกต์; ไม่พึ่ง drawText ที่ละทิ้ง mark offsets. ฟอนต์ทั้งไฟล์ฝังใน PDF. ลดขนาดเฉพาะ 11–16pt และบันทึก actual size; ถ้ายังเกินช่องหรืออักขระไม่รองรับ ให้ error โดยไม่ตัดข้อความ. **ต้องรอ Manual Acceptance ภาษาไทยใน PDF จริง**.

## SQL proposal — ผู้ใช้เท่านั้นที่ Apply

ตรวจ Docker schema read-only โดย Codex ถูกปฏิเสธด้วย `permission denied ... docker API`; ไม่ลองข้ามสิทธิ์. Design อ้าง Models/Associations/Integrity/Applied SQL เดิม ยังไม่ยืนยัน Live Definitions รอบนี้.

เพิ่มตารางเดียว `student_consent_documents` สำหรับ immutable revisions/metadata/fields/file reference/actor/evidence/idempotency. ไม่ใช้ StudentFile เพราะ enum/metadata เดิมไม่รองรับ lifecycle นี้; ไม่ขยาย Resume enum หรือเปลี่ยนเอกสารคำร้องเดิม. เพิ่ม explicit Admin permission `student-consent-documents.read` ใน allowlist เดิม ไม่สร้าง permission table และไม่ auto grant. `postgresIntegrity.js` เชื่อม contract เดียวสำหรับ model-driven initialization; **ไม่เรียก initialization/startup sync เพื่อ Apply งานนี้**.

- `20261204_student_consent_preflight.sql` — READ ONLY, target PostgreSQL16/intern_system, table/function absence, Student UUID, validated existing Admin CHECK/allowlist/structure drift guards และ counts/fingerprints เดิม.
- `20261204_student_consent_forward.sql` — forward-only transaction/locks/timeouts, new table/3 FKs/unique revision+operation+storage/immutable insert-update-delete-truncate guards; ขยาย Admin CHECK เฉพาะ permission ใหม่. Temporary preservation table เก็บเฉพาะ counts/digests ไม่เก็บสำเนาข้อมูลและไม่ใช่ backup; ยืนยันข้อมูลใน 8 ตารางเดิมไม่เปลี่ยนก่อน COMMIT.
- `20261204_student_consent_postflight.sql` — READ ONLY, target/catalog FK fields+targets+actions/index keys/guard presence; แสดง CHECK/function/trigger definitions ให้ผู้ใช้เทียบ proposal. ไม่อ้างว่า presence/count checks พิสูจน์ทุก definition เท่ากัน. คาด new revisions0 ทันทีหลัง Apply ครั้งแรก; ไม่มี grant/seed อัตโนมัติ.

หาก guard พบ drift ให้หยุดและตรวจ live definition ไม่ลบ guard/constraints เพื่อบังคับผ่าน. ห้ามแก้/Reapply C04 SQL ทั้ง6ไฟล์. ไม่มี rollback deployed schema, deletion หรือ backfill.

คำสั่ง PowerShell สำหรับผู้ใช้จาก Repository root:

```powershell
Get-Content -Raw -Encoding UTF8 backend/src/db/migrations/20261204_student_consent_preflight.sql | docker exec -i -e "PGOPTIONS=-c default_transaction_read_only=on" intern_postgres psql -X -U postgres -d intern_system -v ON_ERROR_STOP=1 -P pager=off
# ตรวจ Preflight และ proposal ก่อนทำ Forward เอง
Get-Content -Raw -Encoding UTF8 backend/src/db/migrations/20261204_student_consent_forward.sql | docker exec -i intern_postgres psql -X -U postgres -d intern_system -v ON_ERROR_STOP=1 -P pager=off
Get-Content -Raw -Encoding UTF8 backend/src/db/migrations/20261204_student_consent_postflight.sql | docker exec -i -e "PGOPTIONS=-c default_transaction_read_only=on" intern_postgres psql -X -U postgres -d intern_system -v ON_ERROR_STOP=1 -P pager=off
```

## Workflow / Auto Fill / Access

Student: เมนูคำร้องเดิม → เอกสารประกอบสหกิจศึกษาเหนือ Current Request → ดูต้นฉบับ/กรอก → Save Filled PDF → เปิด saved bytes จริง → ผู้ปกครองตรวจ/วาด/ยืนยันเจตนา → Signed PDF revision ใหม่. แก้หลังลงนามสร้าง Filled revision ใหม่จาก template+fields เดิม ไม่เขียนทับ Signed PDF และไม่สืบทอดลายเซ็น. ไม่มี local persistent draft; ร่างใน modal อยู่ระหว่าง error/409 พร้อม Shared Confirmation เมื่อปิดและคำเตือนออกจากหน้า. Logout/Login กลับมาอ่านฉบับที่บันทึกแล้วจาก DB/storage ได้ตาม source contract ยังไม่ได้ตรวจ Runtime.

Auto Fill: ชื่อนักศึกษา/รหัสจาก live authenticated Student และ StudentProfile.prefix; phone จาก parent_phone. father_name/mother_name เป็นตัวเลือกให้ผู้ใช้เลือกผู้ปกครองจริง ไม่เลือกให้. parent_contact_address เป็น reference ให้แยกช่องด้วยตนเอง ไม่แปลงที่อยู่ข้อความเป็นองค์ประกอบโดยเดา; ไม่ใช้ที่อยู่นักศึกษาแทน. Guardian email/prefix/address parts/relationship ที่ไม่มีใน DB ให้กรอกในเอกสาร; คำนำหน้ารวมในช่องชื่อผู้ปกครอง. ไม่เขียนกลับ Profile และไม่สร้าง Guardian Profile System.

PDF bytes สร้าง/อ่านผ่าน private storage `student-documents/{student_uuid}/IT-FITM-CO-03-1/{server_document_uuid}.pdf` บน STORAGE_ROOT เดิม; ใช้ temp+fsync+no-overwrite hard-link publish, directory/symlink/path guards, file hash/size checks. Student row lock + DB transaction + unique revisions/operation IDs serialize writes. Definite rollback ลบเฉพาะไฟล์ใหม่ที่ยังไม่ commit; uncertain COMMIT เก็บ bytes เพื่อ reconciliation/idempotent retry ไม่ลบประวัติ. การเข้าถึงไฟล์ทุกครั้งตรวจ Backend auth/scope/hash และ no-store; ไม่เปิด public static storage. Lifecycle rows เป็น append-only actor/evidence audit ของโมดูล ไม่สร้าง audit storage ซ้ำ.

ลายเซ็น: Signature Pad แยกจาก editor พร้อม PNG preview/clear/responsive mouse-touch-pen/ชื่อ/คำยืนยันการอ่านและเจตนา. Backend ตรวจ allowed PNG MIME/canonical base64/200KiB/dimensions/RGBA/CRC/chunks/bounded inflation/nonblank ink, source revision/file hash แล้ว embed ลง Filled bytes พร้อมชื่อและเวลา DB (วันที่ไทย Asia/Bangkok). **identity_status=unverified เสมอ**; actual actor คือ Student ที่ส่งผ่าน session ไม่อ้างว่าเป็นผู้ปกครองที่ตรวจตัวตนแล้ว. ไม่มี Parent Login/OTP/certificate หรือ auto signature. Pending Business Decision: วิธีตรวจตัวตนและการยอมรับเอกสารในฐานะ verified parent consent; ข้อนี้ไม่ขวางการบันทึกภาพ/คำยืนยันที่ยังไม่ verified ตามขอบเขตที่ผู้ใช้อนุญาต.

| Role | Entry / Scope |
|---|---|
| Student | `/api/student-documents/me` เจ้าของจาก JWT จริงเท่านั้น; อ่าน/กรอก/ลงนามเฉพาะของตน |
| Staff | หน้าคำร้องเดิม: ค้นหารหัส/ชื่อนักศึกษาเพื่อดูเอกสาร แม้ยังไม่มี S05 และ section ในรายละเอียดนักศึกษา/คำร้อง. ใช้ live Staff และ existing system-wide co_op student scope ของ Staff request workspace; อ่านเท่านั้น |
| Class Advisor | T03 Student Detail → เอกสารประกอบสหกิจศึกษา; Backend ตรวจ `Student.advisor_teacher_id` สด ไม่ให้ project/supervision advisor หรือ Teacher ทั่วไปอ่านแทน |
| Super Admin | Student Account Detail และ T03 detail → เอกสาร; live genuine Admin membership/development restriction + explicit `student-consent-documents.read`; เปิด Student Management ยังใช้ accounts.read เดิม. Basic role/accounts.read อย่างเดียวไม่ให้เอกสาร |

API base `/api/student-documents`; role prefixes `/me`, `/staff/students/:studentId`, `/teacher/students/:studentId`, `/admin/students/:studentId`. ทุก prefix มี GET list/status/template metadata, GET `/template.pdf`, GET `/font`, GET `/documents/:id/pdf` (preview/download). Staff มี GET `/staff/students?search=&page=` แบบ bounded20. Student เท่านั้นมี GET `/me/auto-fill`, POST `/me/filled`, POST `/me/documents/:id/sign`. ไม่มี PUT/PATCH/DELETE/approve หรือ write routes สำหรับ Staff/Teacher/Admin. Client ไม่มีสิทธิ์กำหนด owner/actor/storage/template path/output filename/signed status/signer verified.

## Manual acceptance — ทั้ง23กลุ่ม PENDING USER RESULTS

ใช้ข้อมูล/บัญชีจริงตามสิทธิ์ ไม่ seed/mock/auto grant หรือแก้ฐานข้อมูลเพื่อทำผลผ่าน. ผู้ใช้บันทึก Expected/Actual/วันเวลา/role/document revision โดยไม่ส่ง credentials/tokens/ลายเซ็น/ข้อมูลผู้ปกครองส่วนตัวลง chat หรือ logs.

| # | สิ่งที่ผู้ใช้ตรวจ | สถานะ |
|---|---|---|
| 1 | Backend Template มีจริง เป็น actual PDF bytes ไม่ใช่ HTML/PDF เลียนแบบ | PENDING USER RESULTS |
| 2 | Source/Backend SHA-256 ตรงค่าข้างต้น; runtime ตรวจ registry hash | PENDING USER RESULTS |
| 3 | Original PDF คงเดิม; กรอก/เซ็นไม่เปลี่ยน template ทั้งคู่ | PENDING USER RESULTS |
| 4 | Container อ่าน `/app/resources/pdf-templates/IT-FITM-CO-03-1.v1.pdf`/fonts ได้ และ dependencies+worker/lockfiles ครบ | PENDING USER RESULTS |
| 5 | Actual PDF.js render ครบ1หน้า โลโก้/ข้อความทางการ/เส้น/ขนาดหน้า/rotation เหมือนต้นฉบับ; loading/error/retry | PENDING USER RESULTS |
| 6 | Auto Fill ชื่อ/คำนำหน้า/รหัส/phone จริง; เลือกบิดา/มารดาเอง; address reference ไม่ถูกเดา; ไม่แก้ Profile | PENDING USER RESULTS |
| 7 | ภาษาไทยสระบน/ล่าง/วรรณยุกต์/ชื่อยาว/font metrics/unsupported glyph/ขนาด11–16pt; export เปิดใน PDF viewer ทั่วไปได้ ไม่ตัดข้อความเงียบ | PENDING USER RESULTS |
| 8 | ตำแหน่งทุก15ช่องชื่อ/ที่อยู่/ติดต่อ/student identity ตรงช่องว่าง ไม่ทับข้อความ; zoom/fit width/fit page/resize ไม่เลื่อน | PENDING USER RESULTS |
| 9 | Checkbox บิดา/มารดา/อื่นเลือกได้เพียงหนึ่ง; อื่นต้องระบุ; edit/clear/add text/Undo/Redo/font size/keyboard | PENDING USER RESULTS |
| 10 | Save Filled PDF: validate required/type/width/template/revision; missing/invalid ไม่เกิด partial metadata/file; source PDF pages/content คงเดิม | PENDING USER RESULTS |
| 11 | Logout/Login/Reopen/Download ได้ฉบับที่บันทึกจริง พร้อมสถานะ/เวลา/revision/history ไม่พึ่ง memory draft | PENDING USER RESULTS |
| 12 | Edit Filled ก่อนเซ็น regenerate จาก template เดิม+fields ไม่ทับข้อความเดิมหลายชั้น; 409/error ร่างอยู่/close discard confirmation/rebase | PENDING USER RESULTS |
| 13 | เปิด saved Filled PDF จริงก่อน Sign; Signature Pad mouse/touch/pen/resize/preview/clear/name/read+intent declarations/empty PNG denied | PENDING USER RESULTS |
| 14 | Signed PDF revision ใหม่ลง fixed signature/name/date area ถูกสัดส่วน; DB timestamp/วันที่ไทย; evidence actual actor+hash+intent; ไม่มี verified parent claim | PENDING USER RESULTS |
| 15 | Signed bytes immutable; editหลังเซ็นสร้าง Filled ใหม่และต้องเซ็นใหม่; latest stale/operation replay/body mismatch/concurrent writes/hash mismatch/uncertain commit handling | PENDING USER RESULTS |
| 16 | Student ownership/IDOR/forged owner/path/signed/verified/drawing commands denied; cross-tab/session/token expiry ไม่แสดงหรือทับข้อมูลอีกบัญชี | PENDING USER RESULTS |
| 17 | Staff ค้นนักศึกษาที่ยังไม่มีคำร้องและมีคำร้อง/อ่าน preview/download ได้ตาม scope; ไม่มี edit/sign/approve/direct write routes | PENDING USER RESULTS |
| 18 | Class Advisor จริงอ่านได้; teacherอื่น/project advisorอย่างเดียว/เปลี่ยน assignment/บัญชี inactive ถูกปฏิเสธ Backend | PENDING USER RESULTS |
| 19 | Admin ต้อง explicit document permission + genuine live membership/local restriction; accounts.read/roleอย่างเดียวไม่ผ่าน; ถอนสิทธิ์มีผลกับ API ใหม่; ไม่แก้/เซ็นแทน | PENDING USER RESULTS |
| 20 | Unauthenticated/revoked/forged IDs/path traversal/symlink/PNG MIME-size-dimension-CRC-inflate-blank-invalid/unsupported fields denied; ไม่เผย storage paths หรือข้อมูลส่วนตัวใน logs | PENDING USER RESULTS |
| 21 | Container restart/rebuild ยังเปิด DB metadata+private files/history เดิมได้; correct persistent volume; ไม่ลง frontend/public/Express static | PENDING USER RESULTS |
| 22 | C04/S05/T16/H06/S03/S04/Cancel/Eligibility/RBAC/branding/sidebar คงเดิม ไม่มี document approval queue หรือ consent gate ก่อนยื่นคำร้อง | PENDING USER RESULTS |
| 23 | Desktop/tablet/mobile1280/768/390/320: readable cards/editor/scroll/zoom/toolbar/forms/signature; shared modals/nested focus/Escape/toast/loading/empty/error/drafts/retry และ actual counts/status | PENDING USER RESULTS |

**NEXT TASK:** ผู้ใช้ติดตั้ง dependencies/update lockfiles → ตรวจ Preflight/Apply/Postflight SQL ใหม่เอง → มอบสิทธิ์อ่าน Admin ตามกระบวนการเดิมเมื่อจำเป็น → ตรวจทั้ง23กลุ่ม → ส่งผลเพื่อ Final Fix เฉพาะ CO-03-1. ไม่เริ่มเอกสารอื่น/Week4 หรือเปิด Prepared Admin Approval.
