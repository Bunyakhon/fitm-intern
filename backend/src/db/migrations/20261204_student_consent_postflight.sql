-- IT-FITM-CO-03-1 only. USER APPLIES; NO BACKUP / NO SEED / NO AUTO GRANT.
-- New forward-only proposal; leave all six applied C04 files unchanged.
BEGIN READ ONLY;
DO $verify$ BEGIN IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF;
IF to_regclass('public.student_consent_documents') IS NULL THEN RAISE EXCEPTION 'Consent activation missing'; END IF;
IF (SELECT count(*) FROM pg_constraint WHERE conrelid='public.student_consent_documents'::regclass AND contype='f' AND convalidated)<>3 THEN RAISE EXCEPTION 'Consent FK drift'; END IF;
IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.student_consent_documents'::regclass AND conname='student_consent_values' AND convalidated) THEN RAISE EXCEPTION 'Consent values CHECK missing'; END IF;
IF (SELECT count(*) FROM pg_trigger WHERE tgrelid='public.student_consent_documents'::regclass AND tgname IN ('student_consent_append','student_consent_no_truncate') AND tgenabled='O')<>2 THEN RAISE EXCEPTION 'Immutable guards missing'; END IF;
IF (SELECT count(*) FROM pg_index WHERE indrelid='public.student_consent_documents'::regclass AND indisunique AND indisvalid)<>4 THEN RAISE EXCEPTION 'Unique indexes missing'; END IF;

IF EXISTS(SELECT 1 FROM (VALUES ('student_id','students'),('actor_student_id','students'),('source_document_id','student_consent_documents')) expected(column_name,target_name)
WHERE NOT EXISTS(SELECT 1 FROM pg_constraint c WHERE c.conrelid='public.student_consent_documents'::regclass AND c.contype='f' AND c.convalidated AND c.confrelid=('public.'||expected.target_name)::regclass
AND c.confupdtype='r' AND c.confdeltype='r'
AND (SELECT array_agg(a.attname::text ORDER BY k.ord) FROM unnest(c.conkey) WITH ORDINALITY k(num,ord) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.num)=ARRAY[expected.column_name]
AND (SELECT array_agg(a.attname::text ORDER BY k.ord) FROM unnest(c.confkey) WITH ORDINALITY k(num,ord) JOIN pg_attribute a ON a.attrelid=c.confrelid AND a.attnum=k.num)=ARRAY['id'])) THEN RAISE EXCEPTION 'Consent FK field/target/action drift'; END IF;
IF EXISTS(SELECT 1 FROM (VALUES ('student_consent_document_revision',ARRAY['student_id','document_code','revision']),('student_consent_document_operation',ARRAY['student_id','operation_id'])) expected(index_name,columns)
WHERE NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class idx ON idx.oid=i.indexrelid JOIN pg_am am ON am.oid=idx.relam WHERE i.indrelid='public.student_consent_documents'::regclass AND idx.relname=expected.index_name AND i.indisvalid AND i.indisunique AND am.amname='btree' AND i.indpred IS NULL AND i.indexprs IS NULL
AND (SELECT array_agg(a.attname::text ORDER BY k.ord) FROM unnest(i.indkey) WITH ORDINALITY k(num,ord) JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=k.num)=expected.columns)) THEN RAISE EXCEPTION 'Consent unique key drift'; END IF;
END $verify$;
SELECT column_name,data_type,is_nullable FROM information_schema.columns WHERE table_schema='public' AND table_name='student_consent_documents' ORDER BY ordinal_position;
SELECT conname,convalidated,pg_get_constraintdef(oid) definition FROM pg_constraint WHERE conrelid IN ('public.student_consent_documents'::regclass,'public.super_admins'::regclass) ORDER BY conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='student_consent_documents';
SELECT pg_get_functiondef('public.fitm_student_consent_guard()'::regprocedure);
SELECT tgname,pg_get_triggerdef(oid) FROM pg_trigger WHERE tgrelid='public.student_consent_documents'::regclass AND NOT tgisinternal;
SELECT 'students'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.students r
UNION ALL
SELECT 'student_profiles'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.student_profiles r
UNION ALL
SELECT 'student_files'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.student_files r
UNION ALL
SELECT 'coop_requests'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.coop_requests r
UNION ALL
SELECT 'coop_request_prerequisite_courses'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.coop_request_prerequisite_courses r
UNION ALL
SELECT 'coop_request_eligibility_reviews'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.coop_request_eligibility_reviews r
UNION ALL
SELECT 'coop_prerequisite_catalog_grants'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.coop_prerequisite_catalog_grants r
UNION ALL
SELECT 'super_admins'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.super_admins r;
SELECT count(*) consent_revisions FROM public.student_consent_documents;
-- Compare all definitions with this proposal. Immediately after first activation expect zero consent revisions; no auto grants.
COMMIT;
