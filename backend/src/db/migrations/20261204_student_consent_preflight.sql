-- IT-FITM-CO-03-1 only. USER APPLIES; NO BACKUP / NO SEED / NO AUTO GRANT.
-- New forward-only proposal; leave all six applied C04 files unchanged.
BEGIN READ ONLY;
DO $guard$ DECLARE expression text; allowed jsonb; BEGIN
IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF;
IF to_regclass('public.student_consent_documents') IS NOT NULL OR to_regprocedure('public.fitm_student_consent_guard()') IS NOT NULL THEN RAISE EXCEPTION 'Consent schema already exists; do not reapply'; END IF;
IF NOT EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid='public.students'::regclass AND attname='id' AND atttypid='uuid'::regtype AND NOT attisdropped) THEN RAISE EXCEPTION 'Student ID drift'; END IF;
SELECT pg_get_expr(conbin,conrelid) INTO STRICT expression FROM pg_constraint WHERE conrelid='public.super_admins'::regclass AND conname='super_admin_permissions_check' AND contype='c' AND convalidated;
allowed:=substring(expression from $rx$'(\[[^']*\])'::jsonb$rx$)::jsonb;
IF allowed IS NULL OR NOT (allowed @> '["coop-prerequisite-catalog.IT.manage","coop-prerequisite-catalog.INE.manage","companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb AND allowed <@ '["coop-prerequisite-catalog.IT.manage","coop-prerequisite-catalog.INE.manage","companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb AND jsonb_array_length(allowed)=jsonb_array_length('["coop-prerequisite-catalog.IT.manage","coop-prerequisite-catalog.INE.manage","companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb)) THEN RAISE EXCEPTION 'Admin permission allowlist drift'; END IF;
expression:=replace(expression,quote_literal(allowed::text)||'::jsonb',quote_literal('[]')||'::jsonb');
IF expression IS DISTINCT FROM $expected$((jsonb_typeof(permissions) = 'array'::text) AND (permissions <@ '[]'::jsonb) AND (session_version >= 0) AND ((email)::text = lower(btrim((email)::text))))$expected$ THEN RAISE EXCEPTION 'Admin CHECK structure drift; review live definition, never bypass'; END IF;
END $guard$;
SELECT version(),current_database();
SELECT conname,convalidated,pg_get_expr(conbin,conrelid) FROM pg_constraint WHERE conrelid='public.super_admins'::regclass AND conname='super_admin_permissions_check';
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
COMMIT;
