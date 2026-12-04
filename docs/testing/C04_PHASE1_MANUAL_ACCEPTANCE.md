# Week 3 Final Manual Acceptance — 4 ธันวาคม 2026 (Asia/Bangkok)

**SOURCE COMPLETE สำหรับขอบเขต Week 3 / MANUAL ACCEPTANCE: PENDING USER RESULTS.**
**Tests: NOT RUN — USER-OWNED TESTING.** เอกสารนี้เป็นรายการให้ผู้ใช้ตรวจ ไม่ใช่หลักฐาน Runtime PASS และไม่อนุญาต Codex Execute Tests. ใช้บัญชี/สิทธิ์/ข้อมูลจริงที่ผู้ใช้จัดให้; ไม่สร้าง mock/seed/auto grant หรือแก้ GPAX/เกรดใน DB เพื่อให้ผ่าน. รักษา [Checklist คำร้องเดิม 59 กรณี](COOP_REQUEST_MANUAL_TEST_CHECKLIST.md) และ [รายละเอียด S03/S04](JOB_MATCHING_MANUAL_RETEST.md).

**FINAL BUSINESS LOGIC:** C04 คัดกรองอัตโนมัติก่อน S05 เข้าคิวพิจารณา; ไม่ผ่านหรือยังไม่มีเกณฑ์ส่งไม่ได้. ผ่านแล้วอาจารย์ T16/หัวหน้าภาค H06 ยังต้องพิจารณาตามเดิม. ไม่มี Human Approval C04 แยกทุกกรณี; Staff ไม่มี Verify/Return/Approve คุณสมบัติ. ข้อนี้แทนข้อความ no gate/Staff Verify/Return/pending-grade submission ในประวัติด้านล่างทั้งหมด.

| Requirement | Source รอบนี้ | Manual Acceptance |
|---|---|---|
| S03 Resume Upload | PRESERVED — ตรวจ Source ที่เกี่ยวข้อง ไม่ Refactor | PENDING USER RESULTS |
| S04 Resume Matching | PRESERVED — Profile 30% / Resume 70% และ fallback เดิม | PENDING USER RESULTS |
| C04 Automatic Screening | IMPLEMENTED — Backend gate, preview, scoped snapshot, Staff read-only | PENDING USER RESULTS |
| S05 Submit/Cancel | IMPLEMENTED gate; รักษา Cancel/duplicate/transaction/draft เดิม | PENDING USER RESULTS |
| T16 Teacher Approval | IMPLEMENTED Snapshot gate; ใช้ route/authorization/stage เดิม | PENDING USER RESULTS |
| H06 Head Approval | IMPLEMENTED Snapshot gate; ไม่มี Head C04 แยก | PENDING USER RESULTS |

ทุกรายการต่อไปนี้มีสถานะ **PENDING USER RESULTS**; ผู้ใช้บันทึกวันที่/บัญชีบทบาท/คำร้องหรือชุดเกณฑ์/Expected/Actual แบบไม่ใส่ credentials หรือ tokens.

| ID | Requirement / สิ่งที่ผู้ใช้ตรวจ |
|---|---|
| W3-01 | S03: PDF ≤10 MiB อัปโหลด/แทนที่ได้; ไฟล์ผิดชนิด/เกินขนาดถูกปฏิเสธ; เจ้าของอื่นเข้าถึงไม่ได้ |
| W3-02 | S03: native text/OCR และ missing/pending/failed/ready แสดงตามผลจริง; extraction เก่าของไฟล์ที่ถูกแทนที่ไม่ทับไฟล์ใหม่ |
| W3-03 | S03/S04: เริ่ม/เสร็จ upload invalidate Matching เก่า; session/ข้ามแท็บและ draft เดิมยังทำงาน |
| W3-04 | S04: มีข้อมูลจริงทั้งสองแหล่ง Combined ใช้ Profile 30% / Resume 70%; Skills/Resume ใช้แหล่งที่เลือก 100% |
| W3-05 | S04: Combined เหลือแหล่งเดียวใช้ 100%; ไม่มีทั้งคู่แจ้งข้อมูลไม่พร้อม; Explicit Skills/Resume ไม่ fallback อีกแหล่ง; score 0 ไม่ถือว่าข้อมูลหาย |
| W3-06 | S04: งานจริงที่ published/ไม่หมดอายุ, technical tokens, filters/ranking/actual weights/reasons/no fabricated score; ถ้ายังไม่มีบริษัทหรืองานจริง บันทึกข้อจำกัดตามจริง |
| W3-07 | C04: เลือก Academic Period จริง; Backend ใช้ปีจาก period และ Student.major จาก DB; IT/INE และคนละปีไม่ปะปน |
| W3-08 | C04: ไม่มี Active Set/ไม่มี active course/เกณฑ์ไม่สมบูรณ์ = configuration_required; ไม่มี Legacy fallback; POST S05 ถูกปฏิเสธและไม่เกิดคำร้อง/ประวัติ/คิวใหม่ |
| W3-09 | C04: Default GPAX >2.50 แบบ strict; 2.49/2.50 ไม่ผ่าน, 2.51 ผ่านส่วน GPAX; threshold ที่ตั้งไว้จริงถูกใช้; ค่า missing/invalid ไม่ผ่าน |
| W3-10 | C04: Default Minimum C; C ขึ้นไปผ่าน, D+/D/F ไม่ผ่าน; Minimum B แล้ว C ไม่ผ่าน; ต้องผ่านทุกวิชา ไม่เฉลี่ย A ชดเชย D+ |
| W3-11 | C04: studying/pending/unselected/missing/invalid/วิชาซ้ำ/วิชาขาด/ต่างสาขา ไม่ผ่าน; request ไม่ถูกสร้างจากข้อมูลเหล่านี้ |
| W3-12 | C04/S05: Direct API ปลอม eligibility/GPAX/threshold/year/program/snapshot/criteria revision หรือข้าม preview ไม่ bypass Backend; JWT/ownership/live actor guards เดิม |
| W3-13 | S05: เกณฑ์เปลี่ยนระหว่างโหลด/ส่งคืน409และไม่มี partial write; ตรวจใหม่ด้วย revision ล่าสุด; ข้อมูลฟอร์มและ grades ที่ยังตรงวิชาอยู่ |
| W3-14 | Student UI: แสดง GPAX จริง/เกณฑ์/ขั้นต่ำ/ผลรายวิชา/เหตุผลภาษาไทย; Submit disabled ระหว่างรอผลหรือผลไม่ผ่าน; แก้ grade แล้ว invalidate ผลเก่าทันที |
| W3-15 | Student UI: Loading/error/retry/เกณฑ์ไม่พร้อม/session/responseเก่า/สลับปีหรือสาขา ไม่ใช้ผล eligible เก่า; การปฏิเสธ C04 ไม่ปิดหรือล้างฟอร์ม |
| W3-16 | S05: เมื่อผ่านทุกเงื่อนไขและอาจารย์พร้อม ส่งสำเร็จเข้าสู่ advisor_review เพียงหนึ่งคำร้อง; snapshot เก็บปี/สาขา/set/revision/GPAX/วิชา/ขั้นต่ำจริงใน transaction เดียว |
| W3-17 | Snapshot: เปลี่ยนเกณฑ์ปัจจุบันภายหลังไม่เปลี่ยน Snapshot/GPAX ของคำร้องเดิม; immutable guards และประวัติวิชาการเดิมคงอยู่ |
| W3-18 | S05: duplicate/concurrent submit ไม่เกิดสอง active requests; Student Cancel ตรวจ ownership/status/locks/history เดิม และไม่ถูก Eligibility gate ขวาง |
| W3-19 | T16: อาจารย์ตาม advisor scope อนุมัติ C04 ที่ Snapshot ผ่านได้ → department_head_review; ไม่ผ่าน/pending/incomplete/configuration_required อนุมัติไม่ได้ |
| W3-20 | H06: Head Teacher/is_department_head/department scope เดิมอนุมัติ C04 ที่ผ่าน → approved; ไม่ผ่านอนุมัติไม่ได้; ไม่มี C04 stage/menu/API แยก |
| W3-21 | T16/H06: Snapshot set/program/year ไม่ตรงคำร้องถูกปฏิเสธ; ใช้ผลวิชาการล่าสุดเทียบ Snapshot เดิม; ไม่มี override และไม่ใช้เกณฑ์ปัจจุบันแทน Snapshot |
| W3-22 | T16/H06: ผ่านคุณสมบัติไม่เปลี่ยนสถานะเอง; Reject ตามสิทธิ์/status/reason เดิมยังใช้ได้แม้ผลไม่ผ่าน; การอนุมัติซ้ำ/คำร้องสิ้นสุด/stale stage ถูกปฏิเสธ |
| W3-23 | Legacy: ไม่มี Snapshot และ Set ID ทั้งคู่ยังอ่าน/พิจารณาตาม workflow เดิม ไม่มี backfill/เดาเกณฑ์; แยกผลตรวจจาก C04 และบันทึก Pending Decision เรื่องนโยบายย้อนหลัง |
| W3-24 | Staff: Workspace อ่านรายละเอียดนักศึกษา/คำร้อง/GPAX/ผลรายวิชา/Eligibility/สถานะ/ประวัติคำร้อง/ประวัติ C04 เดิมได้เฉพาะสาขาที่ได้รับ grant |
| W3-25 | Staff: ไม่มี Verify/Return/Approve UI และไม่มี service writer; direct POST ไป `/api/staff/eligibility-reviews/:id/reviews` ไม่เขียนข้อมูล; grant เดิมไม่ให้สิทธิ์เขียนผล |
| W3-26 | Staff: ไม่มี grant/บัญชีปิด/สิทธิ์ถอน/cross-program/forged request ID ถูกปฏิเสธ Backend; Criteria manage กับ read scope แยกกัน |
| W3-27 | Staff Cancel: เปิดรายละเอียดจากผล C04 แล้ว Cancel เดิมได้เฉพาะสิทธิ์/สถานะที่อนุญาต; reason/confirmation/expected_status/expected_updated_at/live scope/refresh/history เดิม; approved/document_issued/in_progress ยกเลิกไม่ได้ |
| W3-28 | Staff/Admin Criteria: ปี/IT–INE/GPAX/Course CRUD/minimum/status/archive/Legacy Copy Preview/search/filter/จำนวนจริงและจำนวนตรงตัวกรองทำงาน; source Legacy และ Snapshot ไม่เปลี่ยน |
| W3-29 | Criteria RBAC: Staff explicit manage รายสาขา; Admin explicit IT/INE manage/live membership/development restriction; accounts.read อย่างเดียวเขียนไม่ได้; ไม่ auto grant |
| W3-30 | Criteria UX: Shared Modal/Toast/audit before-after/actor/time/revision; draft/confirmation/concurrent409/loading/empty/error/retry/keyboard/focus; Responsive1280/768/390/320; Header/Sidebar/Theme เดิม |
| W3-31 | Preservation: Review table/records/Applied SQL6ไฟล์เดิม; ไม่ Backup/Apply/rollback/ลบข้อมูล/seed/เปิด Admin Approval; Auth/Session/S03/S04/Company/Mentor/Week4 ไม่เปลี่ยน |

**Routes / Entry points:** Student S05 หน้าเดิม (`/api/coop-requests`, `/prerequisite-catalog`, `/eligibility-preview`), T16 `/api/teachers/coop-requests/:id/approve`, H06 `/api/department-head/coop-requests/:id/approve`; Staff หน้าคำร้องเดิม → โหลดผลคุณสมบัติ C04 (`GET /api/staff/eligibility-reviews`, `GET /:id`) → รายละเอียด/Cancel เดิม. Staff/Admin Criteria Workspace และ routes เดิม; ไม่มี C04 decision endpoint.

**SQL:** ไม่ต้องเพิ่ม SQL สำหรับรอบนี้; ใช้ deployed schema/immutable snapshots/ประวัติเดิม. ทั้ง6ไฟล์ของ Phase1/Phase2–4 คงเดิม ห้าม Apply ซ้ำ. `coop_eligibility.review`/`review_programs` เป็นชื่อ compatibility ของ scoped read access เท่านั้น ไม่ใช่ Human Approval permission. ไม่อ้างว่าถอดสิทธิ์เขียนของ PostgreSQL role ด้วย DDL.

**Pending Decisions / Remaining Issues / NEXT TASK:** ผู้ใช้จัดสิทธิ์และ Active Criteria จริงตามกระบวนการเดิม แล้วทำ Manual Acceptance ทั้ง6 Requirements; Matching ยังอาจรอข้อมูลบริษัท/งานจริงตามผลผู้ใช้ก่อนหน้า. นโยบายเปลี่ยน Legacy ที่ไม่มี Snapshot ยังไม่กำหนด จึงรักษาเดิมเฉพาะกรณีนั้น. ส่งผลเพื่อ Final Fix ใน Week3; ไม่เริ่ม Week4.

---

# Previous Phase 1-4 Record - superseded by Week 3 Final above

4 ธันวาคม 2026 · Asia/Bangkok · **Phase1/Phase2–4 SQL APPLIED (ผลผู้ใช้); Staff C04 Review SOURCE / SQL COMPLETE / SEPARATE HEAD C04 APPROVAL NOT REQUIRED / MANUAL ACCEPTANCE PENDING**

**Tests: NOT RUN — USER-OWNED TESTING.** ทุกแถวด้านล่างเป็น PENDING USER RESULTS ไม่ใช่ผลทดสอบจาก Codex.

## Current evidence and behavior

ผู้ใช้ยืนยัน Phase1 Apply สำเร็จ 3 ธันวาคม 2026: intern_system/PostgreSQL16.15; Preflight/CHECK equality PASS ทั้งสอง, Forward COMMIT/exit0, Postflight COMMIT; Legacy IT5/INE5, periods6, prerequisite snapshots0, sets0, grants0, IT/INE revisions1, constraints/indexes PASS. เป็นหลักฐานผู้ใช้ แทนสถานะ BLOCKED จากความพยายามที่ล้มเหลวในประวัติด้านล่าง. **ห้ามแก้/Reapply `20261203_c04_phase1_*.sql`.**

ผู้ใช้ยืนยัน Phase2–4 Preflight PASS / Forward COMMIT exit0 / Postflight COMMIT, CHECK validated/definition consistent, FK/Index/Trigger/Preservation PASS; reviewed grant CHECK MD5 `7559adcf92f84829cb4e3dbae4679a0f`. Legacy IT5/INE5, periods6, requests/snapshots/reviews/grants/new criteria snapshots=0. **ห้ามแก้/Reapply `20261203_c04_phase2_4_*.sql`.** ผู้ใช้ยืนยันไม่ต้องมี Head/Chair C04 Approval แยก หัวหน้าภาคใช้ H06 เดิมเท่านั้น; ไม่เพิ่มขั้นอนุมัติหรือ workflow gate.

- Staff/Admin ใช้ Criteria Workspace ร่วมกัน: Modal create/edit, Preview copy + source revision, year/program/status, search, real counts, GPAX card, course minimum, archive/confirmation/toast/history. ไม่เปลี่ยนหน้าอื่นหรือ Branding.
- Admin Account Detail → **สิทธิ์เกณฑ์ / ตรวจ C04**: password confirmation + If-Match + accounts.read/permissions.write + Shared Admin Audit. Staff manage=`coop_prerequisite_catalog.manage`; review=`coop_eligibility.review` แยกตาม IT/INE. Admin จัดการเกณฑ์ต้อง explicit `coop-prerequisite-catalog.IT.manage` / `.INE.manage`. ไม่มี Auto Grant; Admin Course updated_by=NULL ไม่ลง Admin UUID ใน Staff FK.
- S05 เดิมเลือก Academic Period จริง; Backend ตรวจ period ID แล้วใช้ period.academic_year + Student.major จาก DB ไม่ใช้ปีจากนาฬิกา/Client. ไม่มีชุดเกณฑ์/active courses→configuration_required ไม่ใช้ Legacy fallback. **ไม่เพิ่ม Business Eligibility Gate:** เมื่อเลือก period แต่ไม่มีเกณฑ์ คำร้องยังส่งได้โดยไม่มี criteria snapshot และตรวจยืนยัน C04 ว่าผ่านไม่ได้. รักษาการส่ง/อัปเดตสถานะกำลังเรียนเดิมระหว่างรอนโยบาย ไม่อ้างว่าเป็นนโยบายใหม่ที่ยืนยันแล้ว.
- Snapshot schema Phase2–4 Apply แล้วตามผลผู้ใช้; อ่าน/จัดการคำร้องเก่ายังใช้ compatibility accessor ได้. ไม่มี backfill หรือเดาปี Legacy/คำร้องเก่า. Staff Review ใช้ Schema ที่ Apply แล้วตามเดิม ไม่ต้องรอ Head SQL.
- Snapshot มี set ID/revision/year/program/GPAX ณวันยื่น/threshold/operator/course code/name/English/minimum/order + Set FK + immutable guard. Original prerequisite snapshots และ Academic State/History เดิมคงเดิม. การแก้เกณฑ์ภายหลังไม่เปลี่ยนเกณฑ์หรือ GPAX ที่ใช้พิจารณาคำร้องเก่า.
- Shared server engine: GPAX >2.50, ไม่ round ทศนิยมเกินสองตำแหน่ง; minimum C ขึ้นไปหรือค่าที่เข้มงวดกว่าของแต่ละวิชา; ไม่เฉลี่ยข้ามวิชา. eligible/ineligible/pending_grades/incomplete/configuration_required พร้อมผลรายวิชา/counts/reasons. Academic passed เดิมอาจได้ D+/D ซึ่งไม่ผ่าน C04.
- Staff Queue อยู่ในหน้าคำร้องเดิม → **โหลดคิวตรวจ C04**: filters/year/program/evaluation/review/search/page/detail/history; explicit review grant. Verify เฉพาะ eligible, return พร้อมหมายเหตุ; Student→Request locks, Academic/Criteria/Review revisions, operation id/replay และ append-only history. เปลี่ยนเกรด→review_needed; same-revision override ถูกปฏิเสธระหว่างรอนโยบาย. ไม่เปลี่ยน S05/T16/H06.

**Scope correction — 4 ธันวาคม 2026:** Separate Head/Chair C04 Approval **NOT REQUIRED**. ไม่มี Head C04 workspace/menu/API/typed actor/stage/SQL เพิ่มเติม; หัวหน้าภาคใช้ H06 เดิม. Staff Review ยังคง verify/return พร้อม explicit grants/revisions/idempotency/history ไม่ใช่อีกขั้นอนุมัติคำร้อง.

## SQL activation status

Phase1 และ Phase2–4 Apply สำเร็จแล้วตามผลผู้ใช้ ห้ามแก้หรือ Apply ซ้ำ. Head SQL Proposal ที่ยังไม่ Apply ถูกถอดแล้ว; **ไม่มี Migration เพิ่มสำหรับงานนี้**. Model/Integrity กลับตรง Staff-only Review contract เดิม: Staff FK NOT NULL, decision verify/return และ unique request+academic+criteria revision. ไม่แก้ Database/Snapshot/Legacy/Grants/Periods หรือข้อมูลจริง.

## Manual acceptance by phase and role

ทุกแถว **PENDING USER RESULTS** ใช้ environment/บัญชี/ข้อมูลจริงที่ผู้ใช้จัดให้ ไม่มี Mock/Seed/Fake Data. Checklist S05/T16/H06 เดิม 59 กรณียังรอผลผู้ใช้.

| Phase / Role | สิ่งที่ผู้ใช้ตรวจ | Status |
|---|---|---|
| P1 Staff | IT-only/INE-only/no grants; backend ปฏิเสธ cross-program/set/course/year | PENDING USER RESULTS |
| P1 Staff | Year create/edit/select/status/archive; active ซ้ำปี+สาขาไม่ได้; ไม่ลบ shared periods | PENDING USER RESULTS |
| P1 Staff | Legacy Preview5/5/copyขั้นต่ำ C; sourceยังNULL/ไม่ระบุปี; copy annual คงขั้นต่ำเดิม; source revision เปลี่ยน409 | PENDING USER RESULTS |
| P1 Staff | Course CRUD/toggle/archive/code9หลัก/name/duplicate/order/minimumเฉพาะ A/B+/B/C+/C | PENDING USER RESULTS |
| P1 Staff | GPAX default2.50/configurable0.00–4.00; reject2.501/negative/>4/null; concurrent edit/active conflicts | PENDING USER RESULTS |
| P1 Staff/Admin UX | Modals/preview/search/filter/real counts/history/confirm/toast; cancel/draft/409/retry | PENDING USER RESULTS |
| P1 Admin | Explicit IT/INE, direct/Teacher Admin actor, updated_by=NULL ไม่ใช่ Admin UUID ลง Staff FK | PENDING USER RESULTS |
| P1 Admin | Grant/revoke manage/review แยกสาขา; password/If-Match/accounts.read/permissions.write/Audit; no auto grant | PENDING USER RESULTS |
| P1 Audit | Staff/Admin actor/operation/before/after/time; history scope; archive เก็บข้อมูล | PENDING USER RESULTS |
| P2 Student | S05 formเดิม/period selectorจริง; Backend major/year; no separate request/menu | PENDING USER RESULTS |
| P2 Student | exact year/program active set/courses; no config/empty courses=configuration_required; no Legacy fallback | PENDING USER RESULTS |
| P2 Student | GPAX/minimum/actual/status/count/progress/reasons; editเฉพาะactual grade; ห้ามส่งผลประเมิน/thresholdเอง | PENDING USER RESULTS |
| P2 Student | period/program change/session change ไม่ใช้ stale grades/response; draft preserved | PENDING USER RESULTS |
| P2 Snapshot | load→submit criteria changed409; snapshot ref/revision/year/program/GPAX/minครบ; future criteria ไม่เปลี่ยนคำร้องเก่า | PENDING USER RESULTS |
| P2 Compatibility | legacy requests readable/manageable; schema pending visible; no backfill/guessed year | PENDING USER RESULTS |
| P3 GPAX | 2.49 FAIL/2.50 FAIL/2.51 PASS ที่ threshold2.50; ไม่ round ค่าผิดให้ผ่าน | PENDING USER RESULTS |
| P3 Grades | C boundary: A/B+/B/C+/C PASS, D+/D/F FAIL; minimum B แล้ว C FAIL; ไม่เฉลี่ย A ชดเชย D+ | PENDING USER RESULTS |
| P3 Results | studying→pending_grades; missing/invalid→incomplete; no config→configuration_required; eligible เฉพาะครบทุกเงื่อนไข | PENDING USER RESULTS |
| P3 Academic | Existing studying update window/once-only/history/revision/original snapshots เดิม; latest grade เทียบ snapshot minimum | PENDING USER RESULTS |
| P4 Staff | Scoped queue/year/program/evaluation/review/search/paging/detail; no review grant ไม่มีสิทธิ์ | PENDING USER RESULTS |
| P4 Staff | verify เฉพาะ eligible; return+reason; no pending/failed/incomplete verify; genuine actor/time/revisions | PENDING USER RESULTS |
| P4 Safety | Student→Request locks/stale409/same-operation replay/body mismatch denied/same-revision override denied | PENDING USER RESULTS |
| C04 Scope | ไม่มี Head C04 menu/API/approval แยก; Head ใช้ H06 เดิม; Staff Review ไม่เปลี่ยน general request status และไม่มี gate ใหม่ | PENDING USER RESULTS |
| P4 History | grade changed→review_needed; append-only; S05/T16/H06/general status ไม่เปลี่ยน | PENDING USER RESULTS |
| Security | JWT/live account/grants/expired/revoked/ownership; spoof evaluation/snapshot/minimum/program denied | PENDING USER RESULTS |
| SQL | สองชุด C04 ที่ Apply แล้วคงเดิม; ไม่มี Head migration/typed actor/stage ที่ต้องเปิดเพิ่ม | PENDING USER RESULTS |
| UX | Desktop/tablet/mobile1280/768/390/320; local table scroll/keyboard/focus/Escape/labels/loading/empty/error/retry/toast | PENDING USER RESULTS |
| Regression | Header/sidebar/branding/auth/F05/S03/S04/general approvals; no Admin Approval activation/Week4 | PENDING USER RESULTS |

## Pending decisions / next task

Separate Head/Chair C04 Approval **NOT REQUIRED**, ไม่ใช่ BLOCKED; ไม่ต้องตัดสินใจ Staff-before-Head หรือเปิด Head action. Permission Assignment, Criteria Configuration และ Manual Acceptance ยัง PENDING USER RESULTS. นโยบายเดิมเรื่องการยื่นขณะกำลังเรียน/การแก้ผลตรวจซ้ำยังคง Pending โดยไม่เปลี่ยนพฤติกรรมเดิมหรือเพิ่ม gate. ไม่เริ่ม Week4.

---
# Previous Phase 1 Record — superseded by current status above

3 ธันวาคม 2026 · Asia/Bangkok · **PENDING ACTIVATION / PENDING USER RESULTS**

Source ใช้ Catalog เดิมร่วมกับชุดเกณฑ์รายปี; ไม่ใช่ Student Eligibility Gate และไม่เปลี่ยน Approval Workflow. **Tests: NOT RUN — USER-OWNED TESTING.** Checklist นี้ไม่ใช่ผลทดสอบหรือการอนุญาตให้ Codex Execute Tests.

## Activation โดยผู้ใช้

**User-reported Live Preflight — 3 ธันวาคม 2026:** PASS/COMMIT, `intern_system` / PostgreSQL16.15; IT5/INE5 legacy courses, snapshots0, periods6, external Catalog FK dependencies0, audit triggers4 enabled. เป็นหลักฐานจากผู้ใช้ ไม่ใช่ผล Execute ของ Codex. Docker API เคยปฏิเสธ Codex ในรอบพัฒนา; ไม่ใช้ข้อจำกัดเดิมลบผลผู้ใช้ล่าสุด.

**Actual user execution — 3 ธันวาคม 2026:** Forward exit3 ที่ `Existing CHECK drift: staff_account_audit_values`, ไม่มีCOMMIT และrollbackเมื่อconnectionสิ้นสุดตามผู้ใช้รายงาน. Postflightพบ `coop_eligibility_criteria_sets` ไม่มี จึงยังไม่ใช่ผล Postflightผ่าน. ผลนี้แทนREADYจากStaticReviewรอบก่อน; ไม่มีMigrationถูกApplyสำเร็จจากความพยายามนี้.

**Activation Readiness: BLOCKED pending read-only verification.** แก้ForwardเฉพาะCHECK guard: ถอดtemporary probe ADD/DROP, ใช้fixed dollar-quoted expected raw expressionsจากผู้ใช้เปรียบเทียบตรงกับ `pg_get_expr(conbin,conrelid)` ด้วย `IS DISTINCT FROM`; ตรวจrelation/name/contype=c/convalidated=trueและRAISEเมื่อDriftเช่นเดิม. ไม่parseexpectedเป็นCHECKใหม่ ไม่normalize ไม่อ่านactualไปกำหนดexpected. Target PostgreSQL16/intern_system; Transaction/AdvisoryLock/FKGuards/Fingerprints/GPAX>2.50/Cขึ้นไป/Legacyเดิมคงเดิม. Sourceแก้แล้ว แต่ต้องให้ผู้ใช้ยืนยันequalityและrollback cleanlinessจริงก่อนApplyอีกครั้ง.

SQL ทั้งสามไฟล์อยู่ใน `backend/src/db/migrations/`:

1. `20261203_c04_phase1_preflight.sql` — Read-only: target, exact equalityต่อfixed raw expressionsทั้งสอง, validated CHECK identity, ไม่มีC04table/probeconstraints/coursecolumnsค้าง, columns/constraints/indexes/auditguards/dependenciesและจำนวนข้อมูลเดิม. ไม่มีcleanup/DDL/การสร้างprobe.
2. `20261203_c04_phase1_forward.sql` — Forward-only transaction: เพิ่มชุดเกณฑ์และ nullable scope/grade/archive บนตารางรายวิชาเดิม; partial unique indexes; composite FK ตรวจสาขา; ขยาย Shared Audit และ Admin permission allowlist. Fingerprint ภายใน transaction ตรวจว่ารายวิชาเดิม, grants, Academic Period และ Snapshot ไม่เปลี่ยน. หากพบ schema drift จะ rollback ไม่ยกเลิก constraints เพื่อบังคับผ่าน.
3. `20261203_c04_phase1_postflight.sql` — Read-only: ตรวจ index table/ordered keys/btree/predicates/validity, PK/FK fields/targets/actions, CHECK presence/validation ผูกกับตารางจริง; แสดง CHECK expressions ทั้งชุดรวม Staff/Admin ให้ผู้ใช้เทียบ Forward โดยคง casts ทั้งหมด. การตรวจโครงสร้างอัตโนมัติไม่ใช่การพิสูจน์ CHECK expression equality. แสดง columns/defaults/legacy counts/program revisions/grant counts; ทันทีหลัง Apply ต้องไม่มีชุดเกณฑ์รายปีที่ถูกสร้างอัตโนมัติ.

Windows CMD จาก Repository root สำหรับ Read-only Verification ก่อนApplyใหม่ (ไม่Backup):

```cmd
docker exec -i -e "PGOPTIONS=-c default_transaction_read_only=on" intern_postgres psql -X -U postgres -d intern_system -v ON_ERROR_STOP=1 -P pager=off < "backend\src\db\migrations\20261203_c04_phase1_preflight.sql"
```

Expected Verification Results: สองแถวต้อง `validated_check_found=t` และ `exact_match=t`; `no_c04_table=t`, `no_probe_constraints=t`, `no_c04_course_columns=t`; LegacyIT5/INE5/snapshots0/periods6/externalFK0/auditguardsเดิมและจบCOMMIT. COMMITอย่างเดียวไม่ยืนยันผ่านถ้าbooleanใดเป็นfalse. ถ้าพบสิ่งค้างหรือDriftให้หยุด ไม่cleanup/reset/dropเอง. ยังไม่ส่งคำสั่งApplyซ้ำในขั้นนี้.

หลังRead-onlyผ่าน ผู้ใช้จึงพิจารณาApplyForwardด้วยตนเอง; Postflightใช้หลังForwardCOMMIT/exit0ไม่มีERRORเท่านั้น. ผลที่คาดหลังActivationคือPostflightCOMMIT, LegacyIT5/INE5/snapshots0/periods6/criteria_sets0ทันทีหลังApply, revisions/grantsเดิม และDefinitions/PredicatesตรงForward. ไม่มีขั้นตอนBackup/AutoGrant/ข้อมูลใหม่อัตโนมัติ. PostgreSQLExecute/ManualAcceptanceยังPending.

Focused source review: Admin create/copy/update/archive ใช้ `updated_by=NULL` และ Shared Admin Audit actor จาก live principal; Staff FKไม่รับAdminUUID. S05 submissionใช้ Legacy catalog/revision เดิม; Admin legacy list/detail และ discovery queries ของ utilitiesเดิมกรอง `criteria_set_id IS NULL` หลังติดตั้งC04. ไม่พบ course upsert/ON CONFLICT/updateOnDuplicate/ignoreDuplicates ใน CRUD paths ปัจจุบัน; create/bulkCreate เป็น INSERT ปกติ ไม่มี conflict targetที่ต้องเปลี่ยน. ไม่รัน utility/seeder หรือเพิ่มข้อมูลใด.

Staff ใช้ explicit grant เดิม `coop_prerequisite_catalog.manage` ราย IT/INE. Admin ใช้สิทธิ์ใหม่ `coop-prerequisite-catalog.IT.manage` และ `coop-prerequisite-catalog.INE.manage` ผ่านหน้าจัดการสิทธิ์เดิมโดยผู้มีสิทธิ์จริง; ไม่มี Auto Grant. Admin ยังคง Local Development restriction และ live membership/session เดิม. เปิดผ่าน Workspace เจ้าหน้าที่ภาควิชา → เกณฑ์การออกสหกิจศึกษา. ไม่เปิด Super Admin Approval flags.

Shared Staff Audit ยอมให้ `department=NULL` เฉพาะ C04 ซึ่งใช้ explicit program grants; Teacher audit เดิมยังบังคับ department ที่ไม่ว่าง. ไม่เดาภาควิชาจากข้อความหรือสาขา. Staff audit snapshots และ Admin audit snapshots เก็บ genuine actor ผ่าน adapter เดิม พร้อม operation/before/after/revision และเวลา DB. ชุดเกณฑ์/รายวิชาที่ลบเก็บเป็น Archive ทั้งหมดเพื่อรักษาประวัติ; ปิดใช้งานปกติสามารถเปิดกลับได้.

**Confirmed Business Rules — 3 ธันวาคม 2026:** IT/INE ใช้ค่าเริ่มต้น GPAX >2.50 และเกรดขั้นต่ำ C ทุกวิชา. Minimum Grade Options เฉพาะ A/B+/B/C+/C; Staff/Admin เพิ่มความเข้มงวดได้แต่ต่ำกว่า C ไม่ได้. ที่เกณฑ์ C: A/B+/B/C+/C ผ่าน, D+/D/F ไม่ผ่าน; กำลังเรียนเป็น Pending Grade ไม่ถือว่าผ่าน. ตรวจทีละวิชา ไม่เฉลี่ยเกรดข้ามวิชา. ตัวเปรียบเทียบโดเมน C04 ยังไม่ถูกเรียกจาก S05/Request/Approval ใน Phase1; actual Grade Options และ normalization ของ S05 เดิมคงทั้ง8เกรด.

Legacy IT5/INE5 ยังคง `criteria_set_id=NULL`, `minimum_grade=NULL` และไม่เดาปี. เมื่อผู้ใช้เลือกปีและคัดลอก Legacy เข้าชุดรายปีเท่านั้น วิชาที่คัดลอกใหม่เริ่มขั้นต่ำ C; ไม่แก้ source Legacy. คัดลอกชุดรายปีเดิมคงขั้นต่ำที่ตั้งไว้ตั้งแต่ C ขึ้นไป ไม่ลดค่าที่เข้มงวดกว่า. รายวิชาใหม่ในชุดที่สร้าง/แก้ผ่าน Staff/Admin ถ้าไม่ส่งขั้นต่ำจะใช้ C; explicit NULL/ค่าว่าง/ค่าต่ำกว่า C ถูกปฏิเสธ. Model/SQL CHECK กำหนด scoped row ต้องมีขั้นต่ำที่ถูกต้อง; Column ยังคง nullable และไม่มี global DEFAULT C เพื่อรักษา Legacy. ชุดใหม่เริ่ม inactive และ GPAX >2.50 เช่นเดิม; ไม่เปลี่ยน Academic Period/Student Catalog/Submission/Academic Update.

## Manual Acceptance — PENDING USER RESULTS ทุกข้อ

ใช้บัญชี/ข้อมูลจริงที่ได้รับสิทธิ์และ environment ที่ผู้ใช้จัดให้ ไม่สร้าง Mock/Seed/Fake Data หรือ Database Mutation Tests บนข้อมูลจริง. ยังคง Checklist คำร้อง 59 กรณีใน `COOP_REQUEST_MANUAL_TEST_CHECKLIST.md` โดยไม่อ้างว่าตรวจแล้ว.

| รายการ | สิ่งที่ผู้ใช้ตรวจ |
|---|---|
| Activation | Preflight/Forward/Postflight; ข้อมูลเดิมและ Snapshot ไม่เปลี่ยน; ไม่มีปี/วิชา/grade/grant ถูกสร้างเอง |
| สิทธิ์ Staff | Grant IT อย่างเดียวเห็น/จัดการ IT; INE อย่างเดียวเช่นกัน; ไม่มี grant ไม่มีสิทธิ์ |
| สิทธิ์ Admin | เฉพาะสิทธิ์รายสาขาที่ได้รับ; teacher membership และ direct admin คง actor/session จริง; accounts.read อย่างเดียวไม่ให้จัดการ C04 |
| Backend Scope | ปลอม role flag, program, set ID/course ID ของอีกสาขา/ปี, ไม่มี JWT/หมดอายุ/ถูก revoke ต้องถูกปฏิเสธ |
| ปีการศึกษา | เพิ่ม/เลือก/แก้ปี 1–9999; IT/INE แยกกัน; ค่าไม่ใช่ integer/ว่าง/นอกช่วงถูกปฏิเสธ; Academic Period กลางคงเดิม |
| ชุดเกณฑ์ซ้ำ | มี inactive revisions ได้; เปิดพร้อมกันปี+สาขาเดียวกันได้สูงสุด 1 ชุด; อีกสาขาไม่กระทบ |
| GPAX Default | ชุดใหม่ IT/INE เก็บ threshold 2.50/operator gt/inactive; เปลี่ยนปีหนึ่งไม่กระทบปีอื่น |
| GPAX Boundary | เกณฑ์ 2.50: 2.49 ไม่ผ่าน, 2.50 ไม่ผ่าน, 2.51 ผ่านตาม strict >; ไม่เปลี่ยนสถานะคำร้อง |
| GPAX Validation | รับ 0.00–4.00 ไม่เกินสองทศนิยม; ปฏิเสธค่าลบ/>4/NaN/ว่าง/null/สามทศนิยม; ไม่ใช้ threshold คงที่ในตัวเปรียบเทียบ |
| คัดลอก | เลือก source จริงสาขาเดียวกัน; Legacy IT5/INE5 ที่คัดลอกได้ขั้นต่ำ C โดย source ยัง NULL/ไม่ระบุปี; ชุดรายปีที่มีขั้นต่ำสูงกว่า C คงค่านั้น; code/name/English/order/status ไม่เปลี่ยน |
| Course CRUD | Staff/Admin เพิ่มวิชาไม่ระบุขั้นต่ำ→C; UI เลือก C เริ่มต้นและมีเฉพาะ A/B+/B/C+/C; แก้ขั้นต่ำให้เข้มงวดขึ้นได้; ไม่แสดงตัวเลือกว่าง/D+/D/F |
| Course Validation | code9หลัก/ชื่อไม่ว่าง≤255/order integer0–10000; API/Model/SQLปฏิเสธ minimum_grade D+/D/F/NULL/ว่าง/ค่าที่ไม่อยู่ในตัวเลือกสำหรับ scoped rows; LegacyยังNULL; codeซ้ำในชุดเดียวกันถูกปฏิเสธ |
| Minimum Grade Boundary | ที่ขั้นต่ำ C: A/B+/B/C+/C ผ่าน และ D+/D/F ไม่ผ่านตามตัวเปรียบเทียบรายวิชา; ขั้นต่ำ B ต้องไม่ถือ C ว่าผ่าน; เปลี่ยนวิชาหนึ่งไม่กระทบขั้นต่ำอีกวิชา/ปี/สาขา |
| Pending / Per-course | กำลังเรียน→pending_grade แม้ยังไม่มีเกรด ไม่ถือว่าผ่าน; วิชาหนึ่งได้ A และอีกวิชาได้ D+ ต้องไม่เฉลี่ยให้วิชา D+ ผ่าน; ไม่เพิ่ม Eligibility Gate หรือเปลี่ยนผล S05 ใน Phase1 |
| Course Status | เปิด/ปิดวิชาได้; ลบ→Archive/Inactive; archived แก้ไขไม่ได้และยังอ่านประวัติได้ |
| Set Archive | ลบ→Archive/Inactive; รายวิชาเดิมยังอยู่; ไม่ลบ Academic Period/คำร้อง/Snapshot; archived set เขียนไม่ได้ |
| Concurrency | สองแท็บแก้ชุด/วิชาจาก revision เดียวกัน: สำเร็จครั้งเดียว อีกครั้ง409; duplicate activation/create course ถูก index ป้องกัน; ไม่มี partial write |
| Audit | Staff/Admin create/edit/toggle/archive/copy/legacy edit มี actor/operation/before/after/time จริงใน Shared Audit; rollback ไม่มี orphan audit; ไม่เปลี่ยนผู้แก้เดิมเป็น actor คนอื่น |
| Legacy Regression | Catalog เก่าใช้คำร้องใหม่ตามเดิม; รายวิชาของชุดรายปีไม่รั่วไป Student Catalog; คำร้องเดิม/Original Snapshot/Latest Academic State/History และ Staff Teacher Audit คงเดิม |
| UI States | Loading/empty/error/schema pending/retry/403/session changed; ปุ่มกดซ้ำไม่ได้; backend errors ไม่แสดงข้อมูลลับ |
| Draft/Confirmation | สลับปี/สาขา/เปลี่ยนรายวิชาขณะมีร่างผ่าน Shared Confirmation; Cancel คงร่าง; ยืนยันละทิ้งคืนค่าจริง; navigation guard/Toast; modal Escape/focus |
| Responsive | 1280/390/320 px, ตารางเลื่อนภายในพื้นที่, ชื่อยาว, keyboard/focus/labels, IT/INE pressed state, Sidebar/Branding เดิม |
| Out of Scope | S03/S04 คงเดิม; ไม่เปิด S05 Gate, Student Application, Chair Approval, Admin Approval Workflow หรือ Week 4 |

Pending Decisions: เกรดขั้นต่ำCและRawCHECKExpressionsยืนยันครบแล้ว ไม่ขอซ้ำ; ปีLegacyยังผู้ใช้เลือกเอง. Pending Activation: ต้องยืนยันผลRead-onlyexactequality/ไม่มีสิ่งค้างหลังrollbackจากguardใหม่ก่อนApplyอีกครั้ง. การเชื่อมเกณฑ์เข้าคำร้อง/EligibilityGate/การรับรองวิชาการอยู่นอกPhase1 ไม่เริ่มเอง.
