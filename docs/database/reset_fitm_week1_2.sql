-- FITM-INTERN: LOCAL DEVELOPMENT DATABASE ONLY. BACKUP FIRST.
-- Based on supplied 65-table schema. Clears all operational data and audit history.
-- Preserves staff, teacher (including head), super-admin accounts, grants,
-- non-student Google identities/account controls, settings and academic catalog.
-- No permanent schema changes. No CASCADE, DROP or global trigger disable.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout = '10s';
SET LOCAL statement_timeout = '120s';
SET LOCAL search_path = pg_catalog, public;

DO $guard$
DECLARE
  expected text[] := ARRAY[
    'admin_account_controls',
    'admin_audit_logs',
    'companies',
    'company_access_tokens',
    'company_evaluations',
    'company_recommendation_reviews',
    'company_recommendations',
    'company_response_history',
    'company_responses',
    'coop_academic_periods',
    'coop_activities',
    'coop_activity_history',
    'coop_document_revisions',
    'coop_documents',
    'coop_prerequisite_catalog_courses',
    'coop_prerequisite_catalog_grants',
    'coop_prerequisite_catalog_programs',
    'coop_project_advisor_requests',
    'coop_project_links',
    'coop_projects',
    'coop_request_academic_history',
    'coop_request_academic_states',
    'coop_request_delivery_methods',
    'coop_request_prerequisite_courses',
    'coop_request_reviews',
    'coop_requests',
    'coop_topic_documents',
    'coop_topic_exam_committee_members',
    'coop_topic_exam_history',
    'coop_topic_exams',
    'coop_work_locations',
    'department_staffs',
    'f05_mutation_audits',
    'f05_staff_permissions',
    'google_auth_requests',
    'google_identities',
    'internship_daily_logs',
    'internship_review_tokens',
    'internship_week_events',
    'internship_weeks',
    'job_posting_reviews',
    'job_posting_work_modes',
    'job_postings',
    'job_submissions',
    'mentor_tokens',
    'mentors',
    'staff_account_audit_logs',
    'staff_teacher_retention_clearances',
    'student_addresses',
    'student_close_friends',
    'student_education_records',
    'student_files',
    'student_profiles',
    'student_skills',
    'student_training_records',
    'students',
    'super_admins',
    'supervision_appointments',
    'supervision_events',
    'supervision_images',
    'supervision_result_revisions',
    'supervision_results',
    'supervision_tokens',
    'system_settings',
    'teachers'
  ]::text[];
  actual text[];
BEGIN
  IF current_database() <> 'intern_system' THEN
    RAISE EXCEPTION 'Wrong database: %', current_database();
  END IF;
  SELECT array_agg(c.relname::text ORDER BY c.relname::text COLLATE "C") INTO actual
  FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
  WHERE n.nspname='public' AND c.relkind IN ('r','p');
  IF actual IS DISTINCT FROM expected THEN
    RAISE EXCEPTION 'Public schema differs from supplied 65-table inventory. Reset aborted.';
  END IF;
END
$guard$;

LOCK TABLE
  public.admin_account_controls,
  public.admin_audit_logs,
  public.companies,
  public.company_access_tokens,
  public.company_evaluations,
  public.company_recommendation_reviews,
  public.company_recommendations,
  public.company_response_history,
  public.company_responses,
  public.coop_academic_periods,
  public.coop_activities,
  public.coop_activity_history,
  public.coop_document_revisions,
  public.coop_documents,
  public.coop_prerequisite_catalog_courses,
  public.coop_prerequisite_catalog_grants,
  public.coop_prerequisite_catalog_programs,
  public.coop_project_advisor_requests,
  public.coop_project_links,
  public.coop_projects,
  public.coop_request_academic_history,
  public.coop_request_academic_states,
  public.coop_request_delivery_methods,
  public.coop_request_prerequisite_courses,
  public.coop_request_reviews,
  public.coop_requests,
  public.coop_topic_documents,
  public.coop_topic_exam_committee_members,
  public.coop_topic_exam_history,
  public.coop_topic_exams,
  public.coop_work_locations,
  public.department_staffs,
  public.f05_mutation_audits,
  public.f05_staff_permissions,
  public.google_auth_requests,
  public.google_identities,
  public.internship_daily_logs,
  public.internship_review_tokens,
  public.internship_week_events,
  public.internship_weeks,
  public.job_posting_reviews,
  public.job_posting_work_modes,
  public.job_postings,
  public.job_submissions,
  public.mentor_tokens,
  public.mentors,
  public.staff_account_audit_logs,
  public.staff_teacher_retention_clearances,
  public.student_addresses,
  public.student_close_friends,
  public.student_education_records,
  public.student_files,
  public.student_profiles,
  public.student_skills,
  public.student_training_records,
  public.students,
  public.super_admins,
  public.supervision_appointments,
  public.supervision_events,
  public.supervision_images,
  public.supervision_result_revisions,
  public.supervision_results,
  public.supervision_tokens,
  public.system_settings,
  public.teachers
IN ACCESS EXCLUSIVE MODE;

-- Snapshot fingerprints of retained rows (no credentials printed).
CREATE TEMP TABLE fitm_reset_keep (
  table_name text PRIMARY KEY, filter_sql text NOT NULL,
  row_count bigint, fingerprint text
) ON COMMIT DROP;
INSERT INTO fitm_reset_keep(table_name,filter_sql) VALUES
  ('coop_academic_periods', 'TRUE'),
  ('coop_prerequisite_catalog_courses', 'TRUE'),
  ('coop_prerequisite_catalog_grants', 'TRUE'),
  ('coop_prerequisite_catalog_programs', 'TRUE'),
  ('department_staffs', 'TRUE'),
  ('f05_staff_permissions', 'TRUE'),
  ('super_admins', 'TRUE'),
  ('system_settings', 'TRUE'),
  ('teachers', 'TRUE'),
  ('admin_account_controls', 'actor_type <> ''student'''),
  ('google_identities', 'actor_type <> ''student''');
DO $snapshot$
DECLARE r record; n bigint; h text;
BEGIN
  FOR r IN SELECT * FROM pg_temp.fitm_reset_keep LOOP
    EXECUTE format($q$SELECT count(*), md5(coalesce(string_agg(to_jsonb(x)::text, chr(10) ORDER BY to_jsonb(x)::text COLLATE "C"), '')) FROM public.%I x WHERE %s$q$,r.table_name,r.filter_sql) INTO n,h;
    UPDATE pg_temp.fitm_reset_keep SET row_count=n,fingerprint=h WHERE table_name=r.table_name;
  END LOOP;
END
$snapshot$;

-- Only five known append-only TRUNCATE triggers are temporarily suspended.
-- Abort on an unexpected trigger mode or additional student dependencies.
DO $check$
DECLARE
  targets text[] := ARRAY[
    'admin_audit_logs',
    'companies',
    'company_access_tokens',
    'company_evaluations',
    'company_recommendation_reviews',
    'company_recommendations',
    'company_response_history',
    'company_responses',
    'coop_activities',
    'coop_activity_history',
    'coop_document_revisions',
    'coop_documents',
    'coop_project_advisor_requests',
    'coop_project_links',
    'coop_projects',
    'coop_request_academic_history',
    'coop_request_academic_states',
    'coop_request_delivery_methods',
    'coop_request_prerequisite_courses',
    'coop_request_reviews',
    'coop_requests',
    'coop_topic_documents',
    'coop_topic_exam_committee_members',
    'coop_topic_exam_history',
    'coop_topic_exams',
    'coop_work_locations',
    'f05_mutation_audits',
    'google_auth_requests',
    'internship_daily_logs',
    'internship_review_tokens',
    'internship_week_events',
    'internship_weeks',
    'job_posting_reviews',
    'job_posting_work_modes',
    'job_postings',
    'job_submissions',
    'mentor_tokens',
    'mentors',
    'staff_account_audit_logs',
    'staff_teacher_retention_clearances',
    'student_addresses',
    'student_close_friends',
    'student_education_records',
    'student_files',
    'student_profiles',
    'student_skills',
    'student_training_records',
    'supervision_appointments',
    'supervision_events',
    'supervision_images',
    'supervision_result_revisions',
    'supervision_results',
    'supervision_tokens'
  ]::text[];
  expected_triggers text[] := ARRAY[
    'admin_audit_logs.admin_audit_logs_no_truncate',
    'company_recommendation_reviews.recommendation_reviews_no_truncate',
    'f05_mutation_audits.f05_audit_immutable_truncate',
    'staff_account_audit_logs.staff_account_audit_logs_no_truncate',
    'staff_teacher_retention_clearances.staff_teacher_retention_clearances_no_truncate'
  ]::text[];
  actual_triggers text[];
BEGIN
  SELECT array_agg((c.relname::text||'.'||t.tgname::text) ORDER BY (c.relname::text||'.'||t.tgname::text) COLLATE "C") INTO actual_triggers
  FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace
  WHERE n.nspname='public' AND c.relname::text=ANY(targets) AND NOT t.tgisinternal AND (t.tgtype::integer & 32)<>0;
  IF actual_triggers IS DISTINCT FROM expected_triggers THEN
    RAISE EXCEPTION 'Unexpected TRUNCATE trigger inventory. Reset aborted.';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND c.relname::text=ANY(targets) AND NOT t.tgisinternal AND (t.tgtype::integer & 32)<>0 AND t.tgenabled<>'O') THEN
    RAISE EXCEPTION 'Unexpected TRUNCATE trigger mode. Reset aborted.';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE k.contype='f' AND k.confrelid='public.students'::regclass
      AND NOT (n.nspname='public' AND c.relname::text=ANY(targets || ARRAY['google_identities','admin_account_controls']::text[]))) THEN
    RAISE EXCEPTION 'Unexpected student FK dependency. Reset aborted.';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_trigger t WHERE t.tgrelid IN ('public.students'::regclass,'public.google_identities'::regclass,'public.admin_account_controls'::regclass)
    AND NOT t.tgisinternal AND (t.tgtype::integer & 8)<>0) THEN
    RAISE EXCEPTION 'Unexpected DELETE trigger on account-related tables. Reset aborted.';
  END IF;
END
$check$;

ALTER TABLE public.admin_audit_logs DISABLE TRIGGER admin_audit_logs_no_truncate;
ALTER TABLE public.company_recommendation_reviews DISABLE TRIGGER recommendation_reviews_no_truncate;
ALTER TABLE public.f05_mutation_audits DISABLE TRIGGER f05_audit_immutable_truncate;
ALTER TABLE public.staff_account_audit_logs DISABLE TRIGGER staff_account_audit_logs_no_truncate;
ALTER TABLE public.staff_teacher_retention_clearances DISABLE TRIGGER staff_teacher_retention_clearances_no_truncate;

-- 53 explicit tables; RESTRICT refuses omitted FK dependencies.
TRUNCATE TABLE
  public.admin_audit_logs,
  public.companies,
  public.company_access_tokens,
  public.company_evaluations,
  public.company_recommendation_reviews,
  public.company_recommendations,
  public.company_response_history,
  public.company_responses,
  public.coop_activities,
  public.coop_activity_history,
  public.coop_document_revisions,
  public.coop_documents,
  public.coop_project_advisor_requests,
  public.coop_project_links,
  public.coop_projects,
  public.coop_request_academic_history,
  public.coop_request_academic_states,
  public.coop_request_delivery_methods,
  public.coop_request_prerequisite_courses,
  public.coop_request_reviews,
  public.coop_requests,
  public.coop_topic_documents,
  public.coop_topic_exam_committee_members,
  public.coop_topic_exam_history,
  public.coop_topic_exams,
  public.coop_work_locations,
  public.f05_mutation_audits,
  public.google_auth_requests,
  public.internship_daily_logs,
  public.internship_review_tokens,
  public.internship_week_events,
  public.internship_weeks,
  public.job_posting_reviews,
  public.job_posting_work_modes,
  public.job_postings,
  public.job_submissions,
  public.mentor_tokens,
  public.mentors,
  public.staff_account_audit_logs,
  public.staff_teacher_retention_clearances,
  public.student_addresses,
  public.student_close_friends,
  public.student_education_records,
  public.student_files,
  public.student_profiles,
  public.student_skills,
  public.student_training_records,
  public.supervision_appointments,
  public.supervision_events,
  public.supervision_images,
  public.supervision_result_revisions,
  public.supervision_results,
  public.supervision_tokens
CONTINUE IDENTITY RESTRICT;

ALTER TABLE public.admin_audit_logs ENABLE TRIGGER admin_audit_logs_no_truncate;
ALTER TABLE public.company_recommendation_reviews ENABLE TRIGGER recommendation_reviews_no_truncate;
ALTER TABLE public.f05_mutation_audits ENABLE TRIGGER f05_audit_immutable_truncate;
ALTER TABLE public.staff_account_audit_logs ENABLE TRIGGER staff_account_audit_logs_no_truncate;
ALTER TABLE public.staff_teacher_retention_clearances ENABLE TRIGGER staff_teacher_retention_clearances_no_truncate;

DELETE FROM public.google_identities WHERE actor_type='student';
DELETE FROM public.admin_account_controls WHERE actor_type='student';
DELETE FROM public.students;

-- Postflight: 54 empty tables and all preserved records unchanged.
DO $verify$
DECLARE
  targets text[] := ARRAY[
    'admin_audit_logs',
    'companies',
    'company_access_tokens',
    'company_evaluations',
    'company_recommendation_reviews',
    'company_recommendations',
    'company_response_history',
    'company_responses',
    'coop_activities',
    'coop_activity_history',
    'coop_document_revisions',
    'coop_documents',
    'coop_project_advisor_requests',
    'coop_project_links',
    'coop_projects',
    'coop_request_academic_history',
    'coop_request_academic_states',
    'coop_request_delivery_methods',
    'coop_request_prerequisite_courses',
    'coop_request_reviews',
    'coop_requests',
    'coop_topic_documents',
    'coop_topic_exam_committee_members',
    'coop_topic_exam_history',
    'coop_topic_exams',
    'coop_work_locations',
    'f05_mutation_audits',
    'google_auth_requests',
    'internship_daily_logs',
    'internship_review_tokens',
    'internship_week_events',
    'internship_weeks',
    'job_posting_reviews',
    'job_posting_work_modes',
    'job_postings',
    'job_submissions',
    'mentor_tokens',
    'mentors',
    'staff_account_audit_logs',
    'staff_teacher_retention_clearances',
    'student_addresses',
    'student_close_friends',
    'student_education_records',
    'student_files',
    'student_profiles',
    'student_skills',
    'student_training_records',
    'students',
    'supervision_appointments',
    'supervision_events',
    'supervision_images',
    'supervision_result_revisions',
    'supervision_results',
    'supervision_tokens'
  ]::text[];
  tname text; r record; n bigint; h text;
BEGIN
  FOREACH tname IN ARRAY targets LOOP
    EXECUTE format('SELECT count(*) FROM public.%I',tname) INTO n;
    IF n<>0 THEN RAISE EXCEPTION 'Table % is not empty',tname; END IF;
  END LOOP;
  IF EXISTS (SELECT 1 FROM public.google_identities WHERE actor_type='student') OR
     EXISTS (SELECT 1 FROM public.admin_account_controls WHERE actor_type='student') THEN
    RAISE EXCEPTION 'Student account metadata remains';
  END IF;
  FOR r IN SELECT * FROM pg_temp.fitm_reset_keep LOOP
    EXECUTE format($q$SELECT count(*), md5(coalesce(string_agg(to_jsonb(x)::text, chr(10) ORDER BY to_jsonb(x)::text COLLATE "C"), '')) FROM public.%I x WHERE %s$q$,r.table_name,r.filter_sql) INTO n,h;
    IF n IS DISTINCT FROM r.row_count OR h IS DISTINCT FROM r.fingerprint THEN
      RAISE EXCEPTION 'Retained records changed in %',r.table_name;
    END IF;
  END LOOP;
  IF (SELECT count(*) FROM pg_trigger t WHERE (t.tgrelid,t.tgname::text) IN (
    ('public.admin_audit_logs'::regclass, 'admin_audit_logs_no_truncate'),
    ('public.company_recommendation_reviews'::regclass, 'recommendation_reviews_no_truncate'),
    ('public.f05_mutation_audits'::regclass, 'f05_audit_immutable_truncate'),
    ('public.staff_account_audit_logs'::regclass, 'staff_account_audit_logs_no_truncate'),
    ('public.staff_teacher_retention_clearances'::regclass, 'staff_teacher_retention_clearances_no_truncate')
    ) AND t.tgenabled='O') <> 5 THEN RAISE EXCEPTION 'Trigger restoration failed'; END IF;
  RAISE NOTICE 'Postflight passed: 54 empty tables; retained accounts/configuration unchanged.';
END
$verify$;

SELECT 'teachers (including department heads)' AS item, count(*) AS rows FROM public.teachers
UNION ALL SELECT 'department heads (subset of teachers)',count(*) FROM public.teachers WHERE is_department_head
UNION ALL SELECT 'department_staffs',count(*) FROM public.department_staffs
UNION ALL SELECT 'super_admins',count(*) FROM public.super_admins
UNION ALL SELECT 'F05 staff grants',count(*) FROM public.f05_staff_permissions
UNION ALL SELECT 'students',count(*) FROM public.students
UNION ALL SELECT 'companies',count(*) FROM public.companies
UNION ALL SELECT 'job_postings',count(*) FROM public.job_postings
UNION ALL SELECT 'coop_requests',count(*) FROM public.coop_requests;
COMMIT;
