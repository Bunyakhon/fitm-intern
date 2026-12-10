-- User-owned read-only preflight. Do not use a legacy migration runner.
BEGIN READ ONLY;
DO $$ BEGIN
 IF current_database()<>'intern_system' OR current_setting('server_version_num')::int / 10000 <> 16 THEN RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system'; END IF;
 IF to_regclass('public.coop_documents') IS NULL OR to_regclass('public.coop_document_revisions') IS NULL THEN RAISE EXCEPTION 'Document tables are required'; END IF;
END $$;
SELECT c.relname AS table_name,a.attname::text AS column_name,format_type(a.atttypid,a.atttypmod) AS data_type FROM pg_attribute a JOIN pg_class c ON c.oid=a.attrelid WHERE a.attnum>0 AND NOT a.attisdropped AND a.attrelid IN ('public.coop_documents'::regclass,'public.coop_document_revisions'::regclass) ORDER BY 1,2;
SELECT conrelid::regclass,conname,pg_get_constraintdef(oid),convalidated FROM pg_constraint WHERE conrelid IN ('public.coop_documents'::regclass,'public.coop_document_revisions'::regclass) ORDER BY 1,2;
SELECT status,count(*) FROM public.coop_documents GROUP BY status;
SELECT status,action,count(*) FROM public.coop_document_revisions GROUP BY status,action;
COMMIT;
