-- PREPARED TEMPLATE ONLY: NOT APPROVED/APPLIED. This INSERT is NOT read-only.
-- A separate authorized DB operator may use it only AFTER approval of schema,
-- NO_RETAINED_DEPENDENCIES_V1 and this specific target's retention classification.
-- Review real FKs, app snapshots (including name-only/encrypted history), Google
-- identities, private/old/staged files and legal holds. Never bulk approve.
-- Replace ONLY reviewed UUIDs, exact department, observed control version/cutoff
-- and exact PostgreSQL updated_at (microseconds retained). Never put secrets here.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '15s';
SELECT pg_advisory_xact_lock(63828018);
DO $$
DECLARE inserted integer; r record; reviewed_revision text := 'REPLACE_WITH_REVIEWED_REVISION';
BEGIN
  IF current_database()<>'intern_system' OR current_schema()<>'public'
    OR current_setting('server_version_num')::integer / 10000 <> 16 THEN
    RAISE EXCEPTION 'Wrong database/schema/version';
  END IF;
  -- Serialize every table covered by the revision before checking reviewed state.
  FOR r IN SELECT n.nspname,c.relname FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE c.relkind IN ('r','p') AND (n.nspname='public' OR c.oid IN
      (SELECT conrelid FROM pg_constraint WHERE contype='f' AND confrelid=to_regclass('public.teachers')))
    ORDER BY n.nspname,c.relname
  LOOP EXECUTE format('LOCK TABLE %I.%I IN SHARE ROW EXCLUSIVE MODE',r.nspname,r.relname); END LOOP;
  IF reviewed_revision !~ '^[0-9a-f]{64}$' OR reviewed_revision<>public.staff_teacher_dependency_revision() THEN
    RAISE EXCEPTION 'Dependency state changed since retention review';
  END IF;
  INSERT INTO public.staff_teacher_retention_clearances
    (id,target_id,department,teacher_updated_at,control_version,control_revoked_before,policy_code,dependency_revision,approved_by)
  SELECT gen_random_uuid(),t.id,t.department,t.updated_at,c.version,c.revoked_before,'NO_RETAINED_DEPENDENCIES_V1',reviewed_revision,a.id
  FROM public.teachers t JOIN public.admin_account_controls c ON c.actor_type='teacher' AND c.actor_id=t.id
  CROSS JOIN public.super_admins a
  WHERE t.id='00000000-0000-0000-0000-000000000000'::uuid
    AND a.id='00000000-0000-0000-0000-000000000000'::uuid
    AND t.department='REPLACE_WITH_REVIEWED_DEPARTMENT'
    AND t.updated_at='1970-01-01T00:00:00Z'::timestamptz AND c.version=-1 AND c.revoked_before=-1
    AND t.status='inactive' AND NOT t.is_department_head AND c.enabled AND a.is_active
    AND a.permissions @> '["accounts.write","accounts.status"]'::jsonb
    AND NOT EXISTS (SELECT 1 FROM public.super_admins x WHERE to_jsonb(x)->>'teacher_id'=t.id::text)
    AND NOT EXISTS (SELECT 1 FROM public.admin_account_controls ac WHERE ac.actor_type='super_admin' AND ac.actor_id=a.id AND NOT ac.enabled)
  FOR UPDATE OF t,c,a;
  GET DIAGNOSTICS inserted=ROW_COUNT;
  IF inserted<>1 THEN RAISE EXCEPTION 'Target/approval state changed or placeholders unresolved'; END IF;
END $$;
COMMIT;
-- Does not delete or change Teacher/control/Google/files, nor grant Staff rights.
-- DELETE endpoint STILL repeats all dependency checks under locks.
