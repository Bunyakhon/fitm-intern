\set ON_ERROR_STOP on
-- Read-only changed-contract inspection; original postflight describes the previous guard.
BEGIN READ ONLY;
DO $postflight$
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::integer NOT BETWEEN 160000 AND 169999 OR pg_is_in_recovery() THEN
    RAISE EXCEPTION 'Expected writable PostgreSQL 16 intern_system';
  END IF;
  IF (SELECT count(*) FROM pg_attribute WHERE attrelid IN ('public.companies'::regclass,'public.job_postings'::regclass)
    AND attname='archived_at' AND NOT attisdropped AND NOT attnotnull AND format_type(atttypid,atttypmod)='timestamp with time zone')<>2 THEN
    RAISE EXCEPTION 'Missing/different lifecycle columns';
  END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace JOIN pg_language l ON l.oid=p.prolang
    WHERE n.nspname='public' AND p.proname='f05_resource_delete_guard' AND p.pronargs=0 AND p.prorettype='trigger'::regtype
      AND NOT p.prosecdef AND l.lanname='plpgsql' AND btrim(p.prosrc)=btrim($body$DECLARE ref record; found_ref boolean; target uuid := OLD.id;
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
END;$body$)
      AND EXISTS(SELECT 1 FROM unnest(p.proconfig) v WHERE replace(v,' ','')='search_path=pg_catalog,public')) THEN
    RAISE EXCEPTION 'Missing/different lifecycle guard';
  END IF;
  IF (SELECT count(*) FROM pg_trigger WHERE (tgrelid='public.companies'::regclass AND tgname='f05_company_delete_guard'
    OR tgrelid='public.job_postings'::regclass AND tgname='f05_job_delete_guard') AND NOT tgisinternal AND tgtype=11
    AND tgfoid='public.f05_resource_delete_guard()'::regprocedure AND tgenabled IN ('O','A'))<>2 THEN
    RAISE EXCEPTION 'Missing/disabled resource guards';
  END IF;
  IF (SELECT count(*) FROM pg_trigger WHERE tgrelid='public.f05_mutation_audits'::regclass
    AND ((tgname='f05_audit_immutable_rows' AND tgtype=27) OR (tgname='f05_audit_immutable_truncate' AND tgtype=34))
    AND tgfoid='public.f05_audit_immutable()'::regprocedure AND NOT tgisinternal AND tgenabled IN ('O','A'))<>2 THEN
    RAISE EXCEPTION 'Missing/disabled audit immutability';
  END IF;
END;
$postflight$;
SELECT 'F05 lifecycle contract inspected; runtime acceptance remains user-owned' status;
COMMIT;
