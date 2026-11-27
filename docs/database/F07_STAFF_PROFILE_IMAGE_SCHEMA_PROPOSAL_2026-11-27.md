# F07-B05 — Department Staff Profile Image Implementation & Deployment

วันที่ 27 พฤศจิกายน 2026 (Asia/Bangkok). **Round 3: USER APPROVED SCHEMA PRINCIPLE / SOURCE IMPLEMENTED / DDL PENDING USER APPLICATION / PENDING USER ACCEPTANCE. Tests: NOT RUN — USER-OWNED TESTING.** ข้ออนุมัติรอบ3แทนสถานะPending ApprovalของProposalรอบ2เฉพาะการเพิ่มStaff photo. เพิ่มModel/Service/Router/UIแล้ว แต่ยังไม่ได้แก้Physical DBหรือสร้างไฟล์รูปจริง; Docker desktop-linuxยังPermission Denied. ไม่เปลี่ยนEnvironmentหรือTeacher/Student schema.

## Source ปัจจุบันและแบบที่เสนอ

Teacher ใช้ `teachers.profile_image VARCHAR(255) NULL` ใน `backend/src/models/teacher.model.js`, Private bytes/Owner root/UUID filename, MIME+Extension+Signature guardsใน `teacherProfileImage.service.js`, multipart router และ Blob lifecycleใน `teacherProfileImage.js`. ใช้เป็นReferenceโดยไม่แก้Teacher/Head implementation. StaffมีModel `profile_image` และStaff-only `staffProfileImage.service.js` / `staffProfileImage.routes.js` / `staffProfileImage.js` แล้ว. Model defaultScopeไม่อ่านPrivate referenceในAccount queriesทั่วไป และtoJSONไม่Serializeฟิลด์นี้; Image serviceอ่านเฉพาะฟิลด์จำเป็นแบบOpt-inหลังตรวจColumn readiness เพื่อให้Login/Profile/Passwordเดิมไม่SelectColumnที่ยังPending. Physical DBยังไม่ตรวจหรือApplyโดยCodex.

DDLเพิ่มเพียง `department_staffs.profile_image VARCHAR(255) NULL` และModelเป็น `DataTypes.STRING(255), allowNull:true` ตามแบบอนุมัติ. เก็บStorage-relative referenceเท่านั้น ไม่เก็บPublic URL/Blob URL/Base64/bytesในDB. บัญชีเดิมเริ่มNULL/Default Avatar ไม่BackfillหรือยืมTeacher identity. ไม่มีFK/Index/Unique/Role/Department/Password/Account control changes.

## การนำไปใช้ — DDL PENDING USER APPLICATION

โครงการใช้Model-driven initialization ไม่ใช้Migration runner/ledger. ไม่เพิ่มUmzugหรือสั่งsync/alterจากStartup. สำหรับDBใหม่ Modelที่อนุมัติจะเป็นSource of truthผ่านกระบวนการinitializeเดิม; สำหรับDBที่มีอยู่ ใช้Additive deployment DDLที่ผู้ดูแลตรวจTargetและอนุมัติแยกชัดเจน ตามแนวทางTeacherเดิม. **ไม่รันdb:init/reset/verify-emptyเพื่อทดลองงานนี้.**

1. ผู้ดูแลยืนยันDeployment/Database/Schema/สิทธิ์/ช่วงMaintenance และสำรองDBกับPrivate Storage. ตรวจColumnจริงก่อน: หากมีอยู่แล้วต้องเทียบชนิด/ความยาว/nullabilityกับแบบ ไม่ใช้IF NOT EXISTSกลบความต่าง.
2. Source Model/Staff-only Service/Router/UIจัดทำในWorking treeแล้วและรักษางานเดิม. Staff profile GET/DTOไม่SerializeStorage path; อ่านReferenceเฉพาะImage service. ติดตั้งDDLก่อนใช้Image CRUD; Default account queries excludeคอลัมน์ใหม่นี้ระหว่างPending.
3. ในpgAdminเลือกฐานข้อมูลLocal `intern_system` ที่ได้รับอนุมัติ เปิดและReview [staffProfileImage.sql](../../backend/src/db/staffProfileImage.sql) ก่อนExecuteเอง. ไฟล์ตรวจชื่อDB/ตาราง/คอลัมน์เดิม หากมีแล้วต้องตรงvarchar255/nullable/no-defaultจึงNo-op; ถ้าไม่มีจึงเพิ่มColumnและCommit. ไม่มีBackfill/Data rewrite/Role assignment. ยังต้องใช้Table lockช่วงสั้นและอาจTimeoutเมื่อมีTransactionค้าง; หากผิดพลาดให้ROLLBACK ไม่Force/Reset. ไม่มีการรันDDLโดยCodexและไม่ถือReadiness APIเป็นการApplyDDL.

4. DeployBackend/Frontendพร้อมกันเมื่อColumn/Private Storageพร้อม. API readinessต้องFail closed503เมื่อColumn/Storageไม่พร้อม ไม่เขียนPathไปฟิลด์อื่น. ต้องไม่ทำให้Staff login/เมนูเดิมล้มจากการSelectColumnที่ยังไม่พร้อม; การติดตั้งDDLและDeployต้องอยู่ในMaintenanceแผนเดียวกัน.
5. UIมีPhoto controlsแบบTeacherแล้ว; ข้อความ “รูปโปรไฟล์สำหรับบัญชีเจ้าหน้าที่ยังไม่พร้อมใช้งาน ขณะนี้ใช้รูปเริ่มต้น” ซ่อนเฉพาะเมื่อGETรูปของStaffยืนยันBackendพร้อม (200รูป/404ไม่มีรูป). เมื่อ503Schemaไม่พร้อมยังคงข้อความและRetry โดยไม่เปิดUploadหลอก. ผู้ใช้ตรวจรับทุกข้อด้านล่างหลังApplyDDL; ไม่อ้างRuntime readinessจากSourceเพียงอย่างเดียว.

## API / Ownership / Private Storage

| API ที่ Implement | Contract |
| --- | --- |
| `GET /api/staff/me/profile-image` | Staff ownerอ่านbytesของตน; ไม่มีรูป404; ไม่คืนInternal path. |
| `POST /api/staff/me/profile-image` | multipart field `profile_image` ไฟล์เดียว; JPG/PNG/WEBP≤5MB; สำเร็จsafe acknowledgement ไม่มีReference/Password/Token. |
| `DELETE /api/staff/me/profile-image` | Empty body; ล้างเฉพาะReferenceของAuthenticated Staff แล้วคืนDefault Avatar; ไม่รับActor IDจากClient. |

ทุกRouteต้องผ่านsigned JWT + Live Staff + Central account controls + expiry และตรวจActorอีกครั้งในService. OwnerIDมาจากclaimsที่ตรวจแล้วเท่านั้น ไม่อนุมานจากEmail/Frontend flags/Teacher Actor. รูปของStaffเองไม่ควรถูกผูกDepartment scope: บัญชีStaff activeที่ยังไม่มีDepartmentยังจัดการSelf-profileได้ตามเดิม แต่Directory Teacherยังต้องมีScope.

Private owner root `department-staff/<staff UUID>/profile/<random UUID>.<jpg|png|webp>` ภายใต้Storage rootเดิม. ตรวจCanonical path/Owner root/realpath/Regular file/Allowed extension; ห้ามClientส่งPath/URL/Target owner. ตรวจMultipart count/5MB/MIME/Extension/File signatureสอดคล้องกันโดยReuse signature guardเดิม ไม่เชื่อContent-Typeหรือชื่อไฟล์อย่างเดียว; ไม่รับSVG/HTML/Executable. ส่ง `Cache-Control: private, no-store`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer` และSafe errors. ไม่สร้างPublic static route/Bucket permissionใหม่.

SaveทำUnique staged bytesก่อน จากนั้นล็อกLive Staff/ตรวจCentral controlและสลับReferenceในTransaction. เมื่อผลCommitไม่แน่นอนไม่ลบไฟล์ที่อาจถูกReference; ไม่ลบรูปเดิมทันทีตามแนวRetentionของTeacher. Deleteล้างReference ไม่ทำลายPrivate bytesโดยไม่มีRetention policyที่อนุมัติ. Rate limitและSafe application eventต้องไม่มีชื่อ/Email/Path/Password/Hash/Token.

## Frontend และ Session

Upload/Change/Delete/Default Avatarใช้Shared modal/confirmationแบบTeacher. หลังAcknowledged mutationโหลดรูปใหม่ทั้งProfileและNavbarทันที; อ่านจากStaff APIอีกครั้งหลังRefresh/Loginไม่พึ่งBrowser storageเก็บรูป. จำกัดไฟล์ในUIแต่Backendต้องตรวจซ้ำ. ทุกResponseผูกToken+Request generation/Actor; Abort pending fetchและRevoke Blob URLsเมื่อแทนรูป/ลบ/Pagehide/Logout/เปลี่ยนSession รวมURLsที่กำลังDecode. Preview URLล้างเมื่อปิดModal/ออกหน้า; Current URLที่Navbarยังใช้คงอยู่ตลอดWorkspaceและล้างตอนเลิกใช้ ไม่RevokeขณะNavbarยังแสดงรูป. รูป404ใช้Default, Decode errorมีRetry/เลือกใหม่. ฟอร์มชื่อ/Google/PasswordและรูปคุมBusy/Dirtyร่วมกัน; Mutationที่ผลไม่แน่นอนต้องReadปัจจุบันก่อนส่งซ้ำ.

## ผลกระทบและ Rollback

- Scopeเพิ่มเฉพาะStaff self-image; Teacher/Head/Student photoและDirectory photo readsเดิมต้องคงContract. ไม่เพิ่มสิทธิ์อ่านรูปStaffคนอื่น ไม่เพิ่มWorkspace/Domain/Identity policy. ไม่ปรับชื่อ/Position/Departmentของบัญชีจริง.
- **Rollbackก่อนCommit:** Transaction ROLLBACK, Sourceที่ยังไม่Deployคงไว้สำหรับReview; ไม่มีReset/Truncate/Volume removal.
- **RollbackหลังDeploy:** ปิด/ถอนเฉพาะStaff photo UI/routesด้วยReleaseที่ตรวจแล้ว คืนDefault Avatar. เก็บNullable column/References/Private bytesไว้เพื่อรักษาข้อมูล ไม่Drop columnหรือลบไฟล์. StaffAccountModelรุ่นเดิมต้องใช้งานกับColumnส่วนเกินนี้ได้โดยไม่ต้องResetDB.
- **Destructive downแยกต่างหาก:** ถ้าจะลบColumnจริง ต้องอนุมัติใหม่และสำรอง/exportเฉพาะUUID→ReferenceกับPrivate bytesอย่างปลอดภัย ตรวจว่าไม่มีApp versionใช้Columnและไม่มีMutationค้าง แล้วค่อยReviewDDL `DROP COLUMN profile_image` สำหรับTargetนั้น. ไม่รวมการอนุมัติDrop/ลบStorageไว้ในแผนAdd columnนี้.
- ไม่ทำCleanup staged/orphan/previous bytesเอง; RetentionและงานCleanupถ้ายังไม่มีข้อตกลงให้คงPending Decision. การRollbackAppไม่ควรทำให้Referenceหรือรูปที่บันทึกแล้วหายถาวร.

## Manual Acceptance หลังอนุมัติและ Implement

ทุกข้อ **PENDING USER RESULTS**: Upload JPG/PNG/WEBP≤5MB; เปลี่ยนรูป/ยกเลิก; ลบ/Default; Navbarทันที; Refresh/Login persistence; invalid MIME/Signature/Extension/SVG/หลายไฟล์/เกิน5MBถูกปฏิเสธ; Other actor/Target ID/Path traversal/Revoked sessionถูกปฏิเสธ; Responseไม่รั่วPath; Network/Commit ambiguityไม่ลบรูปเดิม; Switchบัญชี/Tab/Logout/Searchไม่เหลือBlobหรือLate image; Keyboard/Focus/320/390/1280; Staff Profile/Password/Google/Teacher photos/Directory scopeเดิมไม่เสีย. ไม่มีผลทดสอบRuntimeหรือSchema verificationจากCodexในรอบนี้.
