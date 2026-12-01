
---
name: fitm-intern-workflow
description: Implement FITM-INTERN requirements using existing architecture, shared services, consistent UX/UI, and token-efficient autonomous development.
---

# FITM-INTERN Workflow

Effective: 30 November 2026 (Asia/Bangkok)

Simple, Consistent, Functional, Maintainable.

ใช้ร่วมกับ AGENTS.md และ
docs/architecture/PROJECT_DEVELOPMENT_STANDARD.md

คำสั่งงานปัจจุบันของผู้ใช้มาก่อนกฎทั่วไป
ภายในขอบเขตสิทธิ์และเครื่องมือที่ได้รับอนุญาต

## 1. Execution Mode

AUTONOMOUS EXECUTION
NO QUESTIONS
IMPLEMENTATION FIRST

- ดำเนินงานที่ได้รับมอบหมายให้ครบภายในรอบเดียว
- ไม่ถามคำถามหรือขอ Confirmation ซ้ำสำหรับงานที่อนุญาตแล้ว
- ไม่ถามการตัดสินใจทางเทคนิคทั่วไป
- ตรวจ Source และเลือกแนวทางที่เรียบง่ายที่สุด
- ไม่หยุดหลังเสนอแผน ต้อง Implement จริง
- ไม่ขยาย Scope หรือสร้าง Feature ที่ไม่ได้สั่ง
- เมื่อพบ Blocker ให้แก้ต้นเหตุในขอบเขตงาน
- หากติดข้อจำกัดสิทธิ์เครื่องมือ ให้บันทึกข้อจำกัด
  และทำส่วนอื่นที่ดำเนินการได้ต่อ
- ไม่ข้าม Sandbox หรือระบบอนุญาตของเครื่องมือ

## 2. Project Context

Project: FITM-INTERN
Brand: CWIE-IT CoopConnect
Description: ระบบจัดการสหกิจศึกษา

Environment:

- Windows / VS Code / Docker Compose
- Frontend: Vite / HTML / CSS / JavaScript / Axios
- Backend: Node.js / Express / Sequelize
- Database: PostgreSQL 16 / intern_system
- PostgreSQL Container: intern_postgres
- Frontend: localhost:5173
- Backend: localhost:5000
- pgAdmin: localhost:5050
- NLP Service: localhost:8000

## 3. Before Implementation

- อ่าน AGENTS.md และ Project Skill
- อ่าน Current Handoff และ README เฉพาะส่วนที่เกี่ยวข้อง
- อ่าน Project Development Standard ตามขอบเขตงาน
- ตรวจ Git HEAD, Status และ Relevant Diff
- รักษา Uncommitted Changes
- ใช้ Source Code ปัจจุบันเป็นหลักฐานพฤติกรรมจริง
- ใช้ Audit และรายงานเดิม ไม่ Full Audit ซ้ำ
- อ่านเฉพาะไฟล์และ Dependencies ที่จำเป็น

## 4. Development Workflow

Requirement
→ Design
→ Implementation
→ Activation
→ Manual Acceptance
→ Final Fix

พัฒนา Source Code และ Integration ให้ครบ
ก่อนส่งงานให้ผู้ใช้ตรวจรับ

อนุญาตให้แก้ Model, Schema, API, Service,
Permission Policy และ Frontend ที่จำเป็นต่อ Requirement

ไม่หยุด Implementation เพียงเพราะ
Database Schema เดิมยังไม่รองรับ

หากต้องรอ SQL Activation ให้พัฒนา Source ส่วนที่เหลือต่อ
และระบุ Pending Activation ให้ชัดเจน

## 5. Database and Migration

- ตรวจ Database Schema จริงแบบ Read-only ก่อนออกแบบ
- ใช้ Schema Export, Models, Associations และ SQL เดิม
- ไม่ Hardcode จำนวนตารางเป็นเงื่อนไข Runtime
- ไม่สร้างตารางใหม่โดยไม่มีเหตุผลทางธุรกิจ
- ไม่สร้าง Permission/Audit Table แยกทุก Requirement
- ใช้ Foreign Key และ Constraints อย่างเหมาะสม
- ลด Runtime Schema Checks ที่ซ้ำซ้อน
- ใช้ PostgreSQL Catalog Fields สำหรับตรวจ PK/FK
- ไม่ใช้ Exact String Comparison ที่เปราะบางโดยไม่จำเป็น
- รักษา a.attname::text และ CRLF normalization ของ F05
- ไม่ Cache Permission, Account Status หรือ Session
- Mutation ต้องตรวจ Authorization จริงจาก Backend

เมื่อจำเป็นต้องแก้ Schema:

- จัดทำ Forward Migration ใหม่
- ระบุ Target Database และ Preflight
- ใช้ Transaction และ Lock ตามความจำเป็น
- รักษาข้อมูลเดิม
- จัดทำ Apply Command และ Postflight
- ห้ามแก้ Migration ที่ Apply สำเร็จแล้ว
- ผู้ใช้ Apply SQL บนฐานข้อมูลจริงเอง

ห้าม Reset Database, Drop Table, Truncate,
ลบ Docker Volume หรือ Startup Sync/Alter/Force
โดยพลการ

## 6. CRUD Standard

ใช้ CRUD ตาม Requirement และ Architecture เดิม

Create / Read / Update / Delete

Archive หรือ Restore เมื่อมีเหตุผลทางธุรกิจ

การลบข้อมูล:

- ตรวจ Live Actor, Role, Scope และ Permission
- ตรวจ Dependencies เท่าที่จำเป็น
- แสดง Confirmation และผลกระทบก่อนลบ
- ไม่มีประวัติสำคัญ: Hard Delete ได้
- มีประวัติสำคัญ: Archive ตาม Business Rules
- ใช้ Transaction เมื่อเกี่ยวข้องหลายตาราง
- รักษา Audit และ Historical Data
- Refresh Data Table, Summary และ Pagination

Expired Token, Audit Snapshot และ Operational Metadata
ไม่ใช่เหตุห้ามลบโดยอัตโนมัติ

ไม่ปลด Foreign Key หรือ Authorization
เพียงเพื่อให้ CRUD ทำงานได้

ไม่บังคับ Rewrite CRUD ที่ใช้งานได้อยู่แล้ว

## 7. RBAC and Permission

ใช้ Role-based Access Control ร่วมกับ
Resource Scope และ Explicit Permissions ที่จำเป็น

รักษาบทบาทเดิม:

- Student
- Teacher
- Department Staff
- Department Head
- Super Admin
- External Company
- Mentor

ใช้ Shared permissionPolicy และ Authorization Helpers
ที่มีอยู่แล้วก่อนสร้างระบบใหม่

รักษา Live Principal, Account Status,
Membership, Resource Ownership และ Permission Assignments

ไม่ Auto Grant
ไม่ Impersonate Actor
ไม่ Bypass Backend Authorization

ไม่ลด Program-specific หรือ Resource-specific
Permissions ให้เหลือ Role-only โดยพลการ

## 8. Shared Audit

ใช้ Shared Audit Service ที่มีอยู่

createAuditService(models).write(
  storage,
  event,
  transaction
)

ใช้ Adapter ตาม Storage Contract เดิม:

- admin
- staff_account
- f05

รักษา Genuine Actor, Action, Resource,
Timestamp, Reason และ Snapshot ตามความจำเป็น

ไม่สร้าง Audit Table ใหม่ทุก Requirement

ไม่รวม Business History, Review History
และ Revision History เป็น Audit Log โดยอัตโนมัติ

ไม่แก้ไขหรือลบ Historical Audit Records

## 9. Global Theme and UX/UI

ใช้ Theme และ Branding เดิมทั้งโครงการ

- Primary: Navy Blue
- Surface: White
- Background: Light Gray
- Approve / Success: Green
- Delete / Reject: Red
- Withdraw / Warning: Orange
- Disabled: Gray

ใช้ Design Tokens และ CSS Variables จาก main.css

รักษา Typography, Spacing, Radius,
Shadow, Hover, Focus และ Responsive Design

ใช้ Shared Components เดิม:

- coopWorkspaceUi
- organizationUi
- companyDirectoryUi
- teacherListView
- ui/feedback.js

นำ Buttons, Tables, Cards, Modal,
Pagination, Filters, Toast และ Confirmation
กลับมาใช้ร่วมกัน

ไม่สร้าง Component Framework ใหม่
ไม่เพิ่ม Library โดยไม่มีเหตุผล
ไม่เขียน CSS ซ้ำโดยไม่จำเป็น

แสดงฟอร์มและ Action ตาม Requirement
ไม่ซ่อนทั้งฟอร์มเพียงเพราะยังไม่ Eligible

หากยังบันทึกไม่ได้ ให้ Disable Action
และแสดงคำอธิบายสั้นตามความเหมาะสม

Backend ยังต้องตรวจ Eligibility จริง

## 10. Role Templates

ใช้ Theme เดียวกัน แต่รักษา Template แยกตาม Role

รักษา Header, Sidebar, Navigation, Menu,
Dashboard Routes และ Branding เดิม

ไม่รวมทุก Role เป็น Template เดียว

ไม่ย้ายเมนูหรือเปลี่ยน Business Workflow
นอกขอบเขตที่ผู้ใช้สั่ง

## 11. Existing Contracts

รักษา Authentication และ Unified Login/OAuth
เว้นแต่ Requirement ระบุให้แก้โดยตรง

รักษา JWT, Remember Me, Session Revocation,
Cross-tab Protection และ Draft Preservation

รักษา Workflow:

Student
→ advisor_review
→ department_head_review
→ approved

รักษา students.advisor_teacher_id,
Catalog IT/INE, Academic Eligibility,
Original Snapshot, Latest State,
Append-only History และ Revision Control

Approval ไม่ใช่ Academic Certification

ไม่เดานโยบายมหาวิทยาลัย

รักษา F05, S12/S19 และ S11/S20
ที่พัฒนาแล้วเมื่ออยู่นอก Scope

ไม่เปลี่ยน Matching/NLP โดยไม่ได้รับมอบหมาย

## 12. Testing Policy

อนุญาตโดยไม่ต้องขอซ้ำ:

- Source Inspection
- Static Check เฉพาะไฟล์ที่แก้
- JavaScript Syntax Check
- CSS Parse Check
- Git Diff Check
- UTF-8 Validation

ไม่รัน Unit/Integration/E2E/API Tests,
Browser Automation, Build, Whole-project Lint,
Typecheck หรือ Health Checks
เว้นแต่ผู้ใช้อนุญาตในงานนั้น

ไม่รัน Database Mutation Tests บนข้อมูลจริง

Manual Acceptance เป็นหน้าที่ผู้ใช้

ไม่บังคับตรวจรับระหว่าง Implementation ยังไม่ครบ

ไม่สร้างผล PASS/FAIL ขึ้นเอง

หากไม่ได้รันทดสอบ ให้ระบุ:

Tests: NOT RUN — USER-OWNED TESTING

แยก Static/Syntax Results ออกจาก Runtime Results

## 13. Token Efficiency

- อ่านเฉพาะไฟล์ที่เกี่ยวข้อง
- ไม่ Audit ทั้ง Repository ทุกครั้ง
- ไม่อ่านประวัติ README/Handoff ซ้ำทั้งหมด
- ไม่ Refactor นอก Requirement
- ไม่สร้าง Architecture เกินความจำเป็น
- ไม่สร้างรายงานแยกสำหรับงานเล็กน้อย
- ไม่สร้าง Test Cases เกินขอบเขต
- ไม่แสดง Source Code ทั้งไฟล์ใน Final Response
  เว้นแต่ผู้ใช้ร้องขอ
- ไม่เสนอหลายทางเลือกเพื่อถามผู้ใช้โดยไม่จำเป็น
- ใช้ Existing Components และ Services ก่อน
- ทำงานต่อจน Source Integration ครบ

## 14. Git and Data Protection

ห้ามดำเนินการโดยพลการ:

- Git Reset
- Git Restore
- Git Stash
- Git Clean
- Commit / Push
- Database Reset / Drop / Truncate
- ลบข้อมูลจริง
- แก้ Secrets หรือ .env
- สร้าง Fake Actor / Data / Permission Grants
- Bypass Authorization

รักษางานที่ผู้ใช้และ Codex ทำไว้ทั้งหมด

## 15. Handoff and Documentation

ใช้ HANDOFF_fitm-intern.md เป็นสถานะงานปัจจุบัน

อัปเดต README เมื่อ Usage หรือ Architecture เปลี่ยน
อัปเดต Skill เมื่อ Working Agreement เปลี่ยน
รักษาประวัติเดิมและ UTF-8

ไม่สร้างรายงานซ้ำซ้อน

แยกสถานะ:

- Implemented
- Reviewed
- Planned
- Pending Activation
- Pending Manual Acceptance

ไม่อ้างว่างานเสร็จหากมีเพียงข้อเสนอ

## 16. Final Response

ตอบภาษาไทย กระชับ ตรงประเด็น

ระบุ:

- IMPLEMENTED
- UPDATED FILES
- RULES APPLIED
- NOT MODIFIED
- STATIC / SYNTAX RESULTS
- TESTS
- REMAINING ISSUES
- NEXT TASK
- GIT STATUS BEFORE / AFTER

รายงานเฉพาะสิ่งที่ดำเนินการจริง

ไม่ถามคำถามปิดท้าย
ไม่เริ่ม Requirement หรือ Week ถัดไปเอง
