-- IT-FITM-CO-03-1 only. USER APPLIES; NO BACKUP / NO SEED / NO AUTO GRANT.
-- New forward-only proposal; leave all six applied C04 files unchanged.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
SELECT pg_advisory_xact_lock(63828019);
LOCK TABLE public.students,public.student_profiles,public.student_files,public.coop_requests,public.coop_request_prerequisite_courses,public.coop_request_eligibility_reviews,public.coop_prerequisite_catalog_grants,public.super_admins IN SHARE ROW EXCLUSIVE MODE;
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
CREATE TEMP TABLE consent_preservation ON COMMIT DROP AS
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
CREATE TABLE public.student_consent_documents (
 id uuid PRIMARY KEY, student_id uuid NOT NULL REFERENCES public.students(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 document_code varchar(32) NOT NULL, template_version varchar(20) NOT NULL, template_sha256 varchar(64) NOT NULL,
 fields jsonb NOT NULL,font_sizes jsonb NOT NULL,status varchar(16) NOT NULL,storage_path varchar(255) NOT NULL UNIQUE,
 file_sha256 varchar(64) NOT NULL,file_size integer NOT NULL,revision integer NOT NULL,
 source_document_id uuid REFERENCES public.student_consent_documents(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 signed_at timestamptz,signer_evidence jsonb,actor_student_id uuid NOT NULL REFERENCES public.students(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 operation_id uuid NOT NULL,command_sha256 varchar(64) NOT NULL,created_at timestamptz NOT NULL
);
CREATE UNIQUE INDEX student_consent_document_revision ON public.student_consent_documents(student_id,document_code,revision);
CREATE UNIQUE INDEX student_consent_document_operation ON public.student_consent_documents(student_id,operation_id);
ALTER TABLE public.student_consent_documents ADD CONSTRAINT student_consent_values CHECK (
    document_code='IT-FITM-CO-03-1' AND revision>0 AND file_size BETWEEN 1 AND 8388608
    AND template_version ~ '^[0-9]+$' AND template_sha256 ~ '^[0-9a-f]{64}$'
    AND file_sha256 ~ '^[0-9a-f]{64}$' AND command_sha256 ~ '^[0-9a-f]{64}$'
    AND actor_student_id=student_id AND jsonb_typeof(fields)='object' AND jsonb_typeof(font_sizes)='object'
    AND storage_path=('student-documents/'||student_id::text||'/IT-FITM-CO-03-1/'||id::text||'.pdf')
    AND ((status='filled' AND signed_at IS NULL AND signer_evidence IS NULL)
      OR (status='signed' AND signed_at IS NOT NULL AND source_document_id IS NOT NULL
        AND jsonb_typeof(signer_evidence)='object'
        AND (signer_evidence->>'identity_status') IS NOT DISTINCT FROM 'unverified'
        AND (signer_evidence->>'declared_role') IS NOT DISTINCT FROM 'guardian'
        AND (signer_evidence->>'confirmed_intent') IS NOT DISTINCT FROM 'true'
        AND (signer_evidence->>'reviewed_document') IS NOT DISTINCT FROM 'true'
        AND (signer_evidence->>'declaration_version') IS NOT DISTINCT FROM 'guardian-intent-v1'
        AND (signer_evidence#>>'{submitted_by,id}') IS NOT DISTINCT FROM actor_student_id::text
        AND (signer_evidence#>>'{submitted_by,actor_type}') IS NOT DISTINCT FROM 'student'))
  );
CREATE OR REPLACE FUNCTION public.fitm_student_consent_guard() RETURNS trigger LANGUAGE plpgsql AS $consent$
DECLARE prior public.student_consent_documents%ROWTYPE;
BEGIN
  IF TG_OP <> 'INSERT' THEN RAISE EXCEPTION 'Consent document history is immutable'; END IF;
  PERFORM 1 FROM public.students WHERE id=NEW.student_id AND track='co_op' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Invalid consent owner'; END IF;
  SELECT * INTO prior FROM public.student_consent_documents WHERE student_id=NEW.student_id AND document_code=NEW.document_code ORDER BY revision DESC LIMIT 1;
  IF NEW.revision<>COALESCE(prior.revision,0)+1 OR NEW.source_document_id IS DISTINCT FROM prior.id THEN RAISE EXCEPTION 'Stale consent revision'; END IF;
  IF prior.id IS NOT NULL AND (NEW.template_version IS DISTINCT FROM prior.template_version OR NEW.template_sha256 IS DISTINCT FROM prior.template_sha256) THEN RAISE EXCEPTION 'Template revision change requires explicit migration'; END IF;
  IF NEW.status='signed' THEN
    IF prior.status IS DISTINCT FROM 'filled' OR NEW.fields IS DISTINCT FROM prior.fields OR NEW.font_sizes IS DISTINCT FROM prior.font_sizes
      OR (NEW.signer_evidence->>'source_file_sha256') IS DISTINCT FROM prior.file_sha256 THEN RAISE EXCEPTION 'Signing must reference immutable filled bytes'; END IF;
  END IF;
  RETURN NEW;
END $consent$;
CREATE TRIGGER student_consent_append BEFORE INSERT OR UPDATE OR DELETE ON public.student_consent_documents FOR EACH ROW EXECUTE FUNCTION public.fitm_student_consent_guard();
CREATE TRIGGER student_consent_no_truncate BEFORE TRUNCATE ON public.student_consent_documents FOR EACH STATEMENT EXECUTE FUNCTION public.fitm_student_consent_guard();
ALTER TABLE public.super_admins DROP CONSTRAINT super_admin_permissions_check, ADD CONSTRAINT super_admin_permissions_check CHECK(jsonb_typeof(permissions)='array' AND permissions <@ '["student-consent-documents.read","coop-prerequisite-catalog.IT.manage","coop-prerequisite-catalog.INE.manage","companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb AND session_version>=0 AND email=lower(btrim(email)));
DO $preserve$ BEGIN IF EXISTS((SELECT * FROM consent_preservation EXCEPT SELECT * FROM (SELECT 'students'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.students r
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
SELECT 'super_admins'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.super_admins r) actual) UNION ALL (SELECT * FROM (SELECT 'students'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.students r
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
SELECT 'super_admins'::text name,count(*)::bigint rows,md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' ORDER BY r.id),'')) digest FROM public.super_admins r) actual EXCEPT SELECT * FROM consent_preservation)) THEN RAISE EXCEPTION 'Existing data changed'; END IF; END $preserve$;
COMMIT;
