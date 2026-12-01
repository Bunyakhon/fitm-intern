--
-- PostgreSQL database dump
--

\restrict bQZuOdza0nHTE0nWKYxL3EuNmjzQPSLySJ9Gj9bcH5NNmbVmlN7edtH3b4bogfM

-- Dumped from database version 16.15
-- Dumped by pg_dump version 16.15

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: enum_coop_request_delivery_methods_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_coop_request_delivery_methods_method AS ENUM (
    'self_submit',
    'postal',
    'email'
);


--
-- Name: enum_coop_requests_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_coop_requests_status AS ENUM (
    'submitted',
    'staff_review',
    'advisor_review',
    'department_head_review',
    'approved',
    'document_issued',
    'in_progress',
    'rejected',
    'cancelled'
);


--
-- Name: enum_mentors_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_mentors_status AS ENUM (
    'pending',
    'verified'
);


--
-- Name: enum_student_files_file_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_student_files_file_type AS ENUM (
    'coop_poster',
    'coop_project_book',
    'coop_practice_log_book',
    'resume',
    'transcript',
    'national_id_copy',
    'student_id_copy',
    'supporting_other',
    'external_profile_pdf'
);


--
-- Name: enum_students_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_students_status AS ENUM (
    'pending',
    'searching',
    'placed',
    'in_progress',
    'completed'
);


--
-- Name: enum_students_track; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_students_track AS ENUM (
    'internship',
    'co_op'
);


--
-- Name: enum_teachers_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_teachers_status AS ENUM (
    'active',
    'inactive'
);


--
-- Name: admin_audit_log_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.admin_audit_log_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN RAISE EXCEPTION 'Admin audit history is append-only'; END; $$;


--
-- Name: coop_academic_history_insert_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.coop_academic_history_insert_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$DECLARE original record; head_revision integer; previous_revision integer;
BEGIN
  SELECT s.coop_request_id, s.course_code, s.status, s.grade, r.student_id, r.status::text AS request_status, r.document_issued_at, r.started_at
  INTO original FROM public.coop_request_prerequisite_courses s JOIN public.coop_requests r ON r.id=s.coop_request_id WHERE s.id=NEW.prerequisite_course_id;
  IF NOT FOUND OR original.coop_request_id IS DISTINCT FROM NEW.coop_request_id OR original.course_code IS DISTINCT FROM NEW.course_code
    OR original.student_id IS DISTINCT FROM NEW.actor_student_id OR original.status <> 'studying' OR original.grade IS NOT NULL
    OR original.request_status IS DISTINCT FROM NEW.request_status_at_change OR original.request_status NOT IN ('advisor_review','department_head_review','approved')
    OR original.document_issued_at IS NOT NULL OR original.started_at IS NOT NULL THEN
    RAISE EXCEPTION 'Academic event must belong to an editable submitted course and its student' USING ERRCODE='23514';
  END IF;
  IF EXISTS(SELECT 1 FROM public.coop_request_academic_history WHERE coop_request_id=NEW.coop_request_id AND course_code=NEW.course_code) THEN
    RAISE EXCEPTION 'This studying course already has a reported grade' USING ERRCODE='23514';
  END IF;
  SELECT revision INTO head_revision FROM public.coop_request_academic_states WHERE coop_request_id=NEW.coop_request_id;
  SELECT COALESCE(max(revision),0) INTO previous_revision FROM public.coop_request_academic_history WHERE coop_request_id=NEW.coop_request_id;
  IF head_revision IS NULL OR head_revision <> NEW.revision OR NEW.revision <> previous_revision+1 THEN
    RAISE EXCEPTION 'Academic event revision does not match its state' USING ERRCODE='23514';
  END IF;
  RETURN NEW;
END$$;


--
-- Name: coop_academic_immutable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.coop_academic_immutable() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN RAISE EXCEPTION 'Submitted course snapshots and academic history are immutable' USING ERRCODE='23514'; END$$;


--
-- Name: coop_academic_revision_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.coop_academic_revision_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN IF NEW.coop_request_id IS DISTINCT FROM OLD.coop_request_id OR NEW.created_at IS DISTINCT FROM OLD.created_at OR NEW.revision <> OLD.revision+1 THEN RAISE EXCEPTION 'Academic revision must advance once' USING ERRCODE='23514'; END IF; RETURN NEW; END$$;


--
-- Name: coop_activity_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.coop_activity_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Activity history is protected'; END IF;
        IF OLD.status='canceled' OR NEW.version<>OLD.version+1 OR
          (NEW.id,NEW.created_by,NEW.creation_key,NEW.creation_hash,NEW.created_at) IS DISTINCT FROM
          (OLD.id,OLD.created_by,OLD.creation_key,OLD.creation_hash,OLD.created_at) OR
          (OLD.published_at IS NOT NULL AND NEW.published_at IS DISTINCT FROM OLD.published_at)
          THEN RAISE EXCEPTION 'Invalid activity transition'; END IF;
        RETURN NEW;
      END $$;


--
-- Name: coop_activity_history_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.coop_activity_history_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      BEGIN RAISE EXCEPTION 'Activity history is immutable'; END $$;


--
-- Name: f05_audit_immutable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.f05_audit_immutable() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog', 'public'
    AS $$ BEGIN RAISE EXCEPTION 'F05 mutation audit is append-only' USING ERRCODE='23514'; END; $$;


--
-- Name: f05_resource_delete_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.f05_resource_delete_guard() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog', 'public'
    AS $_$ DECLARE ref record; found_ref boolean; target uuid := OLD.id;
BEGIN
  -- The service removes operational children first. Preserve every remaining FK reference.
  -- Audit targets have no resource FK and remain after hard delete.
  FOR ref IN
    SELECT n.nspname,c.relname,c.relrowsecurity,k.convalidated,k.confdeltype,k.conkey,k.confkey,a.attname,b.attname target_column
    FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace
    LEFT JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=k.conkey[1]
    LEFT JOIN pg_attribute b ON b.attrelid=k.confrelid AND b.attnum=k.confkey[1]
    WHERE k.contype='f' AND k.confrelid=TG_RELID
  LOOP
    IF NOT ref.convalidated OR ref.relrowsecurity OR cardinality(ref.conkey)<>1 OR cardinality(ref.confkey)<>1 OR ref.target_column<>'id' THEN
      RAISE EXCEPTION 'Reference schema requires archive' USING ERRCODE='23503';
    END IF;
    IF TG_TABLE_NAME='job_postings' AND ref.nspname='public' AND ref.relname='job_posting_work_modes' AND ref.attname='job_posting_id' AND ref.confdeltype='c' THEN CONTINUE; END IF;
    EXECUTE format('SELECT EXISTS(SELECT 1 FROM %I.%I WHERE %I=$1)',ref.nspname,ref.relname,ref.attname) INTO found_ref USING target;
    IF found_ref THEN RAISE EXCEPTION 'Resource has retained references; archive instead' USING ERRCODE='23503'; END IF;
  END LOOP;
  RETURN OLD;
END; $_$;


--
-- Name: fitm_company_response_cooperation_check(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fitm_company_response_cooperation_check() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      BEGIN
        IF NOT EXISTS (SELECT 1 FROM coop_documents d JOIN coop_document_revisions r ON r.coop_document_id=d.id
          WHERE d.id=NEW.cooperation_document_id AND d.coop_request_id=NEW.coop_request_id
          AND d.document_type='cooperation' AND r.version=NEW.cooperation_version AND r.status='generated')
        THEN RAISE EXCEPTION 'Company response requires a generated cooperation revision for the same request'; END IF;
        RETURN NEW;
      END; $$;


--
-- Name: fitm_company_response_history_immutable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fitm_company_response_history_immutable() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      BEGIN RAISE EXCEPTION 'Company response history is immutable'; END; $$;


--
-- Name: internship_history_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.internship_history_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN RAISE EXCEPTION 'Internship history is immutable'; END $$;


--
-- Name: internship_log_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.internship_log_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      DECLARE owner_id uuid; day date;
      BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Internship logs cannot be deleted'; END IF;
        owner_id := NEW.student_id; day := NEW.log_date;
        IF TG_OP='UPDATE' AND (NEW.student_id<>OLD.student_id OR NEW.log_date<>OLD.log_date) THEN RAISE EXCEPTION 'Log identity is immutable'; END IF;
        IF EXISTS(SELECT 1 FROM internship_weeks WHERE student_id=owner_id AND day BETWEEN week_start AND week_end AND status IN ('submitted','reviewed')) THEN RAISE EXCEPTION 'Submitted logs are frozen'; END IF;
        RETURN NEW;
      END $$;


--
-- Name: internship_week_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.internship_week_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Weekly submissions cannot be deleted'; END IF;
        IF NEW.student_id<>OLD.student_id OR NEW.week_start<>OLD.week_start OR NEW.week_end<>OLD.week_end OR NEW.version<>OLD.version+1 THEN RAISE EXCEPTION 'Invalid weekly identity/version'; END IF;
        IF NOT ((OLD.status='submitted' AND NEW.status IN ('reviewed','revision_requested') AND NEW.snapshot=OLD.snapshot AND NEW.mentor_id=OLD.mentor_id AND NEW.submitted_at=OLD.submitted_at) OR (OLD.status='revision_requested' AND NEW.status='submitted')) THEN RAISE EXCEPTION 'Invalid weekly transition'; END IF;
        RETURN NEW;
      END $$;


--
-- Name: recommendation_review_history_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.recommendation_review_history_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN RAISE EXCEPTION 'Recommendation moderation history is append-only'; END; $$;


--
-- Name: staff_account_history_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.staff_account_history_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN RAISE EXCEPTION 'Staff account history is append-only'; END; $$;


--
-- Name: staff_teacher_dependency_revision(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.staff_teacher_dependency_revision() RETURNS text
    LANGUAGE plpgsql STABLE
    AS $$ DECLARE r record; row_revision text; structure text; parts text := '';
BEGIN
  FOR r IN SELECT c.oid,n.nspname,c.relname,c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE c.relkind IN ('r','p') AND (n.nspname='public' OR c.oid IN
      (SELECT conrelid FROM pg_constraint WHERE contype='f' AND confrelid=to_regclass('public.teachers')))
      AND NOT (n.nspname='public' AND c.relname IN
        ('admin_account_controls','admin_audit_logs','staff_account_audit_logs','staff_teacher_retention_clearances'))
    ORDER BY n.nspname,c.relname
  LOOP
    IF r.relrowsecurity THEN RAISE EXCEPTION 'Retention visibility is restricted'; END IF;
    EXECUTE format('SELECT encode(sha256(convert_to(coalesce(string_agg(tableoid::text || '':'' || ctid::text || '':'' || xmin::text, '','' ORDER BY tableoid,ctid),''''),''UTF8'')),''hex'') FROM %I.%I',r.nspname,r.relname) INTO row_revision;
    SELECT coalesce(string_agg(a.attname || ':' || format_type(a.atttypid,a.atttypmod) || ':' || a.attnotnull::text,',' ORDER BY a.attnum),'')
      INTO structure FROM pg_attribute a WHERE a.attrelid=r.oid AND a.attnum>0 AND NOT a.attisdropped;
    parts := parts || r.oid::text || ':' || r.nspname || '.' || r.relname || ':' || structure || ':' || row_revision || ';';
  END LOOP;
  RETURN encode(sha256(convert_to(parts,'UTF8')),'hex');
END; $$;


--
-- Name: supervision_appointment_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.supervision_appointment_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Supervision appointment history is protected'; END IF;
        IF (NEW.id,NEW.student_id,NEW.request_id,NEW.teacher_id,NEW.mentor_id,NEW.visit_number,NEW.created_at) IS DISTINCT FROM (OLD.id,OLD.student_id,OLD.request_id,OLD.teacher_id,OLD.mentor_id,OLD.visit_number,OLD.created_at) OR NEW.version<>OLD.version+1 THEN RAISE EXCEPTION 'Invalid supervision identity/version'; END IF;
        IF NEW.status='confirmed' AND (OLD.status<>'pending_confirmation' OR NEW.scheduled_at<>OLD.scheduled_at OR NEW.snapshot<>OLD.snapshot OR NEW.notes<>OLD.notes) THEN RAISE EXCEPTION 'Invalid supervision confirmation'; END IF;
        RETURN NEW;
      END $$;


--
-- Name: supervision_history_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.supervision_history_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      BEGIN RAISE EXCEPTION 'Supervision history is immutable'; END $$;


--
-- Name: supervision_result_appointment_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.supervision_result_appointment_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      BEGIN
        IF EXISTS(SELECT 1 FROM supervision_results WHERE appointment_id=OLD.id) THEN RAISE EXCEPTION 'Appointment has a protected supervision result'; END IF;
        RETURN NEW;
      END $$;


--
-- Name: supervision_result_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.supervision_result_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      DECLARE appointment supervision_appointments;
      BEGIN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Supervision result history is protected'; END IF;
        SELECT * INTO appointment FROM supervision_appointments WHERE id=NEW.appointment_id FOR UPDATE;
        IF appointment.status<>'confirmed' OR appointment.version<>NEW.appointment_version OR appointment.teacher_id<>NEW.author_id OR NEW.snapshot->'appointment' IS DISTINCT FROM to_jsonb(appointment) THEN RAISE EXCEPTION 'Invalid result appointment identity'; END IF;
        IF TG_OP='UPDATE' THEN
          IF OLD.status='completed' OR (NEW.id,NEW.appointment_id,NEW.appointment_version,NEW.author_id,NEW.snapshot,NEW.created_at) IS DISTINCT FROM (OLD.id,OLD.appointment_id,OLD.appointment_version,OLD.author_id,OLD.snapshot,OLD.created_at) OR NEW.version<>OLD.version+1 THEN RAISE EXCEPTION 'Invalid result identity/version or completed result'; END IF;
        ELSIF NEW.version<>1 THEN RAISE EXCEPTION 'Invalid initial result version'; END IF;
        RETURN NEW;
      END $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: admin_account_controls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_account_controls (
    actor_type character varying(32) NOT NULL,
    actor_id uuid NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    revoked_before bigint DEFAULT 0 NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT admin_account_controls_check CHECK ((((actor_type)::text = ANY ((ARRAY['student'::character varying, 'teacher'::character varying, 'department_staff'::character varying, 'super_admin'::character varying])::text[])) AND (version >= 0) AND (revoked_before >= 0)))
);


--
-- Name: admin_audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_audit_logs (
    id uuid NOT NULL,
    actor_id uuid NOT NULL,
    action character varying(80) NOT NULL,
    target_type character varying(40) NOT NULL,
    target_id character varying(100) NOT NULL,
    changes jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: companies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.companies (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    normalized_name character varying(255) NOT NULL,
    email character varying(254) NOT NULL,
    normalized_email character varying(254) NOT NULL,
    phone character varying(32) NOT NULL,
    address_no character varying(50) NOT NULL,
    moo character varying(30),
    subdistrict character varying(100) NOT NULL,
    district character varying(100) NOT NULL,
    province character varying(100) NOT NULL,
    email_verified_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    archived_at timestamp with time zone
);


--
-- Name: company_access_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_access_tokens (
    id uuid NOT NULL,
    company_id uuid NOT NULL,
    job_submission_id uuid,
    purpose character varying(32) NOT NULL,
    token_hash character(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT company_access_tokens_expiry_check CHECK ((expires_at > created_at)),
    CONSTRAINT company_access_tokens_purpose_check CHECK (((purpose)::text = ANY ((ARRAY['email_verification'::character varying, 'management_access'::character varying])::text[]))),
    CONSTRAINT company_access_tokens_scope_check CHECK (((((purpose)::text = 'email_verification'::text) AND (job_submission_id IS NOT NULL)) OR (((purpose)::text = 'management_access'::text) AND (job_submission_id IS NULL))))
);


--
-- Name: company_evaluations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_evaluations (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    mentor_id uuid,
    q1_score smallint NOT NULL,
    q2_score smallint NOT NULL,
    q3_score smallint NOT NULL,
    q4_score smallint NOT NULL,
    q5_score smallint NOT NULL,
    comment text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT company_evaluations_comment_check CHECK (((char_length(comment) <= 2000) AND (comment = btrim(comment)))),
    CONSTRAINT company_evaluations_scores_check CHECK ((((q1_score >= 1) AND (q1_score <= 10)) AND ((q2_score >= 1) AND (q2_score <= 10)) AND ((q3_score >= 1) AND (q3_score <= 10)) AND ((q4_score >= 1) AND (q4_score <= 10)) AND ((q5_score >= 1) AND (q5_score <= 10))))
);


--
-- Name: company_recommendation_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_recommendation_reviews (
    id uuid NOT NULL,
    recommendation_id uuid NOT NULL,
    revision integer NOT NULL,
    department_staff_id uuid,
    super_admin_id uuid,
    decision text NOT NULL,
    reason text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT recommendation_reviews_actor_check CHECK ((((department_staff_id IS NOT NULL) AND (super_admin_id IS NULL)) OR ((department_staff_id IS NULL) AND (super_admin_id IS NOT NULL)))),
    CONSTRAINT recommendation_reviews_decision_check CHECK (((decision = ANY (ARRAY['approve'::text, 'reject'::text])) AND ((reason IS NULL) OR (char_length(reason) <= 2000)) AND ((decision <> 'reject'::text) OR ((reason IS NOT NULL) AND (char_length(btrim(reason)) > 0))))),
    CONSTRAINT recommendation_reviews_version_check CHECK ((revision > 0))
);


--
-- Name: company_recommendations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_recommendations (
    id uuid NOT NULL,
    coop_request_id uuid NOT NULL,
    company_id uuid NOT NULL,
    recommendation text NOT NULL,
    reason text NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    publication_consent boolean DEFAULT false NOT NULL,
    consented_at timestamp with time zone,
    moderation_status text DEFAULT 'private'::text NOT NULL,
    approved_version integer,
    moderated_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT recommendations_consent_check CHECK (((publication_consent AND (consented_at IS NOT NULL)) OR ((NOT publication_consent) AND (consented_at IS NULL)))),
    CONSTRAINT recommendations_moderation_check CHECK ((((NOT publication_consent) AND (moderation_status = 'private'::text) AND (approved_version IS NULL) AND (moderated_at IS NULL)) OR (publication_consent AND (((moderation_status = 'pending_review'::text) AND (approved_version IS NULL) AND (moderated_at IS NULL)) OR ((moderation_status = 'approved'::text) AND (approved_version IS NOT NULL) AND (approved_version = version) AND (moderated_at IS NOT NULL)) OR ((moderation_status = 'rejected'::text) AND (approved_version IS NULL) AND (moderated_at IS NOT NULL)))))),
    CONSTRAINT recommendations_reason_check CHECK (((char_length(btrim(reason, '	
                  　﻿'::text)) > 0) AND (char_length(reason) <= 2000) AND (reason !~ '[\x01-\x08\x0B\x0C\x0E-\x1F\x7F]'::text))),
    CONSTRAINT recommendations_value_check CHECK ((recommendation = ANY (ARRAY['recommended'::text, 'not_recommended'::text, 'unsure'::text]))),
    CONSTRAINT recommendations_version_check CHECK ((version > 0))
);


--
-- Name: company_response_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_response_history (
    id uuid NOT NULL,
    company_response_id uuid NOT NULL,
    status character varying(16) NOT NULL,
    responded_at timestamp with time zone NOT NULL,
    note text,
    version integer NOT NULL,
    department_staff_id uuid NOT NULL,
    cooperation_document_id uuid NOT NULL,
    cooperation_version integer NOT NULL,
    action character varying(16) NOT NULL,
    correction_reason text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT company_response_history_action_check CHECK (((((action)::text = 'create'::text) AND (version = 1) AND (correction_reason IS NULL)) OR (((action)::text = 'correct'::text) AND (version > 1) AND (correction_reason IS NOT NULL) AND ((length(btrim(correction_reason)) >= 1) AND (length(btrim(correction_reason)) <= 2000))))),
    CONSTRAINT company_response_history_values_check CHECK ((((status)::text = ANY ((ARRAY['accepted'::character varying, 'rejected'::character varying])::text[])) AND (version >= 1) AND (cooperation_version >= 1) AND ((note IS NULL) OR (length(note) <= 2000))))
);


--
-- Name: company_responses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_responses (
    id uuid NOT NULL,
    coop_request_id uuid NOT NULL,
    status character varying(16) NOT NULL,
    responded_at timestamp with time zone NOT NULL,
    note text,
    version integer NOT NULL,
    department_staff_id uuid NOT NULL,
    cooperation_document_id uuid NOT NULL,
    cooperation_version integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT company_responses_values_check CHECK ((((status)::text = ANY ((ARRAY['accepted'::character varying, 'rejected'::character varying])::text[])) AND (version >= 1) AND (cooperation_version >= 1) AND ((note IS NULL) OR (length(note) <= 2000))))
);


--
-- Name: coop_academic_periods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_academic_periods (
    id uuid NOT NULL,
    academic_year integer NOT NULL,
    semester integer NOT NULL,
    CONSTRAINT coop_academic_periods_values CHECK ((((academic_year >= 1) AND (academic_year <= 9999)) AND (semester = ANY (ARRAY[1, 2]))))
);


--
-- Name: coop_activities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_activities (
    id uuid NOT NULL,
    title character varying(200) NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    category character varying(32) NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    timezone character varying(32) DEFAULT 'Asia/Bangkok'::character varying NOT NULL,
    location character varying(500) DEFAULT ''::character varying NOT NULL,
    meeting_url character varying(1000) DEFAULT ''::character varying NOT NULL,
    internal_notes text DEFAULT ''::text NOT NULL,
    status character varying(16) NOT NULL,
    published_at timestamp with time zone,
    version integer NOT NULL,
    created_by uuid NOT NULL,
    updated_by uuid NOT NULL,
    creation_key uuid NOT NULL,
    creation_hash character(64) NOT NULL,
    duplicate_key character(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT coop_activities_integrity_100 CHECK (((category)::text = ANY (ARRAY[('orientation'::character varying)::text, ('training'::character varying)::text, ('presentation'::character varying)::text, ('other'::character varying)::text]))),
    CONSTRAINT coop_activities_integrity_101 CHECK ((ends_at > starts_at)),
    CONSTRAINT coop_activities_integrity_102 CHECK (((timezone)::text = 'Asia/Bangkok'::text)),
    CONSTRAINT coop_activities_integrity_103 CHECK (((status)::text = ANY (ARRAY[('draft'::character varying)::text, ('published'::character varying)::text, ('canceled'::character varying)::text]))),
    CONSTRAINT coop_activities_integrity_104 CHECK ((version > 0)),
    CONSTRAINT coop_activities_integrity_105 CHECK ((((status)::text <> 'published'::text) OR (published_at IS NOT NULL))),
    CONSTRAINT coop_activities_integrity_106 CHECK ((((status)::text <> 'draft'::text) OR (published_at IS NULL))),
    CONSTRAINT coop_activities_integrity_99 CHECK ((length(TRIM(BOTH FROM title)) > 0))
);


--
-- Name: coop_activity_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_activity_history (
    id uuid NOT NULL,
    activity_id uuid NOT NULL,
    version integer NOT NULL,
    action character varying(16) NOT NULL,
    staff_id uuid NOT NULL,
    actor_name character varying(255) NOT NULL,
    reason text DEFAULT ''::text NOT NULL,
    snapshot jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT coop_activity_history_integrity_107 CHECK ((version > 0)),
    CONSTRAINT coop_activity_history_integrity_108 CHECK (((action)::text = ANY (ARRAY[('created'::character varying)::text, ('updated'::character varying)::text, ('canceled'::character varying)::text])))
);


--
-- Name: coop_document_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_document_revisions (
    id uuid NOT NULL,
    coop_document_id uuid NOT NULL,
    version integer NOT NULL,
    action character varying(16) NOT NULL,
    status character varying(16) NOT NULL,
    department_staff_id uuid NOT NULL,
    document_number character varying(80),
    metadata jsonb NOT NULL,
    snapshot jsonb NOT NULL,
    template_version character varying(40) NOT NULL,
    rendered_html text,
    content_sha256 character(64),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT coop_document_revisions_action_check CHECK (((version >= 1) AND ((action)::text = ANY ((ARRAY['create'::character varying, 'edit'::character varying, 'generate'::character varying, 'regenerate'::character varying])::text[])))),
    CONSTRAINT coop_document_revisions_state_check CHECK (((((status)::text = 'draft'::text) AND ((action)::text = ANY ((ARRAY['create'::character varying, 'edit'::character varying])::text[])) AND (rendered_html IS NULL) AND (content_sha256 IS NULL)) OR (((status)::text = 'generated'::text) AND ((action)::text = ANY ((ARRAY['generate'::character varying, 'regenerate'::character varying])::text[])) AND (rendered_html IS NOT NULL) AND (content_sha256 IS NOT NULL) AND (content_sha256 ~ '^[0-9a-f]{64}$'::text))))
);


--
-- Name: coop_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_documents (
    id uuid NOT NULL,
    coop_request_id uuid NOT NULL,
    document_type character varying(24) NOT NULL,
    status character varying(16) NOT NULL,
    version integer NOT NULL,
    document_number character varying(80),
    metadata jsonb NOT NULL,
    snapshot jsonb NOT NULL,
    template_version character varying(40) NOT NULL,
    rendered_html text,
    content_sha256 character(64),
    generated_at timestamp with time zone,
    created_by uuid NOT NULL,
    updated_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT coop_documents_json_check CHECK (((jsonb_typeof(metadata) = 'object'::text) AND (jsonb_typeof(snapshot) = 'object'::text))),
    CONSTRAINT coop_documents_number_check CHECK (((document_number IS NULL) OR (((document_number)::text = btrim((document_number)::text)) AND ((length((document_number)::text) >= 1) AND (length((document_number)::text) <= 80))))),
    CONSTRAINT coop_documents_state_check CHECK (((((status)::text = 'draft'::text) AND (generated_at IS NULL) AND (rendered_html IS NULL) AND (content_sha256 IS NULL)) OR (((status)::text = 'generated'::text) AND (generated_at IS NOT NULL) AND (rendered_html IS NOT NULL) AND (length(rendered_html) > 0) AND (content_sha256 IS NOT NULL) AND (content_sha256 ~ '^[0-9a-f]{64}$'::text)))),
    CONSTRAINT coop_documents_type_check CHECK (((document_type)::text = ANY ((ARRAY['cooperation'::character varying, 'placement'::character varying])::text[]))),
    CONSTRAINT coop_documents_version_check CHECK ((version >= 1))
);


--
-- Name: coop_prerequisite_catalog_courses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_prerequisite_catalog_courses (
    id uuid NOT NULL,
    program character varying(3) NOT NULL,
    course_code character varying(9) NOT NULL,
    course_name character varying(255) NOT NULL,
    english_name character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    display_order integer DEFAULT 0 NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    updated_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT coop_catalog_course_values_check CHECK ((((program)::text = ANY ((ARRAY['IT'::character varying, 'INE'::character varying])::text[])) AND ((course_code)::text ~ '^[0-9]{9}$'::text) AND (length(btrim((course_name)::text)) > 0) AND ((display_order >= 0) AND (display_order <= 10000)) AND (version > 0)))
);


--
-- Name: coop_prerequisite_catalog_grants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_prerequisite_catalog_grants (
    id uuid NOT NULL,
    department_staff_id uuid NOT NULL,
    permission character varying(64) NOT NULL,
    program character varying(3) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT coop_catalog_grant_permission_check CHECK ((((program)::text = ANY ((ARRAY['IT'::character varying, 'INE'::character varying])::text[])) AND ((permission)::text = 'coop_prerequisite_catalog.manage'::text)))
);


--
-- Name: coop_prerequisite_catalog_programs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_prerequisite_catalog_programs (
    program character varying(3) NOT NULL,
    revision bigint DEFAULT '1'::bigint NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT coop_catalog_program_revision_check CHECK ((((program)::text = ANY ((ARRAY['IT'::character varying, 'INE'::character varying])::text[])) AND (revision > 0)))
);


--
-- Name: coop_project_advisor_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_project_advisor_requests (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    requested_advisor_teacher_id uuid NOT NULL,
    status character varying(16) DEFAULT 'pending'::character varying NOT NULL,
    requested_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    confirmed_at timestamp with time zone,
    rejected_at timestamp with time zone,
    superseded_at timestamp with time zone,
    rejection_reason character varying(2000),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    academic_period_id uuid,
    CONSTRAINT project_advisor_request_state_check CHECK (((((status)::text = 'pending'::text) AND (confirmed_at IS NULL) AND (rejected_at IS NULL) AND (superseded_at IS NULL) AND (rejection_reason IS NULL)) OR (((status)::text = 'confirmed'::text) AND (confirmed_at IS NOT NULL) AND (rejected_at IS NULL) AND (superseded_at IS NULL) AND (rejection_reason IS NULL)) OR (((status)::text = 'rejected'::text) AND (confirmed_at IS NULL) AND (rejected_at IS NOT NULL) AND (superseded_at IS NULL) AND (rejection_reason IS NOT NULL) AND (length(btrim((rejection_reason)::text)) > 0)) OR (((status)::text = 'superseded'::text) AND (confirmed_at IS NULL) AND (superseded_at IS NOT NULL) AND (((rejected_at IS NULL) AND (rejection_reason IS NULL)) OR ((rejected_at IS NOT NULL) AND (rejection_reason IS NOT NULL) AND (length(btrim((rejection_reason)::text)) > 0)))))),
    CONSTRAINT project_advisor_request_time_check CHECK ((((confirmed_at IS NULL) OR (confirmed_at >= requested_at)) AND ((rejected_at IS NULL) OR (rejected_at >= requested_at)) AND ((superseded_at IS NULL) OR (superseded_at >= COALESCE(rejected_at, requested_at)))))
);


--
-- Name: coop_project_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_project_links (
    student_id uuid NOT NULL,
    category character varying(24) NOT NULL,
    document_url character varying(2000) DEFAULT ''::character varying NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT coop_project_links_category_check CHECK (((category)::text = ANY ((ARRAY['project-book'::character varying, 'poster'::character varying])::text[]))),
    CONSTRAINT coop_project_links_url_check CHECK ((((document_url)::text = ''::text) OR (((document_url)::text ~~ 'https://%'::text) AND (length((document_url)::text) <= 2000)))),
    CONSTRAINT coop_project_links_version_check CHECK ((version >= 1))
);


--
-- Name: coop_projects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_projects (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    topic character varying(500) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT coop_projects_topic_check CHECK ((((length(btrim((topic)::text)) >= 1) AND (length(btrim((topic)::text)) <= 500)) AND ((topic)::text = btrim((topic)::text))))
);


--
-- Name: coop_request_academic_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_request_academic_history (
    id uuid NOT NULL,
    coop_request_id uuid NOT NULL,
    prerequisite_course_id uuid NOT NULL,
    course_code character varying(9) NOT NULL,
    actor_student_id uuid NOT NULL,
    operation_id uuid NOT NULL,
    revision integer NOT NULL,
    old_status character varying(16) NOT NULL,
    old_grade character varying(10),
    new_status character varying(16) NOT NULL,
    new_grade character varying(10) NOT NULL,
    request_status_at_change character varying(32) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT coop_academic_history_values_check CHECK (((revision >= 1) AND ((course_code)::text ~ '^[0-9]{9}$'::text) AND ((old_status)::text = 'studying'::text) AND (old_grade IS NULL) AND ((((new_status)::text = 'passed'::text) AND ((new_grade)::text = ANY ((ARRAY['A'::character varying, 'B+'::character varying, 'B'::character varying, 'C+'::character varying, 'C'::character varying, 'D+'::character varying, 'D'::character varying])::text[]))) OR (((new_status)::text = 'failed'::text) AND ((new_grade)::text = 'F'::text)))))
);


--
-- Name: coop_request_academic_states; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_request_academic_states (
    coop_request_id uuid NOT NULL,
    revision integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT coop_academic_revision_check CHECK ((revision >= 1))
);


--
-- Name: coop_request_delivery_methods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_request_delivery_methods (
    id uuid NOT NULL,
    coop_request_id uuid NOT NULL,
    method public.enum_coop_request_delivery_methods_method NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: coop_request_prerequisite_courses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_request_prerequisite_courses (
    id uuid NOT NULL,
    coop_request_id uuid NOT NULL,
    program character varying(3) NOT NULL,
    course_code character varying(9) NOT NULL,
    course_name character varying(255) NOT NULL,
    english_name character varying(255),
    status character varying(16) NOT NULL,
    grade character varying(10),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT coop_prerequisites_program_code_format_check CHECK ((((program)::text = ANY ((ARRAY['IT'::character varying, 'INE'::character varying])::text[])) AND ((course_code)::text ~ '^[0-9]{9}$'::text))),
    CONSTRAINT coop_prerequisites_status_grade_check CHECK (((((status)::text = 'passed'::text) AND (grade IS NOT NULL) AND (length(TRIM(BOTH FROM grade)) > 0)) OR (((status)::text = ANY (ARRAY[('studying'::character varying)::text, ('unselected'::character varying)::text])) AND (grade IS NULL)) OR (((status)::text = 'failed'::text) AND (grade IS NOT NULL) AND ((grade)::text = 'F'::text))))
);


--
-- Name: coop_request_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_request_reviews (
    id uuid NOT NULL,
    from_status character varying(32) NOT NULL,
    to_status character varying(32) NOT NULL,
    decision character varying(16) NOT NULL,
    reason character varying(2000),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    coop_request_id uuid NOT NULL,
    actor_role character varying(32) NOT NULL,
    teacher_id uuid,
    department_staff_id uuid,
    student_id uuid,
    CONSTRAINT coop_reviews_actor_check CHECK (((((actor_role)::text = 'student'::text) AND (student_id IS NOT NULL) AND (teacher_id IS NULL) AND (department_staff_id IS NULL)) OR (((actor_role)::text = 'department_staff'::text) AND (department_staff_id IS NOT NULL) AND (teacher_id IS NULL) AND (student_id IS NULL)) OR (((actor_role)::text = ANY ((ARRAY['teacher'::character varying, 'department_head'::character varying])::text[])) AND (teacher_id IS NOT NULL) AND (department_staff_id IS NULL) AND (student_id IS NULL))))
);


--
-- Name: coop_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_requests (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    company_name character varying(255) NOT NULL,
    company_province character varying(100) NOT NULL,
    letter_recipient_name character varying(255) NOT NULL,
    letter_recipient_position_department character varying(255),
    company_address text NOT NULL,
    work_start_date date NOT NULL,
    work_end_date date NOT NULL,
    status public.enum_coop_requests_status DEFAULT 'submitted'::public.enum_coop_requests_status NOT NULL,
    submitted_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    cancelled_at timestamp with time zone,
    document_issued_at timestamp with time zone,
    started_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    company_id uuid,
    job_posting_id uuid,
    academic_period_id uuid
);


--
-- Name: coop_topic_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_topic_documents (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    storage_path character varying(500),
    original_name character varying(255),
    file_size bigint,
    mime_type character varying(100),
    uploaded_at timestamp with time zone,
    document_url character varying(2000) DEFAULT ''::character varying NOT NULL,
    review_status character varying(24) DEFAULT 'missing'::character varying NOT NULL,
    review_reason character varying(2000) DEFAULT ''::character varying NOT NULL,
    reviewed_at timestamp with time zone,
    reviewed_by character varying(100),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT co09_document_file CHECK ((((storage_path IS NULL) AND (original_name IS NULL) AND (file_size IS NULL) AND (mime_type IS NULL) AND (uploaded_at IS NULL)) OR ((storage_path IS NOT NULL) AND (original_name IS NOT NULL) AND (file_size IS NOT NULL) AND (file_size > 0) AND (file_size <= 10485760) AND (mime_type IS NOT NULL) AND ((mime_type)::text = 'application/pdf'::text) AND (uploaded_at IS NOT NULL)))),
    CONSTRAINT co09_document_review CHECK (((((review_status)::text = ANY ((ARRAY['missing'::character varying, 'pending'::character varying])::text[])) AND (reviewed_at IS NULL) AND (reviewed_by IS NULL) AND ((review_reason)::text = ''::text)) OR (((review_status)::text = ANY ((ARRAY['needs_revision'::character varying, 'approved'::character varying])::text[])) AND (reviewed_at IS NOT NULL) AND (reviewed_by IS NOT NULL) AND (((review_status)::text <> 'needs_revision'::text) OR (length(btrim((review_reason)::text)) > 0))))),
    CONSTRAINT co09_document_status CHECK (((review_status)::text = ANY ((ARRAY['missing'::character varying, 'pending'::character varying, 'needs_revision'::character varying, 'approved'::character varying])::text[]))),
    CONSTRAINT co09_document_submission CHECK (((((review_status)::text = 'missing'::text) AND (storage_path IS NULL) AND ((document_url)::text = ''::text)) OR (((review_status)::text <> 'missing'::text) AND ((storage_path IS NOT NULL) OR ((document_url)::text <> ''::text))))),
    CONSTRAINT co09_document_url CHECK ((((document_url)::text = ''::text) OR (((document_url)::text ~~ 'https://%'::text) AND (length((document_url)::text) <= 2000)))),
    CONSTRAINT co09_document_version CHECK ((version >= 1))
);


--
-- Name: coop_topic_exam_committee_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_topic_exam_committee_members (
    id uuid NOT NULL,
    exam_id uuid NOT NULL,
    teacher_id uuid NOT NULL,
    role character varying(24) NOT NULL,
    display_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT co09_committee_values CHECK ((((role)::text = ANY ((ARRAY['chair'::character varying, 'member'::character varying, 'advisor'::character varying])::text[])) AND (display_order >= 0)))
);


--
-- Name: coop_topic_exam_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_topic_exam_history (
    id uuid NOT NULL,
    exam_id uuid NOT NULL,
    version integer NOT NULL,
    actor character varying(100) NOT NULL,
    snapshot jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT co09_history_version CHECK ((version >= 1))
);


--
-- Name: coop_topic_exams; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_topic_exams (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    project_id uuid NOT NULL,
    starts_at timestamp with time zone,
    ends_at timestamp with time zone,
    mode character varying(10) NOT NULL,
    location character varying(500) DEFAULT ''::character varying NOT NULL,
    location_key character varying(500) DEFAULT ''::character varying NOT NULL,
    meeting_url character varying(2000) DEFAULT ''::character varying NOT NULL,
    status character varying(24) NOT NULL,
    notes text DEFAULT ''::text NOT NULL,
    reason character varying(2000) DEFAULT ''::character varying NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_by character varying(100) NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT co09_exam_meeting_url CHECK ((((meeting_url)::text = ''::text) OR ((meeting_url)::text ~~ 'https://%'::text))),
    CONSTRAINT co09_exam_mode CHECK ((((mode)::text = ANY ((ARRAY['onsite'::character varying, 'online'::character varying])::text[])) AND (((status)::text = 'cancelled'::text) OR (((mode)::text = 'onsite'::text) AND (length(btrim((location)::text)) > 0)) OR (((mode)::text = 'online'::text) AND ((meeting_url)::text ~~ 'https://%'::text))))),
    CONSTRAINT co09_exam_reason CHECK ((((status)::text <> ALL ((ARRAY['rescheduled'::character varying, 'cancelled'::character varying])::text[])) OR (length(btrim((reason)::text)) > 0))),
    CONSTRAINT co09_exam_status CHECK (((status)::text = ANY ((ARRAY['scheduled'::character varying, 'rescheduled'::character varying, 'cancelled'::character varying, 'completed'::character varying])::text[]))),
    CONSTRAINT co09_exam_times CHECK ((((starts_at IS NULL) AND (ends_at IS NULL) AND ((status)::text = 'cancelled'::text)) OR ((starts_at IS NOT NULL) AND (ends_at IS NOT NULL) AND (starts_at < ends_at)))),
    CONSTRAINT co09_exam_version CHECK ((version >= 1))
);


--
-- Name: coop_work_locations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coop_work_locations (
    id uuid NOT NULL,
    coop_request_id uuid NOT NULL,
    address text,
    google_maps_url text NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT work_locations_address_check CHECK (((address IS NULL) OR (char_length(address) <= 2000))),
    CONSTRAINT work_locations_https_check CHECK ((google_maps_url ~~ 'https://%'::text)),
    CONSTRAINT work_locations_url_check CHECK (((char_length(google_maps_url) > 0) AND (char_length(google_maps_url) <= 2048))),
    CONSTRAINT work_locations_version_check CHECK ((version > 0))
);


--
-- Name: TABLE coop_work_locations; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.coop_work_locations IS 'S20 candidate: one student-owned work location per coop request; no public directory publication';


--
-- Name: department_staffs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.department_staffs (
    id uuid NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    email character varying(254) NOT NULL,
    password_hash character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    first_name_en character varying(255),
    last_name_en character varying(255),
    "position" character varying(255),
    department character varying(255),
    profile_image character varying(255)
);


--
-- Name: f05_mutation_audits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.f05_mutation_audits (
    id uuid NOT NULL,
    department_staff_id uuid,
    super_admin_id uuid,
    action text NOT NULL,
    target_type text NOT NULL,
    target_id uuid NOT NULL,
    resource_name text NOT NULL,
    before_snapshot jsonb NOT NULL,
    after_snapshot jsonb NOT NULL,
    reason text NOT NULL,
    request_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT f05_audit_action_check CHECK ((action = ANY (ARRAY['COMPANY_DELETE'::text, 'JOB_POSTING_DELETE'::text, 'JOB_POSTING_WITHDRAW'::text]))),
    CONSTRAINT f05_audit_actor_check CHECK ((num_nonnulls(department_staff_id, super_admin_id) = 1)),
    CONSTRAINT f05_audit_snapshot_check CHECK (((jsonb_typeof(before_snapshot) = 'object'::text) AND (jsonb_typeof(after_snapshot) = 'object'::text))),
    CONSTRAINT f05_audit_target_check CHECK ((((action = 'COMPANY_DELETE'::text) AND (target_type = 'company'::text)) OR ((action = ANY (ARRAY['JOB_POSTING_DELETE'::text, 'JOB_POSTING_WITHDRAW'::text])) AND (target_type = 'job_posting'::text)))),
    CONSTRAINT f05_audit_text_check CHECK (((char_length(btrim(resource_name)) > 0) AND (char_length(resource_name) <= 255) AND (char_length(btrim(reason)) > 0) AND (char_length(reason) <= 2000)))
);


--
-- Name: f05_staff_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.f05_staff_permissions (
    department_staff_id uuid NOT NULL,
    permissions jsonb DEFAULT '[]'::jsonb NOT NULL,
    scope text DEFAULT 'directory'::text NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    granted_by uuid NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT f05_staff_permissions_check CHECK (((jsonb_typeof(permissions) = 'array'::text) AND (permissions <@ '["companies.delete", "job-postings.delete", "job-postings.withdraw"]'::jsonb))),
    CONSTRAINT f05_staff_scope_check CHECK (((scope = 'directory'::text) AND (version > 0)))
);


--
-- Name: google_auth_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.google_auth_requests (
    id uuid NOT NULL,
    secret_hash character varying(64) NOT NULL,
    nonce_hash character varying(64) NOT NULL,
    role character varying(32) NOT NULL,
    purpose character varying(16) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone
);


--
-- Name: google_identities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.google_identities (
    id uuid NOT NULL,
    subject character varying(255) NOT NULL,
    actor_type character varying(32) NOT NULL,
    student_id uuid,
    teacher_id uuid,
    staff_id uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT google_identity_actor_check CHECK (((((actor_type)::text = 'student'::text) AND (student_id IS NOT NULL) AND (teacher_id IS NULL) AND (staff_id IS NULL)) OR (((actor_type)::text = 'teacher'::text) AND (teacher_id IS NOT NULL) AND (student_id IS NULL) AND (staff_id IS NULL)) OR (((actor_type)::text = 'department_staff'::text) AND (staff_id IS NOT NULL) AND (student_id IS NULL) AND (teacher_id IS NULL)))),
    CONSTRAINT google_identity_subject_check CHECK ((length((subject)::text) > 0))
);


--
-- Name: internship_daily_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.internship_daily_logs (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    log_date date NOT NULL,
    kind text NOT NULL,
    assigned_work text DEFAULT ''::text NOT NULL,
    work_result text DEFAULT ''::text NOT NULL,
    problems text DEFAULT ''::text NOT NULL,
    solutions text DEFAULT ''::text NOT NULL,
    notes text DEFAULT ''::text NOT NULL,
    non_working_reason text DEFAULT ''::text NOT NULL,
    version integer NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT internship_daily_logs_check CHECK (((length(assigned_work) <= 5000) AND (length(work_result) <= 5000) AND (length(problems) <= 5000) AND (length(solutions) <= 5000) AND (length(notes) <= 5000) AND (length(non_working_reason) <= 5000))),
    CONSTRAINT internship_daily_logs_check1 CHECK ((((kind = 'working'::text) AND (btrim(assigned_work) <> ''::text) AND (btrim(work_result) <> ''::text) AND (btrim(problems) <> ''::text) AND (btrim(solutions) <> ''::text) AND (non_working_reason = ''::text)) OR ((kind = 'non_working'::text) AND (btrim(non_working_reason) <> ''::text) AND (assigned_work = ''::text) AND (work_result = ''::text) AND (problems = ''::text) AND (solutions = ''::text)))),
    CONSTRAINT internship_daily_logs_kind_check CHECK ((kind = ANY (ARRAY['working'::text, 'non_working'::text]))),
    CONSTRAINT internship_daily_logs_version_check CHECK ((version > 0))
);


--
-- Name: internship_review_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.internship_review_tokens (
    id uuid NOT NULL,
    mentor_id uuid NOT NULL,
    student_id uuid NOT NULL,
    token_hash text NOT NULL,
    verified_at timestamp with time zone NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: internship_week_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.internship_week_events (
    id uuid NOT NULL,
    week_id uuid NOT NULL,
    version integer NOT NULL,
    action text NOT NULL,
    mentor_id uuid,
    mentor_name text,
    feedback text DEFAULT ''::text NOT NULL,
    snapshot jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT internship_week_events_action_check CHECK ((action = ANY (ARRAY['submitted'::text, 'reviewed'::text, 'revision_requested'::text]))),
    CONSTRAINT internship_week_events_check CHECK ((((action = 'submitted'::text) AND (mentor_id IS NULL)) OR ((action <> 'submitted'::text) AND (mentor_id IS NOT NULL) AND (btrim(mentor_name) <> ''::text)))),
    CONSTRAINT internship_week_events_check1 CHECK (((action <> 'revision_requested'::text) OR (btrim(feedback) <> ''::text))),
    CONSTRAINT internship_week_events_feedback_check CHECK ((length(feedback) <= 5000)),
    CONSTRAINT internship_week_events_version_check CHECK ((version > 0))
);


--
-- Name: internship_weeks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.internship_weeks (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    mentor_id uuid NOT NULL,
    week_start date NOT NULL,
    week_end date NOT NULL,
    status text NOT NULL,
    version integer NOT NULL,
    snapshot jsonb NOT NULL,
    submitted_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT internship_weeks_check CHECK ((week_end = (week_start + 6))),
    CONSTRAINT internship_weeks_snapshot_check CHECK ((jsonb_typeof(snapshot) = 'object'::text)),
    CONSTRAINT internship_weeks_status_check CHECK ((status = ANY (ARRAY['submitted'::text, 'reviewed'::text, 'revision_requested'::text]))),
    CONSTRAINT internship_weeks_version_check CHECK ((version > 0)),
    CONSTRAINT internship_weeks_week_start_check CHECK ((EXTRACT(isodow FROM week_start) = (1)::numeric))
);


--
-- Name: job_posting_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_posting_reviews (
    id uuid NOT NULL,
    from_status character varying(32) NOT NULL,
    to_status character varying(32) NOT NULL,
    decision character varying(16) NOT NULL,
    reason character varying(2000),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    job_posting_id uuid NOT NULL,
    department_staff_id uuid,
    super_admin_id uuid,
    CONSTRAINT job_reviews_exactly_one_actor_check CHECK ((((department_staff_id IS NOT NULL) AND (super_admin_id IS NULL)) OR ((department_staff_id IS NULL) AND (super_admin_id IS NOT NULL)))),
    CONSTRAINT job_reviews_reason_check CHECK ((((decision)::text <> 'reject'::text) OR ((reason IS NOT NULL) AND (length(TRIM(BOTH FROM reason)) > 0)))),
    CONSTRAINT job_reviews_transition_check CHECK ((((from_status)::text = 'pending_review'::text) AND ((((decision)::text = 'approve'::text) AND ((to_status)::text = 'published'::text)) OR (((decision)::text = 'reject'::text) AND ((to_status)::text = 'rejected'::text)))))
);


--
-- Name: job_posting_work_modes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_posting_work_modes (
    id uuid NOT NULL,
    job_posting_id uuid NOT NULL,
    mode character varying(32) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT job_posting_work_modes_mode_check CHECK (((mode)::text = ANY ((ARRAY['onsite'::character varying, 'work_from_home'::character varying, 'hybrid'::character varying])::text[])))
);


--
-- Name: job_postings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_postings (
    id uuid NOT NULL,
    company_id uuid NOT NULL,
    submission_id uuid NOT NULL,
    title character varying(255) NOT NULL,
    category character varying(64) NOT NULL,
    description text NOT NULL,
    quota smallint NOT NULL,
    compensation_text character varying(500) NOT NULL,
    work_days_per_week smallint NOT NULL,
    status character varying(32) DEFAULT 'pending_email_verification'::character varying NOT NULL,
    submitted_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    reviewed_at timestamp with time zone,
    published_at timestamp with time zone,
    withdrawn_at timestamp with time zone,
    expires_at timestamp with time zone,
    rejection_reason text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    archived_at timestamp with time zone,
    CONSTRAINT job_postings_category_check CHECK (((category)::text = ANY (ARRAY['Software Development'::text, 'Web Development'::text, 'Mobile Application Development'::text, 'Network & Infrastructure'::text, 'Cybersecurity'::text, 'Cloud Computing & DevOps'::text, 'Data Science & Analytics'::text, 'Artificial Intelligence & Machine Learning'::text, 'Database Administration'::text, 'IT Support'::text, 'Software Testing / QA'::text, 'IoT & Embedded Systems'::text, 'information_technology'::text, 'business'::text, 'design'::text, 'engineering'::text, 'other'::text]))),
    CONSTRAINT job_postings_quota_check CHECK (((quota >= 1) AND (quota <= 9999))),
    CONSTRAINT job_postings_status_check CHECK (((status)::text = ANY ((ARRAY['pending_email_verification'::character varying, 'pending_review'::character varying, 'published'::character varying, 'rejected'::character varying, 'withdrawn'::character varying, 'expired'::character varying])::text[]))),
    CONSTRAINT job_postings_work_days_check CHECK (((work_days_per_week >= 1) AND (work_days_per_week <= 7)))
);


--
-- Name: job_submissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_submissions (
    id uuid NOT NULL,
    company_id uuid NOT NULL,
    submitted_email character varying(254) NOT NULL,
    normalized_submitted_email character varying(254) NOT NULL,
    verification_status character varying(32) DEFAULT 'pending_email_verification'::character varying NOT NULL,
    submitted_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    verified_at timestamp with time zone,
    expired_at timestamp with time zone,
    cancelled_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT job_submissions_verification_status_check CHECK (((verification_status)::text = ANY ((ARRAY['pending_email_verification'::character varying, 'verified'::character varying, 'expired'::character varying, 'cancelled'::character varying])::text[])))
);


--
-- Name: mentor_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentor_tokens (
    id uuid NOT NULL,
    mentor_id uuid NOT NULL,
    token_hash character varying(255) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: mentors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentors (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    email character varying(255) NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    "position" character varying(255) NOT NULL,
    status public.enum_mentors_status DEFAULT 'pending'::public.enum_mentors_status NOT NULL,
    verified_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: staff_account_audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff_account_audit_logs (
    id uuid NOT NULL,
    actor_id uuid NOT NULL,
    actor_type character varying(32) NOT NULL,
    target_id uuid NOT NULL,
    department character varying(255) NOT NULL,
    action character varying(80) NOT NULL,
    request_id uuid NOT NULL,
    result character varying(16) NOT NULL,
    reason character varying(80) NOT NULL,
    changes jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT staff_account_audit_values CHECK ((((actor_type)::text = 'department_staff'::text) AND ((action)::text = ANY ((ARRAY['CREATE_TEACHER'::character varying, 'UPDATE_TEACHER'::character varying, 'RESET_PASSWORD'::character varying, 'DEACTIVATE_TEACHER'::character varying, 'REACTIVATE_TEACHER'::character varying, 'DELETE_TEACHER'::character varying])::text[])) AND ((result)::text = 'SUCCESS'::text) AND ((reason)::text = ANY ((ARRAY['STAFF_REQUEST'::character varying, 'RETENTION_CLEARED'::character varying])::text[])) AND (length(btrim((department)::text)) > 0) AND (jsonb_typeof(changes) = 'object'::text)))
);


--
-- Name: staff_teacher_retention_clearances; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff_teacher_retention_clearances (
    id uuid NOT NULL,
    target_id uuid NOT NULL,
    department character varying(255) NOT NULL,
    teacher_updated_at timestamp with time zone NOT NULL,
    control_version integer NOT NULL,
    control_revoked_before bigint NOT NULL,
    policy_code character varying(80) NOT NULL,
    dependency_revision character varying(64) NOT NULL,
    approved_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT staff_teacher_retention_values CHECK ((((policy_code)::text = 'NO_RETAINED_DEPENDENCIES_V1'::text) AND (control_version >= 0) AND (control_revoked_before >= 0) AND (length(btrim((department)::text)) > 0) AND ((dependency_revision)::text ~ '^[0-9a-f]{64}$'::text)))
);


--
-- Name: student_addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student_addresses (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    address_type character varying(16) NOT NULL,
    house_no character varying(100),
    road character varying(255),
    subdistrict character varying(100),
    district character varying(100),
    province character varying(100),
    postal_code character varying(16),
    moo character varying(2),
    CONSTRAINT student_addresses_address_type_check CHECK (((address_type)::text = ANY ((ARRAY['registered'::character varying, 'current'::character varying])::text[]))),
    CONSTRAINT student_addresses_moo_check CHECK (((moo)::text ~ '^[0-9]{1,2}$'::text))
);


--
-- Name: student_close_friends; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student_close_friends (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    nickname character varying(100),
    full_name character varying(255),
    phone character varying(32),
    line_id character varying(100),
    facebook_url character varying(500),
    display_order integer DEFAULT 0 NOT NULL,
    CONSTRAINT student_close_friends_display_order CHECK ((display_order >= 0))
);


--
-- Name: student_education_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student_education_records (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    education_level character varying(32) NOT NULL,
    institution_name character varying(255),
    qualification character varying(255),
    major character varying(255),
    gpa numeric(3,2),
    graduation_year smallint,
    display_order integer DEFAULT 0 NOT NULL,
    education_status character varying(16),
    CONSTRAINT student_education_records_display_order_check CHECK ((display_order >= 0)),
    CONSTRAINT student_education_records_education_level_check CHECK (((education_level)::text = ANY ((ARRAY['bachelor'::character varying, 'high_vocational'::character varying, 'high_school_vocational'::character varying])::text[]))),
    CONSTRAINT student_education_records_education_status_check CHECK (((education_status)::text = ANY ((ARRAY['studying'::character varying, 'graduated'::character varying])::text[]))),
    CONSTRAINT student_education_records_gpa_check CHECK (((gpa >= (0)::numeric) AND (gpa <= (4)::numeric))),
    CONSTRAINT student_education_records_graduation_year_check CHECK (((graduation_year >= 1) AND (graduation_year <= 9999)))
);


--
-- Name: student_files; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student_files (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    file_type public.enum_student_files_file_type NOT NULL,
    original_name character varying(255) NOT NULL,
    storage_path character varying(255) NOT NULL,
    mime_type character varying(255) NOT NULL,
    file_size bigint NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    extracted_text text,
    extraction_method character varying(20),
    extraction_status character varying(20),
    extracted_at timestamp with time zone,
    document_label character varying(255),
    content_sha256 character(64),
    document_version integer,
    supersedes_file_id uuid,
    is_current boolean DEFAULT true NOT NULL,
    CONSTRAINT phase2a_file_hash CHECK (((content_sha256 IS NULL) OR (content_sha256 ~ '^[0-9a-f]{64}$'::text))),
    CONSTRAINT phase2a_file_not_self CHECK (((supersedes_file_id IS NULL) OR (supersedes_file_id <> id))),
    CONSTRAINT phase2a_file_version CHECK ((document_version >= 1)),
    CONSTRAINT phase2a_other_file_label CHECK (((file_type <> 'supporting_other'::public.enum_student_files_file_type) OR ((document_label IS NOT NULL) AND (length(btrim((document_label)::text)) > 0)))),
    CONSTRAINT phase2a_profile_file_metadata CHECK (((file_type <> ALL (ARRAY['transcript'::public.enum_student_files_file_type, 'national_id_copy'::public.enum_student_files_file_type, 'student_id_copy'::public.enum_student_files_file_type, 'supporting_other'::public.enum_student_files_file_type, 'external_profile_pdf'::public.enum_student_files_file_type])) OR ((content_sha256 IS NOT NULL) AND (document_version IS NOT NULL))))
);


--
-- Name: student_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student_profiles (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    birth_date date,
    height_cm numeric(5,2),
    weight_kg numeric(5,2),
    nationality character varying(255),
    ethnicity character varying(255),
    religion character varying(255),
    blood_type character varying(255),
    medical_conditions text,
    allergies text,
    special_abilities text,
    related_skills text,
    hometown_address text,
    hometown_phone character varying(255),
    current_address text,
    current_phone character varying(255),
    father_name character varying(255),
    father_age integer,
    father_occupation character varying(255),
    mother_name character varying(255),
    mother_age integer,
    mother_occupation character varying(255),
    parent_contact_address text,
    parent_phone character varying(255),
    emergency_contact_name character varying(255),
    emergency_contact_relation character varying(255),
    emergency_contact_address text,
    emergency_contact_phone character varying(255),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    prefix character varying(255),
    english_first_name character varying(255),
    english_last_name character varying(255),
    gender character varying(32),
    national_id_ciphertext bytea,
    national_id_key_version character varying(80),
    national_id_issue_date date,
    national_id_expiry_date date,
    has_driving_license boolean,
    driving_license_number character varying(64),
    driving_license_type character varying(100),
    driving_license_expiry_date date,
    military_status character varying(32),
    father_address text,
    father_phone character varying(32),
    mother_address text,
    mother_phone character varying(32),
    emergency_contact_occupation character varying(255),
    emergency_contact_workplace character varying(255),
    student_line_id character varying(100),
    student_facebook character varying(500),
    english_prefix character varying(255),
    CONSTRAINT phase2a_id_expiry_year CHECK (((EXTRACT(year FROM national_id_expiry_date) >= (1)::numeric) AND (EXTRACT(year FROM national_id_expiry_date) <= (9999)::numeric))),
    CONSTRAINT phase2a_id_issue_year CHECK (((EXTRACT(year FROM national_id_issue_date) >= (1)::numeric) AND (EXTRACT(year FROM national_id_issue_date) <= (9999)::numeric))),
    CONSTRAINT phase2a_license_absent CHECK (((has_driving_license IS DISTINCT FROM false) OR ((driving_license_number IS NULL) AND (driving_license_type IS NULL) AND (driving_license_expiry_date IS NULL)))),
    CONSTRAINT phase2a_license_expiry_year CHECK (((EXTRACT(year FROM driving_license_expiry_date) >= (1)::numeric) AND (EXTRACT(year FROM driving_license_expiry_date) <= (9999)::numeric))),
    CONSTRAINT phase2a_military_status CHECK (((military_status)::text = ANY ((ARRAY['served'::character varying, 'not_yet_served'::character varying])::text[]))),
    CONSTRAINT phase2a_national_id_dates CHECK ((national_id_expiry_date >= national_id_issue_date)),
    CONSTRAINT phase2a_national_id_key CHECK (((national_id_key_version IS NULL) OR (length(btrim((national_id_key_version)::text)) > 0))),
    CONSTRAINT phase2a_national_id_pair CHECK (((national_id_ciphertext IS NULL) = (national_id_key_version IS NULL)))
);


--
-- Name: student_skills; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student_skills (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    category character varying(16) NOT NULL,
    skill_name character varying(255),
    proficiency character varying(16),
    display_order integer DEFAULT 0 NOT NULL,
    CONSTRAINT student_skills_category_check CHECK (((category)::text = ANY ((ARRAY['computer'::character varying, 'language'::character varying])::text[]))),
    CONSTRAINT student_skills_display_order_check CHECK ((display_order >= 0)),
    CONSTRAINT student_skills_proficiency_check CHECK (((proficiency)::text = ANY ((ARRAY['very_good'::character varying, 'good'::character varying, 'moderate'::character varying, 'fair'::character varying])::text[])))
);


--
-- Name: student_training_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student_training_records (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    course_name character varying(255),
    institution character varying(255),
    qualification character varying(255),
    period_text character varying(255),
    display_order integer DEFAULT 0 NOT NULL,
    CONSTRAINT student_training_records_display_order_check CHECK ((display_order >= 0))
);


--
-- Name: students; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.students (
    id uuid NOT NULL,
    student_id character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255),
    first_name character varying(255),
    last_name character varying(255),
    major character varying(255),
    year_level integer,
    gpa numeric(3,2),
    track public.enum_students_track DEFAULT 'co_op'::public.enum_students_track NOT NULL,
    status public.enum_students_status DEFAULT 'pending'::public.enum_students_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    advisor_teacher_id uuid,
    coop_advisor_teacher_id uuid,
    profile_image character varying(255),
    department character varying(255),
    faculty character varying(255),
    last_semester_gpa numeric(3,2),
    profile_data_revision bigint DEFAULT 0 NOT NULL,
    CONSTRAINT phase2a_last_semester_gpa CHECK (((last_semester_gpa >= (0)::numeric) AND (last_semester_gpa <= (4)::numeric))),
    CONSTRAINT phase2a_profile_data_revision CHECK ((profile_data_revision >= 0))
);


--
-- Name: super_admins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.super_admins (
    id uuid NOT NULL,
    email character varying(254),
    first_name character varying(100),
    last_name character varying(100),
    password_hash character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    permissions jsonb DEFAULT '[]'::jsonb NOT NULL,
    session_version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    teacher_id uuid,
    credential_stamp character varying(64),
    CONSTRAINT super_admin_identity_check CHECK ((((teacher_id IS NULL) AND (email IS NOT NULL) AND (first_name IS NOT NULL) AND (last_name IS NOT NULL) AND (password_hash IS NOT NULL) AND (credential_stamp IS NULL)) OR ((teacher_id IS NOT NULL) AND (email IS NULL) AND (first_name IS NULL) AND (last_name IS NULL) AND (password_hash IS NULL) AND (credential_stamp IS NOT NULL) AND ((credential_stamp)::text ~ '^[0-9a-f]{64}$'::text)))),
    CONSTRAINT super_admin_permissions_check CHECK (((jsonb_typeof(permissions) = 'array'::text) AND (permissions <@ '["companies.read", "companies.manage", "job-postings.review", "companies.delete", "job-postings.delete", "job-postings.withdraw", "coop-search.read", "topic-exams.manage", "overview.read", "accounts.read", "accounts.write", "accounts.status", "permissions.write", "settings.write", "audit.read"]'::jsonb) AND (session_version >= 0) AND ((email)::text = lower(btrim((email)::text)))))
);


--
-- Name: supervision_appointments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supervision_appointments (
    id uuid NOT NULL,
    student_id uuid NOT NULL,
    request_id uuid NOT NULL,
    teacher_id uuid NOT NULL,
    mentor_id uuid NOT NULL,
    visit_number smallint NOT NULL,
    scheduled_at timestamp with time zone NOT NULL,
    timezone character varying(32) DEFAULT 'Asia/Bangkok'::character varying NOT NULL,
    status character varying(32) NOT NULL,
    version integer NOT NULL,
    snapshot jsonb NOT NULL,
    notes text DEFAULT ''::text NOT NULL,
    confirmed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT supervision_appointments_integrity_74 CHECK ((visit_number = ANY (ARRAY[1, 2]))),
    CONSTRAINT supervision_appointments_integrity_75 CHECK (((timezone)::text = 'Asia/Bangkok'::text)),
    CONSTRAINT supervision_appointments_integrity_76 CHECK (((status)::text = ANY (ARRAY[('pending_confirmation'::character varying)::text, ('confirmed'::character varying)::text]))),
    CONSTRAINT supervision_appointments_integrity_77 CHECK ((version > 0)),
    CONSTRAINT supervision_appointments_integrity_78 CHECK ((jsonb_typeof(snapshot) = 'object'::text)),
    CONSTRAINT supervision_appointments_integrity_79 CHECK ((((status)::text = 'confirmed'::text) = (confirmed_at IS NOT NULL)))
);


--
-- Name: supervision_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supervision_events (
    id uuid NOT NULL,
    appointment_id uuid NOT NULL,
    version integer NOT NULL,
    action character varying(32) NOT NULL,
    actor_name character varying(512) NOT NULL,
    teacher_id uuid,
    reason text DEFAULT ''::text NOT NULL,
    snapshot jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT supervision_events_integrity_80 CHECK ((version > 0)),
    CONSTRAINT supervision_events_integrity_81 CHECK (((action)::text = ANY (ARRAY[('scheduled'::character varying)::text, ('rescheduled'::character varying)::text, ('confirmed'::character varying)::text])))
);


--
-- Name: supervision_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supervision_images (
    id uuid NOT NULL,
    appointment_id uuid NOT NULL,
    original_name character varying(255) NOT NULL,
    storage_path text NOT NULL,
    mime_type character varying(32) NOT NULL,
    file_size integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT supervision_images_integrity_85 CHECK (((mime_type)::text = ANY (ARRAY[('image/png'::character varying)::text, ('image/jpeg'::character varying)::text]))),
    CONSTRAINT supervision_images_integrity_86 CHECK (((file_size >= 1) AND (file_size <= 5242880)))
);


--
-- Name: supervision_result_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supervision_result_revisions (
    id uuid NOT NULL,
    result_id uuid NOT NULL,
    version integer NOT NULL,
    actor_id uuid NOT NULL,
    actor_name character varying(512) NOT NULL,
    snapshot jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT supervision_result_revisions_integrity_98 CHECK ((version > 0))
);


--
-- Name: supervision_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supervision_results (
    id uuid NOT NULL,
    appointment_id uuid NOT NULL,
    appointment_version integer NOT NULL,
    author_id uuid NOT NULL,
    status character varying(16) NOT NULL,
    version integer NOT NULL,
    visited_on date,
    summary text DEFAULT ''::text NOT NULL,
    issues text DEFAULT ''::text NOT NULL,
    recommendations text DEFAULT ''::text NOT NULL,
    image_1_id uuid,
    image_2_id uuid,
    snapshot jsonb NOT NULL,
    completed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT supervision_results_integrity_87 CHECK ((appointment_version > 0)),
    CONSTRAINT supervision_results_integrity_88 CHECK (((status)::text = ANY (ARRAY[('draft'::character varying)::text, ('completed'::character varying)::text]))),
    CONSTRAINT supervision_results_integrity_89 CHECK ((version > 0)),
    CONSTRAINT supervision_results_integrity_90 CHECK ((length(summary) <= 5000)),
    CONSTRAINT supervision_results_integrity_91 CHECK ((length(issues) <= 5000)),
    CONSTRAINT supervision_results_integrity_92 CHECK ((length(recommendations) <= 5000)),
    CONSTRAINT supervision_results_integrity_95 CHECK (((image_1_id IS NULL) OR (image_2_id IS NULL) OR (image_1_id <> image_2_id))),
    CONSTRAINT supervision_results_integrity_96 CHECK ((((status)::text = 'completed'::text) = (completed_at IS NOT NULL))),
    CONSTRAINT supervision_results_integrity_97 CHECK ((((status)::text <> 'completed'::text) OR ((image_1_id IS NOT NULL) AND (image_2_id IS NOT NULL) AND (visited_on IS NOT NULL) AND (length(TRIM(BOTH FROM summary)) > 0))))
);


--
-- Name: supervision_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supervision_tokens (
    id uuid NOT NULL,
    appointment_id uuid NOT NULL,
    version integer NOT NULL,
    token_hash character(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT supervision_tokens_integrity_82 CHECK ((version > 0))
);


--
-- Name: system_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_settings (
    key character varying(80) NOT NULL,
    value jsonb NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    updated_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT system_settings_allowlist_check CHECK ((((key)::text = 'admin.page_size'::text) AND (jsonb_typeof(value) = 'number'::text) AND ((value)::text ~ '^[0-9]+$'::text) AND ((((value)::text)::numeric >= (10)::numeric) AND (((value)::text)::numeric <= (100)::numeric)) AND (version >= 0)))
);


--
-- Name: teachers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.teachers (
    id uuid NOT NULL,
    email character varying(255),
    password_hash character varying(255),
    academic_title character varying(255),
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    department character varying(255),
    major character varying(255),
    "position" character varying(255),
    status public.enum_teachers_status DEFAULT 'active'::public.enum_teachers_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    is_department_head boolean DEFAULT false NOT NULL,
    first_name_en character varying(255),
    last_name_en character varying(255),
    profile_image character varying(255)
);


--
-- Name: admin_account_controls admin_account_controls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_account_controls
    ADD CONSTRAINT admin_account_controls_pkey PRIMARY KEY (actor_type, actor_id);


--
-- Name: admin_audit_logs admin_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_audit_logs
    ADD CONSTRAINT admin_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- Name: company_access_tokens company_access_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_access_tokens
    ADD CONSTRAINT company_access_tokens_pkey PRIMARY KEY (id);


--
-- Name: company_evaluations company_evaluations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_evaluations
    ADD CONSTRAINT company_evaluations_pkey PRIMARY KEY (id);


--
-- Name: company_recommendation_reviews company_recommendation_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendation_reviews
    ADD CONSTRAINT company_recommendation_reviews_pkey PRIMARY KEY (id);


--
-- Name: company_recommendations company_recommendations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendations
    ADD CONSTRAINT company_recommendations_pkey PRIMARY KEY (id);


--
-- Name: company_response_history company_response_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_response_history
    ADD CONSTRAINT company_response_history_pkey PRIMARY KEY (id);


--
-- Name: company_responses company_responses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_responses
    ADD CONSTRAINT company_responses_pkey PRIMARY KEY (id);


--
-- Name: coop_academic_periods coop_academic_periods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_academic_periods
    ADD CONSTRAINT coop_academic_periods_pkey PRIMARY KEY (id);


--
-- Name: coop_activities coop_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_activities
    ADD CONSTRAINT coop_activities_pkey PRIMARY KEY (id);


--
-- Name: coop_activity_history coop_activity_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_activity_history
    ADD CONSTRAINT coop_activity_history_pkey PRIMARY KEY (id);


--
-- Name: coop_document_revisions coop_document_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_document_revisions
    ADD CONSTRAINT coop_document_revisions_pkey PRIMARY KEY (id);


--
-- Name: coop_documents coop_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_documents
    ADD CONSTRAINT coop_documents_pkey PRIMARY KEY (id);


--
-- Name: coop_prerequisite_catalog_courses coop_prerequisite_catalog_courses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_prerequisite_catalog_courses
    ADD CONSTRAINT coop_prerequisite_catalog_courses_pkey PRIMARY KEY (id);


--
-- Name: coop_prerequisite_catalog_grants coop_prerequisite_catalog_grants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_prerequisite_catalog_grants
    ADD CONSTRAINT coop_prerequisite_catalog_grants_pkey PRIMARY KEY (id);


--
-- Name: coop_prerequisite_catalog_programs coop_prerequisite_catalog_programs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_prerequisite_catalog_programs
    ADD CONSTRAINT coop_prerequisite_catalog_programs_pkey PRIMARY KEY (program);


--
-- Name: coop_project_advisor_requests coop_project_advisor_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_project_advisor_requests
    ADD CONSTRAINT coop_project_advisor_requests_pkey PRIMARY KEY (id);


--
-- Name: coop_project_links coop_project_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_project_links
    ADD CONSTRAINT coop_project_links_pkey PRIMARY KEY (student_id, category);


--
-- Name: coop_projects coop_projects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_projects
    ADD CONSTRAINT coop_projects_pkey PRIMARY KEY (id);


--
-- Name: coop_request_academic_history coop_request_academic_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_academic_history
    ADD CONSTRAINT coop_request_academic_history_pkey PRIMARY KEY (id);


--
-- Name: coop_request_academic_states coop_request_academic_states_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_academic_states
    ADD CONSTRAINT coop_request_academic_states_pkey PRIMARY KEY (coop_request_id);


--
-- Name: coop_request_delivery_methods coop_request_delivery_methods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_delivery_methods
    ADD CONSTRAINT coop_request_delivery_methods_pkey PRIMARY KEY (id);


--
-- Name: coop_request_prerequisite_courses coop_request_prerequisite_courses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_prerequisite_courses
    ADD CONSTRAINT coop_request_prerequisite_courses_pkey PRIMARY KEY (id);


--
-- Name: coop_request_reviews coop_request_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_reviews
    ADD CONSTRAINT coop_request_reviews_pkey PRIMARY KEY (id);


--
-- Name: coop_requests coop_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_requests
    ADD CONSTRAINT coop_requests_pkey PRIMARY KEY (id);


--
-- Name: coop_request_reviews coop_reviews_reason_check; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.coop_request_reviews
    ADD CONSTRAINT coop_reviews_reason_check CHECK ((((decision)::text <> ALL ((ARRAY['reject'::character varying, 'cancel'::character varying])::text[])) OR ((reason IS NOT NULL) AND (length(TRIM(BOTH FROM reason)) > 0)))) NOT VALID;


--
-- Name: coop_request_reviews coop_reviews_transition_check; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.coop_request_reviews
    ADD CONSTRAINT coop_reviews_transition_check CHECK (((((actor_role)::text = 'student'::text) AND ((decision)::text = 'submit'::text) AND ((from_status)::text = 'new'::text) AND ((to_status)::text = 'advisor_review'::text)) OR (((actor_role)::text = ANY ((ARRAY['student'::character varying, 'department_staff'::character varying])::text[])) AND ((decision)::text = 'cancel'::text) AND ((from_status)::text = ANY ((ARRAY['submitted'::character varying, 'advisor_review'::character varying, 'staff_review'::character varying, 'department_head_review'::character varying])::text[])) AND ((to_status)::text = 'cancelled'::text)) OR (((actor_role)::text = 'teacher'::text) AND ((from_status)::text = ANY ((ARRAY['submitted'::character varying, 'advisor_review'::character varying])::text[])) AND ((((decision)::text = 'approve'::text) AND ((to_status)::text = 'department_head_review'::text)) OR (((decision)::text = 'reject'::text) AND ((to_status)::text = 'rejected'::text)))) OR (((actor_role)::text = 'department_head'::text) AND ((from_status)::text = 'department_head_review'::text) AND ((((decision)::text = 'approve'::text) AND ((to_status)::text = 'approved'::text)) OR (((decision)::text = 'reject'::text) AND ((to_status)::text = 'rejected'::text)))))) NOT VALID;


--
-- Name: coop_topic_documents coop_topic_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_documents
    ADD CONSTRAINT coop_topic_documents_pkey PRIMARY KEY (id);


--
-- Name: coop_topic_documents coop_topic_documents_storage_path_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_documents
    ADD CONSTRAINT coop_topic_documents_storage_path_key UNIQUE (storage_path);


--
-- Name: coop_topic_documents coop_topic_documents_student_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_documents
    ADD CONSTRAINT coop_topic_documents_student_id_key UNIQUE (student_id);


--
-- Name: coop_topic_exam_committee_members coop_topic_exam_committee_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exam_committee_members
    ADD CONSTRAINT coop_topic_exam_committee_members_pkey PRIMARY KEY (id);


--
-- Name: coop_topic_exam_history coop_topic_exam_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exam_history
    ADD CONSTRAINT coop_topic_exam_history_pkey PRIMARY KEY (id);


--
-- Name: coop_topic_exams coop_topic_exams_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exams
    ADD CONSTRAINT coop_topic_exams_pkey PRIMARY KEY (id);


--
-- Name: coop_topic_exams coop_topic_exams_student_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exams
    ADD CONSTRAINT coop_topic_exams_student_id_key UNIQUE (student_id);


--
-- Name: coop_work_locations coop_work_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_work_locations
    ADD CONSTRAINT coop_work_locations_pkey PRIMARY KEY (id);


--
-- Name: department_staffs department_staffs_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.department_staffs
    ADD CONSTRAINT department_staffs_email_key UNIQUE (email);


--
-- Name: department_staffs department_staffs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.department_staffs
    ADD CONSTRAINT department_staffs_pkey PRIMARY KEY (id);


--
-- Name: f05_mutation_audits f05_mutation_audits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.f05_mutation_audits
    ADD CONSTRAINT f05_mutation_audits_pkey PRIMARY KEY (id);


--
-- Name: f05_staff_permissions f05_staff_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.f05_staff_permissions
    ADD CONSTRAINT f05_staff_permissions_pkey PRIMARY KEY (department_staff_id);


--
-- Name: google_auth_requests google_auth_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.google_auth_requests
    ADD CONSTRAINT google_auth_requests_pkey PRIMARY KEY (id);


--
-- Name: google_identities google_identities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.google_identities
    ADD CONSTRAINT google_identities_pkey PRIMARY KEY (id);


--
-- Name: internship_daily_logs internship_daily_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_daily_logs
    ADD CONSTRAINT internship_daily_logs_pkey PRIMARY KEY (id);


--
-- Name: internship_daily_logs internship_daily_logs_student_id_log_date_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_daily_logs
    ADD CONSTRAINT internship_daily_logs_student_id_log_date_key UNIQUE (student_id, log_date);


--
-- Name: internship_review_tokens internship_review_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_review_tokens
    ADD CONSTRAINT internship_review_tokens_pkey PRIMARY KEY (id);


--
-- Name: internship_review_tokens internship_review_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_review_tokens
    ADD CONSTRAINT internship_review_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: internship_week_events internship_week_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_week_events
    ADD CONSTRAINT internship_week_events_pkey PRIMARY KEY (id);


--
-- Name: internship_week_events internship_week_events_week_id_version_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_week_events
    ADD CONSTRAINT internship_week_events_week_id_version_key UNIQUE (week_id, version);


--
-- Name: internship_weeks internship_weeks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_weeks
    ADD CONSTRAINT internship_weeks_pkey PRIMARY KEY (id);


--
-- Name: internship_weeks internship_weeks_student_id_week_start_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_weeks
    ADD CONSTRAINT internship_weeks_student_id_week_start_key UNIQUE (student_id, week_start);


--
-- Name: job_posting_reviews job_posting_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_posting_reviews
    ADD CONSTRAINT job_posting_reviews_pkey PRIMARY KEY (id);


--
-- Name: job_posting_work_modes job_posting_work_modes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_posting_work_modes
    ADD CONSTRAINT job_posting_work_modes_pkey PRIMARY KEY (id);


--
-- Name: job_postings job_postings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_postings
    ADD CONSTRAINT job_postings_pkey PRIMARY KEY (id);


--
-- Name: job_submissions job_submissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_submissions
    ADD CONSTRAINT job_submissions_pkey PRIMARY KEY (id);


--
-- Name: mentor_tokens mentor_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentor_tokens
    ADD CONSTRAINT mentor_tokens_pkey PRIMARY KEY (id);


--
-- Name: mentor_tokens mentor_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentor_tokens
    ADD CONSTRAINT mentor_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: mentors mentors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentors
    ADD CONSTRAINT mentors_pkey PRIMARY KEY (id);


--
-- Name: mentors mentors_student_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentors
    ADD CONSTRAINT mentors_student_id_key UNIQUE (student_id);


--
-- Name: student_files phase2a_student_file_owner_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_files
    ADD CONSTRAINT phase2a_student_file_owner_unique UNIQUE (id, student_id);


--
-- Name: company_recommendation_reviews recommendation_reviews_revision_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendation_reviews
    ADD CONSTRAINT recommendation_reviews_revision_key UNIQUE (recommendation_id, revision);


--
-- Name: company_recommendations recommendations_request_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendations
    ADD CONSTRAINT recommendations_request_key UNIQUE (coop_request_id);


--
-- Name: staff_account_audit_logs staff_account_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_account_audit_logs
    ADD CONSTRAINT staff_account_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: staff_teacher_retention_clearances staff_teacher_retention_clearances_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_teacher_retention_clearances
    ADD CONSTRAINT staff_teacher_retention_clearances_pkey PRIMARY KEY (id);


--
-- Name: student_addresses student_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_addresses
    ADD CONSTRAINT student_addresses_pkey PRIMARY KEY (id);


--
-- Name: student_addresses student_addresses_unique_0; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_addresses
    ADD CONSTRAINT student_addresses_unique_0 UNIQUE (student_id, address_type);


--
-- Name: student_close_friends student_close_friends_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_close_friends
    ADD CONSTRAINT student_close_friends_pkey PRIMARY KEY (id);


--
-- Name: student_education_records student_education_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_education_records
    ADD CONSTRAINT student_education_records_pkey PRIMARY KEY (id);


--
-- Name: student_files student_files_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_files
    ADD CONSTRAINT student_files_pkey PRIMARY KEY (id);


--
-- Name: student_files student_files_storage_path_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_files
    ADD CONSTRAINT student_files_storage_path_key UNIQUE (storage_path);


--
-- Name: student_profiles student_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_profiles
    ADD CONSTRAINT student_profiles_pkey PRIMARY KEY (id);


--
-- Name: student_profiles student_profiles_student_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_profiles
    ADD CONSTRAINT student_profiles_student_id_key UNIQUE (student_id);


--
-- Name: student_skills student_skills_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_skills
    ADD CONSTRAINT student_skills_pkey PRIMARY KEY (id);


--
-- Name: student_training_records student_training_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_training_records
    ADD CONSTRAINT student_training_records_pkey PRIMARY KEY (id);


--
-- Name: students students_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_email_key UNIQUE (email);


--
-- Name: students students_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_pkey PRIMARY KEY (id);


--
-- Name: students students_student_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_student_id_key UNIQUE (student_id);


--
-- Name: super_admins super_admins_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_email_key UNIQUE (email);


--
-- Name: super_admins super_admins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_pkey PRIMARY KEY (id);


--
-- Name: super_admins super_admins_teacher_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_teacher_id_key UNIQUE (teacher_id);


--
-- Name: supervision_appointments supervision_appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_appointments
    ADD CONSTRAINT supervision_appointments_pkey PRIMARY KEY (id);


--
-- Name: supervision_events supervision_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_events
    ADD CONSTRAINT supervision_events_pkey PRIMARY KEY (id);


--
-- Name: supervision_images supervision_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_images
    ADD CONSTRAINT supervision_images_pkey PRIMARY KEY (id);


--
-- Name: supervision_result_revisions supervision_result_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_result_revisions
    ADD CONSTRAINT supervision_result_revisions_pkey PRIMARY KEY (id);


--
-- Name: supervision_results supervision_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_results
    ADD CONSTRAINT supervision_results_pkey PRIMARY KEY (id);


--
-- Name: supervision_tokens supervision_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_tokens
    ADD CONSTRAINT supervision_tokens_pkey PRIMARY KEY (id);


--
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (key);


--
-- Name: teachers teachers_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teachers
    ADD CONSTRAINT teachers_email_key UNIQUE (email);


--
-- Name: teachers teachers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teachers
    ADD CONSTRAINT teachers_pkey PRIMARY KEY (id);


--
-- Name: coop_work_locations work_locations_request_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_work_locations
    ADD CONSTRAINT work_locations_request_key UNIQUE (coop_request_id);


--
-- Name: admin_audit_logs_created_at_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX admin_audit_logs_created_at_id ON public.admin_audit_logs USING btree (created_at, id);


--
-- Name: advisor_requests_teacher_period_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX advisor_requests_teacher_period_status ON public.coop_project_advisor_requests USING btree (requested_advisor_teacher_id, academic_period_id, status);


--
-- Name: companies_normalized_email_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX companies_normalized_email_idx ON public.companies USING btree (normalized_email);


--
-- Name: companies_normalized_name_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX companies_normalized_name_idx ON public.companies USING btree (normalized_name);


--
-- Name: companies_province_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX companies_province_idx ON public.companies USING btree (province);


--
-- Name: company_access_tokens_company_purpose_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX company_access_tokens_company_purpose_idx ON public.company_access_tokens USING btree (company_id, purpose);


--
-- Name: company_access_tokens_expires_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX company_access_tokens_expires_at_idx ON public.company_access_tokens USING btree (expires_at);


--
-- Name: company_access_tokens_token_hash_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX company_access_tokens_token_hash_uq ON public.company_access_tokens USING btree (token_hash);


--
-- Name: company_evaluations_student_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX company_evaluations_student_unique ON public.company_evaluations USING btree (student_id);


--
-- Name: company_response_history_version_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX company_response_history_version_unique ON public.company_response_history USING btree (company_response_id, version);


--
-- Name: company_responses_request_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX company_responses_request_unique ON public.company_responses USING btree (coop_request_id);


--
-- Name: coop_academic_periods_year_semester; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_academic_periods_year_semester ON public.coop_academic_periods USING btree (academic_year, semester);


--
-- Name: coop_academic_request_operation_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_academic_request_operation_unique ON public.coop_request_academic_history USING btree (coop_request_id, operation_id);


--
-- Name: coop_academic_request_revision_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_academic_request_revision_unique ON public.coop_request_academic_history USING btree (coop_request_id, revision);


--
-- Name: coop_activities_creation_key_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_activities_creation_key_key ON public.coop_activities USING btree (creation_key);


--
-- Name: coop_activity_dates; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_activity_dates ON public.coop_activities USING btree (starts_at, ends_at);


--
-- Name: coop_activity_duplicate; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_activity_duplicate ON public.coop_activities USING btree (duplicate_key) WHERE ((status)::text <> 'canceled'::text);


--
-- Name: coop_activity_history_activity_id_version_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_activity_history_activity_id_version_key ON public.coop_activity_history USING btree (activity_id, version);


--
-- Name: coop_catalog_program_code_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_catalog_program_code_unique ON public.coop_prerequisite_catalog_courses USING btree (program, course_code);


--
-- Name: coop_catalog_staff_permission_program_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_catalog_staff_permission_program_unique ON public.coop_prerequisite_catalog_grants USING btree (department_staff_id, permission, program);


--
-- Name: coop_document_revisions_version_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_document_revisions_version_unique ON public.coop_document_revisions USING btree (coop_document_id, version);


--
-- Name: coop_documents_number_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_documents_number_unique ON public.coop_documents USING btree (document_number);


--
-- Name: coop_documents_request_type_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_documents_request_type_unique ON public.coop_documents USING btree (coop_request_id, document_type);


--
-- Name: coop_prerequisites_request_code_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_prerequisites_request_code_unique ON public.coop_request_prerequisite_courses USING btree (coop_request_id, course_code);


--
-- Name: coop_projects_student_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_projects_student_unique ON public.coop_projects USING btree (student_id);


--
-- Name: coop_request_delivery_methods_coop_request_id_method; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_request_delivery_methods_coop_request_id_method ON public.coop_request_delivery_methods USING btree (coop_request_id, method);


--
-- Name: coop_requests_company_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_requests_company_id_idx ON public.coop_requests USING btree (company_id);


--
-- Name: coop_requests_job_posting_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_requests_job_posting_id_idx ON public.coop_requests USING btree (job_posting_id);


--
-- Name: coop_requests_review_queue_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_requests_review_queue_idx ON public.coop_requests USING btree (status, submitted_at);


--
-- Name: coop_requests_student_period; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_requests_student_period ON public.coop_requests USING btree (student_id, academic_period_id);


--
-- Name: coop_reviews_request_time_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_reviews_request_time_idx ON public.coop_request_reviews USING btree (coop_request_id, created_at);


--
-- Name: coop_topic_exam_committee_members_exam_id_teacher_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_topic_exam_committee_members_exam_id_teacher_id ON public.coop_topic_exam_committee_members USING btree (exam_id, teacher_id);


--
-- Name: coop_topic_exam_committee_members_teacher_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_topic_exam_committee_members_teacher_id ON public.coop_topic_exam_committee_members USING btree (teacher_id);


--
-- Name: coop_topic_exam_history_exam_id_version; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coop_topic_exam_history_exam_id_version ON public.coop_topic_exam_history USING btree (exam_id, version);


--
-- Name: coop_topic_exams_status_starts_at_ends_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coop_topic_exams_status_starts_at_ends_at ON public.coop_topic_exams USING btree (status, starts_at, ends_at);


--
-- Name: f05_audit_request_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX f05_audit_request_unique ON public.f05_mutation_audits USING btree (request_id);


--
-- Name: f05_audit_target_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX f05_audit_target_idx ON public.f05_mutation_audits USING btree (target_type, target_id, created_at);


--
-- Name: google_request_expiry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX google_request_expiry ON public.google_auth_requests USING btree (expires_at);


--
-- Name: google_staff_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX google_staff_id_unique ON public.google_identities USING btree (staff_id);


--
-- Name: google_student_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX google_student_id_unique ON public.google_identities USING btree (student_id);


--
-- Name: google_subject_actor_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX google_subject_actor_unique ON public.google_identities USING btree (subject, actor_type);


--
-- Name: google_teacher_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX google_teacher_id_unique ON public.google_identities USING btree (teacher_id);


--
-- Name: job_posting_work_modes_mode_posting_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_posting_work_modes_mode_posting_idx ON public.job_posting_work_modes USING btree (mode, job_posting_id);


--
-- Name: job_posting_work_modes_posting_mode_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX job_posting_work_modes_posting_mode_uq ON public.job_posting_work_modes USING btree (job_posting_id, mode);


--
-- Name: job_postings_browse_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_postings_browse_idx ON public.job_postings USING btree (status, category, published_at);


--
-- Name: job_postings_company_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_postings_company_id_idx ON public.job_postings USING btree (company_id);


--
-- Name: job_postings_expires_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_postings_expires_at_idx ON public.job_postings USING btree (expires_at);


--
-- Name: job_reviews_posting_time_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_reviews_posting_time_idx ON public.job_posting_reviews USING btree (job_posting_id, created_at);


--
-- Name: job_reviews_super_admin_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_reviews_super_admin_idx ON public.job_posting_reviews USING btree (super_admin_id) WHERE (super_admin_id IS NOT NULL);


--
-- Name: job_submissions_company_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_submissions_company_status_idx ON public.job_submissions USING btree (company_id, verification_status);


--
-- Name: phase2a_profile_document_current; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX phase2a_profile_document_current ON public.student_files USING btree (student_id, file_type) WHERE (is_current AND (file_type = ANY (ARRAY['transcript'::public.enum_student_files_file_type, 'national_id_copy'::public.enum_student_files_file_type, 'student_id_copy'::public.enum_student_files_file_type, 'external_profile_pdf'::public.enum_student_files_file_type])));


--
-- Name: phase2a_profile_documents_owner; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX phase2a_profile_documents_owner ON public.student_files USING btree (student_id, file_type, created_at, id) WHERE (file_type = ANY (ARRAY['transcript'::public.enum_student_files_file_type, 'national_id_copy'::public.enum_student_files_file_type, 'student_id_copy'::public.enum_student_files_file_type, 'supporting_other'::public.enum_student_files_file_type, 'external_profile_pdf'::public.enum_student_files_file_type]));


--
-- Name: project_advisor_one_current_per_student; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX project_advisor_one_current_per_student ON public.coop_project_advisor_requests USING btree (student_id) WHERE ((status)::text <> 'superseded'::text);


--
-- Name: project_advisor_teacher_pending_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX project_advisor_teacher_pending_idx ON public.coop_project_advisor_requests USING btree (requested_advisor_teacher_id, requested_at) WHERE ((status)::text = 'pending'::text);


--
-- Name: recommendation_reviews_department_staff_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX recommendation_reviews_department_staff_id_idx ON public.company_recommendation_reviews USING btree (department_staff_id) WHERE (department_staff_id IS NOT NULL);


--
-- Name: recommendation_reviews_super_admin_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX recommendation_reviews_super_admin_id_idx ON public.company_recommendation_reviews USING btree (super_admin_id) WHERE (super_admin_id IS NOT NULL);


--
-- Name: recommendations_company_state_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX recommendations_company_state_idx ON public.company_recommendations USING btree (company_id, moderation_status, updated_at, id);


--
-- Name: staff_audit_request; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX staff_audit_request ON public.staff_account_audit_logs USING btree (request_id);


--
-- Name: staff_audit_target_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX staff_audit_target_created ON public.staff_account_audit_logs USING btree (target_id, created_at, id);


--
-- Name: staff_retention_target; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX staff_retention_target ON public.staff_teacher_retention_clearances USING btree (target_id, created_at);


--
-- Name: student_close_friends_owner_0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX student_close_friends_owner_0 ON public.student_close_friends USING btree (student_id, display_order, id);


--
-- Name: student_education_records_owner_0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX student_education_records_owner_0 ON public.student_education_records USING btree (student_id, display_order, id);


--
-- Name: student_files_current_coop_project_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX student_files_current_coop_project_unique ON public.student_files USING btree (student_id, file_type) WHERE (file_type = ANY (ARRAY['coop_project_book'::public.enum_student_files_file_type, 'coop_poster'::public.enum_student_files_file_type]));


--
-- Name: student_files_one_resume_per_student; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX student_files_one_resume_per_student ON public.student_files USING btree (student_id) WHERE (file_type = 'resume'::public.enum_student_files_file_type);


--
-- Name: student_skills_owner_0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX student_skills_owner_0 ON public.student_skills USING btree (student_id, category, display_order, id);


--
-- Name: student_training_records_owner_0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX student_training_records_owner_0 ON public.student_training_records USING btree (student_id, display_order, id);


--
-- Name: students_class_advisor_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX students_class_advisor_idx ON public.students USING btree (advisor_teacher_id);


--
-- Name: supervision_appointments_request_id_visit_number_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_appointments_request_id_visit_number_key ON public.supervision_appointments USING btree (request_id, visit_number);


--
-- Name: supervision_events_appointment_id_version_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_events_appointment_id_version_key ON public.supervision_events USING btree (appointment_id, version);


--
-- Name: supervision_images_id_appointment_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_images_id_appointment_id_key ON public.supervision_images USING btree (id, appointment_id);


--
-- Name: supervision_images_storage_path_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_images_storage_path_key ON public.supervision_images USING btree (storage_path);


--
-- Name: supervision_mentor_owner; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_mentor_owner ON public.mentors USING btree (id, student_id);


--
-- Name: supervision_one_live_token; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_one_live_token ON public.supervision_tokens USING btree (appointment_id) WHERE ((revoked_at IS NULL) AND (consumed_at IS NULL));


--
-- Name: supervision_request_owner; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_request_owner ON public.coop_requests USING btree (id, student_id);


--
-- Name: supervision_result_revisions_result_id_version_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_result_revisions_result_id_version_key ON public.supervision_result_revisions USING btree (result_id, version);


--
-- Name: supervision_results_appointment_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_results_appointment_id_key ON public.supervision_results USING btree (appointment_id);


--
-- Name: supervision_student_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX supervision_student_date ON public.supervision_appointments USING btree (student_id, scheduled_at);


--
-- Name: supervision_tokens_token_hash_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX supervision_tokens_token_hash_key ON public.supervision_tokens USING btree (token_hash);


--
-- Name: admin_audit_logs admin_audit_logs_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER admin_audit_logs_immutable BEFORE DELETE OR UPDATE ON public.admin_audit_logs FOR EACH ROW EXECUTE FUNCTION public.admin_audit_log_guard();


--
-- Name: admin_audit_logs admin_audit_logs_no_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER admin_audit_logs_no_truncate BEFORE TRUNCATE ON public.admin_audit_logs FOR EACH STATEMENT EXECUTE FUNCTION public.admin_audit_log_guard();


--
-- Name: company_responses company_response_cooperation_check; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER company_response_cooperation_check BEFORE INSERT OR UPDATE ON public.company_responses FOR EACH ROW EXECUTE FUNCTION public.fitm_company_response_cooperation_check();


--
-- Name: company_response_history company_response_history_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER company_response_history_immutable BEFORE DELETE OR UPDATE ON public.company_response_history FOR EACH ROW EXECUTE FUNCTION public.fitm_company_response_history_immutable();


--
-- Name: coop_request_academic_history coop_academic_history_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER coop_academic_history_immutable BEFORE DELETE OR UPDATE ON public.coop_request_academic_history FOR EACH ROW EXECUTE FUNCTION public.coop_academic_immutable();


--
-- Name: coop_request_academic_history coop_academic_history_insert; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER coop_academic_history_insert BEFORE INSERT ON public.coop_request_academic_history FOR EACH ROW EXECUTE FUNCTION public.coop_academic_history_insert_guard();


--
-- Name: coop_request_academic_states coop_academic_revision_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER coop_academic_revision_update BEFORE UPDATE ON public.coop_request_academic_states FOR EACH ROW EXECUTE FUNCTION public.coop_academic_revision_guard();


--
-- Name: coop_request_prerequisite_courses coop_academic_snapshot_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER coop_academic_snapshot_immutable BEFORE DELETE OR UPDATE ON public.coop_request_prerequisite_courses FOR EACH ROW EXECUTE FUNCTION public.coop_academic_immutable();


--
-- Name: coop_activity_history coop_activity_history_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER coop_activity_history_immutable BEFORE DELETE OR UPDATE ON public.coop_activity_history FOR EACH ROW EXECUTE FUNCTION public.coop_activity_history_guard();


--
-- Name: coop_activities coop_activity_transition; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER coop_activity_transition BEFORE DELETE OR UPDATE ON public.coop_activities FOR EACH ROW EXECUTE FUNCTION public.coop_activity_guard();


--
-- Name: f05_mutation_audits f05_audit_immutable_rows; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER f05_audit_immutable_rows BEFORE DELETE OR UPDATE ON public.f05_mutation_audits FOR EACH ROW EXECUTE FUNCTION public.f05_audit_immutable();


--
-- Name: f05_mutation_audits f05_audit_immutable_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER f05_audit_immutable_truncate BEFORE TRUNCATE ON public.f05_mutation_audits FOR EACH STATEMENT EXECUTE FUNCTION public.f05_audit_immutable();


--
-- Name: companies f05_company_delete_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER f05_company_delete_guard BEFORE DELETE ON public.companies FOR EACH ROW EXECUTE FUNCTION public.f05_resource_delete_guard();


--
-- Name: job_postings f05_job_delete_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER f05_job_delete_guard BEFORE DELETE ON public.job_postings FOR EACH ROW EXECUTE FUNCTION public.f05_resource_delete_guard();


--
-- Name: internship_week_events internship_history_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER internship_history_immutable BEFORE DELETE OR UPDATE ON public.internship_week_events FOR EACH ROW EXECUTE FUNCTION public.internship_history_guard();


--
-- Name: internship_daily_logs internship_log_freeze; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER internship_log_freeze BEFORE INSERT OR DELETE OR UPDATE ON public.internship_daily_logs FOR EACH ROW EXECUTE FUNCTION public.internship_log_guard();


--
-- Name: internship_weeks internship_week_transition; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER internship_week_transition BEFORE DELETE OR UPDATE ON public.internship_weeks FOR EACH ROW EXECUTE FUNCTION public.internship_week_guard();


--
-- Name: company_recommendation_reviews recommendation_reviews_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER recommendation_reviews_immutable BEFORE DELETE OR UPDATE ON public.company_recommendation_reviews FOR EACH ROW EXECUTE FUNCTION public.recommendation_review_history_guard();


--
-- Name: company_recommendation_reviews recommendation_reviews_no_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER recommendation_reviews_no_truncate BEFORE TRUNCATE ON public.company_recommendation_reviews FOR EACH STATEMENT EXECUTE FUNCTION public.recommendation_review_history_guard();


--
-- Name: staff_account_audit_logs staff_account_audit_logs_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER staff_account_audit_logs_immutable BEFORE DELETE OR UPDATE ON public.staff_account_audit_logs FOR EACH ROW EXECUTE FUNCTION public.staff_account_history_guard();


--
-- Name: staff_account_audit_logs staff_account_audit_logs_no_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER staff_account_audit_logs_no_truncate BEFORE TRUNCATE ON public.staff_account_audit_logs FOR EACH STATEMENT EXECUTE FUNCTION public.staff_account_history_guard();


--
-- Name: staff_teacher_retention_clearances staff_teacher_retention_clearances_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER staff_teacher_retention_clearances_immutable BEFORE DELETE OR UPDATE ON public.staff_teacher_retention_clearances FOR EACH ROW EXECUTE FUNCTION public.staff_account_history_guard();


--
-- Name: staff_teacher_retention_clearances staff_teacher_retention_clearances_no_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER staff_teacher_retention_clearances_no_truncate BEFORE TRUNCATE ON public.staff_teacher_retention_clearances FOR EACH STATEMENT EXECUTE FUNCTION public.staff_account_history_guard();


--
-- Name: supervision_appointments supervision_appointment_transition; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supervision_appointment_transition BEFORE DELETE OR UPDATE ON public.supervision_appointments FOR EACH ROW EXECUTE FUNCTION public.supervision_appointment_guard();


--
-- Name: supervision_events supervision_history_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supervision_history_immutable BEFORE DELETE OR UPDATE ON public.supervision_events FOR EACH ROW EXECUTE FUNCTION public.supervision_history_guard();


--
-- Name: supervision_images supervision_images_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supervision_images_immutable BEFORE DELETE OR UPDATE ON public.supervision_images FOR EACH ROW EXECUTE FUNCTION public.supervision_history_guard();


--
-- Name: supervision_appointments supervision_result_appointment_lock; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supervision_result_appointment_lock BEFORE UPDATE ON public.supervision_appointments FOR EACH ROW EXECUTE FUNCTION public.supervision_result_appointment_guard();


--
-- Name: supervision_result_revisions supervision_result_history_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supervision_result_history_immutable BEFORE DELETE OR UPDATE ON public.supervision_result_revisions FOR EACH ROW EXECUTE FUNCTION public.supervision_history_guard();


--
-- Name: supervision_results supervision_result_transition; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supervision_result_transition BEFORE INSERT OR DELETE OR UPDATE ON public.supervision_results FOR EACH ROW EXECUTE FUNCTION public.supervision_result_guard();


--
-- Name: admin_audit_logs admin_audit_logs_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_audit_logs
    ADD CONSTRAINT admin_audit_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.super_admins(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: company_access_tokens company_access_tokens_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_access_tokens
    ADD CONSTRAINT company_access_tokens_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_access_tokens company_access_tokens_job_submission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_access_tokens
    ADD CONSTRAINT company_access_tokens_job_submission_id_fkey FOREIGN KEY (job_submission_id) REFERENCES public.job_submissions(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_evaluations company_evaluations_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_evaluations
    ADD CONSTRAINT company_evaluations_mentor_id_fkey FOREIGN KEY (mentor_id) REFERENCES public.mentors(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: company_evaluations company_evaluations_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_evaluations
    ADD CONSTRAINT company_evaluations_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: company_response_history company_response_history_company_response_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_response_history
    ADD CONSTRAINT company_response_history_company_response_id_fkey FOREIGN KEY (company_response_id) REFERENCES public.company_responses(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_response_history company_response_history_cooperation_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_response_history
    ADD CONSTRAINT company_response_history_cooperation_document_id_fkey FOREIGN KEY (cooperation_document_id) REFERENCES public.coop_documents(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_response_history company_response_history_cooperation_revision_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_response_history
    ADD CONSTRAINT company_response_history_cooperation_revision_fk FOREIGN KEY (cooperation_document_id, cooperation_version) REFERENCES public.coop_document_revisions(coop_document_id, version) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: company_response_history company_response_history_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_response_history
    ADD CONSTRAINT company_response_history_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_responses company_responses_coop_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_responses
    ADD CONSTRAINT company_responses_coop_request_id_fkey FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_responses company_responses_cooperation_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_responses
    ADD CONSTRAINT company_responses_cooperation_document_id_fkey FOREIGN KEY (cooperation_document_id) REFERENCES public.coop_documents(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_responses company_responses_cooperation_revision_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_responses
    ADD CONSTRAINT company_responses_cooperation_revision_fk FOREIGN KEY (cooperation_document_id, cooperation_version) REFERENCES public.coop_document_revisions(coop_document_id, version) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: company_responses company_responses_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_responses
    ADD CONSTRAINT company_responses_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_activities coop_activities_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_activities
    ADD CONSTRAINT coop_activities_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.department_staffs(id) ON DELETE RESTRICT;


--
-- Name: coop_activities coop_activities_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_activities
    ADD CONSTRAINT coop_activities_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.department_staffs(id) ON DELETE RESTRICT;


--
-- Name: coop_activity_history coop_activity_history_activity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_activity_history
    ADD CONSTRAINT coop_activity_history_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.coop_activities(id) ON DELETE RESTRICT;


--
-- Name: coop_activity_history coop_activity_history_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_activity_history
    ADD CONSTRAINT coop_activity_history_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES public.department_staffs(id) ON DELETE RESTRICT;


--
-- Name: coop_document_revisions coop_document_revisions_coop_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_document_revisions
    ADD CONSTRAINT coop_document_revisions_coop_document_id_fkey FOREIGN KEY (coop_document_id) REFERENCES public.coop_documents(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_document_revisions coop_document_revisions_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_document_revisions
    ADD CONSTRAINT coop_document_revisions_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_documents coop_documents_coop_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_documents
    ADD CONSTRAINT coop_documents_coop_request_id_fkey FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_documents coop_documents_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_documents
    ADD CONSTRAINT coop_documents_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_documents coop_documents_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_documents
    ADD CONSTRAINT coop_documents_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_prerequisite_catalog_courses coop_prerequisite_catalog_courses_program_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_prerequisite_catalog_courses
    ADD CONSTRAINT coop_prerequisite_catalog_courses_program_fkey FOREIGN KEY (program) REFERENCES public.coop_prerequisite_catalog_programs(program) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_prerequisite_catalog_courses coop_prerequisite_catalog_courses_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_prerequisite_catalog_courses
    ADD CONSTRAINT coop_prerequisite_catalog_courses_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_prerequisite_catalog_grants coop_prerequisite_catalog_grants_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_prerequisite_catalog_grants
    ADD CONSTRAINT coop_prerequisite_catalog_grants_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_prerequisite_catalog_grants coop_prerequisite_catalog_grants_program_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_prerequisite_catalog_grants
    ADD CONSTRAINT coop_prerequisite_catalog_grants_program_fkey FOREIGN KEY (program) REFERENCES public.coop_prerequisite_catalog_programs(program) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_project_advisor_requests coop_project_advisor_requests_academic_period_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_project_advisor_requests
    ADD CONSTRAINT coop_project_advisor_requests_academic_period_id_fkey FOREIGN KEY (academic_period_id) REFERENCES public.coop_academic_periods(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_project_advisor_requests coop_project_advisor_requests_requested_advisor_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_project_advisor_requests
    ADD CONSTRAINT coop_project_advisor_requests_requested_advisor_teacher_id_fkey FOREIGN KEY (requested_advisor_teacher_id) REFERENCES public.teachers(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_project_advisor_requests coop_project_advisor_requests_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_project_advisor_requests
    ADD CONSTRAINT coop_project_advisor_requests_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_project_links coop_project_links_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_project_links
    ADD CONSTRAINT coop_project_links_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_projects coop_projects_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_projects
    ADD CONSTRAINT coop_projects_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_request_academic_history coop_request_academic_history_actor_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_academic_history
    ADD CONSTRAINT coop_request_academic_history_actor_student_id_fkey FOREIGN KEY (actor_student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_request_academic_history coop_request_academic_history_coop_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_academic_history
    ADD CONSTRAINT coop_request_academic_history_coop_request_id_fkey FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_request_academic_history coop_request_academic_history_prerequisite_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_academic_history
    ADD CONSTRAINT coop_request_academic_history_prerequisite_course_id_fkey FOREIGN KEY (prerequisite_course_id) REFERENCES public.coop_request_prerequisite_courses(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_request_academic_states coop_request_academic_states_coop_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_academic_states
    ADD CONSTRAINT coop_request_academic_states_coop_request_id_fkey FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_request_delivery_methods coop_request_delivery_methods_coop_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_delivery_methods
    ADD CONSTRAINT coop_request_delivery_methods_coop_request_id_fkey FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_request_prerequisite_courses coop_request_prerequisite_courses_coop_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_prerequisite_courses
    ADD CONSTRAINT coop_request_prerequisite_courses_coop_request_id_fkey FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_request_reviews coop_request_reviews_coop_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_reviews
    ADD CONSTRAINT coop_request_reviews_coop_request_id_fkey FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_request_reviews coop_request_reviews_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_reviews
    ADD CONSTRAINT coop_request_reviews_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_request_reviews coop_request_reviews_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_reviews
    ADD CONSTRAINT coop_request_reviews_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_request_reviews coop_request_reviews_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_request_reviews
    ADD CONSTRAINT coop_request_reviews_teacher_id_fkey FOREIGN KEY (teacher_id) REFERENCES public.teachers(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_requests coop_requests_academic_period_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_requests
    ADD CONSTRAINT coop_requests_academic_period_id_fkey FOREIGN KEY (academic_period_id) REFERENCES public.coop_academic_periods(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_requests coop_requests_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_requests
    ADD CONSTRAINT coop_requests_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_requests coop_requests_job_posting_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_requests
    ADD CONSTRAINT coop_requests_job_posting_id_fkey FOREIGN KEY (job_posting_id) REFERENCES public.job_postings(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_requests coop_requests_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_requests
    ADD CONSTRAINT coop_requests_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_topic_documents coop_topic_documents_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_documents
    ADD CONSTRAINT coop_topic_documents_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_topic_exam_committee_members coop_topic_exam_committee_members_exam_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exam_committee_members
    ADD CONSTRAINT coop_topic_exam_committee_members_exam_id_fkey FOREIGN KEY (exam_id) REFERENCES public.coop_topic_exams(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_topic_exam_committee_members coop_topic_exam_committee_members_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exam_committee_members
    ADD CONSTRAINT coop_topic_exam_committee_members_teacher_id_fkey FOREIGN KEY (teacher_id) REFERENCES public.teachers(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_topic_exam_history coop_topic_exam_history_exam_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exam_history
    ADD CONSTRAINT coop_topic_exam_history_exam_id_fkey FOREIGN KEY (exam_id) REFERENCES public.coop_topic_exams(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: coop_topic_exams coop_topic_exams_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exams
    ADD CONSTRAINT coop_topic_exams_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.coop_projects(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: coop_topic_exams coop_topic_exams_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_topic_exams
    ADD CONSTRAINT coop_topic_exams_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: f05_mutation_audits f05_mutation_audits_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.f05_mutation_audits
    ADD CONSTRAINT f05_mutation_audits_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: f05_mutation_audits f05_mutation_audits_super_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.f05_mutation_audits
    ADD CONSTRAINT f05_mutation_audits_super_admin_id_fkey FOREIGN KEY (super_admin_id) REFERENCES public.super_admins(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: f05_staff_permissions f05_staff_permissions_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.f05_staff_permissions
    ADD CONSTRAINT f05_staff_permissions_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: f05_staff_permissions f05_staff_permissions_granted_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.f05_staff_permissions
    ADD CONSTRAINT f05_staff_permissions_granted_by_fkey FOREIGN KEY (granted_by) REFERENCES public.super_admins(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: google_identities google_identities_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.google_identities
    ADD CONSTRAINT google_identities_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: google_identities google_identities_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.google_identities
    ADD CONSTRAINT google_identities_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: google_identities google_identities_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.google_identities
    ADD CONSTRAINT google_identities_teacher_id_fkey FOREIGN KEY (teacher_id) REFERENCES public.teachers(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: internship_daily_logs internship_daily_logs_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_daily_logs
    ADD CONSTRAINT internship_daily_logs_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON DELETE RESTRICT;


--
-- Name: internship_review_tokens internship_review_tokens_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_review_tokens
    ADD CONSTRAINT internship_review_tokens_mentor_id_fkey FOREIGN KEY (mentor_id) REFERENCES public.mentors(id) ON DELETE CASCADE;


--
-- Name: internship_review_tokens internship_review_tokens_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_review_tokens
    ADD CONSTRAINT internship_review_tokens_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON DELETE CASCADE;


--
-- Name: internship_week_events internship_week_events_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_week_events
    ADD CONSTRAINT internship_week_events_mentor_id_fkey FOREIGN KEY (mentor_id) REFERENCES public.mentors(id) ON DELETE RESTRICT;


--
-- Name: internship_week_events internship_week_events_week_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_week_events
    ADD CONSTRAINT internship_week_events_week_id_fkey FOREIGN KEY (week_id) REFERENCES public.internship_weeks(id) ON DELETE RESTRICT;


--
-- Name: internship_weeks internship_weeks_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_weeks
    ADD CONSTRAINT internship_weeks_mentor_id_fkey FOREIGN KEY (mentor_id) REFERENCES public.mentors(id) ON DELETE RESTRICT;


--
-- Name: internship_weeks internship_weeks_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.internship_weeks
    ADD CONSTRAINT internship_weeks_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON DELETE RESTRICT;


--
-- Name: job_posting_reviews job_posting_reviews_department_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_posting_reviews
    ADD CONSTRAINT job_posting_reviews_department_staff_id_fkey FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: job_posting_reviews job_posting_reviews_job_posting_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_posting_reviews
    ADD CONSTRAINT job_posting_reviews_job_posting_id_fkey FOREIGN KEY (job_posting_id) REFERENCES public.job_postings(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: job_posting_work_modes job_posting_work_modes_job_posting_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_posting_work_modes
    ADD CONSTRAINT job_posting_work_modes_job_posting_id_fkey FOREIGN KEY (job_posting_id) REFERENCES public.job_postings(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: job_postings job_postings_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_postings
    ADD CONSTRAINT job_postings_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: job_postings job_postings_submission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_postings
    ADD CONSTRAINT job_postings_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES public.job_submissions(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: job_posting_reviews job_reviews_super_admin_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_posting_reviews
    ADD CONSTRAINT job_reviews_super_admin_fk FOREIGN KEY (super_admin_id) REFERENCES public.super_admins(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: job_submissions job_submissions_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_submissions
    ADD CONSTRAINT job_submissions_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: mentor_tokens mentor_tokens_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentor_tokens
    ADD CONSTRAINT mentor_tokens_mentor_id_fkey FOREIGN KEY (mentor_id) REFERENCES public.mentors(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: mentors mentors_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentors
    ADD CONSTRAINT mentors_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: student_files phase2a_supersedes_owner; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_files
    ADD CONSTRAINT phase2a_supersedes_owner FOREIGN KEY (supersedes_file_id, student_id) REFERENCES public.student_files(id, student_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: company_recommendation_reviews recommendation_reviews_admin_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendation_reviews
    ADD CONSTRAINT recommendation_reviews_admin_fk FOREIGN KEY (super_admin_id) REFERENCES public.super_admins(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_recommendation_reviews recommendation_reviews_recommendation_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendation_reviews
    ADD CONSTRAINT recommendation_reviews_recommendation_fk FOREIGN KEY (recommendation_id) REFERENCES public.company_recommendations(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_recommendation_reviews recommendation_reviews_staff_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendation_reviews
    ADD CONSTRAINT recommendation_reviews_staff_fk FOREIGN KEY (department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_recommendations recommendations_company_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendations
    ADD CONSTRAINT recommendations_company_fk FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: company_recommendations recommendations_request_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_recommendations
    ADD CONSTRAINT recommendations_request_fk FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: staff_account_audit_logs staff_account_audit_logs_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_account_audit_logs
    ADD CONSTRAINT staff_account_audit_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.department_staffs(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: staff_teacher_retention_clearances staff_teacher_retention_clearances_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_teacher_retention_clearances
    ADD CONSTRAINT staff_teacher_retention_clearances_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES public.super_admins(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: student_addresses student_addresses_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_addresses
    ADD CONSTRAINT student_addresses_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE RESTRICT ON DELETE CASCADE;


--
-- Name: student_close_friends student_close_friends_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_close_friends
    ADD CONSTRAINT student_close_friends_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE RESTRICT ON DELETE CASCADE;


--
-- Name: student_education_records student_education_records_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_education_records
    ADD CONSTRAINT student_education_records_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE RESTRICT ON DELETE CASCADE;


--
-- Name: student_files student_files_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_files
    ADD CONSTRAINT student_files_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: student_profiles student_profiles_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_profiles
    ADD CONSTRAINT student_profiles_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: student_skills student_skills_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_skills
    ADD CONSTRAINT student_skills_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE RESTRICT ON DELETE CASCADE;


--
-- Name: student_training_records student_training_records_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student_training_records
    ADD CONSTRAINT student_training_records_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON UPDATE RESTRICT ON DELETE CASCADE;


--
-- Name: students students_advisor_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_advisor_teacher_id_fkey FOREIGN KEY (advisor_teacher_id) REFERENCES public.teachers(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: students students_coop_advisor_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_coop_advisor_teacher_id_fkey FOREIGN KEY (coop_advisor_teacher_id) REFERENCES public.teachers(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: super_admins super_admins_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_teacher_id_fkey FOREIGN KEY (teacher_id) REFERENCES public.teachers(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: supervision_appointments supervision_appointments_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_appointments
    ADD CONSTRAINT supervision_appointments_mentor_id_fkey FOREIGN KEY (mentor_id) REFERENCES public.mentors(id) ON DELETE RESTRICT;


--
-- Name: supervision_appointments supervision_appointments_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_appointments
    ADD CONSTRAINT supervision_appointments_request_id_fkey FOREIGN KEY (request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: supervision_appointments supervision_appointments_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_appointments
    ADD CONSTRAINT supervision_appointments_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON DELETE RESTRICT;


--
-- Name: supervision_appointments supervision_appointments_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_appointments
    ADD CONSTRAINT supervision_appointments_teacher_id_fkey FOREIGN KEY (teacher_id) REFERENCES public.teachers(id) ON DELETE RESTRICT;


--
-- Name: supervision_events supervision_events_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_events
    ADD CONSTRAINT supervision_events_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.supervision_appointments(id) ON DELETE RESTRICT;


--
-- Name: supervision_events supervision_events_teacher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_events
    ADD CONSTRAINT supervision_events_teacher_id_fkey FOREIGN KEY (teacher_id) REFERENCES public.teachers(id) ON DELETE RESTRICT;


--
-- Name: supervision_images supervision_images_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_images
    ADD CONSTRAINT supervision_images_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.supervision_appointments(id) ON DELETE RESTRICT;


--
-- Name: supervision_appointments supervision_mentor_owner_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_appointments
    ADD CONSTRAINT supervision_mentor_owner_fk FOREIGN KEY (mentor_id, student_id) REFERENCES public.mentors(id, student_id) ON DELETE RESTRICT;


--
-- Name: supervision_appointments supervision_request_owner_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_appointments
    ADD CONSTRAINT supervision_request_owner_fk FOREIGN KEY (request_id, student_id) REFERENCES public.coop_requests(id, student_id) ON DELETE RESTRICT;


--
-- Name: supervision_result_revisions supervision_result_revisions_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_result_revisions
    ADD CONSTRAINT supervision_result_revisions_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.teachers(id) ON DELETE RESTRICT;


--
-- Name: supervision_result_revisions supervision_result_revisions_result_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_result_revisions
    ADD CONSTRAINT supervision_result_revisions_result_id_fkey FOREIGN KEY (result_id) REFERENCES public.supervision_results(id) ON DELETE RESTRICT;


--
-- Name: supervision_results supervision_results_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_results
    ADD CONSTRAINT supervision_results_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.supervision_appointments(id) ON DELETE RESTRICT;


--
-- Name: supervision_results supervision_results_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_results
    ADD CONSTRAINT supervision_results_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.teachers(id) ON DELETE RESTRICT;


--
-- Name: supervision_results supervision_results_owner_93; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_results
    ADD CONSTRAINT supervision_results_owner_93 FOREIGN KEY (image_1_id, appointment_id) REFERENCES public.supervision_images(id, appointment_id) ON DELETE RESTRICT;


--
-- Name: supervision_results supervision_results_owner_94; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_results
    ADD CONSTRAINT supervision_results_owner_94 FOREIGN KEY (image_2_id, appointment_id) REFERENCES public.supervision_images(id, appointment_id) ON DELETE RESTRICT;


--
-- Name: supervision_tokens supervision_tokens_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supervision_tokens
    ADD CONSTRAINT supervision_tokens_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.supervision_appointments(id) ON DELETE CASCADE;


--
-- Name: system_settings system_settings_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.super_admins(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: coop_work_locations work_locations_request_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coop_work_locations
    ADD CONSTRAINT work_locations_request_fk FOREIGN KEY (coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict bQZuOdza0nHTE0nWKYxL3EuNmjzQPSLySJ9Gj9bcH5NNmbVmlN7edtH3b4bogfM

