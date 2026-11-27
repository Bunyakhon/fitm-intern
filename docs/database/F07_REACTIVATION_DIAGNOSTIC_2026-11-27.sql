-- READ ONLY / pgAdmin fallback for previously denied Docker exec.
-- Run only against the intended local PostgreSQL 16 intern_system database.
-- Replace zero UUIDs locally. Do not paste account IDs/results into public reports.
-- No names, emails, password/hash, JWT/token, storage paths, or raw snapshots.
BEGIN READ ONLY;
SET LOCAL statement_timeout = '15s';
SELECT current_database() AS database_name,current_schema() AS schema_name,
  current_setting('server_version_num') AS server_version_num,
  to_regclass('public.admin_account_controls') AS control_table,
  to_regclass('public.admin_audit_logs') AS central_audit_table,
  to_regclass('public.staff_account_audit_logs') AS staff_audit_table;
-- Continue with the account queries only if controls and central audit exist.
WITH input AS (SELECT '00000000-0000-0000-0000-000000000000'::uuid AS teacher_id,
  '00000000-0000-0000-0000-000000000000'::uuid AS staff_id)
SELECT t.id AS teacher_id,t.department,t.status AS teacher_native_status,t.is_department_head,
  s.is_active AS staff_is_active,s.department AS staff_department,
  t.department=s.department AS same_department,c.enabled AS control_enabled,
  c.version AS control_version,c.revoked_before,
  EXISTS(SELECT 1 FROM public.super_admins a WHERE to_jsonb(a)->>'teacher_id'=t.id::text) AS has_any_admin_membership,
  receipt.active_after AS latest_central_status_after,
  receipt.created_at AS latest_central_status_at,
  CASE WHEN c.actor_id IS NULL THEN 'MISSING_CONTROL'
    WHEN c.enabled THEN 'CENTRAL_CONTROL_ENABLED'
    WHEN receipt.active_after='false' THEN 'CENTRAL_DISABLE_RECEIPT_FOUND'
    ELSE 'DISABLED_ORIGIN_UNKNOWN_REQUIRES_ADMIN_REVIEW' END AS control_evidence
FROM input i JOIN public.teachers t ON t.id=i.teacher_id
LEFT JOIN public.department_staffs s ON s.id=i.staff_id
LEFT JOIN public.admin_account_controls c ON c.actor_type='teacher' AND c.actor_id=t.id
LEFT JOIN LATERAL (SELECT changes->'active'->>'after' AS active_after,created_at
  FROM public.admin_audit_logs WHERE target_type='teacher' AND target_id=t.id::text AND action='account.status'
  ORDER BY created_at DESC,id DESC LIMIT 1) receipt ON true;
-- Schema evidence: real inbound FKs including composite/CASCADE/SET NULL.
SELECT n.nspname AS child_schema,c.relname AS child_table,con.conname,
  con.convalidated,pg_get_constraintdef(con.oid) AS definition
FROM pg_constraint con JOIN pg_class c ON c.oid=con.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE con.contype='f' AND con.confrelid=to_regclass('public.teachers') ORDER BY 1,2,3;
SELECT table_name,column_name,data_type FROM information_schema.columns
WHERE table_schema='public' AND (data_type IN ('uuid','json','jsonb','ARRAY') OR column_name ~ '(_id|_by)$')
ORDER BY table_name,ordinal_position;
SELECT tgname,tgenabled,pg_get_triggerdef(oid) AS definition FROM pg_trigger
WHERE tgrelid=to_regclass('public.teachers') AND NOT tgisinternal;
ROLLBACK;
-- Optional separate read, only AFTER Staff Audit schema exists:
-- BEGIN READ ONLY;
-- SELECT public.staff_teacher_dependency_revision() AS dependency_revision_for_retention_review;
-- SELECT action,result,reason,request_id,created_at FROM public.staff_account_audit_logs
-- WHERE target_id='00000000-0000-0000-0000-000000000000'::uuid ORDER BY created_at DESC,id DESC;
-- ROLLBACK;
-- Absence of a central receipt DOES NOT prove a Staff-origin disable.
-- Admin remedy after evidence review: use existing authorized Super Admin status
-- workflow (version-checked account.status); preserve revocation/forced change.
-- Never UPDATE teachers/status or admin_account_controls manually to bypass it.
