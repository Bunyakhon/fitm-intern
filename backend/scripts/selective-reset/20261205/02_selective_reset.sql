-- DESTRUCTIVE PROPOSAL: user executes only after reviewing preflight AND storage manifest.
-- Development reset exception only. No persistent schema change; no blanket bypass.
\set ON_ERROR_STOP on
-- The wrapper sets this only after the maintenance container verifies the REAL manifest
-- and durably proves access to the host receipt directory. Never invoke this file directly.
\if :reset_manifest_verified
\else
 \echo 'ACTUAL MANIFEST AND RECEIPT READINESS VERIFICATION REQUIRED'
 \quit 3
\endif
\if :reset_preflight_complete
\else
 \echo 'PRECHECK REQUIRED IN THE SAME PSQL SESSION'
 \quit 3
\endif
BEGIN;
\echo FITM_RESET_TX_STARTED
SET LOCAL search_path=pg_catalog,public;
SET LOCAL TIME ZONE 'UTC';
SET LOCAL datestyle='ISO,YMD';
SET LOCAL bytea_output='hex';
SET LOCAL extra_float_digits=3;
SET LOCAL lock_timeout='10s';
SET LOCAL statement_timeout='120s';
SELECT pg_advisory_xact_lock(63828020);
-- One deterministic lock statement blocks all writers, including protected data changes.
SELECT format('LOCK TABLE %s IN ACCESS EXCLUSIVE MODE',string_agg(format('public.%I',relname),',' ORDER BY relname))
 FROM pg_class WHERE relnamespace='public'::regnamespace AND relkind='r'
\gexec
\ir 00_snapshot.sql
SELECT :'reset_catalog'::jsonb=:'reset_before_catalog'::jsonb
 AND :'reset_data'::jsonb=:'reset_before_data'::jsonb
 AND md5(:'reset_catalog'::jsonb::text)=:'reviewed_catalog_md5'
 AND md5(:'reset_data'::jsonb::text)=:'manifest_baseline_md5'
 AND :'reviewed_manifest_sha256' ~ '^[0-9a-f]{64}$' AS reset_inputs_ok
\gset
\if :reset_inputs_ok
\else
 \echo 'CATALOG / DATA / REVIEWED MANIFEST DRIFT: ROLLBACK BY CONNECTION CLOSE'
 \quit 3
\endif
CREATE TEMP TABLE reset_temporarily_disabled(table_name text,trigger_name text,original_state char) ON COMMIT DROP;
DO $reset$
DECLARE p jsonb:=current_setting('fitm.reset_policy')::jsonb; a jsonb; pending text[]; selected text; n bigint; remaining bigint; has_rows boolean; r record;
BEGIN
 FOR a IN SELECT value FROM jsonb_array_elements(p->'temporaryDeleteTriggers') LOOP
  EXECUTE format('SELECT EXISTS(SELECT 1 FROM public.%I)',a->>0) INTO has_rows;
  IF has_rows THEN
   INSERT INTO reset_temporarily_disabled SELECT a->>0,t.tgname,t.tgenabled FROM pg_trigger t JOIN pg_proc f ON f.oid=t.tgfoid
    WHERE t.tgrelid=to_regclass('public.'||(a->>0)) AND t.tgname=a->>1 AND f.proname=a->>2 AND t.tgenabled='O';
   IF NOT FOUND THEN RAISE EXCEPTION 'NAMED_TRIGGER_NOT_READY'; END IF;
   EXECUTE format('ALTER TABLE public.%I DISABLE TRIGGER %I',a->>0,a->>1);
  END IF;
 END LOOP;
 DELETE FROM public.google_identities WHERE actor_type='student';
 DELETE FROM public.google_auth_requests WHERE role='student';
 DELETE FROM public.admin_account_controls WHERE actor_type='student';
 SELECT array_agg(value ORDER BY value) INTO pending FROM jsonb_array_elements_text(p->'deleteAll');
 WHILE cardinality(pending)>0 LOOP
  selected:=NULL;
  SELECT name INTO selected FROM unnest(pending) name WHERE NOT EXISTS(
   SELECT 1 FROM pg_constraint k JOIN pg_class child ON child.oid=k.conrelid JOIN pg_class parent ON parent.oid=k.confrelid
   WHERE k.contype='f' AND parent.relnamespace='public'::regnamespace AND parent.relname=name
     AND child.relname=ANY(pending) AND child.oid<>parent.oid) ORDER BY name LIMIT 1;
  IF selected IS NULL THEN RAISE EXCEPTION 'FK_CYCLE_REQUIRES_REVIEW'; END IF;
  IF EXISTS(SELECT 1 FROM pg_constraint WHERE contype='f' AND conrelid=to_regclass('public.'||selected) AND confrelid=conrelid)
    AND selected NOT IN('student_consent_documents','student_files') THEN RAISE EXCEPTION 'UNREVIEWED_SELF_FK'; END IF;
  IF selected IN('student_consent_documents','student_files') THEN
   LOOP
    IF selected='student_consent_documents' THEN
     DELETE FROM public.student_consent_documents t WHERE NOT EXISTS(SELECT 1 FROM public.student_consent_documents c WHERE c.source_document_id=t.id);
    ELSE
     DELETE FROM public.student_files t WHERE NOT EXISTS(SELECT 1 FROM public.student_files c WHERE c.supersedes_file_id=t.id AND c.student_id=t.student_id);
    END IF;
    GET DIAGNOSTICS n=ROW_COUNT;
    EXECUTE format('SELECT count(*) FROM public.%I',selected) INTO remaining;
    EXIT WHEN remaining=0;
    IF n=0 THEN RAISE EXCEPTION 'SELF_REFERENCE_CYCLE_STOP'; END IF;
   END LOOP;
  ELSE
   EXECUTE format('DELETE FROM public.%I',selected);
  END IF;
  pending:=array_remove(pending,selected);
 END LOOP;
 FOR r IN SELECT * FROM reset_temporarily_disabled ORDER BY table_name,trigger_name LOOP
  -- Preflight accepts O only. Never turn a previously disabled trigger on implicitly.
  IF r.original_state<>'O' THEN RAISE EXCEPTION 'ORIGINAL_TRIGGER_STATE_UNSUPPORTED'; END IF;
  EXECUTE format('ALTER TABLE public.%I ENABLE TRIGGER %I',r.table_name,r.trigger_name);
 END LOOP;
END $reset$;
SET CONSTRAINTS ALL IMMEDIATE;
\ir 00_snapshot.sql
SELECT :'reset_catalog'::jsonb=:'reset_before_catalog'::jsonb
 AND :'reset_protected'::jsonb=:'reset_before_protected'::jsonb
 AND NOT EXISTS(SELECT 1 FROM jsonb_each(:'reset_data'::jsonb) WHERE value->>'action'='DELETE ALL ROWS' AND (value->>'count')::bigint<>0)
 AND NOT EXISTS(SELECT 1 FROM public.google_identities WHERE actor_type='student')
 AND NOT EXISTS(SELECT 1 FROM public.google_auth_requests WHERE role='student')
 AND NOT EXISTS(SELECT 1 FROM public.admin_account_controls WHERE actor_type='student') AS reset_verified
\gset
\if :reset_verified
\else
 \echo 'PROTECTED DATA / SCHEMA / TARGET VERIFICATION FAILED: ROLLBACK BY CONNECTION CLOSE'
 \quit 3
\endif
\set reset_expected_after :reset_data
\echo FITM_RESET_COMMIT_ATTEMPT
COMMIT;
\echo FITM_RESET_COMMIT_CONFIRMED
\set reset_commit_complete true
