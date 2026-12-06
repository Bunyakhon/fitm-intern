-- USER-OWNED execution only. Target: PostgreSQL 16 / intern_system / public.
-- Run Preflight, inspect results, then Forward, then Postflight.
BEGIN READ ONLY;
DO $$ BEGIN
  IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int / 10000 <> 16 THEN
    RAISE EXCEPTION 'Wrong target: expected PostgreSQL 16 / intern_system';
  END IF;
  IF to_regclass('public.f05_mutation_audits') IS NULL OR to_regclass('public.job_postings') IS NULL
    OR to_regclass('public.coop_requests') IS NULL THEN RAISE EXCEPTION 'Existing F05 schema required'; END IF;
END $$;
SELECT current_database() target, current_setting('server_version') version;
SELECT conrelid::regclass relation, conname, convalidated, pg_get_constraintdef(oid) definition
FROM pg_constraint WHERE (conrelid='public.f05_mutation_audits'::regclass AND conname IN ('f05_audit_action_check','f05_audit_target_check'))
  OR (conrelid='public.job_postings'::regclass AND conname='job_postings_category_check');
SELECT count(*) unsupported_categories FROM public.job_postings WHERE category NOT IN (
 'Software Development','Web Development','Mobile Application Development','Network & Infrastructure','Cybersecurity',
 'Cloud Computing & DevOps','Data Science & Analytics','Artificial Intelligence & Machine Learning','Database Administration',
 'IT Support','Software Testing / QA','IoT & Embedded Systems','System Administration','UI/UX Design','IT Business Analysis','IT Other',
 'information_technology','business','design','engineering','other');
-- Historical overbooking is diagnostic; retain these requests and block new reservations.
SELECT count(*) historically_overbooked_jobs FROM public.job_postings j WHERE j.quota <
 (SELECT count(*) FROM public.coop_requests r WHERE r.job_posting_id=j.id AND r.status NOT IN ('rejected','cancelled'));
COMMIT;
