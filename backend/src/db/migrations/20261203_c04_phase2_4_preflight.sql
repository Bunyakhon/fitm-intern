-- User-run READ ONLY. Never rerun Phase 1 migration. No data or DDL mutations.
BEGIN READ ONLY;
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.coop_request_eligibility_reviews') IS NOT NULL
    OR EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid='public.coop_requests'::regclass AND attname IN ('eligibility_criteria_snapshot','eligibility_criteria_set_id') AND NOT attisdropped)
    OR to_regprocedure('public.c04_request_snapshot_guard()') IS NOT NULL OR to_regprocedure('public.c04_review_insert_guard()') IS NOT NULL THEN
    RAISE EXCEPTION 'Already applied or partial C04 Phase 2-4 installation; do not reapply';
  END IF;
  IF to_regclass('public.coop_eligibility_criteria_sets') IS NULL OR to_regprocedure('public.coop_academic_immutable()') IS NULL THEN RAISE EXCEPTION 'Required Phase 1 / academic history contract missing'; END IF;
END $$;
DO $$ DECLARE actual text; BEGIN
 SELECT replace(prosrc,E'\r\n',E'\n') INTO actual FROM pg_proc WHERE oid=to_regprocedure('public.coop_academic_immutable()') AND prorettype='trigger'::regtype AND prolang=(SELECT oid FROM pg_language WHERE lanname='plpgsql');
 IF actual IS DISTINCT FROM $c04_immutable_expected$BEGIN RAISE EXCEPTION 'Submitted course snapshots and academic history are immutable' USING ERRCODE='23514'; END$c04_immutable_expected$ THEN RAISE EXCEPTION 'Academic append-only function drift'; END IF;
END $$;
SELECT pg_get_functiondef('public.coop_academic_immutable()'::regprocedure) AS existing_append_only_function;
-- Review raw definition: IT/INE and ONLY coop_prerequisite_catalog.manage before this proposal.
-- Copy reviewed_expression_md5 manually to the forward CMD parameter after reviewing the expression.
SELECT c.oid,pg_get_expr(c.conbin,c.conrelid) AS expression,md5(pg_get_expr(c.conbin,c.conrelid)) AS reviewed_expression_md5,c.convalidated,
 ARRAY(SELECT a.attname::text FROM unnest(c.conkey) k(n) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY a.attname) AS columns
 FROM pg_constraint c WHERE c.conrelid='public.coop_prerequisite_catalog_grants'::regclass AND c.conname='coop_catalog_grant_permission_check' AND c.contype='c';
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.coop_prerequisite_catalog_grants'::regclass AND conname='coop_catalog_grant_permission_check' AND contype='c' AND convalidated) THEN RAISE EXCEPTION 'Grant CHECK missing/unvalidated'; END IF;
 IF EXISTS(SELECT 1 FROM public.coop_prerequisite_catalog_grants WHERE program NOT IN ('IT','INE') OR permission<>'coop_prerequisite_catalog.manage') THEN RAISE EXCEPTION 'Unexpected grant data'; END IF;
END $$;
SELECT table_name,column_name,data_type,is_nullable,column_default FROM information_schema.columns WHERE table_schema='public'
 AND table_name IN ('coop_requests','coop_request_academic_states','coop_request_academic_history','coop_request_prerequisite_courses','coop_prerequisite_catalog_grants') ORDER BY table_name,ordinal_position;
SELECT conrelid::regclass AS relation,conname,contype,convalidated,pg_get_constraintdef(oid) AS definition FROM pg_constraint
 WHERE conrelid IN ('public.coop_requests'::regclass,'public.coop_request_academic_states'::regclass,'public.coop_request_academic_history'::regclass,'public.coop_prerequisite_catalog_grants'::regclass) ORDER BY 1,2;
SELECT tgrelid::regclass AS relation,tgname,tgenabled,pg_get_triggerdef(oid) AS definition FROM pg_trigger WHERE NOT tgisinternal
 AND tgrelid IN ('public.coop_request_prerequisite_courses'::regclass,'public.coop_request_academic_states'::regclass,'public.coop_request_academic_history'::regclass) ORDER BY 1,2;
SELECT program,count(*) AS legacy_courses FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id IS NULL GROUP BY program ORDER BY program;
SELECT (SELECT count(*) FROM public.coop_academic_periods) AS periods,(SELECT count(*) FROM public.coop_requests) AS requests,
 (SELECT count(*) FROM public.coop_request_prerequisite_courses) AS prerequisite_snapshots,(SELECT count(*) FROM public.coop_prerequisite_catalog_grants) AS existing_grants;
COMMIT;
