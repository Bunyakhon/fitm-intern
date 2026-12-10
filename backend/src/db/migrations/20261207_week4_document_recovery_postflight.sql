-- Read-only verification; no fixtures or business-data mutation.
BEGIN READ ONLY;
DO $$ BEGIN
 IF current_database()<>'intern_system' OR current_setting('server_version_num')::int / 10000 <> 16 THEN RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system'; END IF;
 IF to_regclass('public.coop_documents') IS NULL OR to_regclass('public.coop_document_revisions') IS NULL THEN RAISE EXCEPTION 'Document tables are required'; END IF;
END $$;
DO $$ BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid='public.coop_document_revisions'::regclass AND attname='reason' AND NOT attisdropped AND format_type(atttypid,atttypmod)='character varying(2000)') THEN RAISE EXCEPTION 'Recovery reason column is not ready'; END IF;
 IF (SELECT count(*) FROM pg_constraint WHERE convalidated AND ((conrelid='public.coop_documents'::regclass AND conname='coop_documents_state_check') OR (conrelid='public.coop_document_revisions'::regclass AND conname IN ('coop_document_revisions_state_check','coop_document_revisions_action_check','coop_document_revisions_recovery_reason_check'))))<>4 THEN RAISE EXCEPTION 'Four validated recovery CHECK constraints are required'; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid='public.coop_document_revisions'::regclass AND conname='coop_document_revisions_action_check' AND convalidated AND regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g') ~ 'version>=1(AND|$)') THEN RAISE EXCEPTION 'Revision action CHECK must preserve version >= 1'; END IF;
END $$;
SELECT current_database() AS database_name,
 (SELECT count(*) FROM pg_constraint WHERE convalidated AND ((conrelid='public.coop_documents'::regclass AND conname='coop_documents_state_check') OR (conrelid='public.coop_document_revisions'::regclass AND conname IN ('coop_document_revisions_state_check','coop_document_revisions_action_check','coop_document_revisions_recovery_reason_check')))) AS validated_constraints,
 EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid='public.coop_document_revisions'::regclass AND attname='reason' AND NOT attisdropped AND format_type(atttypid,atttypmod)='character varying(2000)') AS reason_column,
 EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid='public.coop_document_revisions'::regclass AND conname='coop_document_revisions_action_check' AND convalidated AND regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g') ~ 'version>=1(AND|$)') AS version_guard,
 (SELECT count(*) FROM public.coop_documents) AS total_documents,
 (SELECT count(*) FROM public.coop_document_revisions) AS total_revisions;
SELECT a.attname::text,format_type(a.atttypid,a.atttypmod) FROM pg_attribute a WHERE a.attrelid='public.coop_document_revisions'::regclass AND a.attname='reason' AND NOT a.attisdropped;
SELECT conrelid::regclass,conname,pg_get_constraintdef(oid),convalidated FROM pg_constraint WHERE conrelid IN ('public.coop_documents'::regclass,'public.coop_document_revisions'::regclass) AND conname IN ('coop_documents_state_check','coop_document_revisions_state_check','coop_document_revisions_action_check','coop_document_revisions_recovery_reason_check') ORDER BY 1,2;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename IN ('coop_documents','coop_document_revisions','company_responses','company_response_history') ORDER BY 1,2;
SELECT status,count(*) FROM public.coop_documents GROUP BY status;
SELECT status,action,count(*) FROM public.coop_document_revisions GROUP BY status,action;
COMMIT;
