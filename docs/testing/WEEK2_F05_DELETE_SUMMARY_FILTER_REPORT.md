# F05 Safe Delete / Interactive Summary — W2-F05-013 / 014

29 พฤศจิกายน 2026 (Asia/Bangkok) · Shared Staff / Genuine Super Admin F05

**014: Implemented / Pending User Acceptance. 013: Permission/Audit Contract Blockers; mutations not implemented.**

Tests: NOT RUN — USER-OWNED TESTING.

## W2-F05-014 Implementation / Summary Card Behavior

Native `button type=button`, Enter/Space, aria-controls/aria-pressed, Pointer/Hover/Active Border/Visible Focus. คง Colors/Icons/Padding/Grid/Responsive Breakpoints; เปลี่ยน Label เป็น Span ที่ใช้รูปแบบเดิม. ไม่แก้ Accepted Modal/Table. Buttons อยู่ DOM เดิมระหว่าง Fetch เพื่อรักษา Keyboard Focus.

| Card | Applied backend query หลังคลิก |
| --- | --- |
| สถานประกอบการทั้งหมด | Companies; q/province/verified ว่าง; page=1 |
| ประกาศทั้งหมด | Jobs; status/q/province/category ว่าง; page=1 |
| รอพิจารณา | Jobs; status=pending_review; q/province/category ว่าง; page=1 |
| เผยแพร่แล้ว | Jobs; status=published; q/province/category ว่าง; page=1 |

ล้าง Hidden Filters ด้วย; โหลดทันทีไม่ต้องกดค้นหา. Active State คำนวณจาก Tab/Applied Filters จริง (ไม่ใช่ Search ที่ยังไม่ Submit); ไม่ตรง Card ใด/Recommendations Tab จะไม่มี Active Card. ยอด Global อ่าน `/summary` ไม่อิง Filtered Count และไม่ Hardcode/Client Filter. Server Pagination5รายการ/Result Count/Loading/Error/Empty เดิม.

Cards ยังเลือกได้ระหว่าง List Loading: คำขอใหม่ Abort List เดิมและเพิ่ม Serial; Stale Success/Error/Finally ไม่ทับ View/Busy ปัจจุบัน. Query เดิมที่ Page1 ยัง In-flight ไม่ส่งซ้ำ. Summary Read ที่กำลังทำใช้ร่วมกันระหว่าง Filter Changes; Company Save/Job Review ที่สำเร็จ Invalidate Read เก่าเพื่อให้ Refresh ได้ยอดหลัง Mutation. Deactivate/Dispose Abort List/Invalidate Serial; ไม่เปลี่ยน Session Guard. Staff/Admin Adapters ส่ง AbortSignal ถึง API Client เดิม. เก็บ f05_tab/Staff Legacy Hash/History ตาม Contract เดิม; ไม่ Serialize Filters ลง URL เพิ่ม.

## W2-F05-013 Implementation / Remaining Blockers

รอบนี้อนุมัติให้สร้าง Backend Endpoints แล้ว จึง **ไม่ใช้การไม่มี Endpoint เป็นเหตุพักงาน**. แต่ข้อ3.3/3.4/6ใน Prompt บังคับเสนอ Permission/Schema/Security Policy Change แยกเมื่อ Existing Contract ไม่ครอบคลุม. จาก Source มี Blocker ต่อไปนี้ จึงยังไม่เพิ่ม Mutation Route/Service/UI Action หรือ Confirmation ที่ใช้งานไม่ได้:

| Evidence | ข้อจำกัดจริง |
| --- | --- |
| `backend/src/services/superAdmin.policy.js` | companies.manage ระบุ Create/Edit/S19 Moderation; job-postings.review คือพิจารณาประกาศ. Allowlist ไม่มี Company/Job Delete หรือ Withdraw; accounts.status เป็น Account Contract ไม่ใช่ Resource เหล่านี้ |
| `backend/src/services/coopWorkspaceAccess.js` | ตรวจ Admin Principal/Live Permission และ Active Staff/Session จริง; Staff Branch ไม่มี Per-action Grants. การส่งชื่อ Permission ใหม่เฉยๆ ไม่สร้าง Staff Enforcement |
| `backend/src/models/adminAuditLog.model.js` | actor_id บังคับ FK super_admins จึงใช้บันทึก Staff ไม่ได้ |
| `backend/src/models/staffAccountAuditLog.model.js`, `backend/src/db/staffTeacherAuditIntegrity.js` | Staff Audit เป็น Teacher Account History; DB CHECK จำกัด CREATE/UPDATE/RESET/DEACTIVATE/REACTIVATE/DELETE_TEACHER ไม่รองรับ F05 และมี Department/Request Contract |
| `backend/src/services/jobReview.service.js`, `backend/src/db/postgresIntegrity.js` | Review Service และ job_reviews_transition_check รองรับ pending_review→published/rejected, decision approve/reject เท่านั้น. ห้ามปลอม Review เพื่อเก็บ Withdrawal |
| `backend/src/services/companyManagement.service.js`, `companyManagementSession.service.js` | Existing Withdraw ใช้ Locked Company Session/Ownership/Version และ status/withdrawn_at; ไม่ใช่ Staff/Admin Mutation/Audit Contract |

### Minimal separate approval proposal — not applied

1. เพิ่ม Permission Keys `companies.delete`, `job-postings.delete`, `job-postings.withdraw` ที่ชื่อแยกจาก Read/Create/Edit/Review พร้อมกำหนด Staff Resource Scope และการตรวจ Live Capability ชัดเจน. Admin ต้องได้รับ Explicit Assignment; ไม่ Auto Grant ให้ผู้มี companies.manage/job-postings.review. หากเลือกขยายความหมายสิทธิ์เดิมต้องอนุมัติการเปลี่ยน Policy ชัดเจนก่อนเช่นกัน.
2. เพิ่ม F05 Mutation Audit ที่รองรับ Exactly-one Genuine DepartmentStaff/SuperAdmin FK, Action, Target Type/ID, Before/After/ชื่อ Resource Snapshot ที่จำเป็น, Timestamp และ Request ID; Target ต้องอยู่ได้หลัง Hard Delete, Append-only, Write ใน Transaction เดียวกับ Mutation. ต้องอนุมัติ Model/Integrity/Initialization/Schema เพิ่มแยก; ไม่ใช้ Migration Workflow เก่าหรือ Fake Teacher/Admin Actor. ไม่เปลี่ยน Review Approve/Reject Contract เพื่อหลบข้อจำกัด.
3. หลัง1–2อนุมัติ ให้ Implement Backend Guarded Mutations แล้วจึงต่อ Row/Detail Danger Actions และ Shared Confirmation ระบุชื่อ/ถาวรหรือถอน/Red Confirm/Cancel/Busy/Errors ค้างไว้; ปิดเฉพาะ Backend Success. Refresh List/Summary/Filtered Count/Clamped Page โดยรักษา Filter/Tab. ยังไม่ได้ Implement หรือทดสอบในรอบนี้.

## Backend Endpoints

ไม่มี Endpoint ใหม่/Contract Change รอบนี้. 014 ใช้ GET `/api/staff/companies`, `/api/staff/companies/job-postings`, `/api/staff/companies/summary` และ GET `/api/admin/f05`, `/api/admin/f05/job-postings`, `/api/admin/f05/summary` เดิม. Backend `directoryQuery()` รองรับ Empty Filters/ทุกสถานะและ Server Page Clamp อยู่แล้ว.

Planned หลัง Permission/Audit อนุมัติ (ยังไม่มี): DELETE `/:id` บริษัท, DELETE `/job-postings/:id`, POST `/job-postings/:id/withdraw` ภายใต้สอง Prefix เดิม; Expected Version/Confirmation Payload ต้องกำหนดคู่ DTO/Guards ไม่รับ Actor จาก Body. Existing Company Session Withdraw ไม่เปลี่ยน.

## Actual Delete Eligibility / Referential Integrity Protection

**ปัจจุบัน Staff/Admin ยังไม่มี Delete/Withdraw Capability ที่เปิดใช้งาน; ไม่มีข้อมูลใดถูกลบ.** Source Relations ที่ตรวจและต้องใช้เป็น Guards หลัง Contract อนุมัติ:

- Company→JobPosting/JobSubmission/CompanyAccessToken และ CompanyRecommendation→Company ใช้ RESTRICT; ต้องตรวจทั้งหมด รวม Token หมดอายุ/ใช้แล้ว/ยังใช้งาน/Magic Link/Session ไม่เพียงนับ Jobs. Company ที่มี Records สำคัญหรือ Audit Target ต้อง Reject ไม่ลบ Dependents เพื่อให้ผ่าน.
- CoopRequest→Company/Job ใช้ SET NULL; FK เพียงอย่างเดียวไม่ป้องกันการทำลาย Canonical References. Placement อยู่บน CoopRequest (approved/document_issued/in_progress) ต้องรักษาทุกรายการ รวม Snapshot/History/S20 WorkLocation/Recommendations ที่อ้าง Request. ไม่ต้องสร้าง Placement Table ใหม่.
- Job มี submission_id ไม่ว่าง; Submission/Company Token เป็น Batch-level. ต้องตรวจ Verification Evidence/Active Tokens/Shared Siblings โดยไม่ลบ Shared Parent/Token. Current Status อย่างเดียวไม่พอ: published_at/reviewed_at/Review/Audit History/Requests/ทุก Incoming Reference ต้องตรวจ. JobPostingWorkMode มี CASCADE จึงต้องแยก Metadata ออกจาก Retained History ชัดเจนก่อน Delete.
- Company/Job Hard Delete ต้องเป็น No-retained-dependencies ใน Transaction: Lock Genuine Principal/Company/Job และ Submission ตาม Lock Order เดิม, Recheck Version/Publication/References หลังได้ Lock, ตรวจ FK/Triggers ที่ Deploy จริงแบบ Fail Closed, ป้องกัน Concurrent Reference Insert/Review ด้วย Row Locks + DB Constraints และ Rollback Audit/Mutation ร่วมกัน. ยังไม่ได้เขียนหรือยืนยัน Race Guarantee จาก Source รอบนี้.
- Published Job ใช้ Withdraw เท่านั้นหลังได้รับสิทธิ์ที่อนุมัติ; เก็บ Requests/Placements/Review/Verification เดิม. `jobEligibility.js` ใช้ published + Expiry ดังนั้น withdrawn ไม่ผ่าน Existing Open Job Visibility. ไม่แก้ Visibility/Withdrawal ของ Company Owner เอง.

## Added / Modified Files

แก้4ไฟล์เดิม: `frontend/src/pages/companyDirectory.js`, `frontend/src/styles/company_directory.css` (Baseline Untracked), `README.md`, `HANDOFF_fitm-intern.md`. เพิ่ม Report นี้1ไฟล์; ไม่มีไฟล์ลบ. Backend/Models/Schema/Permissions/Secrets/Auth/S19/S20/Matching/Tracker/งานค้างอื่นไม่แก้.

## Syntax Validation / User Evidence

อนุญาต Source/Static/Syntax ใน Prompt นี้: `node --check frontend/src/pages/companyDirectory.js` Exit0 ไม่มี Parse Error; ไม่ Execute Module. ทบทวน Diff/UTF-8/Scope ด้วยการอ่าน Source. ไม่ถือ Syntax เป็น Behavior/Visual/Concurrency/Security Acceptance.

**Tests: NOT RUN — USER-OWNED TESTING.** ไม่รัน Automated Tests/Build/Browser/API/Database/Mutation/Health Checks; ไม่เพิ่มบัญชี/สิทธิ์/Flags ไม่ส่งอีเมล/Provider Request/Backup/Migration/Restart/Rebuild/Commit/Push.

**User-reported prior acceptance, 29 พฤศจิกายน2026, จาก Prompt รอบนี้:** 11/14 PASS, 0 FAIL; NOT RUN `F05-RT-06`, `F05-RT-12`, `F05-RT-13`. ไม่ใช่ผลรอบ014 ไม่สรุป Week2 Completed.

## Manual Retest Instructions — pending user results

| Case | ผู้ใช้ตรวจด้วย Staff และ Admin ที่มี companies.read จริง |
| --- | --- |
| 014-01 | จาก Search/Province/Verified/Page>1 คลิกบริษัททั้งหมด: Companies, Filter ว่าง, Page1, Backend Count ทั้งหมด |
| 014-02 | จาก Jobs ที่มี Search/Category/Status/Page>1 คลิกประกาศทั้งหมด: Jobs ทุกสถานะ, Filter อื่นว่าง, Page1 |
| 014-03/04 | คลิกรอพิจารณา/เผยแพร่: Request มี status=pending_review/published ตามใบ ไม่มี Filter อื่น; รายการ/Filtered Count ถูกต้อง |
| 014-05 | เปลี่ยน Applied Search/Province/Category/Verified/Status และ Tab เอง: Active Card ตรงตัวกรองจริงหรือไม่มี Active; Recommendations ไม่มี Active |
| 014-06 | Tab/Enter/Space/Visible Focus ทั้ง4ใบ; Focus อยู่ปุ่มเดิมหลัง Fetch; รูปแบบเดิมที่ Desktop/Mobile |
| 014-07 | Slow Network คลิก Cards รวดเร็ว/กดใบเดิมซ้ำระหว่างโหลด: Latest List ชนะ ไม่มี Error จาก Cancellation/คำขอ Query เดิมซ้ำ; Global Summary ไม่ตาม Filter |
| 014-08 | โหลด Error/Empty/Retry/Session Revoked/ออก Workspace ระหว่างโหลด/กลับเข้า/History/Legacy #staffJobs: ไม่แสดง Stale Data; Guard/Route เดิม |
| Regression | Company Create/Edit, Genuine Staff/Admin Review และ Counts หลังสำเร็จ, Modal/Table/Menu, Magic Link/Email Verification/Verified Session Create, S19/S20/Visibility เดิม |

013 Delete/Withdraw/Confirm/Cancel/Duplicate/Concurrent Review-Reference/Audit/Retention Retest ยังใช้กับ Endpoint ไม่ได้จน Contract ที่ระบุอนุมัติและ Implement; ไม่สร้างผล PASS/FAIL/BLOCKED ของ Test เอง. กรณีเดิม06/12/13ยังคง NOT RUN ตามรายงานผู้ใช้.

## Git Status / Next Task

Baseline main/HEAD `f64308d64cf49eb608cfa6c0c9086594c9d144b7`: 19 Modified + 8 Untracked / 0 Deleted (27). หลังงาน19 Modified + 9 Untracked / 0 Deleted (28); เพิ่มเพียง Report นี้ใน Status, แก้ต่อ4ไฟล์เดิม, Baselineอื่น23ไฟล์คงไว้. ไม่มี Git Mutations/Commit/Push.

NEXT TASK: รับผล014/กรณีเดิมที่ยัง NOT RUN; 013 รออนุมัติ Minimal Permission/Staff Scope/Audit Schema ข้างต้นแยกก่อน Implement. ไม่เริ่ม Week3 หรืองานอื่นเอง.
