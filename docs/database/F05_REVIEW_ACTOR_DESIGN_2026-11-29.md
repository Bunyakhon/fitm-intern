# F05 Review Actor — Design Proposal — 29 November 2026

Asia/Bangkok. **NOT APPROVED / NOT APPLIED. Tests: NOT RUN — USER-OWNED TESTING.**

Source evidence: `JobPostingReview.department_staff_id` is a required UUID with a restrictive FK to `department_staffs`. `reviewJob()` updates the job and appends that Staff review in one locked transaction. `AdminAuditLog.actor_id` references `super_admins`, but current review consumers in Staff/O02 read `JobPostingReview`. Replacing the required review with an AdminAuditLog would change the audit contract and leave incomplete unified history. This task does not do that.

The proposed additive design makes the Staff actor nullable, adds nullable `super_admin_id` referencing the genuine principal's `super_admins.id` (including membership grants), and enforces exactly one actor. It retains existing Staff FK/transition/reason constraints and history. The new Admin FK uses RESTRICT on delete / CASCADE on update, with a partial actor index. No job, actor, review row, or document is deleted, merged, or reassigned. Existing Staff rows retain the same Staff ID; their new Admin column is NULL.

Actual PostgreSQL definitions have **not** been queried. The four scripts are review deliverables, not permission to execute them:

1. [Read-only preflight](F05_REVIEW_ACTOR_PREFLIGHT_2026-11-29.sql): open Query Tool on `intern_system` in pgAdmin, inspect PostgreSQL 16/public, columns, nullability, existing FK/CHECK/index definitions and aggregate row/orphan counts. Share only non-sensitive definitions/counts. Stop if they differ from the proposal's assumptions.
2. [Forward proposal](F05_REVIEW_ACTOR_FORWARD_PROPOSAL_2026-11-29.sql): only after schema/audit design approval and coordinated source changes. It checks target, required Staff FK/CHECKs and column absence, uses a 5-second lock timeout / 60-second statement timeout and ACCESS EXCLUSIVE on reviews. It preserves Staff data and compares row counts plus an aggregate fingerprint of existing columns. It is intentionally not rerunnable. The fingerprint supplements the DDL-only preservation; it is not proof of arbitrary data equivalence.
3. [Read-only postflight](F05_REVIEW_ACTOR_POSTFLIGHT_2026-11-29.sql): inspect nullable UUID actor columns, validated XOR/FKs, preserved transition/reason constraints, index, retained Staff count and zero invalid/orphan rows. The user verifies these results; no result is supplied by Codex.
4. [Rollback proposal](F05_REVIEW_ACTOR_ROLLBACK_PROPOSAL_2026-11-29.sql): refuses rollback when any Admin review exists or any Staff actor is missing. It never removes reviews to force compatibility. With Admin reviews present, retain the expanded schema/history and plan a forward fix. It has no CASCADE and will stop on unexpected dependencies. Any SQL error requires `ROLLBACK;` before the next operation.

ACCESS EXCLUSIVE temporarily blocks access to reviews; choose a suitable window. No backup/reset/init/force-sync/category migration step is part of this design. Do not run these mutation scripts now. The current application intentionally keeps Admin Review disabled with HTTP 503 `ADMIN_REVIEW_ACTOR_PENDING` after permission checks; applying SQL alone does not enable it.

## Coordinated source changes required after approval

- `jobPostingReview.model.js`: Staff actor `allowNull:true`, Admin UUID `allowNull:true`, `belongsTo(SuperAdmin, {as:'superAdmin', foreignKey:'super_admin_id', onDelete:'RESTRICT', onUpdate:'CASCADE'})`; model validation for exactly one actor. Retain Staff association/IDs.
- `models/schemaIntegrity.js` and `db/postgresIntegrity.js`: add the new FK, partial index and XOR CHECK to model-driven definitions. Update initialization expectations together; current definitions remain Staff-only in this task.
- Extract the existing review transition transaction into shared actor-aware logic. Resolve/lock active Staff or Admin permission before the job row, repeat eligibility/email/expiry checks, write exactly one genuine actor in `JobPostingReview`, and append the Admin audit decision/reason in the same transaction when appropriate. Never write a Teacher identity ID into either actor FK for an Admin membership.
- Update Staff/F05/O02/Admin history readers with explicit actor projections, preserving Staff responses and chronological history. Check all callers before enabling the route/UI. No compatibility claim for this future source is made here.
- Enable Admin review only after source/schema compatibility and user acceptance. Keep development-only availability and explicit permissions; grant nothing automatically.

Pending decisions: approval of schema/audit design; actual database definition evidence; coordinated deployment and history-consumer compatibility; Production Admin availability/MFA remains the existing unresolved policy. **Super Admin integration is partial until genuine-actor review can be enabled.**
