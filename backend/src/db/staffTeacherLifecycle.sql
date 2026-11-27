-- F07 Round 7 / PostgreSQL 16 / intern_system.public
-- PREPARED ONLY. Requires explicit schema/retention approval before manual apply.
-- No account data changes, backfill, startup sync, or migration runner.
-- Review target and application DB role grants with the deployment owner first.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';
SET LOCAL search_path = public;
SELECT pg_advisory_xact_lock(63828018);
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_schema()<>'public'
    OR current_setting('server_version_num')::integer / 10000 <> 16 THEN
    RAISE EXCEPTION 'Expected intern_system.public on PostgreSQL 16';
  END IF;
  IF to_regclass('public.department_staffs') IS NULL OR to_regclass('public.super_admins') IS NULL
    OR to_regclass('public.teachers') IS NULL OR to_regclass('public.admin_account_controls') IS NULL THEN
    RAISE EXCEPTION 'Required existing actor/control schema is missing';
  END IF;
  IF to_regclass('public.staff_account_audit_logs') IS NOT NULL
    OR to_regclass('public.staff_teacher_retention_clearances') IS NOT NULL
    OR to_regprocedure('public.staff_account_history_guard()') IS NOT NULL
    OR to_regprocedure('public.staff_teacher_dependency_revision()') IS NOT NULL THEN
    RAISE EXCEPTION 'Staff lifecycle schema already exists; review instead of reapplying';
  END IF;
END $$;
CREATE TABLE public.staff_account_audit_logs (
  id uuid PRIMARY KEY,
  actor_id uuid NOT NULL REFERENCES public.department_staffs(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  actor_type varchar(32) NOT NULL,
  target_id uuid NOT NULL,
  department varchar(255) NOT NULL,
  action varchar(80) NOT NULL,
  request_id uuid NOT NULL,
  result varchar(16) NOT NULL,
  reason varchar(80) NOT NULL,
  changes jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT staff_account_audit_values CHECK (actor_type='department_staff'
    AND action IN ('CREATE_TEACHER','UPDATE_TEACHER','RESET_PASSWORD','DEACTIVATE_TEACHER','REACTIVATE_TEACHER','DELETE_TEACHER')
    AND result='SUCCESS' AND reason IN ('STAFF_REQUEST','RETENTION_CLEARED')
    AND length(btrim(department))>0 AND jsonb_typeof(changes)='object')
);
CREATE INDEX staff_audit_target_created ON public.staff_account_audit_logs(target_id,created_at,id);
CREATE UNIQUE INDEX staff_audit_request ON public.staff_account_audit_logs(request_id);
CREATE TABLE public.staff_teacher_retention_clearances (
  id uuid PRIMARY KEY,
  target_id uuid NOT NULL,
  department varchar(255) NOT NULL,
  teacher_updated_at timestamptz NOT NULL,
  control_version integer NOT NULL,
  control_revoked_before bigint NOT NULL,
  policy_code varchar(80) NOT NULL,
  dependency_revision varchar(64) NOT NULL,
  approved_by uuid NOT NULL REFERENCES public.super_admins(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT staff_teacher_retention_values CHECK (policy_code='NO_RETAINED_DEPENDENCIES_V1'
    AND control_version>=0 AND control_revoked_before>=0 AND length(btrim(department))>0
    AND dependency_revision ~ '^[0-9a-f]{64}$')
);
CREATE INDEX staff_retention_target ON public.staff_teacher_retention_clearances(target_id,created_at);
CREATE FUNCTION public.staff_teacher_dependency_revision() RETURNS text LANGUAGE plpgsql STABLE AS $$ DECLARE r record; row_revision text; structure text; parts text := '';
BEGIN
  FOR r IN SELECT c.oid,n.nspname,c.relname,c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE c.relkind IN ('r','p') AND (n.nspname='public' OR c.oid IN
      (SELECT conrelid FROM pg_constraint WHERE contype='f' AND confrelid=to_regclass('public.teachers')))
      AND NOT (n.nspname='public' AND c.relname IN
        ('admin_account_controls','admin_audit_logs','staff_account_audit_logs','staff_teacher_retention_clearances'))
    ORDER BY n.nspname,c.relname
  LOOP
    IF r.relrowsecurity THEN RAISE EXCEPTION 'Retention visibility is restricted'; END IF;
    EXECUTE format('SELECT encode(sha256(convert_to(coalesce(string_agg(tableoid::text || '':'' || ctid::text || '':'' || xmin::text, '','' ORDER BY tableoid,ctid),''''),''UTF8'')),''hex'') FROM %I.%I',r.nspname,r.relname) INTO row_revision;
    SELECT coalesce(string_agg(a.attname || ':' || format_type(a.atttypid,a.atttypmod) || ':' || a.attnotnull::text,',' ORDER BY a.attnum),'')
      INTO structure FROM pg_attribute a WHERE a.attrelid=r.oid AND a.attnum>0 AND NOT a.attisdropped;
    parts := parts || r.oid::text || ':' || r.nspname || '.' || r.relname || ':' || structure || ':' || row_revision || ';';
  END LOOP;
  RETURN encode(sha256(convert_to(parts,'UTF8')),'hex');
END; $$;
CREATE FUNCTION public.staff_account_history_guard() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'Staff account history is append-only'; END; $$;
CREATE TRIGGER staff_account_audit_logs_immutable BEFORE DELETE OR UPDATE ON public.staff_account_audit_logs
  FOR EACH ROW EXECUTE FUNCTION public.staff_account_history_guard();
CREATE TRIGGER staff_account_audit_logs_no_truncate BEFORE TRUNCATE ON public.staff_account_audit_logs
  FOR EACH STATEMENT EXECUTE FUNCTION public.staff_account_history_guard();
CREATE TRIGGER staff_teacher_retention_clearances_immutable BEFORE DELETE OR UPDATE ON public.staff_teacher_retention_clearances
  FOR EACH ROW EXECUTE FUNCTION public.staff_account_history_guard();
CREATE TRIGGER staff_teacher_retention_clearances_no_truncate BEFORE TRUNCATE ON public.staff_teacher_retention_clearances
  FOR EACH STATEMENT EXECUTE FUNCTION public.staff_account_history_guard();
REVOKE UPDATE, DELETE, TRUNCATE ON public.staff_account_audit_logs FROM PUBLIC;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.staff_teacher_retention_clearances FROM PUBLIC;
-- Deployment owner: grant SELECT/INSERT on audit, SELECT ONLY on clearances to
-- the reviewed application role; approval INSERT belongs to a separate DB operator.
-- No target FK on either evidence table: target deletion must preserve both rows.
COMMIT;
-- Rollback plan is in F07_ACCOUNT_LIFECYCLE_AUDIT_PROPOSAL_2026-11-27.md.
-- Application rollback retains both tables/guards/data. Never DROP/TRUNCATE history.
