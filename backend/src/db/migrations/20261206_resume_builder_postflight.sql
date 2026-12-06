-- Read-only verification after Forward COMMIT.
BEGIN READ ONLY;
DO $$ BEGIN IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int < 160000 OR current_setting('server_version_num')::int >= 170000 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF; END $$;
DO $$ BEGIN IF to_regclass('public.student_resumes') IS NULL THEN RAISE EXCEPTION 'student_resumes missing'; END IF; END $$;
SELECT column_name,data_type,is_nullable FROM information_schema.columns WHERE table_schema='public' AND table_name='student_resumes' ORDER BY ordinal_position;
SELECT conname,pg_get_constraintdef(oid) FROM pg_constraint WHERE conrelid='public.student_resumes'::regclass ORDER BY conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='student_resumes';
SELECT count(*) AS conflicting_active_owners FROM (SELECT student_id FROM public.student_resumes WHERE is_matching GROUP BY student_id HAVING count(*)>1) x;
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.student_resumes'::regclass AND conname='student_resumes_selected_owner' AND convalidated) OR NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid WHERE c.relname='student_resumes_one_matching' AND i.indisunique AND i.indisvalid) THEN RAISE EXCEPTION 'Builder owner FK or active index incomplete'; END IF;
 IF EXISTS(SELECT 1 FROM public.student_resumes WHERE is_matching AND (selected_version>version OR selected_file_id IS NULL)) THEN RAISE EXCEPTION 'Invalid active selection'; END IF;
 END $$;
SELECT pg_get_constraintdef(oid) AS permission_allowlist FROM pg_constraint WHERE conrelid='public.super_admins'::regclass AND conname='super_admin_permissions_check';
COMMIT;
