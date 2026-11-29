# Week 2 — UX/UI & Business Logic Refinement

29 พฤศจิกายน 2026 · Asia/Bangkok · FITM-INTERN / CWIE-IT CoopConnect

## A. Executive Summary

แก้ Source ครบทั้ง 6 งานในขอบเขต Prompt: Recruitment Verification Email ตาม Design Reference ของ Magic Link; รวม S19 เข้า S12 และ S20 เข้า S11 ผ่าน Tabs; ปรับ Form/Company Card/Privacy/Maps Instructions/Responsive/Keyboard; แยก Loading/Eligibility/Saved/Saving/Validation/Network/Auth/Conflict; ประกาศใหม่จาก Authorized Verified Company Session เข้า pending_review โดยไม่ออก Recruitment Token หรือส่ง Verification Email ซ้ำ.

Implementation พร้อมให้ผู้ใช้ตรวจรับ ไม่ใช่ผล Runtime Acceptance. **Week 2 ยังไม่ Completed; ไม่เริ่ม Week 3.**

## B. Git Baseline

- Branch: main; HEAD `f64308d64cf49eb608cfa6c0c9086594c9d144b7`.
- Initial `git status --short` และ `git diff --stat`: ว่าง, Clean (0 Modified / 0 Untracked / 0 Deleted). ไม่มีงานค้างให้ทับ; งานทั้งหมดรอบนี้แยกจากประวัติ Final Activation.
- Final: 16 Modified + 4 Added/Untracked / 0 Deleted; รายการในส่วน H. HEAD ไม่เปลี่ยน; ไม่ Commit/Push/PR/Reset/Restore/Stash/Clean.
- ใช้ Source ปัจจุบันเป็นหลัก: S19/S20/F05 เปิดใช้จากงาน Final Activation แล้ว. ข้อความ Candidate/Policy Pending ในประวัติเก่าถูกแทนด้วย Current Activation เดิม; ไม่เปิด Flags หรือ Apply SQL ซ้ำ. Navigation เมนูแยกใน Source/Baseline ถูกแทนด้วย Tabs ตามคำสั่งใหม่วันที่เดียวกัน.

## C. Task Completion Matrix

| Task | Implementation | Validation | Remaining Issue |
| --- | --- | --- | --- |
| W2-UI-001 | Sender/Subject/HTML Table Layout/Plain Text/Company Province/Security Notice 24h; Initial และ Resend ใช้ Function เดียวกัน | Source/Diff + Syntax | ยังไม่ได้ส่ง SMTP จริงหรือเปิด Gmail/Outlook/Mobile |
| W2-UI-002 | S12 Default / S19 Tab; เอาออกเฉพาะ Sidebar Entry; API/Workflow แยก | Source/Diff + Syntax | Browser/Real Placement Acceptance |
| W2-UI-003 | S11 Default / S20 Tab; ย้าย DOM เดิมและคง S11 ทั้งหมด | Source/Diff + Syntax | Browser/Work Log Regression |
| W2-UI-004 | Scoped Navy/White Cards/Radio Selected Colors/Privacy/Maps Steps/Labels/Wrap/Visible Focus | Source/Diff + Syntax ของ JS | Visual Desktop/Tablet/Mobile/Assistive Technology |
| W2-UI-005 | Loading ก่อนข้อมูล; ไม่มี Form/Card ว่างเมื่อไม่ Eligible; Retry/คำร้อง; Error/Auth/409 แยก; Draft คงอยู่ | Source/Diff + Syntax | Network/Session/Conflict Runtime |
| W2-LOGIC-006 | Session ที่ถูกต้อง + Company Mailbox Evidence → verified Submission / pending_review Jobs; ไม่ออก Token/ส่ง Email ใหม่ | Source/Diff + Syntax | Company → Staff/Admin Review/Concurrency จริง |

## D. Root Cause Analysis

1. Email: `sendCompanyVerificationEmail()` เดิมเป็น `<p>` กับลิงก์ธรรมดาและใช้ SMTP_FROM_NAME/default legacy name; ขณะที่ `sendCompanyManagementEmail()` มี Table Layout/Branding/CTA. แก้เฉพาะ Recruitment Sender Display Name/Subject/Content; ไม่แก้ Global SMTP Defaults/Email ประเภทอื่น.
2. Empty Card/Disabled Form: `mountStudentPlacementWorkspace()` เดิม Append Company Context และ Form เสมอ; `draw()` ซ่อน Form เฉพาะ Saved Data ที่ยังไม่ได้ Edit และ `controls()` Disable ตาม can_save จึงแสดง Card ว่าง/Controls จำนวนมากเมื่อไม่ Eligible. เปลี่ยน Presentation ตาม Phase + Placement + can_save + Saved Data โดยไม่เปลี่ยน Eligibility.
3. Repeated Verification: `companyManagement.service.createSubmission()` เรียก `createCompanyJobSubmission()` เช่นเดียวกับ Public Flow; Helper กำหนด Submission/Jobs เป็น pending_email_verification และออก Token ทุกครั้ง; Controller จึงส่ง Verification Email ทุกครั้ง. แก้โดยส่ง Server-only Ownership Evidence เฉพาะใน withSession Transaction; Default ของ Helper ยังเป็น Public Verification.

## E. UX/UI Changes

| Before | After |
| --- | --- |
| Sidebar แยก S12 และ S19 | เมนูประเมินสถานประกอบการ → S12 (Default) / S19 |
| Sidebar แยก S11 และ S20 | เมนูบันทึกการปฏิบัติงาน → S11 (Default) / S20 |
| Context ว่าง/Form Disabled เมื่อไม่มี Placement | Empty State มี Icon/หัวข้อ/เหตุผล/โหลดใหม่/ไปคำร้อง |
| ข้อความสถานะกับ Form แสดงปนกัน | Loading/Ready/Saved/Saving/Validation/Network/Auth/Conflict แยกกัน |
| S19 Privacy เป็นข้อความต่อท้าย | Consent & Privacy Card คง Checkbox/Policy เดิม |
| S20 Maps Actions ต่อกัน | แยกค้นหา Google Maps / ตรวจรูปแบบ / เปิดลิงก์ที่กรอก พร้อมวิธีเพิ่มสถานที่ |

`studentPlacementTabs.js` ย้าย DOM ครั้งเดียว ไม่ Clone Form หรือ Mount Module ใหม่. S12/S11 Form/Listeners/Draft/Business Logic เดิมคงอยู่; S19/S20 Session/Serial/Beforeunload/Logout Cleanup ใช้ชุดเดิม. ข้าม Tab ไม่ทำให้ Rerun S12 Load หรือโหลด Placement ซ้ำที่โหลดแล้ว. S19/S20 แต่ละชุดโหลด Eligibility ของตนเอง; ไม่ทำให้ Parent Workflow ถูกปิดตามกัน.

Compatibility: `#panel-company-recommendation` → Parent S12 + S19 Tab; `#panel-work-location` → Parent S11 + S20 Tab. Parent Hash เปิด Default Tab. History/Hash Navigation หลัง Live Student Authentication; Sidebar Active ผูก Parent. เปลี่ยนออกจาก S19/S20 Draft ใช้ Shared Confirmation; ร่างยังอยู่ใน Memory จน Refresh/Logout ตามเดิม. 409 ไม่แทนร่างด้วยข้อมูล Server; โหลดใหม่ต้องยืนยันเมื่อมีร่าง.

Accessibility: role tablist/tab/tabpanel, aria-controls/labelledby/selected, Roving Tabindex, Arrow/Home/End + Enter/Space จาก Native Button, Visible Focus; Recommendation เป็น Native Radio Fieldset/Legend เดิม. CSS จำกัดเฉพาะ Workspaces ที่เกี่ยวข้อง; Tabs Wrap, Names/Reasons/URLs Wrap, Form Max Width/Min Width, Reduced Motion. ไม่รับรอง Visual Overflow จนผู้ใช้ทดสอบจริง.

## F. Business Logic Changes

ก่อน: Management Session → CAPTCHA → Create pending_email_verification Submission/Jobs → Token → Email → Verify → pending_review → Staff Review.

หลัง: Management Session → Company Context Check → CAPTCHA → **withSession ตรวจ/Lock Company + Credential ซ้ำ** → Verified Mailbox-bound Credential → Job Validation/Idempotency → Create verified Submission + pending_review Jobs ใน Transaction เดียว → ไม่ออก Verification Token/Recovery Capability ใหม่ และไม่ส่ง Verification Email → Staff/Admin Review ตามเดิม.

- Ownership ใช้ Company จาก Server Session เท่านั้น; Session Digest ผูก Company ID/Email/Purpose/Kind, ตรวจ used_at/revoked_at/expires_at และ email_verified_at. Cookie HttpOnly/Origin Control/15-minute Single-use Link/Explicit Exchange/8-hour Session ไม่แก้.
- `JobSubmission.verified_at` อ้างค่า `Company.email_verified_at` จริง ไม่สร้างวันที่ยืนยันอีเมลใหม่หรือ Token Evidence สมมติ. `submitted_email`/normalized email จาก Company ที่ Lock แล้ว. ไม่เปลี่ยน Models/Constraints/Schema.
- Default Helper ยังรอยืนยันอีเมลและออก Hashed Token 24h สำหรับ Public/New Company. ไม่ Auto-Link/Merge จากชื่อ/Email. Unverified Company ใช้ Management Session ไม่ได้ตาม Guard เดิม.
- Body Allowlist ไม่รับ Identity/Permission/Verified Flag/Status; Job Payload Validator เดิมยังปฏิเสธ Client Status. Replay Submission Key อยู่ใน Company Scope และไม่สร้างซ้ำ; ชุดเก่าที่ Pending ไม่เปลี่ยนสถานะ ไม่ลบ Token และคง Resend Contract เดิม.
- Submission Response ยังคง Verification Status; Success ใหม่เพิ่ม `jobStatus: pending_review`, `verificationRequired: false`, `emailSent: false`. UI อิง Response; ไม่แสดงคำแนะนำให้ตรวจอีเมล/Resend สำหรับกรณีนี้. Summary/List/Pagination โหลดจาก Backend ใหม่พร้อม Search/Status Filter/หน้าปัจจุบันเดิม (Server Clamp หากจำเป็น).
- Staff/Admin ใช้ `jobReview.service.review()` เดิม: Live Principal/Permission, Pending Job/Expiry, Submission verification_status=verified, Genuine Actor/History/Audit. ไม่มี Auto Publish/Bypass. ประกาศใหม่จึงเข้า Preconditions ของ Review ใน Source เดิมได้; ยังไม่ยืนยันผล Runtime.

## G. Security Review

Source Review: รักษา Public CAPTCHA/Resend/Hashed Single-use Token/TTL/Consumption/Idempotency; Email URL ใช้ HTTP(S)/No Credentials/No Query-or-Hash Base Guard เดิมและ Token Encode ผ่าน URLSearchParams. Company Name/Province/URL ใน HTML Escape; HTML CTA ไม่มี Raw Credential Label/UUID/Token Field. Plain Text มี Verification URL ตาม Fallback ปกติ (มี Token ภายในลิงก์) แต่ไม่พิมพ์ Raw Token เป็นฟิลด์แยก; ไม่ใส่ Secret ใน Logs/เอกสาร.

S19 Values/Owner/Consent/Moderation/Approved Revision/5 Distinct Students/Privacy/Unicode Validation เดิมไม่เปลี่ยน. S20 Single Placement/Owner/Expected Request/Version/Locks/Maps URL Guard เดิมไม่เปลี่ยน; ไม่ Fetch/Geocode/Embed หรืออ้างว่าตรวจสถานที่จริง. Student Session Equality/Serial/Reset และ Logout Guard เดิมคงไว้.

ไม่มี Auth/Login/OAuth/Teacher Scope/Permissions/Production Guard/Matching/NLP/Snapshot/Company Master นอกงานเปลี่ยนแปลง. ข้อจำกัดจริง: ยังไม่มี Browser/SMTP/Real-account/Parallel Runtime Evidence ของรอบนี้; Syntax Check พิสูจน์พฤติกรรม Security ทั้งชุดไม่ได้.

## H. File Change Report

| Modified file | Reason |
| --- | --- |
| backend/src/services/jobSubmission.service.js | แยก Ownership Evidence ของ Authorized Management จาก Public Default |
| backend/src/services/companyManagement.service.js | ส่ง Evidence ภายใน Locked Session; Replay ไม่ออก Recovery สำหรับ Verified Submission |
| backend/src/controllers/companyManagement.controller.js | No-email Success/Response/Conditional Recovery Cookie + Province สำหรับ Resend |
| backend/src/controllers/jobSubmission.controller.js | Province เดิมใน Initial/Resend Template |
| backend/src/services/email.service.js | Recruitment Branding/Subject/Template/Plain Text เท่านั้น |
| backend/test/mentorVerificationEmail.test.js | ปรับ Expected Subject และ SMTP Accepted Stub ให้ตรง Contract ปัจจุบัน |
| frontend/src/pages/companyManagement.js | Pending-review Feedback/ไม่มี Resend/Refresh คง Filter และ Page |
| frontend/src/pages/student_coop.js | เชื่อม Tabs/Parent Navigation/Hashes/History/Draft/Session Lifecycle |
| frontend/src/pages/studentDashboardAccess.js | Parent เป็นเจ้าของ Access Visibility ไม่ทับ Selected Tab ด้วย Child hidden |
| frontend/src/pages/studentPlacementWorkspaces.js | State Rendering/S19 Privacy/Reason Feedback/S20 Maps/Company Cards |
| frontend/src/styles/student_placements.css | Scoped Tabs/Responsive/Card/State/Focus/Selected Colors |
| frontend/src/student_coop/student_coop.html | ลบ Sidebar Entries สองรายการเท่านั้น; Module Roots/IDs เดิมอยู่ครบ |
| README.md | Navigation/Management Creation/Email Contract ปัจจุบัน |
| HANDOFF_fitm-intern.md | Current Delivery/Authorization/Limitations/Next Task; เก็บประวัติ |
| docs/testing/S16_S20_S19_INTEGRATION_MANUAL_CHECKLIST.md | Amendment ของ S19-01/S20-01 และลิงก์ Retest |
| docs/testing/F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md | Retest ประกาศใหม่ผ่าน Staff/Admin โดยไม่ข้าม Guard |

| Added / Untracked file | Reason |
| --- | --- |
| frontend/src/pages/studentPlacementTabs.js | Presentation-only Integration ใช้ DOM/Module เดิม |
| backend/test/week2Refinement.test.js | Isolated Service/Session/Controller/Email Regression Cases ไม่มี External Side Effects |
| frontend/test/studentPlacementTabs.test.js | In-memory DOM Tab State/Draft/Listener/Keyboard Cases |
| docs/testing/WEEK2_UX_UI_LOGIC_REFINEMENT_REPORT.md | รายงานที่ผู้ใช้สั่งและ Manual Retest ทั้ง 6 งาน |

Deleted: ไม่มี. ไม่แก้ .env/Secrets/Dependencies/Models/SQL/Tracker/AGENTS/Skill.

## I. Testing Report

**Tests: NOT RUN — USER-OWNED TESTING.** Prompt งานนี้อนุญาตเฉพาะ Source/Diff Review และ Safe Static/Syntax Validation เพิ่มเติม. ไม่ใช้สิทธิ์จาก Final Activation เพื่อรัน Tests/Build/DB/Browser รอบใหม่.

- Executed Syntax-only: `node --check` ของ JavaScript ที่เปลี่ยน/เพิ่ม 13 ไฟล์ (10 Source + 3 Test Files); Exit 0 ไม่มี Parse Error. ไม่ Execute Module/Assertion/Network/SMTP/DB. HTML/CSS/UTF-8 ทบทวนจากเนื้อหา/Diff; ไม่มี Browser/CSS Layout Validation.
- New Automated Cases **NOT RUN**: Backend 5 กลุ่ม (Authorized Create/No-email/Replay/Cross-context; Invalid/Expired/Revoked/Mailbox-changed/Unverified Session; Fake Fields/Legacy Replay; Public Default; Email/Escaping/URL/Plain Text/Magic Regression) และ Frontend 3 กลุ่ม (Default/DOM; Deep Target/Repeated Switch/Draft/Listener; ARIA/Keyboard). ปรับ Existing Email Case โดยไม่รัน.
- ไม่รัน Tests เดิม/ใหม่, Build/Lint/Typecheck, API/Database/Health Check, Browser Automation, SMTP/CAPTCHA/Provider, Docker Restart/Rebuild. ไม่ Apply SQL/แก้ข้อมูล/Seed Account.
- Test Files ใช้ In-memory/Injected DB และ Transport, `.invalid` Addresses, Synthetic Data; ไม่โหลด .env/Models/DB Connection หรือส่ง Email จริง. ยังไม่ถือว่าผ่านจนผู้ใช้รัน.
- ประวัติ Final Activation 80 Tests/Build และผล Acceptance เดิมยังเป็นหลักฐานของงานก่อนเท่านั้น ไม่ใช่ผลรอบ Refinement. Manual Acceptance รอบนี้ทั้งหมด **PENDING USER RESULTS**.

คำสั่งสำหรับผู้ใช้รันเองหากต้องการ (CMD จาก Repository Root; Codex ยังไม่ได้ Execute):

```cmd
cd backend
node --test test\week2Refinement.test.js test\mentorVerificationEmail.test.js
cd ..\frontend
node --test test\studentPlacementTabs.test.js
```

## J. Manual Retest Instructions

ทุกแถวเริ่ม **NOT RUN / PENDING USER RESULTS**. ใช้บัญชีและ Placement ที่เกิดจาก Workflow จริงตามสิทธิ์; ไม่ Seed/แก้สถานะ/started_at/เพิ่มสิทธิ์เพื่อให้ผ่าน. หลักฐานใช้ Screenshot/Response ที่ลบ PII/Secrets แล้ว; ห้ามแนบ Cookie/JWT/Token/Verification URL แบบเต็ม.

| ID / Task | Preconditions | Test Steps | Expected Result | Evidence Required |
| --- | --- | --- | --- | --- |
| REF-01 / UI-001 | ผู้ใช้พร้อมทดสอบ Public Recruitment/Email จริง | ส่ง Public Submission ใหม่ผ่าน CAPTCHA; เปิด Email | Sender/Subject ใหม่, Navy Header/White Card/Company/Province เมื่อมี, CTA, Notice 24h, Footer | Screenshot ที่ปิดข้อมูลส่วนตัว/URL |
| REF-02 / UI-001 | Submission เดิมยังรอยืนยันและ Resend อนุญาต | ขอ Resend แล้วเปิด Email | Template สอดคล้อง Initial; Token/Single-use/Expiry/Consumption ตามเดิม | Screenshot/ผลใช้ลิงก์ล่าสุด/ใช้ซ้ำ โดยไม่คัดลอกลิงก์ |
| REF-03 / UI-001 | Email Test Recipient/Client ที่ผู้ใช้อนุญาต | ดู HTML และ Plain Text ใน Gmail/Outlook/Mobile; ใช้ชื่อบริษัทมีอักขระ HTML ใน Fixture ที่อนุญาต | Escape ถูก, ไม่มี Script/Raw Token Field, Link ไปหน้าเดิม, Plain Text ครบ; Layout อ่านได้ | ภาพ Client และผล Template Case ที่ผู้ใช้รัน |
| REF-04 / UI-001 | Verified Company ที่ขอ Magic Link ได้ | ขอ Magic Link ตามปกติ | Design/15 นาที/Single-use/Explicit Exchange เดิมไม่เปลี่ยน | Screenshot ปิด Link/ข้อมูลส่วนตัว |
| REF-05 / UI-002 | Student Live co_op | เปิด Sidebar ประเมินสถานประกอบการ | ไม่มี S19 Sidebar; Default S12; 5 หัวข้อเดิม/คะแนน 1–10/Comment/API/สูตรเดิม | Sidebar + Tabs + S12 Form |
| REF-06 / UI-002 | S12 กับ S19 มี Eligibility ต่างกัน | สลับ S12/S19 ในทั้งสองกรณีที่แต่ละตัวไม่พร้อม | แต่ละ Tab ใช้ API/Eligibility ตนเอง; อีก Workflow ไม่ถูกปิดตามกัน | ภาพแต่ละ Tab/Request Path ไม่มี Credential |
| REF-07 / UI-002 | S19 Eligible Placement จริง | เปิด S19 ใหม่ เลือกทั้ง 3 ตัวเลือกและกรอกเหตุผล; ลองไม่เลือก/Whitespace-only/เกิน 2,000 Unicode Characters | ไม่ Default Choice/Consent; Required/Counter/Plain Text/Validation เดิม; สี Selected ถูกต้อง | Form/Validation Screenshots |
| REF-08 / UI-002 | S19 Saved Data/Consent/Moderation ตาม Workflow จริง | โหลดใหม่/แก้/ยกเลิก/บันทึก Private; ยินยอมส่งตรวจ; ทดสอบ approved/rejected/ถอน Consent | ค่าจริงและสถานะเดิม; Edit ล้าง Approval ตาม Revision; ถอน Consent ได้ตามสิทธิ์; ไม่เผยชื่อ/รหัส; Threshold 5 Distinct Students เดิม | ภาพ Owner/Moderator/Publication ที่ปิด PII |
| REF-09 / UI-003 | Student Live co_op | เปิด Sidebar บันทึกการปฏิบัติงาน | ไม่มี S20 Sidebar; Default S11; อ่าน/บันทึก/ส่งสัปดาห์ตาม Implementation เดิม | Sidebar + Tabs + Work Log |
| REF-10 / UI-003 | S20 Eligible Single Accepted Placement | เปิด S20 ตรวจ Company/Job/Period/Province/ที่อยู่; กรอก Address Optional + Maps URL | Context จาก Authorized Placement เดียวกัน; Label/Placeholder/Steps ถูก; ไม่รับ Identity จาก Client | ภาพและ Response ที่ปิด PII |
| REF-11 / UI-003 | S20 Eligible + URL ที่ผู้ใช้ควบคุม | เปิดค้นหา Maps; ตรวจ URL รองรับ/ไม่รองรับ; เปิดลิงก์ที่กรอก; Save/Refresh/Edit/Cancel | Actions แยก; URL Guard เดิม/noopener noreferrer; บอกว่าตรวจรูปแบบเท่านั้น; Persistence/Version/Cancel ถูก | ภาพ/ผลบันทึก/Reject URL |
| REF-12 / UI-002,003 | Student เปิดหน้าด้วย Hash ได้ | Direct/Refresh `#panel-company-recommendation`, `#panel-work-location`, Parent Hash; สลับ Tabs แล้ว Back/Forward | Parent/Tab/Sidebar Active ตรง URL; Parent ใช้ Default; Form IDs ไม่ซ้ำ/ไม่ยิง Load ซ้ำจากการ Mount | Screen Recording/Network Count เฉพาะ Path |
| REF-13 / UI-002,003 | มีร่าง S12/S11/S19/S20 ยังไม่ Save | สลับไปกลับ; ออกจาก S19/S20 โดย Cancel/Confirm; Refresh/Logout ตาม Draft Warning | ร่างยังอยู่เมื่อกลับ Tab; S12 ไม่ถูกโหลดทับระหว่างสอง Tabs; Shared Warning/Session Cleanup เดิม | Screen Recording ไม่เผยเนื้อหาจริง |
| REF-14 / UI-004 | Desktop/Tablet/Mobile, Company Name/URL/Reason ยาว | ตรวจที่ 1280/768/390/320 px; Zoom และ Scroll | ไม่เกิด Page Overflow; Tabs/Names/URLs/Reasons Wrap; Cards/Form/Buttons ไม่ทับกัน | ภาพแต่ละขนาด |
| REF-15 / UI-004 | Keyboard/Screen Reader ที่ผู้ใช้เลือก | Tab/Shift+Tab/Arrow/Home/End/Enter/Space; เลือก Native Radio | Focus ชัด, Selected/Labels/Panel Association ถูก, Radio Navigation ใช้ได้ | ผล Keyboard/Assistive Check |
| REF-16 / UI-005 | ยังไม่มี Placement ที่เข้าเงื่อนไข หรือมีหลาย Placement | เปิด S19/S20 และกดโหลดใหม่/ไปคำร้อง | Empty Title/Explanation/Backend Safe Reason; ไม่มี Company Card ว่าง/Form Disabled; ไม่เดารอบ; Action ตรงหน้า | ภาพ/ผล Navigation |
| REF-17 / UI-005 | Network Throttling/Offline จาก Browser ของผู้ใช้ | โหลดช้า/ตัด Network/Retry | Loading ก่อนผล API; Network Error ไม่ใช่ Empty; Retry ได้; ไม่มี Stack/DB Detail | ภาพ State/Retry |
| REF-18 / UI-005 | Session หมดอายุ/ถูกถอนตาม Workflow จริง | เปิด Tab/Save ด้วย Session ใช้ไม่ได้ แล้ว Login ใหม่ | Unauthorized ตาม Session Guard เดิม; ไม่แสดงเป็น Empty/ไม่รับ Stale Response | Response Code/Redirect ไม่แนบ Token |
| REF-19 / UI-005 | Owner สอง Tab/Version เปลี่ยนจริง | เก็บร่างใน Tab A; Save ใน B; Save A; โหลดใหม่ผ่าน Shared Confirmation | 409 ร่าง A ยังอยู่; ไม่ทับ Placement/Version; Confirmation ก่อนแทนร่าง | Screen Recording/409 Code |
| REF-20 / UI-005 | Eligible Form | Save/กดซ้ำระหว่าง Saving/Cancel หลัง Edit | Saving Feedback/Disable Mutation; Saved Data แสดงจริง; No-op/Cancel ตามเดิม | ภาพ/จำนวนรายการจาก UI |
| REF-21 / LOGIC-006 | Verified Company + Valid Authorized Session/CAPTCHA | เพิ่มประกาศใหม่ แล้วดู Response/List/Summary | verified Submission, pending_review Job, ไม่ส่ง Email/ไม่สร้าง Recruitment Token ใหม่, ข้อความสำเร็จตรง Prompt, ไม่มี Resend | Sanitized Response/UI/ผล Isolated Case หรือหลักฐานที่ได้รับอนุญาต |
| REF-22 / LOGIC-006 | Company Jobs หลายหน้า + Search/Status Filter | เลือก Filter/Page แล้วเพิ่ม Job และ Refresh | Summary จริง/List/Pagination โหลดใหม่; Filter และ Page เดิมคงอยู่; งานอาจไม่อยู่ใน Filter ปัจจุบันตามจริง | ก่อน/หลัง Filter/Summary |
| REF-23 / LOGIC-006 | Public Form/New Company | ส่งประกาศใหม่ผ่าน Public Flow | ยังคง pending_email_verification และยืนยันก่อน Review; CAPTCHA ยังอยู่ | Response/Email ที่ปิด PII |
| REF-24 / LOGIC-006 | Isolated Fixtures หรือ Session ที่หมดอายุ/Revoked ตามจริง | ใช้ Invalid/Expired/Revoked/Unverified Session | ปฏิเสธตาม Guard เดิม; ไม่ Create Job/Token หรือเปิดสิทธิ์; Require Authentication ใหม่ | Sanitized Codes/ผล Case ที่ผู้ใช้รัน |
| REF-25 / LOGIC-006 | Company A/B Context ที่มีสิทธิ์ทดสอบ | ส่ง Context B ด้วย Session A; เติม company_id/verified/status/permission ใน Payload | Reject Scope/Allowlist; ไม่สร้างงาน B/ไม่ published/ไม่ Fake Verify | Sanitized Codes ไม่มี Cookie |
| REF-26 / LOGIC-006 | Submission Key เดิม | Retry/Double Submit; ลองกับชุดเก่าที่ยัง Pending | ไม่สร้างซ้ำ; ไม่เปลี่ยน Pending เก่า/ไม่ลบ Token เก่า | Counts/Status จาก UI/Isolated Case |
| REF-27 / LOGIC-006 | Genuine Staff และ Admin ที่มี Live Permission + New Eligible Job | Approve/Reject คนละ Job; ลองซ้ำ/Expired/Unverified/Permission Denied ตาม Fixtures ที่อนุญาต | Shared Review Guard/History/Genuine Actor/Audit เดิม; เผยแพร่หลัง Approve เท่านั้น | Sanitized History/Status/ผล Regression |
| REF-28 / Regression | Actors/Placement ตามสิทธิ์จริง | Retest O01/O02/O03/F05/T03/S11/S12/S16/S19/S20/Super Admin/RBAC ตาม Checklists เดิม | Matching/NLP/Teacher Scope/Consent/Privacy/Maps/Session/Approval/Snapshots เดิมคงอยู่ | Checklist IDs/ผลผู้ใช้พร้อมวันที่ |

## K. Runtime Instructions

ไม่ต้อง Migration/Apply SQL/Restart PostgreSQL/Rebuild Docker/แก้ .env. Compose ปัจจุบัน Mount Source และ Backend ใช้ `npm run dev` (Nodemon); Frontend ใช้ Vite. เมื่อ Dev Services เดิมกำลังทำงานและ Reload Source ตามปกติ ให้ Refresh หน้าเพื่อรับ Tabs/Feedback ใหม่ แล้วทดสอบตามส่วน J. ไม่มีคำสั่ง Runtime เพิ่มที่จำเป็นในงานนี้ และ Codex ไม่ได้ Restart Services. หากใช้ Runtime อื่นให้ผู้ใช้ใช้ขั้นตอนเดิมของ Deployment นั้น; ไม่มีการ Deploy ในงานนี้.

## L. Documentation Updates

README เพิ่ม Contract ปัจจุบัน; Handoff บันทึก Current Refinement พร้อมเก็บ Activation History; Checklists สองชุดมี Amendment ไม่ยกผลเก่ามาเป็นผลใหม่. Report นี้เป็นไฟล์ใหม่ตาม Prompt โดยตรง; ไม่สร้าง Audit/Tracker/Backup เพิ่ม.

## M. Final Declaration

No Git Commit · No Git Push · No PR · No Database Migration · No Database Schema Changes · No Project Tracker Update · No Unauthorized Security Changes · No Week 3 Implementation. ไม่แก้ .env/Secrets/SMTP Configuration/Models/Dependencies/ข้อมูลเก่า/บัญชีจริง/Permissions; ไม่ส่ง Email/เชื่อม Provider/Database และไม่รัน Automated Tests/Build/Browser รอบนี้.

Pending Decisions: ไม่มีนโยบายใหม่ที่ต้องเดาในขอบเขตนี้; Development Policies เดิมคงอยู่. Remaining Issues/Limitations: ต้องให้ผู้ใช้รัน Test Cases ใหม่และตรวจ Browser/SMTP/Legitimate Placement/Staff-Admin Review/Parallel Session ตามส่วน J ก่อนรับรองผล. ไม่มี Schema/Security-policy Blocker ที่พบจาก Source Inspection. **NEXT TASK: รอผล Manual Retest ของทั้ง 6 งานและแก้เฉพาะปัญหาที่ยืนยัน; ไม่เริ่ม Week 3.**
