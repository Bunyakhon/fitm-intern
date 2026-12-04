-- PROPOSAL ONLY. Target: local PostgreSQL 16 / intern_system. Read-only; no personal/account values.
BEGIN READ ONLY;
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  PERFORM 'public.coop_prerequisite_catalog_programs'::regclass, 'public.coop_prerequisite_catalog_courses'::regclass,
    'public.coop_prerequisite_catalog_grants'::regclass, 'public.coop_academic_periods'::regclass,
    'public.coop_request_prerequisite_courses'::regclass, 'public.staff_account_audit_logs'::regclass, 'public.admin_audit_logs'::regclass;
  IF to_regclass('public.coop_eligibility_criteria_sets') IS NOT NULL THEN RAISE EXCEPTION 'C04 already exists; do not reapply'; END IF;
END $$;
SELECT table_name,column_name,data_type,is_nullable FROM information_schema.columns
WHERE table_schema='public' AND table_name IN ('coop_prerequisite_catalog_programs','coop_prerequisite_catalog_courses','coop_prerequisite_catalog_grants','coop_academic_periods','staff_account_audit_logs') ORDER BY table_name,ordinal_position;
SELECT conrelid::regclass AS relation,conname,contype,convalidated,pg_get_constraintdef(oid) AS definition FROM pg_constraint
WHERE conrelid IN ('public.coop_prerequisite_catalog_courses'::regclass,'public.staff_account_audit_logs'::regclass,'public.super_admins'::regclass) ORDER BY conrelid,conname;
-- Read-only verification of the same fixed expected literals used by the Forward guard.
WITH expected(relation,name,expected_expression) AS (VALUES
  ('public.staff_account_audit_logs','staff_account_audit_values',$c04_staff_expected$(((actor_type)::text = 'department_staff'::text) AND ((action)::text = ANY ((ARRAY['CREATE_TEACHER'::character varying, 'UPDATE_TEACHER'::character varying, 'RESET_PASSWORD'::character varying, 'DEACTIVATE_TEACHER'::character varying, 'REACTIVATE_TEACHER'::character varying, 'DELETE_TEACHER'::character varying])::text[])) AND ((result)::text = 'SUCCESS'::text) AND ((reason)::text = ANY ((ARRAY['STAFF_REQUEST'::character varying, 'RETENTION_CLEARED'::character varying])::text[])) AND (length(btrim((department)::text)) > 0) AND (jsonb_typeof(changes) = 'object'::text))$c04_staff_expected$),
  ('public.super_admins','super_admin_permissions_check',$c04_admin_expected$((jsonb_typeof(permissions) = 'array'::text) AND (permissions <@ '["companies.read", "companies.manage", "job-postings.review", "companies.delete", "job-postings.delete", "job-postings.withdraw", "coop-search.read", "topic-exams.manage", "overview.read", "accounts.read", "accounts.write", "accounts.status", "permissions.write", "settings.write", "audit.read"]'::jsonb) AND (session_version >= 0) AND ((email)::text = lower(btrim((email)::text))))$c04_admin_expected$)
)
SELECT e.relation,e.name,coalesce(c.convalidated,false) AS validated_check_found,
  pg_get_expr(c.conbin,c.conrelid) IS NOT DISTINCT FROM e.expected_expression AS exact_match,
  e.expected_expression,pg_get_expr(c.conbin,c.conrelid) AS actual_expression
FROM expected e LEFT JOIN pg_constraint c ON c.conrelid=to_regclass(e.relation)
  AND c.conname=e.name AND c.contype='c' AND c.convalidated=true ORDER BY e.relation,e.name;
-- All three must be true after the failed transaction/connection rollback. Never clean up automatically.
SELECT to_regclass('public.coop_eligibility_criteria_sets') IS NULL AS no_c04_table,
  NOT EXISTS(SELECT 1 FROM pg_constraint WHERE connamespace='public'::regnamespace
    AND conname IN ('c04_staff_probe','c04_admin_probe')) AS no_probe_constraints,
  NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public'
    AND table_name='coop_prerequisite_catalog_courses' AND column_name IN ('criteria_set_id','minimum_grade','archived_at')) AS no_c04_course_columns;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='coop_prerequisite_catalog_courses';
SELECT tgrelid::regclass AS relation,tgname,tgenabled FROM pg_trigger
WHERE tgrelid IN ('public.staff_account_audit_logs'::regclass,'public.admin_audit_logs'::regclass) AND NOT tgisinternal;
SELECT program,count(*) AS existing_courses FROM public.coop_prerequisite_catalog_courses GROUP BY program;
SELECT count(*) AS prerequisite_snapshots FROM public.coop_request_prerequisite_courses;
SELECT count(*) AS academic_periods FROM public.coop_academic_periods;
-- Review unexpected dependencies before apply. No year/grade/grant is assigned by this proposal.
SELECT conrelid::regclass AS dependent_table,conname,pg_get_constraintdef(oid) AS definition FROM pg_constraint
WHERE contype='f' AND confrelid='public.coop_prerequisite_catalog_courses'::regclass;
COMMIT;
