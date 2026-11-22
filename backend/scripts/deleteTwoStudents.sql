-- FITM-INTERN: one-shot development Student purge, 22 November 2026.
-- Reviewed sources: scripts/studentDataCleanup.cjs; src/models/*.model.js;
-- registerStudentProfileAggregate + studentProfileAggregate.schema/factories;
-- models/schemaIntegrity.js; db/postgresIntegrity.js + coopAcademicIntegrity.js.
--
-- OPERATOR: select the intended LOCAL DEVELOPMENT server / intern_system in
-- pgAdmin Query Tool, with no existing transaction. Execute THIS ENTIRE FILE.
-- SQL can verify database/version/schema, but cannot prove a Docker context or
-- distinguish a different server with the same database name. Check the server.
-- TARGET CONTRACT: delete BOTH accounts only when public.students has EXACTLY
-- TWO rows under locks. No LIMIT 2, email inference, or arbitrary subset. If the
-- database has any other Student count this script refuses to delete anything.
--
-- One transaction; any error aborts it. If pgAdmin stops on an error before the
-- final COMMIT, issue ROLLBACK to close the failed transaction before proceeding.
-- No backup/export, TRUNCATE, FK/trigger disabling, reset, or filesystem access.
-- Temporary keys/SHA-256 digests are verification state, not recoverable row
-- copies. They are dropped on commit (and disappear on rollback).
-- All Companies, personnel, jobs, catalogs, settings, activities, Admin Audit
-- and Google challenges are retained. Challenges have role/purpose but NO
-- account FK/Student ID; deleting them by role would exceed verified ownership.
-- Student-owned Mentor rows ARE in scope; their Company remains untouched.
-- DB file metadata is deleted; physical uploads are outside transactional SQL.
-- Required privileges: SELECT/DELETE on the reviewed tables, table LOCK, TEMP,
-- and ownership of the affected guard functions (or an appropriate DBA role).
-- No grants or privileges are changed by this script.
-- NOT EXECUTED BY CODEX. Tests: NOT RUN -- USER-OWNED TESTING.

BEGIN ISOLATION LEVEL READ COMMITTED;
SET LOCAL search_path = pg_catalog, public;
SET LOCAL lock_timeout = '15s';
SET LOCAL statement_timeout = '180s';
SET LOCAL idle_in_transaction_session_timeout = '180s';

DO $cleanup$
DECLARE
  phase text := 'target preflight';
  item record;
  link record;
  node record;
  original record;
  lock_list text;
  join_sql text;
  nonnull_sql text;
  child_key text;
  parent_key text;
  actual_count bigint;
  changed bigint;
  next_order integer := 0;
  orphaned boolean;
  before_personnel jsonb;
  after_personnel jsonb;
  wrapped_body text;
  replacement text;
  immutable_body constant text := 'BEGIN RAISE EXCEPTION ''Submitted course snapshots and academic history are immutable'' USING ERRCODE=''23514''; END';
BEGIN
  IF current_database() <> 'intern_system'
     OR current_setting('server_version_num')::integer / 10000 <> 16
     OR pg_is_in_recovery()
     OR current_setting('transaction_read_only') <> 'off'
     OR current_setting('transaction_isolation') <> 'read committed'
     OR current_setting('session_replication_role') <> 'origin' THEN
    RAISE EXCEPTION 'Expected writable PostgreSQL 16 development intern_system, READ COMMITTED, origin triggers';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_event_trigger WHERE evtenabled <> 'D') THEN
    RAISE EXCEPTION 'Unreviewed DDL event triggers';
  END IF;
  -- Same maintenance lock as the model-driven initializer; fail rather than
  -- overlap schema initialization. This does not start initialization itself.
  IF NOT pg_try_advisory_xact_lock(624061016) THEN
    RAISE EXCEPTION 'Another schema maintenance transaction is active';
  END IF;
  IF EXISTS (
    SELECT 1 FROM pg_class c WHERE c.relnamespace = 'public'::regnamespace
      AND c.relkind IN ('r','p','f')
      AND (c.relkind <> 'r' OR c.relrowsecurity OR c.relforcerowsecurity
        OR c.relispartition OR c.relhassubclass)
  ) OR EXISTS (
    SELECT 1 FROM pg_inherits i JOIN pg_class c ON c.oid = i.inhrelid
    WHERE c.relnamespace = 'public'::regnamespace
  ) THEN
    RAISE EXCEPTION 'Unreviewed partitions, inheritance, foreign tables, or row security';
  END IF;

  -- A deterministic table lock order excludes concurrent DML/DDL while keeping
  -- ordinary reads available. Timeout aborts; no retry or partial deletion.
  SELECT string_agg(format('public.%I', relname), ', ' ORDER BY relname)
    INTO lock_list FROM pg_class
    WHERE relnamespace = 'public'::regnamespace AND relkind = 'r';
  IF lock_list IS NULL THEN RAISE EXCEPTION 'Missing application schema'; END IF;
  EXECUTE 'LOCK TABLE ' || lock_list || ' IN SHARE ROW EXCLUSIVE MODE';
  SET CONSTRAINTS ALL IMMEDIATE;

  CREATE TEMP TABLE _fitm_tables (
    relid oid PRIMARY KEY, name text UNIQUE NOT NULL,
    keys text[] NOT NULL, key_sql text NOT NULL, deletable boolean NOT NULL
  ) ON COMMIT DROP;
  CREATE TEMP TABLE _fitm_expected_fk (
    child text, child_cols text[], parent text, parent_cols text[]
  ) ON COMMIT DROP;
  CREATE TEMP TABLE _fitm_fk ON COMMIT DROP AS
    SELECT c.oid, c.conrelid AS child, c.confrelid AS parent,
      c.convalidated, c.confmatchtype,
      ARRAY(SELECT a.attname::text FROM unnest(c.conkey) WITH ORDINALITY k(num, ord)
        JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.num ORDER BY k.ord) AS child_cols,
      ARRAY(SELECT a.attname::text FROM unnest(c.confkey) WITH ORDINALITY k(num, ord)
        JOIN pg_attribute a ON a.attrelid = c.confrelid AND a.attnum = k.num ORDER BY k.ord) AS parent_cols,
      pg_get_constraintdef(c.oid) AS definition
    FROM pg_constraint c
    WHERE c.contype = 'f' AND (c.conrelid IN (
      SELECT oid FROM pg_class WHERE relnamespace = 'public'::regnamespace
    ) OR c.confrelid IN (
      SELECT oid FROM pg_class WHERE relnamespace = 'public'::regnamespace
    ));

  -- BEGIN SOURCE-DERIVED CONTRACTS (filled from the reviewed source, not DB data)
  INSERT INTO _fitm_expected_fk VALUES
    ('admin_audit_logs', ARRAY['actor_id'], 'super_admins', ARRAY['id']),
    ('company_access_tokens', ARRAY['company_id'], 'companies', ARRAY['id']),
    ('company_access_tokens', ARRAY['job_submission_id'], 'job_submissions', ARRAY['id']),
    ('company_evaluations', ARRAY['mentor_id'], 'mentors', ARRAY['id']),
    ('company_evaluations', ARRAY['student_id'], 'students', ARRAY['id']),
    ('company_response_history', ARRAY['company_response_id'], 'company_responses', ARRAY['id']),
    ('company_response_history', ARRAY['cooperation_document_id'], 'coop_documents', ARRAY['id']),
    ('company_response_history', ARRAY['cooperation_document_id', 'cooperation_version'], 'coop_document_revisions', ARRAY['coop_document_id', 'version']),
    ('company_response_history', ARRAY['department_staff_id'], 'department_staffs', ARRAY['id']),
    ('company_responses', ARRAY['coop_request_id'], 'coop_requests', ARRAY['id']),
    ('company_responses', ARRAY['cooperation_document_id'], 'coop_documents', ARRAY['id']),
    ('company_responses', ARRAY['cooperation_document_id', 'cooperation_version'], 'coop_document_revisions', ARRAY['coop_document_id', 'version']),
    ('company_responses', ARRAY['department_staff_id'], 'department_staffs', ARRAY['id']),
    ('coop_activities', ARRAY['created_by'], 'department_staffs', ARRAY['id']),
    ('coop_activities', ARRAY['updated_by'], 'department_staffs', ARRAY['id']),
    ('coop_activity_history', ARRAY['activity_id'], 'coop_activities', ARRAY['id']),
    ('coop_activity_history', ARRAY['staff_id'], 'department_staffs', ARRAY['id']),
    ('coop_document_revisions', ARRAY['coop_document_id'], 'coop_documents', ARRAY['id']),
    ('coop_document_revisions', ARRAY['department_staff_id'], 'department_staffs', ARRAY['id']),
    ('coop_documents', ARRAY['coop_request_id'], 'coop_requests', ARRAY['id']),
    ('coop_documents', ARRAY['created_by'], 'department_staffs', ARRAY['id']),
    ('coop_documents', ARRAY['updated_by'], 'department_staffs', ARRAY['id']),
    ('coop_prerequisite_catalog_courses', ARRAY['program'], 'coop_prerequisite_catalog_programs', ARRAY['program']),
    ('coop_prerequisite_catalog_courses', ARRAY['updated_by'], 'department_staffs', ARRAY['id']),
    ('coop_prerequisite_catalog_grants', ARRAY['department_staff_id'], 'department_staffs', ARRAY['id']),
    ('coop_prerequisite_catalog_grants', ARRAY['program'], 'coop_prerequisite_catalog_programs', ARRAY['program']),
    ('coop_project_advisor_requests', ARRAY['academic_period_id'], 'coop_academic_periods', ARRAY['id']),
    ('coop_project_advisor_requests', ARRAY['requested_advisor_teacher_id'], 'teachers', ARRAY['id']),
    ('coop_project_advisor_requests', ARRAY['student_id'], 'students', ARRAY['id']),
    ('coop_project_links', ARRAY['student_id'], 'students', ARRAY['id']),
    ('coop_projects', ARRAY['student_id'], 'students', ARRAY['id']),
    ('coop_request_academic_history', ARRAY['actor_student_id'], 'students', ARRAY['id']),
    ('coop_request_academic_history', ARRAY['coop_request_id'], 'coop_requests', ARRAY['id']),
    ('coop_request_academic_history', ARRAY['prerequisite_course_id'], 'coop_request_prerequisite_courses', ARRAY['id']),
    ('coop_request_academic_states', ARRAY['coop_request_id'], 'coop_requests', ARRAY['id']),
    ('coop_request_delivery_methods', ARRAY['coop_request_id'], 'coop_requests', ARRAY['id']),
    ('coop_request_prerequisite_courses', ARRAY['coop_request_id'], 'coop_requests', ARRAY['id']),
    ('coop_request_reviews', ARRAY['coop_request_id'], 'coop_requests', ARRAY['id']),
    ('coop_request_reviews', ARRAY['department_staff_id'], 'department_staffs', ARRAY['id']),
    ('coop_request_reviews', ARRAY['student_id'], 'students', ARRAY['id']),
    ('coop_request_reviews', ARRAY['teacher_id'], 'teachers', ARRAY['id']),
    ('coop_requests', ARRAY['academic_period_id'], 'coop_academic_periods', ARRAY['id']),
    ('coop_requests', ARRAY['company_id'], 'companies', ARRAY['id']),
    ('coop_requests', ARRAY['job_posting_id'], 'job_postings', ARRAY['id']),
    ('coop_requests', ARRAY['student_id'], 'students', ARRAY['id']),
    ('coop_topic_documents', ARRAY['student_id'], 'students', ARRAY['id']),
    ('coop_topic_exam_committee_members', ARRAY['exam_id'], 'coop_topic_exams', ARRAY['id']),
    ('coop_topic_exam_committee_members', ARRAY['teacher_id'], 'teachers', ARRAY['id']),
    ('coop_topic_exam_history', ARRAY['exam_id'], 'coop_topic_exams', ARRAY['id']),
    ('coop_topic_exams', ARRAY['project_id'], 'coop_projects', ARRAY['id']),
    ('coop_topic_exams', ARRAY['student_id'], 'students', ARRAY['id']),
    ('google_identities', ARRAY['staff_id'], 'department_staffs', ARRAY['id']),
    ('google_identities', ARRAY['student_id'], 'students', ARRAY['id']),
    ('google_identities', ARRAY['teacher_id'], 'teachers', ARRAY['id']),
    ('internship_daily_logs', ARRAY['student_id'], 'students', ARRAY['id']),
    ('internship_review_tokens', ARRAY['mentor_id'], 'mentors', ARRAY['id']),
    ('internship_review_tokens', ARRAY['student_id'], 'students', ARRAY['id']),
    ('internship_week_events', ARRAY['mentor_id'], 'mentors', ARRAY['id']),
    ('internship_week_events', ARRAY['week_id'], 'internship_weeks', ARRAY['id']),
    ('internship_weeks', ARRAY['mentor_id'], 'mentors', ARRAY['id']),
    ('internship_weeks', ARRAY['student_id'], 'students', ARRAY['id']),
    ('job_posting_reviews', ARRAY['department_staff_id'], 'department_staffs', ARRAY['id']),
    ('job_posting_reviews', ARRAY['job_posting_id'], 'job_postings', ARRAY['id']),
    ('job_posting_work_modes', ARRAY['job_posting_id'], 'job_postings', ARRAY['id']),
    ('job_postings', ARRAY['company_id'], 'companies', ARRAY['id']),
    ('job_postings', ARRAY['submission_id'], 'job_submissions', ARRAY['id']),
    ('job_submissions', ARRAY['company_id'], 'companies', ARRAY['id']),
    ('mentor_tokens', ARRAY['mentor_id'], 'mentors', ARRAY['id']),
    ('mentors', ARRAY['student_id'], 'students', ARRAY['id']),
    ('student_addresses', ARRAY['student_id'], 'students', ARRAY['id']),
    ('student_close_friends', ARRAY['student_id'], 'students', ARRAY['id']),
    ('student_education_records', ARRAY['student_id'], 'students', ARRAY['id']),
    ('student_files', ARRAY['student_id'], 'students', ARRAY['id']),
    ('student_files', ARRAY['supersedes_file_id', 'student_id'], 'student_files', ARRAY['id', 'student_id']),
    ('student_profiles', ARRAY['student_id'], 'students', ARRAY['id']),
    ('student_skills', ARRAY['student_id'], 'students', ARRAY['id']),
    ('student_training_records', ARRAY['student_id'], 'students', ARRAY['id']),
    ('students', ARRAY['advisor_teacher_id'], 'teachers', ARRAY['id']),
    ('students', ARRAY['coop_advisor_teacher_id'], 'teachers', ARRAY['id']),
    ('super_admins', ARRAY['teacher_id'], 'teachers', ARRAY['id']),
    ('supervision_appointments', ARRAY['mentor_id'], 'mentors', ARRAY['id']),
    ('supervision_appointments', ARRAY['mentor_id', 'student_id'], 'mentors', ARRAY['id', 'student_id']),
    ('supervision_appointments', ARRAY['request_id'], 'coop_requests', ARRAY['id']),
    ('supervision_appointments', ARRAY['request_id', 'student_id'], 'coop_requests', ARRAY['id', 'student_id']),
    ('supervision_appointments', ARRAY['student_id'], 'students', ARRAY['id']),
    ('supervision_appointments', ARRAY['teacher_id'], 'teachers', ARRAY['id']),
    ('supervision_events', ARRAY['appointment_id'], 'supervision_appointments', ARRAY['id']),
    ('supervision_events', ARRAY['teacher_id'], 'teachers', ARRAY['id']),
    ('supervision_images', ARRAY['appointment_id'], 'supervision_appointments', ARRAY['id']),
    ('supervision_result_revisions', ARRAY['actor_id'], 'teachers', ARRAY['id']),
    ('supervision_result_revisions', ARRAY['result_id'], 'supervision_results', ARRAY['id']),
    ('supervision_results', ARRAY['appointment_id'], 'supervision_appointments', ARRAY['id']),
    ('supervision_results', ARRAY['author_id'], 'teachers', ARRAY['id']),
    ('supervision_results', ARRAY['image_1_id', 'appointment_id'], 'supervision_images', ARRAY['id', 'appointment_id']),
    ('supervision_results', ARRAY['image_2_id', 'appointment_id'], 'supervision_images', ARRAY['id', 'appointment_id']),
    ('supervision_tokens', ARRAY['appointment_id'], 'supervision_appointments', ARRAY['id']),
    ('system_settings', ARRAY['updated_by'], 'super_admins', ARRAY['id']);

  CREATE TEMP TABLE _fitm_expected_tables (
    name text PRIMARY KEY, keys text[] NOT NULL DEFAULT ARRAY['id']
  ) ON COMMIT DROP;
  INSERT INTO _fitm_expected_tables (name) VALUES
    ('admin_account_controls'),
    ('admin_audit_logs'),
    ('companies'),
    ('company_access_tokens'),
    ('company_evaluations'),
    ('company_response_history'),
    ('company_responses'),
    ('coop_academic_periods'),
    ('coop_activities'),
    ('coop_activity_history'),
    ('coop_document_revisions'),
    ('coop_documents'),
    ('coop_prerequisite_catalog_courses'),
    ('coop_prerequisite_catalog_grants'),
    ('coop_prerequisite_catalog_programs'),
    ('coop_project_advisor_requests'),
    ('coop_project_links'),
    ('coop_projects'),
    ('coop_request_academic_history'),
    ('coop_request_academic_states'),
    ('coop_request_delivery_methods'),
    ('coop_request_prerequisite_courses'),
    ('coop_request_reviews'),
    ('coop_requests'),
    ('coop_topic_documents'),
    ('coop_topic_exam_committee_members'),
    ('coop_topic_exam_history'),
    ('coop_topic_exams'),
    ('department_staffs'),
    ('google_auth_requests'),
    ('google_identities'),
    ('internship_daily_logs'),
    ('internship_review_tokens'),
    ('internship_week_events'),
    ('internship_weeks'),
    ('job_posting_reviews'),
    ('job_posting_work_modes'),
    ('job_postings'),
    ('job_submissions'),
    ('mentor_tokens'),
    ('mentors'),
    ('student_addresses'),
    ('student_close_friends'),
    ('student_education_records'),
    ('student_files'),
    ('student_profiles'),
    ('student_skills'),
    ('student_training_records'),
    ('students'),
    ('super_admins'),
    ('supervision_appointments'),
    ('supervision_events'),
    ('supervision_images'),
    ('supervision_result_revisions'),
    ('supervision_results'),
    ('supervision_tokens'),
    ('system_settings'),
    ('teachers');
  -- Reviewed exceptions to the id primary key in current model definitions.
  UPDATE _fitm_expected_tables SET keys = ARRAY['actor_type','actor_id'] WHERE name = 'admin_account_controls';
  UPDATE _fitm_expected_tables SET keys = ARRAY['student_id','category'] WHERE name = 'coop_project_links';
  UPDATE _fitm_expected_tables SET keys = ARRAY['program'] WHERE name = 'coop_prerequisite_catalog_programs';
  UPDATE _fitm_expected_tables SET keys = ARRAY['key'] WHERE name = 'system_settings';
  UPDATE _fitm_expected_tables SET keys = ARRAY['coop_request_id'] WHERE name = 'coop_request_academic_states';
  phase := 'current model table inventory preflight';
  IF EXISTS (SELECT 1 FROM _fitm_expected_tables e WHERE NOT EXISTS (
      SELECT 1 FROM pg_class c WHERE c.relnamespace = 'public'::regnamespace
        AND c.relkind = 'r' AND c.relname = e.name
    )) OR EXISTS (SELECT 1 FROM pg_class c
      WHERE c.relnamespace = 'public'::regnamespace AND c.relkind = 'r'
        AND NOT EXISTS (SELECT 1 FROM _fitm_expected_tables e WHERE e.name = c.relname)) THEN
    RAISE EXCEPTION 'Current model table inventory differs; review unknown/missing tables';
  END IF;

  CREATE TEMP TABLE _fitm_expected_bodies (name text PRIMARY KEY, body text) ON COMMIT DROP;
  INSERT INTO _fitm_expected_bodies VALUES
    ('fitm_company_response_history_immutable', $original$
      BEGIN RAISE EXCEPTION 'Company response history is immutable'; END; $original$),
    ('internship_log_guard', $original$
      DECLARE owner_id uuid; day date;
      BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Internship logs cannot be deleted'; END IF;
        owner_id := NEW.student_id; day := NEW.log_date;
        IF TG_OP='UPDATE' AND (NEW.student_id<>OLD.student_id OR NEW.log_date<>OLD.log_date) THEN RAISE EXCEPTION 'Log identity is immutable'; END IF;
        IF EXISTS(SELECT 1 FROM internship_weeks WHERE student_id=owner_id AND day BETWEEN week_start AND week_end AND status IN ('submitted','reviewed')) THEN RAISE EXCEPTION 'Submitted logs are frozen'; END IF;
        RETURN NEW;
      END $original$),
    ('internship_history_guard', $original$ BEGIN RAISE EXCEPTION 'Internship history is immutable'; END $original$),
    ('internship_week_guard', $original$ BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Weekly submissions cannot be deleted'; END IF;
        IF NEW.student_id<>OLD.student_id OR NEW.week_start<>OLD.week_start OR NEW.week_end<>OLD.week_end OR NEW.version<>OLD.version+1 THEN RAISE EXCEPTION 'Invalid weekly identity/version'; END IF;
        IF NOT ((OLD.status='submitted' AND NEW.status IN ('reviewed','revision_requested') AND NEW.snapshot=OLD.snapshot AND NEW.mentor_id=OLD.mentor_id AND NEW.submitted_at=OLD.submitted_at) OR (OLD.status='revision_requested' AND NEW.status='submitted')) THEN RAISE EXCEPTION 'Invalid weekly transition'; END IF;
        RETURN NEW;
      END $original$),
    ('supervision_history_guard', $original$
      BEGIN RAISE EXCEPTION 'Supervision history is immutable'; END $original$),
    ('supervision_appointment_guard', $original$
      BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Supervision appointment history is protected'; END IF;
        IF (NEW.id,NEW.student_id,NEW.request_id,NEW.teacher_id,NEW.mentor_id,NEW.visit_number,NEW.created_at) IS DISTINCT FROM (OLD.id,OLD.student_id,OLD.request_id,OLD.teacher_id,OLD.mentor_id,OLD.visit_number,OLD.created_at) OR NEW.version<>OLD.version+1 THEN RAISE EXCEPTION 'Invalid supervision identity/version'; END IF;
        IF NEW.status='confirmed' AND (OLD.status<>'pending_confirmation' OR NEW.scheduled_at<>OLD.scheduled_at OR NEW.snapshot<>OLD.snapshot OR NEW.notes<>OLD.notes) THEN RAISE EXCEPTION 'Invalid supervision confirmation'; END IF;
        RETURN NEW;
      END $original$),
    ('supervision_result_guard', $original$
      DECLARE appointment supervision_appointments;
      BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Supervision result history is protected'; END IF;
        SELECT * INTO appointment FROM supervision_appointments WHERE id=NEW.appointment_id FOR UPDATE;
        IF appointment.status<>'confirmed' OR appointment.version<>NEW.appointment_version OR appointment.teacher_id<>NEW.author_id OR NEW.snapshot->'appointment' IS DISTINCT FROM to_jsonb(appointment) THEN RAISE EXCEPTION 'Invalid result appointment identity'; END IF;
        IF TG_OP='UPDATE' THEN
          IF OLD.status='completed' OR (NEW.id,NEW.appointment_id,NEW.appointment_version,NEW.author_id,NEW.snapshot,NEW.created_at) IS DISTINCT FROM (OLD.id,OLD.appointment_id,OLD.appointment_version,OLD.author_id,OLD.snapshot,OLD.created_at) OR NEW.version<>OLD.version+1 THEN RAISE EXCEPTION 'Invalid result identity/version or completed result'; END IF;
        ELSIF NEW.version<>1 THEN RAISE EXCEPTION 'Invalid initial result version'; END IF;
        RETURN NEW;
      END $original$),
    ('coop_academic_immutable', immutable_body);

  CREATE TEMP TABLE _fitm_expected_guards (table_name text, trigger_name text, function_name text, trigger_type integer) ON COMMIT DROP;
  INSERT INTO _fitm_expected_guards VALUES
    ('company_response_history', 'company_response_history_immutable', 'fitm_company_response_history_immutable', 27),
    ('internship_daily_logs', 'internship_log_freeze', 'internship_log_guard', 31),
    ('internship_weeks', 'internship_week_transition', 'internship_week_guard', 27),
    ('internship_week_events', 'internship_history_immutable', 'internship_history_guard', 27),
    ('supervision_events', 'supervision_history_immutable', 'supervision_history_guard', 27),
    ('supervision_appointments', 'supervision_appointment_transition', 'supervision_appointment_guard', 27),
    ('supervision_result_revisions', 'supervision_result_history_immutable', 'supervision_history_guard', 27),
    ('supervision_images', 'supervision_images_immutable', 'supervision_history_guard', 27),
    ('supervision_results', 'supervision_result_transition', 'supervision_result_guard', 31),
    ('coop_request_prerequisite_courses', 'coop_academic_snapshot_immutable', 'coop_academic_immutable', 27),
    ('coop_request_academic_history', 'coop_academic_history_immutable', 'coop_academic_immutable', 27);
  -- END SOURCE-DERIVED CONTRACTS

  phase := 'schema and FK preflight';
  INSERT INTO _fitm_tables (relid, name, keys, key_sql, deletable)
  SELECT t.oid, t.relname,
    array_agg(a.attname::text ORDER BY k.ord),
    'jsonb_build_object(' || string_agg(format('%L, %%1$I.%I', a.attname, a.attname), ', ' ORDER BY k.ord) || ')',
    t.relname = ANY (ARRAY[
      'students','student_profiles','student_addresses','student_close_friends',
      'student_education_records','student_training_records','student_skills','student_files',
      'coop_projects','coop_project_links','coop_project_advisor_requests','coop_requests',
      'coop_request_reviews','coop_request_delivery_methods','coop_request_prerequisite_courses',
      'coop_request_academic_states','coop_request_academic_history','coop_documents',
      'coop_document_revisions','company_responses','company_response_history',
      'coop_topic_documents','coop_topic_exams','coop_topic_exam_committee_members',
      'coop_topic_exam_history','mentors','mentor_tokens','company_evaluations',
      'internship_daily_logs','internship_weeks','internship_week_events','internship_review_tokens',
      'supervision_appointments','supervision_events','supervision_images','supervision_results',
      'supervision_result_revisions','supervision_tokens','google_identities','admin_account_controls'
    ])
  FROM pg_class t JOIN pg_constraint p ON p.conrelid = t.oid AND p.contype = 'p'
  CROSS JOIN LATERAL unnest(p.conkey) WITH ORDINALITY k(num, ord)
  JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = k.num
  WHERE t.relnamespace = 'public'::regnamespace AND t.relkind = 'r'
  GROUP BY t.oid, t.relname;
  IF EXISTS (SELECT 1 FROM _fitm_tables t JOIN _fitm_expected_tables e ON e.name = t.name
      WHERE cardinality(t.keys) <> cardinality(e.keys) OR NOT t.keys @> e.keys) THEN
    RAISE EXCEPTION 'Source/database primary-key drift';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_class t WHERE t.relnamespace = 'public'::regnamespace
      AND t.relkind = 'r' AND NOT EXISTS (SELECT 1 FROM _fitm_tables x WHERE x.relid = t.oid))
    OR EXISTS (SELECT 1 FROM _fitm_fk f WHERE NOT f.convalidated OR f.confmatchtype <> 's'
      OR NOT EXISTS (SELECT 1 FROM _fitm_tables t WHERE t.relid = f.child)
      OR NOT EXISTS (SELECT 1 FROM _fitm_tables t WHERE t.relid = f.parent))
    OR EXISTS (SELECT 1 FROM pg_rewrite r JOIN _fitm_tables t ON t.relid = r.ev_class)
    OR EXISTS (SELECT 1 FROM pg_trigger g JOIN _fitm_tables t ON t.relid = g.tgrelid
      WHERE g.tgenabled <> 'O') THEN
    RAISE EXCEPTION 'PK required; unvalidated/cross-schema FK, rule, or non-origin/disabled trigger';
  END IF;
  -- Check both directions: absent ownership FKs could leave orphaned records;
  -- additional FKs could expand the deletion scope into an unreviewed relation.
  IF EXISTS (
    SELECT 1 FROM _fitm_expected_fk e WHERE NOT EXISTS (
      SELECT 1 FROM _fitm_fk f JOIN _fitm_tables c ON c.relid = f.child
      JOIN _fitm_tables p ON p.relid = f.parent
      WHERE c.name = e.child AND p.name = e.parent
        AND f.child_cols = e.child_cols AND f.parent_cols = e.parent_cols
    )
  ) OR EXISTS (
    SELECT 1 FROM _fitm_fk f JOIN _fitm_tables c ON c.relid = f.child
    JOIN _fitm_tables p ON p.relid = f.parent WHERE NOT EXISTS (
      SELECT 1 FROM _fitm_expected_fk e WHERE c.name = e.child AND p.name = e.parent
        AND f.child_cols = e.child_cols AND f.parent_cols = e.parent_cols
    )
  ) THEN RAISE EXCEPTION 'Source/database foreign-key drift; review before any deletion'; END IF;

  phase := 'exactly two Student accounts preflight';
  SELECT count(*) INTO actual_count FROM public.students;
  IF actual_count <> 2 THEN RAISE EXCEPTION 'Exactly two Students required'; END IF;
  -- AccountControl has no polymorphic FK: its reviewed composite key is needed
  -- for the explicit typed-owner predicate below.
  IF NOT EXISTS (SELECT 1 FROM _fitm_tables WHERE name = 'students' AND keys = ARRAY['id'])
    OR NOT EXISTS (SELECT 1 FROM _fitm_tables WHERE name = 'admin_account_controls'
      AND cardinality(keys) = 2 AND keys @> ARRAY['actor_type','actor_id']) THEN
    RAISE EXCEPTION 'Account primary-key drift';
  END IF;
  phase := 'protected Actor preflight';
  IF EXISTS (SELECT 1 FROM public.students s WHERE s.id IN (
    SELECT id FROM public.teachers UNION ALL SELECT id FROM public.department_staffs
    UNION ALL SELECT id FROM public.super_admins
  )) OR EXISTS (
    SELECT 1 FROM public.google_identities g JOIN public.students s ON s.id = g.student_id
    WHERE g.actor_type <> 'student' OR g.teacher_id IS NOT NULL OR g.staff_id IS NOT NULL
      OR EXISTS (SELECT 1 FROM public.google_identities other
        WHERE other.subject = g.subject AND other.actor_type <> 'student')
  ) THEN RAISE EXCEPTION 'Shared protected Actor/Google identity'; END IF;

  SELECT jsonb_build_object('teachers', (SELECT count(*) FROM public.teachers),
    'department_heads', (SELECT count(*) FROM public.teachers WHERE is_department_head),
    'department_staffs', (SELECT count(*) FROM public.department_staffs),
    'super_admins', (SELECT count(*) FROM public.super_admins),
    'companies', (SELECT count(*) FROM public.companies)) INTO before_personnel;
  RAISE NOTICE 'Protected counts BEFORE: %', before_personnel;

  CREATE TEMP TABLE _fitm_rows (
    relid oid, key jsonb, digest bytea NOT NULL,
    selected boolean NOT NULL DEFAULT false, delete_order integer,
    removed boolean NOT NULL DEFAULT false, PRIMARY KEY (relid, key)
  ) ON COMMIT DROP;
  CREATE TEMP TABLE _fitm_edges (
    parent oid, parent_key jsonb, child oid, child_key jsonb,
    PRIMARY KEY (parent, parent_key, child, child_key)
  ) ON COMMIT DROP;
  CREATE INDEX ON _fitm_edges (child, child_key);
  CREATE TEMP TABLE _fitm_active (relid oid, key jsonb) ON COMMIT DROP;
  INSERT INTO _fitm_active VALUES (NULL, NULL);
  CREATE TEMP TABLE _fitm_after (relid oid, key jsonb, digest bytea,
    PRIMARY KEY (relid, key)) ON COMMIT DROP;
  CREATE TEMP TABLE _fitm_triggers ON COMMIT DROP AS
    SELECT g.oid, to_jsonb(g) AS metadata, pg_get_triggerdef(g.oid) AS definition
    FROM pg_trigger g JOIN _fitm_tables t ON t.relid = g.tgrelid;
  CREATE TEMP TABLE _fitm_original_functions (
    oid oid PRIMARY KEY, definition text, body text, metadata jsonb
  ) ON COMMIT DROP;

  phase := 'row inventory and dependency graph';
  FOR item IN SELECT * FROM _fitm_tables ORDER BY name LOOP
    EXECUTE format('SELECT count(*) FROM public.%I', item.name) INTO actual_count;
    IF actual_count > 100000 THEN RAISE EXCEPTION 'Development row limit'; END IF;
    EXECUTE format('INSERT INTO pg_temp._fitm_rows (relid, key, digest)
      SELECT $1, %s, sha256(convert_to(to_jsonb(t)::text, ''UTF8'')) FROM public.%I t',
      format(item.key_sql, 't'), item.name) USING item.relid;
  END LOOP;
  IF (SELECT count(*) FROM _fitm_rows) > 200000 THEN RAISE EXCEPTION 'Development total row limit'; END IF;

  FOR link IN SELECT f.*, c.name AS child_name, p.name AS parent_name,
      c.key_sql AS child_key_sql, p.key_sql AS parent_key_sql
    FROM _fitm_fk f JOIN _fitm_tables c ON c.relid = f.child
    JOIN _fitm_tables p ON p.relid = f.parent ORDER BY f.oid LOOP
    SELECT string_agg(format('c.%I = p.%I', k.c, k.p), ' AND ' ORDER BY k.ord),
      string_agg(format('c.%I IS NOT NULL', k.c), ' AND ' ORDER BY k.ord)
      INTO join_sql, nonnull_sql
      FROM unnest(link.child_cols, link.parent_cols) WITH ORDINALITY k(c, p, ord);
    EXECUTE format('SELECT EXISTS (SELECT 1 FROM public.%I c WHERE %s
      AND NOT EXISTS (SELECT 1 FROM public.%I p WHERE %s))',
      link.child_name, nonnull_sql, link.parent_name, join_sql) INTO orphaned;
    IF orphaned THEN RAISE EXCEPTION 'Existing dangling FK'; END IF;
    child_key := format(link.child_key_sql, 'c');
    parent_key := format(link.parent_key_sql, 'p');
    EXECUTE format('INSERT INTO pg_temp._fitm_edges
      SELECT $1, %s, $2, %s FROM public.%I c JOIN public.%I p ON %s
      ON CONFLICT DO NOTHING', parent_key, child_key, link.child_name, link.parent_name, join_sql)
      USING link.parent, link.child;
  END LOOP;

  -- Only the two locked Students and their typed AccountControl records are
  -- roots. Never follow a student's FK UPWARD to personnel or Company parents.
  UPDATE _fitm_rows SET selected = true WHERE relid = 'public.students'::regclass;
  UPDATE _fitm_rows r SET selected = true
    FROM public.admin_account_controls c JOIN public.students s ON s.id = c.actor_id
    WHERE c.actor_type = 'student' AND r.relid = 'public.admin_account_controls'::regclass
      AND r.key = jsonb_build_object('actor_type', c.actor_type, 'actor_id', c.actor_id);
  LOOP
    UPDATE _fitm_rows c SET selected = true FROM _fitm_edges e JOIN _fitm_rows p
      ON p.relid = e.parent AND p.key = e.parent_key AND p.selected
      WHERE c.relid = e.child AND c.key = e.child_key AND NOT c.selected;
    GET DIAGNOSTICS changed = ROW_COUNT;
    EXIT WHEN changed = 0;
  END LOOP;
  IF EXISTS (SELECT 1 FROM _fitm_rows r JOIN _fitm_tables t ON t.relid = r.relid
      WHERE r.selected AND NOT t.deletable)
    OR (SELECT count(*) FROM _fitm_rows WHERE selected) > 10000 THEN
    RAISE EXCEPTION 'Protected dependency or deletion plan limit';
  END IF;
  -- Every row with a direct Student FK must agree with the target set, including
  -- actor_student_id. This also protects mixed ownership under indirect paths.
  IF EXISTS (SELECT 1 FROM _fitm_edges e JOIN _fitm_rows c
      ON c.relid = e.child AND c.key = e.child_key AND c.selected
    JOIN _fitm_rows p ON p.relid = e.parent AND p.key = e.parent_key
    WHERE e.parent = 'public.students'::regclass AND NOT p.selected) THEN
    RAISE EXCEPTION 'Conflicting Student ownership';
  END IF;

  phase := 'complete child-first deletion plan';
  LOOP
    SELECT r.relid, r.key INTO node FROM _fitm_rows r
      WHERE r.selected AND r.delete_order IS NULL AND NOT EXISTS (
        SELECT 1 FROM _fitm_edges e JOIN _fitm_rows c
          ON c.relid = e.child AND c.key = e.child_key AND c.selected AND c.delete_order IS NULL
        WHERE e.parent = r.relid AND e.parent_key = r.key
      ) ORDER BY r.relid, r.key LIMIT 1;
    EXIT WHEN NOT FOUND;
    next_order := next_order + 1;
    UPDATE _fitm_rows SET delete_order = next_order WHERE relid = node.relid AND key = node.key;
  END LOOP;
  IF EXISTS (SELECT 1 FROM _fitm_rows WHERE selected AND delete_order IS NULL) THEN
    RAISE EXCEPTION 'Dependency cycle: no FK is disabled or deferred to bypass it';
  END IF;

  phase := 'delete-trigger preflight';
  -- Only exact, reviewed BEFORE ROW guard definitions may receive an exception.
  -- INSERT/UPDATE-only guards, Admin Audit guards and global guards stay intact.
  FOR item IN SELECT g.oid, g.tgrelid, g.tgname, g.tgtype, g.tgenabled,
      g.tgqual, g.tgnargs, g.tgconstraint, p.oid AS function_oid, p.proname,
      p.prosrc, p.prosecdef, l.lanname, n.nspname, t.name AS table_name
    FROM pg_trigger g JOIN _fitm_tables t ON t.relid = g.tgrelid
    JOIN pg_proc p ON p.oid = g.tgfoid JOIN pg_namespace n ON n.oid = p.pronamespace
    JOIN pg_language l ON l.oid = p.prolang
    WHERE NOT g.tgisinternal AND (g.tgtype & 8) <> 0
      AND EXISTS (SELECT 1 FROM _fitm_rows r WHERE r.relid = t.relid AND r.selected)
    ORDER BY g.oid LOOP
    IF NOT EXISTS (SELECT 1 FROM _fitm_expected_guards e
      WHERE e.table_name = item.table_name AND e.trigger_name = item.tgname
        AND e.function_name = item.proname AND e.trigger_type = item.tgtype)
      OR NOT EXISTS (SELECT 1 FROM _fitm_expected_bodies b
        WHERE b.name = item.proname AND btrim(b.body) = btrim(item.prosrc))
      OR item.tgenabled <> 'O' OR item.tgqual IS NOT NULL OR item.tgnargs <> 0
      OR item.tgconstraint <> 0 OR item.prosecdef OR item.lanname <> 'plpgsql'
      OR item.nspname <> 'public' THEN
      RAISE EXCEPTION 'Unknown or changed DELETE trigger/function';
    END IF;
    INSERT INTO _fitm_original_functions
      SELECT p.oid, pg_get_functiondef(p.oid), p.prosrc, to_jsonb(p)
      FROM pg_proc p WHERE p.oid = item.function_oid ON CONFLICT DO NOTHING;
  END LOOP;
  -- Missing required guards are drift too, even when this plan has zero rows in
  -- one guarded table. Do not silently execute against weakened protections.
  phase := 'required immutable guards preflight';
  IF EXISTS (SELECT 1 FROM _fitm_expected_guards e WHERE NOT EXISTS (
    SELECT 1 FROM pg_trigger g JOIN _fitm_tables t ON t.relid = g.tgrelid
    JOIN pg_proc p ON p.oid = g.tgfoid JOIN pg_namespace n ON n.oid = p.pronamespace
    JOIN _fitm_expected_bodies b ON b.name = p.proname
    JOIN pg_language l ON l.oid = p.prolang
    WHERE t.name = e.table_name AND g.tgname = e.trigger_name
      AND g.tgtype = e.trigger_type AND g.tgenabled = 'O'
      AND NOT g.tgisinternal AND g.tgqual IS NULL AND g.tgnargs = 0
      AND g.tgconstraint = 0 AND n.nspname = 'public'
      AND NOT p.prosecdef AND l.lanname = 'plpgsql'
      AND p.proname = e.function_name AND btrim(p.prosrc) = btrim(b.body)
  )) THEN RAISE EXCEPTION 'Required immutable/delete guard missing or changed'; END IF;

  FOR item IN SELECT t.name, count(*) AS planned FROM _fitm_rows r
    JOIN _fitm_tables t ON t.relid = r.relid WHERE r.selected GROUP BY t.name ORDER BY t.name LOOP
    RAISE NOTICE 'Planned DELETE %: % rows', item.name, item.planned;
  END LOOP;

  phase := 'transaction-scoped guard exceptions';
  FOR original IN SELECT * FROM _fitm_original_functions ORDER BY oid LOOP
    -- Preserve the original DECLARE/BEGIN block as a nested block. Non-target
    -- operations fall through to its original checks, never RETURN unguarded.
    wrapped_body := format($wrapper$
BEGIN
  IF TG_OP = 'DELETE' AND TG_TABLE_SCHEMA = 'public'
     AND current_database() = 'intern_system'
     AND pg_backend_pid() = %s AND txid_current() = %L::bigint
     AND current_user = %L AND session_user = %L AND pg_trigger_depth() = 1 THEN
    IF EXISTS (SELECT 1 FROM pg_temp._fitm_rows r
      JOIN pg_temp._fitm_tables t ON t.relid = r.relid
      JOIN pg_temp._fitm_active a ON a.relid = r.relid AND a.key = r.key
      WHERE r.relid = TG_RELID AND r.selected AND NOT r.removed AND t.deletable
        AND r.key = (SELECT jsonb_object_agg(k, to_jsonb(OLD)->k) FROM unnest(t.keys) k)
        AND r.digest = sha256(convert_to(to_jsonb(OLD)::text, 'UTF8'))) THEN
      RETURN OLD;
    END IF;
  END IF;
  %s
END;
$wrapper$, pg_backend_pid(), txid_current(), current_user, session_user,
      rtrim(original.body) || CASE WHEN right(rtrim(original.body), 1) = ';' THEN '' ELSE ';' END);
    IF position('$function$' || original.body || '$function$' IN original.definition) = 0 THEN
      RAISE EXCEPTION 'Unreviewed function DDL format';
    END IF;
    replacement := replace(original.definition, '$function$' || original.body || '$function$',
      '$function$' || wrapped_body || '$function$');
    EXECUTE replacement;
  END LOOP;

  phase := 'explicit row deletes';
  FOR node IN SELECT r.*, t.name, t.key_sql FROM _fitm_rows r
    JOIN _fitm_tables t ON t.relid = r.relid WHERE r.selected ORDER BY r.delete_order LOOP
    UPDATE _fitm_active SET relid = node.relid, key = node.key;
    EXECUTE format('DELETE FROM public.%I t WHERE %s = $1
      AND sha256(convert_to(to_jsonb(t)::text, ''UTF8'')) = $2',
      node.name, format(node.key_sql, 't')) USING node.key, node.digest;
    GET DIAGNOSTICS changed = ROW_COUNT;
    IF changed <> 1 THEN RAISE EXCEPTION 'Exact planned row deletion required'; END IF;
    UPDATE _fitm_rows SET removed = true WHERE relid = node.relid AND key = node.key;
  END LOOP;
  UPDATE _fitm_active SET relid = NULL, key = NULL;

  phase := 'restore original functions BEFORE COMMIT';
  FOR original IN SELECT * FROM _fitm_original_functions ORDER BY oid LOOP
    EXECUTE original.definition;
  END LOOP;
  IF EXISTS (SELECT 1 FROM _fitm_original_functions o LEFT JOIN pg_proc p ON p.oid = o.oid
    WHERE p.oid IS NULL OR pg_get_functiondef(p.oid) IS DISTINCT FROM o.definition
      OR to_jsonb(p) IS DISTINCT FROM o.metadata) THEN
    RAISE EXCEPTION 'Original function definition/attributes not restored';
  END IF;
  IF EXISTS (SELECT 1 FROM _fitm_triggers b FULL JOIN (
      SELECT g.oid, to_jsonb(g) AS metadata, pg_get_triggerdef(g.oid) AS definition
      FROM pg_trigger g JOIN _fitm_tables t ON t.relid = g.tgrelid
    ) a USING (oid)
    WHERE b.oid IS NULL OR a.oid IS NULL OR a.metadata IS DISTINCT FROM b.metadata
      OR a.definition IS DISTINCT FROM b.definition)
    OR EXISTS (SELECT 1 FROM _fitm_fk f LEFT JOIN pg_constraint c ON c.oid = f.oid
      WHERE c.oid IS NULL OR pg_get_constraintdef(c.oid) IS DISTINCT FROM f.definition) THEN
    RAISE EXCEPTION 'Trigger/FK definition drift during cleanup';
  END IF;

  phase := 'retained-content and personnel verification';
  FOR item IN SELECT * FROM _fitm_tables ORDER BY name LOOP
    EXECUTE format('INSERT INTO pg_temp._fitm_after SELECT $1, %s,
      sha256(convert_to(to_jsonb(t)::text, ''UTF8'')) FROM public.%I t',
      format(item.key_sql, 't'), item.name) USING item.relid;
  END LOOP;
  -- Compare EVERY retained row in EVERY public table, including personnel
  -- credential/role/status fields, protected Google mappings and AccountControl.
  -- Only digests are retained; no account data is printed or exported.
  IF EXISTS (SELECT 1 FROM (SELECT * FROM _fitm_rows WHERE NOT selected) b
    FULL JOIN _fitm_after a ON a.relid = b.relid AND a.key = b.key
    WHERE b.relid IS NULL OR a.relid IS NULL OR a.digest IS DISTINCT FROM b.digest)
    OR EXISTS (SELECT 1 FROM public.students)
    OR EXISTS (SELECT 1 FROM _fitm_rows WHERE selected AND NOT removed) THEN
    RAISE EXCEPTION 'Unexpected retained-row change, extra deletion, or target remains';
  END IF;
  SELECT jsonb_build_object('teachers', (SELECT count(*) FROM public.teachers),
    'department_heads', (SELECT count(*) FROM public.teachers WHERE is_department_head),
    'department_staffs', (SELECT count(*) FROM public.department_staffs),
    'super_admins', (SELECT count(*) FROM public.super_admins),
    'companies', (SELECT count(*) FROM public.companies)) INTO after_personnel;
  IF after_personnel IS DISTINCT FROM before_personnel THEN
    RAISE EXCEPTION 'Protected personnel/Company count mismatch';
  END IF;
  SET CONSTRAINTS ALL IMMEDIATE;
  RAISE NOTICE 'Protected counts AFTER: %', after_personnel;
  RAISE NOTICE 'Planned Students deleted: 2; retained row contents unchanged; original guards restored. Transaction still requires the final COMMIT in this file.';
EXCEPTION WHEN OTHERS THEN
  -- A failure rolls back this entire DO block, including every DELETE and every
  -- temporary function replacement. Do not echo SQLERRM/DETAIL: FK errors may
  -- contain account identifiers. The outer transaction cannot commit changes.
  RAISE EXCEPTION 'Student cleanup aborted during % (SQLSTATE %); all cleanup changes rolled back. Close the failed transaction with ROLLBACK if pgAdmin stops before COMMIT.', phase, SQLSTATE;
END;
$cleanup$;

COMMIT;
