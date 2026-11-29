-- Fresh installation final definition includes the separately applied U+0085 forward fix.
-- FINAL ACTIVATION: explicitly authorized 29 November 2026; execute only after fresh local preflight.
-- Independent transaction; company identity, consent and genuine moderation. No S12 backfill.
BEGIN;
SET LOCAL lock_timeout='5s'; SET LOCAL statement_timeout='60s';
SET LOCAL search_path=pg_catalog,public;
DO $s19$
DECLARE request_id_column smallint; before_rows bigint;
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  IF to_regclass('public.coop_requests') IS NULL THEN RAISE EXCEPTION 'Existing request table unavailable'; END IF;
  IF to_regclass('public.company_recommendations') IS NOT NULL THEN RAISE EXCEPTION 'Candidate table already exists; inspect definitions instead of rerunning'; END IF;
  LOCK TABLE public.coop_requests IN SHARE MODE;
  SELECT attnum INTO request_id_column FROM pg_attribute WHERE attrelid='public.coop_requests'::regclass
    AND attname='id' AND atttypid='uuid'::regtype AND attnotnull AND NOT attisdropped;
  IF request_id_column IS NULL OR NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.coop_requests'::regclass
    AND contype='p' AND convalidated AND conkey=ARRAY[request_id_column]::smallint[]) THEN RAISE EXCEPTION 'Expected existing UUID request primary key'; END IF;
  IF (SELECT count(*) FROM information_schema.columns WHERE table_schema='public' AND table_name='coop_requests'
       AND ((column_name IN ('student_id','company_id') AND data_type='uuid') OR (column_name IN ('work_start_date','work_end_date') AND data_type='date')
        OR (column_name='started_at' AND data_type='timestamp with time zone') OR (column_name='status' AND data_type='USER-DEFINED')))<>6 THEN
    RAISE EXCEPTION 'Request experience baseline differs; inspect source/schema'; END IF;
  IF to_regclass('public.company_recommendation_reviews') IS NOT NULL OR to_regprocedure('public.recommendation_review_history_guard()') IS NOT NULL THEN RAISE EXCEPTION 'Partial S19 deployment requires forward review'; END IF;
  SELECT count(*) INTO before_rows FROM public.coop_requests;
  CREATE TABLE public.company_recommendations (
    id uuid PRIMARY KEY,coop_request_id uuid NOT NULL,company_id uuid NOT NULL,
    recommendation text NOT NULL,reason text NOT NULL,version integer NOT NULL DEFAULT 1,
    publication_consent boolean NOT NULL DEFAULT false,consented_at timestamptz,
    moderation_status text NOT NULL DEFAULT 'private',approved_version integer,moderated_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT recommendations_request_key UNIQUE(coop_request_id),
    CONSTRAINT recommendations_request_fk FOREIGN KEY(coop_request_id) REFERENCES public.coop_requests(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT recommendations_company_fk FOREIGN KEY(company_id) REFERENCES public.companies(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT recommendations_version_check CHECK (version > 0),
    CONSTRAINT recommendations_value_check CHECK (recommendation IN ('recommended','not_recommended','unsure')),
    CONSTRAINT recommendations_reason_check CHECK (char_length(btrim(reason,U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000\FEFF')) > 0 AND char_length(reason) <= 2000 AND reason !~ '[\x01-\x08\x0B\x0C\x0E-\x1F\x7F]'),
    CONSTRAINT recommendations_consent_check CHECK ((publication_consent AND consented_at IS NOT NULL) OR (NOT publication_consent AND consented_at IS NULL)),
    CONSTRAINT recommendations_moderation_check CHECK ((NOT publication_consent AND moderation_status='private' AND approved_version IS NULL AND moderated_at IS NULL) OR (publication_consent AND ((moderation_status='pending_review' AND approved_version IS NULL AND moderated_at IS NULL) OR (moderation_status='approved' AND approved_version IS NOT NULL AND approved_version=version AND moderated_at IS NOT NULL) OR (moderation_status='rejected' AND approved_version IS NULL AND moderated_at IS NOT NULL))))
  );
  CREATE INDEX recommendations_company_state_idx ON public.company_recommendations(company_id,moderation_status,updated_at,id);
  CREATE TABLE public.company_recommendation_reviews (
    id uuid PRIMARY KEY,recommendation_id uuid NOT NULL,revision integer NOT NULL,
    department_staff_id uuid,super_admin_id uuid,decision text NOT NULL,reason text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT recommendation_reviews_revision_key UNIQUE(recommendation_id,revision),
    CONSTRAINT recommendation_reviews_recommendation_fk FOREIGN KEY(recommendation_id) REFERENCES public.company_recommendations(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT recommendation_reviews_staff_fk FOREIGN KEY(department_staff_id) REFERENCES public.department_staffs(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT recommendation_reviews_admin_fk FOREIGN KEY(super_admin_id) REFERENCES public.super_admins(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT recommendation_reviews_version_check CHECK (revision > 0),
    CONSTRAINT recommendation_reviews_actor_check CHECK ((department_staff_id IS NOT NULL AND super_admin_id IS NULL) OR (department_staff_id IS NULL AND super_admin_id IS NOT NULL)),
    CONSTRAINT recommendation_reviews_decision_check CHECK (decision IN ('approve','reject') AND (reason IS NULL OR char_length(reason)<=2000) AND (decision<>'reject' OR (reason IS NOT NULL AND char_length(btrim(reason))>0)))
  );
  CREATE INDEX recommendation_reviews_department_staff_id_idx ON public.company_recommendation_reviews(department_staff_id) WHERE department_staff_id IS NOT NULL;
  CREATE INDEX recommendation_reviews_super_admin_id_idx ON public.company_recommendation_reviews(super_admin_id) WHERE super_admin_id IS NOT NULL;
  IF (SELECT count(*) FROM public.coop_requests)<>before_rows THEN RAISE EXCEPTION 'Existing request row count changed'; END IF;
END;
$s19$;
CREATE OR REPLACE FUNCTION public.recommendation_review_history_guard() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'Recommendation moderation history is append-only'; END; $$;
CREATE TRIGGER recommendation_reviews_immutable BEFORE UPDATE OR DELETE ON public.company_recommendation_reviews FOR EACH ROW EXECUTE FUNCTION public.recommendation_review_history_guard();
CREATE TRIGGER recommendation_reviews_no_truncate BEFORE TRUNCATE ON public.company_recommendation_reviews FOR EACH STATEMENT EXECUTE FUNCTION public.recommendation_review_history_guard();
COMMIT;
