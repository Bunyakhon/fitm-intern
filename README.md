# CWIE-IT CoopConnect (FITM-INTERN)

แพลตฟอร์มจัดการสหกิจศึกษา สำหรับ Student (`co_op`), Teacher/Class Advisor, Department Head, Department Staff, Company และ Mentor. ใช้ Frontend แบบ multipage, Backend API, PostgreSQL และ NLP/PDF/OCR service; Developer Console เป็นเครื่องมือ Local แยกจากเว็บไซต์หลัก.

Branding ปัจจุบัน (14 พฤศจิกายน 2026): Header ใช้ **CWIE-IT CoopConnect** และคำอธิบาย **ระบบจัดการสหกิจศึกษา** สองบรรทัด พร้อมโลโก้เดิม `/images/logo_kiwi.png`; ลิงก์แบรนด์กลับ `/index.html` และ Browser Title ใช้ `ชื่อหน้า | CWIE-IT CoopConnect`. เปลี่ยนเฉพาะ Branding; เนื้อหา Privacy/Terms ยังรอเจ้าของเอกสารทบทวนชื่อเดิม. **Tests: NOT RUN — USER-OWNED TESTING; PENDING USER VERIFICATION.** รายการไฟล์และ Manual Acceptance สำหรับงานนี้อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

## Public Job & Company Search — 7 ธันวาคม 2026

เปิดหน้าค้นหาสาธารณะที่ `/jobs.html` จาก Navbar/ปุ่มดูทั้งหมดบน Index. Search/Filter บน Index ส่งเงื่อนไขผ่าน URL ไปหน้านี้ โดยยังรักษา Carousel เดิม. หน้าใหม่ใช้ Grid 4/3/2/1 คอลัมน์ตามพื้นที่, ตัวกรองหลักและ expandable filters, Loading Skeleton/Empty/Error+Retry, Server-side pagination 12 รายการพร้อมหมายเลขหน้า/Previous/Next/จำนวนจริง. URL รองรับ `q`, `company`, `position`, `category`, `province`, `mode`, `days`, `compensation`, `page`; Refresh/Back/Forward อ่าน URL เดิม, เปลี่ยนเงื่อนไขกลับหน้า1 และหน้าที่เกินขอบเขตปรับไปหน้าสุดท้ายจริง. ไม่ใช้ Client-side pagination/ไม่ hardcode จำนวนประกาศหรือหน้า.

Reuse `index.api.js` และ endpoints เดิมทั้งหมด. Index/หน้าค้นหาใช้ `auth/publicSession.js` ชุดเดียวกันสำหรับ Backend-authorized Navbar/5 roles/Dashboard/Logout/session guards และ `ui/publicJobCards.js` สำหรับ Card/status/action เดิม โดยหน้า Grid ใช้ compact variant: company+province/district/title/category/modes/status/days/compensation/capacity โดยไม่สร้าง logo/verified/contact/work-hours ขึ้นเอง. Province/category/mode options มาจาก API; หน้านี้ไม่ต้อง Login และไม่ส่ง role อื่นเข้า Student Workspace. ใช้ semantic tokens/Font Awesome/Shared Chatbot เดิม; ไม่เปลี่ยน Authentication Policy/Backend/Database/SQL/Dependencies. Deploy Frontend พร้อม Vite entry ใหม่แล้ว reload; ไม่ต้อง restart Backend/NLP สำหรับงานนี้. Scoped QA: `node backend/src/services/publicJobs.test.js`; Browser/real-account acceptance ดูสถานะล่าสุดใน [Handoff](HANDOFF_fitm-intern.md).

## Pre-Week 4 — Public Index integration — 7 ธันวาคม 2026

หน้า `/index.html` ยังคงเป็น Public Home: ตรวจ Session ผ่าน `GET /api/auth/session` ด้วย middleware ตรวจ JWT/live actor/account revocation/forced-password เดิม รองรับ Student, Teacher, Department Head, Department Staff และ Super Admin. คลิกแบรนด์กลับหน้าแรกไม่ล้าง Session/ไม่ redirect อัตโนมัติ; Navbar แสดงชื่อและบทบาทจาก Backend พร้อม Dashboard/Logout. Network failure เก็บ Session ไว้และให้ Retry; ไม่ใช้ role จาก Storage เป็นสิทธิ์.

ประกาศอ่านจาก `GET /api/public/jobs` และตัวเลือกจาก `/api/public/jobs/options`: public field allowlist, `no-store`, 12 รายการ/หน้า, เรียง `published_at DESC, id ASC`. Reuse published/expiry/company-archive guards และ Capacity Service เดิม; ตำแหน่งเต็มยังเห็นแต่แสดงเต็มตาม policy เดิม. Public Index ไม่แสดง development samples/reserved-domain samples และไม่มี mock fallback. Search รองรับ `q`, `company`, `position`, `category`, `province`, `mode`, `days`, `compensation`, `page`; mode ใช้ `onsite`, `hybrid`, `work_from_home`. ค่าตอบแทนค้นจากข้อความจริง ไม่ตีความเป็นจำนวนเงิน/มีหรือไม่มีค่าตอบแทนอัตโนมัติ. รูปแบบองค์กรยังไม่มีใน Model จึง disabled พร้อมคำอธิบาย. เมนูค้นหา/ดูทั้งหมดเปิด `/jobs.html`; Student action เข้าค้นหาเดิม และ Guest ผ่าน `/login.html?next=student-job-search`; Role อื่นไม่ถูกส่งเข้า Student Workspace.

Index recommendations 7 ธันวาคม 2026: แสดงเฉพาะ 12 ตำแหน่งล่าสุดจากหน้าแรกของ Public Jobs API เดิม (`page=1`, API page size12, เรียง `published_at DESC, id ASC`); เมื่อมีน้อยกว่า12แสดงตามจำนวนจริง และข้อความสถานะนับเฉพาะรายการที่แสดง. ไม่มี Server-side Pagination UI/ข้อความจำนวนหน้า/เส้นคั่น/ข้อความช่วยเลื่อน รวมถึง CSS และ Listeners ที่เลิกใช้. Carousel/Previous/Next/Indicators ยังอิงรายการและพื้นที่จริง; ปุ่มดูทั้งหมดเปิด `/jobs.html` ซึ่งคง Pagination เดิม. Footer กลับใช้ Shared Padding18px โดยลบเฉพาะ Index override88px; ไม่แก้ Global Theme/Chatbot.

CSS จำกัดด้วย `.index-page` เพื่อไม่กระทบหน้าค้นหาที่โหลด `index.css` ร่วมกัน. คง Container1360px/Cardสูงสุด320px/1–4คอลัมน์/ความสูงตามเนื้อหา/long-text wrapping/Shared Tokens/Capacity Progress/Action alignment เดิม. ลูกศรแยกด้านข้างบน Desktop และใต้การ์ดบน Mobile ≤550px.

Index แสดงรับ 1/ว่าง 1 เป็น **เปิดรับสมัคร** แม้ Backend ส่ง `last_place`; กรณีอื่นคง Badge เดิม. ไม่แก้ Shared Card/Capacity Service/ข้อมูล API/Session/Workflow. Scoped Node VM/DOM regression รอบนี้ **272 assertions** และ read-only API/source delivery **12 assertions** ผ่าน (หน้าแรก12จากทั้งหมด59); ไม่ใช่หลักฐาน Browser Rendering. Latest ordering ยืนยันจาก Source Contract เพราะ Public payload ไม่มี `published_at` ให้เทียบ Runtime. **Responsive Rendering จริง/Button Alignment/Overflow/Chatbot overlap/Touch/Focus ที่ 1920/1440/1366/1024/768/390/320px: NOT VERIFIED** ตามข้อจำกัด Browser ใน Handoff; ผู้ใช้ตรวจรับขั้นสุดท้าย.

Index คง Loading/Empty/Error+Retry, stale-response guards, BFCache refresh, Search/Filter ไปหน้าค้นหา และ shared content-modal focus/scroll lifecycle เดิม. ไม่เปลี่ยน Chatbot/Unified Login/Google/Protected Student API/NLP/Models/Schema/Dependencies; **ไม่มี SQL ใหม่**. Reload Frontend เท่านั้น. รอบนี้ใช้ ad hoc frontend-only Node runner; Legacy QA ใน `backend/src/services/publicJobs.test.js` ยังมี assertion Retryหน้า3ซึ่งไม่ตรงกับ Indexหน้า1เสมอตาม Requirement ใหม่ จึงไม่รันรวม/ไม่แก้ Backend file ตามขอบเขตผู้ใช้. ผล QA/ข้อจำกัดและ Final Acceptance ล่าสุดอยู่ใน [Handoff](HANDOFF_fitm-intern.md); ยังไม่ถือเป็นผู้ใช้ตรวจรับ Pre-Week 4.

## Resume Builder — 6 ธันวาคม 2026

เข้า Resume Builder จาก Card **Resume ของคุณ** ในเมนูค้นหาสถานประกอบการ แทนเมนูแยกใน Student Sidebar: เลือก **อัปโหลด Resume PDF** เพื่อใช้ Upload/Preview/Download/Replace/Delete เดิม หรือ **สร้าง Resume เอง** เพื่อสร้างร่างใหม่/เปิด Dashboard และ Editor เดิม; ปุ่มกลับและการย้อนกลับจาก Builder คืนมาที่ Card Resume. การสลับตัวเลือก UI ไม่เปลี่ยนแหล่ง Matching; แถบสถานะแสดง PDF ที่อัปโหลดหรือชื่อ Builder/revision ที่เลือกจริง และคง confirmation/unsaved draft guards เดิม.

Builder รองรับหลาย Draft และ Classic v1. ร่างใหม่ Auto Fill ข้อมูลจริงจาก Profile อัตโนมัติ: ชื่อไทย/อังกฤษ รูป อีเมล โทรศัพท์ ที่อยู่ปัจจุบัน การศึกษา/GPA ที่มีจริง Technical/Language/Related Skills และ Training; ข้อมูลที่ไม่มีเว้นว่าง ไม่ทับ Draft เดิม. นำเข้าเพิ่มเติมได้พร้อมเลือกส่วนและยืนยันก่อนเขียนทับ. รูปใหม่เก็บชั่วคราวในร่าง/Preview และบันทึกด้วย API เดิมเมื่อกดบันทึก; เปิด Editor ไม่บันทึก DB หรือเลือก Matching. Workspace Desktop 45/55 และ Mobile สลับ Editor/Preview; Preview ว่างแสดง A4 และแยก validation/loading/error พร้อม debounce. คง Preview/Download/Duplicate/เลือก revision ด้วย confirmation, CAS และ immutable snapshot ใน `student_files`/Private Storage เดิม; บันทึก Draft ไม่เปลี่ยน Matching และลบฉบับที่เลือกใช้ fallback เดิม. ไม่เปลี่ยน Profile/คำร้อง; Preview/Export ใช้ PDF generator เดียวกัน (pdf-lib + fontkit/Noto Sans Thai และ PDF.js เดิม) โดยคง Layout/Typography ของ Classic v1.

**Source implemented; SQL activation / manual acceptance pending.** ผู้ใช้ยืนยันวันที่ 6 ธันวาคม 2026 ให้ใช้ `backend/resources/resume-templates/Resume.pdf` เป็น Visual Reference โดยตรง แทนชื่อ `classic-reference.pdf` ในข้อกำหนดก่อนหน้า; ปิด blocker เรื่องชื่อไฟล์แล้ว. Classic v1 วัดตำแหน่ง/ขนาดจากไฟล์นี้: margin ซ้ายประมาณ 34 pt, เนื้อหา 140 pt, photo 85.5×107.3 pt, ชื่อ 24 pt แยกสองบรรทัด, title ด้านขวา, body 10 pt/leading 15 pt, contact สองคอลัมน์ และเส้นแบ่งจากคอลัมน์เนื้อหาไปขอบขวา. ใช้ Noto Sans Thai จาก assets เดิมของโปรเจกต์พร้อม OFL license ที่คัดลอกเข้า Backend; ไม่เพิ่ม dependency. ใช้ weight emphasis และ Noto สำหรับตัวละตินแทน DMSans/PPNeueMachina ใน reference จึงยังรอผู้ใช้ตรวจ typography/Thai text extraction/pagination จริง. Runtime สร้าง PDF ใหม่จากข้อมูลนักศึกษา ไม่อ่าน/ฝังหน้า ข้อความ รูปถ่าย หรือ subset fonts จาก reference; ระบุ ignore path ของ `Resume.pdf` โดยตรงและคง wildcard เดิม.

ผู้ใช้ตรวจ/Apply SQL ใน `backend/src/db/migrations/` ตามลำดับ: `20261206_resume_builder_preflight.sql` → `20261206_resume_builder_forward.sql` → `20261206_resume_builder_postflight.sql` (PostgreSQL 16 / intern_system / public). เพิ่มเพียง `student_resumes`, owner/FK/JSON checks/CAS และ unique active selection; ขยาย permission allowlist เดิมโดยไม่ grant บัญชี. Docker ปฏิเสธสิทธิ์อ่าน Schema จึงยังไม่ตรวจเทียบฐานข้อมูลจริง และไม่ได้ Apply SQL.

API: `/api/student-resumes` สำหรับ Student เจ้าของ; `/api/admin/students/:studentId/resumes` สำหรับ Super Admin ผ่าน live RBAC เดิม. ทั้งสองรองรับ CRUD, `autofill`, `preview`, `:id/duplicate`, `:id/select`, `:id/preview`, `:id/download`, `:id/photo`. Super Admin ต้องมี `student-resumes.read` และ permission เฉพาะ `student-resumes.manage`, `student-resumes.select`, `student-resumes.delete`; คง development gate/นโยบายห้ามแก้สิทธิ์ตนเองและ audit actor จริง. ไม่เปิด Draft ให้ Teacher/Staff และไม่เพิ่มหน้า Admin ใหม่.

Backend/NLP ต้อง deploy คู่กัน: Builder ส่งเฉพาะ technical skills/desired title/About Me ของ snapshot ที่เลือกผ่าน optional `candidate.resume_structured` ใน `job-matching.v2`; ไม่สกัด PDF ซ้ำและไม่เปลี่ยนสูตร/normalization/calibration. External Resume upload ยังใช้ระบบเดิม; แทน Builder ที่ใช้อยู่ต้องยืนยัน current source token.

คำสั่งสำหรับผู้ใช้รันเองจาก repository root (Codex ไม่ได้ติดตั้ง/Build/Deploy):

```powershell
npm --prefix backend install
npm --prefix frontend install
docker compose build backend frontend nlp-service
docker compose up -d --force-recreate backend frontend nlp-service
```

หาก Compose ใช้ anonymous `node_modules` volume เดิมที่ยังไม่มี dependencies ให้ผู้ใช้อัปเดตด้วย `docker compose exec backend npm install` และ `docker compose exec frontend npm install` แล้ว restart ทั้งสอง service. Local NLP ที่ไม่ใช้ Docker: `python -m pip install -r nlp-service/requirements.txt`. Local E5 provisioning ใช้แนวทางใน [NLP README](nlp-service/README.md); รอบนี้ไม่ดาวน์โหลด/ติดตั้ง model. Dependency/lockfile และ model provisioning ที่ค้างจากงานเดิมยังต้องตรวจโดยผู้ใช้; ไม่เพิ่ม dependency ใหม่ในงาน Builder. **Tests: NOT RUN — USER-OWNED TESTING.**

## Week 4 — F06 Annual Schedule / SQL Activated — 12 ธันวาคม 2026

ต่อยอด Calendar เดิมเป็นกำหนดการประจำปี: Staff เปิด `#activities` เพื่อดูตารางรายปี (มุมมองหลัก), จัดการกลุ่มประจำปีแบบ Dynamic, เลือกหลายกลุ่ม/ทุกกลุ่มจริง, สร้างหรือแก้ไขกิจกรรมผ่าน Shared Modal พร้อม All-day และตัวเลือกเผยแพร่บน Index. ปีการศึกษาเลือกจากข้อมูลจริงหรือสร้างผ่านกลุ่มประจำปี ไม่คำนวณจากวันที่และไม่ผูก semester. เผยแพร่กิจกรรม Annual ต้องมีปีและอย่างน้อยหนึ่งกลุ่ม; กิจกรรมเดิมที่ยังไม่มีปีคง Legacy โดยไม่ Backfill. รายเดือน/รายการ, Draft/Publish/Cancel พร้อมเหตุผล, Dirty/Busy Guard, Version Guard, Duplicate Guard, Idempotency และ Audit เดิมยังอยู่. หลังบันทึกเปิดปีของกิจกรรมและรายละเอียดอัตโนมัติ. All-day เก็บ Bangkok midnight/exclusive end และแสดงวันสิ้นสุดแบบ inclusive ภาษาไทย/พ.ศ.

Student Dashboard และ Index ใช้ Shared Read-only Renderer เป็นตารางเอกสารภาควิชา: หัวเรื่อง/ภาควิชากึ่งกลาง, หัวตารางสองระดับ, วันที่20% และคอลัมน์กลุ่มแบ่งพื้นที่ที่เหลือ. หัวกลุ่มเลือกเหลือง/ฟ้า/มาตรฐาน (ฟอร์มกลุ่มใหม่ตั้งปี4เหลือง ปี3ฟ้า), ช่องว่างเทาอ่อน, ช่วงสอบเขียวอ่อน, ช่วงฝึกงานเหลืองอ่อน. สีเป็นตัวเลือกจำกัด ไม่รับ HTML/CSS. ไม่มีปุ่มจัดการหรือ Header Refresh; คงตัวเลือกปี/Loading/Empty/Error Retry และเลื่อนแนวนอนเฉพาะตาราง. Student แสดงหลัง S06 โดยใช้ข้อมูลสาธารณะชุดเดียวกับ Index; Dedicated Student Calendar รักษา API/Navigation/Eligibility เดิม. Jobs/Carousel/Auth ไม่เปลี่ยน.

Staff กำหนด **ลำดับแถวตามเอกสาร** ได้ใน Activity Modal; เว้นว่างใช้วันที่เดิม กิจกรรมเลขแถวเดียวกันวางข้างกันเมื่อคอลัมน์ไม่ทับกัน หากทับกันแยกบรรทัดเพื่อไม่ซ่อนข้อมูล. วันที่ต่างกันในแถวเดียวแสดงช่วงของแต่ละกิจกรรมทั้งในช่องวันที่และกิจกรรม ไม่รวมเป็นช่วงใหม่. **คอลัมน์แสดงผล/Colspan แยกจาก Target Groups**: เปิดตัวเลือกกำหนดคอลัมน์แล้วเลือกกลุ่มสำหรับจัดตารางโดยไม่เปลี่ยน Target/สิทธิ์; คอลัมน์ติดกันรวมเซลล์ คอลัมน์ไม่ติดกันเชื่อมกลับกิจกรรมเดียวกัน. สีเน้น/เลขแถว/คอลัมน์/รูปแบบข้อความเก็บใน `schedule_presentation` ผ่าน Version/Audit เดิม. เลือกข้อความรายละเอียดแล้วใช้ปุ่มตัวหนา/เอียง/แดง หรือพิมพ์ `**ตัวหนา**`, `*ตัวเอียง*`, `[[red]]สำคัญ[[/red]]` ในโหมดจัดรูปแบบ; HTML/CSS/Marks ที่ไม่รองรับแสดงเป็นข้อความ ไม่ใช้ HTML injection. ไม่มี Seed/Hardcoded กิจกรรมหรือรุ่น. ไฟล์ภาพอ้างอิงไม่พบในไฟล์แนบที่เข้าถึงได้รอบนี้ จึงยังไม่ยืนยันความตรงภาพต้นฉบับ.

API เพิ่ม `GET /api/coop-activities/{staff,student}/schedule`, Staff `POST /api/coop-activities/staff/groups` / `PUT /api/coop-activities/staff/groups/:id` และ anonymous `GET /api/public/coop-activities/schedule`. Public คืนเฉพาะ `published`/`canceled` ที่ `published_at` มีค่าและ `show_on_index=true`, ปีที่มีข้อมูลเผยแพร่จริง และ Explicit Allowlist; ไม่คืน Draft/Internal Notes/Staff IDs/History/Meeting URL. Legacy ไม่เปิดสาธารณะอัตโนมัติ. Student ไม่มี Staff Actions/Notes/History และไม่คาดเดารุ่นจากรหัสนักศึกษา.

**SQL ACTIVATED — VERIFIED BY USER-PROVIDED PGADMIN EVIDENCE — 12 ธันวาคม 2026:** ผู้ใช้ยืนยัน [Preflight](backend/src/db/migrations/20261210_coop_activity_annual_preflight.sql) → [Forward](backend/src/db/migrations/20261210_coop_activity_annual_forward.sql) SUCCESS → [Postflight](backend/src/db/migrations/20261210_coop_activity_annual_postflight.sql) บน `intern_system`, PostgreSQL **16.15**, Source baseline **67a62b1**: `annual_column_count=15`, `annual_validated_constraints=10`, `annual_indexes_ready=true`, `annual_keys_ready=true`, `total_activities=0`, `total_history=0`, `preserved_legacy_without_year=0`; Activity/Historyคงจำนวน0จากPreflight. แทนสถานะ Pending SQL และเกณฑ์13columns/8constraintsของรอบก่อน; **ไม่ Apply Forward ซ้ำ**. เป็นผล Activationจากผู้ใช้ ไม่ใช่ผล Codex Live Catalog หรือ Runtime Acceptance. Activityมี `academic_year`, `is_all_day`, `show_on_index`, `schedule_presentation`; Groupมี `header_tone` พร้อม Allowlist CHECKs/Composite Same-year FKs/Indexesเดิม. Runtime readinessนับ Activity columns4 ต่างจากPostflightที่รวม15. ไม่มี Seed/Backfill/แก้ History เดิม.

F06 fixture ใน `backend/test/week4Documents.test.js` ปรับตาม Annual contractแล้ว: readiness/advisory queriesแยกกัน, in-memory Group/Target/reload, immutable snapshots, creation retry, Annual Publish validation และ Cross-year guards; คง Assertionsเดิมและ Month/List fixture. **Tests: NOT RUN — USER-OWNED TESTING. Runtime verification and user acceptance remain pending.** SQL Activationไม่ยืนยันว่า Backend/Frontendที่เปิดอยู่ใช้Sourceนี้แล้ว; Deployment/RestartและActualRoles/Privacy/CAS/Spans/RichText/DateBoundaries/Responsiveยังรอผู้ใช้. ไม่แก้หรือรันSQL/Docker/ProductionCodeในงานFixtureนี้; ผลStatic/SyntaxและManual Checklistอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

### F06 Activity Management — 12 ธันวาคม 2026

Staff `#activities` เพิ่ม “เพิ่มหลายกิจกรรม”, “คัดลอกกิจกรรม”, “ดูตัวอย่างปฏิทิน” และปี/กลุ่มที่เลือก. Create/Edit แบ่งข้อมูลกิจกรรม → กลุ่มแบบ Cards → รายละเอียดพร้อม Live Safe Rich Text → Advanced ที่พับไว้ → การเผยแพร่ พร้อม Sticky Actions และ Shared Dirty/Confirmation/Focus Guards เดิม. สำเนาเป็นฟอร์มใหม่ที่ยังไม่บันทึก ใช้ creation key ใหม่ ไม่คัดลอก ID/version/status/history/Public visibility; ชื่อและช่วงวันที่ซ้ำยังถูก Backend ปฏิเสธตามกฎเดิม.

Batch Editor รับชื่อ/วันเริ่ม-สิ้นสุด inclusive/กลุ่ม/type/tone/description/row order. ตรวจทุกแถวก่อนส่งและแสดง error ต่อแถว; ส่งผ่าน creation API เดิมทีละรายการ **ไม่ใช่ atomic batch**. บันทึกเฉพาะร่างและปิด Index เสมอ. รายการที่ส่งแล้วล็อกข้อมูล/key; Retry ในหน้าต่างเดิมส่งเฉพาะรายการที่ยังไม่สำเร็จด้วย payload เดิม ไม่ส่งสำเร็จซ้ำ. ปิดหน้าต่างหลัง failure อาจเสียข้อมูล Retry ในหน่วยความจำ จึงควรตรวจผลจริงก่อนเริ่มใหม่; server duplicate guardยังอยู่. Preview ทั้งรายกิจกรรม/Batch/ทั้งปีใช้ Annual Renderer เดิมและไม่เขียน DB พร้อมตัด internal notes/actor/creation metadataออก.

[ชุดอ้างอิง 2569](docs/reference/f06-calendar-2569.json) มี19กิจกรรม/18เลขแถวจากข้อความผู้ใช้ โดยแถว15มี2ช่วงวัน. ไม่มีภาพใน attachmentจึงยังไม่ยืนยันคอลัมน์/merged cells/กลุ่มเป้าหมาย/cohort_year และ **ready_for_import=false**; ไม่ใช่ Seed/API payloadและไม่ถูกโหลดเข้าระบบอัตโนมัติ. สีและประเภทที่เสนอแยกไว้ให้ Review ไม่เป็นค่าเริ่มต้นของแอป.

**Super Admin management BLOCKED:** Models/History/FKsเดิมผูก Staff; Adminยังอ่านได้แต่ไม่เปิด write หรือปลอมstaff ID. [ข้อเสนอ Migration Actor](docs/database/F06_ACTIVITY_ADMIN_ACTOR_MIGRATION_PROPOSAL.md) ระบุ typed Admin/Staff references, exactly-one CHECKs, group audit และ activation checks; ยังไม่มี executable SQL/DB change. Staffยังใช้RBAC/ข้อมูล/APIเดิม; Student Calendarตามย่อหน้าถัดไปและ Public visibilityคงเดิม. **Tests: NOT RUN — USER-OWNED TESTING.** ผู้ใช้รันเองจาก root: `node .\backend\test\week4Documents.test.js`; Browser/PG concurrency/Acceptance pending.

### F06 Calendar ที่ต่อยอดและรักษาไว้

**Student Calendar — 12 ธันวาคม 2026:** หน้า `#panel-activities` ใช้ Annual Schedule แบบอ่านอย่างเดียว ไม่มีตัวกรองปี/ค้นหา/ประเภท/สถานะ/รูปแบบ/ปุ่มค้นหา. ผู้ใช้ยืนยันให้ใช้ปีจาก `coop.request_period` ผ่าน Student prerequisite-catalog API เดิม แล้วส่ง `academic_year` ให้ Student schedule API โดยตรง; ไม่มีรอบให้แสดงข้อความและ Retry ไม่เลือกปีสูงสุดหรือปีเก่าแทน. คง Annual Renderer/กลุ่ม/สี/ข้อความ/Spans/Cancelled/Inclusive Bangkok dates และรายละเอียด/ลิงก์ประชุมเดิม; ใช้ White Card/Blue Header และ CSS เฉพาะ Calendar. แทนพฤติกรรม Month/List ของ Student ในคำอธิบายเดิมด้านล่าง; Staff Month/List/Annual, Student request-page Public widget และ Public Index คงเดิม. **Tests: NOT RUN — USER-OWNED TESTING; Browser/User Acceptance pending.** ผล isolated235PASSจากผู้ใช้เกิดก่อน redesign นี้ ไม่ใช่ผลรุ่นใหม่. Super Admin ปัจจุบันอ่านกิจกรรมได้ แต่การจัดการยังรอรองรับ actual Admin actor/history เป็นงานแยก ไม่เปลี่ยน RBAC ในรอบนี้.

Staff เปิด `#activities` ใน Department Staff Dashboard; Student ที่ผ่าน eligibility เดิมเปิดเมนู “ปฏิทินกิจกรรม” / `#panel-activities` ใน Student Dashboard ได้แล้ว โดย Mount หลังผ่าน Navigation/Session Guard และใช้ Student API เดิมเท่านั้น. ทั้งสองมุมมองมีเดือน/รายการ, Previous/Next/วันนี้, Today Highlight, ค้นหา/ประเภท/สถานะ, เวลาเริ่ม+ชื่อในช่องวัน, รายละเอียด/ลิงก์ประชุม และ Error Retry โดยไม่มี Header Refresh. ใช้ข้อมูล API จริง/Asia-Bangkok/+07:00, Calendar Scroller อยู่ภายใน Card และ Shared Tokens/44px/14px/radius8px.

ฟอร์ม Staff ใช้ Shared Modal เดิม แยกยกเลิก/บันทึกร่าง/เผยแพร่; Published แก้ไขได้แต่ย้อน Draft ไม่ได้. ตรวจ required/date range/https/reason พร้อม Dirty/Busy Guard และ Confirmation. Mutation ใช้ creation key/version เดิม ไม่ Hard Delete; หลังสำเร็จเปิดปีการศึกษา/รายละเอียดกิจกรรมและล้างตัวกรองที่อาจซ่อนรายการ. Conflict/Error ไม่เขียนทับร่าง; ปิดฟอร์มก่อน Retry รายละเอียดล่าสุด. Staff เห็น Internal Notes/History; Student อ่านเฉพาะ Published และ Canceled ที่เคยเผยแพร่ ไม่มี form/mutation/notes/history. คง Retry การตรวจบัญชี Staff, Single Mount/Session cleanup. Legacy Week4 month-navigation fixture ปรับ Stubs ให้เข้ากับ Annual Mount และเลือก Month ก่อนตรวจ navigation; ไม่ใช่ Coverage ของ Annual/Shared Modal และไม่ได้รันในงานนี้.

## S06 Student Document Cards — 10 ธันวาคม 2026

ส่วน “ติดตามคำร้องและเอกสาร” ของนักศึกษาใช้ `mountCoopDocumentStatus()` ใน `coopDocumentStatus.js` ผ่าน `student_coop.js` ทั้ง `coopCurrentDocuments` และ `coopDetailDocuments`; `renderTrackingSummary()` เป็นสรุปจำนวนฝั่งเจ้าหน้าที่ ไม่ใช่การ์ดนี้. มุมมองนักศึกษาแสดง Document Icon/Status Badge/วันที่อัปเดต/helper และปุ่มดูตัวอย่าง/ดาวน์โหลดตลอดเวลา โดย Disabled จริงเมื่อไม่มีเอกสาร/Draft/Cancelled/ยังไม่พร้อม. Generated เปิดผ่าน `getMyCoopDocumentContent` และ Student API เดิมพร้อม version เท่านั้น ไม่เปิด Draft ภายในเจ้าหน้าที่. ประวัติที่ API เดิมคืนในรายละเอียดคำร้องยังเปิดเฉพาะ revision Generated และคงป้าย/ชื่อไฟล์ historical; ปุ่มดูประวัติแสดงเมื่อมีข้อมูล. ใช้ Shared Buttons/Tokens เดิม, loading/ป้องกันกดซ้ำ และคืน disabled state ตาม availability หลังโหลด; Desktop2/Mobile1 คอลัมน์. คงข้อความเอกสารตัวอย่าง HTML ไม่ใช่หนังสือทางการ. Deploy/Reload Frontend เท่านั้น ไม่มี Backend/SQL ใหม่. **Tests: NOT RUN — USER-OWNED TESTING**; Runtime/Visual/Download จริงรอผู้ใช้ตาม [Current Handoff](HANDOFF_fitm-intern.md).

Preview/Download ใช้ได้จากการ์ดบน Student Dashboard โดยตรง ไม่ต้องเปิด Modal รายละเอียดก่อน; Preview เปิดใน S06 เดิมและเลื่อน/focus หลังปลด loading. ส่วนเพิ่ม Staff Cards และ Staff Draft Download จากงานผิด Workspace ถูกคืนเฉพาะ Diff แล้วตามคำสั่งแก้ขอบเขตวันที่ 10 ธันวาคม 2026 โดยรักษางาน Staff เดิม; ไม่มี Pending Decision สำหรับการถอดส่วนนี้แล้ว.

## Week 4 — UX/UI Refinement / User Acceptance Pending — 7 ธันวาคม 2026

ขอบเขต S06/F01/F02/F03/F06 ตามคำสั่งผู้ใช้รอบนี้; F06 อยู่ Week4 ตาม Live Tracker ที่ผู้ใช้ยืนยัน แทนตำแหน่ง Week8 ใน Tracker Repository เดิม โดยไม่แก้ Tracker. Student อ่านสถานะ/Preview/Download ผ่าน Ownership เดิม; Staff ติดตามคำร้องและหนังสือพร้อม Search/ปีการศึกษา/ภาคเรียน/สาขา/สถานะ/จำนวนสรุป/Pagination. ปีและภาคเรียนใช้ Association ของคำร้องและตัวเลือกจาก CoopAcademicPeriod จริง; Legacy แสดงและกรอง “ไม่ระบุรอบ” โดยไม่ผูกรอบย้อนหลัง เปลี่ยนตัวกรอง/ล้างตัวกรองกลับหน้าแรก.

หนังสือส่งตัวตรวจ Cooperation Document ID+Revision, ผลตอบรับ accepted+Response Version และ Content Hash ตลอด Eligibility/Create/Edit/Preview/Generate/Regenerate. หากหนังสือขอความอนุเคราะห์เปลี่ยนฉบับ ต้องให้ Staff บันทึกผลตอบรับจริงสำหรับฉบับล่าสุดพร้อมเหตุผล/ประวัติ ไม่ปรับ Binding เดิมอัตโนมัติ. UI ส่ง ID/Version ที่กำลังยืนยันอย่างชัดเจน; Backend ตรวจซ้ำใน Transaction/Lock เดิม.

Recovery: หากมีร่างหรือฉบับส่งตัว generated ให้เลือก **ยกเลิกฉบับเดิมเพื่อแก้ผลตอบรับ** → ยืนยันพร้อมเหตุผล → บันทึกผลตอบรับจริงล่าสุด → สร้างร่างใหม่. สถานะ cancelled และ Revision action cancel เก็บ Actor/เวลา/เหตุผล/Version พร้อม Snapshot/Hash เดิม; ไม่ลบเอกสารหรือประวัติ. ร่างใหม่ใช้ Document ID เดิมและ Version เพิ่มต่อเนื่อง; ฉบับย้อนหลังอ่านอย่างเดียวและชื่อดาวน์โหลดขึ้นต้น historical-. คง Staff RBAC/Super Admin write guard, official:false และ Mockup Watermark ไม่ถือเป็นการออกหนังสือทางการ.

หนังสือใหม่ใช้ Template mockup-a4-v3 แยก **ที่อยู่สำหรับส่งหนังสือ** จาก Request Snapshot กับ **สถานที่ปฏิบัติงานจริง** จาก CoopWorkLocation ที่ผูก Student+คำร้องเดียวกัน. Capture ที่อยู่จริงเมื่อสร้างเอกสารแต่ละฉบับใหม่; ร่างที่บันทึกแล้วและ HTML ย้อนหลังไม่ถูก Auto-fill ทับ. ข้อมูลขาดใช้ Manual Fields เดิม ไม่แทนด้วยสำนักงานใหญ่; หนังสือเก่าที่ไม่มี Work Location ยังใช้หลักฐานเดิมได้. Staff Overview ส่ง Bangkok +07:00 ระดับวินาที ไม่มี Fraction; Calendar Form ยังคงระดับนาทีและ Backend Validator เดิม.

**SQL ACTIVATED — USER EVIDENCE (7 ธันวาคม 2026):** ผู้ใช้รันผ่าน pgAdmin และ Restart Backend แล้ว: database_name=intern_system, validated_constraints=4, reason_column=true, version_guard=true, total_documents=0, total_revisions=0. เป็นหลักฐานผู้ใช้ ไม่ใช่ผลตรวจฐานจริงโดย Codex. รอบนี้ Synchronize Forward SQL และ Model-driven Integrity ให้ coop_document_revisions_action_check คง version >= 1 ร่วมกับ Action Allowlist; Postflight เพิ่ม Version Guard และผลสรุป readiness ตาม Contract นี้. SQL เดิมเป็น Source อ้างอิงของ Schema ที่ Activate แล้ว **ไม่ต้อง Apply ซ้ำ**. ห้าม Backup/Dump/Reset หรือเปลี่ยนข้อมูลจริงในงานรอบนี้; ไม่รัน db:init/reset/legacy017/021. Source Initialization ใช้ Constraint เดียวกัน ไม่ย้อนกลับเป็นนิยามที่ไม่มี Version Guard.

UX/UI รอบนี้: หน้า **จัดการคำร้องสหกิจศึกษา** เรียง Header → Summary5รายการจาก Backend → Tabs รายการคำร้อง/เอกสารนักศึกษา/C04. แต่ละโมดูล Mount ครั้งเดียว เก็บ Filter State, โหลดคิวอัตโนมัติเมื่อเข้า Tab และรองรับ Arrow/Home/End/aria-selected; C04 ยังอ่านอย่างเดียวตามสิทธิ์. Tabคำร้องรวม Search+ปี/ภาคเรียน/Legacy/สาขา/สถานะไว้ใน Filter Card เดียว พร้อมจำนวนผล/Loading/Empty/Error+Retry; แยกรอบการศึกษาในตารางและจัด Detail เป็นกลุ่มข้อมูล. F03 รวม Filter, จัด Request Summary, Editor/Preview สองคอลัมน์เมื่อพื้นที่พอ, ผลตอบรับ/Recovery/Historyตามลำดับ พร้อม Semantic Badges และ Action Hierarchy. Calendarย้ายสร้างกิจกรรมเข้าHeader เพิ่มPrevious/NextMonthและBadge; Student Trackingแยกสถานะคำร้องจากหนังสือและระบุCancelled/Historicalชัดเจน. ใช้ Scoped CSS/Shared Tokens/44px controls/Local table-calendar scrollers ไม่แก้Navbar/Sidebar/Branding/GlobalTheme/Mockup Template/Backend Business Logic.

Activation รอบนี้: Deploy/Reload Frontend; Backend ที่ผู้ใช้ Restart แล้วใช้ต่อได้ **ไม่มี SQL ใหม่ที่ต้อง Apply**. การแก้ Integrity เป็น Source Synchronization สำหรับ Initializer เดิม ไม่ใช่คำสั่งให้รัน Initializer บนฐานที่ Activate แล้ว.

Staff Button Consistency — เพิ่มเติม 7 ธันวาคม 2026: ใช้ Shared Button Contract แบบ scoped ใน staff_documents.css ครอบคลุม Request/C04/Documents/CO-09/Calendar/Shared Modals; Primary/Secondary/Neutral/Success/Danger Outline/Danger Solid/Disabled ใช้ Tokens เดิม, 44px/14px/600/radius8px/padding16px/icons16px/gap8px พร้อม Hover/Active/Focus-visible/Disabled. ลบ overrides ที่ซ้ำรายหน้า ปุ่มไม่ stretch; คง Tabs/Event colors และ Calendar Error Retry (ไม่มี Refresh). CSS parse2/Static contract+specificity41 assertions ผ่าน; Browser Rendering NOT VERIFIED ตาม policy เดิม. Reload/Deploy Frontend เท่านั้น ไม่มี JS/Backend/DB/Global Theme changes; รายละเอียด [Current Handoff](HANDOFF_fitm-intern.md).

ประวัติรอบก่อน — Final Staff UX/UI Polish — 7 ธันวาคม 2026: Calendar ใช้ White Card/Toolbar เดือนปี พ.ศ./ปุ่มวันนี้ Bangkok/Highlight Today/Weekend/Status Legend และ Empty State; เก็บวันและ API Gregorian เดิม. ถอด Refresh ของ Calendar/Overview และ Criteria Header ฝั่ง Staff พร้อม refs/listeners; คง Error Retry, Conflict Recovery และ autoload/post-save reload เดิม. Breadcrumb/44px controls/Primary Outline actions สม่ำเสมอ; Document Banner เพิ่ม Warning Icon/ขอบอ่อนและ Semantic Badges; CO-09 จำกัด Search 520px และแสดงจำนวนผลจริงต่อหน้า (API ไม่มี Total). Scoped QA **89 assertions PASS** จาก DOM/literal fixtures, JS syntax5/CSS parse2/HTML233 IDs/UTF-8/Diff; ไม่รัน Full Suite/Backend Audit. **Browser/Responsive Rendering: NOT VERIFIED** ตาม policy เดิมและไม่เปิดซ้ำ. Activation: Reload/Deploy Frontend เท่านั้น ไม่มี SQL/Backup/Dump/Backend restart. ดู [Current Handoff](HANDOFF_fitm-intern.md); Manual Acceptance รอผู้ใช้.

ประวัติรอบก่อน — Staff Final Polish (7 ธันวาคม 2026): ถอดHeader Refreshของคำร้อง/C04/จัดการเอกสารและHeader Load/RetryของStaff CO-09 พร้อมListeners/DOM refs. คิวโหลดเมื่อเปิดหน้า/กลับเข้าSectionหรือTabตามบริบท และหลังMutationสำเร็จ; คงSearchและRetryเฉพาะAPIError. C04ใช้PermissionStateจากBackendเมื่อไม่มีสิทธิ์ ไม่สร้างEmptyTable/Pager; กรณีค้นหาไม่พบวางข้อความในTableRow. Table Cardsพื้นขาว/ActiveTabUnderline/CompactSummary/SharedFieldsและBadges; F03 Filterสองแถวเมื่อพื้นที่พอและPaginationในCardด้านขวาล่าง. Paginationซ่อนเมื่อไม่มีข้อมูลหรือมีหน้าเดียว โดยคงServer-side Queryเดิม. Staff CO-09ใช้DataTableจากข้อมูลจริงและSharedDetailModalพร้อมDirty/Busy/Conflict/NestedConfirmation/SessionGuard; ปุ่มโหลดรายละเอียดในModalยังคงไว้สำหรับConflictRecovery. ไม่แก้Backend/API/RBAC/DB/SQL/C04BusinessLogic/CO-09Workflow/GlobalTheme.

ประวัติ QA ของรอบ Staff Final Polish ก่อนหน้า (ไม่ใช่ผลตรวจล่าสุด): 204isolated+25HTTP เป็นประวัติ; รันเฉพาะDOM/Event QA **62assertions PASS**: Request/Document41และC04/StaffCO-09อีก21 ผ่านLiteral API Fixtures ไม่มีBackendService/DBMutation. อัปเดตเฉพาะUIAssertionsในweek4Documents.test.jsให้ตรงRefreshRemoval/AutoLoad/Pagination และใช้ad hoc runnerเลือกเฉพาะfrontendส่วนที่แก้; **ไม่รันFullSuite/BackendAudit**. SyntaxJS5/CSSParse1/HTML234UniqueIDs+HeaderRemoval+PaginationCard/UTF-8/Diffตรวจแล้ว. **Browser/Responsive1920/1440/1366/1024/768/390/320: NOT VERIFIED** ตามPolicyเดิม; ภาพRuntime3ภาพไม่ปรากฏในข้อความที่ได้รับ จึงไม่อ้างว่าเทียบภาพหรือVisualผ่าน. Activation: Reload/DeployFrontendเท่านั้น ไม่มีSQL/Backup/Dump/BackendRestartเพิ่มเติม. รายการไฟล์และข้อจำกัดอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md); Manual AcceptanceยังPENDING USER RESULTS.

## CO-03-1 PDF Documents — 4 ธันวาคม 2026

เพิ่มโมดูลเอกสารยินยอมผู้ปกครองในเมนูคำร้อง Student เดิม: เปิด actual university PDF ผ่าน PDF.js → Auto Fill จากข้อมูลจริง/กรอก overlay → Backend pdf-lib + fontkit ฝังฟอนต์ไทยและบันทึก Filled PDF → เปิด saved bytes → ผู้ปกครองวาดและยืนยันเจตนา → Signed PDF revision ใหม่. ไม่สร้าง HTML-to-PDF ไม่เปลี่ยนเนื้อหาทางการ ไม่สร้าง document approval หรือ consent gate และไม่เปลี่ยน Week3 workflow.

Runtime Template: `backend/resources/pdf-templates/IT-FITM-CO-03-1.v1.pdf` คัดลอก bytes จาก Source ใน docs/requirements โดย SHA-256 ตรงกัน `e7a1c9f783f2392c22416c78eb7b0b36855ee3914fc34626ac58b68a2a0bb2bd`. ใช้ private STORAGE_ROOT/Compose volume เดิม; ไม่เปิด public static. เอกสาร/metadata/history เก็บแยก Student UUID พร้อม immutable revisions/hash/operation guards. ลายเซ็นมีสถานะ **บันทึกภาพแล้ว แต่ยังไม่ยืนยันตัวตนผู้ปกครอง** ไม่ใช่ certificate signature.

Staff ค้นหา/อ่านเอกสารในหน้าคำร้องเดิม รวมผู้ที่ยังไม่ยื่นคำร้อง; Class Advisor อ่านผ่าน Student Detail เมื่อ advisor_teacher_id ตรงจริง; Super Admin Student Detail ต้อง explicit `student-consent-documents.read` และ live membership เดิม. ทุก preview/download ตรวจ Backend scope; ทั้งสามบทบาทอ่านอย่างเดียว. API base `/api/student-documents` ไม่เปิด Prepared Admin Approval.

**Source implemented / Dependencies + lockfiles pending / SQL activation required / Manual acceptance pending.** ประกาศ `pdf-lib1.17.1`, `@pdf-lib/fontkit1.1.1`, `pdfjs-dist5.4.296`, `signature_pad5.0.4`; npm ติดตั้งไม่สำเร็จเพราะ offline cache ไม่มี package จึงยังไม่อัปเดต lockfiles. Docker อ่าน Schema ถูกปฏิเสธ; ไม่ข้ามสิทธิ์. จัดทำ SQL ใหม่ `20261204_student_consent_{preflight,forward,postflight}.sql` ให้ผู้ใช้ตรวจ/Apply เอง; ห้ามแก้/Reapply C04 SQL6ไฟล์. ขั้นตอนติดตั้ง/SQL/Auto Fill mapping/23กลุ่มตรวจรับอยู่ใน [PDF Manual Acceptance](docs/testing/STUDENT_CONSENT_PDF_MANUAL_ACCEPTANCE.md). **Tests: NOT RUN — USER-OWNED TESTING.**

## Week 3 — Final Bug Fix — 7 ธันวาคม 2026

แก้ Scroll Lock หลังยื่น/ปิดคำร้องโดยคืน `has-app-modal`/Overflow ตาม Modal ที่ยังเปิดอยู่ ไม่ Reload หน้า. ฟอร์มไม่แสดงกล่อง incomplete/pending ซ้ำตาราง; คง Badge/Footer/Confirmation และ `can_submit`. ผู้ใช้ยืนยันในคำขอวันที่ 7 ธันวาคมว่ายื่น pending_grades สำเร็จแล้ว จึงไม่เปลี่ยน Submission/Approval Policy.

รายละเอียดคำร้อง Student ใช้ข้อมูลนักศึกษา/สถานประกอบการ 2 คอลัมน์ (Mobile 1) และ Neutral Eligibility Summary พร้อม Badge/ตารางขั้นต่ำ–เกรดวันยื่น–ล่าสุด/Grade Update History เดิม. Admin รายการคำร้องใช้ Search/Status Filter ฝั่ง Backend เดิมที่ขยายเฉพาะ query, Student Name/Code แยกบรรทัด, Status Badge และ Pagination จากจำนวนจริง โดยไม่เพิ่มสิทธิ์อนุมัติ. CO-09 แยก PDF/Overleaf 50:50 เต็มพื้นที่ แก้ชื่อ CSS ชนกับ Card เอกสาร ไม่เปลี่ยน Upload/URL API หรือเกณฑ์ PDF10MB.

สถานที่ปฏิบัติงานใช้ค่าที่นักศึกษาบันทึกไว้ก่อนเสมอ; เมื่อไม่มีข้อมูลและมีรอบอนุมัติที่ระบุได้ชัดเจน Backend ส่งค่าเริ่มต้นจาก Company ที่ผูกกับคำร้อง ให้แก้ไขช่องทั้งหมดได้ผ่าน Address Dropdown เดิม. ไม่เติมทับร่าง ไม่เขียน Company และคง Save/Confirmation/Link รอบเดิม. Company Model ปัจจุบันมีบ้านเลขที่/หมู่/จังหวัด/อำเภอ/ตำบล; ซอย/ถนน/ไปรษณีย์ไม่มีใน Contract นี้ จึงเว้นว่างให้กรอก ไม่แยกจากข้อความหรือสร้างขึ้นเอง. คำร้องไม่มี Company ที่อ่านได้ใช้ที่อยู่ Snapshot เดิมแบบข้อความ.

**Activation:** Restart backend และ reload/deploy Frontend; ไม่มี SQL/Schema/Dependency ใหม่. **QA:** กฎ can_submit 10 กรณี, Scroll Cleanup 4 สถานะ และ Work Location Projection 4 กรณีผ่านแบบ isolated/synthetic ไม่มี API/DB จริง; Admin Filter/Projection/Invalid Status ผ่านแบบ isolated. Syntax/CSS/HTML/UTF-8/Diff ตรวจเฉพาะไฟล์แก้. Browser QA พยายามแล้วแต่ Debugging Endpoint ใช้งานไม่ได้; Layout/Mouse Scroll/Save-Reload/Session-RBAC กับบัญชีจริงยัง **NOT VERIFIED / PENDING USER ACCEPTANCE**. ยังไม่ประกาศ Week 3 Complete; รายละเอียดใน [Handoff](HANDOFF_fitm-intern.md).

## C04/S05 — ยื่นคำร้องระหว่างรอเกรดและ UX/UI — 6 ธันวาคม 2026

**Source complete / Manual Acceptance: PENDING USER RESULTS.** นโยบายนี้แทนข้อกำหนดเดิมที่ต้องผ่านรายวิชาครบก่อนยื่น: Backend derive `can_submit` จากกฎกลาง อนุญาต `eligible`/`pending_grades` เมื่อ GPAX **มากกว่า** threshold (`>`) และทุกวิชามีเกรดจริงผ่านขั้นต่ำ หรือเลือก **กำลังศึกษา** ชัดเจนพร้อมเกรด `null`. Failed/F/ต่ำกว่าขั้นต่ำ, Missing/Unselected/Invalid, GPAX ไม่ผ่าน/ไม่มี, ภาคหรือเกณฑ์ไม่พร้อมยัง Block. Frontend ใช้ผล Backend ล่าสุดร่วมกับ Validation ฟอร์มเดิม ไม่สร้างสูตรอีกชุด.

Staff/Admin ใช้ตารางชุดเกณฑ์เดิม: **จัดการรายวิชา → แก้ไข → เมนูสามจุด** (เปิด/ปิด ประวัติ เก็บถาวร) พร้อม Keyboard/Focus/Confirmation; เมนูอยู่บน Body ไม่ถูกตารางตัด. Scoped CSS แยกจากกฎ Teacher 7 คอลัมน์/ปุ่มเต็มแถว และแสดงแถวซ้อนเมื่อพื้นที่ Workspace แคบ. ไม่เพิ่ม Legacy UI หรือตัวเลือกภาค/ชุดเกณฑ์แบบ Dropdown.

Student เห็นภาค/หลักสูตร/GPAX/เกณฑ์แบบ Read-only พร้อมผลตรวจ GPAX, ชื่อวิชาหลัก/รหัสรอง, เกรดขั้นต่ำ, Dropdown เดียวรวมกำลังศึกษา และ Badge ตามผลจริง. Footer เดียวอยู่นอกพื้นที่ Scroll แสดงจำนวนผ่าน/กำลังศึกษา/ไม่ผ่าน/ยังไม่ระบุ; Error/Loading ไม่แสดงศูนย์สมมติ. ยื่นรอเกรดมี Shared Confirmation ระบุจำนวนวิชา ยกเลิกคงร่างและกันผลประเมินเก่า/ส่งซ้ำ/Token เปลี่ยน. Network Error แสดงไทยและ Retry เฉพาะจุด.

**T16/H06 ยังต้อง `eligible` ก่อนอนุมัติตามเดิม**; ยื่นรอเกรดไม่ใช่ผ่านคุณสมบัติครบ. ทุก Role ใช้ Academic View เดิม แยกสถานะคำร้อง/คุณสมบัติ แสดง Snapshot วันยื่น ผลล่าสุด จำนวนรอผล และ History. Student อัปเดตเฉพาะวิชาที่เคยกำลังศึกษาใน Update Window เดิม ผ่าน Owner/CAS/Event Guards และประเมินใหม่ ไม่แก้ Immutable Snapshot หรือสร้างคำร้องใหม่. RBAC/Locks/Capacity/Stage/GPAX `>`/Minimum Grade คงเดิม.

**SQL: ไม่ต้องเพิ่มหรือรันซ้ำ.** ผู้ใช้ยืนยันวันที่ 6 ธันวาคม 2026 ว่า Academic Period Preflight/Forward/Postflight ผ่านแล้ว, Staff มีสิทธิ์ IT/INE และ Student โหลดวิชาจริงได้; Codex ไม่ได้ตรวจ Runtime ซ้ำ. Schema เดิมรองรับ `studying` + `null`. ผู้ใช้ Restart **backend** และ reload Frontend เพื่อรับ Source รอบนี้ ไม่ต้อง Restart NLP.

**Manual Acceptance:** Staff/Admin สลับ IT/INE ตรวจตาราง/เมนู Mouse+Keyboard, Manage/Edit/Toggle/History/Archive/Copy/Conflict และ Layout 1920/1440/1366/1024/768/390px. Student เมื่อกรอกส่วนอื่นครบ: GPAX ผ่าน + ผ่านครบ/กำลังศึกษา 1 วิชา/หลายวิชา/ทุกวิชา → Submit Enabled; GPAX เท่า/ต่ำกว่าเกณฑ์/ไม่มี/Invalid, Failed/F/Missing/Invalid, Studying+Failed/Missing, ไม่มีภาค/เกณฑ์ → Block. ตรวจ Confirmation Cancel/Confirm, Preview ช้า/ผิดพลาด, ภาค/เกณฑ์เปลี่ยน, Double Submit/Session หมดอายุ; ยื่นจริงแล้วตรวจ Snapshot, อัปเดตเกรดตาม Flow เดิมและดูผลล่าสุด/History ตรงกันใน Student/Teacher/Head. Approval ยังถูกกันระหว่างรอผล และประเมินได้ตามเดิมเมื่อผ่านครบ. รายละเอียดใน [Handoff](HANDOFF_fitm-intern.md).

**Pending Decision:** หากต้องการอนุมัติระหว่างรอผลต้องกำหนดนโยบายเพิ่ม; รอบนี้รักษา Approval Guard เดิม. Responsive/Visual/Runtime และ Manual Acceptance ยังรอผู้ใช้. **Tests: NOT RUN — USER-OWNED TESTING.**

## Week 3 Integrated Workflow — 6 ธันวาคม 2026

Criteria Workspace ของ Staff/Super Admin ใช้ตารางชุดเกณฑ์รายปีเป็นจุดจัดการเดียว เปิดรายละเอียดรายวิชาจากแต่ละแถวได้ พร้อมภาคเปิดรับและความพร้อมของหลักสูตรที่มีสิทธิ์. นำพื้นที่จัดการ Legacy ออกจาก UI; ข้อมูล/API เดิมคงใช้ Copy Preview และคำร้องย้อนหลัง. ระบบกันการสร้างชุดหลักสูตร/ปีซ้ำที่ยังไม่เก็บถาวร แต่ไม่ลบหรือรวมชุดเดิมหลายชุดในปีเดียวกัน. ชุด Active ต้องสมบูรณ์และมีวิชา Active อย่างน้อยหนึ่งวิชา; ปิด/เก็บวิชาสุดท้ายต้องปิดชุดก่อน. Conflict แยกสาเหตุ ร่างคงเดิม โหลดข้อมูลล่าสุดเพื่อเปรียบเทียบและยืนยันก่อนใช้ร่างบันทึกอีกครั้ง. ประวัติแสดงชื่อผู้ดำเนินการจริง วัน/เวลาไทย และตารางก่อน/หลัง โดยไม่แก้ Audit Log.

Student ยังคงใช้ภาคกลาง/หลักสูตร/GPAX/เกณฑ์จริงอัตโนมัติ ไม่มีตัวเลือกปี/ภาค. หากภาคหรือชุดเปลี่ยน ระบบแจ้งและเก็บร่างรายวิชาแยกตามขอบเขตเดิม ไม่ย้ายเกรดข้ามปี/ชุด; ส่วนอื่นของคำร้องคงอยู่. Backend กันยื่นเมื่อไม่มีหัวหน้าภาคที่พร้อมพิจารณา; กรณีมีหลายคนคงคำเตือนและขอบเขตภาควิชาเดิม ไม่สุ่มเลือกหรือกำหนดผู้พิจารณาใหม่. Teacher/Head List/Detail แสดง Academic Period เดิมและ GPAX/เกณฑ์ ณ วันยื่น พร้อมผล/เหตุผลจากประวัติจริง. คง GPAX `>`, Minimum Grade, Snapshot, Approval Recheck, Capacity และ Active Request ข้ามปีเดิม. S20/T03 ใช้ Work Location/Request ID และ Maps เดิม ไม่เปลี่ยน Source.

**Activation (อัปเดต 6 ธันวาคม 2026):** ผู้ใช้ยืนยันว่า SQL `20261206_c04_request_period_{preflight,forward,postflight}.sql` ผ่านแล้ว ไม่ต้องรันซ้ำหรือเพิ่ม SQL. Restart Backend/reload Frontend หลังอัปเดต Source. Super Admin ที่มี `settings.write` กำหนดภาคจริง; Staff ต้องมี grant หลักสูตรเดิม และ Staff/Admin เปิดชุดเกณฑ์ที่ตรงปี/หลักสูตรและสมบูรณ์. ไม่มีการ Auto Grant/เลือกภาค/สร้างข้อมูล. สิทธิ์เปลี่ยนภาคกลางยังเป็นของผู้ดูแลตามระบบเดิม.

**Manual Acceptance:** ตรวจ Admin/Staff IT–INE → ชุดซ้ำ/ชุดว่าง/วิชาสุดท้าย/Conflict/Audit → ตั้งภาค → Student เลือกงานหรือกรอกบริษัทเอง/โหลดเกณฑ์/ผ่าน GPAX และรายวิชา → Submit/โควตา → Teacher → Head → Student ดูผล/เหตุผล → สถานที่ฝึกงานและ Teacher Search/Maps ของคำร้องเดียวกัน. ตรวจ period เปลี่ยนระหว่างกรอก, Snapshot คำร้องเก่า, Cancel/Reject คืนโควตา, Approve คงโควตา และ RBAC ด้วย. รายละเอียดและข้อจำกัดอยู่ใน [Handoff](HANDOFF_fitm-intern.md). Academic Period ยังไม่มีช่วงวันที่ และยังไม่มีนิยามสถานะสิ้นสุดที่แยกจาก in_progress; ไม่เดาวัน/ปิดคำร้องอัตโนมัติ. **Tests: NOT RUN — USER-OWNED TESTING; Manual Acceptance: PENDING USER RESULTS.**

## C04 Automatic Criteria Loading — 6 ธันวาคม 2026

ฟอร์มคำร้อง Student ใช้หลักสูตร/GPAX ที่บันทึกจริง และภาคที่ Super Admin กำหนดใน **ตั้งค่าระบบ → ภาคการศึกษาที่เปิดรับคำร้องสหกิจศึกษา** (`settings.write` เดิม พร้อม password/confirmation/CAS/Audit). ไม่มีการเลือกภาคโดยนักศึกษาหรือเลือกปีล่าสุดแทนเอง; เมื่อไม่กำหนดภาค/ปิดรับ หรือไม่มี Active Criteria ที่ตรงหลักสูตรและปี ระบบป้องกันการยื่นคำร้อง. คำร้องที่ยื่นแล้วคงภาคและ Immutable Snapshot เดิม.

**SQL activation — USER-CONFIRMED 6 ธันวาคม 2026:** Academic Period Preflight/Forward/Postflight ผ่านแล้วตามรายงานผู้ใช้ ไม่ต้อง Apply ซ้ำ ไม่มี SQL เพิ่มรอบนี้. ภาคเปิดรับกำหนดผ่านหน้าตั้งค่าเดิม ไม่ Auto Grant/เลือกภาค/สร้างข้อมูล; Codex ไม่ได้ตรวจ DB/Runtime ซ้ำ.

รายวิชา/เกรดขั้นต่ำโหลดอัตโนมัติจาก Active Criteria. ผลเก่าจะเติมเฉพาะของเจ้าของคำร้องที่มีประวัติ Verify ล่าสุดตรง Academic/Criteria Revision และ Snapshot Scope; ผลขัดกัน/ข้อมูล Legacy ที่ไม่ยืนยันไม่เติมให้. ส่วนที่ไม่มีหลักฐานให้นักศึกษากรอกตามจริง. Backend อ่านข้อมูลใหม่และตรวจภาค/Criteria Revision/GPAX/ผลเดิมอีกครั้งก่อนสร้าง Snapshot; คง GPAX `>` และ Minimum Grade/S05/T16/H06 เดิม. SQL ผ่านตามรายงานผู้ใช้วันที่ 6 ธันวาคม 2026; Codex ไม่มีผลตรวจ Runtime รอบนี้. **Tests: NOT RUN — USER-OWNED TESTING.**

## Week 3 Final — 4 ธันวาคม 2026

C04 เป็นการคัดกรองคุณสมบัติอัตโนมัติ: S05 ต้องผ่าน Active Criteria ตาม Academic Period/ปี/สาขา IT หรือ INE ก่อนสร้างคำร้อง โดยใช้ GPAX จริงจาก Backend (ค่าเริ่มต้น >2.50) และผ่านขั้นต่ำทุกวิชา (ค่าเริ่มต้น C); กำลังเรียน/ขาด/เกรดผิดไม่ผ่าน. ไม่มีเกณฑ์ที่สมบูรณ์เป็น configuration_required และส่งไม่ได้. Backend ตรวจ revision/scope แล้วบันทึก immutable Criteria Snapshot พร้อมคำร้องใน transaction เดิม; UI แสดง GPAX/ผลรายวิชา/เหตุผลและปิดปุ่มส่งจนผลผ่าน โดยคงข้อมูลในฟอร์ม.

T16/H06 ตรวจผลคุณสมบัติจาก Snapshot และผลการเรียนล่าสุดก่อนอนุมัติ C04 โดยใช้ authorization และขั้น advisor_review → department_head_review → approved เดิม; ผ่านคุณสมบัติไม่อนุมัติอัตโนมัติ. Reject/Cancel คงเดิม. Legacy ที่ไม่มี Snapshot/Set ID ทั้งคู่ใช้ workflow เดิม ไม่เดาเกณฑ์ย้อนหลัง; การเปลี่ยนนโยบาย Legacy ยัง Pending Decision.

Staff ดูผล/รายละเอียด/สถานะ/ประวัติ C04 แบบอ่านอย่างเดียว ไม่มี Verify/Return/Approve หรือ write API; ปุ่มรายละเอียดเชื่อม Cancel เดิมพร้อม safeguards. คงตารางและประวัติ Review ที่ deploy แล้ว. ชื่อ permission เดิม `coop_eligibility.review` และ `review_programs` คงไว้เพื่อ compatibility ของสิทธิ์อ่านรายสาขาเท่านั้น ไม่ให้สิทธิ์เขียนผลคุณสมบัติ. Staff/Admin ใช้ shared Criteria Workspace เดิมพร้อมปี/IT–INE/GPAX/Course CRUD/Minimum Grade/Legacy Preview/Search/Filter/จำนวนจริง/Modal/Toast/Audit/Responsive; เพิ่มจำนวนรายวิชาที่ตรงตัวกรอง.

**Migration Phase1 และ Phase2–4 ทั้ง 6 ไฟล์ Apply สำเร็จตามผลผู้ใช้ ห้ามแก้หรือรันซ้ำ. ไม่ต้องมี SQL ใหม่สำหรับรอบนี้.** ไม่มี C04 Human Approval แยก และไม่เปิด Admin Approval. S03/S04 เดิมคงไว้. Source scope ครบ; Permissions/Criteria Configuration/ข้อมูลจริงสำหรับ Matching และ Manual Acceptance ยังรอผู้ใช้. [Week 3 Manual Acceptance ทั้ง 6 Requirements](docs/testing/C04_PHASE1_MANUAL_ACCEPTANCE.md). **Tests: NOT RUN — USER-OWNED TESTING.**

## Student Matching — 6 ธันวาคม 2026

S04/S19 ใช้ **Job Compatibility Score**: Skills = Normalized Skills 70% + Semantic 30%; Resume = Technical Skills 45% + Desired Job Title 35% + Semantic 20%; Combined = Profile 30% + Resume 70%. ใช้ Local `intfloat/multilingual-e5-small` ผ่าน NLP Service เดิม โดยแยกเฉพาะ Skills/About Me/ความสนใจตำแหน่งและสกัดเป็นแนวคิดทางเทคนิคก่อน Embedding; ไม่ใช้การศึกษา/สาขา/GPAX/ประสบการณ์/โครงงาน/ใบรับรอง/ข้อมูลส่วนตัว. ขาดแหล่งข้อมูลใช้ fallback เดิม; ขาดองค์ประกอบหรือโมเดลไม่พร้อมคิดส่วนนั้นเป็น 0 ไม่แจกน้ำหนักเพิ่ม. API Frontend เดิมคงอยู่; Backend ↔ NLP ใช้ `job-matching.v2` ต้อง deploy คู่กัน. ไม่มี Schema/SQL ใหม่; เพิ่ม dependencies เฉพาะ Local Embedding และต้อง provision โมเดลเองตาม [NLP setup](nlp-service/README.md#s04s19-local-hybrid-matching). Source complete; Model provisioning/runtime acceptance ยังรอผู้ใช้ตาม [Current Handoff](HANDOFF_fitm-intern.md). **Tests: NOT RUN — USER-OWNED TESTING.**

## Project Development Standard — 30 พฤศจิกายน 2026

ข้อตกลงใหม่แทนข้อจำกัดเดิมเฉพาะ Static/Syntax, Schema/Migration และลำดับพัฒนา: **Requirement → Design → Implementation → Activation → Manual Acceptance → Final Fix**. อ่าน [มาตรฐานกลาง DEV-01–DEV-11](docs/architecture/PROJECT_DEVELOPMENT_STANDARD.md) และ [Current Handoff](HANDOFF_fitm-intern.md) ก่อนใช้คำสั่งในประวัติ.

Source รอบนี้ใช้ `permissionPolicy` ร่วมใน Super Admin/F05 และ `audit.service` adapters สำหรับ Admin management/Staff Teacher Account/F05 mutation โดยเก็บ Storage/Assignments/History เดิม. F05 readiness เทียบ FK/PK จาก catalog fields และใช้ positive cache 5 วินาทีเฉพาะการอ่าน; ทุก write/final authorization ตรวจสด. Shared Theme Tokens/Confirmation variants เชื่อมกับ Styles เดิมโดยคง Role Templates/Menu/Layout.

Read-only PostgreSQL รอบนี้ยืนยัน **16.15 / intern_system / public: 65 tables, 723 columns, 65 PK, 110 FK, 351 constraints, 165 indexes**. Full Definition Inspection คำสั่งถัดมาถูก Docker API ปฏิเสธ; ตารางจัดกลุ่มและ Source mapping อยู่ในมาตรฐานกลาง ไม่อ้าง Model evidence เป็นผลยืนยัน Live Definitions. ไม่มี SQL ใหม่/DDL/DML หรือรวมตารางในรอบนี้.

**Pending Activation:** Project Skill path ถูกเครื่องมือปฏิเสธการเขียน; เตรียมข้อความฉบับใหม่ไว้ท้ายมาตรฐานกลางแล้ว แต่ยังไม่ได้ติดตั้ง. AGENTS/README/Handoff ใช้คำสั่งผู้ใช้ใหม่ซึ่งมาก่อน Skill เดิม. JS syntax 9 files/CSS parse 6 files ตรวจแล้ว; **Tests: NOT RUN — USER-OWNED TESTING**. Runtime/Visual/Manual Acceptance ยังรอผู้ใช้.

## F05 Safe Delete / Withdraw — 29 พฤศจิกายน 2026

W2-F05-013 ใช้ Shared Staff/Admin DELETE Company, DELETE Job และ POST Job Withdraw พร้อม Permissions/Live Authorization/Version/Reason/Request ID/Transaction/Audit เดิม. คำสั่งล่าสุดอนุญาตให้ Company DeleteจัดการJobs/OperationalChildren และให้Job DeleteรองรับทุกPublicationState: ไม่มีHistoryReferences→Hard Delete; มีRequests/Placements/Reviews/RetainedReferences→Archiveด้วย `archived_at` โดยเก็บHistory/FKsเดิมและซ่อนจากActiveLists/PublishedSelection. Auditเดิมไม่ใช่เหตุBlock. Credentialsของบริษัทเป้าหมายถูกRevoke/จัดการอย่างจำกัดScope; SharedActiveSiblingSubmission/Verificationคงเดิม.

ผู้ใช้ยืนยัน29พฤศจิกายน2026ว่า **Original Preflight/Forward/Postflight/Readiness PASS และStaffสองบัญชีได้Permissionsครบ**; เป็นผลผู้ใช้ก่อนงานLifecycle ไม่ใช่ผลใหม่ของCodex. **SQL Lifecycleชุดใหม่ยังไม่Apply**: รัน `20261129_f05_013_delete_lifecycle_forward.sql` แล้ว `_postflight.sql` ตาม [คู่มือ Activation](docs/testing/WEEK2_F05_DELETE_FINAL_IMPLEMENTATION_REPORT.md#activation--new-lifecycle-sql-only--windows-cmd) ก่อนใช้Sourceรุ่นนี้; ไม่แก้/ไม่รันMigrationเดิมที่Applyแล้ว และไม่ต้องAssignPermissionsใหม่. รักษา `a.attname::text` ที่ผู้ใช้แก้แล้ว. ไม่มีStartupSync/Reset/AutoGrant.

ปุ่มลบ/ถอนยังแสดงครบ5จุดทั้งStaff/Admin พร้อมDisabledReason; Confirmationเดิมเพิ่มจำนวนประกาศและผลกระทบก่อนยืนยัน. SummaryCards/Layout/CSSเดิมคงไว้; CountsคำนวณเฉพาะActiveRows. Withdraw/CompanyOwner/StudentHistory/S19/S20/MatchingScore/LoginคงContractเดิม; ArchivedRowsไม่กลับมาReview/Verify/OwnerEditหรือเปิดรับคำร้องใหม่.

**Tests: NOT RUN — USER-OWNED TESTING** สำหรับLifecycleรอบนี้; ไม่รันSyntax/Tests/Build/Browser/DB/SQL. ผลSyntax/SQLในประวัติเป็นรอบก่อน. รอผู้ใช้Activate SQLใหม่และManualRetest; Week2ยังไม่ปิด.

## Previous: F05 Interactive Summary / Safe Delete Decision — 29 พฤศจิกายน 2026

W2-F05-014: Summary Cards ทั้ง4ใบของ Staff/Admin เป็นปุ่ม Enter/Space พร้อม Hover/Focus/Active Border. คลิกเพื่อแสดงบริษัททั้งหมด/ประกาศทุกสถานะ/pending_review/published โดยล้างตัวกรองอื่นและกลับหน้า1ทันที. ยอดยังเป็น Global `/summary`; ใช้ Server Pagination เดิม, ยกเลิกคำขอรายการที่ถูกแทน, ไม่รับ Stale Response และใช้คำขอ Summary ร่วมกันระหว่างโหลด. Active State อิง Tab/Applied Filters จริง; ไม่เปลี่ยน Modal/Table Layout ที่ตรวจรับแล้ว.

W2-F05-013: รอบนี้อนุญาตพัฒนา Endpoint แล้ว แต่ **ยังเปิด Delete/Withdraw ไม่ได้ภายใต้ Permission/Audit Contract เดิม**: Admin allowlist มีเพียง Create/Edit/Review; Staff Audit จำกัด Teacher Actions และ Job Review Constraint จำกัด Approve/Reject. ไม่ Auto Grant/ขยายสิทธิ์/เปลี่ยน Schema หรือปลอม Review. ข้อเสนอ Permission/Audit ขั้นต่ำสำหรับอนุมัติแยกและ Manual Retest อยู่ใน [Delete/Summary Report](docs/testing/WEEK2_F05_DELETE_SUMMARY_FILTER_REPORT.md). ยังไม่มี Staff/Admin Delete/Withdraw Endpoint หรือ Action ใหม่.

ผู้ใช้รายงานผลรอบก่อนเมื่อ29พฤศจิกายน2026: **11 PASS / 0 FAIL / 3 NOT RUN** (F05-RT-06,12,13); ไม่ใช่ผลของ Summary Cards รอบนี้. **Tests: NOT RUN — USER-OWNED TESTING**; อนุญาตเฉพาะ Source/Static/Syntax และ `node --check` ไฟล์ที่แก้ไม่มี Parse Error. Week2 ยังไม่ปิด.

## Previous: F05 Targeted Modal Fix — 29 พฤศจิกายน 2026

W2-F05-008–012: ใช้ชื่อ “รายการประกาศรับสมัครนักศึกษาสหกิจศึกษา”, Company Detail แยก 4 Tabs/Active Indicator และความคิดเห็นแสดงเฉพาะ Tab ของตน. Job Detail แสดง Cards/จำนวนที่รับ/ค่าตอบแทนตามข้อความจริง/วันที่/รายละเอียดงาน Plain Text/ประกาศร่วมชุด/Review History. Company Modal Jobs Table เหลือ 5 คอลัมน์ (40/10/22/18/10%) ขั้นต่ำ 680px, Modal สูงสุด 1120px ภายใน Viewport; ไม่มี Pagination เมื่อไม่มีรายการ. Header/Footer คงอยู่ขณะเลื่อน Body; ใช้ Shared Staff/Admin UI/Review Guards เดิม.

W2-F05-013: **ยังไม่มี Safe Delete หรือ Staff/Admin Withdraw Endpoint สำหรับบริษัท/ประกาศ**; Withdraw ที่มีอยู่ใช้เฉพาะ Company Session จึงไม่เพิ่มปุ่มลบ/ถอนที่ใช้สิทธิ์แทนกัน. ข้อเสนอ Backend/Retention/Audit ที่ต้องอนุมัติแยกและ Manual Retest อยู่ใน [Targeted Fix Report](docs/testing/WEEK2_F05_MODAL_TARGETED_FIX_REPORT.md). **Tests: NOT RUN — USER-OWNED TESTING**; Syntax-only 3 Files ไม่มี Parse Error. Week 2 ยังรอ Manual Acceptance.

## Previous: W2-F05-UI-007 — Staff Company Management — 29 พฤศจิกายน 2026

**Implemented / Manual Acceptance Pending.** หน้า F05 ของ Staff และ Super Admin Staff Workspace ใช้ Shared UI เดียวกัน: Breadcrumb/Header, Summary 4 Cards จาก `/summary` (Global Counts), White Content Card, Tabs 3 รายการ, Search/Filter Toolbar, Filtered Result Count, Table และ Server-side Pagination. Company/Job Page Size 5 และ Recommendation Page Size 12 เดิม; API/Permissions/Review/Moderation/Consent/Audit ไม่เปลี่ยน.

ตารางใช้ F05 Classes/Colgroup เฉพาะโมดูลเพื่อแยกจาก Student Table Widths เดิม; ชื่อบริษัทตัดตามคำ, Contact แยกบรรทัด, Status Badges และปุ่มจัดการ 38px ใช้ Floating Menu เดิม. Mobile/Tablet เลื่อนตารางภายใน Container โดยไม่ซ่อนคอลัมน์. Job Compensation/Expiry/History ยังเข้าถึงได้ใน Detail Modal; Recommendation Reason ย่อในตารางและอ่านฉบับเต็มใน Detail (Plain Text ตาม Permission เดิม). วันที่ความคิดเห็นใช้ `updated_at` ที่ API มีจริง.

Tab Default คือข้อมูลสถานประกอบการ; `#staffJobs` เดิมเปิด Tab ประกาศ และเลือก Tab แล้วเก็บใน Page Query `f05_tab=companies|jobs|recommendations` สำหรับ Refresh/Back/Forward (ไม่ส่งเป็น API Filter). Shared Modals/Focus/Draft/Session และ Staff/Admin Routers เดิมคงไว้; Dispose ล้าง F05 Scope ก่อน Super Admin ใช้ Root ร่วมกับ T03.

**Tests: NOT RUN — USER-OWNED TESTING.** Syntax-only `node --check` 3 JavaScript Files ไม่มี Parse Error; ไม่มี Browser/Build/Automated Tests รอบนี้. [Final Report](docs/testing/WEEK2_F05_UI_DATATABLE_REFINEMENT_REPORT.md) และ [Manual Acceptance 27 Cases](docs/testing/F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md#w2-f05-ui-007--manual-acceptance). งาน Refinement 6 รายการรอบก่อนยังคงอยู่; Week 2 ยังรอผู้ใช้ตรวจรับ.

## Previous: Week 2 UX/UI & Business Logic Refinement — 29 พฤศจิกายน 2026

Navigation ใหม่ตามคำสั่งผู้ใช้แทนเมนูแยกเดิม: **ประเมินสถานประกอบการ** มี Tabs ประเมินสถานประกอบการ (S12, Default) / แนะนำสถานประกอบการ (S19); **บันทึกการปฏิบัติงาน** มี Tabs บันทึกการปฏิบัติงาน (S11, Default) / สถานที่ปฏิบัติงาน (S20). S19/S20 ถูกนำออกเฉพาะ Sidebar Entry; Module/API/Eligibility/Persistence แยกเหมือนเดิม. Hash `#panel-company-recommendation` และ `#panel-work-location` เปิด Parent + Tab ที่ตรงกัน รองรับ Refresh/History; สลับ Tab ใช้ DOM เดิมและเก็บร่างในหน่วยความจำจน Refresh/Logout ตามเดิม. ไม่มีรอบที่เข้าเงื่อนไขจะแสดง Empty State พร้อมโหลดใหม่/ไปคำร้องแทน Company Card ว่างและ Form ใช้งานไม่ได้. Network/Auth/Conflict แยกจาก Empty State.

Company Management ที่ผ่าน Session/Company Scope/Verified Mailbox จาก Server: ประกาศใหม่เข้า **pending_review** ทันที; JobSubmission เป็น verified อ้าง `Company.email_verified_at` จริง ไม่มี Recruitment Verification Token/Email ใหม่. ยังต้องผ่าน CAPTCHA/Validation/Idempotency และ Staff/Admin Review เดิมก่อนเผยแพร่. Public Recruitment/New Company ยังคงยืนยันอีเมล 24 ชั่วโมง; ไม่เปลี่ยนข้อมูลหรือ Token ของประกาศเก่า. API สร้างใหม่เพิ่ม `jobStatus: pending_review`, `emailSent: false`, `verificationRequired: false`; Submission Status ยังคงใช้ Verification Status ตาม Contract เดิม.

Recruitment Verification Email (Initial/Resend) ใช้ Navy Header/Company Card/CTA/Security Notice/University Footer + Plain Text และ Sender Display Name **CWIE-IT CoopConnect** ตามแบบ Magic Link เดิม; Sender Address/SMTP/Verification URL/Hashed Single-use Token/24-hour TTL ไม่เปลี่ยน. จังหวัดใช้ข้อมูลเดิมเมื่อมี; HTML Dynamic Values Escape และ Link Context ตรวจด้วย URL Guard เดิม.

**Tests: NOT RUN — USER-OWNED TESTING.** รอบ Refinement อนุญาต Syntax/Static Validation เท่านั้น: `node --check` ตรวจ JavaScript 13 ไฟล์โดยไม่ Execute Module/Test; ไม่ใช้ผล Tests/Build ของ Final Activation เป็นผลรอบนี้. [รายงานและขั้นตอน Manual Retest](docs/testing/WEEK2_UX_UI_LOGIC_REFINEMENT_REPORT.md). Week 2 ยังรอ Manual Acceptance/ผู้ใช้อนุมัติ; ไม่เริ่ม Week 3.

## Previous: Week 2 Final Activation — 29 พฤศจิกายน 2026

**F05/S20/S19 Schema: APPLIED · Active Models/Readiness: พร้อม · Automated Tests: 80 ผ่าน · Frontend Build: ผ่านด้วย Native Config Loader · Full Runtime Acceptance: ยังไม่ครบ.** Task Final Activation อนุญาต Local DB/Migration/Testing ใหม่ แทนการพัก Phase 1/ข้อจำกัด Testing/Policy Pending ของรอบก่อนเฉพาะงานนี้ ไม่ได้ปิด Week 2 หรือเปลี่ยนนโยบายถาวรใน AGENTS.md.

- F05 Staff/Admin ใช้ Shared Review Service: Active Genuine Principal/Live Permission → Job Lock → Pending/Expiry/Verified Submission Checks → Job Update + Exactly-one Staff/Admin Review + Admin Audit ใน Transaction เดียว. Models/Associations/Integrity/History Consumers/O02/UI รองรับแล้ว. Admin ต้องมี `job-postings.review`; ไม่ Fake Staff หรือ Auto Grant. Development Guard เดิมคงไว้.
- S20 Active `CoopWorkLocation` Model เก็บหนึ่งสถานที่ต่อ Single Accepted Placement; Owner Save/Edit/Version/Request ID/Draft/URL Guards พร้อมใช้เมื่อมีข้อมูลจริง. T03/Supervision/F05/Admin อ่านตาม Scope เดิม ไม่มี Write แทน Student.
- S19 Owner/Review Models รองรับบันทึกส่วนตัว หรือยินยอมส่งตรวจเพื่อเผยแพร่. Development Eligibility: Live co_op Owner, Canonical Company, in_progress, started_at <= now และ Bangkok work_start_date <= today <= work_end_date. Required Plain Text Reason <=2,000 Unicode Characters; Reject Unicode White_Space/BOM-only/Controls. หนึ่งความคิดเห็นต่อ Placement; แก้แถวเดิมระหว่างเข้าเงื่อนไข.
- Consent Checkbox ไม่เลือกไว้ก่อนและไม่บังคับยินยอม. Private → Pending Review เมื่อยินยอม; Staff/Admin Approve/Reject โดยไม่แก้ความคิดเห็น. Approval ผูก Current Version/Audit Revision; การแก้ข้อความ/Choice/Consent ล้าง Approval เดิม. ถอน Consent ได้แม้พ้น Edit Windowและกลับ Private. Company UUID เก็บตอนสร้าง ไม่ Relink ตาม Request/ชื่อ; Relationship เปลี่ยนจะหยุด Publication.
- F05 เพิ่ม Tab **ความคิดเห็นนักศึกษา**: Search/Status/Page 12/Detail/History/Decision. ใช้ `companies.manage` เดิม (Workspace ต้องมี `companies.read`) ไม่มี Capability/Grant ใหม่. Teacher อ่าน Published Information ตาม T03 Scope ไม่มี Moderation/Student Impersonation.
- Public Summary/Reasons ใช้ Consent + Approved Current Revision + Approval Audit + Matching Company Identity/Placement Scope และ **อย่างน้อย 5 Distinct Students**. ต่ำกว่าเกณฑ์ไม่คืน Hidden Counts/Reasons; Choice Filter ตรวจ Threshold ซ้ำ. API ไม่มี Author/Opinion/Request/Moderator IDs. Company Cards อ่าน Batch เฉพาะบริษัทในหน้า; Matching Score/S12 คงเดิม.

API Final Additions ต่อจากตารางเดิม:

| Endpoint | สิทธิ์ / Contract |
|---|---|
| PUT `/api/student-coop/company-recommendation` | Owner; request_id/version/recommendation/reason/**publication_consent boolean** |
| PUT `/api/student-coop/company-recommendation/consent` | Owner withdrawal; request_id/version; ไม่ต้องยังอยู่ใน Edit Window |
| GET `/api/staff/companies/recommendations` / `/api/admin/f05/recommendations` | companies.manage; q/status/page; consented records only; Page 12 |
| GET `…/recommendations/:id` | Authorized Moderator; minimal detail/revision/history |
| POST `…/recommendations/:id/approve` หรือ `/reject` | companies.manage; expected version + rejection reason; genuine audit |
| GET `/api/staff/companies/:id/recommendations` / `/api/admin/f05/:id/recommendations` | Published Set หลัง F05 Read Scope |
| GET `/api/teachers/coop-search/companies/:key/recommendations` / `/api/admin/t03/companies/:key/recommendations` | Published Set หลัง T03 Scope; Historical Company ไม่มี ID ไม่ Relink |

Execute จริงบน Local PostgreSQL16.15/intern_system/public: F05 → S20 → S19 สาม Transaction แยกกัน พร้อม Pre/Postflight; ตามด้วย S19 Unicode U+0085 CHECK Forward Fix อีก Transaction. ดู [F05 Design](docs/database/F05_REVIEW_ACTOR_DESIGN_2026-11-29.md), [S20 Design](docs/database/S20_WORK_LOCATION_DESIGN_2026-11-29.md), [S19 Design](docs/database/S19_COMPANY_RECOMMENDATION_DESIGN_2026-11-29.md). ไม่รัน SQL ซ้ำ ไม่ใช้ db:init/reset/sync. Rollback ไม่ได้ Execute และห้ามทำลาย Saved Data/Audit. Models ถูก Discovery ตามปกติ; Candidate Helper Reuse Models ไม่ Register ซ้ำ. Startup ไม่เปลี่ยน Schema.

Readiness ทั้งสาม true; Model Columns/Defaults ตรง; Existing Students/Companies/Jobs/Requests/Reviews **1/6/13/0/0** คงเดิม และตารางใหม่ว่าง. Tests ใช้ In-memory/TEMP Fixtures ที่ Rollback ไม่มีข้อมูลจำลองใน Public Tables. คำสั่งที่อนุญาตเฉพาะงานนี้: Backend `node --test --test-isolation=none test/week2Activation.test.js test/companyJobFixes.test.js` (66 ผ่าน), Frontend `node --test --test-isolation=none test/jobMatching.test.js` (14 ผ่าน), Frontend `npm run build -- --configLoader native` (ผ่าน). Default Build ติด Vite Config Bundling/Child-process Permission; Native Loader เป็น CLI Option ไม่แก้ Configuration/Dependencies.

Backend Health/Frontend HTTP 200; Protected APIs ไม่มี Token ตอบ 401. Docker API Permission Denied จึง Restart/ตรวจ Container Logs ไม่ได้; Headless Browser ไม่เปิด Debug Endpoint จึงยังไม่ตรวจ Responsive/Browser Acceptance. ไม่มี Credentials/Eligible Placement จริงสำหรับ Full Workflow (Requests=0). ดู [Final Activation Report](docs/testing/WEEK2_FINAL_ACTIVATION_REPORT_2026-11-29.md), [F05/T03 78 Cases](docs/testing/F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md), [Student/Integration 125 Cases](docs/testing/S16_S20_S19_INTEGRATION_MANUAL_CHECKLIST.md) รวม **203 Cases**. Fixtures ไม่ใช่ Runtime Acceptance ทั้งชุด.

Pending: Account/Placement-dependent Acceptance, Multi-connection Concurrency, Browser/Session UI, Explicit Restart/Logs และ Production Admin Policy เดิม. F05 Actor/S20 Schema/S19 Development Policy ไม่ติด Proposal เดิมแล้ว. ไม่มี Commit/Push/PR/Tracker/Backup/Reset/Volume Deletion/Email Side Effects; ไม่เริ่ม Week 3. NEXT TASK: Await User Review of Week 2 Final Activation Report.

## Previous S16 / S20 / S19 Delivery — 29 พฤศจิกายน 2026

ส่วนถัดไปเป็นประวัติก่อน Final Activation; สถานะ Pending/Not Applied ที่ขัดกันถูกแทนที่ด้วยส่วนปัจจุบันด้านบน.

**Source ของ S16 และ Candidate S20/S19 เพิ่มแล้ว · Database Schema Modified: NO · SQL Applied: NO · Tests: NOT RUN — USER-OWNED TESTING.** ยังไม่ตรวจรับหรือปิด Week 2. สถานะส่วนนี้แทน NEXT TASK เก่าที่ขัดกัน: Phase 1 F05 Review Actor พักไว้ และรอผู้ใช้/ChatGPT ตรวจข้อเสนอทั้งสามแยกกัน.

นักศึกษาสหกิจศึกษาใช้เมนูค้นหาสถานประกอบการเดิม `panel-job-matching` มี 3 Tabs: งานแนะนำสำหรับคุณ (Default เดิม), ค้นหาสถานประกอบการ และประกาศรับสมัครงาน. เก็บ Matching DOM/ผล/คะแนน/อันดับและปุ่มวิเคราะห์เดิม ไม่วิเคราะห์ซ้ำเมื่อเปลี่ยน Tab. Directory ใหม่แสดงหนึ่งรายการต่อ Company UUID ค้นชื่อ/จังหวัด/ชื่องาน กรองจังหวัด/หมวดหมู่/เปิดรับ และ Server Pagination 12 พร้อม Summary จริงแยก Filtered Count. Count/List ใช้ Visibility ของ Eligible Published Jobs ที่ยังไม่หมดอายุและ Development Guard เดิม; **all/open จึงใช้ขอบเขตเดียวกัน**. ไม่เผยแพร่ทะเบียนภายในหรือบริษัทไม่มีประกาศจนกว่าจะมีนโยบาย. จำนวนรับคือยอดตามประกาศ ไม่ใช่ตำแหน่งว่างคงเหลือ.

Company Detail ใช้ Shared Modal มีข้อมูลทั่วไป/ประกาศ/ความคิดเห็นจากรุ่นพี่. Job Cards และการเตรียมคำร้องใช้ Flow เดิม; เปิด Job Browser เจาะ Company ID ได้และล้างกลับทุกบริษัทได้. S19 แยกจาก Match Score; ตอนนี้แสดงสถานะยังไม่เผยแพร่ ไม่มีคะแนน/จำนวนความคิดเห็นสมมติ. Matching/Directory/Jobs ไม่ต้องพึ่งตาราง S19/S20.

เมนู **สถานที่ปฏิบัติงาน (S20)** แยกจากคำร้อง: ที่อยู่เพิ่มเติม Optional + HTTPS Google Maps Link Required, ดู/แก้ไข/ยกเลิก/เวลาแก้ไขล่าสุด. Resolver ใช้ Single Accepted Placement เดิม (`approved/document_issued/in_progress`); ถ้ามีหลายรอบไม่เลือกแถวล่าสุดแทนผู้ใช้. Backend พิสูจน์ Student Owner/Account Access ใหม่ ล็อก Parent Request และเทียบ expected request_id + version ก่อนบันทึก. ร่างไม่ถูกส่งไปอีกรอบเมื่อ Placement เปลี่ยน. ไม่แก้ Company Master/Snapshot/คำร้อง/เอกสารเดิม. URL Parser จำกัด Exact Google Maps Host/Path ปฏิเสธ Userinfo/Fake Host/HTTP/Protocol อื่น/Port พิเศษ/Control Characters/Redirect Parameters; ไม่ Fetch หรือขยาย Short Link ไม่ใช้ Maps SDK/API Key/Embed/Geocoding. ลิงก์ใหม่ใช้ noopener noreferrer และผู้ใช้ตรวจสถานที่จริงเอง.

เมนู **แนะนำสถานประกอบการ (S19)** อยู่หลัง S12 เดิม: สามตัวเลือก `recommended/not_recommended/unsure`, เหตุผล Plain Text พร้อม Counter/Placeholder/Privacy Hint. Required ทุกตัวเลือก/ไม่เกิน 2,000 Unicode Characters/หนึ่งความคิดเห็นต่อ Placement/แก้แถวเดิมเป็น **Design Defaults ที่เสนอ**. Candidate ประสบการณ์จริงตรวจ Canonical Company ID + in_progress + started_at/วันเริ่มงานที่ผ่านแล้วตาม Asia/Bangkok แต่ยังไม่ใช่นโยบายมหาวิทยาลัยที่อนุมัติ. **Vote/Edit ปิดอยู่แม้ติดตั้ง Schema แล้ว**; Owner API แยกจาก Read API ของ Directory. Aggregate สูตร count/total และ Anonymous Comments Contract เตรียมใน Design; Query/Publication จริงยังไม่เปิดจนอนุมัติ Eligibility/Vote/Edit/Consent/Visibility/Sample Policy. ไม่มี Fake Moderation หรือ S12 Backfill.

Read-only Work Location เชื่อมกับ Student Detail ใน T03, Supervision และ Student Roster ของ F05/Permitted Admin โดยอ่านเฉพาะ Request IDs ที่ผ่าน Scope เดิม. Student เป็นผู้เขียนเพียง Actor เดียว; Staff/Teacher/Admin ไม่ Vote หรือเขียนแทน. Existing Permission/Principal/RBAC เดิมคงไว้. Company Detail ภายในรับเพียง S19 Readiness/Publication State ไม่มีเหตุผลหรือข้อมูลผู้แนะนำที่เผยแพร่โดยอัตโนมัติ. Optional Storage ที่ขาด/ต่าง/อ่านไม่ได้แสดงสถานะเฉพาะส่วน ไม่ทำให้หน้าหลักล้ม.

| API เพิ่ม | Contract / Guard |
|---|---|
| GET `/api/student-companies/summary` | Student co_op; Companies/Jobs/Normalized Province Count ตาม Visibility เดิม |
| GET `/api/student-companies` | q/province/category/hiring=all/open/page; items + pagination 12 |
| GET `/api/student-companies/:id` | Company UUID ในขอบเขต Student; Contact Projection เดิม |
| GET `/api/student-companies/:id/jobs` | page; เฉพาะ Published/Non-expired Jobs, Job Card Contract เดิม |
| GET `/api/student-companies/:id/recommendations` | page/recommendation; Company Visibility + แยก Schema/Publication Guard |
| GET `/api/student-companies/:id/recommendations/summary` | ไม่มี Author IDs; ตอนนี้คืน 503 จน Schema/Publication พร้อม |
| GET/PUT `/api/student-coop/work-location` | Owner; PUT request_id/version/address/google_maps_url; 409 Conflict |
| GET/PUT `/api/student-coop/company-recommendation` | Owner; PUT request_id/version/recommendation/reason; Policy ยังปิด |

New Student APIs คืน DTO โดยตรงตาม Student Contract; Error `{code,message}` และ private/no-store. Missing/Different Schema คืน 503 `WORK_LOCATION_SCHEMA_NOT_READY` หรือ `RECOMMENDATION_SCHEMA_NOT_READY`; S19 ที่ Schema พร้อมยังคืน `RECOMMENDATION_POLICY_PENDING` สำหรับ Valid Write และ `RECOMMENDATION_PUBLICATION_PENDING` สำหรับ Directory Reads. Existing Job Browser เพิ่ม optional `company_id` เท่านั้น Response/Filters เดิมคงไว้.

Schema Candidates แยก `coop_work_locations` และ `company_recommendations`: UUID PK, UNIQUE coop_request_id, Request FK DELETE RESTRICT/UPDATE CASCADE, Positive Version, timestamps และ CHECK ตามแต่ละส่วน. ลด Student/Company FK ซ้ำโดย Derive จาก Request. Candidate Sequelize Models อยู่ `backend/src/candidates/placementModels.js` **ไม่ได้ Register/Sync/Init**; Active Models/Integrity/Startup เดิมไม่เปลี่ยน. Runtime อ่าน Catalog และตรวจ Columns/Types/Defaults/Validated Constraints ก่อน Query Candidate Data. Exact PostgreSQL CHECK Deparser ยังไม่ได้ตรวจจริง; ถ้าต่างให้คงปิดและทบทวน Definition.

- [S20 Design / SQL ชุดแยก](docs/database/S20_WORK_LOCATION_DESIGN_2026-11-29.md): Verification, Migration, Post-verification, Empty-only Rollback. Source ใช้ก่อน Schema ได้โดยคืน 503; หลังผู้ใช้อนุมัติและ Apply Schema ที่ตรง Contract จึงเปิด S20 ได้. Permanent Model-driven Initialization/Integrity Integration ต้องทำในงาน Activation ที่อนุมัติแยก.
- [S19 Design / SQL ชุดแยก](docs/database/S19_COMPANY_RECOMMENDATION_DESIGN_2026-11-29.md): Schema อย่างเดียวเปิดได้เฉพาะ Owner Read; Vote/Edit/Aggregate/Reasons ยังรอนโยบายและ Source Activation. ไม่มีคำสั่งเปิด Flag หรือใช้ db:init/reset/force-sync.
- SQL ทั้งสองเป็น Proposal ที่ **ไม่ได้ Apply/ทดสอบ** แยกจาก F05; ตรวจ PostgreSQL16/intern_system/public, UUID Request PK/Source Field Types และปฏิเสธ Candidate Table เดิม. ไม่ Backfill/แก้ข้อมูลเดิม. SHARE Lock ของ Forward อาจบล็อก Request Writes ชั่วคราว (5s Lock Timeout/60s Statement Timeout). Rollback ปฏิเสธทันทีถ้ามีข้อมูลใหม่ ไม่ลบแถวหรือใช้ CASCADE.
- [Manual Checklist ใหม่ 105 กรณี](docs/testing/S16_S20_S19_INTEGRATION_MANUAL_CHECKLIST.md): S16 24 / S20 24 / S19 29 / Integration 13 / Regression 15; **NOT TESTED — PENDING USER RESULTS** พร้อม Dependencies. [F05/T03 เดิม 78 กรณี](docs/testing/F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md) ไม่เปลี่ยน.

Pending Decisions: S20 Placement Reference/Schema Approval/Activation; S19 Eligibility/Vote/Edit/Reason Required-Length/Privacy-Publication/Consent/Sample/Lifecycle/Schema Activation; S16 บริษัทไม่มีประกาศ; Super Admin Production Policy เดิม. **F05 Review Actor ยังพักและ Super Admin Review ยังปิดตาม Blocker เดิม**. ผู้ใช้ส่ง Report ให้ ChatGPT ตรวจ Source/SQL/นโยบายก่อน Approve/Apply SQL เอง แล้วมี Source Activation ตาม Dependencies/Restart ตาม Runtime เดิม/Manual Acceptance และ Commit-Push ด้วยตนเองภายหลัง. NEXT TASK: Review Pending F05/S20/S19 Proposals with User and ChatGPT — Await User Instruction.

## Previous F05 / T03 / Super Admin Delivery — 29 พฤศจิกายน 2026

**Source ของส่วนที่ไม่ติดข้อจำกัด Review Actor: IMPLEMENTED · Super Admin Review: ยังไม่เปิด · Runtime Acceptance: PENDING USER RESULTS. Tests: NOT RUN — USER-OWNED TESTING.**

เจ้าหน้าที่เปิด **จัดการสถานประกอบการ** ที่ `#staffCompanies`: ทะเบียนบริษัท/ประกาศงาน, Summary จาก Backend, ค้นหา/กรองและแบ่งหน้าฝั่ง Server 5 รายการ, เพิ่ม/แก้บริษัทและดูรายละเอียด/คำร้องที่เชื่อมด้วย Company ID. `#staffJobs` เดิมเปิด Tab ประกาศรอพิจารณา; การอนุมัติ/ปฏิเสธยังเรียก `reviewJob()` เดิมพร้อม Transaction/Row Lock/Verified Submission/Expiry/Staff Review History. API `/api/staff/job-postings` แบบ Array เดิมยังอยู่ให้ Dashboard ใช้.

อาจารย์เปิด **ค้นหาข้อมูลสหกิจศึกษา** ที่ `#teacherCoopSearch`: ค้นหานักศึกษา/บริษัท, ปี/ภาค/IT/INE/สถานะ, เรียง Academic Period, มุมมองรายการ/ตาราง, Pagination 10/25/50 และ Detail แบบอ่านอย่างเดียว. Scope ใช้ `advisor_teacher_id` หรือ `coop_advisor_teacher_id` ตาม Source เดิม; ที่ปรึกษาโครงการ/นิเทศเห็นเฉพาะ Placement สถานะ approved/document_issued/in_progress และข้อมูลพื้นฐานของนักศึกษาในความดูแล. ที่ปรึกษาชั้นเรียนเห็นคำร้องใน Workflow ของตน. Summary นับนักศึกษา/ทะเบียนบริษัทไม่ซ้ำ; ผลค้นหาแสดงแยกคำร้องเพื่อรักษาปี/ภาคและบริษัทจากรอบเดียวกัน. ประวัติไม่มี Company ID แยกตามคำร้องและไม่นับเป็นทะเบียนบริษัท; ไม่รวมจากชื่อ.

Super Admin ใช้โมดูล F05/T03 ใน Workspace เจ้าหน้าที่/อาจารย์เดิม ด้วย Component/Service ร่วมและ Principal จริง. Permission ใหม่ใน Allowlist: `companies.read`, `companies.manage`, `job-postings.review`, `coop-search.read`; **ไม่ให้สิทธิ์บัญชีจริงอัตโนมัติ**. F05 Read ใช้ companies.read, Create/Edit ใช้ companies.manage; UI Workspace ต้องมี Read ร่วมด้วย. T03 ใช้ coop-search.read ใน System Scope. Module Catalogue ยอมรับ Read Capability ใหม่เฉพาะพื้นที่ที่เกี่ยวข้อง; API อ่านข้อมูลเดิมข้าม Workspace ยังคงต้องมี accounts.read + overview.read. Development-only Guard เดิมคงอยู่.

API ใหม่ใช้ Envelope `{success:true,data:...}`:

| Base | Endpoints / Contract |
| --- | --- |
| `/api/staff/companies` / `/api/admin/f05` | `GET /`, `GET /summary`, `POST /`, `GET /:id`, `PATCH /:id`, `GET /:id/jobs`, `GET /:id/students`, `GET /job-postings`, `GET /job-postings/:id`, `POST /job-postings/:id/publish` หรือ `/reject` |
| `/api/teachers/coop-search` / `/api/admin/t03` | `GET /summary`, `GET /students`, `GET /students/:id?request_id=…`, `GET /companies`, `GET /companies/:companyKey` |

F05 List Query: `page`, `q`, `province`, `verified=yes/no` (บริษัท), หรือ `status`, `category`, `company_id` (ประกาศ); default page 1 / fixed 5 รายการ. `/companies/:id/students` รับเฉพาะ page. List คืน `{items,pagination:{page,pageSize,totalItems,totalPages}}` พร้อมจังหวัดจริงเมื่อเหมาะสม. Job API ของ Workspace ใหม่แยกจาก Array Contract เดิม. Create Body `{company:{name,email,phone,addressNo,moo,province,district,subdistrict}}`; PATCH `{version,company:{...}}` โดยไม่รับ email. Version มาจาก Detail ล่าสุด; stale ได้ HTTP 409. ฟิลด์อื่นนอก Allowlist ถูกปฏิเสธ. สร้างทะเบียนไม่ Fake Verify/Submission/Token/Ownership; Contact/Address ใช้ Validation เดิม และ F05 ตรวจรูปแบบโทรศัพท์ใหม่/ที่เปลี่ยนเพิ่มโดยคงเบอร์เก่าที่ไม่ได้แก้. Address UI ใช้ Dataset/Cascade O02 และรักษาค่า Legacy ที่ไม่ตรง Dataset; Server ตรวจชนิด/Required/ความยาวตาม Contract เดิม.

T03 Query: `search`, `year`, `semester`, `major`, `status`, `sort=year_desc/year_asc`, `page`, `page_size=10/25/50`, `metadata=1`, optional `province`. คืน items/pagination และ total/offset/limit/years สำหรับ Toolbar เดิม. Company Key ใช้ UUID เมื่อมี Canonical Relation หรือ `snapshot-<request UUID>` สำหรับประวัติแยกตามคำร้อง. รายชื่อนักศึกษาใน Company Detail ใช้ Scope/Filter เดียวกับผลค้นหา. ไม่มี Health/Family/Auth Attributes หรือ Write API ใน T03.

Company Edit เปลี่ยนเฉพาะ Company Row และ normalized_name ไม่แก้ Snapshot/เอกสาร/Email Ownership. Admin Create/Edit และ AdminAuditLog สำเร็จ/ล้มเหลวร่วมกัน โดย Actor ID จาก Server และ Audit ระบุ Action/Target/Role/ชื่อฟิลด์ที่เปลี่ยน ไม่คัดลอก Contact/Token ลง Log. บริษัทที่ Staff เพิ่มยังไม่ผ่านการยืนยัน จึงไม่ถูกเลือกโดย O02 Verified-Mailbox Magic Link; Public Submission สร้าง Company ของตนตามเดิม ไม่ Auto Link/Merge เข้าทะเบียนนี้. การให้บริษัทนั้นเข้าจัดการเองยังต้องตัดสินนโยบายแยก.

**Database Schema Modified: NO · SQL Applied: NO · Review Actor Migration Required: YES หากต้องเปิด Super Admin Review.** `JobPostingReview` ปัจจุบันบังคับ Staff FK; Admin Review จึงคืน 503 `ADMIN_REVIEW_ACTOR_PENDING` หลังตรวจ permission และไม่มีปุ่ม Review ที่ใช้ได้. ไม่ใช้ AdminAuditLog แทน Review History หรือปลอม Staff. [Design / SQL Proposals / Coordinated Source Changes](docs/database/F05_REVIEW_ACTOR_DESIGN_2026-11-29.md) ต้องตรวจรับก่อน; **ไม่ให้รัน Mutation SQL ตอนนี้ และ SQL อย่างเดียวไม่เปิด Review**. Models/Integrity Definitions จริงคงเดิม.

ตรวจรับตาม [Manual Checklist 78 กรณี](docs/testing/F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md); ทุกข้อ NOT TESTED / PENDING USER RESULTS โดย SA-07/SA-08 และส่วน Admin Actor ของ SA-09 ยังขาด Implementation เพราะ Review Actor Blocker. รายการไฟล์/ข้อจำกัดอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). ไม่แก้ SMTP/Email Template/Environment/Flags/Tracker/Dependencies; ไม่ Commit/Push/PR. NEXT TASK: Await User Manual Acceptance for F05 + T03 + Super Admin Integration และ Review Actor design approval; ไม่เริ่ม Requirement ถัดไป.

## Company Management Magic Link Email — O02 Enhancement — 29 พฤศจิกายน 2026

**Source: IMPLEMENTED · O02 Email EM01–EM18: NOT TESTED / PENDING USER ACCEPTANCE. Tests: NOT RUN — USER-OWNED TESTING.** `sendCompanyManagementEmail()` ใน `backend/src/services/email.service.js` ใช้ Template HTML แบบ Table/Inline CSS, กว้าง Fluid 100% สูงสุด 600px พร้อม Outlook Wrapper และ Plain Text Alternative. มี Header Navy/Text Branding **CWIE-IT CoopConnect / ระบบจัดการสหกิจศึกษา**, คำแนะนำ, Company Cards/CTA, Security Notice และ Footer หน่วยงานพร้อมปีปัจจุบันตาม Asia/Bangkok. ไม่พึ่งรูปภาพ/localhost Image URL/Web Fonts/Attachments/Tracking.

Subject คง **ลิงก์จัดการสถานประกอบการ | CWIE-IT CoopConnect** ซึ่งตรง Requirement อยู่แล้ว; ตั้ง Sender Display Name เป็น **CWIE-IT CoopConnect** เฉพาะอีเมล Management นี้โดยคง Address จาก `SMTP_FROM` และ Transport Configuration เดิม. อีเมล Mentor/O03 Verification/Supervision ไม่เปลี่ยน Template หรือ Sender. `requestLink()` ส่งชื่อ/จังหวัด/ที่อยู่เป็น Display Metadata แทนชื่อที่ต่อ Company UUID; ไม่เปลี่ยน Query/Token Generation/Scope. ชื่อและจังหวัดซ้ำกันแสดงที่อยู่เดิมเพิ่มเติมเพื่อแยก Card และยังส่งครบทุกบริษัทตามลำดับเดิม ไม่ Merge/เลือกบริษัทแทนผู้ถือ Mailbox.

HTML Escape ชื่อ/จังหวัด/ที่อยู่และ URL Attribute; Raw Company UUID ไม่ถูกเพิ่มเป็น Display Text และ Magic Link อยู่เฉพาะ CTA `href` ใน HTML. Plain Text ยังคง URL จริงของแต่ละบริษัทตาม Contract. URL Builder/Hash Parameter/Raw Token เดิม, Link TTL 15 นาที/Single-use/Hashed Storage/Explicit Confirmation ก่อน POST Exchange/Session 8 ชั่วโมง/Revocation/Cookie/Rate Limit คงไว้ทั้งหมด. การ Render ไม่สร้างหรือ Consume Token. Compatibility ของ Gmail Desktop/Mobile, Outlook, Apple Mail และ Local Preview ยังรอผู้ใช้ตรวจตาม [O02 Email Checklist ใน Current Handoff](HANDOFF_fitm-intern.md).

Database/Configuration/Tracker/Commit/Push: **NONE**. **NEXT TASK: F05 — Staff Company Management (Awaiting User Instruction)**; ยังไม่เริ่ม F05.

## Company Server-side Pagination Hotfix — O02 — 28 พฤศจิกายน 2026

**Source Implementation: IMPLEMENTED · Previous 5 Records/Page Blocker: RESOLVED IN SOURCE · Runtime PG01–PG15: NOT TESTED / PENDING USER RESULTS. Tests: NOT RUN — USER-OWNED TESTING.** งานนี้อนุญาตเปลี่ยน Backend/API เฉพาะ Pagination แทนข้อห้ามของงาน CSS รอบก่อน. `GET /api/company-management/jobs` เพิ่ม Optional `limit`; Dashboard ส่ง `limit=5` ผ่าน `loadJobs()` ทุกครั้ง รวม Initial Load/Page/Search/Status/Retry/Refresh หลัง Create/Edit/Withdraw. ไม่มี Client-side Slice/โหลดทั้งหมดเพื่อแบ่งหน้า และไม่เปลี่ยน UI เดิม.

| Query | Contract |
| --- | --- |
| `page` | Optional, Default 1; จำนวนเต็มบวกแบบ Decimal String ตาม Guard เดิม 1–999999 |
| `limit` | Optional, Default 10; Decimal String จำนวนเต็ม 1–50 รวม 5; ค่านอกช่วงถูกปฏิเสธ ไม่ Clamp |
| `q`, `status` | Search/Filter เดิมก่อน Count/Limit ภายใต้ Company เดียวกัน |

Validation ปฏิเสธ Blank/Whitespace/Signed/Fraction/Exponent/Leading Zero/Trailing Text/Array/Object; `limit` ผิดได้ HTTP 400 `{code:'COMPANY_LIMIT_INVALID',message:…}`, `page` ผิดใช้ `COMPANY_PAGE_INVALID` เดิม. ไม่ใช้ `parseInt`; Query Keys อื่นยังถูกปฏิเสธ และไม่รับ Company ID จาก Query. Response เดิม `{items,pagination:{page,pageSize,totalItems,totalPages}}`; `pageSize` คือ Limit จริง, Total Pages จาก Filtered Total และ Offset `(page-1)*limit`. ไม่ส่ง Limit ยังคง 10 สำหรับ Consumer เดิม.

คง `company_id` จาก Management Session ใน WHERE ร่วม Count/Rows, Context Guard/Cookie/Rate Limit และ Sort `submitted_at DESC, id ASC`. Backend Clamp หน้าที่เกินหน้าสุดท้ายตามจำนวนจริง; Frontend ใช้ Returned Page/Metadata, Numbered/Previous/Next/Ellipsis/Filter Persistence/Serial Guards/Empty 0–0 เดิม. Deployment ต้องใช้ Backend ที่รับ `limit` คู่กับ Frontend รอบนี้; Backend รุ่นก่อนจะปฏิเสธ Query ใหม่ด้วย 400. รายละเอียดและ [PG01–PG15 Manual Checklist](HANDOFF_fitm-intern.md) รอผู้ใช้ตรวจจริง. Database/Configuration/UI/CAPTCHA/SMTP/Ownership Policies ไม่เปลี่ยน; ไม่มี Commit/Push.

## Company Dashboard CSS & Pagination Refinement — O02 — 28 พฤศจิกายน 2026

**Frontend Refinement: IMPLEMENTED · 5 Records/Page: IMPLEMENTED IN SUBSEQUENT PAGINATION HOTFIX ABOVE · DT01–DT16: NOT TESTED / PENDING USER RESULTS. Tests: NOT RUN — USER-OWNED TESTING.** ผู้ใช้รายงานก่อนงานนี้ว่าเพิ่มประกาศผ่าน Modal สำเร็จ 2 ตำแหน่ง (Database Administrator Intern / Mobile Application Developer Intern); Dashboard มีทั้งหมด 4 รายการ แยกเป็นรอยืนยันอีเมล 2/รอพิจารณา 2. นี่เป็นหลักฐานจากผู้ใช้ ไม่ใช่ผลทดสอบของ Codex หรือการตรวจรับทุกกรณีของ Modal/Dashboard.

Submission Banner ระหว่าง Session Information และ Summary ใช้ Mail Check/Refresh Icons, Light Blue/Outline Action และ Warning เมื่อ Backend ระบุว่าส่ง Email ไม่สำเร็จ; Replay แสดงว่าพบคำขอเดิมโดยไม่เดาผลส่งครั้งก่อน. แสดงเฉพาะ Submission ID ที่ได้จาก Create/Replay ใน Session หน้านี้ ตาม State เดิม ไม่สร้าง Success จากจำนวนประกาศหรือคืน Banner หลัง Reload โดยเดา. Resend ใช้ Endpoint/ID/Rate Limit เดิม พร้อม Busy และ Generation Guards. ตารางใช้ Padding 12px/Vertical Middle/Medium Primary Title/วันที่รองใต้ชื่อ/Quota Alignment/Hover; เมนู Ellipsis มี Accessible Label และใช้ Body Portal เดิม. Pending Email ใช้ Blue แยก Pending Review Amber พร้อมข้อความไทยทั้ง Badge/Summary. Sidebar รวมที่อยู่ครบเป็นส่วนเดียว ลดช่องว่าง และ Email ยังคัดลอกได้/Read-only.

**Previous Blocker — resolved in subsequent Source Hotfix:** รอบ CSS เดิม Backend รับเฉพาะ `page/q/status` และกำหนด 10 จึงยังทำ 5 ไม่ได้ตามข้อห้ามรอบนั้น. งาน Server-side Pagination ที่ได้รับอนุมัติถัดมาเพิ่ม `limit` 1–50/Default 10 และ Frontend ส่ง 5 แล้วตามหัวข้อด้านบน. Numbered/Previous/Next/Ellipsis/Metadata/Filtered Total/Stable Sort และ Empty State เดิมคงอยู่. DT/PG Runtime ยังรอผู้ใช้ ไม่ยก Source Change เป็นผลทดสอบ.

คง Modal Hotfix ทั้ง Pointer Events/Header/Footer/Body Scroll/Close/Cancel/Escape/10 Positions/Focus/CAPTCHA/Idempotency. งาน CSS รอบนี้ไม่มี Backend/API Changes; การเปลี่ยน Pagination Backend ถัดมาแยกไว้ด้านบน. ไม่มี Database/SQL/Configuration/F07 Changes หรือ Commit/Push.

## Company Management Modal Interaction Hotfix — O02 — 28 พฤศจิกายน 2026

**Source: IMPLEMENTED · Runtime Acceptance MD01–MD16: NOT TESTED / PENDING USER RESULTS. Tests: NOT RUN — USER-OWNED TESTING.** ผู้ใช้รายงานหลัง Redesign ว่า Edit/Create Modal เปิดได้แต่คลิกปิด/เพิ่มตำแหน่งไม่ได้ และปุ่มด้านล่างเข้าถึงยาก. พบสาเหตุจาก Source: Shared Content Modal ย้าย Overlay เข้า `.app-feedback` ที่ใช้ `pointer-events:none` แต่ Company Overlay ไม่ได้เปิด Pointer Events กลับ. แก้เฉพาะ `.company-modal-overlay` ให้ใช้ `pointer-events:auto`; ไม่แก้ Shared Feedback/F07 หรือ Global CSS.

Company Modal ใช้ Flex Column สูงสุด 90dvh/กว้างสูงสุด 960px แยก Header และ Footer ที่ไม่เลื่อนจาก Body (`min-height:0; overflow-y:auto`). Footer ของ Edit Company/Edit Job/Create อยู่ใน Focus Trap เดิม โดย Submit Button ผูกกับฟอร์มผ่าน Native `form` Attribute เพื่อคง Validation/Submit Contract; Detail Actions อยู่ใน Footer เช่นกัน. Create แสดงจำนวนตำแหน่งที่เพิ่มจริงจาก Cards เดิม (สูงสุด 10). Cancel/X/Escape ใช้ Discard Confirmation เดิมเมื่อมีข้อมูลค้าง; Read/CAPTCHA Loading ไม่ล็อกการปิด แต่ Confirmation/Mutation ยังป้องกัน Double Submit. ปิดแล้ว Dispose CAPTCHA/Address Controls, ล้าง Footer/Busy State และข้าม Detail Response ที่มาถึงภายหลังด้วย Serial Guard เดิม.

ฟอร์มและ Footer ถูกติดตั้งก่อนเริ่ม CAPTCHA โดยไม่แก้ Loader/Retry/Siteverify; Submit ยังต้องใช้ Token ปัจจุบันจริง. Error ที่กู้คืนได้ไม่สร้างฟอร์ม/Submission Key ใหม่หรือทิ้งค่าที่กรอก. Backend/API/12 Categories/Legacy Edit Permissions/Session/Ownership/Idempotency และ Dashboard เดิมคงไว้. Source Review ไม่ใช่ผลทดสอบ Runtime; ผู้ใช้ตรวจ [MD01–MD16 ใน Current Handoff](HANDOFF_fitm-intern.md) รวม Save/Create/CAPTCHA/เปิดปิดซ้ำ/Focus/Mobile 320–390px ต่อเอง.

## Company Management UX/UI — O02/O03 — 28 พฤศจิกายน 2026

**Frontend Source: IMPLEMENTED · UX01–UX20: NOT TESTED / PENDING USER ACCEPTANCE. Tests: NOT RUN — USER-OWNED TESTING.** หน้า Email Verification ใช้การ์ดกลางหน้ารวม Management CTA และ Progress ที่แสดงเฉพาะ Backend ยืนยันสำเร็จ; ปุ่มจัดการเปิดหน้าขอ Magic Link เดิม ไม่มีการสร้าง Session อัตโนมัติ. หน้า Company Management แยก Access Card, Generic Request Submitted, Explicit Magic Link Confirmation และ Dashboard โดยใช้ Branding/Tokens/Outline Icons/Shared Feedback เดิม ไม่เพิ่ม Dependencies.

Dashboard ใช้ Container สูงสุด 1440px, Blue Hero, ข้อมูลบริษัท/วันหมดอายุ Session และสรุปเจ็ดสถานะจาก API จริง; Sidebar บริษัท 320px และตารางประกาศที่เปลี่ยนเป็น Cards บน Mobile. ค้นหา **ชื่อตำแหน่ง** และกรองสถานะที่ Backend ก่อนแบ่งหน้า จึงค้นหาข้ามหน้าข้อมูลได้ตาม Contract เดิม; ไม่เพิ่มการค้นหาหมวดหมู่. เมนูลอยและ Dialog ใช้ Shared Focus/Confirmation เดิม; สิทธิ์ Edit/Withdraw และ Resend รอยืนยันยังขึ้นกับ Backend. ฟอร์มงานใช้ Catalog 12 หมวดเดิมและรักษา Legacy Edit Exception. Edit Company ใช้ Address Cascade เดิมเฉพาะเมื่อจังหวัด/อำเภอ/ตำบลเดิมตรงกับ Dataset ครบ; ถ้าไม่ตรงจะรักษาค่าเดิมในช่องข้อความ ไม่ล้างที่อยู่และไม่เปลี่ยน Payload. Email อ่านอย่างเดียว.

Access Card ใช้ CAPTCHA จริงและ Warning/Manual Retry Presentation ร่วมกับ Public Recruitment โดยคง Email ที่กรอกและ Loader/Watchdog/Token/Retry Guards เดิม. Initial Visitor ไม่ถูกแสดงว่า Session หมดอายุ; ใช้ข้อความหมดอายุเมื่อรู้ Expiry ของ Session จริง. Request Submitted เป็นข้อความกลางตาม API ไม่รับรองการส่งถึง Inbox และไม่แสดงบริษัทก่อน Backend อนุญาต. Magic Link ยังต้องกดยืนยันเอง ใช้ได้ครั้งเดียวภายใน 15 นาทีและ Session 8 ชั่วโมงตาม Backend. Responsive Rules ครอบคลุม Desktop/Tablet/Mobile; Layout/Keyboard/CAPTCHA/Workflow หลังปรับยังต้องผู้ใช้ตรวจจริง.

**USER-REPORTED RUNTIME EVIDENCE — 28 พฤศจิกายน 2026, ก่อน Redesign:** ผู้ใช้ยืนยัน Migration Category สำเร็จ, ส่งประกาศ/ได้รับอีเมล/ยืนยันอีเมลได้, ขอและได้รับ Magic Link, ยืนยันเข้า Dashboard ได้ และเห็นทั้งหมด 2 รายการ/รอพิจารณา 2 รายการ. เป็นหลักฐานจากผู้ใช้ ไม่ใช่ผลทดสอบของ Codex และยังไม่ใช่การตรวจรับ Company Management ทุกกรณีหรือ UI รอบนี้. Checklist UX01–UX20 และไฟล์ที่เปลี่ยนอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). Backend/SQL/Configuration ไม่เปลี่ยนในงาน Redesign นี้.

## Job Category CHECK — Source Implementation — 28 พฤศจิกายน 2026

**Source Implementation: IMPLEMENTED · Database Migration: COMPLETED (USER-REPORTED, 28 พฤศจิกายน 2026) · Full Runtime Acceptance: PENDING USER RESULTS.** ผู้ใช้ยืนยัน Migration สำเร็จในงาน UX/UI ถัดมา ตามหลักฐานด้านบน. หลักฐาน pgAdmin **ก่อน Migration** คือ PostgreSQL 16 / `intern_system.public.job_postings.category` VARCHAR(64), CHECK ห้าหมวดเดิม, `information_technology` 4 รายการ/`design` 1 รายการ รวม 5 รายการ. ไม่ถือเป็นจำนวนข้อมูลปัจจุบันหลังใช้งาน และ Codex ไม่ได้ Query/Test ฐานข้อมูล.

`backend/src/db/postgresIntegrity.js` สร้างเฉพาะ `job_postings_category_check` จาก `READABLE_JOB_CATEGORIES` (12 ใหม่ + 5 Legacy) โดย Escape SQL Quotes และใช้ Text Cast ชัดเจน. Model ใช้ Constant เดียวกันอยู่แล้ว; Frontend Catalog มีชื่ออังกฤษ/Storage Values ตรงกับ 12 หมวดใหม่ และ Backend Create Validator ยังคงรับเฉพาะ 12 ใหม่. Legacy Detail/Search/Edit Contract เดิมคงอยู่ ไม่มีการเปลี่ยนข้อมูลเก่า. ไม่เปลี่ยน CHECK ของ quota/work_days_per_week/status, Column Type หรือ Runtime Startup.

ไฟล์ SQL ที่ส่งมอบในงาน Migration เดิม (เก็บประวัติ ไม่ต้องรัน Migration ซ้ำจากงาน Redesign; การใช้งานเดิมแยกทีละไฟล์):

1. [Read-only Verification / Preflight](docs/database/JOB_CATEGORY_CHECK_VERIFICATION_2026-11-28.sql) — ใช้ก่อนและหลัง Migration; ตรวจ Target/Column/Constraint Definitions/Counts.
2. [Final Migration SQL](docs/database/JOB_CATEGORY_CHECK_MIGRATION_2026-11-28.sql) — Transaction, Target PostgreSQL 16/intern_system/VARCHAR(64), Existing Validated Category-only CHECK, Expected 5 Rows, Row/Other-Constraint Preservation, Lock Timeout 5s/Statement Timeout 60s. ACCESS EXCLUSIVE บล็อกการเข้าถึงตารางชั่วคราว จึงรันในช่วงที่พร้อมรับ Lock. ถ้าข้อมูลเปลี่ยนจาก 4+1/Definition ต่าง/Lock ไม่ได้ให้หยุดทบทวน ไม่แก้ข้อมูลหรือถอด Guard เพื่อฝืนผ่าน.
3. [Optional Rollback SQL](docs/database/JOB_CATEGORY_CHECK_ROLLBACK_2026-11-28.sql) — ใช้แยกเมื่อจำเป็นหลัง Commit และไม่มี Non-legacy Rows เท่านั้น; หากมีหมวดใหม่จะปฏิเสธโดยไม่ลบ/Map ข้อมูล. ก่อน Commit ใช้ `ROLLBACK;` แทนไฟล์นี้. หลังคืน CHECK เดิม ต้องคืน Source Definition ให้ตรงกันตามขอบเขตที่อนุมัติและฐานข้อมูลจะกลับไปปฏิเสธหมวดใหม่.

SQL Migration เปลี่ยน Guard เดิมที่เทียบ Serialized SQL แบบ Exact String เป็นการให้ PostgreSQL Parse Actual/Expected CHECK บน Empty Session-local Temp Table ที่ใช้ Column Types/Collations เดียวกัน แล้วเทียบ `pg_get_expr()` ตามวิธีของ `initialize.js`. ต้องมี TEMP Privilege; Temp Table ไม่คัดลอกข้อมูลและถูกล้างตอนจบ Transaction. ไม่ตัดวงเล็บ/Type Cast หรือ Whitespace ภายใน Literal เพื่อเดาความเท่ากัน. Parser Output ยังต่างให้หยุดตรวจ ไม่ยอมรับ Expression ต่างโดยอัตโนมัติ. Final CHECK และ Source ใช้ Text Cast/ลำดับเดียวกันเพื่อเลี่ยง Cast Representation Drift; ไม่อ้างว่าตรวจพิสูจน์ทุก Expression ที่อาจให้ผลเท่ากันได้.

`initialize.js` มีวิธี Parse ดังกล่าวแล้วจึงไม่แก้เพิ่ม. Startup ของ `app.js` เรียกเพียง `authenticate()` ไม่สร้าง Schema; Manual Initialization ใช้นิยามใหม่ แต่ **ไม่ใช้ db:init/Force Sync/Reset เพื่อ Apply งานนี้**. ผู้ใช้รายงานว่า Apply Migration แล้ว; Codex ไม่เชื่อมต่อเพื่อยืนยันซ้ำ. แนวทาง SQL เดิมหาก Error คือ `ROLLBACK;` ก่อนทำรายการอื่น. ไม่เพิ่ม Migration Runner/Ledger และไม่มี SQL ที่ Codex Apply เอง.

**Tests: NOT RUN — USER-OWNED TESTING.** Codex ไม่ได้ทดสอบ SQL/Runtime/Parser Equivalence; ผล Migration/Submit/Email ที่ผู้ใช้รายงานแยกไว้ด้านบน. การตรวจรับ Reject Legacy สำหรับ Create/Legacy Edit และกรณีอื่นยังรอผลผู้ใช้. Environment Configuration/Keys/Flags/Project Tracker/Commit/Push ไม่เปลี่ยน.

## O01/O03 Submission & Email Verification Hotfix — 28 พฤศจิกายน 2026

**APPLICATION SOURCE IMPLEMENTED — PENDING FULL USER ACCEPTANCE. Tests: NOT RUN — USER-OWNED TESTING.** รายงานก่อน Hotfix: ฟอร์มครบ 100%/สองตำแหน่ง/รับรวมหกคน แต่ส่งไม่ได้และขึ้นข้อความเชื่อมต่อผิดพลาด. ยืนยันจาก Source ว่าเดิม HTTP 500 ถูกแสดงเป็น Network Error, Axios Error Normalization ทิ้ง Transport Code และ Public Submission ไม่มี Key กันซ้ำ; **ยังยืนยันต้นเหตุเฉพาะของเหตุการณ์นั้นไม่ได้**. ต่อมาผู้ใช้ยืนยัน Migration/Submit/รับและยืนยัน Email สำเร็จตามหลักฐานก่อน Redesign ด้านบน; ไม่ถือว่า SMTP/Network/Configuration เป็นสาเหตุโดยไม่มีหลักฐาน และยังไม่ตรวจรับทุกกรณี.

Public Form เพิ่ม `submissionKey` แบบ UUID v4 สุ่มหนึ่งค่าต่อ Form Instance และใช้ค่าเดิมทุก Manual Retry. `POST /api/job-submissions` ต้องรับ `{submissionKey,company,jobPostings,captchaToken}`; Backend/Frontend ต้องใช้ Source รุ่นเดียวกัน (Client เก่าไม่มี Key จะได้ Validation Error ก่อน Siteverify/Database). Backend Derive Submission UUID จาก Hash ของ Key ที่ไม่เปิดเผยใน Response และใช้ Primary Key เดิมกัน Concurrent Duplicate; Transaction ที่แพ้ Rollback Company/Jobs ด้วย. Retry คำขอเดิมตรวจข้อมูลบริษัท/รายการงาน/Work Modes ตรงเดิมก่อนคืนรายการเดิมพร้อม Recovery Cookie; รหัส 409 `SUBMISSION_KEY_CONFLICT` เมื่อ Key เดิมแต่ข้อมูลต่าง ไม่สร้าง/เขียนทับข้อมูล. ทุก POST ยังต้องมี CAPTCHA ใหม่ที่ผ่าน Siteverify จริง. ไม่มี Schema/SQL Apply หรือ Idempotency Ledger ใหม่.

Response: **201** = บันทึกแล้วและ SMTP รับ Email (`emailSent:true`), **202** = บันทึกแล้วแต่ส่ง Email ไม่สำเร็จ (`emailSent:false`, ใช้ Resend), **200 + alreadyRecorded:true** = คำขอนี้มีอยู่แล้ว ไม่สร้างข้อมูล/ส่ง Email/หมุน Verification Token ซ้ำอัตโนมัติ และไม่อ้างว่ารู้ผลส่ง Email ก่อนหน้า. Frontend ตรวจ Response Contract และอ่าน `emailSent` จริง. Post-commit SMTP failure ไม่ทำให้ส่ง Form ใหม่; Recovery Cookie/Origin Guard/Token Rotation ของ Resend เดิมคงไว้. SMTP acceptance ไม่รับรอง Gmail Inbox Delivery.

Recruitment Submit/Resend ใช้ Request Timeout 60 วินาทีเฉพาะสองคำขอนี้; SMTP Company Verification จำกัด Connection/Greeting/Socket Timeout 8/8/10 วินาทีและตรวจ `accepted` ก่อนรายงานส่งสำเร็จ. ไม่แก้ Mentor/Magic Link Email transport defaults หรือ Provider Credentials. Verification URL ยังเป็น `/src/recruit_student/recruit_verify_email.html?token=…` ที่สร้างจาก `FRONTEND_URL`; Verify ยังเปลี่ยนเฉพาะ Jobs รอยืนยันเป็น `pending_review` ตามเดิม ไม่มี Bypass Staff Review.

Feedback แยก Network/CORS ที่ Browser แยกสาเหตุไม่ได้, Timeout, Validation, CAPTCHA, Rate Limit, Disabled Service, Database/Server, Category Schema และผลการบันทึกที่ยังไม่ทราบ. Error Response เพิ่ม `code/stage/submissionState`; Development Diagnostics แสดงเฉพาะ Endpoint คงที่/HTTP Status/Allowlisted Code/Stage/State ไม่แสดง Payload/PII/Keys/Tokens/URLs ของลิงก์ลับ. Backend Debug เฉพาะ `NODE_ENV=development`; Frontend เฉพาะ `import.meta.env.DEV`.

CAPTCHA Retry เฉพาะ Public Sidebar แสดง Warning Card สีเหลืองอ่อน หัวข้อ `กรุณายืนยันความปลอดภัยอีกครั้ง` และคำอธิบาย `ข้อมูลที่กรอกไว้ยังคงอยู่ กรุณายืนยันใหม่ก่อนส่งข้อมูลอีกครั้ง`; ปุ่ม `ลองยืนยันอีกครั้ง` เต็มกว้างพร้อม Refresh Icon. ไม่แสดง Warning ใน Loading/Awaiting/Verified ปกติ, Error แยกตาม Provider เดิม, ไม่มีช่อง Widget ว่างเมื่อ Cleanup แล้ว และหลังบันทึกแสดงสถานะ `submitted` แทนการอ้าง Verified ขณะที่ Token ถูกใช้แล้ว. Named Loader/Manual Retry/Watchdog/Stale Callback/Light/Normal-Compact/Siteverify guards คงเดิม ไม่มี Auto Retry Loop.

**ผู้ใช้ตรวจ Runtime Configuration เองโดยไม่เผยแพร่ค่า:** ใช้หน้าและ API บน `localhost` ตามมาตรฐานเดิม; ตรวจ Browser Network ว่าคำขอส่งไป API URL ที่ Browser เข้าถึงได้ (`VITE_API_URL`, fallback `http://localhost:5000`) และบันทึกเฉพาะ Status/Code/Stage. ตรวจ `FRONTEND_URL` ให้ตรง Origin ของหน้าและ Recovery Cookie แบบ SameSite=Lax/HttpOnly; CORS ไม่ได้เปิดทุก Origin และ Resend ต้องตรง `FRONTEND_URL` โดยเฉพาะ. ตรวจสถานะ Recruitment flag ตามการตั้งค่าที่อนุมัติไว้ ไม่เปิดเอง; ตรวจ Hostname/Action/Site-Key คู่ Secret-Key ของ Turnstile โดยไม่แสดงค่า. ตรวจชื่อ Config SMTP_HOST/PORT/SECURE/USER/PASS/FROM และ FRONTEND_URL กับข้อกำหนดผู้ให้บริการ; สำหรับ Gmail ตรวจ SMTP authentication/App Password ตามนโยบายบัญชี และ Spam/การรับจริงด้วยตนเอง. ไม่มีการอ่าน/แก้ `.env` หรือเชื่อมต่อ SMTP/Cloudflare/Database โดย Codex.

Key/Draft อยู่ในหน่วยความจำของ Form Instance รวม BFCache ที่ยังอยู่ ไม่เพิ่ม Persistent Draft/Storage. ป้องกันซ้ำเฉพาะการ Retry ด้วย Key เดิม; Reload/เปิดฟอร์มใหม่จะเป็นคนละคำขอ จึงไม่ควรทำหลังผลส่งไม่แน่ชัด. ไม่มี Global Company Deduplication หรือ Auto-Link Identity. EM01–EM13 ทั้งหมด **NOT TESTED / PENDING USER RESULTS** ใน [Current Handoff](HANDOFF_fitm-intern.md). **Database Schema Changes: NONE · Configuration Changes: NONE · Git Commit/Push: NONE.**

## IT Job Categories — Week 2 — 28 พฤศจิกายน 2026

Public Recruitment และ Company Management ใช้ 12 หมวดงาน IT ที่อนุมัติ ตามลำดับใน `frontend/src/data/jobCategories.js`; ใช้ร่วมกันผ่าน `recruitJobFields.js` ทั้งเพิ่มหนึ่ง/หลายตำแหน่งและแก้ประกาศตามสิทธิ์เดิม. Placeholder `เลือกหมวดหมู่งาน`, ไม่เลือกค่าเริ่มต้น, Required/Progress ตรวจ Membership และแสดงชื่อเต็มที่เลือกใต้ช่องโดยตัดบรรทัดได้. Payload `category` ยังเป็น String โดยหมวดใหม่ใช้ชื่อภาษาอังกฤษตรงรายการเป็น Value; Names/IDs/โครงสร้าง API เดิมคงไว้. ไม่เพิ่ม Persistent Draft Storage; ค่าฟอร์มอื่นและหมวดที่เลือกไม่ถูกล้างเมื่อ CAPTCHA/Request ล้มเหลว.

Backend ใช้ `backend/src/constants/jobCategories.js` ร่วม Validator/Model validation/Search filters. สอง Catalog มีรายการตรงกันและแยกตาม Frontend/Backend Docker build contexts เดิม จึงไม่ Import Source ข้าม Container/ไม่เพิ่ม Config หรือ API สำหรับโหลดรายการ. New submissions รับเฉพาะ 12 หมวดใหม่; Company Edit ยอมคง Category เดิมเฉพาะค่าจาก Owned/Locked Row เมื่อไม่เปลี่ยนหมวด หากเปลี่ยนต้องใช้หมวดใหม่. Model เปลี่ยนเฉพาะ JavaScript validation โดยรับหมวดใหม่ร่วมกับค่าดั้งเดิมเพื่อรักษาข้อมูลเก่า ไม่เปลี่ยน Column Type หรือ Schema.

Student Job Browser มี 12 หมวดใหม่และกลุ่ม `หมวดหมู่เดิม (ประกาศเก่า)` สำหรับค้นหาข้อมูลเก่า; Backend Filter รับทั้งสองชุดโดยไม่ Map ค่า. Staff Review เดิมกรองตาม Status และแสดงหมวดใหม่ผ่าน Raw String fallback ได้ จึงไม่แก้ F07. รายละเอียด/ประวัติ/คำร้องเก่าคงเดิม; ไม่แก้ Resume Matching Algorithm หรือ Search Specialization aliases.

**สถานะล่าสุด:** `postgresIntegrity.js` สร้าง CHECK 17 ค่าจาก Catalog แล้ว แทนข้อจำกัด Source ห้าค่าของ Week 2 เดิม. **Database Migration: COMPLETED (USER-REPORTED, 28 พฤศจิกายน 2026)** ตามรายงานในงาน UX/UI; Full Runtime Acceptance ยังรอผลผู้ใช้. Codex ไม่ได้ Query/เปลี่ยน Database หรือ Apply SQL และไม่ใช้ Reset/Sync/Alter อัตโนมัติ. รายละเอียดอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

**Tests: NOT RUN — USER-OWNED TESTING.** JC01–JC11 ทั้งหมด **NOT TESTED / PENDING USER RESULTS**; Database Changes/Configuration Changes/Git Commit/Push/Project Tracker Changes: **NONE**.

## Company Identity / Self Management — O01/O02 — 28 พฤศจิกายน 2026

**SOURCE IMPLEMENTED — PENDING USER ACCEPTANCE. Tests: NOT RUN — USER-OWNED TESTING.** เปิด `/src/company_management/company_management.html` ผ่านลิงก์ในหน้าลงประกาศ/หน้ายืนยันอีเมล. บริษัทใหม่ใช้ Public Recruitment เดิม; บริษัทเดิมขอ Magic Link ด้วย Email ที่ยืนยันแล้วเพื่อจัดการ Company Record เดิม ไม่ต้องมี Username/Password.

Company 1 → หลาย Submissions → หลาย Jobs; เพิ่มได้ 1–10 Jobs ต่อ Submission โดยไม่สร้าง Company ใหม่จาก Management Workflow. ไม่ Auto-link/Merge บริษัทจากชื่อหรือ Email และไม่เพิ่ม Unique constraints. หาก Mailbox เดียวมีหลาย Company ที่ยืนยันแล้ว ระบบส่งลิงก์แยกพร้อมชื่อ/จังหวัด/Company ID ใน Email ให้ผู้ถือ Mailbox เลือกเอง ไม่เปิดเผยรายการแก่ผู้ขอที่ยังไม่ยืนยัน. Public form ยังสร้างบริษัทใหม่ได้ จึงยังไม่ป้องกัน Duplicate identity ทุกกรณี; ต้องใช้งานผ่านพื้นที่จัดการสำหรับบริษัทเดิม. Email verification ยืนยันการควบคุม Mailbox ไม่ใช่ความเป็นเจ้าของนิติบุคคล.

Magic Link ใช้ครั้งเดียวภายใน15นาที แลกเป็น Session8ชั่วโมงแบบอายุคงที่. ใช้ `company_access_tokens` เดิม purpose=`management_access`, `job_submission_id=NULL`; แยก Link/Session ด้วย Hash namespace และ independent random secrets, เก็บเฉพาะHashและผูกกับEmailปัจจุบัน. Linkเริ่มused_at=NULL/ถูกตั้งเมื่อแลก; Sessionเป็นRecordใหม่ตั้งused_atเป็นเวลาออกSession. ตรวจCompany email verification, purpose, expiry, used/revokedและHashที่Backendทุกครั้ง. Logout revoke SessionปัจจุบันในDBและล้างCookie; Sessionอุปกรณ์อื่นมีอายุของตนเอง. ไม่ใช้Application JWT/Verification Token/Recovery Capabilityเป็นManagement permission. ไม่แก้Authenticationของบทบาทอื่น.

Sessionใช้HttpOnly Cookie path=`/api/company-management`, SameSite=Lax, Secureเมื่อNODE_ENV=production. Mutationsต้องมีOriginจากallowlistเดิม; API/หน้าใหม่ใช้no-store/no-referrer และMagic Linkอยู่ในURL fragmentที่ถูกลบทันทีเมื่อหน้าอ่านค่า โดยรอผู้ใช้กดยืนยันก่อนExchange. ไม่เก็บCredentialในlocalStorage/sessionStorage. Clientส่ง`X-Company-Context`เทียบCompanyจากSessionเพื่อกันแท็บเก่าเพิ่มงานผิดบริษัท; Headerนี้ไม่ใช่สิทธิ์เข้าถึง. Backendใช้Row locks/Version checkและOwner predicates. BroadcastChannel/Focus/Visibility/30-second polling/expiry/stale-response guardsใช้เฉพาะหน้าCompany.

API prefix `/api/company-management`:

| Method | Path | Contract |
| --- | --- | --- |
| POST | `/request-link` | `{email,captchaToken}`; generic202ก่อนLookup/SMTP, CAPTCHA, IP+hashed-email limits; ไม่มีCompany enumeration |
| POST | `/exchange` | `{token}`; single-use Link→Cookie Session, atomic consume/create; raw Sessionไม่อยู่ในJSON |
| POST | `/logout` | `{}`; revoke current browser Session |
| GET/PATCH | `/me` | GETคืนCompany+expiry; PATCHรับ`{version,company:{name,phone,addressNo,moo,subdistrict,district,province}}`; Emailอ่านอย่างเดียว |
| GET | `/jobs/summary` | ยอดรวมทุกJobของCompanyและแยกStored status ไม่อิงPage length |
| GET | `/jobs?page=1&q=&status=` | Server pagination10รายการ/หน้า, count/clamp, title search/status filter |
| GET/PATCH | `/jobs/:id` | Detail+review history; PATCHรับ`{version,job:{title,category,description,quota,compensation,workDaysPerWeek,workModes}}` |
| POST | `/jobs/:id/withdraw` | `{version}`; update withdrawn/withdrawn_at ไม่ลบJobหรือReview |
| POST | `/submissions` | `{submissionKey,jobPostings,captchaToken}`; UUIDต่อแบบฟอร์มเป็นSubmission IDเพื่อRetryโดยไม่สร้างซ้ำ; ScopeมาจากSession |
| POST | `/submissions/:id/resend-verification` | `{}`; reuses Verification recovery พร้อมOwner+Session checkในTransactionเดียว |

ทุกProtected APIยกเว้นGET`/me`และLogoutต้องส่ง`X-Company-Context`จากCompanyที่GET`/me`คืนให้; ใช้Cookieผ่านcredentials. Versionอ่านจากResponseและส่งกลับตรงค่าเมื่อแก้/ถอน; staleคืน409. Scopeผิด/missingJobคืน404เหมือนกัน. Rate limitเป็นProcess-localตามInfrastructureเดิม ไม่ใช่Distributed quota. ขอLink/เพิ่มSubmission/Resendใช้flag`RECRUITMENT_SUBMISSION_ENABLED`เดิม; ไม่ได้เปิดflag.

**Lifecycle:** ทุกSubmissionใหม่ยังต้องCAPTCHA→pending_email_verification→ยืนยันEmailรายชุด→pending_review→Staff publish/rejectเดิม. Management Sessionไม่แทนการVerifyรายSubmission. แก้Jobได้เฉพาะpending_email_verification/pending_review/rejectedที่ยังไม่หมดอายุ; กลับpending_reviewเมื่อSubmission verified มิฉะนั้นคงpending_email_verification. Publishedแก้เนื้อหาไม่ได้ภายใต้ข้อจำกัดประวัติที่Reviewแล้ว; ถอนได้หรือเพิ่มJobใหม่ผ่านขั้นตอนเดิม. Withdrawn/expiredแก้หรือเปิดใหม่ไม่ได้. Withdrawจากpending_email_verification/pending_review/published/rejectedได้และไม่Hard Delete. ไม่เขียนทับCoopRequest snapshotsหรือJobPostingReview history.

**Dependencies:** Existing Models/Integrity ต้องติดตั้งตรงSource; ไม่มีSchema/SQL change. ใช้SMTP/FRONTEND_URL/JWT_SECRET/CORS/Turnstileเดิม. หน้าใหม่ต้องอยู่กับFrontend/APIแบบsame-site; productionต้องHTTPSสำหรับSecure Cookie. ไม่เปลี่ยนเป็นSameSite=Noneเพื่อข้ามDeployment policy. เมื่อBackendกำหนด`TURNSTILE_EXPECTED_ACTION` ทั้งPublic/Managementอ่านActionจากcaptcha-configโดยอัตโนมัติ; VITE_TURNSTILE_ACTIONเป็นfallbackเมื่อBackendไม่กำหนด; ไม่ได้อ่านหรือแก้Environmentจริง. Backend+Frontendต้องถูกนำไปใช้งานพร้อมกัน รวมVite entryใหม่; งานนี้ไม่Build/Restart/Deploy.

**Known limitations / Pending Decisions:** Email change/re-verification policy, Duplicate identity/หลายสาขา, Published content revisions/re-review และการเปิดJobที่ถอน/หมดอายุใหม่ยังไม่เพิ่มเอง. Management-Link Emailเป็นBest-effortหลังส่งgeneric202 ไม่มีdurable queue; SMTPขัดข้องผู้ใช้ต้องขอใหม่ตามRate limit. Expired token rowsยังเก็บไว้ ไม่มีCleanup/Schema/Auditระบบใหม่. SubmissionKeyกันซ้ำตามManagement formเดิมและPublic formตามHotfix O01/O03ข้างต้น; เปิดฟอร์มใหม่/Reloadยังไม่ใช่Global idempotency. Checklistทุกกรณีเป็นNOT TESTEDใน[Current Handoff](HANDOFF_fitm-intern.md).

### Public Recruitment Two-Column UX/UI — 28 พฤศจิกายน 2026

**Cascading Searchable Address — 28 พฤศจิกายน 2026 (แทน Province-only รอบก่อน):** จังหวัด → อำเภอ/เขต → ตำบล/แขวง ใช้ Local Dataset เดิม [fitm-th-address-2026-11-06.1](frontend/src/data/thai-addresses/README.md): 77 จังหวัดรวมกรุงเทพมหานคร, 930 District Rows, 7,436 ตำบลตาม Metadata เดิม (ไม่ใช่ผลตรวจใหม่). ชื่อเขตการปกครองจาก kongvut/thai-province-data revision `07319ed40eb3440c9a1b17cc48fa223340ddce55` (2026-10-28), MIT; ข้อมูลไปรษณีย์ร่วมจาก earthchie/jquery.Thailand.js revision `2f2737e560acc88e6bf1144e8fad3355a72d977d`, WTFPL v2. Dataset ที่ Bundle ไม่เก็บ IDs จึงตรวจชื่อภายใน Parent Row/Path เดียวกันและปฏิเสธชื่อกำกวม ไม่จับคู่ข้ามจังหวัด/อำเภอ.

ทั้งสามช่องรองรับ Partial Match/ตัดช่องว่าง/เรียงภาษาไทย, Chevron, Keyboard/ARIA และ Popup Scroll เดิม. อำเภอ Disabled จนจังหวัดถูกต้อง; ตำบล Disabled จนอำเภอถูกต้อง. เปลี่ยนจังหวัดล้างอำเภอ/ตำบล, เปลี่ยนอำเภอล้างตำบล รวมเมื่อแก้ข้อความจนไม่ตรงรายการ; ไม่ล้างข้อมูลบริษัท/งานอื่น. Required, Invalid หรือ Disabled ไม่นับว่ากรอกครบ; ตรวจความสัมพันธ์อีกครั้งก่อน Submit. Payload `province/district/subdistrict` ยังคงเป็น Thai String จาก Field เดิม. Restore ที่ Initial Mount/Pageshow เก็บเฉพาะลูกที่ตรง Parent Path, ล้างลูกที่ไม่ตรง และไม่เพิ่ม Persistent Draft Storage. Desktop เรียงบ้านเลขที่/หมู่ แล้วจังหวัด/อำเภอ/ตำบลสามคอลัมน์; Mobile หนึ่งคอลัมน์. ไม่เรียก External API/ไม่เพิ่ม Dependency/ไม่แก้ Backend. ข้อจำกัด Snapshot: สอง District Rows ไม่มีตำบล จึงไม่สามารถส่งที่อยู่จากแถวนั้นภายใต้ Strict Validation; ไม่เพิ่มชื่อหรือ Manual Fallback เอง. **Tests: NOT RUN — USER-OWNED TESTING**; Checklist AD01–AD14 อยู่ใน Handoff.

**SOURCE IMPLEMENTED — PENDING USER ACCEPTANCE. Tests: NOT RUN — USER-OWNED TESTING.** หน้า`/src/recruit_student/recruit_student.html`ใช้Form/DOMชุดเดียว: บริษัทและ1–10ตำแหน่งทางซ้าย; Summary/Completion/CAPTCHA/Submit/ขั้นตอนทางขวา. ปุ่มเพิ่มอยู่หลังJobCardสุดท้าย; Fields/Names/IDs/Required/Payload/CompanyManagementLinkเดิมคงไว้. CSSใหม่Scopeด้วย`recruit-public-page` ไม่เปลี่ยนCompanyManagement/EmailVerification/Navbar/Footer/Branding. ใช้Tokensเดิม/พื้นเรียบ ไม่มีGradientหรือAnimationเพิ่ม.

Desktop≥1280pxใช้Mainกว้างสูงสุด1400px/Grid`minmax(0,1fr) 360px`/Gap24px. SidebarStickyเมื่อความสูงทั้งชุดพอดีกับViewport โดยเว้นHeaderจริง+20pxและด้านล่าง20px; ถ้าจอสั้นหรือSidebarสูงขึ้นจากFeedbackจะเป็นStaticเพื่อเข้าถึงSubmitโดยไม่มีNestedScrollbar. Tablet/SmallDesktop768–1279pxใช้SingleColumn; Mobile320–767pxใช้SingleColumn/Static/ช่องกรอกหนึ่งคอลัมน์และSubmitเต็มความกว้างตามลำดับDOMเดิม. ResizeObserverของLayoutวัดHeader/Sidebarเท่านั้น ไม่เรียกCAPTCHAReset/Render.

LiveSummaryนับJobCardsจริงและรวมQuotaที่เป็นจำนวนเต็มบวกปลอดภัย/ผ่านValidity/ไม่มีFieldError; ว่าง/ติดลบ/ทศนิยม/ค่าที่ไม่ถูกต้องไม่นับ ไม่แสดงNaN. ยอดรวมใช้BigIntเพื่อไม่สูญเสียความแม่นยำเมื่อรวมค่าใหญ่และFormatเป็นภาษาไทย. Completion=`จำนวนRequiredControlsที่ถูกต้อง + WorkModesที่เลือกต่อJob` หารด้วย`RequiredControlsทั้งหมด + 1WorkModesGroupต่อJob` ×100 ปัดเป็นเปอร์เซ็นต์; ช่องหมู่ไม่บังคับไม่นับ และCAPTCHAไม่อยู่ในProgress. คำนวณบนFrontendทันทีเมื่อInput/Change/Add/Remove/BackendFieldFeedback ไม่มีSummaryAPIหรือDBwriteเพิ่ม.

ปุ่มส่งเปิดเฉพาะข้อมูลครบ+CAPTCHATokenพร้อม+ไม่Busy/ไม่เคยบันทึกแล้ว พร้อมValidation/Tokencheckก่อนRequestเดิม. แสดงInlineValidationเมื่อออกจากช่องด้วยRulesเดิม; Summaryอ่านValidityโดยไม่ยิงInvalidEventระหว่างพิมพ์. AccessibleProgress/FieldDescriptions/Focusเดิมคงไว้; LiveAnnouncementรวมยอดDebounce700msและไม่ประกาศข้อความเดิมซ้ำ. SendIconคืนหลังRequestล้มเหลว/Loadingเสร็จ. Summaryไม่ยืนยันผลBackendหรือการเผยแพร่ประกาศ.

**CAPTCHA Preservation / USER EVIDENCE — 28 พฤศจิกายน 2026:** ตามผลล่าสุดที่ผู้ใช้ส่งมาในคำสั่งงาน หน้า`http://localhost:5173/src/recruit_student/recruit_student.html`แสดงWidgetจริง/ยืนยันสำเร็จ/ปุ่มเปิดหลังToken และไม่พบAPI_NOT_READYหรือPOST400Loopในการทดสอบที่สำเร็จนั้น. `127.0.0.1`ยังได้110200; ใช้localhostสำหรับLocalAcceptance. เป็นผลก่อนUXรอบนี้ที่ผู้ใช้รายงาน ไม่ใช่ผลทดสอบใหม่ของCodex และยังไม่ยืนยันBackendSiteverify/FullSubmission. รอบUXไม่แก้`recruitmentCaptcha.js`/Keys/Config/Hostnames/ProviderRetryLogic; ใช้ContainerเดิมชุดเดียวและจัดDesktopให้มีพื้นที่สำหรับNormalโดยไม่Scale/Clip/CloneWidget.

Checklistงานนี้**UX01–UX24: NOT TESTED**อยู่ในCurrentHandoff โดยแยกจากUX01–UX06/CF/AR/CRของงานก่อน. ต้องตรวจResponsive/Sticky/Keyboard/ScreenReader/ProviderLayout/FullSubmissionบนBrowserจริงโดยผู้ใช้.

### Cloudflare Turnstile Integration / UX/UI — 28 พฤศจิกายน 2026

**Tests: NOT RUN — USER-OWNED TESTING.** PublicRecruitment, PublicMagicLinkRequestและCompanySubmissionใช้Widget lifecycleร่วมกันใน`recruitmentCaptcha.js`. อ่าน`GET /api/job-submissions/captcha-config`ก่อนRender: BackendExpectedActionเป็นหลัก, VITE_TURNSTILE_ACTIONเป็นfallbackเฉพาะเมื่อBackendไม่กำหนด. EndpointคืนเฉพาะAction/NULL ไม่มีKeys. SiteKeyยังมาจากVITE_TURNSTILE_SITE_KEYและSecretยังอยู่เฉพาะBackendSiteverify; strictHostname/Action checksเดิมคงไว้ ไม่Mock/Bypassหรือแก้Environment.

TokenถูกconsumeออกจากMemoryก่อนส่ง, expired/error/timeoutทำให้ใช้ต่อไม่ได้. PublicRecruitmentปิดปุ่มส่งจริงตั้งแต่HTMLจนได้Tokenปัจจุบัน และปิดอีกครั้งเมื่อTokenถูกใช้/หมดอายุ/Reset/กำลังSubmit; ตรวจTokenซ้ำก่อนส่งและกันDoubleSubmitเดิม. หลังRequestล้มเหลวเก็บDraftและล้างWidget/Tokenโดยรอผู้ใช้กดRetryก่อนเริ่มรอบใหม่; สำเร็จRemoveWidget/ปิดปุ่มส่งต่อและคงResendEmailเดิม. MagicLinkRequestและCompanySubmissionผูกปุ่มส่งกับTokenStateและBusy/Confirmationด้วย; RequestOutcomeไม่สร้างChallengeใหม่เอง. Providertimeout-or-duplicateคืน403/CAPTCHA_EXPIRED_OR_USED; malformed/missing/mismatchปฏิเสธและNetwork/Secret/Providerfailureไม่บันทึกหรือส่งEmailแทนการตรวจ. MagicLinkRequestยังมีCAPTCHA+Origin+IP/EmailRateLimit.

**Bug fix / Recruitment UX — 28 พฤศจิกายน 2026:** SharedProviderLoaderใช้ExplicitRender/Promiseร่วม/timeout15วินาที. **API Readiness Hotfixรอบล่าสุดแทนการรอ`turnstile.ready()`จากรอบก่อน:** RegisterGlobalNamedCallbackก่อนAppendScriptที่URL`api.js?render=explicit&onload=onRecruitmentTurnstileLoad<attempt>`. ResolvePromiseเมื่อProviderเรียกCallbackและมีเมธอด`render/remove/reset/getResponse`จริง; ไม่ถือGlobalobjectหรือDOMScriptloadเป็นReadinessและไม่เรียก`turnstile.ready()`. ผู้เรียกพร้อมกันใช้Promiseเดียว; APIที่พร้อมแล้วใช้ต่อโดยไม่โหลดScriptใหม่. FailureนำScriptออก/ล้างPromiseก่อนReject, Retryสร้างCallbackชื่อใหม่; Callbackเก่าเป็นNo-opและมีAttemptguard. แยก`SCRIPT_LOAD_FAILED`, `SCRIPT_TIMEOUT`, `API_READINESS_TIMEOUT`; `API_NOT_READY`ใช้เฉพาะProviderเรียกNamedCallbackแต่เมธอดยังไม่ครบ. ไม่มีFixedDelay/AutomaticRetryLoop. อ้างอิง[Cloudflare Explicit Rendering / Onload callback](https://developers.cloudflare.com/turnstile/get-started/client-side-rendering/) และ[Client-side errors](https://developers.cloudflare.com/turnstile/troubleshooting/client-side-errors/).

Widgetใช้`theme:light`, `size:normal`เมื่อพื้นที่≥300px และ`compact`เมื่อแคบกว่า; ไม่Stretch/Scale iframeหรือซ่อนCloudflareBranding. Tokenมีdeadline290วินาทีในMemory; Provider/BackendSiteverifyยังเป็นผู้ตัดสินจริง. APIของSharedHelperเดิมสำหรับMagicLink/CompanySubmissionยังใช้ได้และรองรับการรอContainerที่ซ่อนอยู่ก่อนRender. **Challenge400RetryLoopHotfix — 28 พฤศจิกายน 2026 แทนเฉพาะReset/Resize lifecycleเดิม:** คง`retry:never`, `refresh-expired:manual`, `refresh-timeout:manual`. ProviderError/Expired/Timeout/Challengeค้างเกิน120วินาทีเป็นTerminalState:ล้างToken/Timer, Invalidatecallback, RemoveWidget, DisableSubmitและรอปุ่มRetry ไม่Reset/RenderในErrorcallbackหรือWatchdog. ResetหลังRequestเป็นการเตรียมManualRetry ไม่Renderใหม่. Compactที่ยังพอดีไม่เปลี่ยนกลับNormalตามResize; Normalที่แคบกว่า300pxถูกหยุดและขอManualRetryเพื่อเลือกขนาดใหม่. หนึ่งHelperต่อContainer/Removeก่อนRetry, กันกดซ้ำระหว่างLoadingและจัดการCallbackที่เกิดภายในRenderก่อนคืนWidgetID. ไม่มีApplicationAutoRetryLoop. ช่องWidgetที่นำออกแล้วลดพื้นที่ว่างด้วยCSSเดิม; SecurityCard/Light/Shield/ThaiFeedback/Draftคงไว้.

**Provider diagnostics:** ข้อผิดพลาดแสดงรหัส6หลักจริงจาก`error-callback`; ไม่ใช้HTTP400แทนรหัส. เพิ่มข้อความเฉพาะ`400020`InvalidSiteKey/`400070`SiteKeyDisabled/`400021`RegionMismatch รวม`110100/110110/110200/110600/200500/300xxx/600xxx`เดิม. ข้อผิดพลาดLocal`CHALLENGE_TIMEOUT`แยกจากProvidercode. Developmentเท่านั้น(`import.meta.env.DEV`)มี`console.debug('[Recruitment CAPTCHA]', ...)`; เปิดระดับVerboseในConsoleเพื่อดู`instanceId/widgetId/renderCount/retryCount/hostname/providerErrorCode/errorCode/state/resetReason`. Countersเป็นรายHelper; RenderCountเพิ่มเมื่อเรียกRenderจริงและRetryCountเพิ่มเฉพาะปุ่มRetry. ไม่LogTokens/Keys/Session/Formvalues/Rawpayloads. ถ้าPOST400ซ้ำแต่RenderCountไม่เพิ่ม ให้แยกเป็นคำขอภายในProviderAttemptเดิมหรือRuntimeอื่น ไม่สรุปว่าApplicationกำลังRenderซ้ำ. ดู[Cloudflare error codes](https://developers.cloudflare.com/turnstile/troubleshooting/client-side-errors/error-codes/) และ[Retry/refresh configuration](https://developers.cloudflare.com/turnstile/get-started/client-side-rendering/widget-configurations/).

**USER EVIDENCEก่อนChallengeHotfix — 28 พฤศจิกายน 2026:** หลังNamedLoader ผู้ใช้พบChallengeเริ่มทำงานแต่Widgetไม่ปกติ/POST400ต่อเนื่องจากCloudflarechallenge-platformในChromeบน`127.0.0.1:5173`; ไม่ใช่RecruitmentBackend400/SubmitยังDisabled. ยังไม่มีProviderErrorCodeหรือRenderCountยืนยันสาเหตุจริง. Sourceก่อนแก้มีAutomaticResetจากResizeและไม่มีChallengeWatchdog แต่มีProviderretry:neverอยู่แล้ว; จึงไม่สรุปว่าKey/HostnameผิดหรือSourceเป็นต้นเหตุของทุกPOST400. ChecklistCR01–CR07ในHandoffยัง**PENDING USER RESULTS**.

**User Runtime Evidence — 28 พฤศจิกายน 2026:** ผู้ใช้เปิดRecruitmentผ่าน`127.0.0.1:5173`พบScript302→200/Globalเป็นobjectแต่`API_NOT_READY`/Widgetไม่ขึ้น และWarningเกี่ยวกับ`ready()`ก่อนScriptพร้อม; ปุ่มส่งDisabledถูกต้อง. เป็นผลที่ผู้ใช้รายงานก่อนHotfix ไม่ใช่การทดสอบCodexหรือผลหลังแก้. สาเหตุในSourceคือเงื่อนไขReadinessผิด ไม่ใช่หลักฐานว่าKeysผิด; favicon404ไม่อยู่ในขอบเขตนี้. ChecklistHotfixAR01–AR06ในHandoffยัง**PENDING USER RESULTS**.

ข้อความสถานะแยกLoading/Awaiting/Verified/Expired/Connection/Configuration/Retrying รวมIframe/Challenge/UnsupportedและแสดงเฉพาะรหัสCloudflare6หลักหรือรหัสLocalที่กำหนดไว้ ไม่มีKeys/Token/Rawproviderpayload. ตัวอย่าง`110200`ให้ตรวจAllowedHostname, `110100/110110`ให้ตรวจSiteKeyในDeploymentกับWidgetที่ถูกต้อง, `200500`ให้ตรวจIframe/CSP/Network; รหัสบอกประเภทปัญหา ไม่ยืนยันว่าสาเหตุRuntimeเกิดจากอะไร. การ์ดยืนยันใช้ShieldCheckแบบOutline/หัวข้อและคำอธิบายไทย, ลดReservedstatusspace72pxเป็นหนึ่งบรรทัดขั้นต่ำ, Widgetชิดซ้าย/Retryใต้ข้อความ. ปรับSelectedWorkMode/Validation feedback/ARIA descriptions/Focusหลังลบตำแหน่ง/HiddenRemoveButtonและReducedMotion โดยคงBranding/เมนู/1–10Jobs/ทางเข้าบริษัทเดิม.

**ผู้ดูแลตรวจConfigurationเองเมื่อพบปัญหา:** ในCloudflareDashboard→Turnstile เลือกWidgetของDeploymentและตรวจHostnamesของหน้าFrontendจริง (รวมlocalhostหากใช้Local); ตรวจว่าSiteKeyที่Frontendใช้คู่กับSecretKeyฝั่งBackendของWidgetเดียวกันโดยไม่เผยแพร่ค่า. ตรวจ`TURNSTILE_EXPECTED_HOSTNAME`ให้ตรงHostnameที่Providerคืน และActionจาก`GET /api/job-submissions/captcha-config`ให้ตรงBackendguard. ตรวจNetwork/Consoleของหน้าFrontendว่าโหลด`https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit`และiframeได้; หากDeploymentมีCSPให้ผู้ดูแลตรวจ`script-src`/`frame-src`สำหรับOriginดังกล่าวและส่วนขยาย/Proxyที่บล็อก. SourceApp/Viteที่อ่านไม่พบการกำหนดCSP แต่ยังไม่ยืนยันResponseheadersจากHosting. ต้องนำBackendconfigendpointและFrontendไปใช้งานด้วยกัน; Configอ่านไม่ได้จะไม่ข้ามCAPTCHA. งานนี้ไม่อ่าน/แก้.env/Keys/Flags/CloudflareDashboardหรือรันProviderจริง.

CompanyManagementใช้SharedDesignTokens/Font/OutlineIconsและFloatingActionMenuจากF07ผ่านImportโดยไม่แก้F07. เมนูอ่านสิทธิ์/สถานะJobจริง มีDetail/Edit/Withdrawและเหตุผลเมื่อทำไม่ได้; เก็บKeyboard/Focus/Viewportguardsเดิม. ContentModalซ่อนเมื่อConfirmationactiveแล้วResumeเมื่อCancel. Summaryแสดง“—”ระหว่างLoading/Errorโดยไม่สร้างCount, JobStatusเป็นBadgeข้อความไทย, LayoutมีTablet/Mobile/Longtext/reservedfeedback. ทุกActionเชื่อมAPIจริง ไม่มีRefresh/Placeholderเพิ่ม.

ManualAcceptanceเพิ่มเติมCF01–CF08/UX01–UX06และChecklistBugFixล่าสุดRF01–RF10อยู่ใน[Handoff](HANDOFF_fitm-intern.md): Keypair/hostname/action, missing/invalid/expired/duplicate token, Provider/network/timeout/retry/rate limit, CAPTCHAหมดอายุระหว่างConfirmation, SubmitDisabled/TokenLifecycle/Draft, FloatingMenu/SingleModal/Keyboard/320–1280px/LayoutและRegression. ทั้งหมดยัง**PENDING USER RESULTS**; ไม่ได้อ่าน.envหรือยืนยันProvider/Browserจริง. PublicSubmitสำเร็จจะซ่อนช่องWidgetที่นำออกแล้วและแสดงข้อความยืนยันส่งสำเร็จ จึงไม่เหลือช่องWidgetว่าง.

## Local Student Data Maintenance — 22 พฤศจิกายน 2026

เครื่องมือ One-shot `backend/scripts/studentDataCleanup.cjs` ใช้ Models/Primary Keys และ Foreign Keys ของฐานจริงสร้างลำดับลบ Student-owned Records โดยไม่ใช้ Email เป็นเกณฑ์. ไม่ถูกเรียกตอน Startup และไม่สร้าง Backup/Dump/Snapshot/Export. ทุกครั้งต้องตรวจ Docker Context ว่าเป็น Local Docker Desktop และ Compose Labels/Bind Mount/Network ว่าตรง Workspace นี้ก่อน; Script ไม่สามารถพิสูจน์ Docker Host Context จากภายใน Container แทนผู้ดำเนินการได้.

Windows CMD หลังตรวจ Project/Target ตามข้างต้นแล้ว (IP ด้านล่างเป็นค่าที่ตรวจจริงวันที่ 22 พฤศจิกายน 2026 ต้องตรวจใหม่เมื่อ Container เปลี่ยน):

```cmd
docker context inspect --format "{{.Endpoints.docker.Host}}"
docker inspect --format "{{json .Config.Labels}}" intern_backend intern_postgres
docker inspect --format "{{json .NetworkSettings.Networks}}" intern_backend intern_postgres
docker inspect --format "{{json .Mounts}}" intern_backend intern_postgres
set "FITM_CLEANUP_SERVER=172.18.0.5"
docker exec intern_backend node scripts/studentDataCleanup.cjs --dry-run --expect-server=%FITM_CLEANUP_SERVER%
```

Execute เป็นคำสั่งแยกที่ต้องระบุ No-backup Confirmation ชัดเจน และตรวจ Actual Environment/Schema/Dependencies ใหม่ภายใน Transaction ที่ Lock Tables ก่อนลบ:

```cmd
docker exec intern_backend node scripts/studentDataCleanup.cjs --execute --expect-server=%FITM_CLEANUP_SERVER% --confirm=DELETE-STUDENT-DATA-NO-BACKUP
```

**ผลปัจจุบัน:** PostgreSQL 16.15 `intern_system`/`public` ยืนยันแล้ว แต่ Student ทั้ง 2 บัญชีติด Course Snapshots 25 รายการที่ `coop_academic_snapshot_immutable` ห้ามลบ. Execute รอบนี้ Rollback ก่อน DELETE (`attemptedDeletes=0`). ไม่มีการปิด Trigger/Foreign Key/Guard หรือแก้ Schema เพื่อให้ผ่าน. Company ทั้ง 3 รายการเชื่อมกับ Job Catalog จึงคงไว้; ไม่ลบ Shared Job Data. รายละเอียด Counts/Protected Comparison อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

Script หยุดเมื่อมี Delete Trigger/Unknown Dependency/Shared Actor/Model PK Drift หรือ Target ไม่ตรง; ไม่ถือ Dry-run ว่าลบสำเร็จ. Company ต้องมี FK Link กับ Student-owned Scope และไม่มี Shared Dependents จึงเข้าแผนลบ. หากไม่มี Blocker จึงลบตาม FK Order, เปรียบเทียบเนื้อหา Records ที่ต้องเก็บในหน่วยความจำ และตรวจ Durable Outcome ก่อนลบเฉพาะ Regular Files ใต้ Student Owner Roots ที่ยืนยันได้ โดยข้ามไฟล์ที่ยังมีผู้ใช้อื่นอ้างอิง/Symlinks/Ownership ไม่ชัด. DB และ File Storage ไม่ Atomic ร่วมกัน; ผล Partial/Commit Outcome ไม่ชัดจะรายงานตามจริง ไม่ลบไฟล์เมื่อผล Commit ยังไม่ยืนยัน. Mutation/File Deletion Path ยังไม่ถูกใช้งานจริงในรอบนี้เพราะติด Guard. **Tests: NOT RUN — USER-OWNED TESTING.** ไม่แก้ Password UX/UI หรือ Source Features ของ Week 1.

**Root-cause diagnostics เพิ่มเติม — 22 พฤศจิกายน 2026:** Dry-run/Execute รายงาน `academicRetention` จาก Catalog จริง: Trigger Events/Function Body Match, Named FK Definitions/Actions, Nullability ของ Ownership Columns, จำนวน Request/Snapshot ต่อ Student Group แบบไม่แสดง Identity และจำนวน Shared Academic Catalogs ที่คงไว้. เมื่อพบเส้นทาง Immutable Snapshot → Required Request → Required Student ที่ยืนยันครบ จะระบุ `PENDING DECISION — IMMUTABLE HISTORY RETENTION`; Execute หยุดก่อน DELETE ด้วย `IMMUTABLE_HISTORY_POLICY_DECISION_REQUIRED`. ไม่แก้ Snapshot, ไม่เปลี่ยน Owner ไปยังบัญชีอื่น, ไม่ใช้ Cancel เป็น Account Delete และไม่สร้าง Placeholder Student เพื่อรายงานว่าลบหมด. การถอด Ownership/กำหนด Retention Owner แยกจาก Login Account หรืออนุญาต Purge ต้องเป็น Policy/Schema Decision ในอนาคต ไม่ทำในเครื่องมือนี้.

Source ใหม่ยังไม่ได้รันกับฐานจริง: Docker Inspect รอบสืบสวนล่าสุดถูกปฏิเสธสิทธิ์ จึงไม่ Retry/เปลี่ยนช่องทางเข้าฐานข้อมูล. Counts และผล Execute ข้างต้นเป็นหลักฐานจาก Maintenance รอบก่อนวันที่ 22 พฤศจิกายน 2026 ไม่ใช่ผล Runtime ใหม่. Seeder เดิมระบุ `DEVELOPMENT_RETAIN_DEMO_NO_ROW_DELETE`; Legacy Cleanup ที่เปลี่ยน Trigger Function ไม่ใช่ Lifecycle ที่ใช้ได้ภายใต้ข้อห้ามปัจจุบัน.

## Student Google Authentication / First Login UX — 21 พฤศจิกายน 2026

Student สมัครด้วย Email/Password หรือ Google ตั้งแต่ครั้งแรกได้ตาม Runtime Gates เดิม. Registration Pattern ปัจจุบันคือ `s` + รหัสนักศึกษา 13 หลัก + `@kmutnb.ac.th`; คง `@email.kmutnb.ac.th` เพื่อรองรับบัญชี/Workflow เดิม. รูปแบบอีเมลไม่ใช่หลักฐาน Enrollment หรือ Ownership. Teacher/Head/Staff ยังคง `@itm.kmutnb.ac.th` และ Hosted Domain Policy เดิม.

Google-first สร้าง Student และ Subject Mapping ใน Transaction เดียว; การ Login ครั้งถัดไปใช้ Mapping เดิม ไม่ถาม Password หรือให้เชื่อมซ้ำ. บัญชี Email/Password ที่ยังไม่เชื่อมต้อง Login ก่อน แล้วเชื่อมจาก Account Management ด้วย Current Password + Verified Google + Shared Confirmation; ไม่มี Email Auto-Link. บัญชีที่เชื่อม Google อื่นแล้วได้รับคำแนะนำให้ใช้บัญชีที่เชื่อมไว้.

ชื่อจาก Verified Claims เติมเฉพาะช่องว่าง: ชื่อไทยลง Student ตาม Validator เดิม และชื่ออังกฤษลง StudentProfile เดิม; ไม่แยก Full Name โดยเดา ไม่เปลี่ยน Student ID/ข้อมูลการศึกษา. รูปเดิมมีลำดับก่อนรูป Google; รูป Google ที่ผ่าน HTTPS Provider Host/MIME/Signature/ขนาดไม่เกิน 5 MB จะเก็บใน Private Storage และอ่านผ่าน API เดิม. ไม่มีรูปหรืออ่าน/แสดงไม่ได้ใช้ Avatar เริ่มต้น. Dashboard Refresh หลัง Confirm ใช้ Aggregate/Draft/Revision Flow เดิม. Google Account Status อ่าน Mapping จริง; Schema ไม่มี Provider Email แยก จึงแสดงอีเมลที่ยืนยันเฉพาะหลัง Confirm ในหน้าปัจจุบัน และใช้ข้อความสถานะปลอดภัยหลังเปิดหน้าใหม่.

หน้า First Login Password Change ใช้หัวข้อ/คำอธิบายเดียว และคำแนะนำสั้นว่า “รหัสผ่านใหม่ต้องมีอย่างน้อย 8 ตัวอักษร และไม่ซ้ำกับรหัสผ่านเดิม”; ข้อผิดพลาดแสดงเฉพาะเงื่อนไขที่ไม่ผ่าน โดยอธิบายขนาด 72 ไบต์/ภาษาไทยเมื่อเกี่ยวข้อง. คง Eye/Eye-off พร้อม Accessible Labels และ Actions เดิม; ไม่มีปุ่มโหลดสถานะแยก. ถ้า GET Status ขัดข้อง Action เปลี่ยนรหัสจะตรวจสถานะจริงใหม่ก่อนส่ง Password Mutation หรือผู้ใช้ออกจากระบบได้. คง Forced Change, Backend Guards และ Password Policy เดิม.

**Deployment:** ไม่เปิด Flags หรือแก้ `.env` ในงานนี้. Global และ Student Runtime Allowlists ต้องรองรับโดเมนใหม่ด้วย; `GOOGLE_STUDENT_ONBOARDING_ENABLED` ยังจำกัด Development ตามเดิม และ Hosted Domain ต้องผ่าน Allowlist จริง. รูปที่ดาวน์โหลดไม่ได้เป็น Optional Fallback; การดาวน์โหลดอาจเพิ่มเวลาภายใน Transaction สูงสุดประมาณ 5 วินาที. **Tests: NOT RUN — USER-OWNED TESTING.** รายการตรวจรับ/ข้อจำกัดอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

## Department Head Teacher Management / Search — H04 / H01 — 26 พฤศจิกายน 2026

เมนู `#headTeachers` ใช้รายการ/รายละเอียด/แก้ไขเดิม โดย H04 แก้ได้เฉพาะชื่อไทย นามสกุลไทย และสาขา. Backend ของ `PATCH /api/department-head/teachers/:id` ปฏิเสธฟิลด์อื่นทั้งคำขอ รวม Email/Password/Department/Role/Head Flag/สิทธิ์บัญชี; ตรวจ Live Head และภาควิชาของทั้งสองบัญชีใน Transaction ก่อนเขียนเฉพาะฟิลด์ที่อนุญาต. Dropdown สาขาอ่าน Catalog เดิมจาก `GET /api/department-head/me/profile-options`; Server ตรวจสาขาใหม่กับ Catalog ซ้ำ โดยคงค่า Legacy เดิมหรือ null ตาม Contract เดิมได้. Catalog ว่าง/โหลดไม่สำเร็จมีข้อความและ Retry และยังแก้ชื่อโดยคงสาขาเดิมได้ ไม่สร้าง Catalog หรือแก้ข้อมูลเดิมอัตโนมัติ.

H01 ค้นบางส่วนในชื่อ/นามสกุล/Email ร่วมกับสาขาจาก Catalog และ Active/Inactive ภายในภาควิชาที่ Backend อ่านจริง. Toolbar รอบ2มี Search Icon, Debounce350ms/Enter, ปุ่มXล้างเฉพาะคำค้นหา และล้างตัวกรองทั้งหมด; เปลี่ยนเงื่อนไขกลับหน้า1 พร้อม Sequence/Token guards ตั้งแต่เริ่มพิมพ์. `majorState=unassigned` กรอง Major null/ว่าง (รวมช่องว่าง); ส่งร่วมกับ `major` ไม่ได้. คง Empty/Loading/Error/Retry/Shared Confirmation/Dirty guard. ไม่มีปุ่ม Refresh ปกติใน H04/H01; เปิดหน้าและ Save สำเร็จโหลดอัตโนมัติ, Read-back error แยกจาก Save และ Retry ไม่ส่ง PATCH ซ้ำ. ไม่เปลี่ยน Staff F07, Self-profile T15/H05R1 หรือ Workspace Switching H05-B01.

Pagination รอบ2ใช้ `GET /api/department-head/teachers?page=...&pageSize=...` คืน Success envelope เดิมพร้อม `data: { items, pagination: { page, pageSize, totalItems, totalPages } }`. Defaultหน้า1/10รายการ; Page Sizeรองรับ10/15/20/25/50. Backendใช้เงื่อนไข Department AND Search AND Major/majorState AND Status เดียวกันสำหรับ Count/Rows ภายใน REPEATABLE READ transaction, เรียง first_name ASC/id ASC, ส่งเฉพาะหน้าที่ร้องขอ และ Clamp หน้าที่เกินไปยังหน้าสุดท้ายเมื่อข้อมูลเปลี่ยน. ไม่มีผลลัพธ์คืน page1/totalPages0/itemsว่าง. UIมีเลขหน้า/Highlight/Previous/Next และข้อความ “แสดง …–… จาก … รายการ” ตามยอดจริง. Callerเก่าที่ส่ง limit/offset ชัดเจนยังได้ Array เดิม; ห้ามผสมกับ page/pageSize. ไม่โหลดทั้งภาคมาแบ่งหน้าใน Browser. การเปลี่ยนข้อมูลระหว่างคนละคำขออาจเปลี่ยนตำแหน่งรายการตามการเรียงปัจจุบัน ไม่ได้ Freeze Snapshot ข้ามหน้า.

รูปอาจารย์ใน Table/Mobile Cards/Detail/Edit อ่านผ่าน `GET /api/department-head/teachers/:id/profile-image` ที่เพิ่มเฉพาะ Head ภายใต้ JWT/Live Head middleware เดิม; Serviceตรวจ Signed claims context/expiry/central account controls ซ้ำและอ่าน Head/TargetภายในTransactionพร้อม SHARE locks, Targetต้องอยู่ Departmentเดียวกัน. ใช้ reference ในDBและ Owner-root/realpath/filename checks ของ Private Storage เดิม. ส่ง Image bytes เท่านั้นพร้อม private,no-store/nosniff; Out-of-scope/ไม่มีบัญชี/ไม่มีรูปเป็น404แบบเดียวกัน ไม่ส่ง Internal Path. Owner-only /me/profile-image CRUD เดิมคงสิทธิ์เดิม ไม่มีHead Upload/Deleteให้คนอื่น. Frontendโหลดใกล้เข้าจอด้วยIntersectionObserver (FallbackจำกัดConcurrency4), ส่งAuthorizationผ่านBlob request, Avatar44px/object-fit:cover/วงกลม, Loading/Image-error Default fallback และAbort/Revokeเมื่อSearch/เปลี่ยนหน้า/ออกเมนู/Sessionเปลี่ยน. Shared Content Modal/Read-only Email/Field errors/Double-submit/Branding/Navbar/Sidebarคงอยู่.

Summary `GET /api/department-head/teachers/summary` ยังคงนับทั้งภาคจาก Database โดยไม่รับตัวกรองและไม่ใช้ Page length; คืน `data: { department, total, active, inactive }`, ตรวจ Scope/จำนวนก่อนแสดง และมี “—”/Retry เมื่อโหลดไม่ได้. ต้อง Deploy Backend พร้อม Frontend สำหรับ List Pagination/รูป/สรุปที่ใช้อยู่. ไม่เปลี่ยน Schema/Environment/Storage visibility หรือข้อมูลจริง. **SOURCE: IMPLEMENTED — PENDING USER ACCEPTANCE; Tests: NOT RUN — USER-OWNED TESTING.** รายการตรวจรับรอบ2/รอบ3อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

UIรอบ3ปรับเฉพาะH04/H01และSidebarของHead: Desktopใช้ปุ่มรายละเอียด/Eyeและแก้ไข/Square Penสูง36pxพร้อมข้อความ, Compact641–1199pxใช้Icon buttons36px, Mobile≤640pxใช้ปุ่มมีข้อความสูง44px. Tableใช้เส้นแบ่งอ่อน/แถวปกติประมาณ60px โดยชื่อและEmailยาวตัดบรรทัดได้และเปิดรายละเอียดอ่านเต็ม; Paginationเป็นChevrons/เลขหน้า36pxพร้อมRangeจริงเดิม. Sidebarแบ่งพื้นที่ทำงาน/จัดการข้อมูล/สลับพื้นที่ทำงาน/บัญชีผู้ใช้ ใช้Outline SVGชุดเดียวกัน ไม่มีDependencyใหม่; Desktop≥768pxย่อ264→80pxด้วยปุ่มในSidebar, Mobileใช้ปุ่มเมนูเหนือBreadcrumbเปิดDrawer/Overlayและปิดด้วยClose/Escape/Backdrop/เลือกเมนู. ใช้Shared Content Modalเพื่อFocus trap/Return/Scroll lock และเมนูDOMชุดเดิมทั้งDesktop/Drawer; Collapseเป็นสถานะUIในหน้า ไม่เขียนAuth Storage. href/Route/Head↔Teacher context/H05-B01/Session/RBAC/API/Image/Search/Server-paginationเดิมไม่เปลี่ยน. Navbar/Branding/Workspaceอื่นคงเดิม ไม่มีปุ่มRefreshเพิ่ม. **Tests: NOT RUN — USER-OWNED TESTING; PENDING USER ACCEPTANCE.**

## Staff Teacher Management / F07 — 28 พฤศจิกายน 2026

**F07 Round 8.1 — Direct Teacher Account Deletion / PENDING USER ACCEPTANCE.** ผู้ใช้เปลี่ยนนโยบายเป็นลบตรงโดย Staff ในภาคของตนเอง หรือ Super Admin ตามสิทธิ์ ยกเลิกระบบส่งคำขอ/Approval และข้อเสนอ Schema คำขอลบจากRound8. คืนปุ่มลบสีแดง/Staff DELETE API เดิม โดยต้อง inactive และผ่าน Department/Protected/Central Hold/Audit/dependency guards. ไม่มี Retention Clearance เป็นเงื่อนไขก่อนลบ. ผู้ใช้ยืนยัน Lifecycle เปิด–ปิดบัญชีผ่าน8/8จากคำสั่งRound8; ไม่แก้ Logic ส่วนนั้น. ไม่เพิ่มหรือแก้ Schema/Environment ไม่ Apply DDL และไม่แก้บัญชีจริง. **Tests: NOT RUN — USER-OWNED TESTING.**

**Department Scope — USER EVIDENCE, 27 พฤศจิกายน 2026:** ผู้ใช้ตรวจLocal DBผ่านpgAdminพบStaff2บัญชี department=NULL/position=NULL/is_active=true และTeacher23คนใช้department=`เทคโนโลยีสารสนเทศ`; ยืนยันสาเหตุตรงกับSeederเดิมไม่ส่งDepartment. ไม่ใช่DB queryหรือผลทดสอบที่Codexรัน. Docker Context `desktop-linux` ยังPermission Denied จึงไม่ได้AssignบัญชีเดิมหรือApplyDDL. ใช้ [SQLสำหรับอ่านค่าซ้ำและProposalแก้เฉพาะบัญชี](docs/database/F07_STAFF_SCOPE_REVIEW_2026-11-27.sql): MutationถูกComment ใช้Database+UUID+Email+expectedNULL+ชื่อภาคจริงที่ผู้ใช้ยืนยัน/Require1row/DefaultROLLBACK. ข้อมูลNULLข้างต้นเป็นSnapshotก่อนAssignment. **USER EVIDENCE — Round5, 27 พฤศจิกายน 2026:** ผู้ใช้ยืนยันว่าบัญชีStaffเป้าหมายได้รับมอบหมายภาควิชาเทคโนโลยีสารสนเทศแล้ว; ไม่ใช่SQLที่Codexรันและไม่ถือว่าStaffทุกบัญชีถูกAssign. ไม่Assignซ้ำ/กำหนดDefaultให้Staffทั้งหมดหรือทับDepartmentที่เปลี่ยนหลังReview.

เมนู `จัดการข้อมูลอาจารย์` / `#staffTeachers` ใน Staff Workspace ค้นหา ดูรายละเอียด เพิ่ม แก้ชื่อไทย/นามสกุลไทย/ชื่ออังกฤษ/นามสกุลอังกฤษ/คำนำหน้าวิชาการ/สาขา และปิดใช้งานอาจารย์ในภาควิชาของ Staff ที่ตรวจจาก Database. F07 ใช้ตาราง/รูป Private/Default Avatar, ปุ่มรายละเอียดและแก้ไขพร้อมไอคอน, เมนูจุดสามจุดแบบFloating PortalสำหรับReset/Deactivate/Reactivate/ลบบัญชี ตามสิทธิ์จากBackendล่าสุด และ Dialog เดียวสลับ Detail/Edit/Confirmation พร้อม Dirty/Session guards. แก้จากตารางเข้า Edit โดยตรง; ยกเลิกกลับ Detail หรือตารางตามจุดเริ่มต้น, บันทึกสำเร็จปิดแล้วโหลดตาราง/ยอดล่าสุด และบันทึกไม่สำเร็จเก็บ Draft. Detail มี Private Profile Card/ข้อมูลบัญชีแบบอ่านอย่างเดียว; Editแบ่ง3หมวด: ข้อมูลภาษาไทย, ข้อมูลภาษาอังกฤษ, ข้อมูลทางวิชาการ รวม6ฟิลด์ พร้อมข้อมูลบัญชีแบบCompact. ชื่ออังกฤษTrim/Normalizeเป็นตัวพิมพ์ใหญ่และใช้กฎTeacher Self-profileเดิม (A–Z/ช่องว่าง/ขีดกลาง/apostrophe/nullable/≤255); ไม่ส่งฟิลด์ให้คงค่าเดิม, ช่องว่างล้างเป็นNULL. Create POSTยังใช้Allowlistเดิม ไม่เพิ่มช่องอังกฤษในCreate. PATCHตรวจAdmin membershipในTransactionให้Read-onlyเหมือนDetail UI/Reset guardเดิม. Head/Admin ที่ Backend ระบุได้รับการป้องกันเป็นRead-only. Round8.1ให้ Staff ลบตรงได้ตาม guards เดิมโดยไม่ต้องมีคำขอ/Approval/Retention Clearance; [Proposalเดิม](docs/database/F07_ACCOUNT_LIFECYCLE_AUDIT_PROPOSAL_2026-11-27.md) เก็บเป็นประวัติ Schema Audit/Retention ไม่ใช่เงื่อนไขให้สร้าง Clearance ใหม่. Email เปลี่ยนได้เฉพาะตอนสร้าง ไม่รับ Password/Department/Role/Permissions จากฟอร์ม. Major เลือกจาก Catalog เดิม (หรือคงค่าเดิมตอนแก้); Title เป็นข้อความ nullable ตาม Teacher Model.

Search Debounce350msค้นชื่อ/นามสกุล/อีเมลร่วมกับตัวกรองสถานะบัญชี; Round5นำMajor filter/State/Event/Options readสำหรับSearchออกและไม่ส่งmajorในคำค้น แต่คงMajorในTable/DetailและCatalogในCreate/Edit; Clear/เปลี่ยนเงื่อนไขกลับหน้าแรก, Sequence/Token guards ป้องกันคำตอบเก่า. `GET /api/staff/teachers?page=1&pageSize=10` คืน `data: { department, items, pagination: { page, pageSize, totalItems, totalPages } }`; PageSize10/15/20/25/50, Count/Rows ใน REPEATABLE READ snapshotเดียวกัน, เรียง first_name/id และ Clampหน้าเกิน. Callerที่ส่ง limit/offsetชัดเจนยังได้Arrayเดิมและห้ามผสมPaginationสองแบบ. `GET /api/staff/teachers/summary` คืน `{ department, total, active, inactive }` ทั้งภาคไม่ใช้จำนวนในหน้า; Optionsยังคง `filter_majors` สำหรับCompatibilityของBackend แต่หน้าStaff Searchไม่อ่านส่วนนี้แล้ว; Catalog `majors` สำหรับCreate/Editคงเดิม. BackendMajor search/sharedWorkspaceอื่นไม่ถูกลบ. รูปอ่านจาก `GET /api/staff/teachers/:id/profile-image` ผ่าน JWT/Live Staff/Department/central controls และOwner-root checks; ไม่เปิดStorageหรือส่งPath, Abort/Revoke Blobเมื่อเปลี่ยนหน้า/ค้นหา/Session. โหลดอัตโนมัติเมื่อเปิดหน้าและMutationสำเร็จ; RetryเฉพาะError ไม่มีRefreshรายชื่อปกติ.

API ใช้ `GET /api/staff/teachers`, `GET /api/staff/teachers/:id`, `GET /api/staff/teachers/options`, `POST /api/staff/teachers`, `PATCH /api/staff/teachers/:id` และ `PATCH /api/staff/teachers/:id/deactivate`. Mutation ตรวจ Live Staff/Central Control/Department ซ้ำใน Transaction. Round6ปิดใช้งานเปลี่ยนเป็น `inactive` และต้องมีRevocation Storage; เพิ่มrevoked_before/versionแบบmonotonicโดยไม่แก้Central enabled จึงรักษาAdmin Holdที่มีอยู่. Native InactiveยังปฏิเสธLogin/API; งาน Advisor/นัดนิเทศที่ยังไม่เสร็จ/กรรมการสอบที่ยังไม่เสร็จ/Protected Admin Membership ได้ 409 โดยไม่ย้ายงานหรือลบประวัติ.

**F07 Account Lifecycle — Unified revision (แทนการบังคับ Super Admin ไป Recovery แยกในรอบ7.3ก่อนหน้า):** Actor access ใช้ `teachers.status`; Central permission ใช้ `admin_account_controls.enabled`. Login/API ต้องผ่านทั้ง native status และ central/session guards เดิม. `Teacher.status` ไม่ใช่ Staff/Admin `is_active`.

Root cause เดิมคือ state writers แยกกัน: Staff รุ่นเก่าเคยเขียน enabled=false เมื่อปิดบัญชี แต่ Reactivate ยอมรับเฉพาะ control=true; Super Admin เคยมี native inactive guard และรอบก่อนเพิ่ม guard บังคับให้ status API ไป Recovery เสมอ. เมื่อ Control ไม่มี record/สถานะสองส่วนไม่ตรงกันจึงมีทางที่เปิดผ่านปุ่มสถานะปกติไม่ได้. รอบนี้ให้ Shared Service เปลี่ยนสถานะตาม authority หลัง caller ตรวจ authorization/locks/version ไม่ใช้สถานะที่อีกบทบาทต้องแก้ก่อนเป็นเงื่อนไข. ไม่สรุปว่า legacy false มีที่มาจาก Staff หรือสองบัญชีในรายงานมี State เหมือนกัน.

| การกระทำอาจารย์ทั่วไป | Teacher.status | Central enabled | ผู้ตรวจสิทธิ์ / Audit |
| --- | --- | --- | --- |
| Staff Deactivate | inactive | คงค่าเดิม | Live Staff/ภาคเดียวกัน/ภาระงาน/Protected + Staff Durable Audit |
| Staff Reactivate | active | ต้องอนุญาต=true และคงค่า | Staff คนใดในภาคที่มีสิทธิ์ ไม่ผูกกับผู้ปิด + Staff Durable Audit |
| Super Admin Deactivate | inactive | false เป็น Central Hold | read+status/password/If-Match/self/protected/Advisor/governance + Admin Audit |
| Super Admin Activate, Control=true | active โดยตรง | true | read+status/password/If-Match ไม่ต้องให้ Staff เปิด Actorก่อน + Admin Audit |
| Super Admin Activate, Control=false/ไม่มี row | active โดยตรง | true/สร้างเฉพาะ row เป้าหมาย | ตรวจ state/history/department และยืนยันเฉพาะบัญชี + Admin Audit; Control=falseต้องยืนยัน release เพิ่ม |

Shared Service ตรวจ Head/Admin อีกชั้น ไม่ให้ Staff แก้ enabled เดิม และเพิ่ม cutoff แบบ monotonic/version ทุก transition; ไม่มี Password/Role/Department write. Caller คง audit ใน transaction เดียวกัน: audit/error/expiry ล้มเหลว rollback native/control/revocation ทั้งหมด. Old revoked Token ไม่คืนสิทธิ์ ต้อง Login ใหม่ตาม Forced Change/Shared Initial Password เดิม. ไม่สร้าง/เปิดบัญชีทั้งหมดหรือ backfill.

Staff endpoints `/api/staff/teachers/:id/deactivate` และ `/reactivate` รับ body ว่างเหมือนเดิม. Staff ที่ได้รับมอบหมายภาคเดียวกันเปิดบัญชีที่ Staff คนอื่นปิดได้โดยตรงเมื่อ Control อนุญาต; ไม่ต้องใช้ Super Admin ในวงจรปกติ. Control=false/missing record ยังไม่เปิดโดย Staff เพราะแยก Central Hold/Legacy origin อย่างพิสูจน์ไม่ได้ ให้ Admin ที่มี authority ตรวจเฉพาะราย โดยไม่ต้องเปลี่ยน Actorจาก Staffก่อน. Major/catalog/6fields/search/pagination/summary/Fixed Portal/Single Dialog เดิมคงไว้.

**Super Admin UI:** จัดการบัญชีผู้ใช้งาน → อาจารย์ → ดู / จัดการ. Active แสดง **ปิดใช้งานบัญชี** สีส้ม; Inactive แสดง **เปิดใช้งานบัญชี** สีเขียว. ปุ่มเปิดโหลด state/version ของบัญชีนั้น แล้วแสดงชื่อ/อีเมล/บทบาท/Department/Native/Control. กรณี Control=true ยืนยันรหัสผ่านและ Confirmation ได้โดยตรง; เฉพาะ Control=false/ไม่มี row จะแสดง latest Central/Staff history และ checkbox ยืนยันเฉพาะบัญชี โดย Control=falseต้องอนุมัติ release เพิ่ม. ไม่เปลี่ยนหน้าไปให้อีกบทบาทแก้สถานะ และไม่มีการถือว่า NULL receipt คือ Staff สั่งปิด.

UI ส่ง `POST /api/admin/accounts/teacher/:id/status` พร้อม enabled/password/confirmed และ If-Match. กรณีปกติใช้ ETag detail หรือ preflight ปัจจุบันได้; native inactive ไม่ใช่ข้อห้าม. Legacy/Control=falseต้องใช้ version จาก `GET /api/admin/accounts/teacher/:id/recovery` พร้อม reviewed=true/expected_department ตรง/current release_control_hold ที่ยืนยัน. Planผูก role/native updated_at/control+version+cutoff/latest status receipts; stale409/missing428, permission/session/password/protected guards เดิม. Head/Admin/ไม่มีDepartmentไม่ถูกแก้ข้าม guard เพื่อเปิดให้ได้. ปิดบัญชีที่ native inactive แต่Control=trueยังสามารถตั้ง Central Hold ได้จาก status API เพราะตรวจสอง fieldจริง ไม่ใช้ effective active=false เป็น no-opทั้งหมด.

`POST /api/admin/accounts/teacher/:id/recovery` เดิมคงไว้เพื่อ compatibility และบังคับ reviewed planตามเดิม แต่เรียก Teacher status handler/Shared writerเดียวกัน ไม่มีชุด business writes ซ้ำ. AdminAudit ยังใช้ action account.status พร้อม operation activate/deactivate/recover และ minimal before-after/evidence IDs โดยไม่เพิ่ม Schema/บันทึก secrets. Full Audit UI ยังคง audit.read; status preflightใช้ทั้ง accounts.read/status.

Backend ack สำเร็จแล้ว Staffโหลด Table/Summary/Detail เดิม; Super Adminโหลด Directory และ Overview Summary อัตโนมัติเมื่อมี overview.read. Summary readล้มเหลวแสดงว่ายังโหลดล่าสุดไม่ได้ ไม่ retry mutation. Editor→Confirmation เดิมใช้ตามลำดับ มีloading/double-submit/token+selection guards/ชื่อและอีเมลก่อนยืนยัน ไม่มี modal/backdropซ้อนหรือเหตุผลซ้ำ. **Tests: NOT RUN — USER-OWNED TESTING; FINAL STATUS: PENDING USER ACCEPTANCE.** Checklistทั้งสองบทบาทอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

`GET /api/staff/teachers/:id/deletion-plan` คืน `id,department,status,allowed,durable_audit_available,checks,blockers` สำหรับตรวจเงื่อนไขสด ไม่มี Clearance check/clearance_id. Staff เลือก “ลบบัญชี” จาก Detail หรือ Floating Menu เมื่อ inactive → Shared Dialog เดิมแสดงเงื่อนไขผ่าน/ไม่ผ่านและชื่อ/อีเมลเป้าหมาย → พิมพ์ DELETE ให้ตรงจึงกดยืนยันได้. `DELETE /api/staff/teachers/:id` รับ `{confirm_text:'DELETE'}` ตรวจ live Staff/Department/target/Head+anyAdmin/inactive/control.enabled=true/Audit พร้อม และ dependency checksซ้ำภายใต้ locks/transaction. Central Hold/control=falseหรือข้อมูลControlไม่พร้อมปฏิเสธ ไม่สร้างหรือปลดControlแทนStaff. สำเร็จจึง revoke cutoff/versionแบบmonotonic + Staff Durable Audit DELETE_TEACHER (reason STAFF_REQUEST, UUID target คงหลังลบ) + destroy Teacher ใน transactionเดียวกัน; ไม่ใช้ reason RETENTION_CLEARED หรือ Clearance ID. Protected403/out-of-scope404/confirminvalid400/dependencies409/Auditไม่พร้อม503. หลังBackend ackจึงปิดDialog/โหลดData Table, SummaryและPaginationพร้อมClampหน้าที่เกิน ไม่เปิดDetailของบัญชีที่ลบแล้ว; failureเก็บDialog/ข้อความและปิดทางSubmitจนตรวจใหม่.

Super Admin ใช้ **จัดการบัญชีผู้ใช้งาน → อาจารย์ → ดู / จัดการ → ตรวจผลกระทบก่อนลบบัญชี** ผ่าน `GET /api/admin/accounts/teacher/:id/deletion` และ `DELETE /api/admin/accounts/teacher/:id` เดิม. ตรวจ accounts.read/accounts.write/accounts.status/permissions.write, self/Head/anyAdmin guards, **Teacher.status=inactive**, Password Confirmation/confirmed/confirm_identifier/If-Match เดิม. ใช้ Teacher inspector เดิมร่วมกัน ตรวจ FKจริง/Model refs/App UUID+JSON/history/Google identity/Delete triggers+rules/RLS visibility/รูปและPrivate files; ไม่พึ่ง Clearance หรือ Staff Audit readiness สำหรับ Admin operation. DELETE ตรวจซ้ำภายใต้ locks ใน privileged transaction เดิม ก่อน revoke tombstone → destroy Teacher → governance → AdminAuditLog; failure rollback ทั้งรายการ ไม่ Cascade/SET NULL/unlink/purge. ไม่เปลี่ยน Deletion ของ Actor อื่น.

**Round8 request/Approval/schema proposal: CANCELLED by user — 28 พฤศจิกายน 2026.** ไม่ต้องอนุมัติSchemaหรือรอพัฒนาQueue/Approvalก่อนใช้การลบตรง ไม่มีrequest model/table/route/counterใหม่ และไม่เปิดCoopRequest Approval gateของWeek1. ตารางAudit/Retentionและประวัติเดิมเก็บไว้ โดยไม่มีClearanceเป็นเงื่อนไขลบสำหรับทั้งสองบทบาท.

[Audit DDL ที่ผู้ใช้ยืนยันว่าติดตั้งแล้ว](backend/src/db/staffTeacherLifecycle.sql) เพิ่ม StaffAccountAuditLog/StaffTeacherRetentionClearance พร้อม append-only guards และ explicit model-driven integrity เท่านั้น. Auditบันทึก CREATE/UPDATE/RESET_PASSWORD/DEACTIVATE/REACTIVATE/DELETE โดยใช้ server UUID request ID/result SUCCESS และ minimal field/status changes; ไม่มี credentials/hash/token/raw names/email. Targetไม่มีFKจึงคง Audit หลังลบ; AdminAuditLog เดิมไม่เปลี่ยน. Audit insert ล้มเหลวให้ rollback mutation ทุกแบบ ไม่ fallback console. Failed/denied attempts ไม่ใช่ success receipts.

**Permanent Delete / Retention — PAUSED ใน Round7.3:** [Clearance template](docs/database/F07_RETENTION_CLEARANCE_2026-11-27.sql) สำหรับผู้ปฏิบัติการ DB แยกหลังอนุมัตินโยบายและตรวจรายบัญชี ไม่ใช่ Staff API หรือ bulk backfill. ผูกกับ exact target timestamp/control version/cutoff และ dependency revision จาก tuple versions/Schema โดยไม่ Hash ค่า secrets. ข้อมูล application เปลี่ยนหลัง review ทำให้ clearance ใช้ไม่ได้ แม้เป็นข้อมูลอื่น; DELETE lock tables ที่เกี่ยวข้องเพื่อกัน race. เป็น V1 ที่อนุรักษ์ข้อมูลและอาจได้409/timeoutเมื่อมีการเขียนพร้อมกัน; ยังไม่ผ่าน runtime/performance acceptance. ระยะเก็บ/ผู้ดู audit/DB roles/นโยบาย name-only หรือ encrypted snapshots ยังต้องอนุมัติ. รายละเอียด deployment และ **rollback โดยเก็บตาราง/guards/audit ไม่ DROP/TRUNCATE และไม่ revive sessions** อยู่ใน [Approval package](docs/database/F07_ACCOUNT_LIFECYCLE_AUDIT_PROPOSAL_2026-11-27.md).

Staff Table Actionsใช้Eye36px/แก้ไขพร้อมข้อความ/More36pxในnowrap group; เมนูFixed Portal216pxไม่อยู่ในแถวหรือถูกTable overflowตัด. อ่านสิทธิ์ก่อนแสดงActions, Flipตามพื้นที่/Scroll, Outside/Escape/Arrow/Home/End/Tab/Focus restore และปิดเมื่อSearch/Page/Sessionเปลี่ยน. Lifecycle Confirmationใช้Dialogเดียว พร้อมProfile/Email/IconและสีActivateเขียว/DeactivateWarning/Resetน้ำเงิน/Deleteแดง, แสดงเหตุผล Reactivate ที่เปิดไม่ได้อย่างชัดเจน และซ่อนช่องพิมพ์DELETEจนกว่าเงื่อนไขBackendครบ. Successที่BackendยืนยันจึงปิดDialog/โหลดตาราง+Summary/คงStatusFilterและPagination clamp; ErrorคงConfirmationและFeedback. ไม่มีบัญชีจริงถูกเปิด/ปิด/ลบโดยCodexระหว่างพัฒนา. ขั้นตอน Delete ที่บันทึกไว้เป็นงาน Round7 ซึ่งพักการพัฒนา/ตรวจรับใน Round7.2 ไม่ใช่คำสั่งให้ทดลองลบ.

**นโยบาย Teacher Password ใหม่ — 21 พฤศจิกายน 2026:** แทนนโยบาย Pending Activation รอบก่อน. Staff สร้าง Teacher ใหม่ด้วยอีเมล `@itm.kmutnb.ac.th` เป็น `active` และ Backend Hash รหัสเริ่มต้นตามนโยบายผู้ใช้ด้วย Model Hook เดิม. Response ไม่คืนรหัส/Hash และระบุ `activation.state=password_change_required`, `login_ready=false` สำหรับการใช้งานปกติ. หลังยืนยัน Credentials ระบบพาไปหน้าเปลี่ยนรหัสครั้งแรก; JWT จำกัดอายุ 15 นาทีและเข้าถึงได้เฉพาะ Account Security/Logout จนเปลี่ยนสำเร็จ. บังคับจาก Hash ที่เก็บใน Database โดยตรง ไม่เพิ่ม Client Flag หรือเปลี่ยน Schema.

Staff Reset ใช้ `POST /api/staff/teachers/:id/reset-password` ผ่าน Confirmation: ตรวจ Scope/Head/Admin, Hash รหัสเริ่มต้นและเพิกถอน Session เดิมใน Transaction โดยไม่เปิดบัญชี Inactive/Central Disabled กลับมา. Teacher ของตนเองใช้ `GET/POST /api/teachers/account-security` และ `POST /api/teachers/account-security/logout`; ต้องยืนยันรหัสปัจจุบัน/รหัสใหม่/ยืนยันรหัสใหม่. เปลี่ยนสำเร็จให้เข้าสู่ระบบใหม่ทุกอุปกรณ์. มีส่วนความปลอดภัยใน Teacher Account เดิม; Head/Staff ไม่ได้สิทธิ์ API นี้เพิ่ม. Google Login/Linking ปฏิเสธระหว่าง Forced Change โดยคง Domain/Signature/Subject Mapping/Confirmation/Flags เดิม.

**User Decision — 27 พฤศจิกายน 2026:** ผู้ใช้รับทราบและยอมรับความเสี่ยงShared Initial Password และเลือกคงนโยบายเดิม. ไม่เปลี่ยนเป็นInvitation/Random Passwordในรอบนี้; คงHashing/Forced First Password Change/Backend prerequisite/Rate limit/Password validation/Session revocation/Protected accounts. ความเสี่ยงTakeoverก่อนเจ้าของเปลี่ยนรหัสยังมีอยู่ แต่ไม่ถือเป็นPending Decisionให้เปลี่ยนนโยบายในF07. ไม่บันทึกค่าCredential/Hashในเอกสาร.

Create/Password/Status Mutations ต้องมี `admin_account_controls` ตาม Model เดิมสำหรับ Revocation; ถ้า Deployment ไม่มีจะคืน 503 โดยไม่เปลี่ยน Schema หรือข้าม Guard. Application Audit หลัง Commit ไม่เก็บค่า Password/Hash/Token; Durable Staff Audit ยังติด FK ที่อ้างอิง Super Admin เดิม. **Known Risk:** รหัสเริ่มต้นร่วมกันเสี่ยง Account Takeover ก่อนเจ้าของเปลี่ยนรหัส แม้มี Forced Change; ไม่มี Ownership Invitation เพิ่ม จึงไม่รับรอง Production Readiness. **Tests: NOT RUN — USER-OWNED TESTING.** รายการตรวจรับรวมทั้ง 7 Requirements อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

## Department Staff Workspace — 27 พฤศจิกายน 2026

หน้า `/src/department_staff/department_staff.html` ใช้รูปแบบ Header/Sidebar/Spacing จาก Department Head และแบ่งงานตาม Hash: `#staffOverview`, `#staffCoopRequests`, `#documents`, `#staffPrerequisiteCatalog`, `#staffJobs`, `#co09Manager`, `#activities`, `#own-account`. ข้อมูลบัญชีและ Google Workspace อยู่เมนูเดียวกัน; ใช้ชื่อ/อักษรย่อจาก Staff Profile จริงและ Logout/Session เดิม. เมนู Catalog แสดงเมื่อ API คืน Program Grants; กรณีไม่มีสิทธิ์หรือโหลดสิทธิ์ไม่ได้แสดงข้อความใน Overview และยังเปิด Hash รายวิชาเพื่อตรวจสถานะ/โหลดใหม่ได้.

F07 Sidebarแบ่งพื้นที่ทำงาน/จัดการสหกิจศึกษา/จัดการข้อมูล/การสอบและกิจกรรม/บัญชีผู้ใช้; Outline SVGระบบเดียวกับHead, Desktopย่อ264→80px, Mobile Drawer/Overlay/Tab trap/Escape/Return focus และลิงก์เดิม ไม่มีเมนูสลับWorkspace. `#own-account` เป็น “ข้อมูลส่วนตัว” แบบView/Edit/Save/Cancel: `PATCH /api/staff/me` รับเฉพาะ first_name/last_name (ไม่เกิน100), first_name_en/last_name_en (nullable/A–Zตัวพิมพ์ใหญ่/ไม่เกิน255). Backendใช้Authenticated Staff IDและLive/central guards; Email/Department/Position/Role/Status/Permissionsแก้เองไม่ได้ ไม่มีMajorในSelf-profile. `GET/POST /api/staff/account-security` เป็นStaff endpointโดยเฉพาะ ใช้Password policy/Model hash hookเดิม ยืนยันรหัสปัจจุบันและเพิกถอนทุกSessionผ่าน `department_staff` account controlเมื่อเปลี่ยนสำเร็จ; ไม่มีRevocation storageให้ปฏิเสธโดยไม่เขียนPassword. Googleใช้Staff linkingเดิมและอ่านสถานะจริงจากBackend พร้อมEye icon; ไม่เปิดFlagsหรือเปลี่ยนIdentity policy.

Display fallback “เจ้าหน้าที่ภาควิชา” เมื่อpositionเป็นNULL/ว่าง/Whitespace ทั้งNavbar/Profile Header/Account Information; ค่าตำแหน่งจริงคงเดิม ไม่เขียนDB/เปลี่ยนRoleหรือJWT. Round3ผู้ใช้อนุมัติStaff photoSchemaแล้ว: Modelมี`profile_image VARCHAR(255) NULL`, defaultScopeexcludePrivate referenceและtoJSONไม่ส่งPath. [Staff Photo Deployment / Rollback](docs/database/F07_STAFF_PROFILE_IMAGE_SCHEMA_PROPOSAL_2026-11-27.md) อธิบาย [Explicit additive DDL](backend/src/db/staffProfileImage.sql) ให้ผู้ใช้ReviewและExecuteผ่านpgAdminใน`intern_system`; ไม่เพิ่มMigration runner/Startup sync/alter. **USER EVIDENCE — Round5, 27 พฤศจิกายน 2026:** ผู้ใช้ยืนยันStaff photoDDLถูกApplyและCOMMITผ่านpgAdminแล้ว; แทนสถานะPendingของรอบ3–4. ไม่Applyซ้ำโดยไม่จำเป็นและCodexไม่ได้รันDDL.

Staff Self-image APIใช้`GET/POST/DELETE /api/staff/me/profile-image` หลังJWT/Live Staff+Central controls โดยไม่ต้องมีDepartment grantสำหรับรูปตนเอง. GETคืนPrivate bytes/404เมื่อไม่มีรูป/503เมื่อColumnไม่พร้อม; POSTรับmultipart`profile_image`ไฟล์เดียวJPG/PNG/WEBP≤5MB ตรวจMIME/Extension/SignatureและOwnership/Owner root/realpath; DELETEล้างเฉพาะReference. ใช้Private root`department-staff/<Staff UUID>/profile/<random UUID>.<extension>`, No-store/nosniff ไม่มีPublic URLหรือPathในResponse. Saveล็อกStaffและสลับReferenceในTransaction ไม่ลบรูปเก่า/Staged bytesที่Commitไม่แน่นอน; Retentionเดิมคงไว้. UIใช้Photo Modal/Preview/Upload/Change/Remove/Defaultและอ่านรูปNavbarตั้งแต่เปิดWorkspace ไม่ต้องเปิดProfileก่อน; หลังSave/DeleteNavbarอัปเดตจากผลจริง. Abort reads/RevokeURLตอนแทนรูป/ลบ/Pagehide/Logout/เปลี่ยนSession, Previewล้างเมื่อปิดModalและกันLate decode. ข้อความรูปยังไม่พร้อมซ่อนเฉพาะเมื่อBackend GETยืนยันColumnพร้อม (200/404); 503ยังคงข้อความและRetry.

Seederสร้างStaffใหม่ต้องระบุ`DEPARTMENT_STAFF_DEPARTMENT`ไม่ว่างและตรงTeacher.departmentที่มีจริงในTransactionก่อนInsert ไม่มีDefault/Upsert/Backfill/แก้บัญชีเดิม. Development planอีกทางมีExplicit assigned departmentอยู่แล้วและไม่ได้รัน/เปลี่ยนในF07. Round5ผู้ใช้ยืนยันAssignmentของStaffเป้าหมายและPhotoDDL COMMITแล้ว; ไม่Assignบัญชีอื่นหรือApplyDDLซ้ำ. งานนี้ไม่แก้EnvironmentหรือรันSeeder.

Overview แสดงคิวจาก API เดิมสูงสุดหัวข้อละ 5 รายการ ไม่ใช้จำนวนในหน้าเป็นยอดรวม; จำนวนกิจกรรมอ่านจาก `total` ของ API โดยระบุว่ารวมร่าง/เผยแพร่/ยกเลิกที่ยังไม่สิ้นสุด. Job Review ใช้ `/api/staff/job-postings` สำหรับรายการ/รายละเอียด/เผยแพร่/ปฏิเสธ พร้อมเหตุผลและประวัติเดิม; Backend ตรวจสถานะรอพิจารณา การยืนยันอีเมล และวันหมดอายุซ้ำ. เอกสารยังเป็นฉบับตัวอย่างและรักษา Version/Snapshot/Company Response guards เดิม.

**User evidence — 27 พฤศจิกายน 2026:** ผู้ใช้ยืนยัน F07 Round4 ผ่านการทดสอบแล้ว; Staff Photo DDL COMMIT และ Staff เป้าหมายได้รับ Department แล้ว. Round7 ผู้ใช้รายงาน Reactivation failure; หลักฐานนี้เป็นประวัติก่อน Round7.3; ในคำสั่ง Round8 ผู้ใช้ยืนยัน Lifecycle ล่าสุดผ่าน8/8แล้ว ไม่ขยายผลไปยัง Deletion Round8.1. **Tests: NOT RUN — USER-OWNED TESTING; FINAL STATUS: PENDING USER ACCEPTANCE.** ไม่มีการ Apply DDL/แก้บัญชีจริง/Environment/Seeder/Identity policy หรือรันทดสอบ. Checklist และไฟล์รอบนี้อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

## Google OAuth / Staff Account Linking — 14 พฤศจิกายน 2026

**IMPLEMENTED — PENDING USER VERIFICATION. Tests: NOT RUN — USER-OWNED TESTING.** Teacher/Department Head/Department Staff ใช้ `itm.kmutnb.ac.th` เท่านั้น. **Student Domain Contract ส่วนนี้ถูกแทนที่วันที่ 21 พฤศจิกายน 2026** ตามหัวข้อ Student Google Authentication ด้านบน: เพิ่ม `kmutnb.ac.th` พร้อมคง `email.kmutnb.ac.th` เดิม. Runtime allowlists จำกัดเพิ่มเติมได้แต่ขยายเกิน Source Policy ไม่ได้; Domain ไม่ให้บทบาทและไม่สร้างบัญชีบุคลากร. บุคลากรต้องมีบัญชีเว็บไซต์เดิมและ Google subject mapping ที่ยืนยัน ownership แล้ว.

Staff: Login Email/Password เดิม → จัดการบัญชี → ยืนยันรหัสผ่านปัจจุบัน → Google Workspace → ตรวจสองบัญชีใน Shared Confirmation → Confirm จึงสร้าง mapping → สถานะเชื่อมแล้ว. ใช้ `/api/auth/google/staff/{status,challenge,link,link/confirm}` หลัง JWT/Staff guards; Password ตรวจใน challenge ก่อนโหลด GIS, challenge/confirmation ผูกกับ Staff/session และใช้ครั้งเดียว. ไม่เปลี่ยน Email/Password/Role/Session เดิม; คราวต่อไป Google Login กลับ Staff Dashboard. Teacher/Head คง Live Session linking โดยไม่ถาม Password ซ้ำ; Student registration/onboarding/ID extraction เดิมคงไว้.

ผู้ดูแลต้องทบทวน Runtime Configuration เองตามค่าที่ไม่ใช่ความลับด้านล่าง; งานนี้ไม่ได้อ่านหรือแก้ `.env` จริง ไม่เปิด flags และไม่ restart/deploy services:

```env
GOOGLE_ALLOWED_EMAIL_DOMAINS=kmutnb.ac.th,email.kmutnb.ac.th,itm.kmutnb.ac.th
GOOGLE_ALLOWED_EMAIL_DOMAINS_STUDENT=kmutnb.ac.th,email.kmutnb.ac.th
GOOGLE_ALLOWED_EMAIL_DOMAINS_TEACHER=itm.kmutnb.ac.th
GOOGLE_ALLOWED_EMAIL_DOMAINS_DEPARTMENT_HEAD=itm.kmutnb.ac.th
GOOGLE_ALLOWED_EMAIL_DOMAINS_DEPARTMENT_STAFF=itm.kmutnb.ac.th
```

คง `GOOGLE_HOSTED_DOMAIN_POLICY=required` และ Hosted Domain allowlist เดิม; ตัวอย่างยังเป็น `kmutnb.ac.th` แต่ยังไม่มีหลักฐาน `hd` ของบุคลากร `@itm.kmutnb.ac.th` รอบนี้. ห้ามถือ Email Domain เป็นค่า `hd` หรือเพิ่ม allowlist/ใช้ `email_only` เพื่อให้ผ่าน. ถ้า runtime global/role lists เดิมไม่รวม `itm.kmutnb.ac.th` บุคลากรจะยังถูกปฏิเสธอย่างปลอดภัย; การมี mapping เดิมไม่ยกเว้น Domain Policy ใหม่.

**การตรวจ `hd` อย่างปลอดภัยโดยผู้ดูแล:** ใช้บัญชีที่ได้รับอนุญาตใน Local Development และ Local Backend debugger ที่ไม่เปิดออกเครือข่าย; หยุดใน `checkGoogleIdentity` หลัง caller ผ่าน `googleToken.service` verification แล้ว ตรวจเฉพาะ `payload.hd` และ `payload.email_verified` จากคำขอ Google ของบัญชีบุคลากร. ไม่ขยาย/พิมพ์ payload ทั้งก้อน ไม่คัดลอก ID token/JWT/password ไม่เก็บ HAR/request bodies หรือ screenshot ที่มี credentials. ใช้ nonce/session guards เดิมต่อและยกเลิกก่อน Confirm ถ้าต้องการตรวจ claim เท่านั้น; debugger pause อาจทำให้คำขอหมดอายุ ต้องเริ่มใหม่แทนการข้าม guard. บันทึกเฉพาะ `hd`, วันที่ และสถานะ signature/audience/issuer/email verification ที่ตรวจจริง แล้วให้ผู้ดูแลตัดสินใจ allowlist. Diagnostic เก่าเป็น flow สำหรับ Student/flags-off และมีหลักฐานไฟล์เดิม จึงไม่ใช้เป็นหลักฐาน personnel โดยอัตโนมัติหรือรันทับผลเก่า.

Google Login/Linking ตรวจ Central Account Control เดิมก่อนออก JWT/สร้าง mapping; session-bound flows ตรวจ revocation ด้วย `iat` ส่วน login ใหม่ไม่ใช้ `revoked_before` เป็นการปิดบัญชีถาวร. GA-03 ไม่เปลี่ยน: subject หลาย actor ยังคืน `409 AUTH_CONTEXT_AMBIGUOUS`. รายละเอียดไฟล์/ข้อจำกัด/Manual Acceptance Checklist อยู่ใน Current Handoff; Runtime/Provider/Browser/Database persistence และ Concurrency ยังรอผลผู้ใช้.

## Project Advisor Reassignment — Design Proposal — 13 พฤศจิกายน 2026

**ออกแบบแล้ว ยังไม่ได้เปลี่ยน Schema/Service/UI หรือเปิด Reassignment.** แนะนำ **Option B: ขยายตาราง Request เดิม** โดยคง Confirmed/Rejected เป็นประวัติ, เปลี่ยน Unique ให้จำกัดเฉพาะ Pending ต่อนักศึกษา และเพิ่ม Student workflow revision / Request selection revision / Previous advisor รวม 3 ฟิลด์. คง CHECK state/time เดิมและ `confirmed_at` ทุกแถว; อาจารย์ปัจจุบันยังอิง `coop_advisor_teacher_id` ไม่ใช่ทุกแถวที่ status=confirmed. A คงเป็นปัจจุบันระหว่างรอ B และหลัง B ปฏิเสธ; สลับเฉพาะเมื่อ B ยอมรับและ transaction commit. Class Advisor `advisor_teacher_id` ไม่เปลี่ยน.

เปรียบเทียบ Option A/B, DDL Draft ที่ **ไม่ได้รัน**, revision/idempotency/locking, API/Shared Confirmation Modal, ไฟล์ที่จะต้องแก้, installation/rollback และผลกระทบอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). **Pending Decisions:** Period/unknown NULL, สิทธิ์นิเทศและเอกสารย้อนหลัง, active exam/approval policy และ guard ปิดบัญชีอาจารย์เมื่อ Confirmed กลายเป็น history. ไม่ให้สิทธิ์ใหม่หรือย้าย author/approval/appointment ตามข้อเสนอโดยอัตโนมัติ.

ผลรอบ design นี้: Read-only SQL 9 checks; mock/reference-model 8 tests (371 state paths) และ actual-source confirmed-guard 1 test ผ่าน. ไม่ใช่ผลทดสอบ implementation ใหม่; DDL apply/real concurrency/API/UI/Browser ยัง **NOT TESTED**. **NEXT TASK:** อนุมัติแนวทาง/Policy และมอบหมาย implementation แยกก่อนแก้ Schema; workflow ปัจจุบันยังคง Guard เดิม. งาน Company/Job Filters/NLP ด้านล่างไม่ได้เปลี่ยนในรอบนี้.

## Current Company Fixes / Student Job Filters — 13 พฤศจิกายน 2026

งานรอบนี้แก้ Source ตามผล Company Audit; **ข้อมูลประกาศยังเป็น Development / ไม่ยืนยันเปิดรับจริง**. ผล Audit เดิมอยู่หัวข้อถัดไปและเก็บเป็นประวัติ ไม่ใช่สถานะว่า Source ยังไม่ได้แก้ทั้งหมด.

- **Company visibility (CJA-02):** อ้าง Company ID ตรงหรือผ่าน Job ต้องผ่าน policy เดียวกับ Search; รวม ID/visibility ด้วย AND และตรวจ Job publication/expiry/relationship ซ้ำที่ Backend. Hidden/missing company คืน 404 `COMPANY_UNAVAILABLE` เหมือนกัน; published-job read คืน 404 `JOB_POSTING_UNAVAILABLE`; malformed ID คืน 400 `COOP_REFERENCE_INVALID`, mismatch คืน 400 `JOB_COMPANY_MISMATCH`. คง manual company entry และ owner/RBAC เดิม.
- **คำร้องใหม่ (CJA-01):** เมื่ออ้าง Company ที่มีในระบบ Backend เก็บป้าย synthetic/source-backed/unverified พร้อมที่อยู่ใน `company_address` TEXT เดิม ณ เวลาส่ง และ Company API ส่ง `request_address` ให้ Prefill ตรงกัน. Focal address ที่ตรงหลักฐานใช้ป้ายที่อยู่จากเว็บไซต์บริษัทพร้อมขอบเขตว่าไม่ยืนยันการเปิดรับ; ไม่ใช้ป้าย synthetic เหมารวม. Readers Student/Teacher/Head/Staff/เอกสารใช้ snapshot เดิมจึงคงข้อความนี้. ไม่เปลี่ยน Schema หรือ backfill คำร้องเก่า; structured provenance ยัง Pending Decision. Manual entry ไม่ถูกอ้างว่า verified.
- **Contact display / CJA-08:** แยก `ข้อมูลจำลองสำหรับ Development`, `ข้อมูลติดต่อยังไม่ได้รับการยืนยัน`, source-backed และ `ยังไม่มีข้อมูล`. Focal เป็นข้อมูลติดต่อทั่วไปจากเว็บไซต์บริษัท ไม่ยืนยัน Email Ownership, HR หรือการเปิดรับ; synthetic ไม่มี tel:/mailto:. คง HTTPS/Internth link guards และเพิ่มคำเตือน current hiring ยังไม่ยืนยัน โดยไม่แก้สถานะ Published.
- **ค้นหาประกาศทั้งหมด:** จังหวัดเป็น native searchable datalist จากชุดที่อยู่ไทยเดิม ครบ 77 จังหวัด + `ทุกจังหวัด` มีล้างตัวกรอง; normalize จังหวัด/จ./Bangkok aliases เฉพาะ query/SQL comparison ไม่เขียน DB. เปลี่ยนตัวกรองแล้วกดค้นหาเริ่มหน้า 1, ป้องกัน response เก่าทับผลล่าสุด และคง loading/empty/retry/filtered total/pagination.
- **Filter contract:** `GET /api/job-matches/me/jobs?q=Network&category=information_technology&specialization=network&province=กรุงเทพมหานคร&page=1`. คง category หลัก 5 ค่า; specialization มี 16 ตัวเลือก + default ทุกสายงาน โดย Software/Frontend/Backend/Full Stack/IT Support/Network/System/Cloud-DevOps/Cybersecurity/Database-Data Engineering/Data Analysis/AI-ML/Testing/Mobile/UI-UX ค้นคำและ aliases ใน title/description; `other` ใช้ stored category `other`. นิยามจริงอยู่ [jobSearchFilters.js](backend/src/services/jobSearchFilters.js). ทุกเงื่อนไขรวมด้วย AND, specialization ใช้ title OR description, ไม่ใช่ structured job classification; อาจมีผลทับซ้อน/ขาดบางงานเพราะข้อความต้นทางไม่ครบ. ไม่เติม Skills/แก้ category ใน DB หรือเปลี่ยน NLP ranking.

**Project Advisor Reassignment — PENDING DECISION / BLOCKED:** unique `project_advisor_one_current_per_student` รับเพียงหนึ่ง non-superseded request; `project_advisor_request_state_check` ไม่ให้ superseded เก็บ confirmed_at เดิม. จึงยังทำ pending ใหม่พร้อมเก็บประวัติ confirmed ทั้งหมดไม่ได้ภายใต้ข้อห้ามแก้ Constraints/Schema. คง Dropdown/`ADVISOR_CONFIRMED` guard; ไม่เปิด workflow ที่ Backend ยังไม่รองรับ. ต้องกำหนด schema/history และสิทธิ์เดิม/ใหม่ต่อ Academic/Document/Exam ก่อน; Class Advisor ไม่เปลี่ยน.

**Focused verification ที่อนุญาตเฉพาะรอบนี้:** `node backend/test/companyJobFixes.test.js` 13/13, `node frontend/test/jobMatching.test.js` 14/14, `node frontend/test/coopRequestReadiness.test.js` 4/4 ผ่าน ทั้งหมดใช้ mocks/in-memory fixtures ไม่แก้ข้อมูลจริง; syntax checks ของ 7 source + 3 test JS ผ่าน. Frontend Vite `build({configLoader:'native',build:{write:false,emptyOutDir:false}})` ผ่าน 191 modules/73 outputs ในหน่วยความจำ/0 warnings โดยไม่เปลี่ยน Configuration ถาวร. ไม่อ้างว่าระบบทั้งหมดผ่าน.

**NOT TESTED / Remaining Issues:** Browser desktop/mobile/native keyboard, real authenticated API/DB filtering/concurrency และ advisor reassignment ที่ยัง blocked. ข้อมูลที่รอยืนยัน: 5 source pages เคยระบุปิดรับ, จังหวัดจริง, work mode/ค่าตอบแทน/ตารางงานจำลอง, หน่วย 400 ของ Focal, Skills/Descriptions ที่ตกหล่น และ Email ownership/HR/current hiring; ไม่เปลี่ยน dataset หรือคำร้องเก่าในงานนี้. **NEXT TASK:** ผู้ใช้ทำ Manual Acceptance ของ Browse/Contact/Prefill/Submit; กำหนดขอบเขต schema/policy Advisor และอนุมัติการ reconcile ข้อมูลแยกก่อนเริ่มงานนั้น. รายการไฟล์/ผลทดสอบ/ข้อจำกัดเต็มอยู่ [Handoff](HANDOFF_fitm-intern.md).

## Previous Company / Job Data Audit — 13 พฤศจิกายน 2026

**AUDIT ONLY — ยังไม่พร้อมใช้เป็นข้อมูลประกาศจริงใน Production.** SELECT-only โดย connection read-only พบ **12 Companies / 18 Jobs / 12 Submissions / 0 Job Reviews**. ทั้ง18 Local Publishedแต่ Email Verificationยังไม่มีและ Submissionsยังpending_email_verification; Publishนี้มาจากDevelopment workflow ไม่ใช่หลักฐานว่าบริษัทเปิดรับหรือมหาวิทยาลัยรับรอง. ไม่มีการแก้ Source/Database/Environment ในงานAudit.

**Contact provenance:** 11บริษัท/17งานยังใช้ phone/email/addressตรงSynthetic Fixtures (Email example.test); ใช้ได้เพื่อDevพร้อมป้าย ไม่ใช่ข้อมูลติดต่อจริง. Focal Solutionเท่านั้นที่ข้อมูลติดต่อทั่วไปตรงDB/Source constantsและ[เว็บไซต์บริษัท](https://focalsolution.com/)ที่อ่านรอบนี้ แต่ Email ownership/current hiringยังUNVERIFIED. Modelไม่มีwebsite/company-status/structured-provenancefields; websiteในContact APIมาจากFocal constant. ไม่พบชื่อ/Email/Phoneซ้ำหรือCompany/Submission orphanในข้อมูลปัจจุบัน.

**ปัญหาสำคัญที่ยังไม่ได้แก้:** CJA-01 พบคำร้องเดิม3รายการเก็บที่อยู่ตัวอย่าง/Development; CJA-02 createCoopRequestเส้นทางcompany-onlyไม่ได้ใช้companyVisibilityWhereเหมือนSearch จึงมีSource policy gapสำหรับบริษัทDevที่ถูกซ่อนนอกDevelopment. SourceปัจจุบันยังแสดงContact syntheticเป็นข้อความพร้อมป้ายและไม่สร้างtel:/mailto:ให้; Company/Job IDสัมพันธ์กันและrequest owner guardsยังอยู่ แต่ไม่ใช่ผลทดสอบRBAC.

**Data completeness/currentness:** 17งานไม่มีworkmodesและใช้pay/วันทำงานจำลอง; หน้าแหล่งอย่างน้อย5รายการระบุปิดรับ: [15104](https://internth.com/job/15104), [17213](https://internth.com/job/17213), [10373](https://internth.com/job/10373), [19736](https://internth.com/job/19736), [14165](https://internth.com/job/14165). [Focal16858](https://internth.com/job/16858)ระบุ400บาท/เดือนขณะที่Localยังบอกหน่วยไม่ชัด ต้องreconcileก่อนแก้. ข้อมูลเว็บอาจCached/Crawled ไม่ถือเป็นการยืนยันจากบริษัทโดยตรง.

**ชี้แจง Matching ก่อนหน้า:** Local descriptionsไม่มีExpress/HTML/CSS แต่[12910](https://internth.com/job/12910)ต้นทางมีExpress/JavaScript และ[16633](https://internth.com/job/16633)/[19736](https://internth.com/job/19736)มีJavaScript/HTML/CSS. Datasetเก็บเพียงSkills/Work summaryจึงขาดรายละเอียด; ผลว่างจากCorpus Localเดิมไม่ได้พิสูจน์ว่าทุกต้นทางไม่มีทักษะเหล่านี้. งานนี้ไม่แก้ข้อความประกาศหรือAlgorithmและไม่รันMatchingซ้ำ.

รายงานครบ12บริษัท/18งาน, สถานะContact, Source/Workflow findings CJA-01..08 และข้อเสนอแก้อยู่ใน [Handoff](HANDOFF_fitm-intern.md). **Tests: NOT RUN — USER-OWNED TESTING**; ไม่รันBuild/Browser Automation/health/API tests. เทียบFrontendจากSourceเท่านั้น ยังไม่ได้เปิดBrowserที่Loginจริง. **Remaining Issues/NEXT TASK:** จัดขอบเขตแก้visibility/snapshot provenanceก่อนProduction แล้วจึงreconcileข้อมูลต้นทาง. **Pending Decisions:** เกณฑ์ยืนยันเปิดรับ/การจัดการsnapshotเดิมต้องกำหนดก่อนแก้ ไม่เปลี่ยนนโยบายมหาวิทยาลัยหรือข้อมูลย้อนหลังเอง.

## Previous Student Job Matching — ผลว่างและสถานะวิเคราะห์ — 13 พฤศจิกายน 2026

Browse พบประกาศไม่ได้หมายความว่าทุกประกาศจะผ่าน Matching. รอบนี้ตรวจ PostgreSQL แบบ Read-only พบ 18 ประกาศที่ Published/ไม่หมดอายุ/มี Company และ Description ครบ ทั้งหมดเป็น Development Internth. ใช้ Controller จริงกับ Read-only SQL adapters และ NLP HTTP ที่รันอยู่ พบ Browse total18 (หน้าแรก12), ส่งเข้า NLP18, ผลผ่านเกณฑ์0; เป็นการ replay ตาม Source ไม่ใช่การ Login/เรียก Backend HTTP ด้วยบัญชีผู้ใช้.

Skills mode อ่านชื่อ Computer Skills ที่บันทึกจริง + Related Skills ถ้ามีทุกครั้ง ไม่อ่าน Draft/ไม่ใช้ระดับทักษะเป็น Weight/ไม่ใช้สาขา IT/INE คิดคะแนน. ชุด Express + JavaScript + HTML/CSS ที่ตรวจไม่มีงานผ่าน `0.05`; ข้อความประกาศพบ JavaScript เพียง1รายการ ไม่พบ Express/HTML/CSS เป็นคำตรง. ทดสอบ JavaScript เดี่ยวได้ Software Engineer (Frontend) score0.0861 แต่คะแนนนี้ไม่ใช่คะแนนของชุดทักษะจริง. ผลว่างไม่ได้แปลว่าทุกคะแนนเป็น0 หรือไม่ผ่านคุณสมบัติ; endpoint ไม่ส่งคะแนนต่ำกว่าเกณฑ์กลับมา. ไม่พบหลักฐาน Matching/Tokenization Bug และไม่เปลี่ยน Algorithm/ข้อมูล/เกณฑ์เพื่อบังคับผลลัพธ์.

แก้เฉพาะข้อความใน `frontend/src/pages/student_coop.js` และ `frontend/src/student_coop/student_coop.html`: ใช้ “วิเคราะห์จากทักษะ”, ผลว่างเมื่อมีประกาศแสดง “วิเคราะห์เสร็จแล้ว แต่ยังไม่มีประกาศที่มีคะแนนความสอดคล้องของข้อความถึงเกณฑ์แนะนำ” แบบ info พร้อมชวนตรวจทักษะ/ค้นหาประกาศทั้งหมด. แยก “ยังไม่มีประกาศที่พร้อมวิเคราะห์” จาก NLP Error/Retry และมี Matches จึงแสดง Success. คง TF-IDF/cosine, min_score0.05, top10, ordering/response, Resume/Browse, Development/contact labels และสิทธิ์เขียนคำร้องเดิม; ไม่มีการเติมงานทั่วไปเป็นผลแนะนำ.

**Focused verification:** `node test/jobMatching.test.js` จาก frontend/ **8/8 ผ่าน** (ไฟล์ใหม่, DOM/API/model substitutes ไม่มี DB writes); NLP HTTP inline unittest **8/8 ผ่าน** (case/slash/ทุกSkill/18 unrelated/น้อยกว่า10/top10/stopwords/Thai-English); `python -B nlp-service/tests/test_resume_matching.py` **11/11 ผ่าน**. Frontend Build ด้วย Vite native loader แบบ write:false/emptyOutDir:false ผ่าน **191 modules / 73 outputs / 0 warnings** ไม่เขียน dist หรือแก้ Config ถาวร. ไม่มีการสร้างบัญชี/ประกาศ/Backup/Vault หรือแก้ PostgreSQL.

**Remaining Issues / NEXT TASK:** ผู้ใช้ตรวจ Browser ด้วยบัญชีเดิมว่า Empty State/Retry/Browse ถูกต้อง; ยังไม่ยืนยัน authenticated Backend HTTP/Browser E2E หรือคะแนนย่อยที่ต่ำกว่าเกณฑ์. หลังแก้ UI ผลจากชุดทักษะจริงยังเป็น0ตาม NLP. **Pending Decisions:** ไม่มีเพิ่ม; Alias/semantic matching/แก้ประกาศ/เปลี่ยนเกณฑ์ไม่อยู่ในงานนี้.

## Previous Student Profile — ชื่อฟิลด์รายละเอียดภาษาไทย — 13 พฤศจิกายน 2026

รายละเอียดประวัติที่บันทึกแล้วในหัวข้อ “ข้อมูลส่วนตัว (1)” และ “ติดต่อ / ครอบครัว / ฉุกเฉิน (1)” ใช้ Label ภาษาไทยจาก `workspaceFields` เดียวกับฟอร์มแก้ไข แทนการพึ่ง Label ของฟอร์มเก่าที่หายไปแล้วแสดง Raw API Keys. แก้การเลือก Label 28 legacy fields และแปล English Title ในรายละเอียดอีก 1 ฟิลด์; รวมสองหัวข้อมี Label ไทยครบ **46 ฟิลด์ (24 + 22)** โดยไม่เพิ่ม/ลบ/เรียงฟิลด์ใหม่.

แก้ `frontend/src/pages/studentAccountOverview.js` เท่านั้นในส่วน Production: แปลค่าที่แสดง `male/female` เป็น ชาย/หญิง โดยไม่เปลี่ยน Raw Value, Snapshot หรือ API Payload. ค่า Legacy/ชื่อภาษาอังกฤษ/วันที่/เบอร์/รหัสและค่าว่างแสดงตามเดิม; English Title ในฟอร์มแก้ไขและ Workflow Gender/Prefix ด้านล่างไม่เปลี่ยน. ไม่แก้ CSS/Layout/Backend/Schema/Auth/RBAC.

**Focused verification รอบ Label:** จาก `frontend/` รัน `node test/studentProfileContacts.test.js` **82/82 ผ่าน** (เพิ่ม 3 Cases ในไฟล์เดิม ตรวจ Labels/ค่าครบ/ลำดับ/ไม่มี legacy DOM labels/ไม่ mutate Snapshot และรวม Regression Gender/Prefix/Save/Draft/Payload เดิม). Build ด้วย Vite native loader แบบ `write:false, emptyOutDir:false` ผ่าน **191 modules / 73 outputs / 0 warnings**; ไม่เขียน/ล้าง dist หรือแก้ Config ถาวร. ใช้ DOM/API substitutes ไม่เรียก PostgreSQL หรือแก้ข้อมูลจริง; ไม่รัน Backend/NLP/Database tests.

**Remaining Issues / NEXT TASK:** รอผู้ใช้ตรวจ Browser ด้วยบัญชีเดิม โดยเปิดทั้งสองหัวข้อและดูข้อความ/ค่าที่ 1280/390/320px รวม Gender/Prefix และ Save→Reload. โครงสร้าง DOM และ Responsive CSS คงเดิม แต่ผล Harness ไม่ใช่การยืนยัน Browser rendering หรือ Full System PASS. **Pending Decisions:** ไม่มีเพิ่มสำหรับงาน Label.

## Previous Student Profile — Gender แก้ไขอิสระ — 13 พฤศจิกายน 2026

เปลี่ยน Dropdown เพศด้วยตนเองได้ทั้งชาย→หญิงและหญิง→ชาย โดยคำนำหน้าไทยและ English Title ไม่เปลี่ยน. บันทึกได้แม้ Prefix/Gender ต่างกัน และโหลด Snapshot กลับตามค่าที่บันทึก; Gender (English) ยังสะท้อน `profile.gender` เดียวกับภาษาไทย ไม่มี API field เพิ่ม.

**การเปลี่ยนคำนำหน้ายังคงพฤติกรรมเดิม:** `profileGenderForPrefix()` และ Event Handler เดิมยังปรับ นาย→ชาย, นาง/นางสาว→หญิงเมื่อผู้ใช้เปลี่ยน Prefix จริง. รักษารูปแบบ raw ไทย/อังกฤษและข้อยกเว้นค่าไม่ระบุ/legacy เดิม; ไม่อนุมานเพศใหม่เมื่อเปิดหน้า/Reload/PDF/Review. ข้อกำหนดนี้แทนที่เฉพาะคำเตือนและ Save guard ที่บังคับ Prefix/Gender ให้ตรงกันในประวัติวันที่ 6 พฤศจิกายน 2026.

แก้ `frontend/src/pages/studentProfileWorkspace.js` และ `studentProfileWorkspaceDraft.js` เพื่อลบ `profilePrefixGenderError()`/การปฏิเสธคู่ค่าจาก `identityFeedback()` และ `saveAll()` พร้อมปรับ `frontend/test/studentProfileContacts.test.js`. Draft Preservation, If-Match/Profile Revision, late edits, network/409 handling และ Validation อื่นใช้เดิม. ไม่เปลี่ยน UI/Layout/ตัวเลือก Prefix/Backend/Schema/Auth/RBAC.

**Focused tests ที่รันจริง:** จาก `frontend/` ใช้ `node test/studentProfileContacts.test.js` — **79/79 ผ่าน**. Harness ใช้ Workspace Source จริงกับ DOM/API substitutes และ Backend pure normalizer; ครอบคลุม manual gender ทั้งสองทิศทาง, Prefix mapping เดิม, Save All บน/ล่าง, fresh Workspace read-back, English mirror/Title และ Draft/Validation regressions. ไม่เรียก PostgreSQL/API จริง ไม่สร้างบัญชีหรือไฟล์ข้อมูล.

**Remaining Issues / NEXT TASK:** รอผู้ใช้ตรวจ Browser ด้วยบัญชีเดิม: เปลี่ยนเฉพาะ Gender → Save → Reload แล้ว Prefix/Gender/English Gender/English Title คงค่าถูกต้อง และเปลี่ยน Prefix แล้วยังปรับเพศเดิม. รอบนี้ไม่รัน Build/Browser/live persistence หรือ NLP/Backend ทั้งชุด; ผล Harness ไม่ใช่ Full System หรือ Manual Acceptance. **Pending Decisions:** ไม่มีเพิ่มสำหรับงานนี้; ขอบเขต Public Search ที่ยังรอตัดสินใจด้านล่างคงเดิม.

## Previous HTML / IT Dropdown Verification — 13 พฤศจิกายน 2026

แก้ `frontend/src/student_coop/student_coop.html:741` เพียงบรรทัดเดียว: `</option value="information_technology">` → `</option><option value="information_technology">`. HTML เดิมใช้ closing tag แทน opening option ทำให้ parse5 เตือนและหมวด IT ไม่มี option ที่ถูกต้อง. รักษา `jobBrowserForm`, `name="category"`, values/ข้อความ/ลำดับเดิมและ Event Bindings ทั้งหมด; ไม่แก้ CSS/JavaScript/Backend/NLP/Database หรือ Vite config.

**Dropdown นี้เป็นหมวดหมู่งาน ไม่ใช่สาขานักศึกษา IT/INE:** ค่า IT คือ `information_technology` / “เทคโนโลยีสารสนเทศ”. ตัวเลือกกำหนดใน HTML ไม่ได้โหลดจาก Academic Catalog; ครบ6ค่า `""`, `information_technology`, `engineering`, `design`, `business`, `other`. ไม่มี selected attribute จึงใช้ตัวแรก “ทุกหมวดหมู่” เป็นค่าเริ่มต้น. ผลประกาศจึงค่อยโหลดผ่าน API หลัง Submit.

การเปลี่ยนตัวเลือกยังคงค่าใน Form; เมื่อกดค้นหา `loadJobBrowser(1)` อ่าน FormData → `getPublishedJobs` → `GET /api/job-matches/me/jobs?category=information_technology` พร้อม q/province/page. Controller ยังคง allowlist/400สำหรับค่าปลอม, published/expiry filters และ paginationเดิม. Job category ไม่ถูกแปลงจาก major และใช้ร่วมกันได้สำหรับ Student IT/INE; ไม่มีการเพิ่ม INE เป็น job category หรือแก้รายวิชา/เกณฑ์สหกิจ.

| Focused verification รอบ HTML fix | Actual result | ขอบเขตหลักฐาน |
|---|---|---|
| HTML option/value/default + Dropdown data flow | **7/7 PASS** | ตัวตรวจชั่วคราวในmemoryใช้HTMLและSourceจริงของloadJobBrowser/APIadapter/listPublishedJobs; DOM/FormData/Modelsเป็นsubstitutes ไม่เรียกDatabaseหรือAPIจริง |
| Regression cases | PASS | IT/INEส่งITcategoryเดิม, Submitกลับpage1, ทุกหมวดค่าเดิม, failureรักษาตัวเลือก/Retry/ปล่อยbusy, incomplete response, forgedcategoryถูกปฏิเสธก่อนquery |
| Native Vite build / HTML parser | **PASS:191modules/73assets, warnings0/HTMLwarnings0** | configLoader native + write:false/emptyOutDir:false; ไม่เขียนหรือทับdistเดิม ไม่แก้configถาวร |
| Real Browser / signed-in account / live DB filtering | **NOT TESTED** | ผลข้างต้นไม่ใช่Browser rendering/ManualAcceptanceหรือFullSystemPASS; ไม่รันBackend/NLPทั้งชุดซ้ำ |

การทดสอบไม่ได้สร้างไฟล์ใหม่; ตัวตรวจชั่วคราวรอบแรกติดPowerShell→Node encodingก่อนรันtests และแก้เฉพาะUTF-8ของshell processจึงรัน7casesได้ครบ ไม่แก้Environment files/OS settings. ผลNLP11/Frontend8ในหัวข้อก่อนหน้าเป็นผลคนละรอบ ไม่รวมเป็นผลใหม่.

**Public search proposal:** Referencesเดิม3ตำแหน่งยังอยู่และยังไม่สร้างหน้า. อ่านScope Traceability/Feature Matrix/GAP reportวันที่10ตุลาคมกับMockupในindex.html/index.jsและBackendปัจจุบันแล้ว; ไม่พบต้นฉบับทก.01ในRepository และTraceabilityระบุOFFICIAL SOURCE UNAVAILABLE จึงเป็นข้อเสนอชั่วคราว ไม่ใช่Official Requirementที่รับรองแล้ว. รายละเอียดfilter/ข้อมูลที่Backendมี/APIที่ใช้ซ้ำได้/สิ่งที่ยังต้องตัดสินใจอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). Protected Student API ใช้เป็นanonymous public endpointตรงๆไม่ได้และไม่เปลี่ยนRBACในงานนี้.

**UPDATED FILES:** รอบนี้แก้เฉพาะstudent_coop.html, README.md, HANDOFF_fitm-intern.md; ไม่เพิ่ม/ลบไฟล์และรักษาBaseline4M/1Uจากงานก่อน → หลัง5M/1U. ไม่สร้างสองprivatefolders/Backup/Restore/บัญชี ไม่Commit/Push. **Remaining Issues / Pending Decisions:** publicsearchต้องยืนยันoriginalscope/publicfields/filtercontracts; Browser/real-account acceptanceยังรอผู้ใช้ และDocker/pgAdminlimitsเดิมไม่ตรวจซ้ำ. **NEXT TASK:** ผู้ใช้ตรวจDropdownจริงในStudentIT/INE; กำหนดขอบเขตpublicsearchก่อนมอบหมายพัฒนา โดยไม่เริ่มหน้า/APIใหม่เอง.

## Previous Confirmed Issue Fixes — 13 พฤศจิกายน 2026 ก่อนแก้ HTML

**FOCUSED FIXES VERIFIED — ไม่ใช่ Full System PASS.** งานนี้แก้เฉพาะ legacy NLP empty vocabulary และ Frontend test harness; ตรวจ Missing Feature/Build/Docker/pgAdmin ตามคำสั่งผู้ใช้. ผล Full System Verification ก่อนแก้ไขอยู่หัวข้อถัดไปและคงเป็นประวัติ แยกจากผลรอบนี้. `.local-db-backups/` และ `.local-dev-accounts/` ยังไม่มีและไม่ได้สร้างกลับ.

| Issue | Root Cause | Fix / disposition | Actual focused result | Status |
|---|---|---|---|---|
| `/api/v1/resume-match` HTTP500 | TF-IDF ยก ValueError เมื่อ preprocessing ลบคำหมดทั้ง corpus | `app/services/matching_service.py` จับเฉพาะ ValueError ที่มี empty vocabulary แล้วให้คะแนน0ต่อjobตามแนวทางเดิมของ job_matching_service; ValueError อื่นยังส่งต่อ | Live Local NLP HTTP tests11/11ผ่าน รวมข้อความปกติ/ว่าง/whitespace/stopwords/punctuation/ไทย/อังกฤษ/ผสม/no jobs และ canonical job-matching regression | FIXED |
| Company-selection harness | Extract เฉพาะ applyCoopCompany ทำให้ helper จริงและ coopRequestSubmitting ไม่อยู่ใน harness scope | `frontend/test/coopRequestReadiness.test.js` extract ตั้งแต่ syncCoopCompanyFieldOwnership และเตรียม state; ตรวจ readOnly/disabled/preserveJob/clearJob/submitting ด้วย Source functions จริง | Readiness4/4 + Academic regression4/4 ผ่าน | FIXED; production JS ไม่เปลี่ยน |
| search_company.html 3 references | ไม่มีหน้าค้นหาสาธารณะใน HTML/Vite entries; homepage searchJobs และ Apply Filter ยังเป็น mockup | ไม่เปลี่ยนลิงก์เป็น placeholder/home redirect และไม่ชี้ไป Student-only dashboard ที่เปลี่ยน audience | Source: index.html:41,125; recruit_student.html:26; index.js:101. ลิงก์เดิมยังค้าง | MISSING FEATURE |
| Frontend Build | Previous default bundled loader พบ spawn EPERM/native dependency bundling errors; host Node24.11.1 รองรับ Vite8.2.2 และ Tailwind4.3.3/native package มีจริง | ใช้ supported configLoader native ผ่าน Vite API แบบ write:false โดยไม่แก้ config/dependencies/security | Build exit0,191modules,73outputassetsในmemory; มี HTML warning1จุด | PASS WITH WARNING; default loader ไม่ได้รันซ้ำ |
| Docker API | Named-pipe permission denied | ไม่เปลี่ยนสิทธิ์/ไม่ข้าม policy; Compose config --quiet ผ่าน | docker compose ps ยังถูกปฏิเสธสิทธิ์ | BLOCKED |
| pgAdmin/login401 | เป็น authentication response; ยังไม่ยืนยัน login contract/session ของ installed image | ไม่จัดเป็น Source Bug/ไม่เปลี่ยน credentials | GET / →302 /browser/; /misc/ping →200; /login →401JSON จาก gunicorn | REACHABLE; authenticated UI NOT TESTED |

NLP fix ไม่เปลี่ยน vectorizer/tokenization/TF-IDF/cosine algorithm, threshold, top_k, sorting, score rounding หรือ response schema. Default threshold เดิมกรองคะแนนศูนย์ออกจึงคืน `{"matches":[]}` เมื่อไม่มี vocabulary. `similarity.py` และ `job_matching_service.py` อ่านประกอบแต่ไม่แก้ เพื่อคงพฤติกรรม callers อื่นและ canonical matching เดิม.

Public company-search **ยังไม่มีปลายทางที่ใช้แทนได้จริง**. การค้นหาที่มี Source ใช้งานอยู่เป็น Student job browser ภายใน `student_coop.html` → `getPublishedJobs` → protected `GET /api/job-matches/me/jobs`; ไม่ใช่หน้าสาธารณะสำหรับผู้ใช้ Homepage/Company. แนวทางงานแยก:กำหนด public audience/ข้อมูลที่เผยแพร่/filter/pagination/RBAC contract ก่อน แล้วใช้โครงสร้างประกาศเดิมและเพิ่ม Vite entry เฉพาะเมื่อได้รับงานพัฒนาหน้าจริง; ไม่เปิด protected API เป็น public เอง. จึงคง HTML/Vite config/UI เดิมทั้งหมดในงานนี้.

**Build warning ที่พบใหม่:** `frontend/src/student_coop/student_coop.html:741` มี `</option value="information_technology">` แทนการปิด option แล้วเปิด option ใหม่ ทำให้ parse5 แจ้ง `end-tag-with-attributes`. Build ยังสำเร็จ แต่ควรแก้ markup หนึ่งจุดและตรวจ IT dropdown ในงานถัดไป. ไม่รวมเป็นเหตุของ EPERM และไม่ได้แก้ markup ในงานแก้ harness นี้.

### Focused Testing รอบแก้ไข

ผู้ใช้อนุญาตเฉพาะ Focused Tests รอบนี้; ไม่ใช้สิทธิ์รอบ Full Verification แทนงานใหม่. Tests รวม **19 PASS / 0 FAIL**: Frontend8 + Live NLP11. Python AST4filesและV8 JS parse3filesผ่าน; ไม่ใช่ Browser rendering/Full Regression/Provider E2E. ไม่ทดสอบหรือเปลี่ยน Development DB/Accounts/Schema/Volumes.

ชุดทดสอบที่รันจริง (Frontend ใช้ cwd frontend; ด้านล่างแสดง path สำหรับ Repository root):

```powershell
node frontend/test/coopRequestReadiness.test.js
node frontend/test/coopAcademic.test.js
python -B nlp-service/tests/test_resume_matching.py
```

NLP test ใหม่ใช้ unittest/urllib จาก Python standard library และ synthetic HTTP bodies ไป `127.0.0.1:8000` เท่านั้น ต้องมี Local NLP service เปิดอยู่แล้ว. ไม่มีการติดตั้ง dependencies/เริ่ม service/สร้างไฟล์ข้อมูล/เชื่อม DB. HTTP contracts ทดสอบกับ service ที่ตอบจริง ไม่ใช้ mocks; host Python ไม่ต้องติดตั้ง FastAPI/scikit-learn สำหรับ test client นี้. ไม่ถือผลนี้เป็น FAQ/PDF/OCR acceptance.

คำสั่ง build ที่รันจริงจาก `frontend/` ใช้ dependency ที่ติดตั้งแล้วและไม่เขียน/ล้าง `frontend/dist`:

```powershell
@'
import { build } from 'vite';
await build({configLoader:'native',build:{write:false,emptyOutDir:false}});
'@ | node --input-type=module
```

`configLoader:native` เป็น option ของ Vite ไม่ใช่การเปลี่ยนเครื่องหรือข้าม security policy. ไม่ monkey-patch child processes, ไม่เพิ่ม permissions/dependencies และไม่แก้ build config เพื่อซ่อน errors. ผลเดิมของ bundled/runner loadersยังเป็นประวัติ ไม่ใช่ผลของ native build รอบนี้.

**UPDATED FILES:** แก้ `nlp-service/app/services/matching_service.py`, `frontend/test/coopRequestReadiness.test.js`, `README.md`, `HANDOFF_fitm-intern.md`; เพิ่ม test fileเดียว `nlp-service/tests/test_resume_matching.py`. รักษา baseline README/Handoffที่Modifiedอยู่แล้ว2ไฟล์. ไม่แก้ productionFrontendJS/HTML/ViteConfig/Auth/RBAC/Environment/Database/Volumes ไม่Backup/Restore/Seed/สร้างบัญชี/Commit/Push.

**REMAINING ISSUES / PENDING DECISIONS:** Public company-search เป็น Missing Featureตามหลักฐาน; ต้องกำหนดขอบเขตหน้า/APIก่อนพัฒนา. HTML option warningยังค้าง; Docker permissionและpgAdminauthenticated UIยังไม่ยืนยัน. ไม่ต้องตัดสินใจ Empty Vocabulary เพิ่ม:ใช้zero-score/finalfilterตามcontractเดิมแล้ว. Browser/real-account workflows/SMTP/Provider/PDF/OCR/production readinessยังไม่ได้ตรวจรอบนี้.

**NEXT TASK:** แก้ HTML option typoและตรวจITdropdownในขอบเขตแยก; พัฒนา public company-searchเมื่อได้รับrequirementชัดเจน; ตรวจDocker/pgAdminในenvironmentที่เข้าถึงได้ตามสิทธิ์. หยุดงานรอบนี้หลังFocusedFixesและเอกสาร ไม่เริ่มfeatureหรือแก้สิทธิ์เอง.

## Previous Development Verification — 13 พฤศจิกายน 2026 ก่อนแก้ไข

**DEVELOPMENT ONLY / PARTIAL VERIFICATION — ยังไม่ผ่านการตรวจทั้งระบบ.** ผู้ใช้ลบ `.local-db-backups/` และ `.local-dev-accounts/` ออกจาก Local Workspace แล้ว; ตรวจ `Test-Path` รอบนี้ไม่พบทั้งสองโฟลเดอร์. ไม่สร้างกลับ ไม่ Backup/Restore/Seeder/สร้างบัญชี/เปลี่ยนข้อมูลจริง. ผู้ใช้อนุญาต safe static/unit/integration/health/read-only DB checks เฉพาะงานนี้ แทนข้อห้ามทดสอบทั่วไปเฉพาะรอบนี้; Manual Acceptance และงานครั้งถัดไปยังเป็น User-Owned Testing ตาม AGENTS.md.

หัวข้อนี้บันทึกผล Full Verification ก่อนแก้ไข; สถานะหลังแก้ไขดู Current HTML / IT Dropdown Verification และผลแก้NLP/Harnessด้านบน. ผลนี้แทนคำกล่าวเรื่องไฟล์ private ที่ยังเก็บอยู่/เปิด credential viewer ได้/จำนวนตาราง/ผล smoke ในหัวข้อที่เก่ากว่า. ประวัติเก็บไว้ตามวันที่ ไม่ใช่หลักฐานว่า archive, vault, receipts หรือ restore databases เดิมยังมีอยู่. คำสั่ง migration/runner ที่ถูกลบในส่วน Historical Project Documentation ไม่ใช่คำสั่งใช้งานปัจจุบัน.

### Architecture / Roles / API ที่มีใน Source

```text
Browser → Vite multipage / Axios → Express API → Sequelize Models → PostgreSQL 16
                                            → Private Storage (intern_storage)
                                            → FastAPI NLP / PDF / OCR
Developer Console บน host แยกจาก Application Super Admin
```

- Frontend: `frontend/vite.config.js`, HTML/CSS/JavaScript, shared feedback/session components. API base คือ `VITE_API_URL`; fallback `http://localhost:5000`.
- Backend: `backend/src/app.js`; startup โหลด Models/Associations และ authenticate ฐานข้อมูล ไม่มี automatic sync/alter/seed. Models + `models/schemaIntegrity.js` + `db/postgresIntegrity.js` เป็น schema contract; ไม่มี migration runner ปัจจุบัน.
- Login หลัก `/login.html` → `POST /api/auth/unified-login`; Backend ระบุ Student/Teacher/Head/Staff และ Super Admin context จาก actor จริง. Head ใช้ Teacher/DB flag/department scope; JWT signature/live actor/RBAC ตรวจที่ Backend. Frontend decoding ไม่ใช่การให้สิทธิ์. Google อยู่เหนือ Email/Password และไม่มี Role Selector.
- API families: `/api/auth`, `/api/student-profile`, `/api/teachers` (รวม dashboard/project-documents/profile image), `/api/department-head`, `/api/staff`, `/api/admin`, `/api/coop-requests`, `/api/student-coop`, `/api/coop-topic-exams`, `/api/internship-logs`, `/api/supervision`, `/api/coop-activities`, `/api/mentors`, `/api/mentor-verification`, `/api/job-submissions`, `/api/job-matches`. ดู routes/controller จริงสำหรับ method/payload; ไม่ใช่ทุก endpoint เปิด anonymous.
- Workflow เดิม: Student → `advisor_review` → Class Advisor → `department_head_review` → Head → `approved`; Staff จัดการเอกสารตาม scope เดิม. Approval ไม่ใช่ Academic Certification; Project Advisor และ Mentor capabilities แยกกัน.
- NLP: Python 3.11 image / FastAPI / Pydantic, TF-IDF + cosine similarity, PyThaiNLP; Chatbot train Logistic Regression จาก FAQ ตอน lifespan startup ในหน่วยความจำ. PyMuPDF/Pillow/pytesseract/Tesseract tha+eng รองรับ PDF/OCR. ไม่มี LLM ใน implementation นี้.
- NLP endpoints: `GET /health`; `POST /api/v1/resume-match`, `/api/v1/job-matches`, `/api/v1/chat`, `/api/v1/resume-ocr`, `/api/v1/profile-pdf`. Backend matching client ใช้ `/job-matches` contract `job-matching.v1`; profile PDF/OCR ใช้ private internal processors. Website Chatbot ใน `frontend/src/pages/index.js:569` ยังตอบข้อความระหว่างพัฒนาด้วย timer ไม่ได้ bridge ไป `/chat`.

### Development Setup / Service Connections

ใช้ Environment เดิมของผู้ใช้; รอบนี้ไม่ได้แก้หรือพิมพ์ค่าลับ. Checkout ใหม่ต้องเตรียม Environment จาก `.env.example` ของแต่ละ service โดยไม่ทับไฟล์เดิม. Root `.env` ใช้ `POSTGRES_PASSWORD`; Backend ใช้ `DB_*`, `JWT_SECRET`, origin/storage/SMTP และ NLP configuration; Frontend ใช้ `VITE_API_URL` และ public values เท่านั้น. ห้ามใส่ secret ใน `VITE_*`.

| Compose service | Container / Local port | Mount / dependencies จาก Compose |
|---|---|---|
| `postgres` | `intern_postgres` / `127.0.0.1:5432` | PostgreSQL 16; `postgres_data:/var/lib/postgresql/data`; มี healthcheck |
| `backend` | `intern_backend` / `127.0.0.1:5000` | `./backend:/app`, isolated node_modules, `intern_storage:/app/storage`; รอ PostgreSQL healthy และ NLP started |
| `frontend` | `intern_frontend` / `127.0.0.1:5173` | `./frontend:/app`, isolated node_modules; depends on Backend |
| `nlp-service` | `intern_nlp_service` / `127.0.0.1:8000` | `nlp-service/app` และ `data`; Uvicorn reload; ไม่ได้กำหนด healthcheck ใน Compose |
| `pgadmin` | `intern_pgadmin` / `127.0.0.1:5050` | `pgadmin_data`; รอ PostgreSQL healthy |

Compose ใช้ default network/service DNS: Backend DB host `postgres`, NLP base `http://nlp-service:8000`. บน host ใช้ Local mapped ports; matching/profile PDF ต้องตั้ง `NLP_SERVICE_BASE_URL` ให้เหมาะกับตำแหน่งรัน. OCR client มี fallback `http://localhost:8000` ต่างจาก matching fallback จึงควรกำหนด NLP base ให้ชัดเจน. ไม่แก้ configuration ในงานนี้.

คำสั่งเริ่ม Development ด้านล่างเป็นคู่มือให้เจ้าของเครื่องใช้เมื่อพร้อม ไม่ใช่คำสั่งที่รันในงานตรวจนี้; ไม่ initialize ฐานข้อมูลหรือสร้างบัญชีให้อัตโนมัติ:

```powershell
# Repository root; ใช้ Environment/ฐานข้อมูลเดิม ไม่ reset/seed
docker compose config --quiet
docker compose up -d postgres nlp-service pgadmin backend frontend

# ทางเลือกบน host เมื่อมี dependencies และ Environment พร้อมแล้ว
npm.cmd --prefix backend run dev
npm.cmd --prefix frontend run dev
# NLP: เข้า nlp-service และใช้ Python environment ที่ติดตั้ง requirements.txt แล้ว
# python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

ห้ามรัน host services ชนกับ ports ของ Compose. Host Node ที่ตรวจคือ 24.11.1, Python 3.14.0; Python ตัวนี้ไม่มี NLP requirements ติดตั้ง จึงยังใช้เริ่ม NLP บน host ไม่ได้. ไม่ติดตั้ง dependencies ในงานนี้. Dockerfiles ประกาศ Backend Node20 / Frontend Node22 / NLP Python3.11; ไม่ยืนยัน runtime versions ภายใน containers เพราะ Docker API ถูกปฏิเสธสิทธิ์.

### ผลตรวจจริงรอบ 13 พฤศจิกายน 2026

| Component | Static Check | Runtime | Integration | Issues / limits |
|---|---|---|---|---|
| Frontend | JS parser ผ่าน; literal relative imports ไม่พบไฟล์ขาด; HTML พบลิงก์ขาด 3 ตำแหน่งไปหน้าเดียว | HTML หลัก 9 URLs ตอบ 200; ไม่ใช่ Browser execution | Unit/DOM substitutes 14 PASS / 1 FAIL | Build BLOCKED; Browser/responsive/session จริง NOT TESTED |
| Backend | โหลด routes/models/associations ใน isolated harness ผ่าน | `/` และ `/health/db` 200; safe suites 33 PASS | Read-only DB และ host-side Backend NLP client ผ่าน | Startup ของ process/container ใหม่และ authenticated business workflows NOT TESTED |
| NLP Service | Python AST 32 files ผ่าน; อ่าน schemas/services/handlers | health/resume-match/chat และ invalid-payload probes ทำงานตามกรณีที่ระบุ | 7 synthetic contract probes: 6 PASS / 1 FAIL รวม actual Backend client จาก host | Legacy `/resume-match` คืน 500 เมื่อไม่มี vocabulary; PDF/OCR execution NOT TESTED |
| PostgreSQL | โหลด 58 Models/Associations; SELECT metadata พบ 58 public tables และไม่ขาด Model columns | PostgreSQL 16.15; `BEGIN READ ONLY` ยืนยัน read-only แล้ว ROLLBACK | Backend health/db และ direct Local connectivity ผ่าน | ไม่ตรวจ account rows; ไม่รับรองชนิด/constraints/triggers/transaction behavior ทั้งหมด |
| Docker Compose | `docker compose config --quiet` exit 0; อ่าน ports/mounts/startup dependencies | `docker compose ps` BLOCKED: named-pipe permission denied | Internal container DNS/network/mount state ไม่ได้ยืนยัน | pgAdmin Local `/login` คืน 401 JSON จึงยังไม่ยืนยันว่า UI ใช้งานได้ |
| Authentication | Unified roles/ambiguity, JWT/live actor/admin guards ผ่านใน mocks; Google อยู่เหนือ form | Anonymous GET ของ Student/Teacher/Head/Staff/Admin `/me` ทั้ง 5 คืน 401; Google config 200 enabled=true/onboardingEnabled=true | ไม่มี real-account login/provider E2E | ไม่เปลี่ยน flags; Google challenge/login และ Admin login อาจบันทึก nonce/audit จึงไม่รัน |

รายละเอียดขอบเขตหลักฐาน:

- V8 parse แบบไม่ execute: **352 JS/CJS/MJS files** (Backend src/tests/scripts, Frontend src/tests/config, Developer Console src); ESM110/CJS242. ตรวจ literal relative JS imports/requires **680 references** ไม่พบ unresolved; ไม่ใช่หลักฐานว่า dynamic paths/ทุก external dependency/ทุก branch ทำงานครบ. `node --check` แบบ child process ถูก `spawn EPERM` จึงใช้ parser ใน process โดยไม่โหลด application.
- HTML literal links/assets: **17 files / 134 references** พบ missing `search_company.html` ที่ `frontend/index.html:41,125` และ `frontend/src/recruit_student/recruit_student.html:26`. Live URL คืน 200 แต่เนื้อหาเหมือน `/index.html` ทุก byteจาก Vite fallback; ไม่ใช่หน้าค้นหาที่มีจริง.
- Existing safe tests รวม **48 tests: 47 PASS / 1 FAIL**. Backend33/33; Frontend14/15. อ่าน Source/side effects ก่อนรัน; mocks/SQL guards ไม่เขียน Development Database. จำนวนนี้ไม่ใช่ Full Regression/Manual Acceptance.
- Frontend FAIL: `frontend/test/coopRequestReadiness.test.js:51` ใช้ `new Function` ตัดเฉพาะ `applyCoopCompany` แต่ไม่เตรียม `syncCoopCompanyFieldOwnership` จึงเกิด ReferenceError. Helper มีจริงใน `student_coop.js:3168` และถูกเรียกที่3196; หลักฐานชี้ test harness ไม่ทัน Source ไม่ใช่การขาด helper ในหน้าเว็บ. ไม่แก้ tests/Source ในงานนี้.
- NLP probes: resume-match valid200/invalid422, job-matches invalid422, chat valid200/invalid422 และ actual `nlpMatching.client.js` จาก host ไป live `/job-matches` ผ่าน schema/id/rank/score assertions. กรณี resume-match ข้อความ `the and` กับประกาศที่เหลือแต่ stopwords คืน **500**: `matching_service.py:16` เรียก `similarity.py:19` โดยไม่มี empty-vocabulary fallback; canonical `/job-matches` มี fallback ใน Source แยกต่างหาก. Chat200 ยืนยันรูปแบบ response ไม่ใช่ FAQ accuracy.
- Frontend build ใช้ Vite build API ของ dependency ที่มีอยู่ ตั้ง `write:false, emptyOutDir:false` เพื่อไม่ทับ `frontend/dist` เดิม. Default config loader ติด `spawn EPERM` และ Tailwind native `.node` dependency ถูกอ่านเป็น UTF-8; การลอง configLoader runner แยกก่อนหน้านั้นติด `require is not defined`. ยังไม่มี build สำเร็จ ไม่เปลี่ยน loader/config/dependencies เพื่อให้ผ่าน.
- Browser smoke/responsive/keyboard/preview/download จริงไม่รัน: subprocess ถูกจำกัด และการเปิด Login แบบ execute JS เมื่อ Google enabled อาจสร้าง challenge ใน DB. ไม่สร้าง temporary browser profile หรือข้อมูลบัญชี. SQL/Development integration suites ที่อาจเขียนข้อมูลถูกข้าม **NOT TESTED** แม้มี rollback; ไม่มีการเปิด opt-in flags.

### Testing Commands ปัจจุบัน

ชุดทดสอบต่อไปนี้รันจริงในรอบนี้ โดยใช้ working directory ของ Backend/Frontend ตามชุดและแต่ละไฟล์ใช้ process แยก; ตัวอย่างด้านล่างเขียน path สำหรับเรียกจาก Repository root (ไม่ใช้ glob รวม SQL suites):

```powershell
node backend/test/securityWaveA.test.js
node backend/test/coopAcademic.test.js
node backend/test/coopTopicExams.test.js
node backend/test/mentorVerificationEmail.test.js
node frontend/test/coopAcademic.test.js
node frontend/test/coopRequestReadiness.test.js
node frontend/test/mentorVerification.test.js
node --test-name-pattern '^(permission,|existing four roles|all admin endpoints|signed admin JWT)' backend/src/services/superAdmin.test.js
node --test-name-pattern '^membership evidence' backend/src/services/teacherAdminGrant.test.js
```

Read-only smoke ที่ใช้ได้จริง: `GET http://127.0.0.1:5000/`, `/health/db`, `/api/auth/google/config`; NLP `GET http://127.0.0.1:8000/health`. การรันซ้ำครั้งถัดไปต้องได้รับสิทธิ์ตาม AGENTS.md ของงานนั้น. Frontend build script ที่มีจริงคือ `npm.cmd --prefix frontend run build` แต่ยังไม่รับรองว่า build ผ่านบนเครื่องมือที่จำกัดสิทธิ์นี้; รอบนี้ใช้ API แบบไม่เขียน output ตามรายละเอียดข้างต้น. ไม่มี `npm test`, migration scripts หรือ isolated runner เก่าตามประวัติให้ถือเป็นคำสั่งปัจจุบัน. `nlp-service/tests/` ไม่มี test source ปัจจุบัน และ pytest/httpx ไม่ได้ประกาศใน requirements; ผล pytest เก่าไม่ใช่ผลรอบนี้.

### ผลกระทบของ Local Folders ที่ลบแล้ว

ไม่พบ runtime dependency จาก Frontend/Backend startup/NLP มายังสองโฟลเดอร์. PostgreSQL และ private storage อยู่คนละ named volume ตาม Compose; credential hashes/roles เป็นข้อมูล DB ไม่ใช่ vault บน host. ไม่ได้ยืนยันรหัสผ่านของบัญชีใดในงานนี้.

| Script / reference | หน้าที่และ path ที่พึ่งพา | ความจำเป็นต่อเว็บ / ผลเมื่อไฟล์หาย |
|---|---|---|
| `backend/src/seeders/prepareDevelopmentAccounts.ps1:6,7,31` + `developmentCredentialVault.ps1:3,34`; JS wrapper `prepareDevelopmentAccounts.js:5` | Viewer/Verify/Fixtures อ่าน DPAPI vault; Apply สามารถสร้าง vault ใหม่ | Development only; viewer/verification เดิมใช้ไม่ได้. **ห้ามรัน Apply/Protect เพื่อสร้างกลับ** |
| `backend/src/seeders/teacherDashboardDemoSafety.js:29,179` ผ่าน `teacherDashboardDemo.js:211` | สร้างชื่อ receipt แบบ database+teacher แล้วอ่านเพื่อ Verify/Apply | Development only; Verify ขาด receipt; Apply อาจสร้าง directory/pending และเปลี่ยน DB จึงไม่รัน |
| `backend/src/seeders/teacherDashboardDemoCompletion.js:199` | ใช้ receiptPath ของ Safety และอ่าน original receipt | Development only; completion เดิมขาดหลักฐานและใช้ต่อไม่ได้ |
| `backend/src/seeders/teacherSearchDemo.js:12,243,253` | อ่าน Teacher Search receipt; Verify บังคับ COMMITTED receipt | Development only; Verify ใช้ไม่ได้; ไม่ replay/recreate fixture |
| `backend/scripts/prepareSyntheticCleanup.cjs:79` | enumerate receipt names จาก directory | Historical maintenance; อ่าน directory ที่หายไม่สำเร็จ; ไม่เกี่ยวกับ API startup |
| `backend/scripts/analyzeSyntheticCleanup.cjs:56` | อ่าน receipt ตาม inventory และเทียบ digest | Historical maintenance; ขาด receipt evidence; ไม่รัน script เพราะมี artifact/storage backup side effects |
| `backend/src/db/prepareSuperAdmin.ps1:24` + `prepareSuperAdminSchema.js:25` และ `prepareTeacherAdminSchema.js:6` | สร้าง/ตรวจ fresh encrypted backup proof ก่อน DDL | Maintenance only; `npm run admin:prepare` สามารถสร้างโฟลเดอร์กลับ จึงห้ามรันในขอบเขตนี้. Runtime Super Admin ไม่อ่าน archive เก่า |
| `docs/testing/COOP_REQUEST_MANUAL_TEST_CHECKLIST.md:9,14` และ README ประวัติ | ลิงก์บัญชี private/คำสั่ง viewer และ archive paths | Checklist59กรณียังอยู่ แต่ prerequisites/private roster/viewer เหล่านี้ใช้ไม่ได้แล้ว; ไม่แก้ checklist นอกสองไฟล์ที่อนุญาต |

Scripts/receipts/keys/Chrome profiles/builds ที่เคยอยู่ภายใน `.local-db-backups/` หายไปพร้อมโฟลเดอร์ตามคำสั่งผู้ใช้. ไม่สามารถใช้เป็น local recovery หรือเรียก private harness เดิมได้อีก; ไม่สร้างทดแทน. การมี script ใน Source ไม่ได้หมายความว่าปัจจุบันยังถูกเรียกอัตโนมัติ. Ignore rules เดิมคงไว้; ไม่เปลี่ยน `.gitignore`.

### Remaining Issues / Pending Decisions / NEXT TASK

1. แก้ test harness ของ company selection ให้เตรียม helper/dependencies ปัจจุบัน แล้วรันทดสอบเฉพาะงานที่อนุญาต.
2. กำหนดและแก้พฤติกรรม empty vocabulary ของ legacy `/resume-match` ให้คืนผลว่างหรือ validation error ตาม contract แทน500; canonical job matching กับ legacy endpoint เป็นคนละเส้นทาง.
3. ตัดสินใจปลายทางลิงก์ `search_company.html` ที่ไม่มีจริง โดยใช้ workflow ที่มีอยู่หรือมอบหมายหน้าใหม่อย่างชัดเจน; ไม่เพิ่ม feature ในงานตรวจนี้.
4. Build/Browser/pgAdmin/container network และ authenticated business flows รวม Upload/Preview/Download/PDF/OCR/Google provider/SMTP/concurrency ยังต้องตรวจใน environment ที่มีสิทธิ์และขอบเขต non-mutating เหมาะสม. ไม่ถือ HTTP200 ของ HTML เป็น UI acceptance.
5. Website Chatbot bridge ยังไม่พัฒนา; การเชื่อมเป็นงาน feature แยก ไม่รวมในการแก้ error ของ NLP. ไม่มี Pending Decision ให้กู้ vault/backup: ผู้ใช้สั่งลบทิ้งและห้ามสร้างกลับแล้ว.

**NEXT TASK:** มอบหมายแก้ confirmed issues ข้างต้นเป็นขอบเขตถัดไป; รอบนี้หยุดที่ verification + documentation. ไม่แก้ Source/RBAC/Schema/Environment/Volumes ไม่สร้างบัญชีหรือเปิด flags ไม่ Commit/Push. ดูรายละเอียดการตรวจรอบนี้ใน [Current Handoff](HANDOFF_fitm-intern.md).

## Teacher/Head Profile — 12 พฤศจิกายน 2026

หน้า Account แก้ชื่อไทย/อังกฤษและ `academic_title` ผ่าน `PATCH /api/teachers/me` หรือ `/api/department-head/me`. **Teacher/Head Self-profile — T15/H05R1 ปรับ 26 พฤศจิกายน 2026:** ทั้งสอง Workspace ไม่แสดงสาขาทั้ง View/Edit ไม่ส่ง `major` และ Backend ปฏิเสธ Payload ที่มีฟิลด์นี้ รวมค่า null; ข้อมูลสาขาเดิมยังคงอยู่. Shared Editor ไม่โหลด Catalog/สร้าง Major options หรือ Retry สาขาอีกต่อไป; สิทธิ์ Staff F07/Head H04 จัดการสาขาอาจารย์และ H01 ค้นหา/กรองสาขายังคงตาม API เดิม. ภาควิชายังคงเดิม เพราะมีผลต่อ Authorization Scope และยังไม่มีนโยบาย/Flow อนุมัติการย้ายภาควิชา. Protected Fields, Google Linking และระบบเปลี่ยนรหัสผ่าน/Session Revocation เดิมไม่เปลี่ยน. **H05 ก่อนปรับ: ผู้ใช้ยืนยันผ่าน 38/38 วันที่ 26 พฤศจิกายน 2026; H05R1 Source implemented — pending user acceptance; Tests: NOT RUN — USER-OWNED TESTING.**

**Workspace switching — H05-B01, 26 พฤศจิกายน 2026:** Head ใช้ Teacher actor/session เดิมเข้า Teacher Workspace แล้วกลับ Head Workspace ได้ตาม Live Backend guards เดิม ไม่ออก JWT ใหม่หรือเปลี่ยน Claims/Active Role จาก Client. Password widget เริ่มหลังอ่าน Self-profile สำเร็จและสร้างเฉพาะ non-head Teacher; Head ใน Teacher Workspace ไม่เรียก `/api/teachers/account-security` ที่นโยบายเดิมไม่อนุญาต จึงไม่เกิดการล้าง Session จาก403ของ widget นี้. Navbar แสดงบริบท Head/Teacher จาก Profile ที่ Backend ยืนยัน พร้อมรูปผ่าน Private API เดิม; เมื่อ Session/UI ถูกเคลียร์จะล้างชื่อและรูปตาม Lifecycle. Remember Me/Expiry/Cross-tab/Logout/Role revocation และ Head-only authorization เดิมคงอยู่. **Source implemented — pending user retest; Tests: NOT RUN — USER-OWNED TESTING.**

รูปใช้ `GET/POST/DELETE .../me/profile-image` ผ่าน Teacher JWT/Live Actor/Owner guards; POST multipart ช่อง `profile_image` เพียงช่องเดียว รองรับ JPG/PNG/WebP≤5MB. DELETE ไม่รับฟิลด์เลือกบัญชี/ไฟล์ ตั้งเฉพาะอ้างอิงของOwnerเป็นNULLในTransactionและคืน `{success:true,data:{deleted:true,profile_image:null}}`; ปุ่มกล้องมุมAvatarเปิดSharedContentModal“จัดการรูปโปรไฟล์”พร้อมPreview/เปลี่ยนรูปสีน้ำเงิน/นำรูปออกแบบGhostแดงและConfirmationซ้อน โดยไม่มีปุ่มลบหรือพื้นที่จัดการรูปถาวรในSummary. สำเร็จแล้วปิดModalและอัปเดตSummary/Header; APIErrorยังคงรูปเดิม. ไฟล์อยู่ Private Storage `teachers/<authenticated actor>/profile` และ Browser อ่านด้วย Authorization Header แล้วสร้าง Blob URL ชั่วคราว ไม่เปิด Public Storage URL/ไม่เก็บ Base64 ใน DB. รูปเดียวใช้ใน Teacher/Head Summary และ Header; รูปเดิมยังเก็บไว้ตามRetentionPolicyทั้งตอนเปลี่ยนและลบการอ้างอิง ไม่ทำPhysicalUnlink/Cleanup.

**Schema status — 12 พฤศจิกายน 2026 เวลา23:44 Asia/Bangkok:** ติดตั้ง nullable `public.teachers.profile_image varchar(255)` ใน Development `intern_system` บน PostgreSQL16.15แล้ว ตามคำสั่งผู้ใช้อนุญาต DDL โดยไม่สร้าง Backup ใหม่. ก่อนติดตั้ง Metadataยืนยันไม่มีคอลัมน์; หลังCommitยืนยันชนิด/ความยาว/Nullable/ไม่มีDefaultตรงModel. เพิ่มคอลัมน์ภายในTransactionด้วยLockTimeout5วินาที/StatementTimeout15วินาที ไม่แก้ข้อมูลบัญชี/Reset/Sync และไม่มีAuto-DDLในStartup. ฐานอื่นยังต้องเพิ่มคอลัมน์ให้ตรงModelก่อนใช้ Backend รุ่นนี้ โดยอ้าง SQL `backend/src/db/teacherProfileImage.sql`; ไม่ถือว่าฐานอื่นติดตั้งแล้ว. รูปเก่า/ไฟล์ที่ผลCommitไม่แน่นอนยังเก็บไว้ ไม่มีRetentionCleanup. Login/Uploadจริงยังรอผู้ใช้ทดสอบ. **Tests: NOT RUN — USER-OWNED TESTING.**

## Teacher Dashboard Action Center — 11 พฤศจิกายน 2026

Dashboard แยก 3 KPI: คำร้อง `advisor_review` ของนักศึกษาที่เป็น Class Advisor, คำขอ `pending` ที่ส่งถึง Teacher และนักศึกษาสหกิจในความดูแลผ่าน `coop_advisor_teacher_id`. กด KPI สองใบแรกเพื่อกรองงาน Pending ใน Action Center; ใบนักศึกษาเปิดเมนูเดิม. งานมีตัวกรองทั้งหมด/คำร้อง/คำขอ หน้าละ5รายการ เปิดรายละเอียดตาม Request ID เดิม และใช้สี Teacher รอบ3. Navbar/Sidebar/Account Menu และเมนูอื่นคงเดิม.

เพิ่ม Read-only `GET /api/teachers/dashboard?type=all|coop|advisor&offset=<multiple-of-5>` ผ่าน Auth/Live Teacher guards เดิม. คืน Safe Teacher Identity, Summary, Task Rows และ Pagination จาก Snapshot เดียว; เรียงวันที่ส่งเก่าสุดก่อน/NULLท้าย/ประเภท/ID ก่อน LIMIT/OFFSET ที่ Database. ไม่เปลี่ยน List API/Sort/PageSize ของเมนูอื่น. ยังไม่มี API นัดนิเทศรวม จึงคงทางลัดดูรายนักศึกษาและแสดงข้อจำกัดอย่างตรงไปตรงมา ไม่มี Mock Calendar/Deadline.

**SOURCE UPDATED / NOT TESTED. Tests: NOT RUN — USER-OWNED TESTING. Database Changes: NONE.** Restart Backend/Reload Frontend ตามปกติเพื่อรับ Route/CSS ใหม่. ดู [Design + Source Notes](docs/development/TEACHER_DASHBOARD_ACTION_CENTER.md) และ [Manual Acceptance 20 ข้อ](docs/testing/TEACHER_DASHBOARD_ACTION_CENTER_MANUAL_ACCEPTANCE.md). Round3 ยังรอ Manual Retest ตามเดิม. **NEXT TASK: User Manual Chrome Acceptance.**

## Previous implementation: Teacher Color Design System + Bugfix Round 3 — 11 พฤศจิกายน 2026

Teacher Workspace ใช้ Modern Academic Blue tokens จาก `teacher_design.css` เฉพาะ Teacher: Search/Save สีน้ำเงิน, Approve/Accept/Complete สีเขียว, Reject สีแดง, Secondary พื้นขาว; Badge ใช้สถานะจริงและสีเดียวกันทั้ง Card/Table พร้อม Focus/Disabled/Loading/Reduced Motion. ดู [Tokens + Contrast Arithmetic](docs/development/TEACHER_COLOR_DESIGN_SYSTEM.md); ยังไม่รับรอง WCAG/Responsive จาก Browser.

แก้ SQL สถานะ Coop ENUM เทียบ text ให้เป็น text ทั้งสองด้าน โดยคง Ownership/Filters/Sort/Pagination/DTO. แยก Error โหลดรายการ/รายละเอียด/บันทึกและใช้ Retry เดิม. Advisor Operational List “ทุกสถานะของคำขอปัจจุบัน” รวม pending/confirmed/rejected เท่านั้นก่อน Count/Pagination; ไม่มี Superseded Filter, confirmed ใช้ “ยืนยันรับเป็นที่ปรึกษาแล้ว”. ประวัติ/Detail/สถานะใน DB และ Accept/Reject เดิมคงไว้. ข้อนี้แทนการแสดง Superseded ใน List จาก Round1–2 ด้านล่าง.

ผลผู้ใช้ล่าสุดตามคำสั่ง Round3: PASS4 / FAIL3 / NOT TESTED3; การแก้ Source ยังไม่เปลี่ยนผลเหล่านี้. **Tests: NOT RUN — USER-OWNED TESTING; Database/Schema/Seed Changes: NONE.** ดู [Audit + Root Cause](docs/audits/TEACHER_UX_COLOR_ROUND3_2026-11-11.md) และ [19-case Manual Retest](docs/testing/TEACHER_UX_COLOR_ROUND3_MANUAL_RETEST.md). **NEXT TASK: User Manual Chrome Retest.**

## Previous: Teacher Bugfix Round 2 — 11 พฤศจิกายน 2026

Teacherคำร้องสหกิจเริ่มที่“ทุกสถานะ (ไม่กรอง)” ค้นชื่อ/รหัส/บริษัท/ตำแหน่งข้ามสถานะภายใต้ClassAdvisorScopeเดิม. DashboardยังเรียกPendingQueueตามเดิม. Advisorใช้Label“คำขอเดิม (มีคำขอใหม่แทน)”สำหรับsuperseded โดยไม่เปลี่ยนStatus/Actions. ทั้งสามเมนูใช้PageSize10(default)/25/50, จำแยกเมนูด้วย`fitm.teacher.list-page-size.<menu>`, เปลี่ยนแล้วกลับหน้า1คงFilters/Sort/View. ListUIใช้`page_size=10|25|50`ที่BackendตรวจAllowlist; LegacyboundedlimitสำหรับDashboardยังใช้ได้และไม่เปลี่ยนPendingQueue. Count/Order/Paginationยังทำที่DBก่อนแบ่งหน้า; Documentsคงขนาดหน้าเดิม.

นักศึกษาในความดูแลเปิดRead-onlySharedModalจากCard/Table/Picker แสดงชื่อ/รหัส/สาขา/ปีภาค/หัวข้อ/บริษัท/Mentor+VerifiedStatusจากDetailจริง ไม่มีAuto-scrollไปInlineForm. PopupแยกStateจากSchedule/ResultForms; ปิดไม่ล้างSelection/Drafts. ปุ่มFooterไปWorkflowเดิมเมื่อผู้ใช้กดเท่านั้น ไม่มีสร้างนัด/ส่งEmailเอง. TeacherDetailเดิมเพิ่มMajor/TopicและAcademicPeriodต่อRequestจากModelsจริง ไม่เดาข้อมูล/ไม่เปลี่ยนStudentOwnerDTO.

ผลผู้ใช้RetestRound1วันที่11พฤศจิกายน2569 **PASS7 / FAIL3**; 7PASSและข้อจำกัดเฉพาะบัญชีคงตามที่รายงาน ไม่ถือSourceรอบ2เป็นผลผ่านใหม่. **Tests: NOT RUN — USER-OWNED TESTING; Database/Schema/Seed Changes: NONE.** ไม่ตรวจDB/API/Browserรอบนี้; CrossTeacherยังNOT VERIFIED. ดู [Round2Findings](docs/audits/TEACHER_BUGFIX_ROUND2_2026-11-11.md) และ [FocusedRetest](docs/testing/TEACHER_BUGFIX_ROUND2_MANUAL_RETEST.md). **NEXT TASK: User Manual Chrome Retest.**

## Teacher Manual Acceptance Bugfix Round 1 — 11 พฤศจิกายน 2026

ผลผู้ใช้53ข้อ: PASS27 / FAIL10 / BLOCKED16; Sourceรอบนี้แก้DashboardTaskให้เปิดRequestที่เลือก, Advisorทุกสถานะ(default)/superseded+Search+ScopedDetail, และนักศึกษาในความดูแลเลือก10(default)/25/50ต่อหน้าด้วยBackendCount. Documentsเพิ่มตัวเลือกไม่ระบุปี (ทุกปี/ทุกภาคยังรวมUnknown) และใช้PDF.jsCanvasในSharedModalแทนNativePDFiframe/Popup. Rendererใช้Libraryที่มีในBackendอยู่แล้ว ผ่านviewer-assetsแบบAllowlist เฉพาะLibrary/Fonts ไม่เปิดPrivateStorage; เอกสารยังผ่านAuthenticatedGET/Ownershipเดิม. ไม่มีPackage/Schema/Seed/Data writes.

TargetedSTU-01ที่อนุญาตโหลดServiceจริงdefault10+หน้าถัดไป8รวม18IDไม่ซ้ำ/total18, มีStructuredPeriod12/Unknown6; Mentor18รายไม่พบDuplicateRelationship/RepeatedNamesในScopeที่อ่าน. Book/Posterชื่อprofile.pdfมีMetadataถูกCategory/OwnerPath ไม่ย้ายไฟล์จากชื่อเพียงอย่างเดียว. หลักฐานนี้ไม่แทนChrome/APIJWT/FileBytesAcceptance. **Tests: NOT RUN — USER-OWNED TESTING** สำหรับการทดสอบอื่น; ยังไม่เปลี่ยนFAIL/BLOCKEDเป็นPASS. ดู [Root Causes / Evidence](docs/audits/TEACHER_BUGFIX_ROUND1_2026-11-11.md) และ [Focused Chrome Retest](docs/testing/TEACHER_BUGFIX_ROUND1_MANUAL_RETEST.md). **NEXT TASK: User Manual Chrome Retest.**

## Teacher Project Documents — 11 พฤศจิกายน 2026

Teacher → เอกสารโครงการ เปิดรายชื่อนักศึกษาสหกิจที่ `coop_advisor_teacher_id` ตรงกับบัญชีอาจารย์ พร้อมค้นหาชื่อ/รหัส/หัวข้อ/บริษัท, ปี/ภาค1–2/IT–INE, Sort, Backend Pagination และ Card/Table Preference แยกเมนู. เลือกนักศึกษาเพื่อโหลดรายละเอียดเล่มโครงการ PDF+Overleaf, โปสเตอร์ PDF/PNG/JPEG+Drive และ CO-09 PDF/ลิงก์/สถานะจริงแบบอ่านอย่างเดียว. Class Advisor หรือ Super Admin อย่างเดียวไม่มีสิทธิ์เข้าถึงเอกสารทุกคน.

เพิ่ม GET-only `/api/teachers/project-documents/students` และ Detail/Preview/Download ภายใต้ Student ID โดยใช้ Teacher JWT เดิมและตรวจ Ownership ทุกคำขอ. ไฟล์ผ่าน Private Storage เดิม, Revision Check, MIME/Size/Signature และ no-store/nosniff/CSP; Frontend โหลดเป็น Blob ผ่าน Authentication และล้างเมื่อปิด/ออกเมนู/Session เปลี่ยน. ไม่เปิด Public Storage หรือส่ง Token ใน URL. List โหลด Summary แบบ Bulk; Detail/Bytes โหลดเมื่อเลือก. ลิงก์ภายนอกใช้ Validator เดิมและสิทธิ์แชร์ของเจ้าของเอกสาร; CO-09 legacy HTTPS แสดงชื่อ Host ตาม Compatibility เดิม.

ปี/ภาคเป็นรอบสหกิจจาก Structured Data เดิม ไม่ใช่ปีของไฟล์: เอกสารปัจจุบันยังไม่มี Historical Academic Period Mapping. ไม่ทราบให้แสดงไม่ระบุ. **Database Changes: NONE; SOURCE UPDATED / PENDING USER TESTING.** ดู [Source Audit](docs/audits/TEACHER_PROJECT_DOCUMENTS_AUDIT_2026-11-11.md) และ [Manual Chrome Acceptance](docs/testing/TEACHER_PROJECT_DOCUMENTS_MANUAL_ACCEPTANCE.md) (ทุกข้อ NOT TESTED). **Tests: NOT RUN — USER-OWNED TESTING.** งาน Search/Filter/Card/Table/Sorting ก่อนหน้ายังรอผู้ใช้ทดสอบเช่นเดิม.

## Teacher Search / Academic Periods — 11 พฤศจิกายน 2026

Teacher → คำร้องสหกิจศึกษา / คำขอเป็นที่ปรึกษา / นักศึกษาในความดูแล เพิ่ม Toolbar ค้นหา ปีการศึกษา ภาคเรียน 1–2 และสาขา IT/INE พร้อมตัวกรองสถานะเดิม ค้นหา/ล้างตัวกรอง และยอดรวมจาก PostgreSQL. คำค้นและตัวกรองทำงานแบบ AND ก่อน Pagination ฝั่ง Backend; ไม่กรองเฉพาะข้อมูลที่โหลดแล้ว. ปีอื่นอ่านจากข้อมูลที่ Teacher มีสิทธิ์เห็น.

ทั้งสามเมนูเพิ่มปุ่ม “รายการ / ตาราง” ข้างจำนวนผลลัพธ์ ใช้ResultSet/Actions/Detailเดิมโดยไม่FetchเพราะสลับView และจดจำแยกเมนูด้วยlocalStorageเฉพาะ`card/table` (เริ่มCardเมื่อยังไม่มีค่าหรืออ่านStorageไม่ได้). Tableเลื่อนภายในContainerบนจอเล็ก. รายชื่อนักศึกษาในความดูแลยังใช้Panelร่วมกับนัดนิเทศ/ผลนิเทศ; Fieldsที่listAPIไม่คืนแสดงไม่ระบุ และเติมบริษัท/พี่เลี้ยงจากDetailเดิมเฉพาะคนที่เปิดดู โดยไม่เรียกDetailเพื่อเติมทุกแถว. ปี/ภาคอ่านจากListDTOตามSortingด้านล่าง. ดู [Manual Card/Table Acceptance](docs/testing/TEACHER_CARD_TABLE_MANUAL_ACCEPTANCE.md). **Card/Table และSearch/Filter/Dataset35คนยังPENDING USER TESTING.**

เพิ่มSort “ใหม่สุดก่อน”(default)/“เก่าสุดก่อน”ข้างCard/Table ทั้งสามเมนู; APIรับเฉพาะ`sort=year_desc|year_asc`และเรียงปี→ภาค→วันที่→IDในPostgreSQLก่อนแบ่งหน้า โดยUnknownอยู่ท้ายเสมอ. เปลี่ยนSortกลับหน้า1โดยคงSearch/Filters/Status/ViewและโหลดBackendใหม่; เปลี่ยนViewอย่างเดียวไม่Fetch. จดจำแยกเมนูด้วย`fitm.teacher.list-sort.<menu>`เฉพาะค่าSort. ปีในDropdownมาจากscopedDBmetadataและเรียงตัวเลขจากมากไปน้อย ไม่มีรายการปีคงที่ในFrontend. Supervisionlistเพิ่ม`academicPeriod`/`academicRequestId`/`academicSubmittedAt`จากรอบสหกิจที่มีStructuredPeriodจริงในการอ่านQueryเดียว; หากมีหลายรอบ เลือกรอบแรกที่ตรงFiltersและทิศSortเพื่อแสดง ไม่เปลี่ยนข้อมูลหรือAssignment. ไม่มีStructuredPeriodคงUnknownและไม่มีวันที่ที่เดาขึ้น. ข้อมูลบริษัท/พี่เลี้ยง/Studentstatusยังมีข้อจำกัดตามเดิม. **Sorting: PENDING USER TESTING; ไม่มีSchema/Seed/Data writesในงานนี้.**

เพิ่ม `coop_academic_periods` และ nullable `academic_period_id` บนคำร้องสหกิจ/คำขอที่ปรึกษา เพื่อเก็บรอบการศึกษาแยกจากชั้นปีของนักศึกษา. ข้อมูลเดิมคง Unknown และจะไม่ตรงตัวกรองปี/ภาคที่ระบุ; ไม่อนุมานหรือ backfill จากรหัส/วันที่. APIs เดิมคงรูปแบบเมื่อไม่ส่ง `metadata=1`; Teacher lists รองรับ `search/year/semester/major` และ opt-in metadata `{rows,total,years,offset,limit}` (Coop อยู่ใน `data`). Supervision คง `students` พร้อม metadata เพิ่มเติม.

Development `intern_system.public` ติดตั้ง additive upgrade และ Seed ชุดใหม่ 35 คนแล้ว (11 พ.ย. 2026): INSERT635 / UPDATE0 / DELETE0, IT19/INE16, ปี2567=10/2568=12/2569=13; SELECT หลัง Commit ยืนยันข้อมูลเดิมไม่เปลี่ยน. แยกจาก Demo15คนเดิม. ดูคำสั่ง ความปลอดภัย และ Manual Acceptance ใน [Teacher Demo](docs/development/TEACHER_DASHBOARD_DEMO.md). ไม่มี migration runner ใหม่หรือการเปลี่ยน Schema ตอน Backend startup; การใช้งาน Source ใหม่ต้อง restart Backend ตามปกติ. **Tests: NOT RUN — USER-OWNED TESTING; UI acceptance รอผู้ใช้ทดสอบ.**

## Student Project — Overleaf / Google Drive — 9 พฤศจิกายน 2026

Student → โครงการสหกิจศึกษา ใช้ CO-09 PDF+Overleaf, เล่มโครงการ PDF+Overleaf และโปสเตอร์ PDF/PNG/JPEG+Google Drive โดยเก็บไฟล์กับ URL แยกกันใน Card เดิม. ใช้ URL parser ตรวจ HTTPS/exact hostname: Overleaf รับ overleaf.com/www.overleaf.com ทุก Path; Poster รับเฉพาะdrive.google.comทุก Path โดยไม่บังคับ File/Folder ID. จำกัด2000ตัวอักษรและไม่รับข้อมูลเข้าสู่ระบบใน URL; ไม่ fetch URL/เชื่อม Drive API/OAuth และไม่บังคับ Public. นักศึกษาตรวจสิทธิ์แชร์เอกสารเอง; รูปแบบ URL ถูกต้องไม่รับรองว่าเปิดเอกสารได้. CO-09 Legacy HTTPS เดิมยังแสดงได้ ไม่ backfill/ย้ายURL และการบันทึกใหม่ต้องOverleaf.

**Development schema installed — Runtime Acceptance PENDING USER TESTING.** ติดตั้ง `coop_project_links` ใน Development intern_system/public แล้วเมื่อ9พฤศจิกายน2026ตาม [Handoff](HANDOFF_fitm-intern.md); ไม่ยืนยัน Target อื่น. Model/integrity และ SQL แบบadditiveแยกจากStudentFile/CO-09เดิม ตาม [Schema guide](docs/database/STUDENT_PROJECT_LINKS_SCHEMA.md); เมื่อไม่มีSchemaคืน503เฉพาะlink API ไม่มีfake success. ไม่ใช้db:init/reset/sync/alterหรือmigration runnerเก่า. [Manual Retest](docs/testing/STUDENT_PROJECT_LINKS_MANUAL_RETEST.md) ทั้ง16กรณียังรอผลผู้ใช้. Book/Posterโหลดลิงก์อัตโนมัติและไม่มีปุ่มReloadแยก; หากGETล้มเหลวแสดงไทยและเก็บร่าง กดบันทึกลิงก์เพื่อลองGETอีกครั้งโดยยังไม่ส่งPUTในคลิกนั้น. Conflictยังยืนยันก่อนแทนร่างผ่านModalเดิม. ไม่อ้างผลChrome/PUTจากการอ่านSourceหรือผลDBในประวัติ.

## Job Cards / Focal Solution — 8 พฤศจิกายน 2026

การ์ดผลเดียวใช้เต็มContainer; หลายผลใช้2คอลัมน์เมื่อDesktopและContainerกว้างพอ ส่วนTablet/Mobileใช้1คอลัมน์. ปุ่มติดต่อ/เขียนคำร้องสูงเท่ากันและเรียงแนวตั้งเมื่อพื้นที่แคบ; Contact SectionขยายในCardและคงShared Confirmationก่อนเปิดฟอร์มเดิม.

**แก้ข้อมูลจริงในDevelopmentแล้วเฉพาะ Internth16858 / Focal Solution / Software Engineer (Frontend):** โทร02-107-1086, อีเมลทั่วไปinfo@focalsolution.com, เว็บไซต์https://focalsolution.com; สำนักงาน416/169 Soi Lad Phrao 87 (Chanthra Suk), Khlong Chaokhun Sing, Wang Thonglang, Bangkok 10310. ตำแหน่งเป็นWFH, จำนวนรับตามต้นทาง2, ทำงาน5วัน/สัปดาห์09:00–18:00, เบี้ยเลี้ยง **400บาท (ต้นทางไม่ระบุหน่วยชัดเจน)**. ไม่อ้างเปิดรับปัจจุบันหรือHRโดยตรง. ที่มาคือข้อมูลที่ผู้ใช้ตรวจสอบแล้วจาก[เว็บไซต์บริษัท](https://focalsolution.com/)และ[ประกาศInternth](https://internth.com/job/16858); รอบนี้ไม่ได้ค้นเว็บ.

API Matching/Browsingเพิ่ม `contact.source`, `email_source_verified`, `phone_source_verified`, `website`, `office_address`, `samples_visible`, `job_information_source` และ `work_schedule`; เก็บprovenanceในdescriptionเดิม ไม่มีSchemaใหม่. แยกหลักฐานเว็บไซต์จากemail verification/account approval. Focalแสดงtel/mailtoจริง; บริษัทDevelopmentอื่นแสดงค่าตัวอย่างเฉพาะDevelopmentพร้อมป้าย “ข้อมูลจำลองสำหรับทดสอบ” ครั้งเดียวและไม่มีtel/mailto. คงProduction fixture guardsเดิม.

Targeted correctionใช้ [correctFocalSolutionDevelopment.js](backend/src/db/correctFocalSolutionDevelopment.js) กับlocaldevelopment `intern_system/public` ผ่านtransaction/identity guards/idempotent updates: ดำเนินการแล้วCompany1/Job1/เพิ่มWFH1, บริษัทอื่นและVerification/Approvalไม่เปลี่ยน. สำหรับการseedDatabaseใหม่ให้เรียกscriptนี้จากbackendด้วย `node src/db/correctFocalSolutionDevelopment.js` หลังseedและก่อนpublisher โดยใช้process env NODE_ENV=development, DB_NAME=intern_system, DB_PORT=5432 และDB_HOSTที่อยู่ในlocalguard; รอบนี้Executeผ่าน127.0.0.1. ไม่ต้องresetหรือseedซ้ำสำหรับฐานปัจจุบัน. PublisherรองรับFocalที่แก้แล้วโดยตรวจpersisted provenance; ไม่ได้รันซ้ำเพื่อทดสอบ.

**Tests: NOT RUN — USER-OWNED TESTING. NEXT TASK: USER MANUAL RETEST.** ผู้ใช้ตรวจDesktop/Tablet/320/390px, Contact/ลิงก์/400บาท/WFH, Top10/Resume และConfirmation→ฟอร์มเดิม; ยังไม่รับรองผลRuntimeหรือResponsiveจากSourceเพียงอย่างเดียว.

## Top 10 Job Matching / Contact / Coop Request — 8 พฤศจิกายน 2026

**Development publication ทำแล้ว:** Execute [publisher](backend/src/db/publishInternthDevelopment.js) กับ `intern_system/public` สำเร็จ เปลี่ยนเฉพาะ **18 Internth jobs → published / updated18 / skipped0 / blocked0 / expiry cleared0**. ใช้manifestจากSeederเดิม ตรวจUUID/Source URL/title/quota/company/submission identityครบก่อนเขียนในtransaction/advisory lock. การPublishไม่เพิ่มบริษัท/งานและไม่เปลี่ยนCompany/Submission/verified_at/review history/University Approval/Partnership. published_atเป็นเวลาปฏิบัติการเผยแพร่ข้อมูลDevelopment ไม่ใช่วันรับรองหรือหลักฐานเปิดรับจริง. ภายหลังแก้เฉพาะFocalตามหัวข้อล่าสุดด้านบน; บริษัทอื่นยังมีcontacts/address/allowance/workdaysจำลองและHiring UNKNOWN.

- **Matching:** TF-IDF+cosineเดิม, threshold0.05/round4decimal/tie-break UUIDเดิม; คืนสูงสุด **10** ผลจริง ไม่เติมให้ครบ. Source=skills ใช้เฉพาะชื่อComputer Skillsที่Saveแล้ว+Related Skills ไม่เติมmajorIT/INE/ชื่อสาขาเข้าcandidate; สาขาแสดงเพื่อการศึกษาเท่านั้นและprogram.used_as_text=false. ไม่เพิ่มSkill Level Weight ไม่เปลี่ยนtokenization/stopwords/NLP/resume processing. source=resumeใช้ข้อความไฟล์เดิม; combinedเดิมคง65:35เมื่อมีทักษะ+Resume.
- **Development boundary:** published/unexpired queryและjob-context selectionยอมรับ18UUIDชุดนี้เฉพาะ localNODE_ENV=development+intern_system+port5432; นอกtargetนี้ยังexcludeUUIDเดิม. ไม่ลดStaff verification/review guardsหรือเปิดProductionให้ข้ามverification. คำสั่งpublicationรอบนี้แทนข้อห้ามให้fixtureเข้าMatching/selectionในหัวข้อประวัติด้านล่างเฉพาะDevelopment datasetนี้.
- **API / Browsing:** คงGET `/api/job-matches/me/source`, POST `/api/job-matches/me`, matching_source/matching_analysis/explanation. development_listingsคืน[]เพื่อcompatibility; UIใช้เฉพาะmatchesในRecommendations. SourceเดิมมีCompany autocompleteแต่ไม่มีgeneral Job Browsing endpoint จึงเพิ่มowner-protectedGET `/api/job-matches/me/jobs?q=&category=&province=&page=` ในrouter/authเดิม คืนjobs/page/limit12/totalจากPostgreSQL ไม่มีscore/rank/NLPcall. ใช้published eligibilityเดียวกัน มีsearch/title-description-company, category/province filters และpagination แยกจากTop10.
- **UX/UI:** หน้าเดิมใช้Skill Chipsแยกสาขา, loading spinner/error/retry/stale guards, Modern Cardsพร้อมอันดับ/ตำแหน่ง/บริษัท/Internth/score×100ปัด **1decimal** และprogressbar เช่น0.7825→78.3%. แสดงชื่อทักษะที่พบและรายละเอียดงานแบบสั้น; เอาformula/raw input/tokenization/weights/debug/ข้อจำกัดหลายย่อหน้าออกจากUIทั่วไป. Backendยังเก็บexplanation/actualinputsเพื่อDeveloper; renderertechnicalเดิมรักษาไฟล์ไว้แต่ไม่ใช้ในหน้าปกติ. Cards/Browsing/contactมีscoped CSS/min-width/wrap/focus/44px controlsสำหรับDesktop/Tablet/Mobile; ไม่เปลี่ยนเมนูอื่น/Branding.
- **Contacts:** Focalมีข้อมูลทั่วไปจากเว็บไซต์บริษัทตามprovenanceที่ผู้ใช้ให้ แยกจากemail verification; ใช้tel/mailtoได้ตามหัวข้อล่าสุด. อีก11บริษัทคงSyntheticพร้อมป้ายรวมในContactเฉพาะDevelopmentและไม่มีลิงก์โทร/ส่งอีเมล. Reserved example/test domainsอื่นยังถือเป็นจำลอง. รายการทั่วไปที่ไม่มีwebsite provenanceยังคืนเฉพาะemailที่มีemail_verified_atและไม่ใช่domainจำลอง; ไม่อ้างเบอร์โทรว่าverifiedโดยไม่มีหลักฐาน. ไม่เทียบemail verificationกับUniversity Approval.
- **Coop Request:** “เขียนคำร้องสหกิจศึกษา” ในRecommendationและBrowsingเปิดShared Confirmationชื่อบริษัท/ตำแหน่ง พร้อมคำแนะนำให้ติดต่อบริษัท. Cancel/Escapeไม่เปลี่ยนDraft/หน้าจอ/สร้างคำร้อง; Confirmโหลดlive published job context แล้วเปิดฟอร์มเดิมพร้อมcompany/job IDsและprefill. เริ่มสร้างคำร้องเฉพาะForm Submit. ไม่มีcheckbox/หลักฐานติดต่อบังคับ; คงAdvisor/Academic/Snapshot/Revision/RBAC/State Machineและerrorจริงเดิม. Contactที่ยังไม่ยืนยันไม่ใช่เหตุปิดปุ่ม.

Source IDs: **2868,15104,8372,17213,9656,10373,10323,12914,12910,16630,16633,16858,19736,12564,13693,2495,9249,14165**. รันpublisherจาก`backend`ด้วย `node src/db/publishInternthDevelopment.js` และprocess env development/DB_NAME=intern_system/localDB_HOST/DB_PORT=5432ตามconfigเดิม; ใช้host127.0.0.1:5432ในการExecuteรอบนี้. Rerunมีidentity guardsและไม่อัปเดตแถวที่published/date/expiryพร้อมอยู่แล้ว แต่ไม่ได้รันซ้ำเพื่อทดสอบ.

**Tests: NOT RUN — USER-OWNED TESTING.** การPublishเป็นexecution evidence ไม่ใช่ผลNLP/API/Browser/Responsive/Submit. ยังไม่ได้เรียกNLPเพื่อดูจำนวนงานที่ผ่านเกณฑ์จริง ไม่มีคะแนนที่สร้างเอง ไม่restart/build/deploy/แก้env/Commit/Push. Pending enhancement: contact provenanceสำหรับบริษัทอื่นนอกFocalและper-skill score attribution; ไม่มีpublication blockerค้าง. **NEXT TASK: USER MANUAL RETEST — TOP 10 JOB MATCHING / CONTACT / COOP REQUEST** ตาม[คู่มือ](docs/testing/JOB_MATCHING_MANUAL_RETEST.md) โดยใช้นโยบายContactล่าสุดด้านบนสำหรับFocalและsamples.

## ประวัติ — Explainable Job Matching ก่อน Top 10 — 8 พฤศจิกายน 2026

ผลแนะนำใช้ **TF-IDF + cosine similarity** จากคำหลัง lowercasing/ลบสัญลักษณ์/ตัดคำไทยอังกฤษ/กรอง stopwords ตาม Source เดิม ไม่ใช่ Semantic Model หรือ LLM. เลือกทักษะใช้ข้อความสาขา + ชื่อ Computer Skills ที่บันทึก + Related Skills; เลือก Resume ใช้ข้อความไฟล์ที่อ่านได้จริง. APIแบบเดิมไม่ระบุsourceและมีทั้งสองแหล่งยังใช้ **0.65×Profile +0.35×Resume**; ไม่เปลี่ยน Algorithm/Weights. IT/INE เป็นข้อความ major ที่ใช้ประกอบ ไม่ใช่ตัวกรองสิทธิ์/การรับรองคุณสมบัติ. ฝั่งประกาศใช้ title/category/description ไม่ใช้ชื่อบริษัท/จังหวัด/เบี้ยเลี้ยงคำนวณคะแนน.

- **Score จริง:** ช่วง0–1 แสดง×100เป็นเปอร์เซ็นต์ความคล้ายข้อความ ไม่ใช่โอกาสได้งาน. ขั้นต่ำ0.05ก่อนปัด, ปัดคะแนน4ตำแหน่ง, เรียงจากมากไปน้อย/UUIDเมื่อเท่ากัน, สูงสุด5รายการ. TF-IDF fitใหม่กับcandidate+ประกาศทั้งหมดต่อรอบ จึงเทียบคะแนนข้ามชุดงานอย่างตรงตัวไม่ได้. ถ้าไม่มีpublished candidatesจะไม่เรียกNLPและไม่มีคะแนนจำลอง; Development previewsไม่มีscore/rankเช่นเดิม.
- **API เพิ่มแบบ additive:** คง `GET /api/job-matches/me/source`/`matching_source`/`matches`/`development_listings`; ผลสำเร็จ `POST /api/job-matches/me` เพิ่ม `matching_analysis` (Algorithm/สูตรเดิม/สาขา/saved vs input skills/แหล่งข้อมูล/ข้อความที่ส่งก่อนตัดคำ/ข้อจำกัด) และ `matches[].explanation` (เหตุผล/ชื่อทักษะที่พบแบบตรง/fieldหลักฐาน/ทักษะอื่น/ข้อความประกาศที่ใช้). Resume responseเพิ่มsaved `matching_source` ด้วยเพื่อแยกข้อมูลที่บันทึกไว้จากข้อมูลที่ใช้จริง; NLP candidateยังเป็นResumeเท่านั้น. ทั้งหมดowner-only/private,no-store ไม่รับDraftหรือเก็บข้อมูลใหม่. กรณีไม่เรียกNLPใช้ computed=false และแยก prepared_input_text จากข้อความที่ส่งจริง.
- **Job Cards:** มีเหตุผลสั้น รายชื่อที่พบตรง และส่วนขยาย “ทำไมระบบแนะนำงานนี้?”; ส่วน “ข้อมูลที่ใช้วิเคราะห์รอบล่าสุด” แยก Profileที่บันทึก/ชื่อที่ส่งก่อนตัดคำ/ข้อความ Profile–Resume จริง. แสดงชื่อและระดับเดิม แต่ระดับไม่ใช้เพิ่มWeight. ตรวจชื่อแบบliteral/case-insensitive/ยุบช่องว่าง/ขอบคำ โดยไม่แปลงaliasหรือเดาsemantic; การตรวจนี้ไม่เข้าRanking/Score. Related Skillsยังเป็นfree text ไม่เดาแยกเป็นRequired Skills. Previewคงป้ายจำลองและอธิบายว่าไม่ได้ส่งคำนวณ.
- **Limitations / Pending Enhancements:** ยังไม่มีtoken/per-skill score contribution, proficiency weighting หรือsemantic alias support. ชื่อที่ส่งเป็นInputอาจถูกตัดคำ/กรองออก; การพบชื่อไม่ยืนยันข้อบังคับ/บริบทปฏิเสธ และไม่พบชื่อไม่ใช่ไม่ผ่านคุณสมบัติ. Skills/Work summaryจากประกาศไม่ใช่คุณสมบัติบังคับที่รับรองแล้ว. คำอธิบายเป็นหลักฐานข้อความและวิธีคำนวณ ไม่ใช่หลักฐานว่าระบบแม่นยำ. ไม่เพิ่ม AI API/Model/Schema/Database writes.

**Tests: NOT RUN — USER-OWNED TESTING. NEXT TASK: USER MANUAL RETEST.** ใช้ [คู่มือตรวจคำอธิบาย/คะแนนและ Expected vs Actual](docs/testing/JOB_MATCHING_MANUAL_RETEST.md) สำหรับงานเกี่ยวข้อง/ไม่เกี่ยวข้อง, exact vs similarity, Inputล่าสุด, Ranking, Resume, Preview, Keyboard/Desktop/Mobile; ผู้ใช้เป็นผู้กรอกผล ไม่รันทดสอบแทนและไม่แก้ข้อมูลเพื่อให้มีคะแนน.

## ประวัติ — Student Computer Skills → Job Matching — 8 พฤศจิกายน 2026

หน้าค้นหาสถานประกอบการอ่านทักษะที่บันทึกแล้วจาก Backend: Computer Skills อยู่ใน `StudentSkill/student_skills` (`category=computer`, `skill_name`, `proficiency`) ส่วน Related Skills ยังคงเป็นข้อความแยกใน `student_profiles.related_skills`. ไม่ใช้ค่าจากฟอร์มหรือ Draft และไม่แก้ข้อมูลทักษะเดิม. ก่อนแก้ หน้าจอและ Matching อ่าน Related Skills เพียงอย่างเดียว จึงไม่เห็น Computer Skills ที่บันทึกใน Profile.

- เพิ่ม owner-only `GET /api/job-matches/me/source` ใช้ Student authentication/actor guard เดิม คืน `{matching_source:{major,related_skills,computer_skills:[{id,skill_name,proficiency,proficiency_label}]}}` พร้อม `Cache-Control: private, no-store`. อ่านเฉพาะสาขา/Related Skills/Computer Skills ของผู้ล็อกอิน ไม่อ่านข้อมูลส่วนตัวอื่นหรือ Language Skills.
- `POST /api/job-matches/me?source=skills` อ่าน projection เดียวกันจาก Database ทุกครั้ง และคืน `matching_source` ในผลสำเร็จเพื่อให้ UI แสดงทักษะชุดที่ใช้วิเคราะห์จริง; คง `matches`/`development_listings` เดิม. `source=resume` ใช้ข้อความ Resume เป็น NLP candidate เดิม และรอบ Explainable Matching เพิ่ม saved projectionเพื่อแสดงบริบทเท่านั้น ไม่บังคับว่าต้องมี Computer Skills/ไม่ใช้ระดับคำนวณคะแนน.
- หน้าเว็บโหลดใหม่ทุกครั้งที่เปิดเมนูค้นหา; หลัง Profile บันทึก/โหลด snapshot สำเร็จจะล้าง snapshot ของ Matching และโหลดอีกครั้งเมื่อเมนูเปิดอยู่. แสดง Computer Skills หลายรายการพร้อมระดับภาษาไทย และแยกข้อความทักษะเพิ่มเติมที่เกี่ยวข้อง. แสดง “ยังไม่ได้ระบุ” เฉพาะเมื่อ Backend คืนว่าไม่มีทักษะทั้งสองประเภท; Loading/Error ไม่อ้างว่าไม่มีข้อมูล. มี sequence/session/save-version guards กัน response เก่าทับข้อมูลใหม่ ไม่เปลี่ยน Draft ใน Profile.
- Matching ใช้สาขา + ชื่อ Computer Skills ที่บันทึกจริง + Related Skills ภายใต้ text limit20,000เดิม; ชื่อ Computer Skills ซ้ำถูกใช้ครั้งเดียวในข้อความโดยไม่แก้ records. ไม่เพิ่ม Algorithm/Weight/Score. ระดับ `very_good/good/moderate/fair` แสดงเป็น ดีมาก/ดี/ปานกลาง/พอใช้ แต่ NLP `job-matching.v1` รับเฉพาะ text/resume_text และยังไม่รองรับ proficiency weighting: **Pending Enhancement** ต้องมีข้อกำหนดก่อนเพิ่ม. Language Skills/Related Skills ใน Profile คงความหมายและข้อมูลเดิม.

**Tests: NOT RUN — USER-OWNED TESTING. NEXT TASK: USER MANUAL RETEST** — ตรวจหลายทักษะ/ระดับ, Save แก้ไข/ลบแล้วกลับเมนู, Draft ที่ยังไม่ Save ไม่ปน, Related Skills อย่างเดียว/ไม่มีทักษะ, IT/INE, error/session/race และ Resume Matching เดิม. ไม่แก้ Schema/Student records/12 Companies/18 Jobs/Approval/RBAC หรือรันทดสอบ/เชื่อมฐานข้อมูลในงานนี้.

## ประวัติ — Internth Development Dataset ก่อน Publication — 8 พฤศจิกายน 2026

ใช้ [Development Seeder](backend/src/db/seedInternthDevelopment.js) นำเข้า Dataset ที่ผู้ใช้ให้มา **12 Companies / 18 Job Listings** พร้อมข้อมูลจำลองที่ผู้ใช้อนุญาต. **รันจริงวันที่ 8 พฤศจิกายน 2026 (Asia/Bangkok): Companies inserted 12 / already exists 0 / skipped 0 / failed 0; Submissions inserted 12; Jobs inserted 18 / already exists 0 / skipped 0 / failed 0.** Sequelize transaction commit สำเร็จใน `intern_system/public` โดยเพิ่มรวม **42 records**; ไม่มี update/delete/DDL. ผลนี้แทนรอบเตรียมข้อมูลก่อนหน้าที่ข้าม 12/18 เพราะ Required Fields ขาด (เก็บประวัติใน Handoff).

- **Models / Tables:** เขียนเฉพาะ `Company → companies` 12, `JobSubmission → job_submissions` 12, `JobPosting → job_postings` 18. แต่ละบริษัทใช้ Company ID และ Submission ID เดียวสำหรับงานของตน; Job.company_id ตรงกับ Submission.company_id. `JobPostingWorkMode → job_posting_work_modes` ไม่เพิ่มข้อมูลเพราะไม่ทราบ work mode; ไม่ audit ทั้งฐานซ้ำ.
- **Required Fields Completed / Synthetic:** เติม email/normalized_email/phone/address_no/district/province ตามตารางข้อมูลจำลองที่ผู้ใช้ส่งใหม่; บ้านเลขที่พร้อมถนนอยู่ใน address_no (ไม่มี street field), กรุงเทพฯ normalize เป็นกรุงเทพมหานคร. Required subdistrict ที่ยังไม่มีในข้อมูลใช้ `แขวงตัวอย่าง (Development)` หรือ `ตำบลตัวอย่าง (Development)` ตามสิทธิ์สร้าง Required Fields จำลองเพิ่มเติม. รหัสไปรษณีย์ไม่มี column จึงเก็บใน description ของงาน/Seeder. Submission ใช้ submitted_email/normalized_submitted_email จำลองเดียวกับบริษัท. Job.compensation_text เก็บอัตรา 7,000–10,000 **บาท/เดือน** ตาม Source ID ที่ผู้ใช้กำหนด พร้อมข้อความ `ข้อมูลจำลองสำหรับ Development`; work_days_per_week=5 เป็น Development estimate. ไม่ใช่ข้อมูลติดต่อ/เงื่อนไขจ้างงานจริง และไม่ส่งข้อความไปช่องทางเหล่านี้.
- **Status / Workflow:** ทั้ง Submission และ Job เริ่ม `pending_email_verification`; Company.email_verified_at, Submission.verified_at, Job.reviewed_at/published_at เป็น NULL. submitted_at/timestamps คือเวลานำเข้า ไม่ใช่วันที่บริษัทลงประกาศจริง. ไม่สร้าง verification tokens/email, company login accounts, reviewer/approval history หรือหลักฐานมหาวิทยาลัย. `pending_review → published` ของงานจริงยังใช้ workflow เดิม; ไม่ approve ข้อมูลจำลอง.
- **Duplicate Prevention:** UUIDv5 URL namespace: Job ID มาจาก `https://internth.com/job/<ID>`; Company/Submission ID มาจาก fixture key คงเดิมใน [Shared Metadata](backend/src/services/internthDevelopmentData.js). Transaction มี advisory lock เฉพาะ importer; ตรวจ Company ID/name/normalized_name/email/normalized_email และ Source UUID/URL marker ใน description ก่อน create. พบ identity conflict ให้ข้าม ไม่รวม/ทับบริษัทเดิมจากชื่ออย่างเดียว. กัน ID/URL ซ้ำใน Dataset; ไม่มี update/delete บน rerun และ PK ป้องกัน UUID ซ้ำ. **ไม่ได้รันซ้ำเพื่อทดสอบ idempotency** ตามคำสั่ง no tests; source URL marker ไม่ใช่ global unique constraint สำหรับ importer อื่น.
- **Source Metadata:** Source Internth, public internship listings, snapshot 8 November 2026; Source Verified ตามข้อมูลค้นที่ผู้ใช้ส่งมาเท่านั้น ไม่ได้ค้นเว็บ/Scrape/ตรวจหน้าประกาศซ้ำ. `Current Hiring Status: UNKNOWN / UNVERIFIED`, `University Approval: NOT VERIFIED`, `Company Partnership: NOT VERIFIED`. Skills/Work เป็นสรุปสำหรับค้นหา/จัดหมวด ไม่ใช่คุณสมบัติบังคับทุกข้อ.
- **Source Storage:** ไม่มี dedicated Source Job ID/URL columns; เก็บ `Source: https://internth.com/job/<ID>` และ Internth Job ID ใน Job.description พร้อม Skills/Work, synthetic label และข้อจำกัด. Source ID→Job UUID/Company UUID อยู่ในผล Execute Seeder และคำนวณซ้ำได้จาก Shared Metadata; mapping ชื่อ/ตำแหน่งด้านล่างคงเดิม. ไม่เพิ่ม Migration/Schema.
- **Existing API / UI:** `POST /api/job-matching/me` คง `matches` ของ published/unexpired jobs จริง และเพิ่ม `development_listings` จาก PostgreSQL เฉพาะ UUID ชุดนี้ใน local `NODE_ENV=development` + `intern_system` + port5432. แสดงเป็นตัวอย่างในเมนูค้นหาเดิมหลังเลือกวิเคราะห์จากทักษะ/Resume และผ่านการตรวจข้อมูลต้นทางเดิม; ไม่ส่งเข้า NLP ไม่สร้าง score/rank ไม่เสนอปุ่มเลือกยื่นคำร้องสำหรับตัวอย่าง. มีป้าย `ข้อมูลจำลองสำหรับ Development`, จำนวนตาม snapshot, สถานะไม่ยืนยัน และลิงก์ Internth. Company search/duplicate API เดิมเพิ่ม marker ให้บริษัทชุดนี้; รายการและที่อยู่ที่เลือกในฟอร์มติดป้ายจำลอง. ไม่ hardcode รายการบริษัทใน Frontend.
- **Production Boundary:** Seeder ปฏิเสธ target ที่ไม่ใช่ local Development; ไม่มี deploy/เขียน Production. นอก Development target, Company search/duplicate ไม่คืน UUID บริษัทชุดนี้ และไม่ส่ง development_listings. Shared published-job eligibility แยก UUID งานจำลองออกจาก matching/selection เสมอ เพื่อไม่ให้กลายเป็นประกาศจริงแม้มีการเปลี่ยน status ภายหลัง. ไม่แก้ Staff review/verification หรือ workflow งานจริง.

| Company (Dataset identity) | Source Job ID — Title (Positions) |
| --- | --- |
| บริษัท อาร์ แอนด์ ดี บีไอ จำกัด | 2868 — Data Analyst (3) |
| บริษัท กรีนวิง จำกัดและบริษัทฯ ในเครือ | 15104 — Data Analyst (1); 8372 — IT Support (2) |
| CloudEngine Digital Co. Ltd | 17213 — Network Engineer (10) |
| บริษัท ไอที สมาร์ท โซลูชั่น จำกัด (ภูเก็ต) | 9656 — Network engineer (2); 10373 — ไอที ซัพพอร์ต (IT SUPPORT) (2) |
| A-HOST Co.,Ltd. | 10323 — Cloud and System Engineer (10) |
| ฝากด้วย โลจิสติกส์ แอนด์ ดิจิทัล แพลตฟอร์ม จำกัด | 12914 — DevOps Engineer (1); 12910 — Back-End Developer (1) |
| INBLACK GAMING CO., LTD. | 16630 — IT Support (Software Tester) (2); 16633 — Front End Developer (2) |
| Focal Solution | 16858 — Software Engineer (Frontend) (2) |
| บริษัท แอคเซลล่า จำกัด | 19736 — Full Stack Developer (1) |
| Cyber Defense Co., Ltd | 12564 — SOC Analyst (1) |
| The Study | 13693 — Motion Graphic Design (1); 2495 — Editor (2) |
| บริษัท สหมงคลฟิล์ม อินเตอร์เนชั่นแนล จำกัด | 9249 — Production (Editor) (2); 14165 — IT Support (2) |

เรียกจากโฟลเดอร์ `backend`: `node src/db/seedInternthDevelopment.js` โดย process environment ต้องเป็น `NODE_ENV=development`, target `DB_NAME=intern_system`, local `DB_HOST` และ `DB_PORT=5432`; credentials ใช้ Backend config เดิมโดยไม่แสดงค่า. การ Execute จริงรอบนี้ใช้ host `127.0.0.1:5432` ตาม Compose ของ `intern_postgres` และ query ยืนยัน `intern_system/public` ใน Sequelize `READ COMMITTED` transaction ก่อน insert. Backend config ปัจจุบันระบุ development/postgres:5432/intern_system ตาม env_file ของ Compose; อ่านเฉพาะ config ไม่เรียก API/health เพื่อยืนยัน runtime. ไม่เรียก authenticate/health checks, sync/init/reset หรือ Application startup. ไม่ใช้ `npm run seed:jobs` สำหรับ Dataset นี้ เพราะ Demo Seeder เดิมสร้าง verified/published synthetic data.

**Pending Decisions / Remaining Issues:** ไม่มี Blocker การนำเข้าค้าง; รายการนี้ยังไม่ verified/published และไม่ใช่ผลจับคู่หรือประกาศที่เปิดรับจริง. การใช้ข้อมูลจริง/ยืนยันอีเมล/รับรอง/เปิดรับต้องมีข้อมูลและงานอนุมัติแยก ห้ามใช้ช่องทางจำลองติดต่อจริง. **Tests: NOT RUN — USER-OWNED TESTING. NEXT TASK: USER MANUAL TESTING** — ผู้ใช้ตรวจ Company search/ป้ายที่อยู่, เมนูค้นหาด้วยทักษะหรือ Resume ที่มีข้อความพร้อม, ตัวอย่าง18งาน/Source URL/เบี้ยเลี้ยงบาทต่อเดือน/วันทำงาน, ไม่มี score/ปุ่มยื่นคำร้องของตัวอย่าง และ published workflow ของงานจริงยังเดิม. UI/API/production exclusion/runtime และ rerun/concurrency ยังไม่ได้ทดสอบ; ไม่มี restart/build/deploy หรือเปลี่ยน env ในงานนี้.

## Student Coop Request — Pre-submission Advisor & Head UI — 8 พฤศจิกายน 2026

ก่อนยื่นคำร้อง แสดง Advisor และ Head แบบ read-only จาก Backend โดยโหลดอัตโนมัติเมื่อเปิดฟอร์ม; แสดง error/missing data เมื่อข้อมูลไม่พร้อม. ไม่มีปุ่มไป Profile, success helper ของ Advisor, สถานะพิจารณา Head หรือปุ่ม Head Refresh ในฟอร์ม. คง Advisor readiness/submit validation เดิม; หาก Head โหลดล้มเหลวให้เปิดฟอร์มใหม่เพื่อโหลดอีกครั้ง.

“วันที่ในแบบฟอร์ม” ใช้ `Intl.DateTimeFormat` ตาม `Asia/Bangkok` ภาษาไทย/ปฏิทินพุทธ คำนวณทุกครั้งที่เปิดฟอร์ม ไม่ส่งใน payload และไม่แทนวันที่อนุมัติ. หลังยื่น ส่วนติดตามยังแสดง `submitted_at` จริง; รายละเอียดคง Review History/ชื่อผู้พิจารณา/ผล/เหตุผล/เวลาจาก Backend รวม Retry/Refresh เดิม. ไม่มี API/Workflow/RBAC/Schema เปลี่ยนรอบนี้. **Tests: NOT RUN — USER-OWNED TESTING; NEXT TASK: USER MANUAL RETEST.** รายละเอียดและข้อจำกัดใน [Current Handoff](HANDOFF_fitm-intern.md).

## Student Coop Request — Delivery Methods & Department Head Data — 8 พฤศจิกายน 2026

Source ปรับส่วนจัดส่งหนังสือให้หัวข้ออยู่ภายในขอบพร้อมระยะห่างและ checkbox ที่เลือกได้หลายวิธี; ตัวเลือกเรียงสามคอลัมน์เมื่อพื้นที่เพียงพอและปรับตามความกว้าง. ส่วนหัวหน้าภาควิชาอ่านข้อมูลผ่าน Backend แยกผู้รับผิดชอบปัจจุบันออกจากผู้พิจารณาจริง; รายละเอียดคำร้องที่ยื่นแล้วมี Loading/Missing/Error/Retry/Refresh ส่วนฟอร์มก่อนยื่นใช้ UX ล่าสุดตามหัวข้อด้านบน. **USER MANUAL RETEST PENDING; Tests: NOT RUN — USER-OWNED TESTING.** ยังไม่ได้ยืนยัน Runtime/Database/Browser ในงานนี้.

- เพิ่ม `GET /api/coop-requests/department-head` สำหรับ Student `co_op` ที่ Login เอง: `{success,data:{resolution,department,current_responsible_head}}`. `resolution`: `resolved`, `missing_advisor_department`, `missing_head`, `ambiguous`. Head projection ส่งเฉพาะ id/academic_title/first_name/last_name/position/department; ไม่ส่ง credentials/email หรือรายชื่อ candidate ทั้งหมด.
- `GET /api/coop-requests/:id` เพิ่ม `data.department_head` รูปแบบเดียวกัน และเพิ่ม `position` ใน `reviews[].teacher`; คง owner-only access/response fields เดิม. ทั้งสอง GET ใช้ `Cache-Control: no-store`. ไม่เปลี่ยน validation, delivery field names/values หรือ create payload.
- ผู้รับผิดชอบมาจาก saved Class Advisor → department → active Teacher ที่เป็น Head และผ่าน account-access guard เดิม. หากมีหลายคน/ไม่มีคนที่ระบุได้ จะไม่เดาชื่อหรือมอบหมายใหม่; Review History ยืนยันผล/เหตุผล/เวลาพิจารณาเท่านั้น ไม่อนุมานจากสถานะ approved. ชื่อ/ตำแหน่งผู้พิจารณาอ่าน Teacher ปัจจุบันที่เชื่อมกับ Review เพราะไม่มี historical name/position snapshot.

ไม่เปลี่ยน A08, Class Advisor Assignment, Academic Eligibility/Snapshot/History, Workflow, RBAC/Auth หรือ Database Records/Schema. **NEXT TASK: USER MANUAL RETEST** ตาม [Current Handoff](HANDOFF_fitm-intern.md).

## Development Workflow & Testing Responsibility

ข้อตกลงมีผล **30 พฤศจิกายน 2026 (Asia/Bangkok)** ตาม [AGENTS.md](AGENTS.md) และ [Project Development Standard](docs/architecture/PROJECT_DEVELOPMENT_STANDARD.md). แทนข้อตกลงวันที่ 8 พฤศจิกายนเฉพาะ Static/Syntax, Schema/Migration และ Implementation Workflow; ผลเดิมเป็นประวัติ ไม่ใช่ผลตรวจปัจจุบัน. Project Skill ฉบับใหม่ยัง Pending Activation เพราะเครื่องมือไม่อนุญาตเขียน path นั้น.

- **Technology Stack:** Vite, HTML/CSS/JavaScript; Node.js/Express/Sequelize; PostgreSQL 16 (`intern_system`); Email/Password และ Google OAuth. Development ใช้ Windows/VS Code/Docker Desktop; Frontend `http://localhost:5173`, Backend `http://localhost:5000`.
- **Testing Responsibility:** ผู้ใช้รับผิดชอบ Manual Acceptance เอง. [Checklist เดิม 59 กรณี](docs/testing/COOP_REQUEST_MANUAL_TEST_CHECKLIST.md) ยัง `PENDING USER RESULTS`; แยก Static/Syntax Results จากผลทดสอบและผลผู้ใช้/ประวัติพร้อมวันที่ ไม่สร้างผลรับรองเอง.
- **Codex Implementation Policy:** Requirement → Design → Implementation → Activation → Manual Acceptance → Final Fix. ทำ Source/Integration ให้ครบในขอบเขต ไม่ Full Audit/Rewrite/refactor นอกงาน. แก้ Models/Schema/API/Permission ที่จำเป็นต่อ Requirement ได้; ใช้ Architecture/Shared Services/Components เดิม.
- **Schema Policy:** ตรวจ Live Schema แบบ Read-only ผ่าน Docker; หากปฏิเสธใช้ Models/Associations/SQL/Existing Evidence ต่อพร้อมข้อจำกัด. ออก Forward SQL ใหม่พร้อม Target/Preflight/Apply/Postflight เมื่อจำเป็น ไม่แก้ Migration ที่ Apply แล้ว. ผู้ใช้ Apply จริงเอง; ทำ Source ส่วนอิสระต่อระหว่างรอ ไม่ Reset/Drop/Truncate/ลบ Volumes/Startup sync/alter หรือเรียก Migration runner จากประวัติ.
- **No Questions Policy:** ทำงานอัตโนมัติโดยไม่ถาม clarification/multiple choice/confirmation งานปกติ. อ่าน Source/ข้อตกลงเดิม เลือกวิธีรักษาพฤติกรรมระบบ; นโยบายที่ไม่ชัดบันทึก Pending Decision แล้วทำส่วนอิสระต่อ ไม่เดานโยบายมหาวิทยาลัยหรือข้าม Permission/Security Approval.
- **Static / Syntax:** Codex ตรวจ Source/Static/Syntax เฉพาะไฟล์แก้ได้โดยไม่ขอซ้ำ. Tests/Browser Automation/build/whole-project lint-typecheck/health ต้องอนุญาตเฉพาะงาน; ไม่รัน Database Mutation Tests บนข้อมูลจริง. บันทึก `Tests: NOT RUN — USER-OWNED TESTING` เมื่อไม่รันทดสอบ.
- **Documentation Update Policy:** หลังพัฒนาอัปเดต [Handoff](HANDOFF_fitm-intern.md) พร้อม Implementation/ไฟล์/Workflow/ข้อจำกัด/Tests/Pending Decisions/Remaining Issues/NEXT TASK. README แก้เฉพาะข้อมูลใช้งาน/สถาปัตยกรรมที่เปลี่ยนจริง; Skill แก้เมื่อข้อตกลงเปลี่ยน. รักษาประวัติและข้อมูลทั้งหมด ไม่ reset/clean/stash/ลบงานเดิม/แก้ Secrets/Commit/Push อัตโนมัติ และไม่บันทึก Credentials/Tokens ในเอกสาร.

**NEXT TASK:** ติดตั้ง Project Skill เมื่อ path เขียนได้ และผู้ใช้ตรวจ Manual Acceptance ของ Shared Permission/Audit/Theme/F05 readiness; แก้เฉพาะผลที่ยืนยัน ไม่เริ่ม Week 3.

## ประวัติ — เตรียม User Manual Acceptance — รายงานวันที่ 7 พฤศจิกายน 2026

**สถานะ superseded วันที่13พฤศจิกายน2026:** Private roster/DPAPI viewer และ backup paths ที่กล่าวถึงในหัวข้อนี้ถูกลบแล้ว. ไม่ใช้คำแนะนำเปิด viewer/เรียก private harness เดิมเป็น prerequisites ปัจจุบัน และห้ามสร้างกลับในงานตรวจนี้. ผลวันที่7–8พฤศจิกายนด้านล่างคงเป็นประวัติ ไม่ใช่ผลตรวจซ้ำ.

เตรียมวันที่ **7 พฤศจิกายน 2026 (Asia/Bangkok)**: Student→Class Advisor→Department Head→Staff Catalog และ Academic Eligibility พร้อมตรวจรับใน Developmentตามรายงานเดิม ไม่ได้รันยืนยันใหม่วันที่8พฤศจิกายน. เปิด [Checklist ภาษาไทย59กรณี](docs/testing/COOP_REQUEST_MANUAL_TEST_CHECKLIST.md) ซึ่งมีขั้นตอน/Expected/ช่องActualและPASS/FAIL/BLOCKED/Screenshot, IT+INE และDesktop/Mobile. **Manual Acceptance: PENDING USER RESULTS; Google INE Login = USER MANUAL TEST PENDING** ตามคำตอบผู้ใช้ ไม่สร้างบัญชี/Passwordใหม่หรือเปลี่ยนtrack/Googleflags. แก้จำนวนจาก58ในข้อความเดิมให้ตรง23+7+7+14+8 โดยไม่เปลี่ยนChecklist.

เริ่มที่ **http://localhost:5173/login.html** ทุกบทบาท ใช้บัญชีเดิมจาก DPAPI credential viewer; คำสั่งเปิดviewer/บัญชีsynthetic/ตัวระบุAdvisor-Headแบบprivateอยู่ในChecklist. ลำดับทดสอบ IT Student9900000000001→Advisorของคนนั้น→Head→Studentรีเฟรช→Staff; ใช้Student9900000000003/5สำหรับReject/Cancel/Catalog. INEใช้Google co_opเดิมโดยเจ้าของLoginเอง; มีmajorINE/activeAdvisor/departmentตรงHead/Googlemapping1actor1พร้อม. INEwebsite9900000000002/4ยังเป็นinternshipไม่เปลี่ยนpolicyให้ผ่าน.

| หน้า | URL |
| --- | --- |
| Student | http://localhost:5173/src/student_coop/student_coop.html |
| Teacher | http://localhost:5173/src/teacher_coop/teacher_coop.html |
| Head | http://localhost:5173/src/department_head/department_head.html |
| Staff | http://localhost:5173/src/department_staff/department_staff.html |

**Staff Mapping ผู้ใช้อนุมัติแล้ว แทนPending/Grants0ด้านล่าง:** `fitm.staff1@example.test` และ `fitm.staff2@example.test` ได้ exact `coop_prerequisite_catalog.manage` ทั้ง **IT+INE** ในDevelopment รวม4activegrants. Deployed APIจริงpermissions/listผ่านทั้งสองบัญชี; CRUDทั้ง2สาขาผ่าน actualroutes/JWT/PGในprivate rollbacktransaction. เพิ่มCLI `backend/src/seeders/grantCoopCatalog.js` Previewdefault/explicitUUID+programs+targetguard/Applyต้องconfirmintern_system; rerunไม่สร้างซ้ำ ไม่autoassignจากdepartment/email.

แก้Bugที่กระทบManualTesting: Student Refresherrorรักษาข้อมูลล่าสุด/Retryและไม่ยื่นใหม่จากstateที่ยังไม่ยืนยัน; แสดงAdvisorผู้พิจารณา/วันที่และReviewHistoryจริง; Teacherhistoryแสดงชื่อผู้พิจารณา; Create/Cancelเตรียมresponseก่อนcommitเพื่อให้readfailurerollback; ล้างjobcontextเมื่อเปลี่ยนบริษัท/กันsearchresponseเก่า; reusefocushelperกับStudentdialogs. TeacherMobileแก้hiddenmenulabelทำให้pageoverflowด้วยCSSpositionเพียงจุดเดียว ไม่เปลี่ยนbranding/เมนู/spacing.

Developmentยัง **PG16.15/56tables/IT5+INE5/Programs2/Grants4**; Requests/Snapshots/Reviews/AcademicState/History0หลังrollbacktests. Schema/ข้อมูลบัญชี/Profile/Catalog/Academicคงเดิม; ต่างเฉพาะGrantที่อนุมัติและGooglechallenge lifecycleจากLoginUIจริง. Backupก่อนGrantใหม่224,474bytes/390TOC/SHA256`641174e810dc2d3f72c805aff2aeb9d0fb6b001e2bfa483d80496d65789b7f95`เก็บprivate `.local-db-backups/manual-prep/20261107/`; ไม่reset/ลบvolumes/แก้.env/dependencies. Backendrebuilt/recreatedเฉพาะบริการที่จำเป็นจากartifact `fitm-manual-prep:20261107`; Frontendใช้bindmount/Viteเดิม.

**Automated/Developer verification ใหม่:** Backend32/32, restoredPostgreSQL14/14, Frontend16/16, DevelopmentrollbackAPI16กลุ่มรวมINEworkflowและทั้ง2Staffจริง CRUD, UnifiedLogin7บัญชีเดิม, Chromeจริง5Dashboard/1280-390-320px, Chrome+mockHTTP19checks/1280-768-390-320px. Buildsผ่าน/Frontend168modules; Models56+associations/syntax/health`/`+`/health/db`200/protectedanonymous401ผ่าน. Manual59cases/GoogleINEProvider/fullpersistedreal-accountworkflowยังรอผู้ใช้ตรวจรับ ไม่ยกผลfixturesเป็นProviderE2E.

**ข้อควรระวัง:** A08liveAdvisor/HeadtransferยังPendingPolicyDecision; approvedไม่ใช่Academiccertification, studyingupdateได้เฉพาะช่วงเดิมก่อนเอกสาร, retakes/แก้เกรดซ้ำรอนโยบาย. approvedยังเป็นactiverequest; ใช้บัญชีทดสอบอีกคนแทนresetเพื่อยื่นซ้ำ. มีChecklistปิดเฉพาะวิชาtestหลังจบ. Actualmobiledevice/LAN/fullregression/productionreadinessไม่ได้ตรวจ; chunk>500kBwarningเดิมยังมี. [Current Handoff](HANDOFF_fitm-intern.md)แยกหลักฐาน/ข้อจำกัดครบ.

**NEXT TASK: USER MANUAL ACCEPTANCE วันที่8พฤศจิกายน2026.** Gitก่อน16M/18U→หลัง17M/21U; แก้9paths+เพิ่ม3paths ไม่มีลบ/Commit/Push และรักษางานเดิมนอกscope.

## ประวัติ — A01 + Prerequisite Catalog Development — 7 พฤศจิกายน 2026

**A01 ทำแล้ว และ Catalog ติดตั้งจริงใน Development intern_system/PG16.15 แล้วตามคำขอรอบนี้.** สถานะนี้แทน Catalog NO-GO/ยังไม่ Deploy ในประวัติด้านล่างเฉพาะงาน Development นี้. Staff จริงยังรอ confirmed account→program grants; รายละเอียดหลักฐานและขอบเขตใน [Current Handoff](HANDOFF_fitm-intern.md).

- Backend ตรวจ Student ที่ล็อกแล้ว + saved `advisor_teacher_id` + Teacher active/live account access/department ก่อนสร้างคำร้อง. Error HTTP400: `CLASS_ADVISOR_REQUIRED`, `CLASS_ADVISOR_NOT_FOUND`, `CLASS_ADVISOR_NOT_ELIGIBLE`; ไม่มี Request/Review ใหม่เมื่อไม่ผ่าน. ไม่ใช้อาจารย์โครงการแทน ไม่รับ Advisor จาก Browser. Student lock ป้องกัน concurrent duplicate; valid submit→advisor_review→Teacher→department_head_review ตาม workflow เดิม.
- GET `/api/coop-requests/class-advisor` (own co_op Student/no-store) คืน `data={ready,advisor,code,message}`; หน้าคำร้องแสดงชื่อ readonly/สถานะ/Retry/ปุ่มไป Profile. Unsaved Advisor ต้อง Save ก่อน; ไป Profile/เปิดฟอร์มใหม่/submit error รักษา draft ในหน้าเดิม. POST ยืนยันใหม่เสมอ. เปลี่ยน Advisor กลาง workflow ยังย้าย live scope ตามเดิม (A08 รอนโยบาย); ไม่สร้าง program→department mapping เอง.
- Development **53→56 tables**, เพิ่ม `coop_prerequisite_catalog_programs`, `coop_prerequisite_catalog_courses`, `coop_prerequisite_catalog_grants`; Programs2, **IT5/INE5 active courses**, Grants0. Installer explicit model-driven/transactional รันซ้ำ seeded0 และ logical schema/data/revisions/timestampsไม่เปลี่ยน ไม่ใช้ startup sync/reset/migration ledger.
- ก่อน DDL สร้าง consistent Backup ใหม่ **215,903bytes/375TOC entries**, SHA256 `493ddcdf7a8c749160b0530e435d28a173f2366212456d1e75a8e7ebd206d1ee`; Restore verified บน disposable PG16.15 แล้ว. Private archive/receiptsอยู่ `.local-db-backups/a01-catalog/20261107/` (Git ignored) เก็บต่อ. Original53tables/119rows fingerprintsตรง; หลังมี131rowsรวม2programs+10courses; Academic tables/functions/triggers/historyคงเดิม/orphan0.
- Staff Catalog UI/API เดิมพร้อมกับ schema ใหม่: exact `coop_prerequisite_catalog.manage` + active IT/INE account grant, รองรับ IT/INE/both, เพิ่ม/แก้/ลำดับ/เปิดปิด/duplicate409/revision409. **active Staff จริง2บัญชียังไม่มี confirmed mapping จึงไม่ได้ provision grantจริง**. Fixture scopesผ่าน isolated tests และ Development rollback transaction; ไม่เดาสิทธิ์จาก department/email.
- Student ใช้ saved major + active DB Catalog/จำนวนจริง/revision. Catalog changes มีผลกับคำร้องใหม่; Original Snapshot/Academic historyไม่เปลี่ยน. Studying gradeNULL ยื่นได้, passed+F reject, failed+F valid; Dropdown A/B+/B/C+/C/D+/D/F. Approval ยังแยก Academic certification และคง update window เดิม.
- Rebuild/recreateเฉพาะ Backend พร้อม anonymous node_modules จาก final artifact `fitm-a01-catalog:20261107`; คง PostgreSQL/Frontend/NLP/named storage volumes. Runtime ใช้ existing Wave A dependencies ชุดที่ทดสอบ ไม่แก้ package/lock/.env หรือทำ dependency audit/remediationเพิ่ม.

**Focused verification ใหม่:** Backend32/32; restored-PostgreSQL A01+Catalog+Academic12/12; Catalog PostgreSQL20/20; Frontend4/4; Development private HTTP/JWT/PG14กลุ่ม (outer transaction+ROLLBACK ไม่มี Fixture/Grantค้าง); Chrome15checksกับ actual UI/API adapters + synthetic identity/mock HTTP ที่1280/768/390/320px. Backend Docker build/Frontend production build168modulesผ่าน; health `/`+`/health/db`200, anonymous protected Advisor/Catalog401. ไม่ใช่ manual real-account Browser/Provider E2E; real historical Requests/Snapshots/Reviews/Academic historyยัง0. Full regression/production readinessไม่ได้ทำ; chunk>500kB warningเดิมยังมี.

**NEXT TASK:** ยืนยัน Staff UUID/program grants แล้ว provisionตามมอบหมายและทำ real-account UI acceptance. A08 transfer policy/Academic criteria/retakes/grade correctionยังรอตัดสิน ไม่เปลี่ยนเอง. Gitก่อน16M/16U→หลัง16M/18U; แก้10paths+เพิ่ม2paths ไม่มีลบ/Commit/Push และรักษางานค้างเดิม.

## ประวัติ — Coop Request Academic Eligibility — 7 พฤศจิกายน 2026

**Academic feature ทำแล้วและติดตั้ง Academic schema เฉพาะส่วนที่อนุมัติใน Development intern_system แล้ว.** ทำต่อจาก Working Tree เดิม ไม่สร้างซ้ำ. Catalog Migration/Staff Grants/Security Runtime Deployment ยังแยกงาน และ Catalog Deployment NO-GO เดิมไม่เปลี่ยน. รายละเอียดไฟล์/หลักฐาน/ข้อจำกัดอยู่ [Current Handoff](HANDOFF_fitm-intern.md).

Student เลือก passed/studying/failed/unselected พร้อม Dropdown A/B+/B/C+/C/D+/D/F; studying/unselected ไม่มีเกรด, passed+F ปฏิเสธ, failed ต้องF. ยื่นได้แม้กำลังศึกษา. อัปเดตเฉพาะวิชา studying เดิมที่ยังไม่เคยรายงานผล ระหว่าง **advisor_review / department_head_review / approved ก่อนออกเอกสาร** และต้องไม่มี document_issued_at/started_at. Legacy submitted/staff_review และ rejected/cancelled/document_issued/in_progress ปิด; ข้อตกลงล่าสุดแทนช่วงเดิมที่กว้างกว่า.

Original Submission Snapshot แยกและ immutable; latest results มาจาก append-only history ที่เก็บ old/new status+grade, actor/time, revision. expected_revision/expected_request_status/operation_id ป้องกัน stale/concurrent writes และ retryซ้ำ. Teacher/Class Advisor และ Head เห็น original/latest/history และสถานะคุณสมบัติแยกจาก approval โดยใช้ advisor_teacher_id/scopeเดิม. Staff อ่านได้ ไม่ได้สิทธิ์รับรองเพิ่ม. Shared Confirm/Toast/draft/session protection คงอยู่.

**Approval ไม่เท่ากับ Academic Certification:** รอผลใช้ pending_grades; เกรดครบใช้ pending_verification รวม failed+F หรือ D/D+. ยังไม่มี auto verified_eligible/verified_ineligible หรือ verifier endpoint/permission เพราะเกณฑ์ขั้นต่ำและผู้มีอำนาจยัง Pending Decision. การแก้เกรดซ้ำ/เรียนซ้ำ/unselected→ผลภายหลังรอนโยบาย.

| Database/API | สถานะ |
| --- | --- |
| Academic installer | backend/src/db/coopAcademicDevelopment.js; explicit target/env guards, transaction/drift/rollback; ไม่รันอัตโนมัติ ไม่ใช้ sync/reset |
| Development | intern_postgres/intern_system/PG16.15; เพิ่ม coop_request_academic_states/history รวม2PK/4FK/2uniqueindexes/2CHECK/4triggers/3functions; snapshot CHECKรับfailed+Fโดยไม่แก้legacy |
| Preservation | 51→53tables; original51tables/119rows counts+keyed fingerprintsตรง; orphan0; states/history0หลังrollback fixtures; Catalog3tablesยังไม่มี/Grant0เพิ่ม |
| GET /api/coop-requests/:id/academic-courses | owning co_op Student; original/latest/history; no-store |
| PATCH /api/coop-requests/:id/academic-courses/:courseCode | status/grade/expected_revision/expected_request_status/operation_id → data={academic,replayed}; no-store |
| Existing Student/Teacher/Head/Staff request APIs | เพิ่ม academic; prerequisite_courses ยังคง Original Snapshot; approval/scopeเดิม |

ก่อน Development DDL สร้าง consistent read-only Backup ใหม่ exit0/SHA/TOC356entries/204,319bytes; SHA256 e711633d062f32a674a4b4943fec91371fc9162ceb0c7906a2f8690411ab168f. เก็บ private ACL/Git-ignored .local-db-backups/academic-development/20261107_110807_b75b3c/ พร้อม receipt/key/TOC ไม่ลบอัตโนมัติ. Fresh archiveนี้ไม่ได้Restoreซ้ำ; isolated testsใช้Backupเดิมที่เคยRestoreverifyและรักษาไว้. Firstinstallเพิ่ม2tables; rerun0 และปรับเฉพาะ exact-known Academic guardให้ตรง3สถานะล่าสุด โดย unknown driftยังreject.

**Focused results:** Backend23/23, Frontend4/4, restored isolated PostgreSQL15/15, Development actual HTTP/JWT/DB rollback-fixture9กลุ่ม และ Browser components/Teacher/Head14checksที่1280/768/390/320ผ่าน. Live Backend root/health200และAcademic no-token401. Syntax/model+associations/UTF8/diff-check/Backend Docker/Frontend production buildผ่าน; chunk-size warningยังมี. ไม่ทำ Full Regression. Unit commands: node --test --test-isolation=none backend/test/coopAcademic.test.js backend/test/phase1.test.js และ node --test --test-isolation=none frontend/test/coopAcademic.test.js. PG suiteต้องexplicit opt-in+fresh restored disposable fitm_academic_test_* เท่านั้น ห้ามชี้intern_system.

**ข้อจำกัด:** Development positive-write APIใช้ private process+transaction/savepointsก่อนROLLBACK ไม่ใช่ real-account full-dashboard E2E; ไม่เหลือfixture. Browserใช้synthetic APIไม่เชื่อมฐานจริง. Requests/Snapshots/Reviewsเดิม0แถว จึงพิสูจน์Legacyเฉพาะsyntheticfixtures. เกณฑ์/ผู้รับรอง/retakeยังPending; A01 missingClassAdvisorนอกscope. ไม่ manualRestart/Deploy; existingnodemonอาจreloadจากsourcebindmount. Gitก่อนContinue16M/16U/0D→หลัง16M/16U/0D (ต้นงานรวม5M/4U/0D); รักษางานค้างเดิม ไม่มีCommit/Push.

**NEXT TASK:** ยืนยัน academic criteria/verifier authority/grade-correction policy และตรวจรับ UI ด้วยบัญชีจริง ก่อนพัฒนาการรับรอง/Document gateตามอนุมัติ. Catalog Migration, Staff Grants และ Security Runtime Deployment แยกรอบ ไม่เริ่มเอง.

## ประวัติ — Isolated Catalog Installer Rehearsal + Security Disposition — 7 พฤศจิกายน 2026

**Installer บน restored isolated PostgreSQL PASS; Development ยัง NO-GO.** ใช้ Backup ที่ผ่าน D01 เดิม Restore ใหม่และเทียบ SHA/TOC/51-table counts+HMAC ก่อนติดตั้งครบ3clones. PostgreSQL3ตัวเป็น Network=none/noports/Mounts=[]/tmpfs; Node runners3ตัวแชร์เฉพาะ namespace ของ PG ทดสอบของตนเอง พร้อม exact-ID/DB/test-environment guards ไม่เปลี่ยน Development env หรือข้าม guard.

ติดตั้ง Catalog3ตาราง/22columns/3PK/4FK/2uniqueindexes/3CHECK, seed IT5+INE5/Programs2/Grants0. Rerun seed0/schema+data unchanged; original51tables/119rows fingerprintsตรงเดิม ยกเว้นเปลี่ยน snapshot CHECK ตาม Source. ผ่าน7target-guard rejection/8drift cases/9constraint rejections และ rollbackหลังเขียน10seeds โดยไม่มี Catalog partial leftovers; intentional partial input ถูก reject. Requests/Snapshots/Reviewsยัง0/0/0 จึงมี **legacy coverage limitation**; ไม่ได้รัน full RBAC/CRUD20/20ใหม่.

Fresh auditยัง **0Critical/0High/4Moderate; production2Moderate**. Runtimeยังdependenciesเก่า: **FIX REQUIRED** ให้ approved WaveA rollout. Minimatch/NodemonและUUID/Sequelizeเสนอ **DEFER WITH MITIGATION / NEEDS APPROVAL** ไม่รับความเสี่ยงแทนเจ้าของ; WaveBเสนอ scoped child updates11.0.1/11.1.1พร้อมcompatibilitytestsแยก ยังไม่อัปเดตใด. รายละเอียด/หลักฐาน/ข้อจำกัด/approvalอยู่หัวข้อ21ใน [Deployment Readiness Audit](docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md) และ [Current Handoff](HANDOFF_fitm-intern.md).

Cleanupครบเฉพาะ6containersใหม่; Development/Backend/Backup/receiptเดิมคงเดิม ไม่Restart/Deploy/ให้Grant/Commit/Push. แก้เฉพาะ3เอกสาร; Gitก่อน/หลัง **5modified/4untracked/0deleted**. D01 RESOLVED, D02 NEEDS APPROVAL, D03–D06 OPEN (D06 rehearsal subcriteriaผ่าน แต่operational/recovery signoffยังค้าง). **NEXT TASK:** ตัดสินใจ/อนุมัติSecurity remediationหรือrisk acceptanceและruntime rolloutแยก ก่อนทบทวนDevelopment DDL; **NO-GOคงเดิม**.

## ประวัติ — Backup/Restore Rehearsal — 7 พฤศจิกายน 2026

**Backup และ isolated Restore ผ่าน; D01 RESOLVED สำหรับ snapshot นี้ / Deployment ยัง NO-GO.** ยืนยัน `intern_postgres / intern_system / PostgreSQL 16.15` และ Development environment แล้ว สร้าง custom Backup จาก read-only exported snapshot เดียวกับ schema/count/fingerprints เวลา 15:48:44 น. Bangkok โดยไม่แก้ข้อมูลต้นทาง. Dump/copy/TOC exit 0: 204,319 bytes, 356 entries และ SHA-256 ตรงกันทุกจุด.

Restore ด้วย single transaction ลง PostgreSQL container ใหม่ **Network=none / ไม่มี ports / Mounts=[] / tmpfs** เท่านั้น. ตรวจตรงกัน 51 ตาราง/119 แถว, 601 columns, 51 PK/86 FK/132 indexes/123 CHECK; HMAC ตรงทุกตารางและ orphan=0. ความต่าง physical column positions/CHECK cast text ตรวจแยกและยืนยัน logical definitions แล้ว ไม่แก้ Schema เพื่อให้ผ่าน. Legacy Requests/Snapshots/Reviews ยัง 0/0/0 จึงมี coverage limitation; Catalog 3 ตารางยังไม่ติดตั้ง และ CHECK NOT VALID เดิม 2 รายการคงเดิม.

Cleanup เฉพาะ test ID ที่สร้างและยืนยันแล้วสำเร็จ; Source/Backend ไม่ restart และ Development volume คงเดิม. เก็บ Backup/receipt/TOC ไว้ใน private Git-ignored `.local-db-backups/coop-catalog/20261107_084502_56f73258/` โดยตรวจ ACL แล้ว; ไม่ลบ Backup อัตโนมัติ รอเจ้าของกำหนด retention/expiry. ยังไม่รับรอง encryption/offsite copy หรือ global roles/owner/ACL recovery.

รายละเอียด SHA/identity/comparison/ข้อจำกัดอยู่หัวข้อ 20 ใน [Deployment Readiness Audit](docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md) และ [Current Handoff](HANDOFF_fitm-intern.md). รอบนี้แก้เฉพาะ 3 เอกสาร; Git ก่อน/หลัง **5 modified / 4 untracked / 0 deleted**, งานค้างเดิมคงอยู่. ไม่ติดตั้ง Catalog/ให้ Grant/Deploy Security/Commit/Push. D03–D06 ยัง OPEN, D02 NEEDS APPROVAL; **NEXT TASK:** อนุมัติขอบเขต isolated Installer rehearsal และ Security disposition ก่อนทบทวน Development installation ไม่ถือว่า Backup ผ่านแล้วเป็น GO.

## ประวัติ — Security Remediation Wave A — 7 พฤศจิกายน 2026

**Wave A เสร็จในWorkspace/Artifact — DeploymentยังNO-GO.** อัปเดตครบ9targetsตามแผน: proxy-addr2.0.8, body-parser2.4.0, qs6.16.1, express-rate-limit8.7.3, ip-address10.7.4, multer2.5.0, nodemailer10.1.4, moment2.31.0, brace-expansion5.0.12. คงExpress5.2.1/Sequelize6.37.8และMinimatch/UUID/Nodemonเดิม ไม่มีoverride/majorupgradeอื่น; package.jsonคงเดิม. เพิ่มGit-ignoreexceptionเฉพาะBackendlockเดิมให้ตรวจรับและส่งต่อsecurityversionsได้.

LocalinstalledtreeและbuiltDockerartifactตรวจnpmci/npmls/auditจริง: **13entries(1Critical/5High/7Moderate) → 4Moderate / Critical0 / High0**; production-onlyเหลือ2Moderate. ResidualMinimatch/NodemonและUUID/Sequelizeเป็นWaveBที่ยังDEFERRED ไม่downgrade/overrideอัตโนมัติ. **D03ยังOPEN** ไม่อ้างSecurityPASSทั้งหมด. ExistingrunningBackendยังใช้dependencyvolumeเดิม ไม่ได้Deploy จึงยังไม่ถือว่าruntimeจริงได้รับpatch.

FocusedtestsบนDocker **34/34PASS fail0/skip0**, Localnewtests9/9: HTTP/JWT/RBACกับsyntheticactors/SQLguard, trustproxyfalse/spoofedXFFยังติด429, proxy/mappedIPkey, gzip/JSONerrors/limits, Multerboundary+abortedfilter, Moment/UUID, actualappsmoke และNodemailerstreamtransport. แก้phase1VMfixtureimports2จุดที่พิสูจน์ว่าfailก่อนWaveAด้วย โดยคงassertions/BusinessLogic. BackendDockerbuild/Syntaxผ่าน. FrontendbuildN/Aไม่มีFrontendinputsเปลี่ยน; PGwriteintegration/realaccounts/provider/SMTP/Browser/fullregressionNOTTESTEDรอบนี้.

รายละเอียดก่อน–หลัง/lockSHA/failedtestsที่แก้และข้อจำกัดอยู่หัวข้อ19ใน [Deployment Readiness Audit](docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md) และ [Current Handoff](HANDOFF_fitm-intern.md). รอบนี้7pathsรวมlock/ignore/tests/3docs, Git **3modified/2untracked → 5modified/4untracked**, ไม่มีลบSource/Commit/Push/Schema/Records/StaffGrant/BackupRestore/Deploy; รักษางานค้างเดิม. **NEXT TASK: Backup/Restore Rehearsal หลังได้รับอนุมัติแยก**; NO-GOไม่เปลี่ยนเพียงเพราะWaveAผ่าน.

## ประวัติ — Catalog NO-GO Preconditions: Security & Backup Planning — 7 พฤศจิกายน 2026

**NO-GO คงเดิม — แผนเสร็จ แต่ยังไม่แก้ Dependencies/Backup/Restore/Deploy.** Reconcile6Findings: **RESOLVED0 / OPEN4 / NEEDS APPROVAL2 / BLOCKED0**. D01BackupRestore/D02Staffmappingรออนุมัติ; D03Security/D04majorNULL/D05Coverage/D06InstallerRecoveryยังOPEN. Read-onlyยืนยันintern_system/PG16.15/targetเดิม, Catalog3ตารางยังไม่มี, Requests/Snapshots/Reviews0/0/0, Staffactive2 และmajorNULL1/Students7. ไม่มีGrantstorage/ไม่มีprovision ไม่อ้างว่าCOUNTgranttableแล้วได้0. RuntimeSourceไม่เรียกInstallerอัตโนมัติ.

Securitytriageใหม่ยัง **13entries: Critical1/High5/Moderate7**. เสนอWaveAแบบtargetedlockrefresh9targetsภายในmajor/rangesเดิม คงExpress5/Sequelize6: proxy-addr2.0.8, body-parser2.4.0, qs6.16.1, rate-limit8.7.3+ip-address>=10.7.4ใน10.x, multer2.5.0, nodemailer10.1.4, moment2.31.0, brace-expansion5.0.12. ตรวจregistry/engines/CJSexports/semverแล้วแต่runtimeรุ่นใหม่ยังNOT TESTED. Minimatch11/UUID11เป็นWaveBที่ต้องอนุมัติแยก ไม่forcedowngrade/overrideอัตโนมัติ. Currenttrustproxyfalseเป็นmitigationของproxy-addr ไม่ใช่resolvedsecurity. ข้อสรุปความเสี่ยงเป็นconditionalstaticassessment ไม่ใช่PoC/Productionaudit.

BackupRestoreRunbookใช้sharedsnapshotสำหรับdump+comparison, privatearchive/SHA/TOC, freshisolatedPG16Networknone/noports/noDevelopmentVolume, restoreatomic, logicalschema/constraints/count/privatefingerprintsและcleanupเฉพาะrecordednewcontainerID. **ไม่ได้สร้างBackup/Restoreหรือexportedsnapshotจริง**; ตารางlegacyว่างต้องคงCoverageLimitation. AcceptanceCriteria/compatibilityrisks/approvalboundariesอยู่หัวข้อ15–18ใน [Deployment Readiness Audit](docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md) และ [Current Handoff](HANDOFF_fitm-intern.md).

แก้เฉพาะ3เอกสารเดิม Gitก่อน/หลัง **3modified/2untracked/0deleted** เท่าเดิม; source/test/manifest/lockfileและงานค้างอื่นคงเดิม ไม่มีCommit/Push/DatabaseWrite/Grant/Migration. **NEXT TASK:** อนุมัติSecurityWaveAและ/หรือBackupRestoreRehearsalตามขอบเขต แล้วตรวจผลจริงก่อนทบทวนNO-GO; Developmentinstallation/Staffactivationยังต้องอนุมัติแยก.

## ประวัติ — Catalog Development Deployment Readiness — 7 พฤศจิกายน 2026

**Read-only Audit complete — NO-GO ณขณะนี้ / Migration NOT APPLIED / Staff Grants NOT ASSIGNED.** ตรวจจริง `intern_postgres / intern_system / PostgreSQL16.15 / public`, runningEnvironmentdevelopment, ทุกSQLtransactionบังคับread_only=onและROLLBACK. Catalog3ตารางยังไม่มี; legacyCHECKยังอยู่. เปรียบเทียบSourceกับ3ตารางคำร้อง39columns/8FKs/6indexesไม่พบmismatch. LiveRequests/Snapshots/Reviewsอย่างละ0 จึงยังไม่ใช่reallegacyacceptance. Students7 (IT3/INE3/majorNULL1), Staffactive2; ไม่อ่านตัวตน/credentialsและไม่เดาscope.

ตรวจSHA-256ยืนยันInstaller/Test/Backendlockfileตรงartifactที่เคยผ่านisolated20/20; **ไม่ได้รันwriteintegrationใหม่**. Installerมีtransaction/guards/rollbackแต่replaceSnapshotCHECKและมีDDLlocks; ไม่ใช่fullschema/defaults/FKvalidationcertificationหรือpostcommitundo. Backuptools16.15/privatepath+ACLพร้อม แต่freshbackup/restore/rehearsalยังNOT TESTEDและไม่สร้างในรอบนี้.

Read-onlynpm auditยืนยัน **13packageentries: Critical1/High5/Moderate7; direct5/transitive8; prod10/dev3**. Criticalคือproxy-addrซึ่งimpactขึ้นกับtrustproxyconfiguration; ยังไม่พิสูจน์exploitจริง. ไม่fix/upgrade/reinstall/เปลี่ยนlockfile; คำแนะนำdowngradeSequelize/Nodemonต้องreviewแยก. พบ6readinessfindings; ก่อนติดตั้งต้องมีexplicitapproval, freshbackup+verifiedisolatedrestore/rehearsalและsecuritydisposition. StaffUUID/programscopeยัง **PENDING USER APPROVAL** ก่อนactivation. Browser/realaccounts/fullregressionยังNOT TESTED.

รอบนี้เพิ่มเฉพาะ [Deployment Readiness Report](docs/audits/COOP_CATALOG_DEV_DEPLOYMENT_READINESS_2026-11-07.md) และแก้README/[Current Handoff](HANDOFF_fitm-intern.md); รักษาInstaller/Testและงานค้างเดิม. Git **3modified/1untracked → 3modified/2untracked**, ไม่มีลบ/Commit/Push/DatabaseWrite/Grant/Backup/Restore/Deploy. NEXT TASK: **Deployment Approval / Development Migration** ตามpreconditionsในรายงาน ไม่ติดตั้งจริงเองแม้ผลAuditจะเปลี่ยนเป็นGOภายหลัง.

## ประวัติ — Catalog IT/INE Isolated PostgreSQL & Staff RBAC — 7 พฤศจิกายน 2026

**Focused Integration PASS — ยังไม่ติดตั้ง Development.** ทดสอบจริงด้วย PostgreSQL16.15 และ protected HTTP/JWT จาก built Docker image: **20/20 PASS (19 subtests+parent), fail0/skip0**. ครอบคลุมติดตั้ง3ตาราง/seed10วิชา/rerunไม่ซ้ำ, PK/FK/Unique/CHECK, schema drift/NOT VALID/transaction rollback, live Staff Permission `coop_prerequisite_catalog.manage` + IT/INE scope/revocation, Student/Teacher403, CRUD/duplicate/cross-program/concurrent409 และ validation. เกรด A/B+/B/C+/C/D+/D บันทึกได้; F+passed และข้อมูลใหม่ผิดรูปแบบถูกปฏิเสธ. Snapshotคำร้องเดิมรวมlegacy F/free-textไม่เปลี่ยนเมื่อแก้CatalogหรือรันInstallerซ้ำ.

**Isolation evidence:** container `fitm_catalog_test_pg_20261107`, **Network=none / Ports={} / Mounts=[] / PostgreSQL dataในtmpfs**; final DB=`fitm_catalog_test_20261107_image`, `NODE_ENV=test`, loopback`127.0.0.1:5432`ภายในnamespaceทดสอบ ไม่ใช่host Development. Suiteตรวจtarget/allowlist/emptyDBก่อนเขียนและไม่อ่าน`.env`; Fixtures/JWT secretสร้างเฉพาะprocessทดสอบ. ไม่ใช้`intern_system`, ไม่ให้Grantบัญชีจริง, ไม่reset/sync/alter/force และลบเฉพาะcontainerทดสอบหลังเสร็จ.

**แก้รอบนี้:** Installerเพิ่ม explicit test-mode guard, ตรวจPKที่หาย/ผิดและunique indexที่partial/invalid; เพิ่ม `backend/test/coopPrerequisiteCatalogPostgres.test.js` ไฟล์เดียว พร้อมอัปเดตREADME/Handoff. Syntax13ไฟล์, Models/Associations/Routes loading, Backend Docker image build, Frontend production bundleในDocker166modules และdiff/strictUTF-8 **PASS**; health`/`และ`/health/db`HTTP200. Gitก่อนสะอาดที่`aaebbb6` → **3modified/1untracked/0deleted**; ไม่Commit/Pushและไม่แก้A01/Profile/Mentor/Auth/UIอื่น.

**Migration readiness:** ผ่านisolated acceptanceของexplicit model-driven installerแล้ว แต่ **Development installation NOT APPLIED / ต้องอนุมัติแยกก่อน** พร้อมยืนยันtarget, backup/restore, legacy-data preflight และStaff UUID/program grantsที่อนุมัติ. ไม่มีmigration ledger/Umzugใหม่หรือstartup sync. Browser/save+reload/Head display/real accounts/full regression **NOT TESTED** รอบนี้. Buildมีchunk-size warning และnpmรายงาน13dependency vulnerabilitiesที่ยังไม่ได้วิเคราะห์/แก้นอกขอบเขต. NEXT TASKคือการตรวจรับผลและกำหนดงานpreflight/Browserถัดไป ไม่เริ่มติดตั้งจริงเอง.

หลักฐานแยกตามหัวข้อ, Known Issues/Remaining Risks และคำสั่งDockerสำหรับรันซ้ำบนฐานว่างใหม่อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). ผลด้านบนแทนสถานะDEFERREDของการทดสอบCatalog/RBACในประวัติด้านล่างเฉพาะขอบเขตนี้.

## ประวัติ — รายวิชาก่อนออกสหกิจ / ความเห็นหัวหน้าภาควิชา — 7 พฤศจิกายน 2026

ปรับหัวข้อในฟอร์มและรายละเอียด Student Request เป็น “รายวิชาที่ต้องผ่านเกณฑ์ก่อนออกฝึกปฏิบัติงานสหกิจศึกษา”. ผลการเรียนใช้ Select ตามลำดับ A, B+, B, C+, C, D+, D, F พร้อม Backend/Model Validation สำหรับข้อมูลใหม่; ตามนโยบายที่ผู้ใช้ยืนยัน **F + ผ่านแล้วไม่อนุญาต**, กำลังศึกษาไม่ต้องกรอกเกรด. Snapshot เก่าและเกรดเดิมนอกตัวเลือกยังแสดงได้ ไม่แก้ข้อมูลย้อนหลัง.

เพิ่ม Catalog จากฐานข้อมูลและหน้าจัดการในส่วนคำร้องของ Staff: เพิ่ม/แก้ไข/กำหนดสาขา/เปิด–ปิดวิชา ใช้เฉพาะเจ้าหน้าที่ active ที่มี `coop_prerequisite_catalog.manage` และ Grant แยก IT/INE จาก Backend; **ไม่อิงข้อความ department และไม่ให้สิทธิ์อัตโนมัติ**. จำนวนวิชาของคำร้องใหม่ตาม active Catalog พร้อม Revision; คำร้องเดิมคง Snapshot. Detail แสดงความเห็น Head จาก `coop_request_reviews` และ Teacher Association จริง แยก “รอพิจารณา” ออกจาก “ยังไม่ถึงขั้นตอน” โดยไม่แก้ Workflow อนุมัติ/A01.

**Source implemented / Pending schema installation:** เตรียม `backend/src/db/coopPrerequisiteCatalog.js` เพิ่ม3ตาราง Catalog/Program/Grant และเปลี่ยนเฉพาะ fixed-code CHECK ของ Snapshot เป็น program/code-format CHECK. ยังไม่รัน Migration หรือให้ Grant บัญชีใด. ก่อนติดตั้งใช้ Catalog เดิมผ่าน Backend compatibility fallback; Staff Catalog แจ้งยังไม่พร้อม. คำสั่งติดตั้งแบบ explicit target และขอบเขต API อยู่ใน [Handoff](HANDOFF_fitm-intern.md); ไม่ใช้ db:init/reset/sync เพื่อทดลองงานนี้.

**ตรวจต่อหลังโควตาหมด (7 พฤศจิกายน 2026, Asia/Bangkok):** หัวข้อ/Grade Dropdown+Backend Validation/ความเห็น Head **Implemented ใน Source**. Catalog IT/INE และ RBAC มี Source ครบ แต่สถานะใช้งานจริง **Partial** เพราะ Read-only metadata ยังไม่พบ3ตารางและยังไม่มอบ Grant ใด. **Not Implemented:** ไม่พบฟีเจอร์ในขอบเขตที่ยังไม่มีโค้ด; การติดตั้งและ provision สิทธิ์ยัง **NOT APPLIED** และไม่ถือว่าใช้งานจริงผ่านแล้ว. อ่านหลักฐานแยกส่วนใน [Current Handoff](HANDOFF_fitm-intern.md).

รอบตรวจต่อแก้ `staffPrerequisiteCatalog.js` ให้เพิ่มวิชาในสาขาที่กำลังดู เพื่อใช้ Revision ของสาขาถูกต้อง (การแก้ไขยังย้ายสาขาได้ตามสิทธิ์). ปรับ installer ให้เทียบ expression ของ CHECK ที่มีอยู่และ validate CHECK ก่อนยอมรับ แทนการตรวจชื่อเพียงอย่างเดียว; ไม่ติดตั้ง Schema หรือแก้ข้อมูลจริง. ไม่มีงานรอบก่อนถูกคืน/ลบทิ้ง.

**ผลตรวจ:** Syntax16ไฟล์ JS, การโหลด Models/Associations/Routes โดยไม่เรียก SQL และ Docker Frontend Build **166 modules / 5.68s / exit0 PASS** (มี bundle-size/plugin-timing warnings). Health `/` และ `/health/db` HTTP200; ไม่ใช่หลักฐาน protected API ทำงานครบ. API/Schema ตรวจแบบ Source review และอ่าน metadata แบบ Read-only เท่านั้น. Git **35 modified/24 untracked/0 deleted** ก่อน/หลังเท่าเดิม; รอบตรวจต่อเปลี่ยนเฉพาะ2Source+2เอกสาร อีก812จากBaseline816ไฟล์ byte-identical; UTF-8/diff-check PASS. **Regression/Unit/Integration/Browser/Real Database Write E2E: NOT TESTED / DEFERRED ตามคำสั่งผู้ใช้**; ผล PASS ในประวัติด้านล่างไม่ใช่ผลทดสอบโค้ดใหม่นี้. NEXT TASK: เมื่อผู้ใช้สั่งทดสอบเพิ่มเติมจึงตรวจ Migration/RBAC/Revision/เกรด/Legacy Snapshot บนฐานแยก ก่อนยืนยัน target/backup ติดตั้งและมอบสิทธิ์ให้บัญชีที่ระบุ. ไม่รัน Regression อัตโนมัติเมื่อโควตารีเซ็ต.

## Student Coop Request — Read-only Audit — 6 พฤศจิกายน 2026

ตรวจระบบคำร้องจาก Working Tree, API/Workflow/สิทธิ์, Models และ Development PostgreSQL catalog แบบ Read-only แล้ว ผล **PARTIAL / NEEDS VERIFICATION** ยังไม่รับรอง Production. พบว่า POST ยังสร้าง `advisor_review` ได้เมื่อไม่มี Class Advisor; อาจารย์โครงการ (`coop_advisor_teacher_id`) ไม่ได้สิทธิ์พิจารณาแทน Class Advisor (`advisor_teacher_id`). พบเพิ่มเติมเรื่อง legacy stage, Error/Empty state, approval placeholder, keyboard focus, job/company binding และ policy risks ที่ต้องยืนยันก่อนแก้.

รายงานฉบับเต็มพร้อม API Matrix, State Transition, Findings A01–A14, Roadmap และ Acceptance Checklist: [STUDENT_COOP_REQUEST_AUDIT_2026-11-06.md](docs/audits/STUDENT_COOP_REQUEST_AUDIT_2026-11-06.md). รอบนี้ **ไม่แก้ Logic/UI/Schema/ข้อมูลคำร้อง**; แก้เอกสารเท่านั้น. ผลใหม่: Backend Mock Regression **25/25**, Frontend **97/97**, Audit Mock Probes **13/13**, Chrome + Mock HTTP 4ขนาดจอ และ Docker Build **163 modules PASS**. Catalog compare core44columns/9FK/7indexes/5defaultsตรงSource; Review CHECKสองรายการยัง NOT VALIDตามSource จึงไม่รับรองข้อมูลเก่าทั้งหมด. Real Student→Teacher→Head PostgreSQL write E2E **BLOCKED โดย Read-only scope**; SMTP/real accounts NOT TESTED. Testsที่ผ่านรวมการพิสูจน์ Bugs ไม่ได้แปลว่า Findingsถูกแก้แล้ว.

**Mentor closure:** UI ACCEPTED ตามผลตรวจรับที่ผู้ใช้รายงาน (Verifiedสีเขียว/ข้อมูลครบ/ไม่มีResend/มีEdit+Delete); Automated Testsรันใหม่ผ่านดังข้างต้น. ตรวจหลักฐาน Chrome+Mock รอบก่อนแล้ว แยกจาก Browser Audit คำร้องรอบนี้; ไม่อ้าง SMTP/Gmail/PG E2Eจริง. NEXT TASK “Audit คำร้อง” ทำแล้ว; **Suggested next implementation: A01 ป้องกันยื่นคำร้องเมื่อไม่มี eligible Class Advisor พร้อม focused tests** โดยไม่เดาหรือเปลี่ยนนโยบาย assignment เอง.

ส่วนปัจจุบันนี้ให้ใช้แทนข้อสรุป/คำสั่ง migration-based ในประวัติ READMEเก่า: workflowปัจจุบันเป็น Model-driven initialization ตาม AGENTS/Handoff ไม่รันmigrations/ledger/db:init/resetเพื่อAudit. ประวัติเดิมคงไว้สำหรับ continuity.

## สถานะ Mentor Verification และ Student Mentor Panel — 6 พฤศจิกายน 2026

แก้ Spinner ค้างหลังยืนยันสำเร็จ โดยคืน Loading Class/`aria-busy` ทุกเส้นทางและแสดง Success View แบบอ่านอย่างเดียวจาก `verified` ที่ Server ยืนยัน พร้อมปุ่มปิดหน้าและ Auto Close/Fallback เดิม. หน้ายืนยันใช้การ์ดข้อมูลนักศึกษา/พี่เลี้ยง รองรับ Noto Sans Thai และ Mobile โดยแยก CSS จากหน้าตรวจฝึกงานและนัดนิเทศที่ใช้หน้าเดียวกัน.

Student → ข้อมูลพี่เลี้ยง โหลดสถานะใหม่เมื่อเข้าเมนู/กลับมา Focus/Visible และตรวจทุก 10 วินาทีเฉพาะเมนูที่เปิดอยู่และสถานะ pending. หยุดเมื่อ verified/ออกจากเมนู/ซ่อนแท็บ ไม่ยิง Request ซ้อน; Network Error รักษาข้อมูลเดิมและมี Retry. GET ใช้ `Cache-Control: no-store` ฝั่ง Backend โดยคง JWT/RBAC/API shape/Token expiry และขั้นตอนเพิ่ม/แก้ไข/ลบ/ส่งซ้ำเดิม.

ผลรอบนี้: Docker Frontend Regression **97/97**, Backend Email/Mentor **25/25**, Syntax/Production Build และ Chrome + Mock HTTP ที่ **1280/768/390/320px PASS** รวมยืนยันจากอีกแท็บแล้ว Student เปลี่ยนเป็นสีเขียวเอง. ยังไม่ได้ทดสอบ SMTP/บัญชี Development/PostgreSQL E2E จริง; ไม่แก้ข้อมูลหรือ Schema. รายละเอียด Root Cause/ขอบเขตหลักฐานอยู่ใน [Handoff](HANDOFF_fitm-intern.md).

## สถานะอีเมลยืนยันพี่เลี้ยง — 6 พฤศจิกายน 2026

อีเมลหัวข้อ “ยืนยันข้อมูลพี่เลี้ยงนักศึกษาสหกิจศึกษา” แสดงชื่อ–นามสกุลนักศึกษาพร้อมคำนำหน้าถ้ามี สาขาวิชา และคณะ ในส่วน “ข้อมูลนักศึกษาที่ท่านจะดูแล” ก่อนลิงก์ยืนยัน ทั้ง HTML และ Plain Text. Backend อ่านจาก Student/Profile ผ่าน `Mentor.student_id` เท่านั้น ไม่ใช้ข้อมูลนักศึกษาจาก Request Body; ช่องที่ขาดแสดง “ยังไม่ระบุ” และ Escape ข้อมูลใน HTML.

ครอบคลุมเพิ่ม/แก้ไข/ส่งยืนยันซ้ำผ่านเส้นทางเดิม โดยคง Subject/Token expiry/Verification workflow/API response เดิม. **Mock Email Transport + Mentor regression 24/24 PASS**, ตรวจ SQL projection/ownership/NULL/HTML Escape/log redaction และ HTML Preview 600/390/320px ผ่าน. ยังไม่ได้ส่ง SMTP จริงหรือทดสอบ Gmail client จริง; รายละเอียดอยู่ใน [Handoff](HANDOFF_fitm-intern.md). ไม่มี Schema/ข้อมูลนักศึกษาหรือ UI เมนูอื่นเปลี่ยนในงานนี้.

## สถานะ Student Profile — 6 พฤศจิกายน 2026

ส่วนเลือกวิธีกรอกข้อมูล (กรอกด้วยตนเอง / นำเข้าจาก PDF) ถูกซ่อนจาก UI ชั่วคราว โดยยังคงโค้ดและกระบวนการนำเข้า PDF ไว้สำหรับเปิดใช้งานในอนาคต ปัจจุบันผู้ใช้สามารถกรอกและบันทึกประวัตินักศึกษาด้วยตนเองได้ตามปกติ

คงฟอร์ม 4 Tabs, ปุ่มบันทึกด้านบน/ล่าง, Draft/Revision/409 และ Element IDs ของ PDF Import เดิมไว้ครบ. เปิดกลับโดยนำ `hidden` ออกจาก `#profilePdfImport` ใน `frontend/src/student_coop/student_coop.html`; `#profilePdfBody` ยังคงเปิดผ่านปุ่มนำเข้า PDF ตามเดิม. ไม่เปลี่ยน Backend/Database หรือฟังก์ชัน PDF/OCR. ผลตรวจล่าสุดและข้อจำกัดอยู่ใน [Handoff](HANDOFF_fitm-intern.md).

## สถานะปัจจุบัน — Student Project UX/UI — 6 พฤศจิกายน 2026

ปรับเฉพาะ Student **โครงการสหกิจศึกษา** (`#panel-coop`): Header กระชับ, Advisor/Topic การ์ดเดียว, CO-09/กำหนดสอบเป็นสองคอลัมน์เมื่อพื้นที่พอ, Book/Poster สอง subcards และ Mobile คอลัมน์เดียว. ปุ่มบันทึก/อัปโหลดแยกจากเปิดดู/ดาวน์โหลด พร้อม loading/retry/status จากผลจริง; สถานะอาจารย์ เอกสาร และการสอบแยกกันตามเดิม. ไม่เปลี่ยน Backend/API/Database/RBAC/Staff/Admin/เมนูอื่น.

**Frontend tests12/12 / Build160 modules / Chrome + Mock clients / Responsive1280×800,768×1024,390×844,320×568 PASS.** CSS ใหม่88rules scoped ใต้ panel; Browser ตรวจ1,229องค์ประกอบนอก panel ไม่เปลี่ยน และ manager queue/detail เทียบ baseline ตรงกัน. ภาพ Before/After และหลักฐานแยก mock/real อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). รอบนี้ไม่ทดสอบ Real API/PostgreSQL E2E ของ UI ใหม่; ผล Deployment ด้านล่างเป็นประวัติของวันที่5พฤศจิกายน.

เพิ่ม `studentCoopProjectView.js`/`student_coop_project.css`; แก้เฉพาะ Student panel/project handlers, optional student view hook ใน controller CO-09, focused test และเอกสาร. Git **39 modified/39 untracked → 39 modified/41 untracked**, ไม่ลบ/Commit/Push และรักษางานค้างเดิม. **NEXT TASK:** รอผู้ใช้ตรวจหน้าจอจริง; Legacy Book/Poster COMMIT uncertainty, Topic lost-update และ Super Admin password recovery ยังเป็นงานแยก ไม่เริ่มเอง.

## ประวัติ — CO-09 Development Deployment / Integration Acceptance — 5 พฤศจิกายน 2026

**DEVELOPMENT SCHEMA INSTALLED / RBAC ACTIVATED / BACKUP-RESTORE PASS / REAL DEVELOPMENT HTTP 6/6 PASS / REAL BROWSER + DEVELOPMENT API + POSTGRESQL 2/2 PASS / ISOLATED POSTGRESQL 11/11 PASS / FOCUSED REGRESSION 22 PASS + 2 SKIP / BUILD PASS.** สถานะนี้แทนที่ DDL/capability BLOCKED ในประวัติรอบก่อน. **SUPER ADMIN LIVE LOGIN NOT VERIFIED** เพราะไม่มี credentials ที่ได้รับอนุญาต และงานนี้ห้าม reset password.

- Target ที่ตรวจจริง: Development PostgreSQL **16.15**, `127.0.0.1:5432 / intern_system.public`; Backend container ต่อ `postgres:5432` ฐานเดียวกัน. ไม่มี Production/Staging/reset/force sync/startup DDL.
- Fresh Backup custom format **186,704 bytes**, header/TOC/checksum/Windows ACL ผ่าน เก็บนอก Git ที่ `%LOCALAPPDATA%/FITM-INTERN/backups/20261105-co09-9e74f6cc/`. Restore ลงฐานใหม่แยกและตรวจ all-table counts/fingerprints/schema objects ผ่านก่อนซ้อมและ Apply จริง. ลบเฉพาะ temporary Restore DB/container dump แล้ว; Host Backup + private receipt ยังเก็บอยู่.
- ติดตั้ง CO-09 ตาม SQL Preview/Models สำเร็จ **5 พ.ย. 2026 เวลา18:40:24 Asia/Bangkok**: **47→51 tables / 554→599 columns / 250→277 constraints / 121→132 indexes / 15 triggers เท่าเดิม**. เพิ่ม 4 ตาราง CO-09 และขยาย existing Super Admin permission CHECK เท่านั้น. Preview ยังคง ROLLBACK ไม่เป็น auto-install script; ห้ามใช้ db:init/reset แทน rollout.
- เพิ่ม `topic-exams.manage` ให้ **Existing Teacher Super Admin membership** ที่ผู้ใช้ระบุ โดยรักษาสิทธิ์เดิมทั้งหมด ไม่ใช้ email bypass/ไม่เพิ่ม Staff role/ไม่สร้าง Admin สำรอง. session_version +1 และ audit เพิ่ม1แถวระบุ explicit authorized Development operation; ไม่อ่านหรือเปลี่ยน credential columns. ต้องใช้ fresh authenticated session ตาม guard เดิม. Staff active role ใช้ policy กลางเดิมได้โดยไม่เปลี่ยนสิทธิ์บัญชี.
- Student PDF10MB/URL/status/reason/Protected Preview/Download และตารางสอบ/กรรมการ/สถานะ ใช้กับ API Development จริงแล้ว. Staff search/review/schedule/edit/reschedule/cancel/complete/history ผ่านจริงกับ controlled fixtures. หลัง save อัปเดต management queue ให้แสดงสถานะ/ห้องล่าสุด โดยคง Draft ของอีกฟอร์ม; queue-load error หลัง acknowledged save ไม่ถูกแจ้งเป็น write failure.
- **Data preservation/cleanup:** หลังทุก run Students7/Profiles6/StudentFiles13/Teachers23/Staff2/Projects0/SuperAdmin1 เท่าเดิม; audit6→7 เป็น grant ที่อนุญาต. CO-09 documents/exams/committee/history **0/0/0/0** หลังล้าง fixtures โดย Schema ยังคงอยู่. 5 runs สร้างเฉพาะ test namespaces รวม15 students/10 teachers/5 staff และลบครบ; private fixture files7ไฟล์/5directories ล้างหลังยืนยัน no references. Inventory referenced/missing/unreferenced **0/0/0**. Business-table fingerprints/schema ตรงหลัง activation.
- **Transient exception:** Browser Login เรียก Google challenge/expiry cleanup ตาม Source/flags เดิม; `google_auth_requests` ก่อน Deployment2→หลังBrowser1แถว. ลบเฉพาะ request IDs ที่ยืนยันว่า Browser test สร้าง; แถว anonymous ที่ระบุ ownership ไม่ได้คงไว้ให้ lifecycle เดิม ไม่ restore expired nonce/ไม่แก้ Google policy. Google identities/ข้อมูลบัญชี/ข้อมูลธุรกิจเดิมไม่เปลี่ยน.

ผลทดสอบรอบนี้แยกหลักฐานชัดเจน:

| หลักฐาน | ผล |
| --- | --- |
| **HTTP API + Real Development PostgreSQL** | Final HTTP-only **6/6 nodes** ผ่าน Normal Unified Login ของ Fixture ใหม่; PDF/invalid MIME/signature/size/URL, protected bytes/download, owner/RBAC, review, concurrent upload/schedule, conflicts, revisions, committee/history/transitions, SQL read-back และ cleanup |
| **Real Browser + Real Development API/PostgreSQL** | Final Browser-only **2/2 nodes**, Chrome156: Login UI จริงของ Student/Staff, actual dashboards/API adapter, upload/URL/preview/hard reload, review/approve/full schedule lifecycle/committee/queue status, offline/error→retry และ SQL read-back. **1280×800 / 768×1024 / 390×844 / 320×568** ไม่มี overflow ทั้งสองบทบาท. ไม่มี Mock API |
| **Isolated PostgreSQL Integration** | **11/11**, รวม Admin/Teacher membership restrictions, atomic rollback, disk/SQL failures, statement timeout และ lost COMMIT acknowledgement. ไม่ inject faults บนฐาน Development |
| **Focused/Synthetic/Regression** | **22 PASS / 2 SKIP**; default Development acceptance SKIP1 เพื่อป้องกันรันโดยไม่อนุญาต |
| **Browser Mock regression** | actual Source กับ synthetic client ตรวจ independent Draft/409/confirm reload/preview/session wipe/4ขนาดจอผ่านหลัง queue fix; แยกจาก Real Development Browser ด้านบน |
| **Build/Static** | Frontend `npm.cmd run build -- --configLoader native` **158 modules PASS**, syntax/UTF-8/diff/source preservation และ live health checks |
| **NOT VERIFIED** | Existing real-user Login/whole-dashboard E2E, Super Admin live Login/Browser, full accessibility/PDF printing และ Legacy Book/Poster upload E2E |

รายละเอียด Source helper, API contracts, private Backup metadata, test guards, known issues และรายชื่อไฟล์อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). เพิ่ม `backend/src/db/coopTopicExamDevelopment.js`, `backend/test/coopTopicExamsDevelopment.test.js`, `backend/test/helpers/coopTopicExamsBrowser.cjs`; แก้เฉพาะ `frontend/src/pages/coopTopicExams.js` และ README/Handoff. Git **39 modified/36 untracked → 39 modified/39 untracked**, ไม่มีลบ/Commit/Push และรักษางานค้างเดิม.

**Manual Chrome acceptance:** เปิด `http://localhost:5173/login.html` → Student ของตนเอง → โครงการ → PDF/HTTPS URL/Preview/Download/Hard Reload. Staff ที่ได้รับอนุญาตค้นนักศึกษา → ตรวจเอกสาร/เหตุผล → จัดและแก้ตาราง/กรรมการ → เลื่อน/ยกเลิก/จบสอบ → ตรวจ Student Reload และ queue ล่าสุด. ลอง invalid file/เวลา/กรรมการซ้ำ/เวลาซ้อน/409 พร้อม Draft, error→retry และ4ขนาดจอข้างต้น. Super Admin ต้อง Login ปกติด้วย fresh session; **ไม่มีการ reset password ในงานนี้**. Checklist เต็มใน Handoff.

**NEXT TASK:** รอผู้ใช้ตรวจรับ CO-09 ใน Chrome. Recovery บัญชีที่ลืมรหัส, Legacy Book/Poster COMMIT uncertainty และ Project-topic lost-update ยังคงเป็นงานแยก ไม่เริ่มเอง. ไม่เพิ่มคะแนนสอบ/สอบ100%/ข้อกำหนดจำนวนกรรมการหรือ room aliases ที่ยังไม่ยืนยัน.

## ประวัติ — CO-09 Topic Examination Management — 5 พฤศจิกายน 2026

**IMPLEMENTED / ISOLATED POSTGRESQL + REAL HTTP 11/11 PASS / FOCUSED + REGRESSION 22 PASS + 2 OPT-IN SKIP / CHROME MOCK UI PASS / BUILD PASS / BLOCKED PENDING DEVELOPMENT DDL + CAPABILITY GRANT.** Source พร้อมสำหรับตรวจรับ; Development `intern_system.public` ยังไม่มี 4 ตารางใหม่และยังไม่เปิด persistence จริง. ดู [Current Handoff](HANDOFF_fitm-intern.md) สำหรับไฟล์ทั้งหมด ผลตรวจ และข้อจำกัด.

- **Student:** ภายในโครงการสหกิจศึกษาเดิมมี CO-09 Document Card: PDF 10MB/ชื่อ/วันที่/Protected Preview/Download และ HTTPS URL แยกจาก PDF พร้อมสถานะตรวจ/เหตุผล. ถัดลงมาแสดง Exam Card: หัวข้อ/วันเวลา Asia/Bangkok/สถานที่หรือ Meeting URL/สถานะ/กรรมการ/บทบาท/หมายเหตุ. ไม่มีข้อมูลตัวอย่างเมื่อยังไม่จัดตาราง.
- **Staff:** พื้นที่ CO-09 ในหน้าจัดการเอกสารเดิม มีค้นหา/แบ่งหน้า/ตรวจเอกสาร/จัดและแก้ตาราง/เลื่อนหรือยกเลิกพร้อมเหตุผล/จบสอบ/เพิ่มลบกรรมการ Active Teacher Directory/ประวัติกำหนดการ.
- **Super Admin:** Widget/Service/API ร่วมกับ Staff ในเมนูจัดการข้อมูลระบบเดิม ใช้ capability `topic-exams.manage` ผ่าน live server RBAC และ Teacher membership/fresh bound session/environment guard เดิม. ไม่ hardcode อีเมลหรือให้ Staff role แก่ครู. Read-only พบ membership ของบัญชีที่ผู้ใช้ระบุ แต่ยังไม่มี capability ใหม่นี้; ไม่มีการแก้สิทธิ์/บัญชีจริง.
- **เอกสาร:** `missing → pending → needs_revision/approved`; เปลี่ยน PDF/URL แล้วกลับรอตรวจและล้างผลเก่า. URL อย่างเดียวไม่ถือว่าอัปโหลด PDF. **สอบ:** `unscheduled → scheduled/cancelled`; scheduled/rescheduled → scheduled/rescheduled/cancelled/completed; cancelled → scheduled; completed ปิดแก้ตาราง. สถานะแยกจาก Project Advisor; การเลื่อน/ยกเลิกต้องมีเหตุผล.
- **กรรมการ:** One-to-Many Teacher FK + role chair/member/advisor + display_order + unique exam/teacher. ยังไม่ยืนยันจำนวนกรรมการตามกฎวิชาการ จึงไม่ยืมขั้นต่ำ/สูงสุดของการสอบ 100%. Payload cap 100 คนเป็นขอบเขต request เท่านั้น. ยังไม่รวมสอบโครงการ 100%/คะแนนสอบ.
- **Concurrency:** Document/Exam revisions แยก, บังคับ `If-Match: "N"` (เริ่ม `"0"`; missing428/stale409), Transaction/advisory lock กลาง/row locks และ atomic committee/history save. ตรวจเวลาห้อง/กรรมการซ้อนใน active schedules จาก Backend. Free-text room matching normalize case/whitespace/NFKC; ยังไม่มี room alias directory.
- **File safety:** Private immutable UUID files ใต้ `STORAGE_ROOT/co09/<owner>/<uuid>.pdf`; ตรวจ MIME/extension/signature/owner/path/symlink, ไม่ public URL/ไม่ server-fetch URL. Replacement ไม่ทับ/ไม่ลบไฟล์เดิมหรือไฟล์ใหม่เมื่อ Rollback/COMMIT ไม่แน่ชัด. Uncertain ตอบ503 ให้โหลดผลล่าสุดก่อน retry. `node backend/src/db/inspectCo09Storage.js` เป็น read-only count inventory; retained files อาจเป็นรุ่นเก่าหรือ uncertain writes ห้าม auto-delete. ไม่มี automatic garbage collection/recovery UI.

API base `/api/coop-topic-exams` (ทุก route ต้อง Application JWT):

| สิทธิ์ | Method / Path | Contract |
| --- | --- | --- |
| Student owner/co_op | GET `/me` | `{success,data:{student,project,advisor,document,exam}}` |
| Student owner/co_op | POST `/me/document` | multipart `file`, PDF10MB, document If-Match |
| Student owner/co_op | PUT `/me/document-url` | `{document_url}`, HTTPS หรือว่างเพื่อล้าง URL, document If-Match |
| Student owner/co_op | GET `/me/document/preview` หรือ `/download` | Protected PDF bytes, no-store/nosniff/disposition |
| Staff/capable Admin | GET `/manage/students?search=&page=`; GET `/manage/teachers`; GET `/manage/students/:id` | รายการ/active directory/รายละเอียดและประวัติ |
| Staff/capable Admin | PUT `/manage/students/:id/review` | `{review_status,review_reason}`, document If-Match |
| Staff/capable Admin | PUT `/manage/students/:id/schedule` | `{status,starts_at,ends_at,mode,location,meeting_url,notes,reason,committee:[{teacher_id,role}]}`, exam If-Match |
| Staff/capable Admin | GET `/manage/students/:id/document/preview` หรือ `/download` | Protected PDF ตาม capability เท่านั้น |

Mutation ตอบ `{success:true,data:document|exam}` + ETag. เวลาขาเขียนรูปแบบ `YYYY-MM-DDTHH:mm:00+07:00`; validation ปฏิเสธ unknown fields, duplicate/inactive committee, invalid times/transitions และ scheduling conflicts. UI มี Shared Feedback/Retry/Draft/conflict confirmation/session guards. Schema ขาดตอบ `503 CO09_SCHEMA_NOT_READY`; SQL timeout แยก `CO09_TIMEOUT`; COMMIT acknowledgement ไม่แน่ชัดแยก `CO09_COMMIT_UNCERTAIN`.

**Schema plan ยังไม่ Apply:** [SQL Preview](backend/src/db/coopTopicExam.preview.sql) สร้างจาก Sequelize/Integrity โดย `node backend/src/db/coopTopicExamSchema.js` (ไม่ connect DB): 4 ตาราง `coop_topic_documents`, `coop_topic_exams`, `coop_topic_exam_committee_members`, `coop_topic_exam_history` พร้อม FK/index/CHECK และขยาย existing Super Admin permission CHECK เฉพาะ capability ใหม่. ไม่เปลี่ยน `student_files`/Book/Poster ENUM/unique constraints หรือข้อมูลบัญชี. Preview มี target/transaction guards และจบ ROLLBACK; ไม่มี migration runner/ledger/startup sync. ต้องได้รับอนุญาต DDL แยกหลัง preflight/backup/restore; ไม่รัน db:init/reset เพื่อเปิดโมดูล. Grant capability บัญชีจริงยังไม่ทำ.

**ผลตรวจใหม่:** actual PostgreSQL16.15/Express/JWT/RBAC/storage **11/11** บนฐานทดสอบเดิมที่แยกจาก Development และ random disposable schema; public-table fingerprints เดิมตรงและ cleanup เฉพาะ fixtures. ครอบคลุม owner/capabilities/Teacher membership, validation/conflicts/revisions/concurrent writes/history/rollback/upload failures/real SQL timeout/missing-schema 503/lost COMMIT acknowledgement. Focused+regression **22 PASS / 2 SKIP**, syntax และ frontend `npm.cmd run build -- --configLoader native` **158 modules PASS**. Chrome actual Source กับ **Mock API** ผ่านการกรอก/Save/Reload/Review/Preview wiring/Draft/409/session wipe และ 1280/768/390/320 px ไม่มี overflow; **ไม่ใช่ Browser → PostgreSQL หรือ live-account E2E**. Health `/` และ `/health/db` 200; anonymous new routes401.

Focused command: `node --test --test-isolation=none backend/test/coopTopicExams.test.js frontend/test/coopTopicExams.test.js frontend/test/phase1.test.js backend/src/services/superAdmin.test.js backend/src/services/teacherAdminGrant.test.js`. Isolated PostgreSQL: เฉพาะ test process ตั้ง `FITM_CO09_POSTGRES_TESTS=1`, `FITM_CO09_TEST_DATABASE=fitm_profile_accept_20261105_fc1b0c2e` แล้ว `node --test --test-isolation=none backend/test/coopTopicExamsPostgres.test.js`; default SKIP/guard ห้าม intern_system. ไม่สร้าง/reset/drop database.

**Password recovery:** พบเพียง `/api/admin/me/password` ที่ต้องยืนยันรหัสปัจจุบัน; ยังไม่มี authorized forgot-password recovery ของ existing Super Admin membership. `admin:assign-teacher` ไม่ reset membership ที่มีแล้ว. รอบนี้ไม่อ่าน/แสดง/เปลี่ยนรหัสผ่านหรือ hash บัญชีเป้าหมาย. ผู้ดูแลต้องยืนยันเจ้าของและอนุมัติงาน recovery แยก โดยเตรียม atomic Teacher credential + membership stamp/session revocation/audit และทดสอบ isolated ก่อนใช้จริง; ไม่ใช้ test-credential utility ทดลองกับบัญชีนี้.

Git baseline **35 modified/16 untracked/0 deleted → 39 modified/36 untracked/0 deleted**. งานนี้เพิ่ม20/แก้9/ลบ0 ไฟล์; งานค้างเดิมนอกขอบเขตคงเดิม. รักษา Profile/Advisor/Book/Poster/โมดูลอื่น/Auth/.env/Docker/ข้อมูล Development. **Known legacy issues:** Book/Poster COMMIT-uncertainty และ Project-topic lost-update เดิมยังไม่แก้. **NEXT TASK:** รอตรวจรับ Source/SQL Preview และอนุญาต Development DDL/capability assignment ก่อนเปิดใช้งานจริง; Recovery/Legacy safety เป็นงานแยก ไม่เริ่มเอง.

## ประวัติ — Student Profile บันทึกทักษะคอมพิวเตอร์ / ภาษา — 5 พฤศจิกายน 2026

แก้สาเหตุบันทึกสองหมวดไม่ได้จริง: ขั้นลงทะเบียน Model เปลี่ยน default `student_skills.display_order` จากเลข `0` เป็น Sequelize `Literal("0")`; เมื่อฟอร์มไม่ส่ง field ลำดับตาม Contract เดิม ตัวตรวจ `Number.isInteger` จึงปฏิเสธก่อน INSERT และ API คืน 400. ทดสอบแยก computer/language แล้วพบปัญหาทั้งคู่. แก้ `backend/src/models/schemaIntegrity.js` เฉพาะ runtime default นี้ให้เป็น integer `0`; คง SQL default/Schema/API keys/Enum/UI/ลำดับข้อมูลเดิม ไม่รัน DDL หรือเขียนข้อมูลนักศึกษาจริง.

**หลักฐาน Persistence จริง:** PostgreSQL 16.15 บนฐานทดสอบแยกที่มีอยู่ `fitm_profile_accept_20261105_fc1b0c2e` ผ่าน **9/9 Integration test nodes** ด้วย actual Models/JWT/protected HTTP API/transactions/Workspace/API adapter และ SQL read-back. ครอบคลุมแต่ละหมวด/ทั้งคู่, update/optional clear/order, validation, 428/409, rollback ไม่บันทึกบางส่วน, owner isolation และ explicit PDF mapping. Chrome ใช้ Profile HTML/CSS/controller เดิมผ่าน **กรอก → กดบันทึกประวัติ → API จริง → PostgreSQL → รีเฟรชหน้า** รวมสลับแท็บ/แก้ไข/ล้าง/validation/409 และ Responsive 1280/390/320 px. API transport proxy ต่อฐานทดสอบจริง ไม่ใช่ Mock Save. Cleanup เฉพาะ Fixture UUIDs แล้ว fingerprints ของทุกตารางและ Schema ตรงก่อนทดสอบ; หลังผู้ใช้ Reload Window ตรวจ READ ONLY พบ **0 skill fixture markers / 0 reserved fixture accounts** คงค้าง.

Regression/DOM/synthetic **71/71**, syntax และ frontend `npm.cmd run build -- --configLoader native` **154 modules PASS**. ผลทั้งหมดก่อน Reload จบจริงด้วย exit code 0; หลัง Reload ตรวจ Source แล้วไม่แก้ implementation ซ้ำ รันเฉพาะ skills/PDF/four-tab **4/4** และ registered Model default ผ่าน. ยัง **NOT VERIFIED** สำหรับ live-user Save บนบัญชีจริง, full Login/Dashboard browser E2E และ PDF upload/OCR ไฟล์จริง; ไม่ใช้ผลทดสอบจำลองแทนผล PostgreSQL.

เพิ่ม `backend/test/studentProfileSkillsPostgres.test.js`; แก้ `backend/src/models/schemaIntegrity.js`, `frontend/test/studentProfileContacts.test.js`, `README.md`, `HANDOFF_fitm-intern.md` รวม 5 ไฟล์. Git ก่อน **34 modified / 15 untracked / 0 deleted** → หลัง **35 modified / 16 untracked / 0 deleted**; งานเดิมนอกขอบเขต 762 ไฟล์ตรง Baseline. ไม่เปลี่ยน Sidebar/Header/Layout/เมนูอื่น/Auth/RBAC/Schema/PDF source/Frontend production code และไม่ Commit/Push/Reset/Clean/Stash/Checkout. **NEXT TASK:** รอผู้ใช้ตรวจรับในหน้า Profile จริง ไม่เริ่มโมดูลอื่น. รายละเอียดและคำสั่ง opt-in tests อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

## ประวัติ — Student Profile อีเมลติดต่อ / ที่อยู่ปัจจุบันอัตโนมัติ — 5 พฤศจิกายน 2026

แก้เฉพาะสองจุดใน Student Profile: ลบอีเมลบัญชีที่แสดงซ้ำใน Contact Card พร้อม JS bindings โดยคงอีเมลใน Student Summary/Account/Login เดิม; เพิ่ม **Read-only Preview ที่อยู่ปัจจุบัน** จากบ้านเลขที่ → ถนน → ตำบล/แขวง → อำเภอ/เขต → จังหวัด → รหัสไปรษณีย์ อัปเดตทันทีเมื่อกรอก/แก้/ลบ ข้ามค่าว่างและไม่แสดง null/undefined หรือช่องว่างซ้ำ. Source/Contract ปัจจุบันไม่มีช่องหมู่/ซอย จึงไม่เพิ่ม Schema หรือ API keys เอง. ที่อยู่ทะเบียนบ้านไม่ถูกนำมาเติมแทน.

Generated text ใช้ `profile.current_address` และ aggregate/Draft/Save All/If-Match/409/validation เดิมเมื่อข้อความเก่าว่างหรือตรงกับ generated baseline ของช่องย่อย. **ข้อความเก่าอิสระที่จับคู่ไม่ได้จะเก็บและแสดงแยกแบบอ่านอย่างเดียว ไม่ถูกเขียนทับด้วย Preview**; บันทึกเฉพาะ structured fields ที่แก้ในกรณีนั้น. หลัง reload ยังคำนวณ Preview จาก current structured row และรักษา legacy text เดิม. เปิดหน้าอย่างเดียวไม่สร้าง row/เขียนค่าใหม่. ข้อตกลงนี้แทนที่การให้พิมพ์ข้อความที่อยู่ปัจจุบันซ้ำกับช่องย่อยในประวัติรอบก่อน; ที่อยู่ทะเบียนบ้านคงเดิม.

ผลตรวจใหม่: **46/46 (Profile38 + regression8)** จาก `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js` ผ่าน. ครอบคลุม generated input/change/clear/revert/Save/read-back, legacy preservation รวมข้อความใหม่จากอีกหน้าต่างหลัง 409 review, Draft/late typing/409 และ DOM contracts. Syntax และ build จาก frontend `npm.cmd run build -- --configLoader native` **154 modules PASS**. Chrome จริงกับ HTML/CSS/Controller/API adapter จริงและ **API จำลอง** ผ่าน **1280/768/390/320 px**, ไม่มี overflow/form ซ้อน/IDs ซ้ำ/label หรือ ARIA references หาย; ผ่าน Save/fresh GET/page reload/409 และ legacy preservation. Backend health `/` และ `/health/db` 200 เป็น read-only smoke เท่านั้น. **Live-account Backend/PostgreSQL Save และ PDF/OCR E2E ยัง NOT TESTED**.

แก้เพิ่มจาก baseline 6 ไฟล์: `frontend/src/student_coop/student_coop.html`, `frontend/src/pages/student_coop.js`, `frontend/src/pages/studentProfileWorkspace.js`, `frontend/test/studentProfileContacts.test.js`, `HANDOFF_fitm-intern.md`, `README.md`; ไม่มีเพิ่ม/ลบไฟล์. Git ก่อน/หลัง **34 modified / 15 untracked / 0 deleted**, รักษางานเดิมครบ. ไม่แก้ Backend/Database/Auth/CSS/API adapters/เมนูอื่น และไม่ Commit/Push/Reset/Clean. **NEXT TASK: รอผู้ใช้ตรวจรับหน้า Profile จริง**; ไม่เริ่มฟังก์ชันอื่น. รายละเอียดหลักฐานและข้อจำกัดใน [Current Handoff](HANDOFF_fitm-intern.md).

## ประวัติ — Student Profile ติดต่อ / ที่อยู่แยกกัน — 5 พฤศจิกายน 2026

**IMPLEMENTED / FOCUSED TESTS + SYNTAX + BUILD PASS / CHROME FIXTURE PASS (MOCK API) / LIVE BACKEND E2E NOT VERIFIED.** ส่วน Contact เรียงเป็น **ข้อมูลติดต่อ → ที่อยู่ตามทะเบียนบ้าน → ที่อยู่ปัจจุบัน**. ข้อมูลติดต่อรวมโทรศัพท์เดิม, อีเมลบัญชีอ่านอย่างเดียว, LINE/Facebook; แต่ละที่อยู่กรอก Inline ได้ทันที พร้อมบ้านเลขที่/ถนน/ตำบล/อำเภอ/จังหวัด/รหัสไปรษณีย์และที่อยู่ข้อความเดิมครบ.

ลบปุ่ม “ใช้ที่อยู่เดียวกับทะเบียนบ้าน” พร้อม Handler คัดลอก, ข้อความ “ช่องที่ระบุว่าจำเป็นต้องกรอก ช่องอื่นเว้นว่างได้” และ contact summary ที่แสดงซ้ำ. หัวข้อ “ที่อยู่และโทรศัพท์ที่บันทึกไว้” เดิมเป็น editors จึงย้ายฟิลด์ทั้งหมดเข้าหมวดที่เกี่ยวข้องแทนการลบ. รักษา API keys, required/validation และ hidden legacy adapters เดิม; ไม่แปลงหรือ sync ข้อความเดิมไปทับ structured address. Save All ส่งเฉพาะค่าที่เปลี่ยน และไม่สร้าง/ล้างที่อยู่เมื่อแค่โหลดหน้า. Draft/If-Match/409/late typing/Title/Gender/รูปบนสุด/PDF/Responsive/Noto Sans Thai เดิมยังคงอยู่.

ผลใหม่ **41/41 (Profile33+regression8)** จาก `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js`; ทดสอบ independent Save/Reload, missing rows, omitted-value preservation, Draft/validation/409 และ DOM contracts ด้วย API จำลอง. Syntax และ Frontend `npm.cmd run build -- --configLoader native` **154 modules PASS**.

**Chrome จริง 1280/768/390/320 px ผ่านใน Profile fixture:** ใช้ HTML/CSS/Controller/API adapter จริงกับข้อมูลสังเคราะห์และ intercept API ทั้งหมด; ตรวจไม่ล้น, grid 2/1 columns, รูปด้านบน, ไม่มี form ซ้อน, IDs/labels/ARIA และ Save/Fresh GET/Page Reload ของที่อยู่ทั้งสองแยกกัน รวม 409→Review→Save. **ไม่ได้ทดสอบ live-account/backend/PostgreSQL E2E หรือ PDF/OCR ไฟล์จริง**. ไม่ส่ง request ถึง Backend/Database และไม่แก้ Auth.

รอบนี้แก้เพิ่ม 6 ไฟล์: `frontend/src/student_coop/student_coop.html`, `frontend/src/pages/studentProfileWorkspace.js`, `frontend/src/pages/student_coop.js`, `frontend/test/studentProfileContacts.test.js`, `HANDOFF_fitm-intern.md`, `README.md`. ไม่มีเพิ่ม/ลบไฟล์; Git ก่อน/หลัง **34 modified / 15 untracked / 0 deleted**, รักษางานค้างเดิมครบ. CSS/field definitions/API adapters/Backend/Database/Sidebar/Header/เมนูอื่นไม่เปลี่ยน และไม่ Commit/Push/Reset/Clean/Stash.

**NEXT TASK: รอผู้ใช้ตรวจรับหน้า Profile จริง** ไม่เริ่มฟังก์ชันอื่น. รายละเอียดหลักฐานและข้อจำกัดอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md); ประวัติ Title Database ด้านล่างยังเก็บไว้ ไม่ใช่ผลตรวจใหม่ของรอบ frontend นี้.

## ประวัติ — English Title Development Persistence Enabled — 5 พฤศจิกายน 2026

**DEVELOPMENT SCHEMA READY / BACKUP + RESTORE PASS / REAL POSTGRESQL + HTTP ACCEPTANCE PASS / BUILD PASS / BROWSER NOT VERIFIED.** เพิ่มเฉพาะ `public.student_profiles.english_prefix varchar(255) NULL` บน Development `127.0.0.1:5432 / intern_system` PostgreSQL 16.15 ตามอนุญาตแล้ว. ไม่มี default/backfill/การแก้ข้อมูลนักศึกษาจริงหรือ Schema อื่น. สถานะนี้แทน Title Persistence BLOCKED / Awaiting Authorization ของ Development ในประวัติด้านล่าง.

ก่อน DDL ทำ read-only preflight, ตรวจ [SQL Preview](backend/src/db/studentProfileEnglishTitle.preview.sql), Backup ใหม่ด้วย pg_dump16 และ Restore ฐานแยกสำเร็จ; ซ้อม DDL และทดสอบก่อน Apply จริง. Backup 185,744 bytes เก็บแบบ private ACL และ Git-ignored ที่ `.local-db-backups/20261105-title-fc1b0c2e/intern_system.dump`; ฐาน Restore `fitm_profile_accept_20261105_fc1b0c2e` ยังคงอยู่พร้อมข้อมูลต้นฉบับครบและล้าง fixtures แล้ว. ไม่ restore ทับฐานเดิม. Preview ยังคง ROLLBACK เพื่อการตรวจทาน; Apply ใช้ transaction/target guards/locks/timeouts และตรวจ preservation ก่อน Commit.

Title (English) **แสดงผลและพร้อมบันทึกจริง**: Mr./Mrs./Miss/Ms./ค่าว่าง รวมค่า legacy ที่ validation เดิมรองรับ; เก็บใน `profile.english_prefix` โดยไม่เดาจากคำนำหน้าไทย. ทดสอบ Save/SQL read-back/Fresh GET/Reload ผ่าน PostgreSQL ฐานแยกครบทุกตัวเลือกและ null/empty/whitespace. Backend ที่รันอยู่ตรวจ metadata จริงพร้อมแล้ว; UI เดิมซ่อนคำเตือนเฉพาะ Title เมื่อ `profile_english_prefix_available === true` จึงไม่ต้องบังคับซ่อนหรือถอด fallback. Gender ไทย/อังกฤษยังใช้ `profile.gender` เดียวและทดสอบ sync/Save/Reload ทั้งสองทิศทางผ่าน. ไม่เขียนข้อมูลนักศึกษาจริงเพื่อทดสอบ.

หลัง Commit ข้อมูลเดิมทั้ง **47 ตาราง** และ Schema objects เดิมครบ: columns **553→554**, constraints **250**, indexes **121**, triggers **15** เท่าเดิม; students **7**, profiles **6**, student files **13** เท่าเดิม. เทียบ row counts และ fingerprints แบบ private ก่อน/หลังโดยตัดเฉพาะคอลัมน์ใหม่ออก. ไม่แตะ Production/Staging, Sidebar/Header/เมนูอื่น/Auth/Workflow อื่น, `.env`, encryption key หรือข้อมูลบัญชี.

ผลรอบนี้: **PostgreSQL/HTTP 19/19 test nodes** ผ่าน โดยใช้บัญชีสังเคราะห์เฉพาะฐานแยก; ครอบคลุม Title/nullable/legacy/omission/validation/owner isolation/atomic rollback/Draft/late typing/If-Match 428/409/review, Gender สองภาษา และ explicit PDF mapping builder ลง DB. รัน opt-in ด้วย `FITM_PROFILE_POSTGRES_TESTS=1`, `FITM_PROFILE_TEST_DATABASE=fitm_profile_accept_20261105_fc1b0c2e` เฉพาะ test process และ `node --test backend/test/studentProfilePostgres.test.js`; default SKIP และไม่ยอมใช้ intern_system เป็น test target. Frontend controller ใช้ synthetic DOM จึงไม่ใช่ Browser E2E.

Focused regression **54/54 (Frontend37+Backend17)** ผ่านด้วย `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js backend/test/studentProfileContacts.test.js`; รวม DOM/Draft/Save/PDF Preview/Mapping/Confirm/ready-pending guards. Syntax และ Frontend Build **154 modules** ผ่านจาก frontend ด้วย `npm.cmd run build -- --configLoader native`. Backend health/db 200, anonymous protected API 401 และ Student HTML 200. **Browser/Responsive, การ Save ด้วยบัญชีจริง และ PDF/OCR/ไฟล์จริง E2E ยัง NOT VERIFIED**.

รอบนี้แก้เพิ่มเฉพาะ `backend/test/studentProfilePostgres.test.js`, `HANDOFF_fitm-intern.md`, `README.md`; รักษางาน uncommitted เดิม. Git ก่อน/หลัง **34 modified / 15 untracked / 0 deleted**; ไม่ Commit/Push/Reset/Clean/Stash. รายละเอียด Target/Backup/ข้อจำกัดอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

หลัง DDL รัน PostgreSQL/HTTP acceptance ซ้ำ **19/19 PASS**, cleanup fixtures ครบ และอ่านตรวจ Schema/ข้อมูลเดิมของ Development อีกครั้งผ่าน.

**NEXT TASK: หยุดรอผู้ใช้ตรวจรับ** ไม่เริ่มฟังก์ชันอื่น. เก็บ Backup/ฐาน Restore ไว้; ไม่ DROP คอลัมน์หรือ restore ทับ live เพื่อย้อนงาน.

## ประวัติ — English Title Persistence Prepared — 5 พฤศจิกายน 2026

**CODE READY / LIVE DATABASE PENDING / FOCUSED SYNTHETIC + STATIC + BUILD PASS / BROWSER NOT VERIFIED.** เตรียมModel/ownerAPI/Validation/Draft/SaveReadBack/PDFสำหรับ `profile.english_prefix` nullablevarchar255 แล้ว; รองรับMr./Mrs./Miss/Ms./ค่าว่าง/ค่าlegacyโดยไม่เดาจากThai prefix. Genderอังกฤษยังเป็นdropdownmirrorของ `gender` เดียว; Layout/HTML/รูป/Inline/CSS/NotoSansThai/เมนูอื่นไม่เปลี่ยน.

Backendตรวจcolumnmetadataจริงและส่ง `profile_english_prefix_available`. ก่อนติดตั้งหรือdefinitionไม่ตรงยังอ่าน/บันทึกProfileส่วนอื่นและสร้างProfileเดิมได้; Titlewrites503และUIยังแสดงBLOCKED/เก็บDraft. เมื่อcolumnพร้อมจริงจึงเปิดPersistenceและซ่อนคำเตือน; ตรวจTitleacknowledgementก่อนSuccess. PDFรองรับexplicitEnglishTitle/AcroFormและConfirmMappingเดิม; pendingSchemaจะข้ามTitleพร้อมเตือนแต่ไม่ปิดImportส่วนอื่น.

Read-onlypreflightรอบนี้ยืนยัน **Development `127.0.0.1:5432 / intern_system.public` PostgreSQL16 ยังไม่มีenglish_prefix**. จึงยังไม่อ้างTitleSaveลงDatabaseจริงผ่าน. เตรียม [SQL Preview](backend/src/db/studentProfileEnglishTitle.preview.sql) เพิ่มnullablecolumnเดียว ไม่มีbackfill/default/Drop/migrationrunner. ไฟล์จบROLLBACKและ**ยังไม่เคยexecute**; ต้องอนุญาตก่อนDDLรวมถึงการทดสอบRestore. แผนBackup→verifiedRestore→preservationchecks→guardedDDL/COMMITอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

ผลใหม่ **54/54 (Frontend37+Backend17)**: `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js backend/test/studentProfileContacts.test.js`; syntheticready/pending/legacy/SaveReadBack/If-Match409/Draft/PDFConfirm/rollback/regressionผ่าน. Syntax/DOM/SQLstatic/PythonhelpersและBuildจากfrontend `npm.cmd run build -- --configLoader native` ผ่าน. Hostไม่มีPyMuPDFและChromeheadlessปิดก่อนDevTools จึงไม่อ้างPDF/OCRหรือBrowserE2Eผ่าน.

**NEXT TASK:** ขออนุญาตBackup+Restoreฐานชั่วคราวและเพิ่ม `student_profiles.english_prefix varchar(255) NULL` บนDevelopmentตามPreviewก่อนลงมือจริง แล้วตรวจAPI/Database/Browserread-backตามหลักฐานจริง. ไม่DDL/reset/สร้างบัญชี/เปลี่ยนAuthหรือเมนูอื่นเอง.

## ประวัติ — Student Profile English Title / Shared Gender — 5 พฤศจิกายน 2026

**FRONTEND IMPLEMENTED / TITLE PERSISTENCE BLOCKED / FOCUSED SYNTHETIC + STATIC + BUILD PASS / BROWSER NOT VERIFIED.** คืน Personal Information (English): Title|Gender → First Name|Last Name. TitleมีMr./Mrs./Miss/Ms. และรักษาค่าเดิมหากsnapshotส่งมา; ไม่จับคู่จากคำนำหน้าไทย. GenderอังกฤษแสดงMale/Female/Unspecified และค่าlegacyตามBackend varchar(32), syncทันทีกับเพศไทยผ่าน `profile.gender` เดียว ไม่มีคอลัมน์หรือAPIfieldเพศซ้ำ. ไทยใช้controlsเดิมวางคำนำหน้า|เพศเหนือชื่อ|นามสกุล. รูปบนสุด/DirectInline/Responsivegrid/NotoSansThai/4+2tabs/Save/Draft/PDF/เลขบัตร/เมนูอื่นคงเดิม.

**Titleบันทึกไม่ได้จริง:** SourceBackend/Schemaยังไม่มีEnglish-prefix field. Titleเป็นDraftในหน้านี้; หากเปลี่ยนแล้วSaveจะหยุดพร้อมBLOCKEDและเก็บทุกDraft ไม่ส่งunsupportedkeyหรือรายงานSuccess. ตั้งTitleกลับค่าเดิมก่อนSaveข้อมูลส่วนอื่น. Gender/ชื่ออังกฤษ/นามสกุลใช้Persistence/APIเดิม; รอบนี้ตรวจSource+syntheticSave/read-back ไม่มีDatabasewritesหรือlive-accountE2E. Backend/Models/API contract/canonicalDraft/PDF files/CSS/Authไม่เปลี่ยน.

ผลใหม่ **35/35 (Profile27+regression8)**: `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js`; syntax/DOMcontracts/bilingualsync/legacyvalues/TitleBLOCKED/late typing/If-Match409/PDF/baselinechecksผ่าน. Buildจากfrontend: `npm.cmd run build -- --configLoader native` ผ่าน. Chromeheadlessยังปิดก่อนDevToolsจึงไม่อ้างBrowser/ResponsivePASS.

**NEXT TASK:** ManualChrome1280/768/390/320และSave+Reload/PDFจริงตาม [Current Handoff](HANDOFF_fitm-intern.md). มีแผนAdditiveTitle(`english_prefix` nullablevarchar255 + Model/ownerAPI/explicitPDFmapping/guardedrollout) ในHandoffเท่านั้น; **ยังไม่รันDDLหรือแก้Databaseจริง** และต้องได้รับอนุญาตสำหรับDBก่อนดำเนินการ.

## ประวัติ — Student Profile Thai Personal Data / National ID — 5 พฤศจิกายน 2026

**IMPLEMENTED / FOCUSED TESTS + REAL POSTGRESQL/HTTP ROLLBACK ACCEPTANCE + BUILD PASS / BROWSER NOT VERIFIED.** เพศย้ายมา Inlineข้อมูลส่วนตัวไทยพร้อมคำไทยและรักษาvalueเดิม (`male`/`female`/ค่าเดิมอื่น). Englishเหลือชื่อ/นามสกุลสองช่อง. เปิดเลขบัตรประชาชนoptional13หลักพร้อมchecksum validationทั้งFrontend/Backend; ใช้owner APIเดิมเพิ่ม `profile.national_id` และเก็บในสองencryptedcolumnsเดิมด้วยAES-256-GCM ไม่เปลี่ยนSchema/Models/Auth.

Keyสร้างเมื่อSaveIDครั้งแรกที่ `STORAGE_ROOT/keys/student-profile-national-id-v1.key` ภายในpersistentstorageเดิม; ต้องรักษา/สำรองพร้อมข้อมูลเข้ารหัส. Missing/unknown/corrupt keyหรือciphertextตอบ503และไม่เขียนทับข้อมูล. ไม่แสดงIDในLog/Summary/conflictหรือเก็บในAuth Storage. PDF mappingเดิมไม่รับnational-ID fieldใหม่นี้และไม่ส่งค่าไปprocessor.

ลบ “ตัวเลือกเพิ่มเติม”/ปุ่มReload+Discard/listenersและSummaryส่วนตัว+สุขภาพตามคำสั่ง. คงข้อมูลและInlineสุขภาพ/รูป/4+2tabs/Save All/Draft/If-Match/409/Calendar/Close Friends/PDF/เอกสาร/Resumeเดิม. CSS/NotoSansThai/เมนูอื่น/Sidebar/Header/Backendส่วนอื่น/DatabaseSchema/.env/Dockerไม่เปลี่ยน.

ผลใหม่ **46/46 (Frontend32+Backend14)**: `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js backend/test/studentProfileContacts.test.js`; Syntax/DOM/scope/UTF-8/Baseline checksผ่าน. Buildจากfrontend: `npm.cmd run build -- --configLoader native` ผ่าน. ทดสอบactualPostgreSQL16+isolatedHTTP/JWT+FrontendAPIadapter Save/edit/read-back/encryptedstorage/validation/409/clearผ่านในtransactionที่Rollbackแล้ว; profile/studentfingerprintsเดิมตรง ไม่มีสร้างบัญชี/DDL/committedID/livekey.

**NEXT TASK:** ตรวจChromeจริง1280/768/390/320px, optionalID Save+Reloadที่เจ้าของยินยอม, Responsive/focus/Calendar/PDFจริง ตาม [Current Handoff](HANDOFF_fitm-intern.md). Chromeheadlessยังปิดก่อนDevTools จึง **BROWSER NOT VERIFIED**; ไม่อ้างcommittedreal-accountหรือOCR/ไฟล์จริงE2Eผ่าน.

## ประวัติ — Student Profile Form Refinement — 5 พฤศจิกายน 2026

**IMPLEMENTED WITH ENGLISH-PREFIX LIMITATION / FOCUSED SYNTHETIC + STATIC + BUILD PASS / BROWSER NOT VERIFIED.** ลบ `(ถ้ามี)` จาก Labels เฉพาะ Profile โดยคง Required/Optional/validators เดิม. คำนำหน้าไทยเป็น Dropdown นาย/นาง/นางสาว; เพศเป็น Dropdown ชาย/หญิง/ไม่ประสงค์ระบุ ตาม Backend varchar(32) และรักษาค่า free-text/English ที่โหลดมาโดยไม่แปลงเอง. ไม่มี English-prefix field ใน Backend/Schema/API/PDF จึงแสดง Dropdown Mr./Mrs./Miss/Ms. แบบ disabled พร้อมคำอธิบาย ไม่มีการบันทึกจำลองหรือจับคู่จากคำนำหน้าไทย.

วันเกิดใช้ Popup ขาว/ฟ้า/ขอบ12px เฉพาะ Profile พร้อมเดือนภาษาไทย/ปี ค.ศ. ย้อนหลัง/Selected/Today/keyboard/Escape/visible focus/ล้างวันที่. ไม่เพิ่ม dependency; เก็บ `YYYY-MM-DD` เดิม ใช้ Bangkok today และ UTC calendar arithmetic ป้องกันวันเลื่อน. เปิด/ปิดหรือเปลี่ยนเดือน/ปีไม่เปลี่ยน Draft. นำปุ่ม “โหลดสถานะอาจารย์โครงการล่าสุด” และ handler เฉพาะปุ่มออก; คง Advisor summaries/Project API/workflows/เมนูอื่นเดิม. รูปด้านบน/Inline/4+2tabs/Save All/Draft/If-Match/409/เพื่อนหลายคน/PDF/ไฟล์แยกยังคงเดิม; Backend/Database/Auth/Sidebar/Header/Dependenciesไม่เปลี่ยน.

ผลใหม่ **Frontend31/31 (Profile23+regression8)** พร้อม syntax/DOM contracts/CSS scope/Baseline preservation ผ่าน. รัน root: `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js`. Build จาก frontend: `npm.cmd run build -- --configLoader native` **154 modules PASS**; default config bundler ติด `spawn EPERM`. Backend health200/anonymous Profile401/Student HTML200. ผลเป็น synthetic/static/build ไม่ใช่ real-account Save/DB integration หรือ Browser.

**NEXT TASK:** ตรวจ Chrome ที่1280/390/320px: Labels/Dropdownค่าเดิม/Calendarเดือนปีและkeyboard/Draft/Save+Reload/PDFเฉพาะmapping/ไม่มีoverflow/Projectเมนูเดิม ตาม [Current Handoff](HANDOFF_fitm-intern.md). Chrome headlessยังปิดก่อนDevTools จึง **BROWSER NOT VERIFIED**. English-prefix persistence ต้องมีงาน Backend/Schema ที่ได้รับอนุญาตแยก; ไม่เริ่มเอง.

## ประวัติ — Student Profile Direct Inline Editing — 5 พฤศจิกายน 2026

**IMPLEMENTED / FOCUSED SYNTHETIC + STATIC + BUILD PASS / BROWSER NOT VERIFIED.** หลังโหลด Profile สำเร็จกรอกข้อมูลทั่วไป Inline ได้ทันที; ลบปุ่มเปิดแก้และฟอร์มที่ผู้ใช้กรอกซ้ำใน Modal. Modalคงไว้สำหรับรูป/Preview พร้อม2tabsเดิมและทางกลับไปข้อมูลติดต่อ. รักษาadapter IDsเป็นhidden stateและDraft/If-Match/validation/owner/Save logicเดิม ไม่ใช่ฟอร์มแก้ไขชุดที่สอง.

ลำดับใหม่: นักศึกษา/บัญชี → ส่วนตัว → ติดต่อ/ที่อยู่ → ครอบครัว/ผู้ปกครอง → ฉุกเฉิน → เพื่อนสนิท → การศึกษา → ทักษะ/ความสามารถ → สุขภาพ/เพิ่มเติมท้ายแท็บการศึกษา/ทักษะ. คง4Main tabsและSection linksตรงตำแหน่งจริง. รูป/Summary/Modern Design/CSSเดิม; อายุreadonlyย้ายเข้าInline. Field/API keys/Required/validatorsเดิมครบ ไม่แก้Backend/DB/API/เมนูอื่น. รูป/PDF/Documents/Resumeยังบันทึกแยก.

ผลใหม่: **Frontend26/26 (Profile18+regression8)**, syntax/HTML+DOM contracts/isolation/Diff/UTF-8และBuild153modules PASS. รันroot: `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js`; buildจากfrontend: `npm.cmd run build -- --configLoader native`. เป็นsynthetic/static/build; Chromeยังปิดก่อนDevTools ไม่มีVisual/Responsive/real-file E2E PASS.

**NEXT TASK: ผู้ใช้ตรวจDirect Inline/ลำดับ/Save/Draft/รูป/เพื่อนที่1280/768/390/320pxตาม [Current Handoff](HANDOFF_fitm-intern.md) แล้วส่งจุดปรับ.** หยุดก่อนงานอื่น.

## ประวัติ — Student Profile Exact Text-only Design — 5 พฤศจิกายน 2026

**DESIGN IMPLEMENTED / FOCUSED SYNTHETIC + STATIC + BUILD PASS / BROWSER NOT VERIFIED.** สเปกข้อความใหม่แทนภาพ Mockup อย่างสมบูรณ์; ไม่ต้องรอหรือขอภาพอีก. Profile ใช้โทนขาว/ฟ้าและ local tokens เฉพาะ `#panel-profile`, Summary/Photoด้านบนพร้อม major/year/status จาก API และปุ่มเปลี่ยนรูปผ่าน Editor เดิม, segmented entry method, 4 Main tabs/ทางลัดเฉพาะแท็บ/Form Cardเดียว, Desktop2columns/Mobile1column และ Saveจุดเดียวพร้อมสถานะจริง. 2 Modal tabs และข้อมูล/ฟังก์ชันเดิมครบ.

รักษา Draft/If-Match/409/validation/owner/Shared Feedback, เพื่อนหลาย Card/ชื่อเล่น/strict Facebook/Stage Delete/Undo และ PDF/รูป/Documents/Resume lifecycleเดิม. CSS/JSที่เพิ่มจำกัด Profile; Sourceนอก Profile/Sidebar/Global Header/เมนูอื่น/Backend/API/Database/.env ไม่เปลี่ยน.

ผลตรวจใหม่: **Frontend24/24 (Profile16+regression8), syntax/HTML contracts/CSS scope PASS, Build153 modules PASS**. รันจากrootด้วย `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js`; buildจากfrontend `npm.cmd run build -- --configLoader native`. เป็น synthetic/static/build ไม่ใช่ Visual PASS. Chrome headlessยังออกก่อนDevTools จึงไม่มี screenshot/responsive/real upload acceptance.

**NEXT TASK: ผู้ใช้ตรวจหน้าเว็บจริง1280×800/768×1024/390×844/320×568ตาม [Current Handoff](HANDOFF_fitm-intern.md) แล้วแจ้งจุดปรับ.** ไม่เริ่มโมดูลถัดไปเอง. สถานะ Missing Reference ของประวัติด้านล่างถูกแทนที่โดยสเปกข้อความนี้แล้ว.

## ประวัติ — Student Profile Visual / Photo Placement — 5 พฤศจิกายน 2026

**PARTIAL — PHOTO/SUMMARY IMPLEMENTED / REFERENCE IMAGE MISSING / BROWSER NOT VERIFIED.** ย้ายรูปและ Student Summary จาก disclosure ด้านล่างขึ้นใต้ Profile Header ก่อนวิธีกรอก/Tabs และแสดงทุกแท็บ. ใช้ข้อมูล/Placeholder/Avatar control และ image editor/upload เดิม; Card ย่อได้บนมือถือ ปุ่มเปลี่ยนรูปเห็นได้ และปุ่มเปิด Modal เป็นคำสั่งรอง.

แก้เฉพาะ HTML/CSS ใน Profile และเอกสาร; Source นอก Profile/JS/API/Backend/Database/Sidebar/Header/เมนูอื่นคงเดิม. Original IDs, 4+2 tabs, file inputs และ Workflow เดิมครบตาม static contracts. ผลใหม่ Frontend focused22/22 + syntax/HTML/CSS scope checks + Build153 modules PASS; ไม่ใช่ rendered Visual PASS.

ไฟล์แนบที่ได้รับมีเฉพาะข้อความ ไม่มีภาพ Mockup ให้เทียบ. **NEXT TASK: รับภาพอ้างอิงหรือพาธภาพ แล้วทำส่วน Match Reference ต่อก่อนตรวจรับใน Chrome** ที่ 1280×800/768×1024/390×844/320×568. Chrome headless ยังปิดก่อน DevTools; real upload/focus/overflow/visual acceptance ยังไม่ตรวจ. รายละเอียดไฟล์/Baseline/checklist อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md).

## ประวัติ — Student Profile UX/UI Refinement — 5 พฤศจิกายน 2026

**IMPLEMENTED / FOCUSED SYNTHETIC + STATIC + BUILD PASS / BROWSER NOT VERIFIED.** Profile ใช้ Header และวิธีกรอกเอง/PDF แบบกระชับ เปิดแล้วเริ่มกรอก inline ได้; คง 4 Main tabs + 2 Modal tabs และแสดงทางลัดเฉพาะหัวข้อย่อยของแท็บปัจจุบัน. สรุปข้อมูลเดิม/รูปโปรไฟล์/ทางเข้า Modal เปิดดูได้ในหัวข้อพับเก็บ.

- ปุ่มหลัก “บันทึกประวัติ” จุดเดียวท้ายฟอร์ม พร้อมลิงก์ข้ามจาก Header. Reload/Discard อยู่ในตัวเลือกเพิ่มเติม; Retry เฉพาะ load failure และ Review เฉพาะ revision conflict. Save bar อยู่ใน document flow. ไม่มี autosave; รักษา Draft/If-Match/owner/late response และ confirmation เดิม.
- เพื่อนสนิทหลาย Card ใช้ fields/URL/privacy เดิม; ยืนยันลบเป็น Draft และ Undo คืนได้ทันทีจน Save. PDF Preview/Mapping/Confirm รูป Resume และเอกสารยังบันทึกแยกตาม Lifecycle/API เดิม.
- ผลตรวจใหม่: Frontend Profile14 + regression8 = **22/22**, Backend Profile **12/12** แบบ synthetic/in-memory (ไม่มี DB writes), syntax/static DOM contracts และ Build **153 modules PASS**. รันจาก root: `node --test --test-isolation=none frontend/test/studentProfileContacts.test.js frontend/test/phase1.test.js` และ `node --test --test-isolation=none backend/test/studentProfileContacts.test.js`; build จาก frontend ด้วย `npm.cmd run build -- --configLoader native`.
- รอบนี้แก้เฉพาะ Profile frontend/test และเอกสาร; ไม่เปลี่ยน Database/Backend/API/Auth/Theme/Font/โมดูลอื่น. รายละเอียดไฟล์/Git Baseline/Workflow ใน [Current Handoff](HANDOFF_fitm-intern.md).

**NEXT TASK: Manual Chrome acceptance 1280×800 / 768×1024 / 390×844 / 320×568 ตาม Handoff.** Chrome headless ปิดก่อน DevTools; ยังไม่ยืนยัน rendered UX/overflow/keyboard/focus/real-account save และ PDF/ไฟล์ E2E. ไม่อ้างผล PostgreSQL รอบก่อนเป็นผล UX ใหม่ และไม่เริ่มโมดูลถัดไปเอง.

## ประวัติ — Student Profile Database Finalization — 5 พฤศจิกายน 2026

**DEVELOPMENT SCHEMA READY / BACKUP-RESTORE PASS / REAL POSTGRESQL + ISOLATED HTTP API PASS / BROWSER NOT VERIFIED.** เพิ่มSchemaจริงเฉพาะDevelopment `intern_system.public` PostgreSQL16.15 หลังPreflight/Backup/Restoreผ่านแล้ว: `student_profiles.student_line_id varchar(100)`, `student_facebook varchar(500)` nullable และตารางOne-to-Many `student_close_friends` พร้อมUUID/ownerFK/timestamps/index/CHECKตามModels. ไม่เพิ่ม4single-friend columnsและไม่พบlegacy friend columnsที่ต้องbackfill.

- Backupใหม่custom183,292bytes เก็บในprivateGit-ignored directory พร้อมWindows ACLจำกัด; pg_dump/pg_restore16.15. ทดลองRestoreฐานแยกสำเร็จ ข้อมูล46ตารางตรงก่อนDDL. Archive SHA-256/path/metadataอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md); ห้ามเผยBackupcontents.
- ใช้additiveDDL5statementsภายใต้transaction/locks/timeoutsและตรวจModels/Integrity+preservationก่อนcommit. ตาราง46→47,columns541→553,constraints247→250,indexes119→121,triggers15เท่าเดิม. students7/profiles6/files13คงเดิม;ข้อมูลและSchema objectsเดิมครบ,Social columnsใหม่ยังNULLทุกแถว,ตารางเพื่อน0แถว. ไม่แก้บัญชีจริง/.env/credentials/Compose/Volumes และไม่ใช้init/reset/sync/seed.
- **PASS15actual integration cases (Node16/16testnodes)**: isolatedPostgreSQL+actualExpress/JWT/Owner API,CRUD/read-back/multiple/optional,invalidURL/FK/PK/CHECK,ownerisolation,concurrentIf-Match409,atomicrollback,omitted-listpreservation,privateprojectionsและFrontendAPIadapterต่อHTTPจริง. ใช้syntheticaccountsในฐานRestoreเท่านั้น;cleanupครบและลบฐานทดสอบหลังตรวจlive/cloneSchemaและfull-rowfingerprintsตรงทั้ง47ตาราง. ผลนี้ไม่ใช่BrowserE2Eหรือreal-accountacceptanceบนlive.
- FreshfocusedProfiletests12/13และPhase1/1.5regression17/8PASS;build153modulesPASSด้วย `npm.cmd run build -- --configLoader native`. Livehealth200/anonymousprotectedAPI401/StudentHTML200. **ไม่มีFrontend/UI/Layout/Navigation/Theme/Font/Tabsเปลี่ยนรอบนี้**;รักษางานProfile/Draft/PDF/Resume/Auth/RBACและโมดูลเดิมทั้งหมด.

เพิ่ม `backend/src/db/studentProfileDevelopment.js` เป็นexplicitguardedoperationhelper (ไม่เรียกจากstartup/ไม่ใช่migrationrunner), `backend/test/studentProfilePostgres.test.js` เป็นopt-inisolatedtest. ทดสอบนี้defaultSKIPโดยไม่เปิดDB;ต้องมีฐานRestoreที่อนุมัติและชื่อตรงguardก่อนเปิด FITM_PROFILE_POSTGRES_TESTS/FITM_PROFILE_TEST_DATABASE เฉพาะtestprocess. ฐานชั่วคราวรอบนี้ถูกลบแล้ว ไม่สร้าง/seedใหม่อัตโนมัติ.

**NEXT TASK ของรอบ Database (ประวัติ): Student Profile UX/UI Refinement — ดำเนินการแล้วตามสถานะปัจจุบันด้านบน.** ManualChromeAcceptance1280/768/390/320/Draft/Save/Undo/409/PDFอยู่ในHandoff. Browser/Provider/realaccounts/OCR/ProductionยังNOT VERIFIED;ไม่แก้BrowserEnvironmentหรือChromeprofileรอบนี้.

## ประวัติ — Unified Student Profile / Multiple Close Friends — 5 พฤศจิกายน 2026 (สถานะSchemaแทนที่โดยผลด้านบน)

**IMPLEMENTED SOURCE / FOCUSED SYNTHETIC PASS / LIVE SCHEMA PENDING APPROVAL / BROWSER NOT VERIFIED / POSTGRESQL PERSISTENCE NOT VERIFIED.** งานนี้แทน single-friend columns และการบันทึกทีละหมวดของ Part1 เฉพาะ Profile; ไม่อนุมัติโมดูลถัดไปหรือ DB writes.

- กรอก Profile inline ต่อเนื่องพร้อม Section Navigation และปุ่มบันทึก Aggregate หลักครั้งเดียว, validation/focus/dirty state/review/discard/Draft/If-Match เดิม. รักษา 4 แท็บหลัก +2 Modal tabs; Modal mirror Draft เดียวกับ inline. รูป/Resume/private documents/PDF Import ยังบันทึกตาม Lifecycle/API แยกเดิมและระบุขอบเขตบน Toolbar.
- เพื่อนสนิทหลายคนอยู่ใน `student_close_friends` ผ่าน Sequelize hasMany/owner FK/UUID/index/CHECK; nickname/full_name/phone/line_id/facebook_url optional. เพิ่ม/แก้/ยืนยันลบ/Undo เป็น Draft จนกด Save. Omitted collection ไม่ลบเดิม; transaction/revision/owner checks ใช้ชุดเดิม. ชื่อเล่น (หรือชื่อจริงเมื่อไม่มีชื่อเล่น) เปิด HTTPS Facebook ในแท็บใหม่เฉพาะ exact allowed hosts พร้อม noopener noreferrer; ไม่มี URL เป็นข้อความปกติ ไม่ fetch Facebook.
- `student_profiles` เตรียมเพียง2nullable student social columns; ไม่มี single-friend columns ใน Schema Source ใหม่. API ตรวจ readiness และ block friend writes หากตารางไม่ครบหรือพบ legacy friend columns; ไม่ DROP/ย้ายข้อมูลอัตโนมัติ. Profile เดิมยังใช้ได้โดยไม่ส่งส่วน pending. DDL Preview/แผนรักษาข้อมูลเดิม/ข้อจำกัดอยู่ใน [Current Handoff](HANDOFF_fitm-intern.md); **ยังไม่เปลี่ยน PostgreSQL จริง** และห้ามใช้ init/reset/sync เปิดฟังก์ชัน.
- Owner GET aggregate เพิ่ม close_friends/readiness metadata; PATCH/PUT aggregate รับ explicit create/update/delete พร้อม If-Match และคืน ID receipts. Protected child routes `/api/student-profile/close_friends` ใช้ JWT/live Co-op owner guard เดิม. ไม่เพิ่ม public/Company/Mentor access/log payload/PDF export/NLP transfer. PDF mapping/commit จำกัด relationเดิมโดยชัดแจ้ง.

**ผลใหม่:** Profile Backend12/Frontend13 PASS (in-memory transactions/DOM/API substitutes), focused Phase1/1.5 regression17/8 PASS. Build153modules PASS ด้วย `npm.cmd run build -- --configLoader native`; default loaderติด spawn EPERM/oxide config bundling. HTTP health/delivery200; Chrome probeปิดก่อนDevTools จึงยังไม่มี rendered1280/768/390/320/keyboard/real Browser/PDF acceptance. SQL generation PASS ไม่ใช่ SQL execution หรือ PostgreSQL persistence/concurrency. ไม่เปลี่ยน flags/config/dependencies/accounts/.env ไม่ Commit/Push.

รัน focused tests จาก root: `node backend/test/studentProfileContacts.test.js`, `node frontend/test/studentProfileContacts.test.js`; รายชื่อไฟล์19ไฟล์/Schema Preview/API/ข้อจำกัดและNEXT TASKอยู่ใน Handoff หลัก.

## ประวัติ — Phase 2 Part 1: Student Profile — 4 พฤศจิกายน 2026 (แทนที่เฉพาะ Profile โดยสถานะด้านบน)

**SOURCE IMPLEMENTED / SYNTHETIC TESTS PASS / LIVE SCHEMA PENDING APPROVAL / BROWSER NOT VERIFIED.** ผู้ใช้อนุญาตเริ่มเฉพาะ Student Profile Enhancement แล้ว แทนที่สถานะ `PHASE 2 NOT STARTED` เฉพาะงาน Part 1 นี้; ขอบเขต ทก.01/แผนโมดูลอื่นยังรอการหารือ ไม่เริ่มงานถัดไปเอง.

- เพิ่ม LINE ID/Facebook นักศึกษา และชื่อ-นามสกุล/โทรศัพท์/LINE ID/Facebook เพื่อนสนิทในแท็บติดต่อเดิม ไม่เพิ่มแท็บ; ทุกช่องเป็น optional มีข้อความแจ้งการใช้ข้อมูลและแนะนำแจ้งเจ้าของข้อมูลก่อนบันทึก.
- ใช้ Owner API `/api/student-profile/me` เดิม, allowlist/validation, Draft/Save/Retry, Revision/If-Match และ Shared Feedback. เพิ่มสรุป Class Advisor/Project Advisor ใน Profile โดยใช้ความสัมพันธ์และคำขอเดิม แสดง pending/confirmed/rejected/empty/error แยกกัน ไม่ assign หรือเปลี่ยน approval flow.
- เตรียม **6 nullable columns ใน `student_profiles` เฉพาะ Source/Model definitions**; **ยังไม่เปลี่ยน DB จริง**. Owner API ตรวจ column metadata: ถ้ายังไม่ครบ จะอ่าน/บันทึก Profile เดิมได้ แต่ UI ปิดบันทึกสองหมวดใหม่ และ Backend ตอบ `503 PROFILE_CONTACTS_SCHEMA_PENDING` สำหรับการเขียนฟิลด์ใหม่. หลังได้รับอนุญาตต้องตรวจ target/ข้อมูลเดิม/backup และใช้ additive DDL เฉพาะรายการใน [Current Handoff](HANDOFF_fitm-intern.md); ห้ามใช้ init/reset/sync เพื่อเปิดฟังก์ชัน.
- ฟิลด์ใหม่ excluded จาก legacy/default Model projections และ PDF Import mapping/commit; ไม่ส่งข้อมูลที่บันทึกไป NLP ไม่เพิ่ม public API/log/audit payload/export. รักษา **4 แท็บหลักและ 2 แท็บใน Modal แก้ไขตาม Source จริง** (ข้อความ 5 Tabs ในประวัติคือ document drift), PDF preview/mapping/confirm, Co-op Only/Auth/session, Advisor relationships, Noto Sans Thai ของเว็บและ TH Sarabun New ของเอกสารเดิม.

**ผลตรวจที่รันใหม่:** Contact Backend **7 PASS**, Frontend **6 PASS**; focused Phase1/1.5 regression **17/8 PASS**; syntax **12 JS PASS**; Frontend build **153 modules PASS**. ใช้ actual services/controllers/JWT/Sequelize definitions กับ in-memory persistence และ DOM/API substitutes; ไม่ใช่ PostgreSQL/Provider/Browser E2E. PDF ตรวจ legacy mapping, preview และ privacy guards แบบ synthetic ไม่ได้ยืนยัน OCR/ไฟล์จริง. Responsive CSS เดิมถูกใช้ต่อ; rendered mobile/desktop/keyboard **BROWSER NOT VERIFIED**. ไม่ query/write DB จริง ไม่เปิด flags/restart/provision/commit/push. รายละเอียดไฟล์/DDL/ข้อจำกัดและงานรออนุญาตอยู่ใน Handoff.

รัน focused tests จาก repository root: `node backend/test/studentProfileContacts.test.js` และ `node frontend/test/studentProfileContacts.test.js`.

## ประวัติ — Full Source Audit & Documentation Sync — 4 พฤศจิกายน 2026 ก่อน Phase 2 Part 1

**READ-ONLY SOURCE AUDIT + DOCUMENTATION UPDATE ONLY.** รอบนี้แก้เฉพาะ README/Handoff ไม่แก้ Application/Tests/Database/Config และไม่รัน Tests/Build/Provider Login. Phase 1 และ Phase 1.5 มี implementation อยู่ใน Source; ยังไม่ใช่ Production Ready. ขอบเขต Student คือ **Co-op Only — Option A**: ปิดสิทธิ์ `internship` แต่เก็บข้อมูล/Schema/Shared Code รวม `/api/internship-logs` และ `internship_*` ที่ Co-op ใช้จริง.

**ขอบเขตปริญญานิพนธ์กำลังเปลี่ยน:** ทก.01 ฉบับเก่าเป็น requirement reference ตามวันที่ ไม่ใช่ข้อกำหนดล่าสุดทั้งหมด. ไม่แก้ ทก.01 ไม่เพิ่ม/ตัด Feature และไม่อนุมัติ Roadmap แทนผู้ใช้. สถานะถัดไปคือ **WAITING FOR UPDATED ทก.01 REQUIREMENTS / PHASE 2 NOT STARTED / DEVELOPMENT PLAN PENDING USER DISCUSSION** ซึ่งแทนที่ข้อความรอเริ่ม Phase 2/แผนพัฒนาอัตโนมัติในประวัติ.

### Evidence และสถานะการตรวจ

| ชนิดหลักฐาน | ผลและขอบเขต |
| --- | --- |
| VERIFIED FROM SOURCE | Inventory ทุกกลุ่มใน Repository, เชื่อม UI handlers → API clients → routes/controllers/services → Models, guards, NLP และ infrastructure; static references ไม่พบ literal relative JS imports ที่ปลายทางหาย |
| Static syntax รอบนี้ | JavaScript `node --check` 248 ไฟล์, Python AST 32 ไฟล์, PowerShell parser 4 ไฟล์ ผ่าน; ไม่ execute application modules หรือสร้าง Python bytecode |
| VERIFIED FROM LIVE READ-ONLY QUERY | PostgreSQL 16.15, `intern_system.public`, read-only transaction; snapshot **2026-11-04 20:16:38 Asia/Bangkok** ด้านล่าง; connection ปิดแล้ว |
| Live anonymous health/config GET | Backend `/`, `/health/db`, Frontend Login, NLP `/health` ตอบ 200; Google config enabled/linking/onboarding=true; ไม่เปลี่ยน flags และไม่เรียก challenge/login |
| HISTORICAL EVIDENCE | Phase 1.5 Backend 17/Frontend 8 tests และ build 152 modules จากเวลา 19:33; Console 29 tests จากประวัติเดิม ไม่รันซ้ำใน Audit นี้ |
| VERIFIED FROM TEST EXECUTION รอบนี้ | ไม่มี — ไม่รัน tests/build ที่สร้างไฟล์หรืออาจมี side effects |
| NOT VERIFIED | Real-account/Provider/SMTP, authenticated writes, PostgreSQL concurrency, storage bytes/PDF/OCR/NLP functional integration, Browser/responsive/keyboard และ Production/Staging; Developer Console ไม่ตอบ Local probe รอบนี้ ไม่ restart เพื่อสร้างผลผ่าน |

### Database / Test Data Snapshot

ค่าต่อไปนี้เป็น **Query จริงเวลา 20:16:38** ไม่ใช่ค่าคงที่หรือจำนวน Real-time หลังจากนั้น:

| รายการ | จำนวน |
| --- | ---: |
| Public tables / Actor accounts | 46 / 32 |
| Student รวม / Co-op / Internship | 7 / 5 / 2 |
| Teacher รวม Head / Head membership | 23 / 1 |
| Department Staff | 2 |
| Active Teacher-linked Admin grants / Standalone Admin | 1 / 0 |
| Google identity mappings | 1 |
| Co-op ที่ยังไม่มี Class Advisor | 2 |
| Company / Jobs / Mentor / Cooperative Requests | 0 / 0 / 0 / 0 |
| Daily Logs / Supervision Appointments / Project / Company Evaluation | 0 / 0 / 0 / 0 |

Head/Admin เป็น membership บน Teacher เดิม ไม่เพิ่มผู้ใช้ซ้ำ. 32 คือ Actor accounts ไม่ใช่การรับรองจำนวนบุคคลจริงที่แตกต่างกันทั้งหมด; Mentor/Company records ไม่ใช่ Website Login accounts โดยอัตโนมัติ. รายละเอียด audit ก่อนหน้าเวลา 19:42–19:50 เป็น historical snapshot: Models/aggregate tables 46/46 ตรงกับ DB, FKs 79, Unique constraints16, indexes119/invalid0, columns541; FK definitions68 และชื่อ integrity constraints113/functions12/triggers15 พบครบ. รอบนี้ไม่ได้ทำ full DDL-body comparison ใหม่. CHECK `coop_reviews_reason_check`/`coop_reviews_transition_check` ยังเป็น NOT VALID สองรายการตาม Source definition ไม่ใช่ตารางหาย; ไม่สั่ง repair/validate.

### Current Roles / Features

สถานะต่อไปนี้เป็น **Implementation ตาม Source**. IMPLEMENTED หมายถึงชั้นที่ระบุเชื่อมกันแล้ว ไม่ใช่ E2E PASS; PARTIAL/MOCKUP/NOT IMPLEMENTED ไม่ใช่คำตัดสินว่าจะเพิ่มหรือตัดออกจาก ทก.01 ใหม่. Existing tests หลักอยู่ที่ [Backend Phase 1](backend/test/phase1.test.js), [Frontend Phase 1](frontend/test/phase1.test.js) และ focused Account/Admin/Console suites; coverage ไม่ครอบคลุมทุก business workflow.

| Role / Feature | UI / Handler / API / Backend / DB | Tests ที่มี / Status / สิ่งที่ยังขาด |
| --- | --- | --- |
| Student Register/Login/Google/Dashboard | ครบ; live Co-op eligibility | Focused auth/session/router tests; IMPLEMENTED; real accounts/Provider NOT VERIFIED |
| Student Overview | ครบ; existing owner request API | Binding/error/retry/stale response tests; IMPLEMENTED; data เป็น request snapshot ไม่ใช่ official placement |
| Profile/addresses/education/training/skills/documents | ครบ; aggregate/revision/private files | Fixture/guard coverage บางส่วน; IMPLEMENTED; acknowledgement/signature/national-ID policy ยังรอ ไม่ใช่รับรองสำเนา |
| Profile PDF Import / Resume Upload | ครบ; preview/review/commit + text/OCR services | Guard/fixture บางส่วน; IMPLEMENTED; real PDF/OCR/Storage E2E ยังไม่รับรอง |
| Skills/Resume Job Matching | ครบ; Express → FastAPI | Expired-job regression; IMPLEMENTED; DB ไม่มี Jobs/Resume สำหรับ live matching |
| Company Search / Cooperative Application / Status | ครบ; owner/Co-op guards | Request owner/expiry/route tests; IMPLEMENTED ตาม review/cancel flow; lifecycle หลัง approval ยังไม่รับรองครบ |
| Student documents / official issuance | Staff UI/API/DB มี; Student download flow ไม่ครบ | PARTIAL; HTML development letters ไม่ใช่ official PDF/issuance |
| Project Advisor / Topic / Book / Poster | ครบ; request → Teacher acceptance | Route guards; IMPLEMENTED; confirmed-advisor replacement มีข้อจำกัดเดิม |
| Mentor CRUD/Verification | ครบ; owner + public capability guards | Race/rotation/expiry/rollback tests; IMPLEMENTED; SMTP/DB race จริง NOT VERIFIED |
| Daily Logs / Weekly Review | ครบ; Co-op/approved period/verified Mentor | Capability/guard บางส่วน; PARTIAL สำหรับ compiled logbook/numeric rubric |
| Student/Teacher Supervision1–2/results/images | ครบ; Project Advisor scope | Guard coverage บางส่วน; IMPLEMENTED เชิงบรรยาย; official report/numeric grading ยังขาด |
| Student Company Evaluation | ครบ; five-score feedback | Route coverage; IMPLEMENTED เป็น Student feedback ไม่ใช่ Academic Assessment ของ Teacher |
| Student Account | ดูข้อมูล/Google linking เชื่อมแล้ว | PARTIAL สำหรับ recovery/password workflows; Remember Me/Logout/cross-tab/drafts คงเดิม |
| Student Transfer / Calendar | Transfer มี handler แจ้งยังไม่เชื่อม; Calendar API มีแต่ panel/menu hidden | MOCKUP / PARTIAL ตามลำดับ; ไม่เปิดหรือพัฒนาต่อเอง |
| Teacher Class Advisor / Project Advisor | approval และ accept/reject UI/API/DB ครบ | IMPLEMENTED; ไม่มี requests/relations จริงสำหรับรับรอง E2E |
| Teacher Directory / Account / Assessment / Documents | มี scoped supervision student list และบัญชีอ่านอย่างเดียว | PARTIAL; ไม่ใช่ full directory, academic grading หรือ official documents ทั้งระบบ |
| Head Approval / Teacher Management / Advisor | Approval UI/API ครบ; Teacher list/update มีเฉพาะ Backend | IMPLEMENTED approval / PARTIAL management UI; direct advisor assignment ตอบ 409 โดยตั้งใจ ใช้ Student request/Teacher acceptance |
| Staff Tracking/Cancel/Documents/Company Response/Calendar | UI/API/Service/DB เชื่อมแล้ว | IMPLEMENTED ตามขอบเขต/เอกสาร PARTIAL; ไม่มี current data และ real acceptance |
| Staff Job Publication / Company-Teacher Management / Exam-Scores | Publish/reject API มีแต่ไม่พบ UI caller; modules อื่นไม่ครบ | PARTIAL publication; NOT IMPLEMENTED สำหรับ full management/examination/academic scores; calendar presentation ไม่ใช่ระบบสอบ |
| Mentor Verification/Weekly Review/Appointment | Capability UI/API/DB ครบ ไม่มี Website Password Login | IMPLEMENTED; appointment identity confirmation ไม่ใช่ attendance; numeric student evaluation ยังไม่ครบ |
| Company Recruitment/Email Verification/Owner Portal | Public submission/captcha/email capability มี | IMPLEMENTED submission; publication ต้อง Staff; NOT IMPLEMENTED full Company owner portal |
| Super Admin Accounts/Controls/Permissions/Settings/Audit | UI/API/DB ครบ; Teacher-linked grant | Focused suites; IMPLEMENTED Development-only; fresh password-bound grant/permission checks, ไม่เปิด Google promotion หรือ arbitrary role/Head/Advisor reassignment |
| Homepage Jobs/Search/Filters/Chat | Handler มีแต่ mock arrays/logging/static delayed reply | MOCKUP; ไม่ใช่ Student Matching API หรือ NLP Chatbot integration |

### NLP / Chatbot ที่มีจริง

- Thai/English normalization, dictionary tokenization ผ่าน PyThaiNLP `newmm` และ stopwords; TF-IDF + cosine similarity ใน `nlp-service/app/nlp/matching/`. ไม่มี Sentence Embedding/LLM/vector database implementation ที่พบ.
- Current Dashboard เลือก skills หรือ resume แยกกัน → `/api/job-matches/me?source=...` → NLP `/api/v1/job-matches`. `job_matching_service.py` มีทางเลือกผสมคะแนน profile65%/resume35% เมื่อส่งสองข้อความ; ไม่ใช่การกล่าวว่าทุกปุ่ม UI ใช้ weighted scoring. `/api/v1/resume-matching` ยังมีเป็น API เดิม แต่ไม่พบ current application caller.
- Candidate skills ใช้ `Student.major`/`profile.related_skills`; structured `student_skills` เป็นอีกส่วนใน Profile ไม่พบการนำ child records มารวมตรงใน matching controller ต้องยืนยัน semantics กับ requirements ใหม่.
- Resume ใช้ `pdf-parse` ก่อน OCR fallback ผ่าน PyMuPDF/Tesseract tha+eng; Profile PDF ใช้ AcroForm/text/layout/regex และ OCR ตามกรณี มี worker/time/size budgets. เป็น extraction ตามกฎ ไม่ใช่ trained generic NER. OCR scan/รูปแบบเอกสารหลากหลายยังมีข้อจำกัด.
- FAQ service มี TF-IDF + Logistic Regression, train ตอน startup, confidence threshold/fallback และ dataset **7 intents /31 examples**. NLP API `/api/v1/chat` มี แต่ Homepage ยังไม่ได้เรียก และยังไม่มี authenticated document-status chatbot ที่อ่าน DB ตาม owner.

### Findings / Technical Debt

| ระดับ / ประเภท | หลักฐาน / ผลกระทบ |
| --- | --- |
| High / Potential workflow risk | `coopRequest.controller.js:293–335` ไม่บังคับ Class Advisor ก่อนตั้ง advisor_review; Teacher review ต้องเป็น class advisor (`roleWorkflow.service.js:97`). DB มี Co-op ไม่มี advisor2 จึงเสี่ยงคำร้องไม่มีผู้พิจารณา; ไม่สร้างคำร้องเพื่อทดลอง ต้องยืนยัน prerequisite policy ก่อนแก้ |
| Medium / Confirmed integration gaps | Head management มี API แต่ไม่มี UI caller, Staff job publish/reject เช่นกัน (`roleWorkflow.routes.js:75–84`); Homepage/Transfer mock path ยืนยันจาก handlers ไม่ใช่ตัดสินจาก TODO |
| Medium / Potential operational risk | NLP endpoints ไม่มี Application JWT layer ของตัวเอง; Compose bind loopback แต่ต้องทบทวน boundary ก่อน Production. Resume OCR ขาด overall worker/pixel/time budgets แบบ Profile PDF; Matching รับ jobs list/fit TF-IDF โดยไม่มี count cap ที่พบ ไม่ได้ load-test หรือยืนยัน DoS |
| Medium / Potential diagnostic exposure | `/health/db` ส่ง raw `error.message` เมื่อผิดพลาด (`app.js:57`); health รอบนี้ 200 จึงไม่ทดสอบ failure path |
| Medium / Coverage / deployment debt | Suites เดิมถูกลบ, ไม่มี full business regression ปัจจุบัน; Dockerfiles ใช้ development servers/npm install และ image tags ไม่ใช่ immutable deployment; ไม่มี Production security/rollback acceptance |
| Low / Source/document drift | Comment `roleWorkflow.service.js:86` ว่า Student ไม่มี department ล้าสมัย แต่ scope จริงยังอิง class advisor ตาม policy; migration019/018 messages และ old counts อยู่ใน historical references ไม่ใช่คำสั่งปัจจุบัน |

ไม่พบ Critical bug ที่ยืนยันเพิ่มจากขอบเขต Audit นี้ ไม่ใช่การรับรองว่าไม่มีช่องโหว่. Duplicate legacy JWT issuance ยังอยู่เพื่อ compatibility แต่ Student eligibility รวมศูนย์แล้ว. ไม่พบ Backend cron/queue worker สำหรับ expiry; job availability ตรวจเวลา request ตาม Phase1. Student/role state-machine ที่ยังไม่ครบ, logbook, academic rubrics, transfer, documents และ scope changes เป็นรายการรอหารือ ทก.01 ไม่ใช่งานที่ได้รับอนุมัติ.

### Infrastructure / Setup Boundary

Vite multipage มี **16 build entries** จาก `frontend/vite.config.js`; Frontend มี 17 HTML รวม diagnostic และ Console มีอีก 1 HTML. API clients ใช้ Axios และ role/session adapters. Shared feedback มี modal/toast/loading, ARIA, focus/Escape และ CSS breakpoints/typography tokens แต่ static source ไม่ยืนยัน rendered responsive/accessibility. Backend เป็น Express/Sequelize/JWT, private storage และ Nodemailer; ใช้ transactions/row locks/revision guards ใน modules ที่ระบุ ไม่มี global jobs runner ที่พบ.

Compose เป็น Development: PostgreSQL16, pgAdmin, Backend Node20/nodemon, Frontend Node22/Vite, NLP Python3.11/Uvicorn reload; ports 5432/5050/5000/5173/8000 bind127.0.0.1. NLP `.env` ยังไม่ส่ง/mount เข้า Compose จึงไม่รับค่าจาก Console Save โดยอัตโนมัติ. Backend/Frontend env_file มี precedence ตอน recreate; ไม่เปลี่ยน environment เพื่อ Audit.

Developer Console Source มี loopback/Host-Origin guards, Root แยกจาก DB, scrypt, HttpOnly/SameSite/CSRF/session expiry, masking/reauthentication, AES-GCM backups นอก Git, permission/link checks, preview/version/conflict และ atomic replace. Backup key อยู่ใน private Root store จึงต้องรักษา OS permissions; ไม่ใช่ Application Super Admin. ไม่มีการลอง Save/Restore/Login จริงรอบนี้.

`deploy.sh` ปัจจุบัน **ไม่รัน Migration/Init/Reset** แต่ยังเป็น mutating deployment: git pull, build/up/recreate, renew anonymous volumes และ health/model-projection checks. ห้ามใช้เป็น read-only probe; ไม่ได้รัน. Named DB/Storage volumes ต้องคงไว้; current Source / health ไม่ยืนยัน Production/MFA/HTTPS/backup restore/operational readiness. คู่มือ Setup ที่ยังใช้ได้อยู่ด้านล่าง; คำสั่ง reset/init/provision เป็นคำสั่งมีผลต่อข้อมูล ต้องอนุญาตเฉพาะงาน ห้ามรันตาม historical audit.

รายละเอียดต่อเนื่อง: [Current Handoff](HANDOFF_fitm-intern.md). ก่อน Phase2 ต้องรับ ทก.01 ใหม่และหารือ actor workflows, templates/rubrics, advisor prerequisites, department/data scopes, integration/test data และ acceptance; **ยังไม่มีแผนพัฒนาที่อนุมัติ**.

<details>
<summary>ประวัติ Phase 1.5 — 4 พฤศจิกายน 2026 เวลา19:33; ผล tests/build ด้านล่างไม่ได้รันใหม่ใน Full Audit</summary>

## สถานะงานล่าสุด — Phase 1.5: Co-op Only — 4 พฤศจิกายน 2026

**Option A — Disable Internship: IMPLEMENTED / FOCUSED SYNTHETIC PASS / REAL E2E NOT VERIFIED.** รองรับ Student เฉพาะ `track=co_op`. บัญชี `internship` ถูกปฏิเสธจาก Unified/Legacy/Google Login ที่ออก Student session, Protected Student APIs แม้ถือ JWT เดิมที่ยังไม่หมดอายุ และ Student Dashboard. Backend ใช้ eligibility กลางกับ live Student record ไม่เชื่อ track จาก JWT/Client. การตรวจหลาย Actor ยังคง `409 AUTH_CONTEXT_AMBIGUOUS` ก่อนพิจารณา eligibility ไม่เลือกบัญชีอื่นแทน Internship.

เก็บ Student Internship, historical data, Schema/ENUM ทั้งสองค่า และ Shared Code ไว้ทั้งหมด; ไม่แปลง track ไม่ลบตาราง ไม่เปลี่ยนคิว Teacher/Head/Staff หรือยอดบัญชี Admin. การปิดสิทธิ์ Student ไม่ได้ลบประวัติหรือเปลี่ยน account statistics. `internship_*` และ **`/api/internship-logs` ยังเป็นระบบ Daily Logs/Weekly Mentor Review ของ Co-op** ห้ามลบตามชื่อ.

| ส่วน | สถานะปัจจุบัน | หลักฐานและข้อจำกัด |
| --- | --- | --- |
| Student Auth / Dashboard | Co-op Only; Registration และ Google onboarding สร้าง `co_op` ตามเดิม | Actual controllers/services/JWT และ Dashboard functions กับ synthetic Models/DOM; real accounts/Provider ยัง NOT VERIFIED |
| Protected Student APIs | Profile/PDF, Resume/Matching, company search, requests, Mentor/Advisor, logs, supervision, project/book/poster, evaluation, calendar/account คงอยู่ | Actual routers 18 endpoints ผ่าน JWT middleware กับ substituted handlers/services; ไม่ใช่ functional E2E ของแต่ละโมดูล |
| Public Mentor Verification | อ่าน/แก้ไข/ยืนยันต้องมีเจ้าของ Co-op จาก DB; คง Mentor-first locks/rotation/expiry/rollback | Synthetic capability/concurrency tests; PostgreSQL concurrency และ SMTP จริงยัง NOT VERIFIED |
| Phase 1 Issues 2–4 | Mentor race, expired jobs และ Overview binding คงอยู่ | Focused backend/frontend regression ผ่าน; live workflow/browser ยัง NOT VERIFIED |
| Other Roles / Data | สิทธิ์, ownership/department/advisor scope, Company recruitment และข้อมูลเก่าคงเดิม | Teacher/Head/Staff password/Google sessions ผ่านแบบ synthetic; Super Admin eligibility ตรวจแบบ isolated; ไม่ Query/แก้ Database รอบนี้ |

ผลรอบนี้: Backend **17 PASS /0 FAIL /0 SKIP**, Frontend **8 PASS /0 FAIL /0 SKIP**, JavaScript syntax **10 ไฟล์ PASS**, UTF-8 และ `git diff --check` PASS; Frontend build ด้วย `--configLoader native` **152 modules PASS**. ผลเหล่านี้ไม่ใช่ Production Ready. ประวัติ Phase 1 Issue 1 ที่อนุญาต Internship ถูกแทนที่ด้วย Co-op Only; ไม่ย้อนเปิดสิทธิ์เพื่อให้ positive tests เก่าผ่าน. ดู [Handoff](HANDOFF_fitm-intern.md).

**NEXT TASK: Phase 2 — WAITING FOR USER APPROVAL.** งาน Real PostgreSQL/Browser/Google/SMTP acceptance ยังเหลือ; ไม่เริ่มหรือเปลี่ยน feature flags อัตโนมัติ.

</details>

<details>
<summary>ประวัติสถานะ 16–18 ตุลาคม 2026 — จำนวนบัญชีและผลตรวจเป็น snapshot เดิม ไม่ใช่ผลตรวจปัจจุบัน</summary>

## สถานะงานล่าสุด — 18 ตุลาคม 2026

ระบบ Student เป็นงานหลัก; Teacher/Head/Staff มี workflows รองรับบางส่วน **ยังไม่ถือว่าทั้งสามระบบพัฒนาเสร็จทั้งหมด**. Application `super_admin` รองรับ **Teacher หนึ่งบัญชีสองบทบาท** ผ่าน server-side grant ที่ผูก Teacher ID เดิม ไม่สร้าง Login/Email/Profile/Password ชุดที่สอง. Login ยังเข้า Teacher Dashboard ก่อน แล้วสลับเข้า Admin ได้ด้วย session เดียวเมื่อ Backend ยืนยันสิทธิ์จริง. ไม่มี Role Selector; Admin เปิดเฉพาะ `NODE_ENV=development` และ Production ปิดจนกว่าจะมี Strong Authentication/MFA. ไม่ใช้ Developer Console Root หรือ Google เพื่อยกระดับสิทธิ์.

Local PostgreSQL `127.0.0.1:5432 / intern_system.public` เตรียม4ตาราง Admin จากรอบก่อน และขยาย `super_admins` ให้เก็บ Teacher membership หลังสำรองใหม่/ตรวจ archive+DPAPI สำเร็จ. Student7/Teacher23 (รวม Head1)/Staff2 รวม32 คงเดิม. **Grant และ credential rotation จริงยัง WAITING FOR USER TERMINAL** สำหรับ ผศ.ดร.สุพาภรณ์ ซิ้มเจริญ ที่ตรวจพบเพียง1 Record; SQL/API assignment tests เป็น rollback-only ไม่ใช่การเปิดสิทธิ์จริง. ดู [Handoff](HANDOFF_fitm-intern.md); ข้อความวันที่16 ตุลาคมด้านล่างเป็น snapshot เก่า.

## สถานะปัจจุบันและขอบเขตหลักฐาน — 16 ตุลาคม 2026

อัปเดตเอกสารเท่านั้น (Asia/Bangkok); เทียบ Source เฉพาะส่วนที่เกี่ยวข้องและอ้างผลตรวจเดิมจาก [Handoff](HANDOFF_fitm-intern.md). **ไม่ได้รัน Tests/Build/Browser/HTTP/Database checks ใหม่ในรอบนี้**. ผล PASS ที่ระบุต่อไปเป็นผลเฉพาะขอบเขตในประวัติ ไม่ใช่ Production readiness หรือการรับรองสถานะระบบแบบ Real-time.

| ส่วน | Implementation / หลักฐานล่าสุด | ข้อจำกัด |
| --- | --- | --- |
| Unified Login | รองรับสี่บทบาท, Backend เลือก actor/role และ Shared Middleware ตรวจ live account; deleted-account checks PASS ตามขอบเขต Handoff | Server-side JWT revocation หลัง Logout/เปลี่ยน Password ยังไม่ครอบคลุมทุกกรณี |
| Google / Register | Google-only + mapping, Dashboard linking และ Website Register → JWT → Dashboard มี Source แล้ว | Real-account Register E2E และ Google Provider E2E ของ Flow ล่าสุด NOT TESTED |
| Development CORS | Shared explicit origin allowlist; focused config/controller/isolated/live HTTP checks PASS ในรอบก่อน | ไม่ใช่ Google Provider acceptance และไม่เพิ่ม dev origins อัตโนมัติใน Production |
| Developer Console | Tests 29/29 และ Chrome fixture UI/responsive PASS ในรอบก่อน; **ผู้ใช้รายงานว่าเริ่มใช้งานได้แล้ว** | การใช้งานจริงเป็น user report; real .env Save/Restore, Production/POSIX NOT TESTED โดยผู้พัฒนา |
| Database | หลักฐานล่าสุดจากรอบ Developer Console: 42 ตาราง / 1 record | ไม่ได้ query ซ้ำรอบนี้; 42 ตาราง / 0 records เป็น snapshot หลัง Cleanup เท่านั้น |

อ่าน [เทคโนโลยี](#ระบบและเทคโนโลยี), [Development setup](#development-environment), [Compose services](#บริการและผล-smoke-ล่าสุด), [Schema source](#โครงสร้างและแหล่งกำหนด-schema) และ [ข้อจำกัด](#ข้อจำกัดและงานต่อไป) ประกอบกับสรุปปัจจุบันด้านล่าง. บันทึกวันที่เก่าถูกเก็บเป็นประวัติ; หากขัดกันให้ยึด Source และข้อตกลงล่าสุดใน Handoff.

</details>

## Repository Structure

```text
frontend/          Vite multipage UI, API clients, session adapters, shared UI/fonts
backend/src/       Express routes/services, JWT/RBAC, Sequelize Models และ db initialization
nlp-service/       FastAPI, classical NLP, PDF/OCR และ data directories
dev-env-manager/   Developer Root Console บน host แยกจาก Compose/เว็บหลัก
docs/              Feature references และ historical acceptance/evidence
docker-compose.yml Development services/loopback port mappings
HANDOFF_fitm-intern.md Project continuity, evidence scopes และลำดับงานต่อไป
```

## Authentication Overview

หน้า Login หลักคือ `frontend/login.html` สำหรับ Student, Teacher, Department Head และ Department Staff ไม่มี Role Selector. Email/Password ส่ง `POST /api/auth/unified-login`; Backend พิสูจน์ credentials และสถานะจากบัญชีจริงก่อนคืน actor/role, Application JWT และ Dashboard URL ที่อนุญาต. Head ใช้ Teacher account กับ `is_department_head` และ department; ambiguous context ไม่มี safe default ยังคงปฏิเสธด้วย `409 AUTH_CONTEXT_AMBIGUOUS`. JWT, RBAC, Remember Me, Logout และ Draft Preservation คงเดิม.

Shared Authentication Middleware ตรวจ signature/expiry/claim shape แล้ว lookup live account ทุก protected request ที่ใช้ middleware นี้; deleted/missing account ถูกปฏิเสธ และสถานะ/บทบาทต้องยังอนุญาต. Deleted-account authorization **PASS เฉพาะ focused routes และหลักฐานที่ระบุใน Handoff** ไม่ใช่ JWT revocation coverage ทั้งระบบ. JWT ที่คัดลอกไปของบัญชียังมีสิทธิ์อาจใช้ได้จนหมดอายุหลัง Logout/เปลี่ยน Password ตามข้อจำกัดเดิม.

Student eligibility ปัจจุบันอนุญาตเฉพาะ live `track=co_op` และ workflow status ที่ระบบอนุญาต. Unified Login, Legacy `/api/auth/login`, Google Student session และ Shared JWT middleware ใช้ `authorizeActor` กลาง; Internship JWT เดิมจึงไม่ผ่าน Protected Student APIs. Dashboard `/src/student_coop/student_coop.html` ยังคงเดิม แต่รับเฉพาะ Co-op หลังตรวจ `/api/auth/me`; เมื่อถูกปฏิเสธล้าง session แล้วกลับ `/login.html`, network/5xx คง session และให้ Retry. Remember Me/cross-tab และ draft keys คงเดิม.

## Google OAuth Development Configuration

- CORS และ Google POST Origin Guard ใช้ `backend/src/config/allowedOrigins.js` ร่วมกัน: FRONTEND_URL เป็น explicit origin หลัก และเพิ่ม `http://localhost:5173`, `http://127.0.0.1:5173` เฉพาะ `NODE_ENV=development`. ไม่มี wildcard/สะท้อน Origin ทุกค่า; origin อื่นถูกปฏิเสธ และคง CORS credentials เดิม.
- Production/staging/unset environment ไม่เพิ่ม Development Origins อัตโนมัติ. Backend allowlist ไม่ตั้งค่า Google Cloud Authorized JavaScript Origins ให้เอง; Provider E2E ด้วยบัญชีจริงยัง **NOT TESTED**.
- Frontend อ่าน `/api/auth/google/config`; ต้องมีปุ่ม Google เสมอ และ disabled ไม่โหลด Provider/เรียก challenge/login. Google อยู่เหนือ Email/Password ตามดีไซน์ที่ตกลงไว้. ไม่ใส่ Secret ใน Frontend และไม่เปิด flags/เปลี่ยน domain/hosted-domain/identity policy เอง.
- Token verification, nonce, verified email/domain/hd และ secure subject mapping คงเดิม. Google-only registration ใช้ Student ID จาก `^s([0-9]{13})@email\.kmutnb\.ac\.th$`, สร้าง Student (`password_hash=NULL`) + mapping ภายใน transaction แล้วออก JWT; returning mapped account ใช้ identity เดิม. Development onboarding ยังต้องผ่าน flags และ local DB guard เดิม.
- บัญชีเว็บไซต์ Student เดิมที่ชน email/Student ID ต้อง Email/Password Login → Student Dashboard → จัดการบัญชี → เชื่อม Google; ยืนยัน ownership/รหัสผ่านปัจจุบันและ explicit confirmation. ไม่เชื่อมจากหน้า Login/Register และไม่ Auto-Link จาก email เพียงอย่างเดียว.
- ขั้นตอน Student ด้านบนใช้กับ Co-op เท่านั้น. Google auto และ legacy role=student ตรวจบัญชี mapped จริงก่อนออก JWT; Internship ไม่มีสิทธิ์ session/linking ผ่าน Dashboard. Onboarding ยังคง `co_op`/`pending`, flags/Development guard และ identity policy เดิม ไม่เปิด flags ใน Phase 1.5.

## Student Registration Flow

Website Register รับชื่อ/นามสกุล, university email และ Password/Confirm Password โดยไม่มีช่อง Student ID หรือ Track Selector; normalize email แล้ว Backend ดึงรหัส 13 หลักจาก `^s([0-9]{13})@email\.kmutnb\.ac\.th$` ด้วย helper ร่วมกับ Google และไม่รับ Student ID/track จาก Client. ตรวจ required fields, bounds, password/confirmation และ duplicate email/Student ID ใช้ bcrypt/unique constraints เดิม; รูปแบบ email ไม่ใช่การยืนยัน ownership/Google Verification. Backend สร้าง Student `co_op`/`pending` และ Application session ภายใน transaction แล้วตอบ 201 พร้อม JWT → Frontend ใช้ session adapter เข้า Student Dashboard โดยไม่ Login ซ้ำ (`remember:false`). หากออก JWT ไม่สำเร็จ transaction rollback.

มีปุ่มสมัครด้วย Google ใช้ Google flow ด้านบน; Google-only Co-op Student ไม่ต้องตั้ง Password และ Password Login ปฏิเสธ NULL hash อย่างปลอดภัย. Registration defaults ผ่าน synthetic controller tests ใน Phase 1.5; real-account persistence/Browser/Provider E2E ยัง NOT VERIFIED. งานปรับ Register เพิ่มเติมเป็น backlog ที่ต้องมอบหมายแยก ไม่ใช่งานถัดไปอัตโนมัติ.

## การเปิด Developer Console สำหรับจัดการ .env

`dev-env-manager/` ใช้ Node.js built-ins ไม่มี dependencies เพิ่มสำหรับ Console, bind เฉพาะ **http://127.0.0.1:5379/**. Root Authentication แยกจาก Unified Login/Database ไม่มี Root role ใน PostgreSQL หรือ RBAC ของเว็บหลัก. ผู้ใช้เคยรายงานว่าเริ่มใช้งาน Console ได้แล้ว; เป็น historical user report. Full Audit วันที่4 พ.ย. Local GETไม่ตอบจึงเป็น NOT VERIFIED ไม่ restart/bootstrap หรือเปิด Browser เพื่อสร้างผลผ่าน.

รองรับ Backend/Frontend/NLP `.env` ตาม allowlist ตายตัว, Search/Filter, Unsaved Changes, Change Preview, Validation, Save/Cancel, Secret Masking, encrypted Backup/Restore, Atomic Replace, Conflict Detection, Session Security, CSRF, Rate Limiting และ Restart Notification. ค่า Secret เดิมไม่ส่ง Browser; reauthentication ก่อน Save/Restore และ Backup เก็บนอก Git พร้อม OS permissions. ไม่สั่ง Docker/restart/Database operations และไม่เปิด Production. รายละเอียดความปลอดภัย/ข้อจำกัด conflict กับ external writers อยู่ใน [คู่มือ Console](dev-env-manager/README.md).

จาก Repository root ใน **CMD** (ไม่ใช่ PowerShell):

```cmd
cd dev-env-manager
set NODE_ENV=development
npm.cmd start
```

เปิด **http://127.0.0.1:5379/** ใช้ `127.0.0.1` ไม่ใช่ `localhost`. หากยังไม่เคยตั้ง Root Password ให้รันคำสั่งนี้ **เพียงครั้งแรก ก่อน `npm.cmd start`** หลังตั้ง `NODE_ENV=development` ใน directory เดียวกัน:

```cmd
npm.cmd run bootstrap
```

Root Login แยกจาก Website Login และ Application Super Admin. Bootstrap รับรหัสผ่าน Interactive แบบไม่แสดงขณะพิมพ์. หยุด Service ด้วย **Ctrl+C**. บางค่าต้อง Restart/recreate Service ที่เกี่ยวข้อง; Console ไม่ทำให้อัตโนมัติ และการบันทึก `nlp-service/.env` ยังไม่ทำให้ NLP Docker โหลดค่าทันทีตามข้อจำกัดด้านล่าง. ใช้เฉพาะ Local Development; ไม่บันทึก Password/Secrets ลง README. ดู [คู่มือ Developer Console](dev-env-manager/README.md). ผลเดิม **29/29 automated tests และ Chrome fixture Login/Save/Restore/Logout, responsive1280/768/390/320px PASS** เป็นหลักฐานเก่า ไม่ได้รันทดสอบ Console ซ้ำรอบนี้; Save/Restore `.env` จริงและ Production/POSIX ยัง NOT TESTED.

## Application Super Admin

**Business Gap Completion — 22 พฤศจิกายน 2026 (Source only):** Workspace เดิมเพิ่มช่องอ่านคำขอที่ปรึกษาโครงการ/ผลประเมินสถานประกอบการของนักศึกษา/ประกาศรับสมัคร/กิจกรรม/Catalog IT-INE พร้อม Search/Pagination และ Safe Projection; รายละเอียดหนังสือแสดง Revision/ผลตอบกลับ/เงื่อนไขส่งตัว และผลนิเทศแสดง Teacher author/Revision เดิม. ใช้ `accounts.read` + `overview.read` และตรวจ live Admin ก่อน/หลังอ่าน ไม่มี Role rewrite. Admin context ของ Role Workflow ถูกปฏิเสธเมื่อพยายามใช้เป็น Teacher/Staff. ไม่แก้ Dashboard/User Management/Role Management/Deletion/Responsive UI. Business writes ยังมี Blocker: CHECK/FK, Trigger ผูกผู้บันทึกผลนิเทศกับอาจารย์ในนัด, Program grants และนโยบาย Acceptance/การประเมิน; สอบจบ100% ยังไม่พบโมดูลใน Source ปัจจุบัน. Gap Matrix และข้อเสนอ Model/Integrity/Permission changes ที่ **ยังไม่ Apply** อยู่ใน [Current Handoff](HANDOFF_fitm-intern.md). **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.**

**Full Access / Account Management source update — 22 พฤศจิกายน 2026:** ขยายจากรอบ Read-only ตามคำสั่งใหม่. Workspace Switcher เปิดพื้นที่ Teacher / Project Advisor / Head / Staff / Chair โดยใช้ JWT และ Admin principal เดิม ไม่มี Impersonation/Role rewrite. การอ่านข้ามบทบาทต้องมี `accounts.read` และ `overview.read` ร่วมกัน; ใช้ Service เดิมอ่านคำร้อง/เอกสารโครงงาน/ไฟล์ที่ตรวจ revision และ path/หนังสือฉบับที่สร้างแล้ว พร้อมข้อมูลบริษัท บุคลากร โครงงาน และผลนิเทศ. CO-09 คง `topic-exams.manage`. **การอนุมัติ/ออกหนังสือ/บันทึกนิเทศในชื่อ Admin ยังไม่เสร็จ:** Actor CHECK/FK เดิมรองรับ Teacher/Head/Staff เท่านั้น; ข้อเสนอ Schema อยู่ใน Current Handoff ยังไม่ Apply.

หน้า Accounts เพิ่ม Student/Teacher/Staff ได้เมื่อมี `accounts.read` + `accounts.write` + `permissions.write`; ใช้ Model/Student Registration Validator และ Teacher Initial Credential/Forced Change เดิม ไม่สร้าง Application Session หรือ Auto-Link ให้บัญชีใหม่. Student แก้ได้เฉพาะชื่อไทยและเพิ่ม Profile Revision. Roles ใช้ Head flag / Teacher Admin membership เดิม; Membership ใหม่เริ่ม `permissions=[]` แล้วกำหนดผ่าน Permission Editor; ให้สิทธิ์ Admin ต้องยืนยันรหัสเจ้าของ Teacher ที่แข็งแรงและ Login ใหม่. ที่ปรึกษาชั้นเรียนแก้ได้เฉพาะไม่มีคำร้องใช้งาน; ที่ปรึกษาโครงการคง Student request + Teacher acceptance. ไม่มีการย้าย Fixed Actor Student/Teacher/Staff หรือสร้าง Dynamic RBAC ใหม่.

เพิ่ม API: `POST /api/admin/accounts/:type`, `PUT /api/admin/accounts/:type/:id/roles`, `GET /api/admin/accounts/:type/:id/deletion`, `DELETE /api/admin/accounts/:type/:id`, `GET /api/admin/workspaces/:workspace[/:module[/:id]]`, `GET /api/admin/workspace-files/:studentId/:kind/:id?revision=...`, `GET /api/admin/workspace-letters/:id/:type?version=...`. การลบใช้สิทธิ์ read+write+status+permissions.write พร้อม current password/Confirmation/identifier/If-Match; ตรวจ FK Catalog เทียบ Model, dependency counts, triggers และ Storage อีกครั้งใต้ Transaction/Locks. ลบเฉพาะ Actor ที่ไม่มีข้อมูลผูกพัน; ปฏิเสธบัญชีตนเอง/ผู้ดูแลคนสุดท้าย/ประวัติหรือไฟล์ที่ต้องเก็บ และเก็บ Audit/Revocation tombstone. ไม่มี Cascade, Purge, ลบไฟล์ หรือใช้ `deleteTwoStudents.sql`. บัญชีมีประวัติใช้การระงับเดิม.

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่รัน API/SQL/Tests/Build และไม่มีข้อมูลจริงถูกสร้าง แก้ หรือลบโดย Codex. [Super Admin Checklist ขยายเป็น 53 กรณี](docs/testing/SUPER_ADMIN_MANUAL_ACCEPTANCE_CHECKLIST.md) ยัง PENDING USER RESULTS. รายการ Read-only รอบก่อนด้านล่างเป็นประวัติและถูกข้อกำหนดใหม่แทนเฉพาะส่วนที่ขยายแล้ว; Login/Identity/Development-only และกฎทดสอบยังคงเดิม.

**UX/UI source update — 22 พฤศจิกายน 2026:** `/src/super_admin/super_admin.html` คง 7 เมนูเดิม ใช้ Sidebar 248px / Drawer ต่ำกว่า 1024px, Dashboard Grid, ตารางสิทธิ์บัญชีนี้ และโมดูลข้อมูลที่ตรวจสิทธิ์ก่อนเปิด. CO-09 ใช้ Widget เดิมโดยโหลดเมื่อเข้าเมนูข้อมูลและมี `topic-exams.manage`; ไม่ remount ร่างเมื่อเปลี่ยนเมนู. ไม่มีสิทธิ์ประธานสหกิจโดยอัตโนมัติ และไม่มี Staff impersonation.

Read-only API เดิม `GET /api/admin/overview` เพิ่ม `native_super_admins`, `companies`, `coop_requests`, `request_statuses`, `pending_requests`, `snapshot_at`; ยอดบัญชีเดิมไม่เปลี่ยนความหมายและไม่เพิ่ม Teacher grant ซ้ำ. Pending คือคำร้องในสถานะ submitted/staff_review/advisor_review/department_head_review ไม่ใช่สิทธิ์อนุมัติ. `GET /api/admin/audit` เพิ่มตัวกรอง `action` และ `target_type` แบบ allowlist พร้อม Pagination เดิม; UI แสดงเฉพาะชื่อฟิลด์ที่เปลี่ยนและผลบันทึกจาก committed Audit. ไม่มี Endpoint/Permission/Schema ใหม่ และคง Password/Confirmation/If-Match ของคำสั่งแก้ไขเดิม. **Tests: NOT RUN — USER-OWNED TESTING.** ตรวจรับภายหลังด้วย [Super Admin Checklist 27 กรณี](docs/testing/SUPER_ADMIN_MANUAL_ACCEPTANCE_CHECKLIST.md); ประวัติ Counts/Tests/CLI ด้านล่างคงวันที่เดิม ไม่ใช่ผลรอบนี้.

Queryจริงวันที่4 พ.ย.2026 เวลา20:16:38 พบ **active Teacher-linked membership1 / standalone0**. Grantไม่ใช่บัญชีบุคคลเพิ่มและไม่รับรองว่าทดสอบ privileged Login/Browser แล้ว. คำสั่งเตรียมด้านล่างเป็นคู่มือเมื่อมีงานอนุญาต ไม่ต้อง rerun Grant/rotate credentials เพื่อ Audit; CLIคง idempotency guards เดิม.

ใช้ `http://localhost:5173/login.html` เดิม → Unified Login ตรวจรหัสผ่าน Teacher → Teacher Dashboard → **เข้าสู่ระบบผู้ดูแล** → Super Admin Dashboard → **กลับไปหน้าอาจารย์**. ใช้ Teacher token เดียว ไม่มีการคัดลอก session ไปเป็นบัญชี Admin. ลิงก์ Admin แสดงหลัง `/api/teachers/admin-access` ตรวจสิทธิ์จาก Server เท่านั้น; Teacher อื่น/Student/Staff/Head ไม่ได้สิทธิ์เพิ่ม.

`super_admins.teacher_id` เป็น unique FK ไป Teacher เดิม; แถวที่ผูก Teacher เป็น **grant** ที่ไม่มี email/name/password ของตัวเอง. Audit/Settings อ้าง principal/grant เดิมได้ จึงไม่เพิ่มบุคคลซ้ำในยอดผู้ใช้. เก็บ compatibility สำหรับ standalone rows เดิมแต่ CLI ไม่สร้างบัญชี standalone ใหม่. Membership session มี Teacher claims เดิม + signed grant ID/version อายุ15นาที; Backend ตรวจ live Teacher/password stamp/membership/permission ทุก Admin request. Token ก่อน Grant หรือ token จาก Google ที่ไม่มี password-verified grant evidence ไม่ได้สิทธิ์ใหม่. เปลี่ยนสิทธิ์ต้อง Login ใหม่; Logout/เปลี่ยนรหัสผ่านเพิกถอน session ฝั่ง Server. Remember Me/cross-tab ใช้ adapter เดิม.

เตรียมจาก Repository root ด้วย **Windows CMD**:

```cmd
cd backend
set NODE_ENV=development
npm.cmd run admin:assign-teacher
```

**Schema พร้อมแล้ว ไม่ต้องรัน `admin:prepare` หรือ Seed ซ้ำ.** คำสั่งใหม่ตรวจ Local DB จริงและค้นชื่อไทยที่อนุญาต ต้องพบ Teacher เพียง1คน แสดงชื่อ/สถานะ/Primary Key แล้วให้ผู้ใช้พิมพ์ `GRANT <Teacher ID ที่แสดง>` ใน terminal ด้วยตนเอง. จากนั้นรับ Password ใหม่/Confirm แบบซ่อน และเปลี่ยนรหัสผ่าน Teacher เดิมพร้อมสร้าง Grant/Audit ใน transaction เดียว มี rollback และ preservation checks. หากมี Grant แล้วจะหยุดแบบ idempotent โดยไม่เปลี่ยนรหัสผ่านซ้ำ. `admin:bootstrap` เป็น compatibility alias ไป flow นี้ ไม่รับ Email/ชื่อเพื่อสร้างบุคคลใหม่.

CLI diagnostics (18 ตุลาคม 2026): หากล้มเหลวจะแสดง `BLOCKED [ERROR_CODE] stage=...` พร้อมคำแนะนำคงที่ เช่น `PASSWORD_TOO_SHORT`, `PASSWORD_MISMATCH`, `ENVIRONMENT_BLOCKED`, `SCHEMA_MISMATCH`, `DATABASE_ERROR`; ไม่พิมพ์ exception/SQL/ค่ารหัสผ่าน. รหัสผ่านต้องอย่างน้อย14ตัวอักษร ไม่เกิน72 UTF-8 bytes ไม่มีช่องว่างหัวท้าย/รูปแบบทั่วไปหรือซ้ำ และต่างจากรหัสเดิม. Hidden input รองรับ CR/LF, Backspace และ Ctrl+C เพื่อยกเลิก. หากพบ `DATABASE_CLOSE_ERROR` การ Commit อาจเสร็จแล้ว; รันใหม่จะตรวจ Grant เดิมก่อนและไม่ Rotate ซ้ำ. ส่งเฉพาะรหัสข้อผิดพลาดและ stage เพื่อวิเคราะห์ต่อ ห้ามส่งรหัสผ่าน/Hash/Secret. Focused fixture tests (ไม่เชื่อม DB): จาก `backend` ใช้ `node src/seeders/assignTeacherAdmin.test.js`.

**ต้องเปลี่ยนจาก Initial Password เดิมเป็นรหัสเฉพาะที่แข็งแรงก่อนเปิดสิทธิ์จริง**: อย่างน้อย14ตัวอักษร/ไม่เกิน72 UTF-8 bytes ไม่ใช้รหัสเดิม/รหัสร่วม/Root credential. ไม่รับ Password ผ่าน args/env/pipe/chat และไม่พิมพ์ Password/Hash/JWT ใน log. รหัสเดิมของ Teacher อื่น22คน/Profile/Email/ข้อมูลส่วนตัวไม่เปลี่ยน. Credential Viewer/Vault เดิมไม่อัปเดตรหัสเป้าหมายให้อัตโนมัติหลัง rotation; ใช้รหัสใหม่ที่ตั้งใน terminal. ไม่เปิด Public Register/Google promotion หรือเปลี่ยน OAuth policy.

| ส่วน | ความสามารถ / ขอบเขต |
| --- | --- |
| ภาพรวม | Backendนับ Actor accountsโดยไม่เพิ่ม Teacher-linked grantซ้ำ; Query20:16พบ32และgrant1. Admin active flag/count ไม่ใช่ Student Co-op eligibility จึงยังเก็บ Internship2ในยอดบัญชีเดิม |
| บัญชีผู้ใช้งาน | ตารางทุก Role, search/filter/pagination, รายละเอียดพื้นฐานที่ปลอดภัย; แก้ชื่อ/ชื่ออังกฤษ/ตำแหน่งตาม Model ที่รองรับ |
| สถานะ | Account Control แยกจาก Student workflow status; Teacher/Staff ใช้ native status เดิมร่วมด้วยเพื่อให้ legacy guards/รายชื่อ Advisor สอดคล้อง; ปิดแล้ว tokenเดิมถูกปฏิเสธและไม่กลับมาใช้ได้เมื่อเปิดใหม่; ปฏิเสธปิด Teacher ที่เป็น Head/Advisor/มีคำขอที่ปรึกษา และไม่เปิด native inactive เดิมที่ไม่ได้ปิดผ่าน Admin |
| สิทธิ์ | Server-side permission allowlist ของ membership; ระงับ Admin grant โดยคง Teacher identity ได้เมื่อไม่ใช่ผู้ดูแลคนสุดท้าย; ไม่ย้าย Actor/เปลี่ยน Head/Advisor หรือ bypass ownership |
| ค่าระบบ | `admin.page_size` จำนวนเต็ม10–100 ค่าเริ่มต้น25 มีผลทันทีในการเรียก Account List ถัดไปที่ไม่ระบุ limit; ไม่เปิดแก้ `.env`/Secrets |
| Audit | การแก้ไขสำเร็จและ Audit อยู่ใน transaction เดียวกัน; ประวัติ append-only มี DB trigger, ไม่มี Password/Hash/Token/เอกสารส่วนบุคคล |
| บัญชีของฉัน | แสดง Teacher identity เดิม; เปลี่ยนรหัสผ่าน Teacher เพียงชุดเดียว พร้อมยืนยัน Password ปัจจุบัน/Confirmation แล้ว Login ใหม่ทั้งสองมุมมอง |
| Pending | Student Profile/เอกสารส่วนบุคคล/การย้าย Role/Head/Advisor/CRUD ที่ยังไม่มี Admin workflow ปลอดภัย ไม่เปิด endpoint ข้าม Validation |

ทุก write ต้องมี live permission, Password ปัจจุบัน, explicit confirmation และ `If-Match`; มี rate limits/transaction rollback/last-admin protection. ไม่แก้ Schema ของ Teacher/Student/Staff; ส่วนขยาย `super_admins` เพิ่ม `teacher_id`/`credential_stamp`, FK/unique/check และยอมให้ credential/profile columns ว่างเฉพาะ grant ตาม identity check โดยไม่ลบข้อมูล/fields เดิม. Backup ก่อน DDL เป็น encrypted DPAPI CurrentUser archive ใน `.local-dev-accounts/super-admin-backups/` ที่ Git-ignore; ไม่มี migrations/startup sync/reset. ไม่มี infrastructure/secret management ใน Admin.

Focused tests: `npm.cmd run test:admin-membership` และ `npm.cmd run test:admin`. Default ใช้ isolated tests/SQL SKIP; ตั้ง FITM_ADMIN_SQL_TEST=1 เฉพาะ process เพื่อ SQL rollback-only ก่อน Grant จริง. หากมี Admin/grant จริงแล้ว fixture จะ SKIP เพื่อรักษาบัญชี. ดูผลล่าสุดใน Handoff. Manual acceptance ที่เหลือ: หลังผู้ใช้ทำ CLI ให้ Login ด้วย Teacher email เดิม/รหัสใหม่ → Teacher → Admin → กลับ Teacher, ตรวจ account counts/menus/keyboard/Confirmation/Logout และ responsive1366/768/390/320px. Browser ยัง NOT TESTED เพราะ startup blocker เดิม ไม่อ้าง static/DOM แทน Browser E2E. Production ปิดต่อจนมี Strong Authentication/MFA และ security/operational acceptance.

## Environment Configuration

| ไฟล์ | วิธีโหลด / ข้อควรทราบ |
| --- | --- |
| Root `.env` | Compose interpolation สำหรับ PostgreSQL; ไม่อยู่ใน allowlist ของ Console |
| `backend/.env` | Compose env_file และ dotenv; inherited env อาจมี precedence ต้อง recreate service เมื่อได้รับอนุญาตเพื่อรับค่าใหม่ |
| `frontend/.env` | Compose env_file และ Vite ตอนเริ่ม/build; `VITE_*` เป็นข้อมูลสาธารณะ ห้ามเก็บ Secret |
| `nlp-service/.env` | pydantic-settings อ่านตาม working directory บน host; **Compose ปัจจุบันไม่ได้ส่งหรือ mount ไฟล์นี้ และกำหนด PORT=8000 เอง** |

Console แสดง Pending Restart/คำแนะนำ และสถานะจริง Unknown; ไม่ restart/rebuild/recreate อัตโนมัติ. Save ไฟล์ NLP แล้ว recreate อย่างเดียวยังไม่ทำให้ Container โหลดไฟล์ ต้องมอบหมายงาน integration แยก. รักษา actual `.env`/Secrets และ Docker Volumes; ไม่เปลี่ยนค่าตามเอกสารหรือผลทดสอบเก่าโดยอัตโนมัติ.

## Database / Sequelize

PostgreSQL 16 Development `intern_system.public` ใช้ Sequelize Model-driven initialization ใน `backend/src/db/initialize.js` รวม associations, `models/schemaIntegrity.js`, `db/postgresIntegrity.js`; Backend startup ไม่ force/alter/sync. Student Model รองรับ `password_hash=NULL` สำหรับ Google-only Account โดยไม่ลดข้อกำหนด Password ของ Website Register. ไม่มี migration-based workflow ปัจจุบัน; คำสั่ง migration/ledger ในเอกสารเก่าห้ามนำมารันตาม.

Phase 1.5 ไม่เปลี่ยน Models/ENUM/Schema หรือข้อมูลจริง. `students.track` เก็บ `internship` ได้เพื่อรักษาประวัติ แต่ไม่อนุญาต Student access. ไม่แก้ Student status/track หรือ Admin counts อัตโนมัติ; existing fixtures อาจยังมี Internship สำหรับ negative/preservation checks และไม่ถูกรัน provision/seed ในงานนี้.

**Snapshotปัจจุบันจาก Read-only Query4 พ.ย.2026 เวลา20:16:38: 46 tables /32 Actor accounts** ตามตาราง Auditด้านบน ไม่ใช่จำนวนคงที่. ประวัติ Cleanupเดือนตุลาคม154 records, 42ตาราง/0records และ Consoleรอบหลัง42ตาราง/1record เป็นค่าคนละเวลา ถูกแทนที่สำหรับสถานะปัจจุบันโดย snapshotใหม่นี้; ไม่ลบประวัติ/ข้อมูลที่มีเพิ่มและไม่ใช้ countsเพื่อสั่ง reset.

มี Database dump และ Storage archive นอก Repository ตาม [Full Cleanup Handoff](HANDOFF_fitm-intern.md#current-handoff--full-development-database-cleanup--backup-first--2026-10-16). Database dump ผ่าน restore ลงฐานแยกและ integrity comparison; Storage archive ผ่านการตรวจอ่าน/hash/structure/permissions เทียบต้นฉบับ ไม่ได้ extract ทับ Storage จริง. เป็นหลักฐานเดิม ไม่ได้ตรวจ Backup/Restore ซ้ำรอบนี้. ห้าม Reset/เปลี่ยน Schema/ลบข้อมูลหรือ Volumes โดยไม่มีอนุญาตเฉพาะงาน.

## Security Notes

- Backend เป็นผู้พิสูจน์ signature/actor/role; frontend token-shape checks ไม่แทน Authorization. Logout/cross-tab protection ฝั่ง Browser ไม่ใช่ server-side revocation ของ bearer ที่คัดลอกไป.
- Browser Storage แยกระหว่าง localhost กับ 127.0.0.1 จึงมี session/Remember Me/draft แยกกัน และ cross-tab revocation ไม่ข้ามสอง origins. ไม่ย้าย token ข้าม host อัตโนมัติ.
- ไม่เผย Password/hash/token/Connection Credentials หรือ Secret ใน `.env`/Backup; ไม่ใช้ mock/synthetic/fixture PASS แทน Provider E2E, real-account acceptance หรือ Production Security.

## Next Development Priorities — แผนเดิมวันที่ 16 ตุลาคม 2026

1. **Register Page Improvement — งานแรกเมื่อกลับมาพัฒนา:** รับรายละเอียดจากผู้ใช้และอ่าน Source จริงก่อนแก้ Form/required fields, Student ID/email/password/confirmation, duplicate/errors, loading/success feedback, Google button, responsive/UI เดิม และ Register → JWT → Student Dashboard.
2. **Register E2E:** หลังหน้า Register พร้อมและมีบัญชีที่ได้รับอนุญาต ตรวจ persistence/JWT/redirect/duplicate และ Login หลัง Logout.
3. **Google OAuth E2E:** หลัง Register ผ่าน ตรวจ Google-only creation/Student ID/mapping/JWT/RBAC/Dashboard, Logout/returning Login/no duplicate และ Dashboard linking ด้วยบัญชีมหาวิทยาลัยที่ได้รับอนุญาต.
4. **Other Roles Authentication:** Teacher/Head/Staff Login/JWT/RBAC/Dashboard/Logout เมื่อมีบัญชีที่อนุญาต ห้ามสร้างบัญชีเพื่อให้รายงาน PASS.
5. **Remaining Features:** Remember Me/cross-tab persistence, dynamic workflows, NLP env integration, server-side JWT revocation เมื่อมีข้อกำหนด และงานฝึกงาน/สหกิจคงเหลือตาม Handoff/ลำดับที่ผู้ใช้สั่ง.

ลำดับข้างต้นเป็นประวัติแผนวันที่16 ตุลาคม ไม่ใช่คำสั่งงานปัจจุบัน. Phase1.5แทนที่ขอบเขต Student Internship แล้ว; ผู้ใช้อนุญาตเฉพาะ Phase2 Part1 Student Profile ตามสถานะล่าสุดด้านบน. ขอบเขต ทก.01/แผนพัฒนาส่วนอื่นยังรอหารือ ไม่เริ่ม Register/โมดูลใหม่และไม่อ้าง Teacher/Head/Staffพัฒนาเสร็จทั้งหมด.

## Documentation References

- [AGENTS.md](AGENTS.md) — Repository rules และข้อห้าม
- [HANDOFF_fitm-intern.md](HANDOFF_fitm-intern.md) — สถานะล่าสุด ขอบเขตหลักฐาน ประวัติ และงานต่อไป
- [Developer Console guide](dev-env-manager/README.md) — Bootstrap/Start/Stop, file/secret/backup security และข้อจำกัด
- [เงื่อนไขการใช้งาน](frontend/terms.html) และ [นโยบายความเป็นส่วนตัว](frontend/privacy.html) — เก็บหน้าร่างภาษาไทยไว้ โดย Register ไม่มี Checkbox/ลิงก์ยอมรับแล้ว; รอผู้ดูแลยืนยันผู้รับผิดชอบ ช่องทางติดต่อ ฐานการประมวลผล และระยะเวลาเก็บรักษาก่อนประกาศใช้
- Feature acceptance/manual checklists เดิมยังอยู่ใน [Documentation](#documentation); ผลในเอกสารเหล่านั้นเป็นหลักฐานตามวันที่/ขอบเขตของแต่ละงาน

<details>
<summary>ประวัติ Authentication / Register / Fonts — 14–15 ตุลาคม 2026 (รายละเอียดที่ถูกแทนที่ให้อ่านสรุปปัจจุบันด้านบน)</summary>

## Login / Register / Dashboard Google Account — 15 ตุลาคม 2026

**Flow ล่าสุด:** Google บัญชีใหม่ที่ผ่านนโยบาย Student → atomic Student + mapping → JWT → Dashboard; Google ที่มี mapping → Login → Dashboard. ถ้า email หรือ Student ID ชนบัญชี Student เดิมที่ยังไม่ผูก จะตอบ `409 GOOGLE_DASHBOARD_LINK_REQUIRED` พร้อมแนะนำ Email/Password Login → **จัดการบัญชี → เชื่อมต่อ Google OAuth**. หน้า Login/Register ไม่มีฟอร์ม linking และไม่ออก JWT ให้บัญชีที่ชนกัน. Anonymous Student linking endpoints เดิมถูกปฏิเสธ; personnel backend authentication เดิมคงอยู่.

Website Register คง validation/bcrypt/defaults เดิม แต่สร้างบัญชีและ Application session ใน transaction เดียว → HTTP 201 พร้อม JWT/Student role/URL Dashboard ที่ Backend อนุญาต → frontend ใช้ session adapter เดิมและ redirect เข้า Dashboard. `pending` เป็นสถานะที่ guard เดิมอนุญาต ไม่พบ verification gate แยกใน flow นี้. Register ไม่มี Remember Me เดิม จึงใช้ session storage (`remember:false`); Login Remember Me/cross-tab/Logout/drafts คงเดิม. หากออก JWT ไม่สำเร็จ บัญชีใหม่ rollback.

Dashboard มี Google account panel เพิ่มเฉพาะงานนี้ ใช้ Student JWT + live actor เป็น target, ยืนยันรหัสผ่านปัจจุบันเพื่อรักษา fresh ownership เดิม, Google nonce/token/domain/hd verification และ Shared Confirmation Modal. Challenge อายุ 5 นาทีและ confirmation อายุ 2 นาทีผูกกับ Student ID/JWT เดียวกัน ใช้ครั้งเดียว ตรวจ password/target fingerprints และ identity conflicts ซ้ำก่อนบันทึก. Confirm ไม่ออกหรือเปลี่ยน JWT; refresh linked status แทน. Google-only แสดงเชื่อมแล้วโดยไม่ให้ผูกซ้ำ. API ใหม่อยู่ที่ `/api/auth/google/student/{status,challenge,link,link/confirm}` และต้องผ่าน JWT/Student guards.

**PASS:** actual PostgreSQL/HTTP integration ภายใน rollback transaction โดยฉีด verified claims แบบ mock, Register JWT + token-failure rollback, Google create/return, no-password rejection, Dashboard linking/cross-account/session/replay/conflict/origin/role guards; counts/ค่าข้อมูลเดิมตรงก่อน–หลัง. Headless mock Login/Register/Google panel/Modal 1280/390/320 ผ่าน; Register API mock เข้า Dashboardด้วย session storage และไม่ submit ซ้ำ. Frontend build 134 modules/syntax/health ผ่าน. **NOT TESTED:** Google Provider/บัญชีจริง, full Dashboard workflows, physical mobile/Production และ committed concurrency. ไม่แก้ Schema/Models/env/flags ในรอบนี้. สถานะ “Register → Login” และ Student linking บนหน้า Login ในประวัติถูกแทนที่ด้วยหัวข้อนี้; รายละเอียดไฟล์/ข้อจำกัดอยู่ใน [Handoff](HANDOFF_fitm-intern.md).

## Google-only Student Registration — 15 ตุลาคม 2026

**ปลด Schema blocker แล้ว; Provider acceptance ยัง PARTIAL.** Google ครั้งแรกที่ผ่าน signature/iss/aud/exp/verified email/domain/hd/nonce และ pattern `^s([0-9]{13})@email\.kmutnb\.ac\.th$` จะใช้ 13 หลักเป็น Student ID, ชื่อจาก Google `given_name`/`family_name` และ defaults `co_op`/`pending` สร้าง Student (`password_hash=NULL`) + Google subject mapping ใน transaction เดียว แล้วออก Application JWT เข้า Student Dashboard. ครั้งต่อไปใช้ mapping เดิม. ถ้า Google ไม่ส่งชื่อ/นามสกุลครบ ตอบ `503 GOOGLE_STUDENT_PROFILE_REQUIRED` โดยไม่สร้างข้อมูลสมมติหรือแก้ required fields เพิ่ม. นโยบายนี้ใช้สมัครบัญชี ไม่รับรองสถานะนักศึกษาปัจจุบัน/คุณสมบัติฝึกงาน.

**Development เท่านั้น:** เพิ่ม `GOOGLE_STUDENT_ONBOARDING_ENABLED` ค่าเริ่มต้น false ใน `.env.example`; จะมีผลเมื่อ `NODE_ENV=development` และ target เป็น local PostgreSQL `intern_system` ตาม guard เดิม. Development `backend/.env` ตั้งสองค่านี้เป็น development/true และ recreate เฉพาะ Backend แล้ว; Google Login/Linking flags และ domain/hd เดิมไม่เปลี่ยน. Production/test/ไม่ระบุ environment เปิด onboarding ไม่ได้ แม้ตั้ง flag=true. ไม่เปลี่ยน Production Database.

Email/Password registration ยังบังคับ password/validation/bcrypt เดิม; Google-only ปฏิเสธ Password Login ด้วย 401 โดยไม่ส่ง NULL เข้า bcrypt. บัญชีเว็บไซต์เดิมที่ชน email/Student ID ต้องยืนยัน credentials → Shared Modal → explicit confirmation ตาม secure linking เดิม ไม่มี Auto-Link. ใช้ subject/Student-ID advisory locks และ UNIQUE เดิมป้องกัน duplicate; mapping ล้มเหลว rollback Student. ไม่เปลี่ยน UI/Session/Remember Me/RBAC หรือสร้าง Teacher/Staff.

DDL ที่รันจริง: `ALTER TABLE public.students ALTER COLUMN password_hash DROP NOT NULL;` เฉพาะ PostgreSQL 16 Development. ตรวจ row fingerprints ของ Student เดิม 4 แถวตรงกันก่อน/หลังและคอลัมน์อื่นไม่เปลี่ยน. Model-driven column inspection ผ่านโดยไม่รัน init/reset/sync. **PASS** PostgreSQL integration ภายใน transaction ที่ rollback: creation, hashing/password rejection, linking/replay, unique failures/atomic rollback, JWT/Student guard; lock exclusion สอง connection และ build 133 modules ผ่าน. **NOT TESTED** Google Provider/บัญชีจริง, committed concurrent registration, browser/Production. ไม่คงบัญชีทดสอบไว้. รายละเอียดดู [Handoff](HANDOFF_fitm-intern.md).

Rollback plan (ยังไม่ได้รัน): ปิด onboarding flag ก่อนโดยคง Google Login ของบัญชีเดิม; ตรวจ NULL hashes ใหม่ภายใต้ table lock ใน transaction. รัน `ALTER TABLE public.students ALTER COLUMN password_hash SET NOT NULL;` และคืน Model contract ได้เฉพาะเมื่อไม่มี NULL hash. ถ้ามี Google-only แล้ว ให้คง nullable และกำหนดแผนรองรับบัญชีที่ได้รับอนุญาตก่อน ห้ามสร้างรหัสผ่านทดแทน/ลบบัญชีเพื่อ rollback. สถานะ Schema BLOCKED ในประวัติด้านล่างถูกแทนที่โดยหัวข้อนี้.

## Google Student / Register / TH Sarabun New — 14 ตุลาคม 2026

ขอบเขตฟอนต์ครอบคลุมข้อความที่แอปควบคุม; GIS iframe/Google Provider popup ใช้ฟอนต์และ branding ที่ Google ควบคุม. ไม่ดัดแปลง Provider UI.

**Google Student: PARTIAL — เปิดเฉพาะ Development ตามการยืนยันผู้ใช้แล้ว.** `backend/.env` ตั้ง `GOOGLE_LOGIN_ENABLED=true` และ `GOOGLE_ACCOUNT_LINKING_ENABLED=true`; recreate เฉพาะ Backend. Flags ร่วมครอบคลุมทั้งสี่บทบาทตาม implementation เดิม. ไม่เปิด Production ไม่เพิ่ม domain และไม่เปลี่ยน Hosted Domain/identity policy. Config จริงตอบ enabled/linkingEnabled=true, onboardingEnabled=false. เมื่อ Google ยังไม่มี mapping หน้า Login จะให้พิสูจน์บัญชี KIWI เดิมด้วย credentials แล้วแสดงชื่อ/อีเมล/รหัสนักศึกษาและบัญชี Google ใน Shared Modal ก่อนบันทึก. `POST /api/auth/google/link/confirm` ใช้ receipt อายุสองนาที ใช้ครั้งเดียว ผูกกับบัญชีเป้าหมาย/credentials/subject และตรวจ policy/conflict ซ้ำ; receipt ไม่ใช่ JWT สำหรับ session. ไม่ Auto-Link จากอีเมล ไม่สร้าง Student ใหม่ และคง UUID/Profile เดิม.

**Real Student Email/Password: PASS เฉพาะขั้นที่ตรวจได้หนึ่งบัญชี.** เจ้าของบัญชีกรอกผ่าน Chrome: Dashboard ถูกต้อง, Application JWT HS256/Student/expiry, `/api/auth/me` 200/identity ตรงกัน/safe response, Teacher/Head/Staff APIs 403, ไม่มี token 401, Remember Me=false/session storage, reload recovery และ Logout ล้าง token ผ่าน. Expired signed JWT ได้ 401 ในการตรวจ synthetic แยกต่างหาก. Remember Me=true และ cross-tab รอบบัญชีจริงยัง NOT TESTED. Google Provider E2E **NOT TESTED จนครบ**: UI เคยถึง GOOGLE_LINK_REQUIRED และมี network error บางรอบ; mapping จริงยัง 0 และยังไม่ได้ยืนยัน linking/logout/Google Login/Application session ครบ. synthetic/mock checks ไม่ใช่หลักฐาน Provider E2E. Teacher/Head/Staff Google Provider E2E **NOT TESTED** และไม่มีการสร้างบัญชีเพิ่มเติม. ทดสอบรหัสผ่านและ Provider ผ่าน browser เท่านั้น ไม่ส่ง password/token ทางแชต.

**Register: PARTIAL.** คง required fields, university email, bcrypt, pending/co_op defaults, unique constraints และ redirect `/login.html`. เพิ่ม bounds ให้ตรงกับ Backend รวมรหัสผ่าน UTF-8 ไม่เกิน 72 ไบต์, feedback/retry และป้องกัน submit ซ้ำหลังสำเร็จ; log เฉพาะ status. Browser mock API และ synthetic controller/actual Student hashing hook ผ่าน; ไม่สมัครบัญชีจริงเพื่อทดสอบ. Google-only onboarding ยัง BLOCKED รอนโยบาย Student ID.

**ฟอนต์ Web: TH Sarabun New 1.35 จาก [หน้าเผยแพร่ SIPA](https://www.f0nt.com/release/th-sarabun-new/).** Bundle TTF สี่รูปแบบพร้อม GPL-2.0-or-later และ font-embedding exception ใน `frontend/public/fonts/th-sarabun-new`. Shared `fonts.css` / `--app-font-family` ใช้ผ่าน main.css และ page overrides; คง Font Awesome/SVG และดีไซน์เดิม. ใช้ `font-size-adjust:0.5` เพื่อรักษาสัดส่วนข้อความ และแยก icon metrics. Chrome ตรวจ Login/Register/Home/Mentor/Company และ static Dashboard layouts ที่ 1280/390/320; Company 320 มี overflow 13px เท่ากับ baseline CSS. Dynamic role workflows, physical mobile และ browser อื่นยัง NOT TESTED.

**Print/PDF: PASS เฉพาะกลไกที่มีจริงและตัวอย่าง synthetic.** ระบบสร้าง HTML หนังสือขอความอนุเคราะห์/หนังสือส่งตัว แล้ว Browser Print/Save as PDF; ไม่มี server PDF writer ใน Source ปัจจุบัน. `documentFonts.js` ฝัง WOFF2 ทั้งสี่รูปแบบใน HTML พร้อม CSP `font-src data:` ใช้ใน Docker/offline downloads ได้. ตัดเฉพาะ TrueType hint instructions; ตรวจ glyphs/outlines/cmap/advance metrics ตรงต้นฉบับทุกตัว และแจกต้นฉบับ/ใบอนุญาต/รายละเอียดการแปลงคู่กัน. HTML ตัวอย่าง ~124KB ต่ำกว่า service limit 250KB เดิม. Chrome PDFs ฝัง THSarabunNew/THSarabunNew-Bold จริง อ่านไทย/วรรณยุกต์ได้ อยู่ใน A4; จำนวนหน้าเท่า baseline (1/2 หน้า). เอกสาร generated ที่เก็บไว้ก่อนหน้านี้และประวัติ/hash ไม่ถูกแก้; ฉบับใหม่ใช้ฟอนต์ใหม่. PDF ที่ผู้ใช้อัปโหลดและ NLP extraction ไม่ถูกเปลี่ยน. Official templates/เอกสารประเภทที่ยังไม่ได้ implement ไม่ถือว่าทดสอบผ่าน.

Frontend build 133 modules ผ่าน; Backend syntax และ Backend/DB/NLP HTTP 200. รายละเอียดผลตรวจ/ไฟล์/งานที่ยังต้องทำอยู่ใน [Handoff ล่าสุด](HANDOFF_fitm-intern.md). สถานะปิด Google flags ในประวัติด้านล่างถูกแทนที่เฉพาะ Development โดยการอนุมัติครั้งนี้.

**สถานะล่าสุด — 14 ตุลาคม 2026 (Asia/Bangkok): Development Database ใช้ Sequelize Models แล้ว — PASS.** ตรวจครบ **42 ตาราง / 503 คอลัมน์** และทดสอบสร้าง schema จาก public schema ว่างจริงใน transaction ที่ rollback. เติม 8 ตารางเดิมที่เคยรอ 019–021 โดย **ไม่ reset ข้อมูลเดิม**. ลบ migration source 27 ไฟล์และ automated test suites 89 ไฟล์ พร้อมตัวรันและ fixtures. งานนี้ไม่ยืนยัน full regression หรือ Production readiness.

อ่าน [Handoff ปัจจุบัน](HANDOFF_fitm-intern.md#current-handoff--model-driven-development-database--2026-10-14) สำหรับผลตรวจและรายชื่อไฟล์ที่ลบ. เอกสาร/audit/evidence เก่าคือประวัติ; คำสั่ง migration และ test harness ในเอกสารเหล่านั้นเลิกใช้แล้ว.

## Unified Login — 14 ตุลาคม 2026

`frontend/login.html` เป็นหน้าเข้าสู่ระบบเดียว ไม่มีตัวเลือกบทบาท. ส่งเฉพาะ email/password ไป `POST /api/auth/unified-login`; Backend ตรวจ Student, Teacher และ DepartmentStaff ตาม credentials จริง ตรวจสถานะ และใช้ `Teacher.is_department_head` พร้อม department สำหรับ Head. Response มี Application JWT, role/actor และ URL Dashboard เดิมที่อนุญาต. Endpoint Login เดิมของแต่ละบทบาทยังคงอยู่เพื่อ compatibility; หน้า teacher-login/department-head-login/staff-login redirect ไป `/login.html`.

หาก credentials ยืนยันได้หลายบัญชี จะตอบ `409 AUTH_CONTEXT_AMBIGUOUS` ให้ติดต่อผู้ดูแลระบบ โดยไม่เลือกหรือรวมสิทธิ์. Google อ่าน `/api/auth/google/config` และไม่โหลด provider เมื่อ disabled; เมื่อเปิดตาม configuration เดิม ใช้ `role:auto` ใน challenge/login เพื่อค้นหา Google subject mapping และตรวจ domain/hosted-domain policy ตาม role จริง. Mapping หลาย Actor เป็น **BLOCKED** สำหรับหน้า Login กลาง; ไม่มี default context และไม่เปลี่ยนนโยบาย identity/linking หรือ flags.

Remember Me ใช้ sessionStorage/localStorage ตามการเลือกสำหรับทุกบทบาท คง JWT expiry, generation ที่ยกเลิก session ข้ามแท็บ, session recovery, Logout และ live Backend RBAC. เปลี่ยนบัญชีหรือ Actor จะยกเลิก session เก่า; key ข้อมูลร่างคงเดิม. ลิงก์ลืมรหัสผ่านเดิมไม่มี reset endpoint จึงแสดง shared feedback ให้ติดต่อผู้ดูแลระบบ.

ตรวจครั้งนี้: **PASS** สำหรับ build 133 modules, syntax, in-memory synthetic login ทั้งสี่บทบาท/ambiguity/JWT/RBAC/Remember Me/Logout, Google mapping/disabled/link ownership guards และ Chrome headless ที่ 1280/390/320 px. HTTP Backend `/`, `/health/db` และ Frontend ตอบ 200; unauthorized role APIs ตอบ 401, unified input ว่างตอบ 400, Google disabled challenge ตอบ 503. Login สำเร็จด้วยบัญชีจริงและ Google Provider จริง **NOT TESTED**. ไม่สร้างไฟล์ทดสอบ/audit, ไม่แก้ schema/Models หรือ Student Profile, ไม่รัน migration/reset/commit/push; แก้หน้าที่ป้องกันสิทธิ์เฉพาะ session wiring และ URL Login.

</details>

## ระบบและเทคโนโลยี

ระบบจัดการสหกิจศึกษาสำหรับ Student `co_op`, อาจารย์/Class Advisor หัวหน้าภาควิชา เจ้าหน้าที่ สถานประกอบการ และพี่เลี้ยง. คำร้องใช้ Student → Class Advisor → Department Head; Project Advisor ต้องยืนยันความสัมพันธ์แยกต่างหาก. Shared Student architecture และประวัติ Internship คงอยู่ โดยการปิดสิทธิ์บังคับจาก Backend และ Dashboard admission.

Declarationsปัจจุบัน: Vite ^8.2.2, Tailwind ^4.3.3, JavaScript multipage, Axios ^1.19.0; Express ^5.2.1, Sequelize ^6.37.8, pg/JWT/bcrypt. Dockerfilesใช้ Backend Node20 และ Frontend Node22; ไม่ query runtime patch versions ภายในcontainersรอบนี้. PostgreSQLตรวจจริง16.15. NLPใช้ Python3.11 image, FastAPI0.115.0, scikit-learn1.6.1, PyThaiNLP5.0.4, NumPy2.2.6, PyMuPDF1.24.14, pytesseract0.3.13, Pillow11.0.0 และ Tesseract tha+eng. เป็น classical NLPตามรายละเอียดด้านบน; ไม่พบ embedding/LLM. Umzug/pytest/httpxไม่มีใน declarationsปัจจุบัน. **แก้ข้อมูลlockวันที่13พฤศจิกายน:** `backend/package-lock.json`ถูกtrackจริงตามexceptionใน.gitignore; Frontend lockยังถูกignore. Dependency compatibility testที่รันรอบนี้ตรวจBackend installed versionsเทียบlockผ่านตามรายการในtest ไม่ใช่การรับรองdependenciesทุกpackage/ทุกplatform.

```text
Browser/Vite → Express → Sequelize Models → PostgreSQL 16
                     → private storage / intern_storage
                     → FastAPI NLP/PDF/OCR
```

## โครงสร้างและแหล่งกำหนด schema

- `backend/src/models/*.model.js` และ associations กำหนดตาราง/คอลัมน์หลัก.
- `studentProfileAggregate.schema.js` / `studentProfileAggregate.factories.js` อยู่ใน models และใช้ร่วมกับ runtime Profile validation.
- `models/schemaIntegrity.js` เติม foreign keys, SQL defaults, indexes และข้อกำหนด nullability ของ Models ที่เดิมยังไม่ครบ.
- `db/postgresIntegrity.js` เป็น current initialization contract สำหรับ CHECKs, composite FKs, functions และ triggers ที่ Sequelize Models แสดงโดยตรงไม่ได้.
- `db/initialize.js` สร้าง schema ด้วย Models แล้วติดตั้ง PostgreSQL integrity objects ใน transaction เดียว; ไม่มี migration runner/ledger.
- Startup `app.js` ใช้ authenticate เท่านั้น. ไม่ sync, force หรือ alter อัตโนมัติ.
- `db:migrate*` และ `npm test` ถูกลบจาก backend/package.json. Migration 001–026 (รวม 007a) รวม 27 ไฟล์ถูกลบ และ `sequelize_meta` ถูกลบจาก Development.
- README ใน prepared directories และผลตรวจเก่าเก็บไว้เป็นประวัติ; runtime ไม่ import directory เหล่านั้นแล้ว.

แนวทาง indexes และ schema sync อิง [Sequelize v6](https://sequelize.org/docs/v6/other-topics/indexes/); การตรวจฐานว่างใช้ [PostgreSQL transactional DDL](https://wiki.postgresql.org/wiki/Transactional_DDL_in_PostgreSQL%3A_A_Competitive_Analysis).

## Development environment

เตรียมไฟล์ environment เฉพาะเมื่อยังไม่มี:

```powershell
if (!(Test-Path .env)) { Copy-Item .env.example .env }
if (!(Test-Path backend/.env)) { Copy-Item backend/.env.example backend/.env }
if (!(Test-Path frontend/.env)) { Copy-Item frontend/.env.example frontend/.env }
```

Root `.env` ใช้ POSTGRES_PASSWORD; backend ใช้ DB_USER/DB_PASSWORD ที่ตรงกัน, DB_NAME=intern_system, DB_PORT=5432 และ DB_HOST=postgres ใน Compose หรือ 127.0.0.1 บน host. เตรียม JWT_SECRET, FRONTEND_URL, SMTP และ private storage ตาม backend/.env.example. Frontend ใช้ VITE_API_URL; ห้ามใส่ secret ใน VITE variables. NLP client ใน container ใช้ service URL; บน host ใช้ NLP_SERVICE_BASE_URL=http://127.0.0.1:8000.

Environment ปัจจุบันตั้ง `NODE_ENV=development` ใน backend/.env สำหรับ local Development Compose ที่ใช้ nodemon/Vite/Uvicorn reload แล้ว (15 ต.ค. 2026). คำสั่งจัดการ schema **ต้องมี NODE_ENV=development อย่างชัดเจน**; Guard ตรวจชื่อฐานจริง, local host (หรือ postgres ภายใน container), port 5432, dialect, public schema และ PostgreSQL 16; ปฏิเสธ Production, staging, environment ที่ไม่ระบุ และชื่อฐานอื่น. ไม่ใช้ init/reset เพื่อทดลอง Auth.

## Initialize / Reset / ตรวจฐานว่าง

จาก repository root สำหรับ Compose ที่ยังไม่ได้เริ่ม Backend:

```powershell
docker compose config --quiet
docker compose up -d postgres nlp-service
docker compose run --rm --no-deps -e NODE_ENV=development backend npm run db:init
docker compose up -d backend frontend pgadmin
```

สำหรับ stack ที่รันอยู่:

```powershell
docker compose exec -T -e NODE_ENV=development backend npm run db:init
```

`db:init` สร้างตารางที่ขาด รักษาข้อมูลเดิม และตรวจ columns/types/defaults/nullability/ENUM/PK/unique keys/FKs/index predicates/triggers. หากตารางเดิมไม่ตรง Models จะ rollback และแจ้ง drift; ไม่ใช้ alter เพื่อแก้เงียบ ๆ.

คำสั่ง reset ต่อไปนี้ **ลบข้อมูลทุกตารางแอปใน Development intern_system** รวมบัญชีเดิม และไม่ seed ผู้ใช้ให้เอง:

```powershell
docker compose exec -T -e NODE_ENV=development backend npm run db:reset -- --confirm=intern_system
```

การทดสอบสร้าง schema ว่างจริงที่ rollback เสมอและรักษาข้อมูลหลังจบ:

```powershell
docker compose exec -T -e NODE_ENV=development backend npm run db:verify-empty -- --confirm=intern_system
```

Reset/verify-empty drop เฉพาะตารางที่ตรวจว่าเป็นของ Models, ledger เดิม, ENUM และ functions ที่ระบบกำหนด ใช้ RESTRICT เพื่อไม่ cascade ไป schema อื่น. ดำเนินการภายใน transaction; rollback หากพบปัญหา. Force sync ใช้เฉพาะ explicit reset. Verify-empty ยืนยันว่าไม่มี application tables/ENUM/functions ก่อนสร้างใหม่; มี DDL locks ระหว่างตรวจ จึงใช้ตอนหยุดการทำงานของผู้ใช้ Development. ไม่ลบ container หรือ Docker volumes.

บน Windows host จาก `backend`:

```powershell
$env:NODE_ENV='development'
$env:DB_HOST='127.0.0.1'
npm.cmd ci
npm.cmd run db:init
# Reset เฉพาะเมื่อต้องการลบข้อมูล Development จริง:
# npm.cmd run db:reset -- --confirm=intern_system
npm.cmd start
```

Production/Staging schema provisioning ยังไม่ได้ออกแบบหรือทดสอบในงานนี้. `deploy.sh` เลิกเรียก migrations และตรวจอ่าน model projections เท่านั้น; script ยังมี git pull/build/restart และ **ไม่ได้รันในงานนี้**.

## ตารางและความสัมพันธ์ปัจจุบัน

| กลุ่ม | ตารางหลักจาก Model-driven baseline (ไม่ใช่การนับ live DB รอบนี้; Admin extensions ดูหัวข้อ Application Super Admin) |
| --- | --- |
| บัญชีและข้อมูลนักศึกษา | `teachers`, `students`, `department_staffs`, `student_profiles`, `student_addresses`, `student_education_records`, `student_training_records`, `student_skills`, `student_files` |
| บริษัทและประกาศงาน | `companies`, `job_submissions`, `job_postings`, `job_posting_work_modes`, `company_access_tokens`, `job_posting_reviews` |
| คำร้องและโครงการ | `coop_requests`, `coop_request_delivery_methods`, `coop_request_prerequisite_courses`, `coop_request_reviews`, `coop_projects`, `coop_project_advisor_requests` |
| เอกสารและบริษัทตอบรับ | `coop_documents`, `coop_document_revisions`, `company_responses`, `company_response_history`, `company_evaluations` |
| พี่เลี้ยงและบันทึกงานสหกิจ | `mentors`, `mentor_tokens`, `internship_daily_logs`, `internship_weeks`, `internship_week_events`, `internship_review_tokens` |
| นิเทศ | `supervision_appointments`, `supervision_events`, `supervision_tokens`, `supervision_images`, `supervision_results`, `supervision_result_revisions` |
| กิจกรรม | `coop_activities`, `coop_activity_history` |
| Google | `google_identities`, `google_auth_requests` |

Students เชื่อม Teachers สองบทบาท, Profile/Mentor แบบ 1:1 และ child records/files แบบ 1:N. Companies → submissions/postings → work modes/tokens/reviews. Students → requests → prerequisites/delivery/reviews/documents; project/advisor requests และ company evaluation แยกกัน. เอกสาร/response ใช้ version history และ composite FK; files ใช้ supersedes ownership FK. Internship weeks/events/logs, supervision appointments/results/images/revisions และ activities/history คง immutable/transition guards เดิม. Google identities อ้าง Student/Teacher/Staff; Head ใช้ Teacher identity กับ privilege flag เดิม.

## Google OAuth และ Student Profile

**Google implementation มี / provider E2E NOT VERIFIED:** ตาราง google_identities/google_auth_requests อยู่ใน Model-driven schema. Google-only Co-op/nullable password และ Dashboard linkingมี Sourceแล้ว. Public config GETวันที่4 พ.ย.รอบFull Auditตอบ enabled/linking/onboarding=true เป็นค่าที่สังเกตขณะตรวจ ไม่เปลี่ยน flags/domain/identity policy; ไม่ทดลอง Providerหรือสร้างบัญชี. ข้อความ disabled/รอนโยบายในประวัติ14 ต.ค.ไม่ใช่สถานะconfigล่าสุด.

**Student Profile baseline schema/imports มีหลักฐานเดิม / Part1 contact schema รออนุญาต:** Source ปัจจุบันมี 4 แท็บหลัก + 2 แท็บ Modal แก้ไข, aggregate revision, addresses/education/training/skills, private documents, file version/current indexes และ field types เดิม. ผล synthetic Part1 และข้อจำกัด live acceptance ดูสถานะล่าสุดด้านบน. ขอบเขต Phase 1–5 เดิมยัง ACCEPTED WITH LIMITATIONS ตาม [ประวัติ Phase 5](docs/audits/FITM_STUDENT_PROFILE_PHASE5_FINAL_ACCEPTANCE.md); OCR scan มี limited support และ national ID/encryption/acknowledgement/signature ยังมี policy blockers. ไม่เปิด Student Calendar หรือเปลี่ยนเมนู.

## บริการและผล smoke ล่าสุด

ตารางนี้แสดง Compose services และ **ผลตรวจเดิมวันที่ 14 ต.ค.** ไม่ใช่ผลตรวจซ้ำรอบเอกสารนี้. หลักฐาน Developer Console รอบ 16 ต.ค. รายงาน Frontend build 134 modules และ Backend/DB/NLP health ผ่าน; Console รันบน host แยกที่ 127.0.0.1:5379 ไม่ใช่ Compose service. ทุก port mapping ใน Compose ปัจจุบัน bind 127.0.0.1; Root Password/Credential ของ Console แยกจากบริการเหล่านี้.

| Service | Container / port บน 127.0.0.1 | ผลตรวจ 14 ต.ค. 2026 |
| --- | --- | --- |
| PostgreSQL | intern_postgres / 5432 | PASS — Docker healthy, Sequelize connect |
| Backend | intern_backend / 5000 | PASS — restart/startup, / และ /health/db HTTP 200 |
| Frontend | intern_frontend / 5173 | PASS — HTTP 200; Vite build 133 modules |
| NLP | intern_nlp_service / 8000 | PASS — /health HTTP 200, imports และ classifier startup |
| pgAdmin | intern_pgadmin / 5050 | PASS — HTTP 200 |

Compose มี container healthcheck เฉพาะ PostgreSQL; ส่วนอื่นยืนยันด้วย HTTP/startup. Containers เดิมไม่ได้ rebuild images. Frontend build ครั้งแรกถูก sandbox จำกัด subprocess; รันด้วยสิทธิ์ที่จำเป็นแล้วผ่าน.

Auth smoke ในงาน cleanup ก่อนหน้า: Student /me และ Profile /me → 401; Student/Staff login input ว่าง → 400; Teacher login input ว่าง → 401. Google config → 200 enabled=false; challenge/login → 503 GOOGLE_DISABLED. ไม่ใช้บัญชีจริงและไม่สร้างข้อมูลผู้ใช้.

**Snapshot วันที่ 14 ต.ค. ก่อน Full Cleanup:** 42 ตาราง, 503 คอลัมน์, 234 constraints, 112 indexes, 11 functions, 13 triggers. Schema ว่างที่สร้างใหม่ในรอบนั้นมี 230 constraints และ indexes/triggers เท่ากัน เพราะ composite uniqueness บางส่วนสร้างผ่าน unique indexes ของ Models แทน UNIQUE constraints เดิม; ownership/state integrity และ initialization ซ้ำผ่านตามหลักฐานรอบนั้น. Students 4/Teachers 23/Staff 0 เป็นข้อมูลก่อน Cleanup 154 records และไม่ใช่จำนวนปัจจุบัน; ประวัติ 0 → 1 record ล่าสุดดู Database / Sequelize ด้านบน.

## Automated tests หลัง cleanup

**ไม่มี Full Application Regression Coverage.** Suites เดิมถูกลบใน Cleanup ตาม [ประวัติ Handoff](HANDOFF_fitm-intern.md#รายการไฟล์ที่ลบในการ-cleanup-นี้). ภายหลังมี focused suites สำหรับบัญชี/Admin และ Phase 1; Phase 1.5 ปรับ `backend/test/phase1.test.js` และ `frontend/test/phase1.test.js` ให้ตรง Co-op Only โดยรักษา Issues 2–4. ไม่ใช้ `npm test` หรือ runners เก่าที่ถูกลบ.

**Historical execution — Phase1.5 วันที่4 พ.ย.เวลา19:33:** Backend17 PASS/Frontend8 PASS ไม่มีfail/skip. Actual controllers/services/middleware/routersใช้ synthetic Models/transactions/provider; Router checks18 endpointsใช้ substituted business handlers จึงไม่ใช่ Profile/PDF/NLP/ไฟล์/Database E2E. Frontendใช้ functions/storageกับDOM/session substitutes ไม่ใช่Browser. มี Express Promise-like deprecation warningจากVM realm ไม่มีtest failureในรอบนั้น. **Full Auditไม่รัน tests/buildใหม่**; ตรวจsyntax JS248/Python AST32/PowerShell4 และrelative JS importsแบบไม่executeแทน ไม่รวมเป็นRegression PASS.

รันจาก Repository root (ตรวจว่ามีไฟล์จริงแล้ว):

```powershell
node backend/test/phase1.test.js
node frontend/test/phase1.test.js
cd frontend
npm.cmd run build -- --configLoader native
```

**Build152modules/changed-JS10syntaxเป็นผลPhase1.5เดิม ไม่ได้รันใหม่ในFull Audit.** การเลือกCo-op fixtureใน `teacherAdminGrant.test.js` เป็นงานPhase1.5; SQL modeไม่ถูกรันรอบนี้. Commandsข้างต้นตรวจว่ามีไฟล์/scriptsจริง แต่ไม่ได้execute; Console testsสร้างtempfilesและAdmin SQL modeอาจเขียนในtransaction จึงไม่รันเพื่อauditเอกสาร. ต้องใช้isolated/authorized targetเมื่อมีงานacceptance ห้ามเปิดflagsหรือprovisionเพื่อทำให้ผลผ่าน.

ใช้ smoke/manual checks:

```powershell
curl.exe -fsS http://127.0.0.1:5000/health/db
curl.exe -fsS http://127.0.0.1:8000/health
docker compose ps
cd frontend
npm.cmd run build
```

## ข้อจำกัดและงานต่อไป

Full regression, authenticated role workflows, Profile CRUD/PDF/OCR E2E, SMTP acceptance, Google provider E2E, browser/mobile จริง และ Production/Staging deployment **NOT TESTED ในงานนี้**. ไม่รายงาน Full Regression PASS. Schema readiness ไม่ยืนยัน feature acceptance.

**Phase2 Part1 Student Profile: SOURCE IMPLEMENTED / LIVE SCHEMA PENDING APPROVAL.** ขอบเขต ทก.01/แผนโมดูลอื่นยังรอหารือ; รายการmissing/riskไม่ใช่Requirementsใหม่. Runtime acceptanceที่ยังเหลือคือ PostgreSQL concurrency/rollback, authenticated workflows, Browser/session/responsive, Google/SMTP, Storage/PDF/OCR/NLP และProduction. Public Mentor saveยังหมุนtoken; responseหายใช้Student resendเดิม. เก็บInternship history/role queues/Admin counts ไม่แปลงข้อมูล. ไม่เริ่มRegister/โมดูลใหม่ ไม่Commit/Push/Reset/Clean และไม่แก้ทก.01รอบนี้.


## การแก้ไขเฉพาะจุดหลังตรวจ cleanup — 14 ตุลาคม 2026

กู้ข้อความภาษาไทยส่วนที่เสียเป็น `?` จากต้นฉบับในบริบทงาน และเขียนใหม่ตาม Source/ผลตรวจที่ยืนยันได้ บันทึกเป็น UTF-8; ประวัติด้านล่างเก็บไว้ครบ.

ตัวเทียบ CHECK ใน `initialize.js` รักษาวงเล็บ, casts, identifiers และ string literals. หากข้อความนิยามต่างกัน จะให้ PostgreSQL parse ทั้งสอง CHECK บน session-local temporary table ที่ใช้ชนิดคอลัมน์และ collation เดียวกัน แล้วเทียบ canonical expressions. ตารางจริงและ constraints เดิมไม่ถูกแก้. Validation state ต้องตรงกัน; นิยามที่พิสูจน์ความเท่ากันไม่ได้ถือเป็น Schema Drift. ข้อผิดพลาดระหว่าง parse ทำให้ initialization rollback.

Focused verification ผ่าน CHECK เดิม 102 รายการและ integrity definitions รวม 109 รายการ; `(a AND b) OR c` กับ `a AND (b OR c)` ไม่ถูกมองว่าเท่ากัน ตรวจ string literals, whitespace และ NOT VALID ด้วย. ตรวจ Models 503 คอลัมน์ผ่าน และไม่มี temporary probes เหลือ. รอบแก้นี้ไม่รัน db:init/db:reset/db:verify-empty, migration, backup/restore หรือ full regression; ผลสร้าง schema ว่างด้านบนเป็นหลักฐานจากงาน cleanup ก่อนหน้า.

Prepared READMEs ยังมีคำสั่ง migration/installer/backup และชื่อไฟล์เดิมที่เลิกใช้ เป็น historical documentation ไม่มี runtime imports. `docs/audits/evidence/contracts.cjs` ยังอ่าน static-scan เดิมที่มี 112 paths ถูกลบ จึงไม่ใช่ audit generator ที่ใช้กับ Source ปัจจุบันได้โดยตรง. ไม่แก้ historical evidence ในงานนี้; ใช้ README/Handoff ปัจจุบันสำหรับ setup.

Operational scripts ที่ถูกลบ: คู่ `backupGoogleOAuth026.js` / `lib/googleOAuth026Backup.js` ต้องให้ผู้ใช้ตัดสินใจว่าจะเก็บความสามารถ backup/restore ทั่วไปในเครื่องมือใหม่หรือเลิกใช้ทั้งหมด เพราะ implementation เดิมผูกกับ 026/source hash/ledger. `verifyStudentProfileRestore.js` / `lib/studentProfileRestoreVerification.js` เลิกใช้ได้ใน workflow ปัจจุบัน เนื่องจากเป็นการตรวจ archive และ snapshot ของ Phase 2B.2 เดิม. `prepareStudentProfilePhase2AReference.js` เป็น generator ของรายงาน preparation เก่า จัดเป็นเครื่องมือประวัติที่เลิกใช้แล้ว. ทั้งห้าไฟล์ไม่มี runtime caller และไม่มีการ restore/delete เพิ่ม.

## Historical Project Documentation

ส่วนนี้รักษา README เดิมทั้งชุดเป็นประวัติ ไม่ใช่ setup/current status: ตัวเลข through-016/017–021 pending, Profile acceptance pending และ NLP 2 failing tests เป็น snapshots เก่าที่ถูก supersede เฉพาะประเด็นที่มีหลักฐานล่าสุดข้างต้น ผล pytest 30 PASS มาจาก harness ที่เข้า FastAPI lifespan; ไม่ได้หมายความว่า FAQ quality/website chatbot bridge เสร็จแล้ว สถานะ Staff/Teacher/Head/Mentor ที่ไม่มีหลักฐานใหม่ยังคงเดิม

<details>
<summary>README เดิมถึง 10 ตุลาคม 2026 — feature matrix, workflows และ acceptance history</summary>


**Latest investigation — Scenario K date boundary, 2026-10-10: IMPLEMENTED / NEEDS VERIFICATION.** Actual final run `a76f101314ab4cd283c5a1724b9f7e9e` passed Preflight and Cleanup Verification; Cancellation stopped at K (**24 PASS / 1 FAIL**, D passed), and the six dependent stages were BLOCKED. K's Bangkok date-only fixture became `2026-10-10` at `2026-10-09T17:17Z`; the existing API parses it as midnight UTC and correctly rejects that future instant. The previous 28-pass run was before Bangkok midnight. Fixed only the browser fixture to use the current UTC calendar date; all K preservation assertions and production business rules remain intact.

Actual local checks: Backend **202 PASS / 0 FAIL / 17 SKIP**, Frontend **248 PASS / 0 FAIL / 2 SKIP**, date/Company Response regression **27 PASS** (included in Backend), build **123 modules PASS**, JS syntax / three PS parses / diff check PASS. These are local checks, not a new nine-stage acceptance result. New evidence: `logs/staff-cancellation-k-date-fix-20261010/`. [Current failure, comparison, cleanup and verification report](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md#scenario-k-date-boundary--2026-10-10). Replay the existing final runner from the repository root in Windows CMD:

```cmd
powershell.exe -NoProfile -File backend\test\runStaffCancellationFinalAcceptance.ps1
```

Older review entries below are historical snapshots. Do not mark VERIFIED until all nine fresh stages pass with exit 0.

**Latest review — 2026-10-10: IMPLEMENTED / NEEDS VERIFICATION.** Actual final run `6d835dc61fc248d7974b63fd4a2a598a` passed **all 28 Cancellation Chrome scenarios**, including J/UI. Documents failed before dismissal because the test expected initial focus on Cancel while the shared modal explicitly focuses Confirm. Corrected the test contract; production modal/cancellation/API behavior is unchanged. Cleanup failed because the Document PowerShell ownership record is missing, not because the validator observed a remaining resource. Reproduced native stderr interrupting the old PowerShell pipeline before child cleanup; the final runner now captures child streams through a tested native-process controller, waits for exit and preserves the real exit code and diagnostics.

New local results: Backend **194 PASS / 0 FAIL / 17 SKIP**, Frontend **248 PASS / 0 FAIL / 2 SKIP**, helper/evidence **46/0/0**, focused DOM **97/0/0**, build **123 modules PASS**, JS syntax / three PowerShell parses / diff check PASS. Docker ownership query was denied in Codex, so the old PostgreSQL resource state remains **UNVERIFIED**; no resource was deleted. All 15 original evidence files retain their hashes. New logs: `logs/staff-cancellation-document-cleanup-fix-20261009/`. [Current Document/cleanup diagnosis, files and limits](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md#document-initial-focus-and-native-stderr-cleanup-fix--2026-10-10).

Replay every suite once from the repository root in an authorized ordinary Windows CMD terminal; each invocation creates a fresh GUID evidence directory and keeps previous evidence:

```cmd
powershell.exe -NoProfile -File backend\test\runStaffCancellationFinalAcceptance.ps1
```

Inspect `final-summary.json`, `process-result.json`, browser/ownership cleanup records and suite logs before accepting VERIFIED. Earlier updates below describe prior snapshots.

**Latest acceptance fix — 2026-10-09: 2.3.2 (2) IMPLEMENTED / NEEDS VERIFICATION.** Actual Chrome evidence `logs/staff-cancellation-browser-4ee57f6f59b448de9d9cc45cab350b8b` contains **25 passing scenarios / J failed / UI unexecuted**; D now passes. J used an unregistered Student list URL; corrected to `GET /api/coop-requests/me` and corrected its subsequent cancelled-history check to `PATCH /api/coop-requests/:id/cancel`. Added explicit `C-advisor_review` coverage reporting. Document DOM regression also demonstrated opener focus loss on Back/Escape; document callers now pass their opener to the existing shared modal. No business-rule, authorization, migration or persistent-database changes.

Current executed checks: Backend safe units **188 PASS / 0 FAIL / 17 SKIP**, Frontend **248 PASS / 0 FAIL / 2 SKIP**, build **123 modules PASS**, focused contract/evidence tests **14/0/0**, JavaScript syntax and three PowerShell AST parses PASS. The new one-command runner was refused at script loading by this session's execution policy, exit 1; **no new Chrome/SQL suites or owned resources were started**, and no policy was changed. [Current diagnosis, files, evidence and acceptance rules](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md#scenario-j-contract-fix-and-final-acceptance-runner--2026-10-09).

From the repository root in an ordinary Windows CMD terminal already authorized to run the project scripts:

```cmd
powershell.exe -NoProfile -File backend\test\runStaffCancellationFinalAcceptance.ps1
```

It runs preflight → Chrome Cancellation → default Chrome Documents → focused disposable SQL → full disposable Backend → Frontend including disposable saved-data regression → build → evidence validation → cleanup verification. Each invocation owns `logs/staff-cancellation-final-<guid>/`; inspect `final-summary.json`, `test-counts.json` (including explicit optional skips), suite logs, screenshots and cleanup records. Earlier sections below retain historical results.

**Latest Chrome cancellation preparation — 2026-10-09:** Scope **2.3.2 (2) IMPLEMENTED / NEEDS VERIFICATION**; **CHROME E2E IMPLEMENTED — EXECUTION PENDING**. The existing CDP/Node/disposable PostgreSQL runner now supports `-Cancellation` (27 planned subtests) and read-only `-CheckEnvironment`; default document mode remains separate. New executions: Backend units **148 PASS / 0 FAIL / 17 SKIP**, Frontend DOM **233 PASS / 0 FAIL / 2 SKIP**, build **123 modules PASS**, JavaScript syntax **245 files PASS**, PowerShell parse PASS. The user reports earlier focused PostgreSQL **46/0/0** and Full Backend **241/0/1**, exit 0; these are user-supplied historical evidence, not new Codex runs. PowerShell child execution is blocked by execution policy in this session; known Docker/Chrome restrictions were not bypassed. No new SQL/Chrome PASS is claimed. [Matrix, artifacts, manual fallback and exact Windows CMD commands](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md#chrome-cancellation-acceptance-preparation--2026-10-09). Earlier sections below are historical snapshots.

**Student cancellation SQL fixture fix — 2026-10-09:** Confirmed the failing owner fixture used `@fixture.invalid`, which the unchanged Student Model rejects. Corrected only its test identity/email to a UUID suffix with `@email.kmutnb.ac.th` and strengthened audit/ownership/integrity assertions. New focused Backend units: **40 PASS / 0 FAIL / 0 SKIP**; Model validation, syntax and diff check PASS. User-reported pre-fix PostgreSQL: **44 PASS / 2 FAIL / 0 SKIP**. Post-fix SQL and Browser Acceptance remain **NOT VERIFIED**, scope **2.3.2 (2) IMPLEMENTED / NEEDS VERIFICATION**; Docker named-pipe access is still denied in Codex. [Root cause and Windows CMD replay](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md#student-cancellation-fixture-root-cause-fix--2026-10-09).

**Docker environment follow-up — 2026-10-09:** The user reports Docker Client/Server 29.7.2 and WSL working from ordinary Windows CMD. The current Codex PowerShell session still receives `permission denied` opening `dockerDesktopLinuxEngine`; Docker calls stopped immediately afterward. Local configuration selects the `unelevated` Windows sandbox; restricted-token access is a plausible explanation, not a proven pipe ACL diagnosis. PostgreSQL and Chrome cancellation acceptance remain **NOT VERIFIED**, scope **2.3.2 (2) IMPLEMENTED / NEEDS VERIFICATION**. No application/test changes or new suite execution in this follow-up. See [current session comparison and actual Windows CMD replay commands](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md#codex-access-follow-up--2026-10-09).

FITM-INTERN supports student co-op administration: profiles, company/job discovery, requests, project advisors, topics, private project files and student workplace feedback. Several departmental, Mentor and academic-assessment workflows remain unfinished.

**Final acceptance recheck — 2026-10-09:** Backend **144 PASS / 0 FAIL / 17 SKIP**, Frontend **231 PASS / 0 FAIL / 2 SKIP**, build **123 modules PASS**, syntax **242 files PASS**. Existing cancellation source/tests were preserved; no application bug was demonstrated or refactoring performed. Docker Desktop/WSL processes are present, but both Docker named pipes and WSL status enumeration return access denied in this session. Installed Chrome **154.0.8037.98** is confirmed by file metadata; an attempted Chrome smoke command was rejected before execution by automatic approval review (`blocked by policy`), so no Chrome E2E passed. Scope **2.3.2 (2) remains IMPLEMENTED / NEEDS VERIFICATION**. Historical Backend 357 reconciles to **139 unit + 218 integration checks**; current 144 is **139 original + 5 new unit checks**, with all historical root tests still discovered. See [latest diagnosis, count comparison and replay steps](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md#final-acceptance-recheck--2026-10-09).

**Production ready: NO.** Current phase **2026-10-09 Asia/Bangkok**: Department Staff request cancellation — official requirement **2.3.2 (2), IMPLEMENTED / NEEDS VERIFICATION**. Existing Staff document menu now includes request search/status filters/pagination, detail/history and reasoned cancellation with stale status/timestamp checks. Student detail reads the saved reason and actor. Current executed results: Backend **144 PASS / 0 FAIL / 17 SKIP**, Frontend **231 PASS / 0 FAIL / 2 SKIP**, build PASS. Docker engine access is denied in this session; new PostgreSQL cases and real Chrome acceptance are **NOT VERIFIED**. No schema/persistent-data changes. See [cancellation audit and acceptance](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md), [Project Development Status](#project-development-status) and [HANDOFF_fitm-intern.md](./HANDOFF_fitm-intern.md). Earlier calendar SQL/Chrome evidence remains historical. Official university templates/PDF, scoring rubrics, real SMTP and persistent migration rollout remain pending.
The earlier Daily Log / Weekly Mentor Review session implemented and verified disposable PostgreSQL and real Chrome workflows. Students save daily entries and submit complete weeks; verified Mentors review each batch. Historical results: Backend 293 PASS/0 FAIL/0 SKIP; Frontend 184 PASS/0 FAIL/1 existing SKIP; Daily SQL 21 PASS; Daily/Mentor Chrome 12 PASS. Current session results appear below. Persistent migration 018 and real SMTP remain pending. [Earlier implementation and acceptance](docs/DAILY_LOG_WEEKLY_MENTOR_ACCEPTANCE.md).

## Architecture

```text
Browser: Vite multipage HTML/CSS/JavaScript + Axios
  -> Express REST API + JWT / scoped email-verification tokens
     -> Sequelize + Umzug -> PostgreSQL 16
     -> private backend storage / intern_storage volume
     -> FastAPI NLP: PyThaiNLP, TF-IDF/cosine matching, Tesseract OCR
```

Docker Compose provides frontend, backend, PostgreSQL, NLP and pgAdmin. Job ranking and Resume OCR have Express-to-NLP clients. The FastAPI FAQ chatbot is a separate endpoint; the website chatbot currently displays a placeholder response. NLP uses classical models, not an LLM.

| Component | Source | Technology |
| --- | --- | --- |
| Frontend | `frontend/src/pages`, `src/api`, `src/styles` | Vite 8, JavaScript, Tailwind CSS 4, Axios |
| Backend | `backend/src/routes`, `controllers`, `services`, `models` | Node.js, Express 5, Sequelize 6, JWT, Multer, Nodemailer |
| Migrations | `backend/src/db/migrations` | Umzug 3, ledger `sequelize_meta` |
| NLP | `nlp-service/app`, `data/processed/chatbot/faq_seed.json` | FastAPI, PyThaiNLP, scikit-learn, Tesseract |
| Development/runtime | `docker-compose.yml`, component Dockerfiles | Docker / Docker Compose |
| Staging helper | `deploy.sh` | Pull, build, migration and health steps; not run by this audit |

## Roles and canonical workflows

| Role | Current responsibilities and limits |
| --- | --- |
| Student | Password registration/login, own profile, company discovery/matching, requests, prerequisites, Mentor records, project-advisor requests, topic/files and workplace evaluation |
| Teacher | Login/profile, project-advisor queue/accept/reject, own class-advisee request decisions and project-advisee supervision scheduling |
| Department Head | Teacher identity with explicit `is_department_head`, live DB authorization and department scope; login/request-decision dashboard implemented; permitted Teacher administration remains backend only |
| Department Staff | Login/document dashboard, all-state request list/detail/history and eligible cancellation UI; approved document queue, Cooperation Letter drafts/generated dev previews/history; recruitment remains backend only; never a request approval stage |
| Mentor | Single-use profile verification, separate weekly-batch review links and separately scoped original/substitute appointment confirmation; academic scoring remains unfinished |
| Company/Public | Public recruitment form and email verification; no Company management portal |

**Co-op Request:** Student submission -> Class Advisor -> Department Head -> Approved / Rejected. Department Staff may view/history/cancel eligible pending requests and is **not an approval stage**. Legacy `staff_review` is retained for historical compatibility.

**Project Advisor:** Student selects an active Teacher -> pending request -> that Teacher explicitly accepts/rejects. Only acceptance sets `students.coop_advisor_teacher_id`. Pending replacement preserves request history; stale decisions cannot confirm an old selection. Confirmed replacement is a separate unimplemented workflow. The old Head direct-assignment endpoint returns 409.

`advisor_teacher_id` is the separate **class advisor** selected by the Student. Teacher-directory loading failure must preserve it. Project-topic saving works with no advisor, pending, rejected or confirmed advisor.

**Recruitment:** Public form -> Turnstile Siteverify -> transactional Company/submission/jobs/work modes -> verification email -> `pending_review` -> Staff backend publish/reject. Unverified/pending jobs do not appear in Student matching. SMTP failure preserves the submission and supports limited resend recovery; real browser/inbox acceptance remains pending.

## Earlier feature status summary

The full requirements matrix below supersedes these earlier area summaries. Historical WORKING means connected application layers with relevant automated/read-only evidence, and does not establish full official-scope completion or every real-browser interaction.

| Area | Status | Notes |
| --- | --- | --- |
| Student password registration/login | PARTIAL | Real bcrypt/JWT APIs and pages; successful existing-user browser acceptance pending |
| Student authenticated reads / Teacher directory / company search | WORKING | Owner/actor guards, real models and safe directory/search projections |
| Profile, profile image, class-advisor selection | PARTIAL | Real API/storage flows; advisor-preservation regressions pass; complete persistence/browser acceptance still needed |
| Resume | PARTIAL | PDF upload, metadata, replacement, native text and OCR implemented; post-commit retention tests pass; complete browser/SQL/provider acceptance remains |
| Skills/Resume job matching | PARTIAL | Connected to real NLP, published jobs only; expiry filtering omitted |
| Student request create/list/detail/cancel/history | WORKING | Request/delivery/audit persistence and ownership tested |
| IT/INE prerequisite snapshots | WORKING | Five canonical courses, program switching, grades and saved history |
| Complete request approval UI workflow | PARTIAL | Student, Class Advisor and Head decision UI connected; authorized real Local Head HTTP/SQL acceptance passes; real browser acceptance remains pending |
| Project-advisor request workflow | PARTIAL | Student/Teacher UI connected; isolated and Local credential/authenticated HTTP/SQL acceptance pass; real browser acceptance pending |
| Project topic | WORKING | Owner-scoped create/edit/read-back, independent of advisor confirmation |
| Project Book / Poster | WORKING | Private storage, replacement and authenticated Blob preview; real browser/native preview pending |
| Student Company Evaluation | WORKING | Dedicated table, five 1–10 scores, comment, total/average and all eight real context sources; migration 015 applied on Local |
| Student Mentor management / verification | PARTIAL | CRUD, email/resend and token-confirmation page implemented; fresh live acceptance pending |
| Staff request cancellation | IMPLEMENTED / NEEDS VERIFICATION | Existing pending-only API connected to Staff search/detail/shared reason modal; unit/DOM/build pass; current PostgreSQL/Chrome acceptance blocked by Docker permission |
| Staff recruitment / Head Teacher administration | BACKEND ONLY | Authorization and SQL operations tested historically; corresponding administration pages absent |
| Department Head request frontend | PARTIAL | Login/live Head guard, scoped request list/detail/Class history and final approve/reject connected; Local HTTP/SQL acceptance passes; browser and other Head menus remain pending |
| Teacher Class Advisor frontend | PARTIAL | Own request list/detail/course snapshot/history, approve to Head and reasoned reject connected; automated and Local HTTP/SQL acceptance pass; real browser pending |
| Teacher project-advisor frontend | PARTIAL | Login, own queue, accept/reject/reason and refresh implemented; guarded Local credential helper/API acceptance pass; browser acceptance pending |
| Staff frontend | PARTIAL | Login, document queue/search/filter/pagination/detail, metadata/version/history, preview/download/print controls connected; real browser pending |
| Cooperation Letter document processing | PARTIAL | PostgreSQL drafts/frozen snapshots/revisions and authenticated server-rendered dev HTML pass Local HTTP/SQL; approved official template/PDF issuance pending |
| Company Response / Placement Letter | WORKING (development HTML) | Staff response/history and versioned Placement verified on disposable PostgreSQL + real Chrome; completed Cooperation Letter/persisted acceptance required; official PDF and persistent 017 rollout pending |
| Public recruitment through publication | PARTIAL | Submission/verification implemented; inbox acceptance and Staff UI missing |
| Daily Log / Weekly Mentor Review | WORKING (development; disposable verified) | Daily working/nonworking records, weekly snapshots/revisions and verified Mentor capability review pass PostgreSQL + real Chrome; persistent 018 rollout and real SMTP acceptance pending |
| Company transfer / landing jobs and chatbot | MOCK / UI ONLY | DOM/demo behavior; no corresponding persistent end-to-end flow |
| FastAPI FAQ chatbot | BACKEND ONLY | Endpoint runs, but two existing tests fail and document-intent quality needs review; no Express/website bridge |
| Google login button | MOCK / UI ONLY | Placeholder; OAuth callback/account/JWT flow NOT STARTED |
| Supervision visit results 1–2 | WORKING (development; disposable verified) | Confirmed appointment → draft → completed; exactly two private images, retained revisions and Student read-only results |
| Staff activity calendar | WORKING (development; disposable verified) | Monthly/list calendar, drafts/publication/cancellation, Student read-only visibility, duplicate/stale protection and immutable audit; migration 021 persistent rollout pending |
| Academic scores, official document issuance/PDF, Internship Report | NOT STARTED / BLOCKED | Approved templates, scoring rubrics and logbook compilation remain unfinished |
| Production deployment | PARTIAL | Development Compose and staging helper exist; current VM/schema/HTTPS readiness unverified |

Company Evaluation context comes from authenticated Student name/code/major, current owner Mentor name/position, exactly one owner request in `approved/document_issued/in_progress` (company snapshot first, linked Company fallback), that request's work dates, and the evaluation's last saved timestamp. Zero/multiple accepted requests and missing real values display `-`.

Project Book accepts PDF up to 10 MB; Poster accepts PDF/PNG/JPEG up to 10 MB. Server validates extension, MIME, signatures, size, ownership and storage paths. Resume is a separate PDF flow. Files are not served through public storage URLs.

## Local development setup

Use Windows with Git and Docker Desktop/Linux containers, or an equivalent Docker environment. Environment templates now exist at `.env.example`, `backend/.env.example` and `frontend/.env.example`. For a new checkout, copy each template to its corresponding `.env` **only if the destination does not already exist**, then configure private values.

| Environment | Important variable names |
| --- | --- |
| Root / PostgreSQL | `POSTGRES_PASSWORD` |
| Backend / database | `NODE_ENV`, `PORT`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` |
| Auth / origin / storage | `JWT_SECRET`, `JWT_EXPIRES_IN`, `FRONTEND_URL`, `STORAGE_ROOT` |
| Backend -> NLP | `NLP_SERVICE_BASE_URL`, `NLP_SERVICE_TIMEOUT_MS`, `NLP_OCR_TIMEOUT_MS` |
| Email / recruitment | `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM`, `RECRUITMENT_SUBMISSION_ENABLED` |
| Turnstile | `TURNSTILE_SECRET_KEY`, `TURNSTILE_EXPECTED_HOSTNAME`, optional `TURNSTILE_EXPECTED_ACTION`, `TURNSTILE_TIMEOUT_MS` |
| Browser | `VITE_API_URL`, `VITE_TURNSTILE_SITE_KEY` |

All `VITE_*` values are public browser configuration. Never put private keys or credentials there. Backend DB settings must match Compose PostgreSQL; `DB_HOST=postgres` is the internal service name. The configured frontend origin must match the browser URL. The latest audit found an unset root `POSTGRES_PASSWORD` interpolation warning in its shell; existing PostgreSQL remained healthy. Configure it before a fresh start/recreation.

```powershell
docker compose config --quiet
docker compose up -d --build
docker compose ps
docker compose exec -T backend npm run db:migrate:status
```

These are development setup instructions, not actions performed by the audit. Startup authenticates the DB and does not call Sequelize sync. For a fresh database, review/configure the intended target before applying migrations. For an existing database, inspect its ledger/schema and take a fresh backup before any separately authorized rollout; never reset it or assume another environment has Local's state.

| Service | Container | Main local URL/port |
| --- | --- | --- |
| Frontend | `intern_frontend` | [localhost:5173](http://localhost:5173) |
| Backend | `intern_backend` | [localhost:5000](http://localhost:5000), [DB health](http://localhost:5000/health/db) |
| PostgreSQL | `intern_postgres` | localhost:5432, database `intern_system` |
| NLP | `intern_nlp_service` | [health](http://localhost:8000/health), [API docs](http://localhost:8000/docs) |
| pgAdmin | `intern_pgadmin` | [localhost:5050](http://localhost:5050) |

Main pages: `/login.html`, `/register.html`, `/teacher-login.html`, `/src/teacher_coop/teacher_coop.html`, `/department-head-login.html`, `/src/department_head/department_head.html`, `/staff-login.html`, `/src/department_staff/department_staff.html`, `/src/student_coop/student_coop.html`, `/src/mentor_coop/mentor_verify_user.html`, `/src/recruit_student/recruit_student.html`, `/src/recruit_student/recruit_verify_email.html`. Email-verification links require a current authorized token; do not record/reuse tokens.

Teacher login uses existing `/api/teachers/auth/login` and `/me` APIs. Project-advisor lists/decisions use `/api/teachers/project-advisor-requests`; status filters are pending (default), confirmed and rejected. Separate Teacher sessionStorage preserves the Student session. Local password login and authenticated Student -> Teacher -> Student read-back have now passed with existing faculty; real browser acceptance remains pending.

Teacher **อนุมัติคำร้องสหกิจ** uses existing `/api/teachers/coop-requests` list/detail and `/:id/approve|reject` APIs. Only the authenticated Student class advisor (`advisor_teacher_id`) may decide `advisor_review`; approval stops at `department_head_review`, rejection requires a persisted history reason. Project-advisor identity grants no request approval authority. Shared confirmation/toast/loading and server refresh are used. [Class Advisor Chrome checklist](docs/TEACHER_CLASS_ADVISOR_MANUAL_ACCEPTANCE.md) tracks the pending browser acceptance.

Head login/profile and request actions use existing `/api/department-head` APIs and the Teacher session. Backend requires a live active Teacher with `is_department_head=true` and valid department scope; position/name/email/client flags do not authorize. Only `department_head_review` can become `approved` or `rejected`; named Class approval history is shown and successful decisions reload server state. See [Head Chrome checklist](docs/DEPARTMENT_HEAD_COOP_REQUEST_MANUAL_ACCEPTANCE.md) for authorized account preparation and pending browser acceptance. The request dashboard does not imply all Head menus are complete.

Staff **จัดการเอกสาร** uses existing password login/live Staff guards and a separate session. `/api/staff/document-requests` supplies eligible request search/list/detail; request-owned documents use frozen snapshots, optimistic versions, revisions and authenticated preview/download. The new Company Response form records acceptance/rejection and reasoned corrections with history. Placement creation requires completed Cooperation Letter processing and persisted acceptance; corrections are locked once a Placement draft exists. Both letters remain development HTML and do not set `document_issued`. Schema 016 Cooperation Letter processing remains available before 017 rollout. Official templates/PDF are pending. See [Company Response / Placement acceptance and Chrome checklist](docs/COMPANY_RESPONSE_PLACEMENT_ACCEPTANCE.md).

Local credentials are provisioned explicitly with `npm run dev:teacher-credential` (or `-- restore`). It requires `NODE_ENV=development`, an existing active `TEACHER_TEST_ID`, environment-supplied `TEACHER_TEST_EMAIL` / `TEACHER_TEST_PASSWORD`, and an absolute `TEACHER_TEST_BACKUP_PATH` outside the repository. It updates only email/password hash through the Teacher bcrypt hook, preserves faculty/name/privilege/timestamps, records original values before writing, and refuses stale restore. It never inserts Teachers, changes migrations or runs automatically in production/startup. Current Local account/private recovery instructions and the pending Chrome checklist are in [Teacher manual acceptance](docs/TEACHER_PROJECT_ADVISOR_MANUAL_ACCEPTANCE.md); no plaintext password is stored in the repository.

## Database migrations

**Historical persistent Local verification: 17 executed, through 016**, on 2026-10-07. That session had zero pending migrations at that time. The checkout now includes 017–021; no persistent rollout occurred in the supervision/calendar sessions. This includes 001–009, 007a and 010–016. Historical authorized migration 016 added two tables while preserving earlier application data.

Those are historical persistent counts. On 2026-10-08 migration 017 was verified through apply/rollback/reapply on isolated disposable PostgreSQL: 18 executed / 0 pending there. It has not been applied to existing Local/staging/production databases; their current counts were not inspected by this verification.

| Migration | Purpose |
| --- | --- |
| 007a | Conditional missing-base-table creation; does not repair arbitrary existing schema drift |
| 008–009 | Resume extraction metadata; request Company/Job links |
| 010 | Preserve one canonical StudentFile storage-path UNIQUE, remove redundant equivalent constraints |
| 011 | Explicit Head privilege and role review/audit tables |
| 012 | Persist prerequisite snapshots and direct Advisor -> Head request workflow |
| 013 | CoopProject topic and one current Book/Poster per Student/category |
| 014 | Immutable project-advisor request/history and Teacher confirmation |
| 015 | Dedicated CompanyEvaluation, one editable row per Student |
| 016 | Request-owned documents, frozen snapshots, versions, generated dev content and Staff revision/audit history |
| 017 (disposable verified; persistent rollout pending) | Request-owned Company Responses, generated Cooperation Letter evidence, immutable correction history; Placement reuses 016 document tables |
| 018 (disposable verified; persistent rollout pending) | Daily logs, immutable weekly submission/review snapshots, events and separate Mentor review capabilities |
| 019 (persistent rollout pending) | Supervision appointments, immutable version history, hash-only single-use confirmation capabilities; composite request/Mentor ownership FKs |
| 020 (disposable verified; persistent rollout pending) | Supervision results/images/revisions, exact two-image completion, immutable evidence, version/identity constraints and appointment protection |
| 021 (disposable verified; persistent rollout pending) | Coop activities and immutable named history; publication/private notes, idempotency keys, active duplicate index, protected cancellation/version transitions and populated rollback refusal |

Important FK/unique constraints were checked on Local. StudentFile storage has exactly one canonical storage-path UNIQUE; required Resume/project-category uniqueness remains present. A previous StudentFile fingerprint anomaly is unresolved and outside current scope. The full audit's read-only baseline/final comparison matched all 20 application tables, including three StudentFiles and their current aggregate fingerprint; no rows or files were changed.

Historical Local verification recorded zero Staff accounts, one authorized Head flag on existing faculty **ผศ.ดร.ขนิษฐา นามี**, and 23 Teachers. These counts were not rechecked in this session. Temporary Head acceptance credentials were restored then; manual login needs authorized provisioning with the existing helper. Runtime authority uses the live DB flag and department scope. Current VM migration/schema/availability was not inspected.

## Testing and acceptance

The earlier full repository audit recorded backend **210 passed** / frontend **96 passed + 1 browser skip**, and NLP **14 passed / 2 failed**. Role/document continuations have newer regression, build and Local acceptance evidence in HANDOFF. The NLP limitation is unchanged. Integration checks use guarded disposable databases; real browser evidence is tracked separately.

The two NLP chatbot tests use `TestClient(app)` without entering FastAPI lifespan, leaving the classifier untrained. They remain failing; no source/test fix was made. A running document question also returned a different low-confidence intent and fallback, so endpoint HTTP 200 is not an intent-quality PASS.

```powershell
# Existing isolated backend runner; never point integration tests at persistent Local:
powershell -NoProfile -File backend/test/runIsolatedWorkflow.ps1

# Frontend: provide a guarded disposable COOP_UI_DISPOSABLE_DATABASE_URL
# to include SQL acceptance; otherwise those optional tests skip:
node --test --test-isolation=none frontend/test/*.test.js

npm.cmd --prefix frontend run build -- --configLoader native
git diff --check
```

The existing backend runner does not configure every newer evaluation/advisor/project opt-in. Full current acceptance needs their dedicated disposable URLs and 013/014/015 safety markers; the audit used those additional settings. Never enable `RECRUITMENT_INTEGRATION_TEST` against a persistent DB: the legacy test relies on the configured target rather than a strong disposable-name guard.

NLP tests require installed dependencies and the test directory: `python -m pytest -q -p no:cacheprovider`. The standard NLP image does not include tests; the audit mounted source/tests/FAQ read-only into a disposable, network-disabled container.

The initial audit did not run Chrome. Later disposable sessions verified password login, Staff documents, Daily/Mentor review, supervision/results and the activity calendar with real Chrome. Broader profile/project/native preview acceptance and live company/Mentor inbox acceptance remain pending; see the current verification section and the preserved reports.

## Known limitations and deployment boundary

- Matching and published-job prefill/create check published status but omit expiry eligibility. Current Local has 20 published jobs and none expired, which does not remove the source defect.
- A request can be submitted without a class advisor; an incomplete/unknown major is rejected by prerequisite normalization. Missing class-advisor linkage can strand review authority. No change was made.
- Resume storage/extraction is implemented, but final extraction-status persistence can still return 500 after upload metadata commit; the fixed invariant retains the committed physical file.
- FAQ guidance still needs alignment with development-only documents, implemented weekly log review and pending persistent rollout.
- Authentication/project/evaluation projections avoid password hashes, verification secrets and absolute storage paths. Profile/image responses still return an owner-relative `profile_image` storage reference; `/health/db` can expose a raw DB error message on failure. These need review before production.
- Student login/register and Mentor resend lack the dedicated route rate limits found on role login/recruitment. Student JWTs are stored in localStorage. No observed compromise is claimed.
- Compose/Dockerfiles use Vite, nodemon and Uvicorn reload for development, publish DB/pgAdmin/API/NLP ports, and retain pgAdmin development credential defaults. Only PostgreSQL has a Compose healthcheck.
- `deploy.sh` exists and automatically applies pending migrations. It is not a read-only start/status command and was not executed. No Nginx configuration or current HTTPS/domain setup is supplied in this checkout; previous Nginx/VM success is historical evidence.

Production needs separately planned role UI/workflow completion, provider/browser acceptance, runtime/security configuration, HTTPS, backups/restore verification and deployment validation. No deployment is authorized by this README or the completed audit.

## Documentation

[HANDOFF_fitm-intern.md](./HANDOFF_fitm-intern.md) is the authoritative audit/resume point. Its top section supersedes historical migration counts, Staff-approval rules, Head direct project-advisor assignment and old topic/file/evaluation placeholder descriptions. [Tomorrow's review](docs/NEXT_DAY_DEVELOPMENT_REVIEW.md) lists this session's files, tests and manual steps.

## Project Development Status

**Last verified date:** 2026-10-09 Asia/Bangkok. **Phase:** independent Department Staff activity calendar, preserving previous supervision/log/document workflows. Official supervision PDF and academic scoring remain separate blocked phases. The table is based on current source and actual acceptance runs.

Migration files present: `001_create_companies.js`, `002_create_job_submissions.js`, `003_create_job_postings.js`, `004_create_job_posting_work_modes.js`, `005_create_company_access_tokens.js`, `006_add_company_job_indexes_and_checks.js`, `007_create_department_staffs.js`, `007a_create_missing_base_tables.js`, `008_add_resume_extraction.js`, `009_add_coop_request_company_job_links.js`, `010_cleanup_student_file_schema_drift.js`, `011_add_role_workflow_reviews.js`, `012_coop_prerequisites_and_direct_review.js`, `013_add_coop_projects_and_current_files.js`, `014_add_coop_project_advisor_requests.js`, `015_add_company_evaluations.js`, `016_add_coop_documents.js`, `017_add_company_responses.js`, `018_add_internship_logs.js`, `019_add_supervision_appointments.js`, `020_add_supervision_results.js`, `021_add_coop_activities.js` (22 files including 007a).

| Environment | Migration execution state |
|---|---|
| Owned disposable PostgreSQL | 22 executed / 0 pending through 021; empty UP/DOWN/reapply, injected DDL rollback and populated rollback refusal passed |
| Existing Local | Not modified or inspected this session; historical ledger through 016 only; 017–021 rollout remains pending |
| Staging / production | Not accessed; current execution state unknown |

**Actual calendar-session verification:** full disposable Backend **357 PASS / 0 FAIL / 0 SKIP**; Frontend with actual SQL bridges **215 PASS / 0 FAIL / 1 existing Student-prerequisite browser SKIP**. Calendar PostgreSQL **13 PASS / 0 FAIL / 0 SKIP** (12 scenarios + parent), frontend calendar/controller tests **10 PASS**. Real Chrome calendar **13 PASS**, existing Staff documents **12 PASS**, supervision scheduling/results **24 PASS**, each with **0 FAIL / 0 SKIP**. Build **13 HTML entries / 121 modules PASS**, syntax **238 JS files PASS**, PowerShell parser **0 errors**, diff check PASS. See the [review report](docs/NEXT_DAY_DEVELOPMENT_REVIEW.md) for final logs and limits. Counts overlap and must not be summed.

Calendar APIs use `/api/coop-activities`: Staff `GET/POST /staff`, `GET/PUT /staff/:id`, `POST /staff/:id/cancel`; Student `GET /student` and `/student/:id`. Activity title/category/start/end/status are required; descriptions, locations, https meeting links and separate private Staff notes are optional. All dates display as Asia/Bangkok; API date inputs require +07:00 and end after start. Draft publication is explicit. Published activities cannot return to draft; cancellation keeps previously published information visible with a canceled label. Canceled drafts stay private. Edits and cancellation require the current version and a Staff-only reason. Actor identities come from live authenticated accounts. Idempotent creation retries reuse `creation_key`; normalized identical title/start/end conflicts across active activities. There is no automatic attendance policy, academic deadline, supervision merge, public history or private Student-data projection. Categories are descriptive labels, not academic rules. No existing Staff department/term/cohort relationship was available to reuse, so no invented scope was added.

**Historical supervision-session verification:** Backend 344 PASS; Frontend 205 PASS / 1 existing SKIP; result SQL 21 PASS; scheduling/results Chrome 24 PASS; Daily/Mentor and Staff Chrome 12 PASS each. Those earlier counts remain historical evidence.

Teacher result APIs reuse `/api/supervision`: `GET/PUT /teacher/students/:id/appointments/:appointment/visits/:visit/result`, `POST .../complete`, authenticated `GET .../images/:image`. Student `GET /student/appointments/:appointment/visits/:visit/result` and its image route expose only completed results/current images. Teacher reads revisions and old evidence. A confirmed appointment is required before the first draft; drafts can omit fields/images. Completion requires an actual visit date, descriptive outcome and both images. PNG/JPEG uploads are limited to 5 MB each and checked by extension, MIME, byte signature and size. Atomic draft uploads retain committed historical evidence and clean staged files after rollback. All identity/context comes from the saved canonical appointment. Starting a result protects that appointment from rescheduling; cancelled placements freeze further result writes while preserving history. No numeric rubric or official report wording is invented.

Statuses: VERIFIED = complete behavior for that requirement with relevant acceptance actually passed; IMPLEMENTED / NEEDS VERIFICATION = connected source with required acceptance still incomplete; PARTIAL = missing part of the requirement; UI ONLY = placeholder; NOT STARTED = absent; BLOCKED = named prerequisite missing. No overall completion percentage is inferred. Broader requirements stay PARTIAL even if one subflow passes.

### Full Requirements Status Matrix

| Requirement ID | Role | Feature | Status | Evidence / Implemented Files | Remaining Work |
|---|---|---|---|---|---|
| 2.3.1.1 (1) | Student | Email/password registration/login + Google OAuth | PARTIAL | `backend/src/controllers/auth.controller.js`, `frontend/src/pages/login.js`, `register.js`; password login in Chrome fixtures | Google OAuth placeholder; verify registration browser flow |
| 2.3.1.1 (2) | Student | Personal/academic/family/emergency/class advisor/skills profile | IMPLEMENTED / NEEDS VERIFICATION | `studentProfile.controller.js`, Student/Profile models, `student_coop.js` | Full profile fields and provider/file browser acceptance |
| 2.3.1.1 (3) | Student | Resume upload | IMPLEMENTED / NEEDS VERIFICATION | `upload.middleware.js`, `studentProfile.controller.js`, `resumeText.service.js`, upload tests | Native browser replacement/extraction and live OCR acceptance |
| 2.3.1.1 (4) | Student | Resume-based company/job recommendations | PARTIAL | `jobMatching.controller.js`, `nlpMatching.client.js`, NLP matching; `jobMatching.test.js` | Published job expiry eligibility; end-to-end NLP/browser acceptance |
| 2.3.1.1 (5) | Student | Create/cancel Coop Request | IMPLEMENTED / NEEDS VERIFICATION | `coopRequest.controller.js`, request/course/delivery models; SQL/DOM regressions | Full real Chrome create/cancel through Student form |
| 2.3.1.1 (6) | Student | Track request/cooperation/placement status | PARTIAL | `student_coop.js`, request history/company-response read-back; Staff document APIs | Student cooperation/placement artifact status read-back; official issuance |
| 2.3.1.1 (7) | Student | Manage project advisor | PARTIAL | `coopProjectAdvisor.service.js`, migration 014, Student/Teacher pages and SQL bridge | Confirmed replacement policy/flow; complete Chrome request decision |
| 2.3.1.1 (8) | Student | Verify/acknowledge confirmed project advisor | PARTIAL | `student_coop.js` confirmed-advisor display, request read-back | Persisted explicit Student acknowledgement |
| 2.3.1.1 (9) | Student | Manage examination/project topic | IMPLEMENTED / NEEDS VERIFICATION | `studentCoopProject.service.js`, `coopProject.model.js`, project tests | Native browser topic acceptance; topic is independent of advisor confirmation |
| 2.3.1.1 (10) | Student | Record Mentor email/name/position | IMPLEMENTED / NEEDS VERIFICATION | `mentor.controller.js`, `mentor.model.js`, Student Mentor form | Complete Student CRUD/resend browser acceptance and intended-recipient SMTP |
| 2.3.1.1 (11) | Student | Daily work logs + compiled internship logbook | PARTIAL | Migration 018, `internshipLog.service.js`, `studentInternshipLog.js`, SQL/Chrome evidence | Full logbook compilation/export; weekly review has no numeric rubric |
| 2.3.1.1 (12) | Student | Evaluate company/workplace | IMPLEMENTED / NEEDS VERIFICATION | Migration 015, `companyEvaluation.service.js`, `studentCompanyEvaluation.js`, real SQL/DOM bridge | Native Chrome save/edit/read-back |
| 2.3.1.1 (13) | Student | Upload Project Book | IMPLEMENTED / NEEDS VERIFICATION | `studentCoopProject.service.js`, private authenticated file routes, SQL/DOM tests | Native browser upload/preview; this is not final assessment |
| 2.3.1.1 (14) | Student | Upload Poster | IMPLEMENTED / NEEDS VERIFICATION | Same private project-file service, signature/MIME/ownership tests | Native browser PDF/image preview |
| 2.3.1.1 (15) | Student | Documentation/procedure chatbot | PARTIAL | `nlp-service/app` FAQ endpoint; `frontend/src/pages/index.js` placeholder | NLP lifespan/intent tests and authenticated Express/UI bridge |
| 2.3.1.1 (16) | Student | Search workplaces | IMPLEMENTED / NEEDS VERIFICATION | `coopRequest.controller.js`, company search and frontend matching/search adapters | Complete real browser search/filter acceptance |
| 2.3.2 (1) | Staff | Track requests/cooperation/placement | PARTIAL | `staffDocuments.service.js`, `staffDocuments.js`, `staffCoopRequests.js` all-state request tracking; historical document SQL/Chrome | Current all-state tracking browser acceptance; persistent rollout |
| 2.3.2 (2) | Staff | Cancel eligible requests | IMPLEMENTED / NEEDS VERIFICATION | Existing `roleWorkflow.service.js` API, `staffCoopRequests.js`, shared reason modal, current backend/DOM tests and build; [acceptance](docs/STAFF_COOP_CANCELLATION_ACCEPTANCE.md) | New PostgreSQL/race/rollback and real Chrome acceptance blocked by Docker permission; no new migration |
| 2.3.2 (3) | Staff | Manage cooperation/placement letters | PARTIAL | Migrations 016/017, frozen document revisions, HTML preview/download/history | Approved official templates/PDF and issuance/reissuance policy |
| 2.3.2 (4) | Staff | Document-status chatbot | NOT STARTED | No authenticated document-status chatbot service/UI | Owner/role-scoped status query and UI |
| 2.3.2 (5) | Staff | Manage workplace information | PARTIAL | Recruitment publish/reject in `roleWorkflow.service.js`, job review models | Company CRUD administration UI and corresponding backend |
| 2.3.2 (6) | Staff | Coop activity calendar | VERIFIED | Migration 021; `coopActivity.service.js`, `coopActivities.routes.js`, `coopActivities.js`; real SQL/Chrome acceptance, Staff monthly/list and Student read-only views | Separately authorized persistent migration rollout; real deployment acceptance |
| 2.3.2 (7) | Staff | Manage Teacher information | NOT STARTED | Existing Teacher administration endpoints are Head-only | Staff-scoped authorized administration and UI |
| 2.3.2 (8) | Staff | Manage all Student scores | BLOCKED | No academic score model/workflow | Supplied grading rubrics/maxima and scoring policy; Staff score UI |
| 2.3.3.1 (1) | Teacher | Select Students for supervision/project advising | PARTIAL | Explicit project-advisor request acceptance; `coop_advisor_teacher_id` drives supervision | Independent Teacher student-selection/supervision assignment flow |
| 2.3.3.1 (2) | Teacher | Confirm project advisor relationship | IMPLEMENTED / NEEDS VERIFICATION | Migration 014, advisor service, `teacherCoop.js`, SQL/DOM tests | Real Chrome Student request → Teacher decision → Student read-back |
| 2.3.3.1 (3) | Teacher | Search companies and Students | PARTIAL | Active company search; own class/project queues and paged supervision list | Full Teacher search UI/scoped backend |
| 2.3.3.1 (4) | Teacher | Schedule supervision visits 1–2 | VERIFIED | Migration 019, `supervision.service.js`, `supervision.routes.js`, `teacherSupervision.js`; PostgreSQL 20 / Chrome 13 PASS | Separate persistent rollout; visit results/photos are separate requirements |
| 2.3.3.1 (5) | Teacher | Verify Mentor information before supervision | VERIFIED | Live verified Mentor/stamp validation and Teacher review checkbox, frozen identity; SQL/Chrome PASS | Incorrect personal details require correction/reverification |
| 2.3.3.1 (6) | Teacher | Manage substitute Mentor for unavailable original | VERIFIED | Per-appointment nomination/name/email/position/reason; recipient-only capability/history; SQL/Chrome PASS | Intended-recipient SMTP acceptance; global Mentor reassignment is separate |
| 2.3.3.1 (7) | Teacher | Visit 1 result + two photos | VERIFIED | Migration 020, `supervisionResult.service.js`, `supervisionResult.js`; result SQL 21 / combined Chrome 24 PASS | Separate persistent rollout; official PDF is (8) |
| 2.3.3.1 (8) | Teacher | Visit 1 individual PDF with identity/photos/signature names | BLOCKED | Result/photo data retained; no approved university supervision PDF template | Approved template and authorized PDF rendering/signature policy |
| 2.3.3.1 (9) | Teacher | Visit 2 result + two photos | VERIFIED | Same scoped result/image/revision architecture; independent visit 2 SQL/Chrome PASS | Separate persistent rollout; official PDF is (10) |
| 2.3.3.1 (10) | Teacher | Visit 2 individual PDF with identity/photos/signature names | BLOCKED | Result/photo data retained; no approved university supervision PDF template | Approved template and authorized PDF rendering/signature policy |
| 2.3.3.1 (11) | Teacher | Evaluate Students | BLOCKED | No final Teacher assessment workflow | Defined rubric/maxima and authorized evaluation persistence/UI |
| 2.3.3.1 (12) | Teacher | Evaluate workplaces | NOT STARTED | Student workplace feedback is a separate owner-scoped service | Teacher criteria, authorized workplace evaluation and UI |
| 2.3.3.1 (13) | Teacher | Visit 2 Student evaluation | BLOCKED | Visit 2 descriptive result implemented; no academic assessment model | Supplied rubric/maxima and authorized assessment flow |
| 2.3.3.1 (14) | Teacher | Evaluate logbook/Book/work/Poster/examination | BLOCKED | Private Book/Poster uploads are prerequisites only | Rubrics/maxima, logbook compilation and chair + two committee workflow |
| 2.3.3.1 (15) | Teacher | Personal account management | PARTIAL | Password login and safe GET profile; Teacher page display | Teacher self-edit API/UI (Head self-edit is distinct) |
| 2.3.3.1 (16) | Teacher | Approve/reject Coop Requests | IMPLEMENTED / NEEDS VERIFICATION | Canonical Class Advisor API, `teacherCoopRequests.js`, SQL/DOM regression | Full real Chrome decision acceptance; project advisor grants no Class authority |
| 2.3.3.2 (1) | Head | Search Teachers | PARTIAL | Head-only department-scoped Teacher search API and SQL tests | Head Teacher search dashboard |
| 2.3.3.2 (2) | Head | Search Coop Students | PARTIAL | Department-scoped request list/search in role workflow service | Dedicated Student directory/search UI |
| 2.3.3.2 (3) | Head | Assign Coop advisors | BLOCKED | Existing direct assignment returns 409; explicit Student/Teacher confirmation is canonical | Define Head nomination/assignment policy compatible with accepted relationships |
| 2.3.3.2 (4) | Head | Manage Teachers | PARTIAL | Scoped PATCH Teacher with bcrypt hook and live DB Head flag | Head management dashboard and browser acceptance |
| 2.3.3.2 (5) | Head | Personal account management | PARTIAL | Head GET/PATCH profile service/API | Profile editing dashboard and browser acceptance |
| 2.3.3.2 (6) | Head | Approve/reject requests | IMPLEMENTED / NEEDS VERIFICATION | `departmentHead.js`, canonical department_head_review transitions, SQL/DOM tests | Real Chrome Head decision UI acceptance |
| 2.3.4 (1) | Company | Public jobs/contact/location/category/vacancies/allowance/modes/days/CAPTCHA | IMPLEMENTED / NEEDS VERIFICATION | `jobSubmission.service.js`, recruitment validator/Turnstile, transactional jobs/modes; public form | Live Turnstile/SMTP/browser acceptance and publication UI |
| 2.3.4 (2) | Company | Manage own company information | NOT STARTED | Submission/email verification are not an owner management portal | Scoped Company management capability/account, CRUD/UI |
| 2.3.4 (3) | Company | Verify company information | PARTIAL | Company email verification/lifecycle APIs and tests | Company profile verification policy and real inbox acceptance |
| 2.3.5.1 (1) | Mentor | Review/evaluate daily logs as weekly batches | PARTIAL | Migration 018, weekly Mentor feedback/revision UI and SQL/Chrome tests | Numeric weekly evaluation requires supplied rubric; SMTP/rollout pending |
| 2.3.5.1 (2) | Mentor | Verify personal information | VERIFIED | `mentorToken.service.js`, verification controllers/page; original single-use confirmation and Daily Chrome regression PASS | Real intended-recipient SMTP remains unverified |
| 2.3.5.1 (3) | Mentor | Confirm personal information for supervision appointments | VERIFIED | Appointment-scoped identity checkbox, hash-only/versioned single-use link, `mentorSupervision.js`; SQL/Chrome PASS | Real SMTP and separate persistent rollout |
| 2.3.5.1 (4) | Mentor | Verify substitute Mentor for supervision | VERIFIED | Teacher nomination + substitute recipient's explicit identity/named appointment confirmation; SQL/Chrome PASS | Real SMTP and separate persistent rollout |
| 2.3.5.1 (5) | Mentor | Attendance/behavior/absence/leave/lateness | PARTIAL | Student nonworking reasons only in daily logs | Mentor attendance/behavior recording; no invented penalties |
| 2.3.5.1 (6) | Mentor | Final Student/Book/work/Poster evaluation | BLOCKED | Weekly feedback is separate from final assessment | Defined Mentor rubric/maxima and final evaluation workflow |
| 2.3.6.1 | Academic | Total score: Mentor weekly 20% + final 30%; department Book 10% + Poster 5% + overall work/content 25% + examination 10%, chair + two members | BLOCKED | Exact proportions documented; no invented score engine or committee weighting | Supplied rubrics/maxima/committee aggregation; final assessment sources, assignment and total calculation |

### Additional Development Summary

| Date | Feature | Implementation | Tests | Database Migration | Notes |
|---|---|---|---|---|---|
| 2026-10-07 | Advisor/Class/Head/Staff document workflows | Canonical request approval, advisor confirmation, dev cooperation snapshots | Historical reports retained in HANDOFF | Through 016 historically Local | Original faculty/private storage preserved |
| 2026-10-08 (earlier session) | Company Response / Placement | Persisted acceptance before Placement; dev HTML/history | Historical 268 Backend / 175 Frontend / 12 Staff Chrome | 017 disposable only | No official PDF |
| 2026-10-08 (earlier session) | Daily Log / weekly Mentor review | Daily entries, immutable weekly snapshots/revisions/feedback | Historical 293 Backend / 184 Frontend / 12 Daily Chrome | 018 disposable only | No logbook compilation or numeric assessment |
| 2026-10-08 (earlier session) | Supervision appointments 1–2 | Teacher scheduling/reschedule/history; original/substitute scoped identity confirmation; Student read-back | Historical Backend 320 / Frontend 194 (+1 skip); supervision SQL 20 / Chrome 13 | 019 disposable only | Foundation reused by results |
| 2026-10-08 (previous session) | Supervision results 1–2 | Descriptive drafts/completion, exactly two private images, retained revisions, Student read-only view | Backend 344 / Frontend 205 (+1 skip); result SQL 21 / combined Chrome 24; Daily/Staff Chrome 12 each | New 020, disposable only | No persistent DB changes; official PDF/scoring pending |
| 2026-10-09 | Staff activity calendar — 2.3.2 (6) | Monthly/list views, create/edit/publish/cancel, immutable private history and Student publication visibility | Calendar SQL 13 / frontend 10 / Chrome 13; Staff Chrome 12 / supervision Chrome 24 | New 021, disposable only | Persistent database untouched; no commit/push/deploy |
| 2026-10-09 (current) | Staff request cancellation — 2.3.2 (2) | Search/detail/history, required reason and shared confirmation, stale status/timestamp checks, Student saved reason | Backend 144 PASS/17 SKIP; Frontend 231 PASS/2 SKIP; build PASS; current SQL/Chrome NOT VERIFIED | No migration/schema/data change | Docker access denied; no commit/push/PR/deploy |

### Remaining Tasks

- [x] Visit 1/2 result entry, exactly two private supporting photos, role-scoped read/edit and immutable history — 2.3.3.1 (7)/(9).
- [ ] Separately authorized 017–021 persistent rollout after backup/schema review; intended-recipient Mentor SMTP acceptance.
- [ ] Compile/export internship logbook — remaining portion of 2.3.1.1 (11).
- [x] Independent Staff activity calendar — 2.3.2 (6), including Student read-only published activities.
- [x] Staff request-cancellation UI — 2.3.2 (2), implemented with executable unit/DOM coverage.
- [ ] New cancellation PostgreSQL/race/rollback/Student-readback and real Chrome acceptance; Company/Teacher administration dashboards and account editing.
- [ ] Supply official letter/supervision templates before PDF issuance.
- [ ] Supply academic/weekly/final rubrics, maxima and committee aggregation rules before score calculation.
- [ ] Resolve Head advisor assignment policy, Google OAuth, Company owner portal, chatbot bridge/quality and incomplete browser/provider acceptance shown above.

**Known limits:** existing Local cannot use new migrations until separate authorized rollout; appointment confirmation proves mailbox capability possession plus explicit identity acknowledgement, and does not certify attendance. Confirmation links expire after seven days or at appointment time. Appointment edits require a future existing appointment/current version/reason and are blocked once a result exists. Completed results are immutable; post-completion correction and cancellation workflows require separately defined policy. Incorrect personal details require Teacher correction/reissue or original Mentor reverification before recording. Official PDFs, numeric grading and global Mentor reassignment remain pending. The independent activity calendar does not merge private supervision appointments. Next task: finish Staff cancellation disposable PostgreSQL and real Chrome acceptance when Docker access is available; no current VERIFIED claim.

</details>

## Google Login setup and configurable domains — 2026-10-11

<details>
<summary>Historical setup เท่านั้น — migration/test commands และ Login/linking/onboarding status ด้านล่างถูกแทนที่แล้ว ห้ามใช้เป็น setup ปัจจุบัน</summary>

ใช้ Authentication / Google OAuth Development Configuration / Database ด้านบนและ Handoff สำหรับ workflow ปัจจุบัน; เก็บรายละเอียด/ลิงก์ต้นฉบับด้านล่างเพื่อประวัติ ไม่ใช่คำแนะนำให้เปลี่ยน flags/domains หรือรัน runner ที่ถูกลบ.

Source รองรับ GIS Google Login สำหรับ Student, Teacher, Department Head และ Staff; ตอนนี้ยังปิดใน environment เดิม ดู [Acceptance Report](docs/audits/FITM_GOOGLE_OAUTH_ALL_ROLES_IMPLEMENTATION.md) สำหรับ PASS/BLOCKED/NOT TESTED และ [Prepared Migration/Policy](backend/src/db/prepared/google-oauth/README.md) สำหรับสิ่งที่ต้องอนุมัติ

1. อนุมัติและติดตั้ง **prepared 026 เท่านั้น** หลัง backup/restore verification; ไฟล์อยู่นอก Umzug discovery ห้ามใช้การรัน pending migrations ทั้งหมดแทน ไม่ต้องติดตั้ง 019–021 เพื่อเปิด Google Login
2. จัดเตรียม Google Cloud OAuth client แบบ Web และ Authorized JavaScript Origins ให้ตรง `FRONTEND_URL` (HTTPS หรือ localhost HTTP สำหรับ development) ใส่เฉพาะ Client ID ใน backend configuration ไม่ต้องใช้ client secret สำหรับ GIS flow นี้
3. ตั้ง `GOOGLE_ALLOWED_EMAIL_DOMAINS=kmutnb.ac.th,email.kmutnb.ac.th`, `GOOGLE_HOSTED_DOMAIN_POLICY=required`, `GOOGLE_ALLOWED_HOSTED_DOMAINS=kmutnb.ac.th`; ยืนยันค่า `hd` จากบัญชีมหาวิทยาลัยจริงก่อน rollout หากองค์กรมี `hd` ต่างจาก email domain ให้ใส่ค่า `hd` จริงแยกกัน `email_only` อนุญาตเฉพาะตาม email domain แต่ไม่ยืนยัน Workspace ownership
4. หลัง schema/config พร้อมตั้ง `GOOGLE_LOGIN_ENABLED=true`; ตั้ง `GOOGLE_ACCOUNT_LINKING_ENABLED=true` เฉพาะหลังอนุมัติ ownership policy การผูกบัญชีต้องยืนยัน Google และรหัสผ่านบัญชีเดิม ไม่มี email auto-link ไม่มีการสร้าง Teacher/Staff อัตโนมัติ
5. Restart backend ตามวิธี deploy ที่ได้รับอนุญาต แล้วใช้แต่ละ role portal; Frontend อ่าน Client ID จาก `/api/auth/google/config` Student ใช้ Remember Me เดิม Teacher/Head/Staff ใช้ sessionStorage ไม่มีการเพิ่มอายุ JWT

เพิ่มหรือลด domain โดยแก้ comma-separated backend allowlist แล้ว restart backend; เช่นเพิ่มโดเมนที่ได้รับอนุมัติจริงต่อท้ายรายการโดยไม่แก้ business logic ไม่มี wildcard/subdomain inheritance รายการว่างหรือผิดรูปแบบจะปิดการ Login แบบ fail closed บัญชีที่ผูกแล้วต้องผ่าน policy ปัจจุบันทุกครั้ง

Optional role lists: `GOOGLE_ALLOWED_EMAIL_DOMAINS_STUDENT`, `_TEACHER`, `_DEPARTMENT_HEAD`, `_DEPARTMENT_STAFF` ต้องอยู่ใน global list ด้วย ใช้เพื่อจำกัด domain ของ role ที่ได้รับสิทธิ์จาก DB อยู่แล้ว ไม่ใช้ domain กำหนด role

Google-only นักศึกษาใหม่ยัง BLOCKED: ต้องอนุมัติวิธียืนยัน Student ID และ nullable-password/email/model contract ก่อน API onboarding จึงตอบ 503 โดยไม่สร้างข้อมูล บัญชีเดิมที่ไม่มี password ต้องมี administrator-assisted policy ที่ได้รับอนุมัติ ไม่มี endpoint ข้าม ownership check

ทดสอบ source โดยไม่แก้ Development DB:

```powershell
cd backend
node --test test/*.test.js
node scripts/runGoogleOAuthIntegration.js # creates/removes a fresh synthetic PostgreSQL container only
cd ../frontend
node --test test/*.test.js
npm.cmd run build -- --configLoader runner
cd ../backend
node scripts/verifyGoogleLoginBrowser.js # native Edge with MOCK Google/API; not provider E2E
```

Google E2E จริงยัง NOT TESTED และห้ามตีความผล mock/RSA/isolated SQL เป็น production acceptance

</details>
