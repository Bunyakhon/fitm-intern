-- USER-APPLIED ONLY. Additive; refuses an existing table instead of overwriting it.
BEGIN;
SET LOCAL lock_timeout='5s'; SET LOCAL statement_timeout='30s';
DO $$ BEGIN IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int < 160000 OR current_setting('server_version_num')::int >= 170000 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF; END $$;
CREATE TABLE public.student_resumes (
id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
student_id uuid NOT NULL REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE,
resume_name varchar(120) NOT NULL, template_key varchar(20) NOT NULL DEFAULT 'classic', template_version integer NOT NULL DEFAULT 1,
language varchar(2) NOT NULL DEFAULT 'th', resume_data jsonb NOT NULL DEFAULT '{}'::jsonb, version integer NOT NULL DEFAULT 1,
is_matching boolean NOT NULL DEFAULT false, selected_data jsonb, selected_version integer,
selected_file_id uuid REFERENCES public.student_files(id) ON UPDATE CASCADE ON DELETE RESTRICT,
selected_storage_path varchar(255), selected_at timestamptz,
CONSTRAINT student_resumes_selected_owner FOREIGN KEY(selected_file_id,student_id) REFERENCES public.student_files(id,student_id) ON UPDATE CASCADE ON DELETE RESTRICT,
created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
CONSTRAINT student_resumes_name CHECK (length(btrim(resume_name)) BETWEEN 1 AND 120),
CONSTRAINT student_resumes_template CHECK (template_key = 'classic' AND template_version = 1 AND language IN ('th','en')),
CONSTRAINT student_resumes_data CHECK (jsonb_typeof(resume_data) = 'object' AND octet_length(resume_data::text) <= 100000),
CONSTRAINT student_resumes_version CHECK (version >= 1),
CONSTRAINT student_resumes_selection CHECK ((NOT is_matching AND selected_data IS NULL AND selected_version IS NULL AND selected_file_id IS NULL AND selected_storage_path IS NULL AND selected_at IS NULL) OR (is_matching AND selected_data IS NOT NULL AND selected_version IS NOT NULL AND jsonb_typeof(selected_data) = 'object' AND octet_length(selected_data::text) <= 110000 AND selected_version BETWEEN 1 AND version AND selected_file_id IS NOT NULL AND selected_storage_path IS NOT NULL AND selected_at IS NOT NULL))
);
CREATE INDEX student_resumes_owner_updated ON public.student_resumes(student_id,updated_at,id);
CREATE UNIQUE INDEX student_resumes_one_matching ON public.student_resumes(student_id) WHERE is_matching;
CREATE INDEX student_resumes_selected_file ON public.student_resumes(selected_file_id);
-- Activate only four additional application permission names; preserve account grants.
ALTER TABLE public.super_admins DROP CONSTRAINT super_admin_permissions_check;
ALTER TABLE public.super_admins ADD CONSTRAINT super_admin_permissions_check CHECK (jsonb_typeof(permissions)='array' AND permissions <@ '["student-resumes.read","student-resumes.manage","student-resumes.select","student-resumes.delete","week5.read","week5.requests.manage","week5.confirmations.manage","week5.assignments.manage","week5.chairmen.manage","week5.delete","student-consent-documents.read","coop-prerequisite-catalog.IT.manage","coop-prerequisite-catalog.INE.manage","companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb AND session_version>=0 AND email=lower(btrim(email)));
COMMIT;
-- Permissions are allowlisted in application source. No account grants/data seeds in this SQL.
