-- USER-OWNED execution only. No data rewrite, verification change or permission grant.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL search_path=public,pg_catalog;
DO $$ BEGIN
  IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int / 10000 <> 16 THEN
    RAISE EXCEPTION 'Wrong target: expected PostgreSQL 16 / intern_system';
  END IF;
END $$;
ALTER TABLE public.f05_mutation_audits DROP CONSTRAINT f05_audit_action_check,
 DROP CONSTRAINT f05_audit_target_check,
 ADD CONSTRAINT f05_audit_action_check CHECK (action = ANY (ARRAY['COMPANY_CREATE'::text,'COMPANY_UPDATE'::text,'COMPANY_DELETE'::text,'JOB_POSTING_CREATE'::text,'JOB_POSTING_UPDATE'::text,'JOB_POSTING_PUBLISH'::text,'JOB_POSTING_DELETE'::text,'JOB_POSTING_WITHDRAW'::text])) NOT VALID,
 ADD CONSTRAINT f05_audit_target_check CHECK (
 (action = ANY (ARRAY['COMPANY_CREATE'::text,'COMPANY_UPDATE'::text,'COMPANY_DELETE'::text]) AND target_type='company'::text) OR
 (action = ANY (ARRAY['JOB_POSTING_CREATE'::text,'JOB_POSTING_UPDATE'::text,'JOB_POSTING_PUBLISH'::text,'JOB_POSTING_DELETE'::text,'JOB_POSTING_WITHDRAW'::text]) AND target_type='job_posting'::text)) NOT VALID;
ALTER TABLE public.f05_mutation_audits VALIDATE CONSTRAINT f05_audit_action_check,
 VALIDATE CONSTRAINT f05_audit_target_check;
ALTER TABLE public.job_postings DROP CONSTRAINT job_postings_category_check,
 ADD CONSTRAINT job_postings_category_check CHECK (category IN (
 'Software Development','Web Development','Mobile Application Development','Network & Infrastructure','Cybersecurity',
 'Cloud Computing & DevOps','Data Science & Analytics','Artificial Intelligence & Machine Learning','Database Administration',
 'IT Support','Software Testing / QA','IoT & Embedded Systems','System Administration','UI/UX Design','IT Business Analysis','IT Other',
 'information_technology','business','design','engineering','other')) NOT VALID;
ALTER TABLE public.job_postings VALIDATE CONSTRAINT job_postings_category_check;
CREATE INDEX coop_requests_job_capacity_idx ON public.coop_requests(job_posting_id,status);
COMMIT;
