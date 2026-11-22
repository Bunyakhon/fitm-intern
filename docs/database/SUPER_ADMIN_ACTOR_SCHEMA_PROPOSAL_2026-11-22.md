# Super Admin Actor and Schema Change Proposal

วันที่ 22 พฤศจิกายน 2026 (Asia/Bangkok) — **ANALYSIS AND PROPOSAL ONLY — NOT APPLIED**

**Approved Policy Updateล่าสุด:** ProjectOwnerอนุมัติD01ทั้ง5ApprovalOperationsภายในภาควิชาที่ระบบรับผิดชอบด้วยexplicitpermissions, D02คนเดียวสองขั้นแยกCommand/Transaction/Audit, append-onlyHistory, officialdelegationสำหรับdelegatedsigning และD08 stagedplanningเท่านั้น. Sourceได้ต่อยอดauthorization/scope/activationguard/Writeraudit/history/signatorycontractsแล้ว แต่department/authoritystoresยังขาดจึงfailclosed. ไม่เปิดgrants/routes/WriteหรือApplySchema. [Approved Policies Runbook](SUPER_ADMIN_APPROVAL_READINESS_RUNBOOK_2026-11-22.md#approved-policies-and-source-integration--22-november-2026) เก็บtechnicalproposals/6Stagesและblockers. StatusPendingของนโยบายชุดนี้ในrecordsก่อนหน้าถูกแทนเฉพาะส่วนที่อนุมัติ;D03–D06คงเดิม. **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED**

**Exact Preflight/Preservation Source ล่าสุด:** เพิ่ม detached read-only query generators และ pure tri-state assessors ตามคำสั่ง Exact Schema Preflight & Data Preservation Readiness; **PREPARED / NOT EXECUTED / actual DB NOT VERIFIED**. ไม่สร้าง migration executor/ไม่ Apply/ไม่เปิด grants หรือ Admin Write. [Readiness Runbook](SUPER_ADMIN_APPROVAL_READINESS_RUNBOOK_2026-11-22.md) เก็บ Matrix/แผนตรวจ11ขั้น/rollback limits; CHECK deparser ambiguity/target-specific evidence และ precommit integration ยังต้องดำเนินการในงานอนุญาตแยก. D01 details/signatory/D08 PENDING และ D02 APPROVED คงเดิม; ไม่เปลี่ยนข้อเสนออื่นในรายงาน

**Readiness ล่าสุดตามคำสั่ง D01 Policy Finalization:** เตรียม `backend/src/db/prepared/superAdminApproval.migration.js` เป็น pure expansion/guarded rollback draft จาก source contract; **PREPARED / NOT APPLIED / deploymentReady=false** ไม่มี runner/exact live verifier และไม่ได้เรียก builder/SQL. เพิ่ม subject/history binding ใน pure Snapshot v2 โดยไม่ต่อ generation. D01 operation keys/grants/scope/history และ document evidence/signatory ยัง PROPOSED/Pending; D02 APPROVED คงเดิม. [Current Readiness Update](SUPER_ADMIN_D01_COMPATIBILITY_2026-11-22.md#current-readiness-update--22-november-2026) ระบุ 8 ขั้น deployment/recovery และข้อจำกัด. ไม่เปิด writer/active Models/permission grants และ **Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED**. ข้อความในตาราง D08 เดิมที่ว่ายังไม่สร้าง installer ยังคงถูกต้อง: Migration draft ไม่ใช่ executable installer

**D01 ต่อเนื่องล่าสุด:** ผู้ใช้ยืนยันหลักการ Operation-based Super Admin Access โดยแยก actual actor/responsible academic/responsible staff/signatory/subject แล้ว; Matrix/scope/grants และ signatory authorization ยังเป็น Proposed/Pending. Reader/Snapshot compatibility Source และแผน Migration ที่ยังไม่ Apply อยู่ใน [D01 Compatibility Report](SUPER_ADMIN_D01_COMPATIBILITY_2026-11-22.md). ทุก Admin Approval write gate ยังคงปิด หลักการนี้ไม่อนุมัติ Global Bypass หรือ deployment

**สถานะต่อเนื่องหลังรายงานนี้:** คำสั่ง Project Owner เรื่อง D02 Approved วันที่เดียวกันอนุมัติให้ Admin คนเดียวพิจารณาสองขั้นแยก Command/Transaction/Audit ตามลำดับได้ โดยไม่บังคับเหตุผลเพราะเป็นคนเดียวกัน. สถานะ D02 Pending/ข้อเสนอการแยกบุคคลในรายงานเดิมด้านล่างถูกแทนที่เฉพาะส่วนนี้; D01 scope/governance และ document signatory/approval snapshot integration ยัง Pending. Source ที่เตรียมและข้อจำกัดปัจจุบันอยู่ใน [Current Approval Preparation](SUPER_ADMIN_APPROVAL_PREPARATION_2026-11-22.md). ไม่มีการ Apply Schema หรือเปิด Admin write

Super Admin ยังเขียนงานธุรกิจได้ไม่ครบ เพราะสิทธิ์ของ Service, ตัวตนผู้ทำรายการใน FK/CHECK/Trigger และนโยบายผู้อนุมัติยังรองรับไม่เท่ากัน การเปิด Route ให้ Admin อย่างเดียวจึงไม่เพียงพอ ข้อเสนอคือขยาย Actor แบบระบุชนิดและมี FK ควบคู่ฟิลด์เดิม แยกผู้ทำรายการจริงออกจากอาจารย์ผู้รับผิดชอบ แล้วเปิดสิทธิ์ทีละ Operation ภายใต้นโยบายที่ได้รับอนุมัติ

รายงานนี้ต่อจาก Current Handoff เรื่อง Super Admin Full Business Access วันที่เดียวกัน อ้างอิง Working Tree ปัจจุบัน รวม Source ที่ยัง Uncommitted ไม่ใช่เฉพาะ HEAD. ไม่ได้เชื่อมต่อฐานข้อมูล จึงยังไม่ยืนยัน Runtime Schema, จำนวนข้อมูล, Constraint validation state หรือผลการใช้งานจริง ข้อเสนอทั้งหมดด้านล่างยังไม่ใช่นโยบายมหาวิทยาลัยที่อนุมัติแล้ว

**Tests: NOT RUN — USER-OWNED TESTING / AS INSTRUCTED.** ไม่มีการรัน SQL, Migration, Tests, Build, Lint, Syntax Checks, Browser Automation, Health Checks, Docker restart หรือแก้ข้อมูลจริง

## 1 Existing Actor Architecture

| ส่วน | พฤติกรรมจาก Source ปัจจุบัน | ผลต่อ Business Write |
| --- | --- | --- |
| Application identity | `auth.middleware.js` ตรวจ JWT/รูปแบบ claim และอ่านบัญชีจริงของ Student, Teacher, Staff หรือ Native Super Admin; Head มาจาก Teacher Database flag | ห้ามเปลี่ยน `req.user`, JWT role หรือ ID เป็นบุคลากรอีกคนเพื่อเข้าถึง Service |
| Native Admin | `super_admins` เป็นบัญชีอิสระ มี credential, active, permissions และ session_version | บันทึก Admin FK ด้วย `super_admins.id` ได้โดยตรง |
| Teacher Admin membership | แถวใน `super_admins` มี `teacher_id` FK, ไม่มี credential ซ้ำ; `teacherAdminGrant.service.js` ตรวจ Teacher active/non-head, credential binding, grant active/version และ fresh password-bound Teacher session อายุสูงสุดประมาณ 15 นาที | ตัวตน Login ยังคง Teacher; การใช้ Admin capability ต้องบันทึก principal/grant ID และย้อนถึง Teacher จริงได้ ห้ามใส่ grant UUID ใน Teacher FK |
| Business relationships | `students.advisor_teacher_id` คือที่ปรึกษาชั้นเรียน; `coop_advisor_teacher_id` คือที่ปรึกษาโครงการ; ไม่ใช่ JWT role ใหม่ | ผู้ทำรายการ Admin ไม่กลายเป็นที่ปรึกษาหรือกรรมการโดยอัตโนมัติ |
| Admin workspaces | `superAdminWorkspaceAccess.js` ใช้ live principal + `accounts.read` และ `overview.read`; Role Workflow กัน Admin read context ไปเป็น Teacher/Head/Staff writer | การเห็น Workspace ไม่ได้ให้ Business mutation capability |
| Current permissions | `superAdmin.policy.js` มี 8 keys: `topic-exams.manage`, `overview.read`, `accounts.read`, `accounts.write`, `accounts.status`, `permissions.write`, `settings.write`, `audit.read` | ไม่มี general Business write permission; `super_admin_permissions_check` จำกัด allowlist นี้ใน DB ด้วย |
| Central audit | `admin_audit_logs.actor_id` FK → `super_admins.id`, RESTRICT; `admin_audit_log_guard` ป้องกัน UPDATE/DELETE/TRUNCATE | รองรับทั้ง Native Admin และ Teacher grant อยู่แล้ว แต่ไม่แทน Business FK/ประวัติรายโมดูล |
| Deployment boundary | Admin policy ใช้ Local Development gate; Production ต้องมี Strong Authentication/MFA ตาม guard ปัจจุบัน | ข้อเสนอนี้ไม่เปิด Production และไม่เปลี่ยน Login/Google identity policy |

`superAdmin.service.js` ใช้ Transaction, Common Admin advisory lock `63828018`, live principal, Password/Confirmation และตรวจ expiry ก่อนจบ privileged write. CO-09 ใช้ server-only manager context และ revalidation หลังรอ lock เช่นกัน เป็นฐานสำหรับออกแบบ Business command context โดยรักษาข้อจำกัดของแต่ละโมดูล

## 2 Blocked Write Operations

คำว่า “ติดข้อจำกัด” ในตารางหมายถึง Source/Schema/Policy gap ไม่ใช่ผลทดสอบ Runtime

| Operation | ส่วนที่มีอยู่ | ข้อจำกัดที่ต้องแก้ก่อนเปิด Admin write |
| --- | --- | --- |
| Advisor stage approve/reject | `roleWorkflow.reviewRequest()` ตรวจเจ้าของ class advisor, stage และ lock Student → Request | `STAGES` ไม่มี Admin; `coop_reviews_actor_check` รับเฉพาะ Student/Teacher/Head/Staff; `coop_reviews_transition_check` ผูกตัวตนกับ stage ต้องเพิ่ม actual Admin และแยก review stage |
| Head stage approve/reject | Head เป็น Teacher + department scope ตาม class advisor ของ Student | ปัญหา Actor CHECK/FK เดียวกัน และต้องตัดสินใจ Admin ข้าม department/ทำสอง stage คนเดียวได้หรือไม่ |
| Staff cancellation | Cancel พร้อม reason และ optional expected status/timestamp เดิม | Staff guard และ review actor จำกัด Staff; ห้ามใช้ Admin ID เป็น `department_staff_id`; คงสถานะที่ cancel ได้เท่านั้น |
| หนังสือขอความอนุเคราะห์/ส่งตัว | `staffDocuments` create/edit/generate/regenerate + version/checksum/snapshot | `coop_documents.created_by/updated_by`, `coop_document_revisions.department_staff_id` ผูก Staff; `missing()` ยังต้องพบ Teacher approvals ทั้ง class/head และ snapshot เลือกจาก actor_role เดิม |
| บันทึก/แก้ผลตอบกลับบริษัท | Service มี correction reason, immutable history และ generated cooperation revision reference | `company_responses` และ `company_response_history.department_staff_id` ต้องเป็น Staff; ต้องแยกผู้บันทึก Admin จากบริษัทผู้ตอบ ไม่เปลี่ยน Company verification |
| นัดนิเทศ/เลื่อน/ส่งลิงก์ซ้ำ | Teacher ต้องเป็น Project Advisor และตรงกับ appointment; พี่เลี้ยงยืนยันผ่าน token เดิม | Appointment `teacher_id` เป็นผู้รับผิดชอบจริง; Event มี Teacher FK หรือ mentor confirmation ตาม flow; ยังไม่มี actual Admin event actor และ durable audit สำหรับ resend |
| บันทึก/complete ผลนิเทศ | `supervisionResult.save/complete` + image ownership + revisions | `author_id`/revision `actor_id` เป็น Teacher FK; `supervision_result_guard` บังคับ confirmed appointment/version/snapshot และ `appointment.teacher_id = author_id`; ผล completed ถูก freeze |
| แก้ผลนิเทศที่ completed | ปัจจุบัน Service และ Trigger ปฏิเสธ | Full access ไม่ใช่สิทธิ์แก้ immutable row ต้องมี correction/reopen policy และประวัติแบบเพิ่มรายการใหม่ก่อน |
| จัดสรร/เปลี่ยน Project Advisor | Student select → requested Teacher accept/reject; confirm แล้วเปลี่ยนไม่ได้ตาม Service | Head direct-assignment route และ Admin account roles ปฏิเสธชัดเจน; Request ไม่มี actual decision actor/history/version สำหรับ Admin intervention ไม่ใช่ FK gap อย่างเดียว |
| แก้แบบประเมินบริษัทของ Student | `companyEvaluation.save()` รับ owner Student, คะแนน 5 ข้อ 1–10; update row เดิม | ไม่มี actual Admin editor/revision history/stale-write contract; ห้ามเรียก save ด้วย Student ID แล้วอ้างว่า Student เป็นผู้ทำรายการ |
| Publish/reject งาน | `roleWorkflow.reviewJob()` ตรวจ pending_review, verified submission, expiry และบันทึก review | `job_posting_reviews.department_staff_id` NOT NULL → Staff; เพิ่ม Admin actor โดยคง transition/rejection reason |
| Create/edit/publish/cancel กิจกรรม | Service มี idempotency key/hash, version, history; Trigger freeze canceled/creation identity | creator/updater/history.staff_id ผูก Staff; ต้องขยาย typed actor และ creation identity tuple ด้วย |
| Catalog CRUD/ย้าย program | Staff active + explicit program grants; course version และ program revisions | `updated_by` FK → Staff และ grant model รับ Staff เท่านั้น; null editor เดิมที่ Model ยอมรับไม่ใช่ช่องทางบันทึก Admin แบบไม่ระบุตัวตน |
| สอบหัวข้อ CO-09 | `topic-exams.manage` เปิด document review และ schedule/committee/status/history สำหรับ Admin แล้ว | ไม่ติด Actor schema สำหรับสิทธิ์ที่มีอยู่; created/updated/reviewed/history actor เป็น string `super_admin:<principal id>` ไม่ใช่ typed FK และไม่ใช่ระบบคะแนนสอบจบ |
| สอบจบ/คะแนนวิชาการรวม 100% | มีเพียง unavailable card ใน Admin workspace และองค์ประกอบประกอบงานบางส่วน | ไม่พบ Final Exam/academic scoring Model/Route/Service ในขอบเขต Source ที่อ่าน ต้องพัฒนา persistence/workflow ใหม่หลังยืนยันนโยบาย |
| บัญชี/Teacher/Head flag/Class Advisor | Admin Management ทำ Create/Edit/Status/Role/Permissions และ guarded deletion แล้ว | ใช้ capability/Password/If-Match/Self/Last-admin guards เดิมได้; Class Advisor เปลี่ยนได้เฉพาะเงื่อนไขไม่มีคำร้องนอก cancelled/rejected ไม่รวม Project Advisor |

การให้ Admin ทำงานข้างต้นไม่ครอบคลุมการส่งงานแทน Student, ยืนยันแทน Mentor, Company self-service/Email verification หรือเปลี่ยน Profile/Authentication ของเจ้าของบัญชี Workflow เหล่านี้ยังใช้ Actor เดิม

## 3 Proposed Schema Changes

### 3.1 Typed actual actor ควบคู่โครงสร้างเดิม

แนะนำเพิ่ม FK เฉพาะชนิดในตารางที่เกี่ยวข้อง เช่น `super_admin_id`, `created_by_super_admin_id`, `updated_by_super_admin_id` และคง Teacher/Staff columns เดิมพร้อม FK เดิม ใช้ RESTRICT สำหรับการลบ/เปลี่ยน principal ที่มีหลักฐานธุรกิจ หลีกเลี่ยง generic `actor_id` ที่ไม่มี FK. Registry กลางสำหรับ Actor ทุกชนิดเป็นอีกทางเลือก แต่ต้องย้ายผู้อ่าน/ข้อมูลและทุกโมดูลกว้างกว่าโจทย์นี้ จึงยังไม่แนะนำเป็นงานเริ่มต้น

แต่ละตำแหน่งผู้ทำรายการต้องมีเพียงชนิดเดียว ไม่ใช่นับรวม creator กับ updater: Staff เดิมหรือ Admin creator หนึ่งชนิด และ Staff เดิมหรือ Admin updater หนึ่งชนิด แถว Admin ใหม่ต้องให้ FK ฝั่ง Staff/Teacher ของ actual actor เป็น null และ Admin FK ไม่เป็น null โดย CHECK ระบุ discriminator/null branches ชัดเจน ป้องกัน CHECK ให้ผล UNKNOWN แล้วปล่อยค่าผิดรูปแบบผ่าน หากคอลัมน์เดิม NOT NULL ให้ผ่อนเฉพาะคอลัมน์นั้นใน deployment เดียวกับ exactly-one CHECK และ FK ใหม่ จึงยังไม่มีช่องให้ row ใหม่ไร้ผู้ทำรายการ

แถวเก่าไม่ UPDATE/backfill immutable history. เมื่อ Admin FK ใหม่เป็น null ให้อ่าน actor ตามฟิลด์เดิมอย่างชัดเจน; ห้ามเติม Admin หรือระบุชื่อคนจากการคาดเดา กรณี legacy ที่ไม่มี editor เช่น Catalog seed ต้องมี legacy/system branch จำกัดกับชุด row เดิมที่ทบทวนแล้ว และ INSERT/UPDATE guard บังคับ typed actor สำหรับ write ใหม่ ไม่ใช้ null เป็น blanket bypass. หากพบ legacy ผิด invariant ให้หยุด deployment ของโมดูลนั้นและจัดการเป็นงานแยก

Admin principal/grant ID คือ FK หลักของการกระทำผ่าน Admin capability; เก็บ identity context ใน Business event และ Central Audit เช่น authenticated actor type/ID และ linked Teacher ID ที่ server resolve จริง ตรวจว่าตรง `super_admins.teacher_id`. Identity binding ของ grant ที่มีประวัติต้องเปลี่ยนเป็น Teacher คนอื่นไม่ได้ และต้องรักษา grant row เมื่อ deactivate. Snapshot ชื่อ/บทบาทเป็นหลักฐาน ณ เวลาเกิดเหตุ ไม่ใช่สิ่งที่ใช้ตัดสินสิทธิ์หรือทดแทน FK

### 3.2 Schema proposal รายโมดูล

ชื่อคอลัมน์/ตารางใหม่ต่อไปนี้เป็นชื่อเสนอสำหรับ Implementation หลังอนุมัติ

| กลุ่ม | เพิ่มหรือเปลี่ยน | Integrity ที่ต้องรักษา |
| --- | --- | --- |
| Permissions | เพิ่ม Business capability keys ใน `superAdmin.policy.js` และปรับ `super_admin_permissions_check` ให้ตรงกัน | Default grants ยังคงเดิม ไม่มี auto-grant; ยังต้องมี session_version/revocation และ Development gate |
| `coop_request_reviews` | เพิ่ม `super_admin_id` FK และ `review_stage` สำหรับ Admin rows; `actor_role='super_admin'` คือ actual authority ส่วน stage เป็น advisor/head/cancellation แยกกัน | Exactly one Student/Teacher/Staff/Admin ตาม actor type; stage + from/decision/to ต้องเป็น transition เดิม; Student submit/cancel เดิมยังอ่านได้ และ reason เดิมต้องคง |
| หนังสือ/Revision/Response | Documents เพิ่ม Admin creator/updater; Revisions/Responses/ResponseHistory เพิ่ม Admin actor FK คู่ Staff เดิม | exactly-one ต่อ actor slot; version, checksum, template version, generated state, immutable response history และ composite generated cooperation-revision FK/Trigger คงเดิม |
| Approval snapshot | เพิ่มรูปแบบ actor descriptor + stage สำหรับ snapshot ใหม่ พร้อม reader รองรับ teacher snapshot เดิม | `staffDocuments.snapshot()/missing()` ต้องยอมรับเฉพาะ approval stage ที่ policy อนุญาต ไม่อาศัย teacher_id ว่างแล้วข้าม validation; ฉบับเก่า/rendered HTML/checksum ไม่แก้ย้อนหลัง |
| `supervision_events` | เพิ่ม Admin actor FK สำหรับ scheduled/rescheduled; ออกแบบ event/audit สำหรับ resend แยกจาก appointment version หากไม่ได้เปลี่ยนนัด | รักษา Teacher events และ mentor confirmation เดิม ไม่ปลอม mentor เป็น Admin; actual actor กับ assigned Teacher เป็นคนละข้อมูล |
| `supervision_results` | เพิ่ม Admin first-author FK คู่ `author_id` Teacher เดิม; แยก invariant ผู้เขียนครั้งแรกจาก assigned Teacher ที่ยังอยู่ใน appointment/snapshot | Teacher author branch ยังต้องตรง assigned Teacher; Admin branch ตรวจ confirmed/version/canonical snapshot เช่นเดิม; actual first-author tuple immutable และไม่มีการเปลี่ยนผู้เขียนเพื่อให้ Admin แก้ draft |
| `supervision_result_revisions` | เพิ่ม Admin revision actor FK คู่ `actor_id` Teacher เดิม; revision แต่ละครั้งบอกผู้แก้จริง | Admin ที่ได้รับอนุญาตแก้ draft เดิมได้โดยเพิ่ม revision ของตน ไม่ rewrite first author; ผล completed, immutable revisions/images และ composite image-appointment FK คงเดิม |
| `job_posting_reviews` | เพิ่ม Admin reviewer FK คู่ Staff | คง pending_review → published/rejected และ reason; reviews ใหม่ต้อง append ใน Transaction เดียวกับสถานะงาน |
| `coop_activities`/history | เพิ่ม Admin creator/updater/history actor FK | ขยาย creator tuple ใน `coop_activity_guard` ให้ป้องกันทั้งชนิดและ ID; คง version+1, creation key/hash, canceled freeze, history guard |
| Catalog | Course เพิ่ม Admin editor FK; Grant เพิ่ม Admin grantee FK คู่ Staff, exactly-one grantee และ unique index แยกต่อชนิด/program/permission; เสนอ append-only `coop_prerequisite_catalog_history` สำหรับ writes ใหม่ | ยังคง IT/INE และ explicit grants; nullability legacy branch ตาม 3.1; ย้าย course ต้องได้รับสิทธิ์ทั้ง source/target, lock programs ตามลำดับ, bump revisions ทั้งคู่; ประวัติใหม่นับเริ่มเมื่อ deploy ไม่สร้างประวัติเก่าที่ไม่มีหลักฐาน |
| Project Advisor | เพิ่ม append-only `coop_project_advisor_history` เก็บ Student/Request, previous/next Teacher FK, actual Teacher/Admin decision actor, action, reason, version/operation key; เพิ่ม revision สำหรับชุดความสัมพันธ์ | แยก Admin nomination/override จาก Teacher acceptance; คง one-current-per-student partial unique และ state/time checks หรือแก้เฉพาะ branch ที่ policy อนุมัติ; legacy confirmed ไม่สร้างผู้ยอมรับสมมติ |
| Company evaluation correction | เพิ่ม version/current-editor fields และ append-only `company_evaluation_revisions` ผูก evaluation/owner Student, actual Student/Admin FK, old/new values, reason, time, operation key | `student_id` ยังเป็นเจ้าของไม่ใช่ actual editor; คะแนนเต็ม/ช่วง/unique Student เดิมคง; first correction เก็บ baseline ที่อ่านได้ ณ ตอนนั้น ไม่กล่าวอ้างประวัติผู้แก้ก่อนมีระบบ |
| Final assessment | เสนอตารางเฉพาะ assessment cycle/attempt, committee, rubric versions/items, individual scores, result publications และ correction history | เป็นโมดูลใหม่ ขอบเขต/จำนวนตารางสุดท้ายรอ policy; FK แยก assessed Student, assigned Teacher/Mentor, actual submitter/admin และ approver; ไม่รวมใน CO-09 rows เดิม |

`supervision_images` มี Appointment FK และ file metadata ไม่ได้มี Teacher author FK ให้เปลี่ยนเป็น Admin. ผู้ทำรายการเชื่อมผ่าน Result/Revision และ Transaction ที่เพิ่มภาพ คง ownership/path/MIME/signature และการเก็บไฟล์เก่าตามระบบเดิม

### 3.3 Constraints และ Trigger ที่ต้องทบทวน

- `coop_reviews_actor_check`, `coop_reviews_transition_check`, reason checks และ readers ต้องเปลี่ยนเป็น contract เดียวกัน Source ปัจจุบันระบุ transition/reason เป็น `NOT VALID`; ยังบังคับ writes ใหม่ แต่ไม่พิสูจน์ว่าข้อมูลเก่าผ่านทั้งหมด ห้ามนำสถานะนี้ไปอ้างว่า Runtime validated แล้ว
- `supervision_result_guard` ต้องรักษา Teacher branch เดิม เพิ่ม Admin branch พร้อม exactly-one FK และ snapshot/version checks ใช้การเปรียบเทียบที่ไม่ปล่อย null ผ่าน รวม typed first-author ใน immutable tuple. `supervision_appointment_guard`, `supervision_result_appointment_guard` และ history/image guards ยังรักษา identity/ผล completed ไม่ถูกปลดเพื่อให้ Admin บันทึกได้
- `coop_activity_guard` ต้องตรึง Admin creator เพิ่ม ส่วน updater เปลี่ยนตามผู้ทำรายการจริงได้ภายใต้ version+1. Idempotency replay ต้องเทียบชนิด principal และ ID ของผู้สร้าง ไม่เทียบ Staff UUID เพียงอย่างเดียว
- Response cooperation-reference trigger, Academic immutable/revision/history-insert guards, Mentor confirmation/token ownership และ account revocation ไม่ต้องผ่อนตามสิทธิ์ Admin. Academic reported grade เดิมเป็น Student-owned ไม่ใช่ final assessment ที่ Admin ได้สิทธิ์ใหม่
- Reviews/CO-09/Catalog ไม่ได้มี DB immutable guard ครบทุกจุดเท่ากับ response/supervision/activity history; ไม่เรียกทุก history ว่า DB append-only ที่ยืนยันแล้ว การเพิ่ม history ใหม่ต้องมี UPDATE/DELETE/TRUNCATE guards และ review insert/current-version consistency ตาม contract ที่อนุมัติ โดยไม่ย้าย audit เดิม
- เพิ่มดัชนีสำหรับ Admin FK และเส้นทางอ่านประวัติ เช่น resource+revision, actor+เวลา; FK ไม่ได้สร้าง index ฝั่ง child อัตโนมัติ เลือก ordinary/partial indexes หลังทราบปริมาณข้อมูล ห้ามสรุปเรื่อง latency หรือ lock duration จาก Source อย่างเดียว

## 4 Required Permission Policies

### 4.1 Capability และ scope ที่เสนอ

| Capability เสนอ | ขอบเขต | ข้อจำกัดก่อนอนุมัติ |
| --- | --- | --- |
| `coop-requests.advisor-review`, `coop-requests.head-review`, `coop-requests.cancel` | ตัดสินใจเฉพาะ stage/transition ของตน | ต้องระบุ cross-department scope และ separation of duties; ไม่ใช้ `accounts.write` เปิดทุก stage |
| `coop-documents.write`, `coop-documents.generate` | ร่าง/แก้ metadata และออก/สร้างใหม่ | แยกสิทธิ์ออกหนังสือจากแก้ร่าง; ไม่เปลี่ยนผู้ลงนามตามผู้กดปุ่ม |
| `company-responses.record`, `company-responses.correct` | บันทึกหลักฐานคำตอบ/แก้ด้วยเหตุผล | ไม่ให้ Admin ยืนยันตัวตนบริษัทหรือเปลี่ยน Email verification |
| `supervision.schedule`, `supervision.resend`, `supervision-results.write`, `supervision-results.complete` | ดำเนินงานให้ assigned Teacher โดยระบุผู้ทำจริง | ไม่ให้ Admin เปลี่ยน assigned Teacher/ยืนยันแทน Mentor หรือแก้ completed ในสิทธิ์เดียวกัน |
| `project-advisors.nominate`, `project-advisors.override` | เสนออาจารย์หรือ administrative reassignment | แยก Teacher acceptance จาก override; override ยังปิดจนกำหนด D03 |
| `company-evaluations.correct` | แก้ Student workplace feedback พร้อม correction history | ยังปิดจนยืนยันผู้อนุมัติ/เวลา/consent และไม่ถือเป็น academic grade |
| `job-postings.review`, `activities.manage`, `prerequisite-catalog.manage` | งาน Staff แต่ละโมดูล | Catalog ต้องมี explicit per-program grant สำหรับ Admin เพิ่ม ไม่สร้าง Staff grant ปลอม |
| `topic-exams.manage` เดิม | เอกสาร/ตารางสอบ CO-09 | คงขอบเขตเดิม; ไม่ครอบคลุมสอบจบหรือคะแนน |
| `final-exams.manage`, `academic-assessments.correct`, `academic-results.publish` | จัดสอบ/แก้ผลตาม policy/ประกาศผล | ชื่อเป็นข้อเสนอ; รูปแบบกรรมการ การรับรองและการแยกผู้กรอก-อนุมัติยังรอตัดสินใจ |

Capability ทุกตัวเริ่มจากไม่ให้สิทธิ์ ต้องมีรายการ scope ที่เป็นข้อมูลเชิงโครงสร้างชัดเจน ถ้าต้องจำกัด Admin ตาม department/academic period ต้องออกแบบ scope association เพิ่มหลังยืนยัน D01 ไม่อนุมานจาก Student.major หรือข้อความ department. Catalog ใช้ grant relation ตาม program ได้โดยตรง

### 4.2 Authorization command flow

1. Route ตรวจ Application JWT เดิม แล้วสร้าง server-owned command context แบบที่ CO-09 ใช้ เก็บ authenticated claims + resolved Admin principal + operation/scope ไม่รับ actor ID/role/grant จาก payload เป็นหลักฐานสิทธิ์
2. ภายใน Transaction ใช้ Common Admin revocation lock ก่อน module locks; resolve Native Admin/Teacher grant ใหม่ ตรวจ account controls, credential binding, session version, active, environment, capability และ scope หลังรอ lock. คง fresh session/Password/Shared Confirmation สำหรับ privileged mutations; ไม่ผ่อน guard เดิม
3. ใช้ลำดับ locks ที่เข้ากับ callers เดิม สำหรับคำร้อง/ที่ปรึกษาเริ่ม Student ก่อน Request; กรณีหลาย Teacher/program ให้เรียง ID/program สม่ำเสมอ CO-09 คง module advisory lock หลัง Admin lock. ทบทวน callers ร่วมก่อนกำหนดลำดับสุดท้าย ไม่เพิ่มเส้นทางที่ lock ย้อนกัน
4. ตรวจ expected version/status/If-Match, current relationships, reason และ policy transition บนข้อมูลที่ lock แล้ว แยก command target Teacher จาก actual actor และไม่เรียก Service เก่าด้วย ID บุคลากรเพื่อผ่าน authorization
5. เขียน Business row, append Business event/revision และ `AdminAuditLog` ใน Transaction เดียวกัน หาก audit เขียนไม่ได้ให้ rollback operation. ผูก operation key/resource revision เพื่อป้องกัน retry ซ้ำ; ใช้ชื่อ action ใหม่ใน audit reader allowlist ด้วย เพราะปัจจุบัน filter ส่วนใหญ่เป็น account/settings actions
6. ตรวจ session expiry อีกครั้งก่อน commit; ไม่ใส่ Password/JWT/Token/credentials/PII ที่ไม่จำเป็นใน audit. Notification ส่งหลัง commit ตาม flow เดิม และแสดง delivery error แยกจาก Business commit; commit uncertainty ให้ reload/idempotent retry ห้ามบอกว่าล้มเหลวแล้วสร้างซ้ำโดยเดา

Audit เก็บ actual principal/grant, authenticated identity, capability ที่ใช้, business stage, target, revision/operation key, reason และการเปลี่ยนที่จำเป็น ค่าก่อน/หลังที่มีข้อมูลส่วนบุคคลต้องใช้ safe projection/retention ที่กำหนดเฉพาะโมดูล ไม่ dump request body ทั้งก้อน

## 5 Advisor Allocation and Evaluation Policies

### 5.1 ที่ปรึกษาสองประเภท

Class Advisor มี Admin operation อยู่แล้วใน `superAdminManagement.service.js`: ต้องใช้ permissions ที่กำหนด, Password/Confirmation/If-Match, lock และ audit; ปฏิเสธเมื่อมีคำร้องที่ไม่ใช่ cancelled/rejected และเพิ่ม Profile Revision. การขยายสิทธิ์กรณีมีคำร้องใช้งานจะกระทบ Head department scope จึงเป็น policy แยก ห้ามใช้เส้นทางนี้แก้ `coop_advisor_teacher_id`

Project Advisor มี Student ownership, active target Teacher, คำขอ pending และ Teacher ที่ถูกร้องขอเป็นผู้ accept/reject ภายใต้ Student/Request locks. การยืนยันเขียน `students.coop_advisor_teacher_id` และทำให้เปลี่ยนไม่ได้ตาม flow ปัจจุบัน โมเดลมี optional academic_period แต่ one-current index และ Student pointer ยังผูกระดับ Student ไม่ใช่หลายรอบพร้อมกัน

แนวทางที่เสนอให้เลือกนโยบายคือ Admin **nominate** อาจารย์โดยบันทึก actual Admin แล้วรอ Teacher acceptance ตามเดิม; หากต้องมี **administrative override** ให้เป็นคำสั่งเฉพาะ มีเหตุผล/หลักฐาน ผู้อนุมัติ และ history ของ assignment ไม่เรียกการกระทำนั้นว่า Teacher accepted. ต้องกำหนด Student consent, Teacher consent, ขอบเขต department, workload, สิทธิ์ในประวัติเดิม และ notification ก่อนเปิดใช้งาน

การเปลี่ยนที่ปรึกษาเมื่อมีนัด/ผลนิเทศ/CO-09 อยู่แล้วต้องคง appointment Teacher, author และ snapshot เดิม ไม่ย้าย FK ย้อนหลังให้ตรงที่ปรึกษาคนใหม่. นัดที่ยังไม่จบ, token เดิมและ draft ต้องมีขั้นตอนปิด/ย้ายงานที่อนุมัติแล้ว เพราะ `supervision.live()` เปรียบเทียบกับ current advisor และ Trigger ไม่ยอมเปลี่ยน Teacher ของนัดเดิมตามใจ

### 5.2 แก้ผลประเมินสามประเภท

| ประเภท | แนวทาง |
| --- | --- |
| ความพึงพอใจต่อบริษัทโดย Student | คง owner Student และคะแนน 5×1–10; Admin correction เป็น operation แยกมี version/reason/revision/actual actor. ต้องกำหนดแก้แทนได้เมื่อใด ต้องแจ้งหรือขอความยินยอมใคร และทำได้แค่ correction หรือเพิ่มแบบประเมินแทนได้ด้วย |
| ผลนิเทศเชิงบรรยาย | Admin draft write/complete ทำได้หลังขยาย Actor และ policy; completed result ให้คง freeze จนมี correction model แบบเพิ่มรายการใหม่ที่อนุมัติแล้ว ไม่เปิด UPDATE เดิมเพียงเพราะเป็น Admin |
| คะแนนวิชาการ/ผลสอบจบ | ต้องมี rubric, คะแนนเต็ม, ผู้ประเมิน, aggregate/rounding, workflow submit/approve/publish และ appeal/correction ใหม่ ห้ามนำผลรวม/เฉลี่ย Student workplace feedback หรือจำนวนครั้งนิเทศมาเป็นคะแนน |

## 6 Final Exam Reuse and New Development

Source ปัจจุบันมี CO-09 ซึ่งจัด **สอบหัวข้อ** และสถานะ completed หมายถึงจบการจัดสอบตามตาราง ไม่ใช่ผ่านสอบจบหรือได้คะแนนครบ 100%. `coopTopicExamIntegrity.js` ไม่มี numeric score checks; Exam Model มี unique Student และ committee/history ของสอบหัวข้อ จึงใช้ row เดิมเก็บ final attempt ไม่ได้โดยไม่ทำให้ความหมายและ constraint เปลี่ยน

| ใช้ซ้ำได้ | ต้องพัฒนาใหม่หรือปรับให้รองรับสองโมดูล |
| --- | --- |
| `coopTopicExam.policy.js`: แนวทาง server-only context/live principal/expiry/transaction revalidation | Capability และ scope สำหรับ Final Exam; typed actor FK ของโมดูลใหม่ ห้ามถือ string actor แบบ CO-09 เป็นมาตรฐาน FK ใหม่ |
| `coopTopicExam.service.js` และ rules: รูปแบบ schedule, reschedule/cancel, room/Teacher overlap, committee validation, If-Match/version/history | ตาราง Final Exam/attempt และ committee เฉพาะ Final; หากแชร์ห้อง/Teacher ต้องตรวจ conflicts ข้าม CO-09 และ Final ภายใต้ lock protocol ร่วม ไม่เพียง clone การค้นในตารางเดิม |
| CO-09 widget, Shared Modal/Toast, Student/Teacher directory, search/pagination, private PDF storage/preview patterns | UI/API ของ rubric/individual assessment/aggregate/approval/publication/retake/corrections; แยก Final file namespace/ownership ไม่ใช้ CO-09 upload แทนโดยปริยาย |
| `supervisionResult` และ internship weekly review เป็นหลักฐานกิจกรรมเดิม; Project Book/Poster links เป็นแหล่ง artifact | Snapshot หลักฐานต่อ assessment attempt, Mentor academic evaluation, individual committee scoring, total/grade contract. ผลนิเทศ/weekly feedback เดิมไม่มี numeric rubric ให้คำนวณทันที |

เอกสาร [Scope Traceability](../audits/FITM_SCOPE_TRACEABILITY_2026-10-10.md) ข้อ 2.3.6.1 บันทึก **50% บริษัท / 50% ภาควิชา** ว่าผู้ใช้เคยให้ไว้; รายละเอียด weekly 20% + Mentor final 30% + Book 10% + Poster 5% + work/content 25% + examination 10% และ chair + สองกรรมการเป็น **README-derived historical context** ยังไม่มีการยืนยันกับ ทก.01 ต้นฉบับ. ห้ามเปลี่ยนข้อความนี้เป็นเกณฑ์ที่ได้รับอนุมัติรอบปัจจุบันหรือกำหนด maxima/การเฉลี่ยกรรมการเอง

ข้อเสนอโมดูลใหม่ควรรองรับ versioned rubric และ assessment cycle/attempt, ผูก Student/Project/academic period อย่างชัดเจน, คะแนนรายข้อ/ผู้ประเมิน, submission snapshot, immutable publication และ correction ที่อ้างผลรุ่นก่อน. น้ำหนักรวม 100, ช่วงคะแนน, uniqueness ของผู้ให้คะแนน และจำนวนกรรมการต้องบังคับตาม policy ที่ตกลง; cross-row totals/committee rules ต้องใช้ Transaction/Trigger หรือ service+DB invariants ที่เหมาะสม ไม่เขียน CHECK ที่อ้างตารางอื่นหรือกำหนดทุกข้อเป็นเต็ม 10 โดยเดา

## 7 Compatibility Impact and Data Integrity Risks

| ความเสี่ยง | Compatibility/Integrity ที่ต้องออกแบบ |
| --- | --- |
| Legacy readers คาดว่า teacher/staff มีค่าทุกครั้ง | ปรับ attributes/includes/DTO/renderers ให้แสดง actual Admin พร้อม stage; อย่าทำ inner join แล้ว Admin rows หาย. API เดิมคง fields เดิมสำหรับ legacy และเพิ่ม descriptor/version แบบ additive; สำหรับ Admin row ให้ nullable field ถูกต้องและ consumer รองรับก่อนเปิด write |
| Snapshot/เอกสารและ checksum ย้อนหลัง | อ่าน snapshot ตามรุ่น ไม่ regenerate/backfill ฉบับเดิม; Admin approval รูปแบบใหม่ต้องผ่าน `snapshot()/missing()` และ template ใหม่ที่ยอมรับจริง ผู้บันทึกกับผู้ลงนามแยกกัน |
| ผลนิเทศทำ null authors ผ่าน Trigger | exactly-one FK และ explicit null-safe branches; Teacher equality เดิมคง; Admin branch ต้องตรวจ confirmed/version/appointment snapshot เท่าเดิม ไม่ลบ entire guard |
| Separation of duties ถูก bypass | หากผู้เดียวมีทั้ง Teacher identity และ Admin grant ต้องตรวจ underlying identity เดียวกันเมื่อนโยบายห้าม approve สอง stage ไม่เทียบ principal UUID ต่างกันแล้วถือว่าเป็นคนละคน |
| หลักฐานประวัติถูกลบหรือ Actor เปลี่ยนเจ้าของ | Admin FK RESTRICT + immutable identity binding + deactivate แทน delete; ปรับ deletion Model references/dependency preflight ให้เห็น FK ใหม่ โดยไม่ขยายสิทธิ์ cascade |
| Maintenance scripts ใช้ Schema contract แบบคงที่ | `deleteTwoStudents.sql` ที่ผู้ใช้แนบมี exact table/FK/guard inventory; หลังเพิ่มตารางหรือ FK ต้องคาดว่าจะปฏิเสธ drift ไม่ใช่เครื่องมือกู้คืนหรือ lifecycle ของ Actor ใหม่ การทบทวน script ดังกล่าวเป็นงานแยก ไม่ปรับหรือรันในรอบนี้ |
| เก็บเฉพาะ Central Audit | Business row/history ต้องอ้าง actor ได้ด้วย FK; write + business event + Central Audit atomic กัน audit ขาด ข้อมูลเก่าที่ไม่มี history ให้ระบุ legacy ไม่สร้าง timeline สมมติ |
| Permissions source/DB ต่างกัน | เพิ่ม key ฝั่ง source อย่างเดียวทำให้ CHECK เดิมปฏิเสธ; ขยาย allowlist แบบทบทวน exact existing definition และไม่แจกสิทธิ์เก่าโดยอัตโนมัติ |
| Initialization บน existing DB | `initialize.inspectColumns()` ปฏิเสธ missing/unmodeled columns/nullability drift; `applyIntegrity()` ปฏิเสธ CHECK ที่นิยามต่างกัน จึงไม่ใช้ `db:init`, force/alter sync หรือ reset เป็น upgrade plan |
| Concurrent assignment/review/correction | Lock order/expected revision/idempotency ครอบคลุมทั้ง Actor เดิมและ Admin ไม่ใช่เฉพาะ route ใหม่; approval ห้ามใช้ stale advisor scope และ assignment ห้ามทำให้ token/นัดเก่าถูกย้ายโดยเงียบ |
| Grant/workspace scopes รั่ว | Staff per-program grants คงเดิม; Admin scope ต้อง explicit ไม่อาศัยการเปิด Workspace หรือบัญชี Teacher ของ Admin เป็นหลักฐานสิทธิ์ทุก department |
| CO-09 audit ถูกเข้าใจเกินจริง | actor string ถูกสร้างฝั่ง server แต่ไม่มี actor FK และ integrity module ไม่มี immutable history trigger; ใช้โมดูลเดิมได้ในขอบเขตเดิม แต่การยกระดับเป็น typed audit ต้องเสนอเป็น phase แยก ไม่อ้างว่ามีแล้ว |
| ไฟล์/Email/คะแนนเผยแพร่แล้ว | DB rollback ไม่ย้อน Email, file writes หรือการเผยแพร่ที่ผู้ใช้เห็น; เก็บรุ่นไฟล์เก่า ส่งหลัง commit ใช้ correction/republication ตาม policy และไม่ล้าง storage โดยอัตโนมัติ |

Scope นี้ไม่ได้ทำ Security Audit ทั้งระบบหรือยืนยันว่าฐานจริงตรง Source. User Acceptance ในอนาคตต้องแยก legacy workflow, Native Admin, Teacher grant, forbidden/revoked/expired contexts และ real DB constraints ออกจากผลอ่าน Source

## 8 Migration and Rollback Plan

ในที่นี้ Migration หมายถึงแผนอัปเกรดโครงสร้างที่มีข้อมูลแบบรักษาประวัติ **ไม่ใช่การนำ Migration ledger/Umzug กลับมาใช้**. โครงการยังใช้ Sequelize Models/associations + `schemaIntegrity.js` + `postgresIntegrity.js` และ integrity modules เป็น Source of Truth. ไม่มี SQL/installer/migration file ถูกสร้างหรือรันในรอบนี้

### 8.1 แผนติดตั้งเมื่อได้รับงานอนุมัติแยก

1. **ตกลง policy และ deployment scope:** ปิด D01–D06 สำหรับโมดูลที่จะเปิดก่อน เลือก actor column contract/legacy handling/permission list และระบุ target Local Development server/database/schema/PostgreSQL 16 ให้แน่นอน ไม่ถือชื่อ database เพียงอย่างเดียวพิสูจน์ server ได้
2. **เตรียม recoverability:** ผู้ดูแลอนุมัติและทำ backup/restore rehearsal บนฐานแยก พร้อม retention/ที่เก็บปลอดภัยก่อน upgrade ที่มีข้อมูลจริง รอบนี้ยังไม่ได้สร้าง backup หรือทดลอง restore
3. **สำรวจ target ที่ได้รับอนุญาต:** อ่าน definitions/validation state/FKs/triggers/legacy nulls/dependencies/จำนวนแถวและขนาดจริง เปรียบเทียบกับรุ่น source ที่ freeze แล้ว โดยไม่พิมพ์บัญชี/ข้อมูลลับ. Unknown drift หรือ unsupported legacy ต้องหยุดเฉพาะโมดูลนั้น ไม่ “แก้ให้ผ่าน” หรือปิด Trigger
4. **พัฒนา compatible release ก่อนเปิดสิทธิ์:** readers/DTO/snapshot/deletion/audit filters รองรับทั้ง legacy และ Admin; schema feature readiness fail closed. เตรียม Models/associations/integrity และ explicit targeted upgrade tool ที่ตรวจ exact before/after definitions ภายใต้ maintenance window ไม่เปลี่ยน startup ให้ sync/alter และไม่เรียก initializer/reset เพื่อ upgrade
5. **ทำ additive schema change ทีละโมดูล:** เพิ่ม nullable Admin FKs/index/history ก่อน แล้วเปลี่ยนข้อกำหนด actual-actor nullability, exactly-one CHECK, stage transition และ Trigger ที่เกี่ยวข้องใน Transaction เดียว. คง FK/guard อื่นและทุก legacy row; ใช้ maintenance lock protocol สอดคล้อง initializer (`624061016`) และเครื่องมือติดตั้งเฉพาะโมดูล เช่น Catalog ที่มี lock ของตน; วาง lock order/timeouts และหยุด concurrent writers ตามแผน
6. **ตรวจ constraints ก่อนเปิด write:** FK/CHECK รุ่นใหม่ต้องครอบคลุม legacy branch และ enforce rows ใหม่; หากเลือก `NOT VALID` เพื่อลดงาน lock/scan ต้องมี validation phase ที่อนุมัติและเกณฑ์เปิดโมดูลชัดเจน ไม่ใช้เป็นทางปล่อย invalid data. ไม่มีการแก้ immutable rows เพื่อ backfill; ประวัติใหม่เริ่ม ณ cutover
7. **ตรวจรับบนฐานแยกโดยผู้ใช้:** user-owned acceptance ครอบคลุม actor types, stage order, old snapshots, corrections, revoke ระหว่างรอ lock, stale writes/retry, rollback และ cross-module schedule conflicts. Automated checks ต้องได้รับอนุญาตเฉพาะรอบนั้นก่อนรัน ไม่ยกผลเก่ามาอนุมัติ release
8. **เปิดเป็นราย capability/grantee:** explicit grants ผ่าน Governance workflow พร้อม audit/revocation; ไม่มี broad auto-grant. เปิด module หลังทั้ง Schema, readers, policy และ acceptance พร้อม พร้อมแผนหยุด writes หากมีปัญหา

ถ้าต้องแยก index creation ที่ไม่อยู่ใน Transaction เดียว ต้องออกแบบขั้นตอนกู้คืน interrupted index และการตรวจ definition แยกก่อนอนุมัติ ไม่กำหนดใช้ concurrent indexes หรือเวลาบำรุงรักษาจากการเดาปริมาณข้อมูล

### 8.2 Rollback ตามจุดที่เกิดปัญหา

| จุดที่พบปัญหา | แผนรักษาข้อมูล |
| --- | --- |
| ก่อน commit schema upgrade | Rollback Transaction ทั้งชุด คง schema/data รุ่นเดิม; ปิด module writes และทบทวน error โดยไม่ reset/sync หรือแก้ unknown constraint |
| Schema commit แล้ว แต่ยังไม่มี Admin Business rows/grants ใหม่ | ปิดช่องเขียนก่อน ตรวจว่าไม่มี FK/event/snapshot/permission key ใหม่ที่ rollback จะทำหาย แล้วจึงใช้ reverse change ที่ review/อนุมัติแล้ว คืน exact constraint/function/nullability เดิมได้เฉพาะเมื่อทุก row ยังเข้า contract เดิม |
| มี Admin Business rows หรือ history ใหม่แล้ว | ใช้ compatible release ที่อ่าน typed actors ได้และปิดการเขียนใหม่ เก็บ columns/FKs/history/allowlist ที่จำเป็นทั้งหมด ไม่ downgrade schema เป็น Staff-only, ไม่เปลี่ยน Admin เป็น Teacher/Staff, ไม่ลบ rows/grants/audit เพื่อให้โปรแกรมเก่าเริ่มได้ |
| ใหม่เฉพาะ permission keys | ห้ามคืน CHECK เก่าเมื่อ persisted permissions ยังมี keys ใหม่; ใช้ compatibility policy ที่ปฏิเสธการใช้ operation แต่ยังอ่าน/รักษาหลักฐานเดิม การถอน grant ใดต้องผ่าน authorized governance operation และ audit ไม่ backfill permissions เงียบ ๆ |
| งานที่ commit/ส่ง Email/ประกาศผลไปแล้ว | แก้แบบ forward correction/compensating action ตาม policy และรักษาหลักฐานเดิม DB restore ทั้งฐานต้องเป็น Disaster Recovery ที่อนุมัติแยก เพราะทำให้ธุรกรรมอื่นหลัง backup หายได้และไม่ย้อนผลภายนอก |

หลัง cutover ไม่ถือ application binary เก่าที่อ่านเฉพาะ Teacher/Staff ว่าเป็น rollback ที่ปลอดภัย ต้องเตรียม compatibility release ก่อนเปิด Admin write. ไม่รับรอง zero-data-loss restore จนมี recovery objective และ rehearsal ที่ผู้ดูแลยืนยัน

## 9 Implementation Order and Schema Boundary

| ลำดับ | งาน | Schema / Approval boundary |
| --- | --- | --- |
| 0 รอบนี้ | Actor/schema analysis, permission/policy/compatibility/deployment proposal และ Handoff | เอกสารเท่านั้น เสร็จในรอบนี้ ไม่มี Source implementation |
| 1 | ใช้ CO-09 Admin review/schedule และ Account/Role/Class Advisor operations ที่มีอยู่ภายใต้สิทธิ์เดิม; ปรับ reader/DTO/Shared UI สำหรับอนาคตหากได้รับมอบหมาย | ไม่จำเป็นต้องขยาย Schema สำหรับ operation เดิม แต่ไม่รับรอง runtime ที่ยังไม่ทดสอบ; permission grant จริงยังต้องมีคำสั่งเฉพาะ |
| 2 | พัฒนา server-owned Business context, command validation, safe audit projections และ compatible readers โดยคง write endpoints ใหม่ปิด | ทำ code preparation ได้โดยไม่ apply Schema; ไม่ใช่การเปิด Full Business Write และรอบนี้ยังไม่ได้แก้โค้ด |
| 3 | อนุมัติและติดตั้ง typed actor + explicit capability infrastructure ทีละโมดูล เริ่ม recruitment/activities/Catalog ตาม dependency | ต้องอนุมัติ Models/constraints/FKs/history/grants และ targeted upgrade แยก; ห้ามใช้ `accounts.write` แทน |
| 4 | คำร้อง advisor/head/cancel และ snapshot/document/response ทั้งเส้นทาง | ต้องตกลง stage/scope/signatory policy และทำ reader → approval → document compatibility ร่วมกันก่อนเปิด |
| 5 | นัดนิเทศ/ผล draft/complete และ actual revision/event actor | คง Teacher assignment/mentor confirmation/completed freeze; correction completed แยกจากสิทธิ์ปกติ |
| 6 | Project Advisor nomination/reassignment และ Student company evaluation correction | รอ consent/override/retention policy; ต้องมี history/version และแผนรับมือ dependent workflow |
| 7 | Final Exam/academic assessment | พัฒนาเป็นโมดูลใหม่หลัง D06 ใช้ CO-09/Shared infrastructure เท่าที่ความหมายตรงกัน และจัด conflict checks ข้ามโมดูล |

ส่วนที่ไม่ต้องเปลี่ยน Schema ไม่ได้หมายความว่าได้รับอนุญาตให้พัฒนา/เปิดเพิ่มในรอบนี้ ไม่มี Business write ใหม่ที่ติด Actor model แล้วแก้ได้ด้วยการเพิ่มปุ่มหรือ middleware allowlist เพียงอย่างเดียว

## 10 Pending User Decisions

| ID | สิ่งที่ต้องกำหนด | ข้อเสนอที่รักษาความปลอดภัยระหว่างรอ |
| --- | --- | --- |
| D01 | **APPROVED:** 5Operations/explicitgrants/department-only scopeตามระบบรับผิดชอบ ไม่globalbypass/ไม่impersonate | Sourceauthorizationพร้อมแต่trustedmanaged-department registry/Adminscopestoreยังไม่มีจึงfailclosed;activegrants/activationยังไม่อนุญาต. ไม่อนุมานStudent.major/Teacher membershipเป็นscope |
| D02 | **APPROVED ต่อเนื่อง:** Admin คนเดียวทำขั้น 1 และขั้น 2 ได้ตามลำดับ แยก Command/Request/Transaction/Audit; ไม่บังคับ reason เพราะเป็นคนเดียวกัน | D01policyอนุมัติแล้ว;signatoryต้องofficialdelegationตามนโยบายใหม่ แต่store/verification/Document-v2integrationยังไม่พร้อมและwriterยังDISABLED |
| D03 | Nominate ต้องมี Student/Teacher consent อย่างไร; override/reassignment ได้เมื่อใด ใครอนุมัติ; workload/cross-department/หลายรอบและผลต่อนัด/ประวัติเดิม | คง Student request + requested Teacher acceptance และปฏิเสธ direct assignment ตามเดิม |
| D04 | Admin แก้ Company satisfaction ได้เฉพาะ correction หรือกรอกแทนได้ด้วย; ต้องมี consent/notification/deadline/ผู้อนุมัติหรือไม่ | คง Student ownership; เตรียม revision/reason/actual actor โดยไม่เปิด mutation |
| D05 | ผลนิเทศ completed/คะแนนหรือผลสอบที่ประกาศแล้วแก้ได้อย่างไร; ผู้กรอก-อนุมัติต้องแยกคนหรือไม่; retention/reopen/appeal เป็นอย่างไร | คง freeze ใช้ข้อเสนอ append-only correction แทนแก้ประวัติเดิม |
| D06 | “สอบจบ 100%” หมายถึง Final Defense, total academic assessment หรือทั้งสอง; rubric/maxima/weights/rounding/pass/retake, กรรมการและ Mentor scoring/ผู้ประกาศผล | ไม่ใช้ CO-09 completed หรือ workplace feedback เป็นผลวิชาการ; สัดส่วนในเอกสารเก่าคงเป็นบริบทจนยืนยันใหม่ |
| D07 | ยอมรับ typed Admin FK แบบเพิ่มคอลัมน์รายโมดูลหรือ actor registry กลาง; ขอบเขต CO-09 typed audit hardening; legacy editor/history ที่ไม่มีข้อมูล | แนะนำ additive typed FKs, preserve legacy, แยก CO-09 hardening และไม่สร้าง actor/history ย้อนหลัง |
| D08 | **APPROVED PLANNING:** 6Stages Backup/Preflight/Migration/Verification/Activation/Recovery;ยังไม่อนุญาตExecution | RunbookมีEntry/Exit/StopConditions;target/window/RPO-RTO/retention/restoreevidenceและสิทธิ์Execute/Tests/Activateต้องอนุมัติแยก ไม่รันinstaller/แก้ข้อมูลหรือgrantsจริง |

**Remaining Issues:** Full Business Write ยังไม่เสร็จ; Actor FK/permission/scope และนโยบายข้างต้นยังไม่ถูก implement. Runtime Schema/legacy data/lock cost/Native Admin และ Teacher membership write E2E/rollback rehearsal ยังไม่ได้ตรวจในรอบนี้

**NEXT TASK:** รับข้อกำหนด D01–D08 สำหรับชุดโมดูลที่จะทำก่อน แล้วจัดขอบเขต Implementation/Schema deployment ที่ได้รับอนุมัติเป็นงานแยก ไม่เริ่มพัฒนา ติดตั้ง หรือทดสอบต่อจากรายงานนี้เอง

## Source References

หลักฐานอ้างอิงเป็น Source ณ Working Tree วันที่รายงาน ส่วน Audit/README เป็นบริบทและไม่ใช่ผลทดสอบรอบใหม่

| ประเด็น | Source |
| --- | --- |
| Identity/permissions/audit | [auth middleware](../../backend/src/middlewares/auth.middleware.js), [Teacher Admin grant](../../backend/src/services/teacherAdminGrant.service.js), [Admin policy](../../backend/src/services/superAdmin.policy.js), [Admin service](../../backend/src/services/superAdmin.service.js), [Admin integrity](../../backend/src/db/superAdminIntegrity.js), [AdminAuditLog](../../backend/src/models/adminAuditLog.model.js), [SuperAdmin](../../backend/src/models/superAdmin.model.js) |
| Workspace/Account/Class Advisor | [Workspace access](../../backend/src/services/superAdminWorkspaceAccess.js), [Workspaces](../../backend/src/services/superAdminWorkspaces.service.js), [Management](../../backend/src/services/superAdminManagement.service.js), [Deletion](../../backend/src/services/superAdminDeletion.service.js), [Admin routes](../../backend/src/routes/superAdmin.routes.js) |
| Approval/recruitment | [Role Workflow service](../../backend/src/services/roleWorkflow.service.js), [Routes](../../backend/src/routes/roleWorkflow.routes.js), [Request review Model](../../backend/src/models/coopRequestReview.model.js), [Job review Model](../../backend/src/models/jobPostingReview.model.js) |
| Documents/responses | [Staff Documents](../../backend/src/services/staffDocuments.service.js), [Document](../../backend/src/models/coopDocument.model.js), [Revision](../../backend/src/models/coopDocumentRevision.model.js), [Response](../../backend/src/models/companyResponse.model.js), [Response history](../../backend/src/models/companyResponseHistory.model.js) |
| Project Advisor | [Service](../../backend/src/services/coopProjectAdvisor.service.js), [Request Model](../../backend/src/models/coopProjectAdvisorRequest.model.js), [Class Advisor](../../backend/src/services/coopClassAdvisor.service.js) |
| Supervision | [Scheduling](../../backend/src/services/supervision.service.js), [Results](../../backend/src/services/supervisionResult.service.js), [Routes](../../backend/src/routes/supervision.routes.js), [Result Model](../../backend/src/models/supervisionResult.model.js), [Revision](../../backend/src/models/supervisionResultRevision.model.js), [Event](../../backend/src/models/supervisionEvent.model.js), [Image](../../backend/src/models/supervisionImage.model.js) |
| Activities/Catalog | [Activity service](../../backend/src/services/coopActivity.service.js), [Activity Model](../../backend/src/models/coopActivity.model.js), [Activity history](../../backend/src/models/coopActivityHistory.model.js), [Catalog service](../../backend/src/services/coopPrerequisiteCatalog.service.js), [Course](../../backend/src/models/coopPrerequisiteCatalogCourse.model.js), [Grant](../../backend/src/models/coopPrerequisiteCatalogGrant.model.js) |
| Evaluation/weekly evidence | [Company Evaluation service](../../backend/src/services/companyEvaluation.service.js), [Evaluation Model](../../backend/src/models/companyEvaluation.model.js), [Weekly logs](../../backend/src/services/internshipLog.service.js) |
| CO-09 reuse | [Policy](../../backend/src/services/coopTopicExam.policy.js), [Service](../../backend/src/services/coopTopicExam.service.js), [Routes](../../backend/src/routes/coopTopicExams.routes.js), [Exam Model](../../backend/src/models/coopTopicExam.model.js), [History Model](../../backend/src/models/coopTopicExamHistory.model.js), [Integrity](../../backend/src/db/coopTopicExamIntegrity.js), [Shared widget](../../frontend/src/pages/coopTopicExams.js) |
| Schema upgrade boundary | [Initializer](../../backend/src/db/initialize.js), [Schema relationships/indexes](../../backend/src/models/schemaIntegrity.js), [Postgres integrity](../../backend/src/db/postgresIntegrity.js), [Academic integrity](../../backend/src/db/coopAcademicIntegrity.js), [Catalog integrity/installer](../../backend/src/db/coopPrerequisiteCatalog.js) |
| Historical requirement limits | [Scope Traceability 10 October](../audits/FITM_SCOPE_TRACEABILITY_2026-10-10.md), [Feature Matrix 10 October](../audits/FITM_FEATURE_STATUS_MATRIX_2026-10-10.md), [README](../../README.md), [Handoff](../../HANDOFF_fitm-intern.md) |
