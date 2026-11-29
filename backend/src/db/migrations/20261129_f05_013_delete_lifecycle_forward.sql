\set ON_ERROR_STOP on
-- Additive successor to APPLIED 20261129_f05_013. User-run only; no grants or data cleanup.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
SELECT pg_advisory_xact_lock(20261129,5013);
DO $preflight$
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::integer NOT BETWEEN 160000 AND 169999 OR pg_is_in_recovery() THEN
    RAISE EXCEPTION 'Expected writable PostgreSQL 16 intern_system';
  END IF;
  PERFORM 'public.f05_mutation_audits'::regclass,'public.f05_staff_permissions'::regclass;
  IF EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid IN ('public.companies'::regclass,'public.job_postings'::regclass) AND attname='archived_at' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'Lifecycle columns already/partially exist; inspect new postflight, do not replay';
  END IF;
  IF to_regprocedure('public.f05_resource_delete_guard()') IS NULL THEN RAISE EXCEPTION 'Apply original F05 schema first'; END IF;
END;
$preflight$;
LOCK TABLE public.companies,public.job_postings IN SHARE ROW EXCLUSIVE MODE;
ALTER TABLE public.companies ADD COLUMN archived_at timestamptz;
ALTER TABLE public.job_postings ADD COLUMN archived_at timestamptz;
CREATE OR REPLACE FUNCTION public.f05_resource_delete_guard() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,public AS $f05$ DECLARE ref record; found_ref boolean; target uuid := OLD.id;
BEGIN
  -- The service removes operational children first. Preserve every remaining FK reference.
  -- Audit targets have no resource FK and remain after hard delete.
  FOR ref IN
    SELECT n.nspname,c.relname,c.relrowsecurity,k.convalidated,k.confdeltype,k.conkey,k.confkey,a.attname,b.attname target_column
    FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace
    LEFT JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=k.conkey[1]
    LEFT JOIN pg_attribute b ON b.attrelid=k.confrelid AND b.attnum=k.confkey[1]
    WHERE k.contype='f' AND k.confrelid=TG_RELID
  LOOP
    IF NOT ref.convalidated OR ref.relrowsecurity OR cardinality(ref.conkey)<>1 OR cardinality(ref.confkey)<>1 OR ref.target_column<>'id' THEN
      RAISE EXCEPTION 'Reference schema requires archive' USING ERRCODE='23503';
    END IF;
    IF TG_TABLE_NAME='job_postings' AND ref.nspname='public' AND ref.relname='job_posting_work_modes' AND ref.attname='job_posting_id' AND ref.confdeltype='c' THEN CONTINUE; END IF;
    EXECUTE format('SELECT EXISTS(SELECT 1 FROM %I.%I WHERE %I=$1)',ref.nspname,ref.relname,ref.attname) INTO found_ref USING target;
    IF found_ref THEN RAISE EXCEPTION 'Resource has retained references; archive instead' USING ERRCODE='23503'; END IF;
  END LOOP;
  RETURN OLD;
END; $f05$;
COMMIT;
