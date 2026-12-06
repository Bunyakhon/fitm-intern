-- Read-only preflight. Apply separately before Forward. No user/profile/file changes.
BEGIN READ ONLY;
DO $$ BEGIN IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int < 160000 OR current_setting('server_version_num')::int >= 170000 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF; END $$;
SELECT to_regclass('public.student_resumes') AS existing_builder;
DO $$ BEGIN IF to_regclass('public.students') IS NULL OR to_regclass('public.student_files') IS NULL THEN RAISE EXCEPTION 'Required existing tables missing'; END IF; END $$;
SELECT indexname FROM pg_indexes WHERE schemaname='public' AND tablename='student_files' AND indexname IN ('student_files_one_resume_per_student','phase2a_student_file_owner_unique');
DO $$ BEGIN
 IF to_regclass('public.student_resumes') IS NOT NULL THEN RAISE EXCEPTION 'Builder table already exists; inspect this deployment, do not reapply'; END IF;
 IF NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid
   WHERE i.indrelid='public.student_files'::regclass AND c.relname='phase2a_student_file_owner_unique'
   AND i.indisunique AND i.indisvalid AND i.indpred IS NULL AND i.indexprs IS NULL
   AND i.indnkeyatts=2 AND (SELECT array_agg(a.attname::text ORDER BY k.ord)
     FROM unnest(i.indkey) WITH ORDINALITY k(attnum,ord)
     JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=k.attnum
     WHERE k.ord<=i.indnkeyatts)=ARRAY['id','student_id']::text[])
 THEN RAISE EXCEPTION 'Required existing owner-unique StudentFile index missing or incompatible'; END IF;
 IF to_regclass('public.super_admins') IS NULL OR EXISTS(SELECT 1 FROM public.super_admins WHERE NOT (permissions <@ '["student-resumes.read","student-resumes.manage","student-resumes.select","student-resumes.delete","week5.read","week5.requests.manage","week5.confirmations.manage","week5.assignments.manage","week5.chairmen.manage","week5.delete","student-consent-documents.read","coop-prerequisite-catalog.IT.manage","coop-prerequisite-catalog.INE.manage","companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb)) THEN RAISE EXCEPTION 'Existing permission grants are incompatible; no automatic change'; END IF;
 END $$;
COMMIT;
