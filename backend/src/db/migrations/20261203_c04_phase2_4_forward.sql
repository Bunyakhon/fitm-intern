-- NEW forward-only PROPOSAL: Phase 1 was applied already; never edit/reapply it.
-- No seed, backfill, account changes, grants, status transitions or backup.
-- Requires independently reviewed preflight checksum; never derives expected from actual automatically.
\if :{?c04_grant_check_md5}
\else
\echo 'Missing c04_grant_check_md5: review the read-only preflight raw CHECK first.'
\quit 3
\endif
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='120s';
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF;
END $$;
SELECT pg_advisory_xact_lock(624120304);
LOCK TABLE public.coop_requests, public.coop_request_prerequisite_courses, public.coop_request_academic_states, public.coop_request_academic_history, public.coop_request_reviews, public.coop_academic_periods, public.coop_prerequisite_catalog_courses, public.coop_prerequisite_catalog_grants, public.coop_prerequisite_catalog_programs, public.coop_eligibility_criteria_sets IN ACCESS EXCLUSIVE MODE;
DO $$ BEGIN
  IF to_regclass('public.coop_request_eligibility_reviews') IS NOT NULL
    OR EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid='public.coop_requests'::regclass AND attname IN ('eligibility_criteria_snapshot','eligibility_criteria_set_id') AND NOT attisdropped)
    OR to_regprocedure('public.c04_request_snapshot_guard()') IS NOT NULL OR to_regprocedure('public.c04_review_insert_guard()') IS NOT NULL THEN
    RAISE EXCEPTION 'Already applied or partial C04 Phase 2-4 installation; do not reapply';
  END IF;
  IF to_regclass('public.coop_eligibility_criteria_sets') IS NULL OR to_regprocedure('public.coop_academic_immutable()') IS NULL THEN RAISE EXCEPTION 'Required Phase 1 / academic history contract missing'; END IF;
END $$;
DO $$ DECLARE actual text; BEGIN
 SELECT replace(prosrc,E'\r\n',E'\n') INTO actual FROM pg_proc WHERE oid=to_regprocedure('public.coop_academic_immutable()') AND prorettype='trigger'::regtype AND prolang=(SELECT oid FROM pg_language WHERE lanname='plpgsql');
 IF actual IS DISTINCT FROM $c04_immutable_expected$BEGIN RAISE EXCEPTION 'Submitted course snapshots and academic history are immutable' USING ERRCODE='23514'; END$c04_immutable_expected$ THEN RAISE EXCEPTION 'Academic append-only function drift'; END IF;
END $$;
SELECT set_config('c04.expected_grant_check_md5', :'c04_grant_check_md5', true);
DO $$ DECLARE actual record; BEGIN
 SELECT * INTO actual FROM (SELECT c.oid,pg_get_expr(c.conbin,c.conrelid) AS expression,md5(pg_get_expr(c.conbin,c.conrelid)) AS reviewed_expression_md5,c.convalidated,
 ARRAY(SELECT a.attname::text FROM unnest(c.conkey) k(n) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY a.attname) AS columns
 FROM pg_constraint c WHERE c.conrelid='public.coop_prerequisite_catalog_grants'::regclass AND c.conname='coop_catalog_grant_permission_check' AND c.contype='c') checked;
 IF actual.oid IS NULL OR actual.convalidated IS DISTINCT FROM true OR actual.columns IS DISTINCT FROM ARRAY['permission','program']::text[]
   OR current_setting('c04.expected_grant_check_md5') !~ '^[0-9a-f]{32}$'
   OR actual.reviewed_expression_md5 IS DISTINCT FROM current_setting('c04.expected_grant_check_md5') THEN RAISE EXCEPTION 'Grant CHECK drift from user-reviewed preflight'; END IF;
END $$;
CREATE TEMP TABLE c04_phase24_preservation(resource text PRIMARY KEY,rows bigint,fingerprint text) ON COMMIT DROP;
DO $$ DECLARE name text; n bigint; digest text; BEGIN
 FOREACH name IN ARRAY ARRAY['coop_requests','coop_request_prerequisite_courses','coop_request_academic_states','coop_request_academic_history','coop_request_reviews','coop_academic_periods','coop_prerequisite_catalog_courses','coop_prerequisite_catalog_grants','coop_prerequisite_catalog_programs','coop_eligibility_criteria_sets'] LOOP
  EXECUTE format('SELECT count(*),md5(coalesce(string_agg((to_jsonb(t)-''eligibility_criteria_snapshot''-''eligibility_criteria_set_id'')::text,'''' ORDER BY (to_jsonb(t)-''eligibility_criteria_snapshot''-''eligibility_criteria_set_id'')::text),'''')) FROM public.%I t',name) INTO n,digest;
  INSERT INTO c04_phase24_preservation VALUES(name,n,digest);
 END LOOP;
END $$;
ALTER TABLE public.coop_requests ADD COLUMN eligibility_criteria_snapshot jsonb, ADD COLUMN eligibility_criteria_set_id uuid;
ALTER TABLE public.coop_requests ADD CONSTRAINT c04_request_criteria_fk FOREIGN KEY (eligibility_criteria_set_id) REFERENCES public.coop_eligibility_criteria_sets(id) ON UPDATE RESTRICT ON DELETE RESTRICT;
CREATE TABLE public.coop_request_eligibility_reviews (
 id uuid PRIMARY KEY,coop_request_id uuid NOT NULL,department_staff_id uuid NOT NULL,
 revision integer NOT NULL,academic_revision integer NOT NULL,criteria_revision integer NOT NULL,
 decision varchar(16) NOT NULL,reason varchar(2000) NOT NULL,operation_id uuid NOT NULL,created_at timestamptz NOT NULL DEFAULT now(),
 CONSTRAINT c04_review_request_fk FOREIGN KEY(coop_request_id) REFERENCES public.coop_requests(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 CONSTRAINT c04_review_staff_fk FOREIGN KEY(department_staff_id) REFERENCES public.department_staffs(id) ON UPDATE RESTRICT ON DELETE RESTRICT
);
CREATE UNIQUE INDEX c04_review_revision_unique ON public.coop_request_eligibility_reviews(coop_request_id,revision);
CREATE UNIQUE INDEX c04_review_operation_unique ON public.coop_request_eligibility_reviews(coop_request_id,operation_id);
CREATE UNIQUE INDEX c04_review_academic_unique ON public.coop_request_eligibility_reviews(coop_request_id,academic_revision,criteria_revision);
ALTER TABLE public.coop_requests ADD CONSTRAINT c04_request_snapshot_pair CHECK ((eligibility_criteria_set_id IS NULL AND eligibility_criteria_snapshot IS NULL) OR (eligibility_criteria_set_id IS NOT NULL AND eligibility_criteria_snapshot IS NOT NULL AND jsonb_typeof(eligibility_criteria_snapshot)='object' AND eligibility_criteria_snapshot ? 'id' AND (eligibility_criteria_snapshot->>'id') IS NOT NULL AND (eligibility_criteria_snapshot->>'id')::uuid=eligibility_criteria_set_id));
ALTER TABLE public.coop_request_eligibility_reviews ADD CONSTRAINT c04_review_values CHECK (revision>0 AND academic_revision>=0 AND criteria_revision>0 AND decision IN ('verify','return') AND length(btrim(reason))>0);
ALTER TABLE public.coop_prerequisite_catalog_grants DROP CONSTRAINT coop_catalog_grant_permission_check,
 ADD CONSTRAINT coop_catalog_grant_permission_check CHECK(program IN ('IT','INE') AND permission IN ('coop_prerequisite_catalog.manage','coop_eligibility.review'));
CREATE FUNCTION public.c04_request_snapshot_guard() RETURNS trigger LANGUAGE plpgsql AS $c04$DECLARE expected jsonb; context record;
BEGIN
  IF TG_OP='UPDATE' THEN
    IF NEW.eligibility_criteria_snapshot IS DISTINCT FROM OLD.eligibility_criteria_snapshot OR NEW.eligibility_criteria_set_id IS DISTINCT FROM OLD.eligibility_criteria_set_id
      OR (OLD.eligibility_criteria_snapshot IS NOT NULL AND (NEW.academic_period_id IS DISTINCT FROM OLD.academic_period_id OR NEW.student_id IS DISTINCT FROM OLD.student_id)) THEN
      RAISE EXCEPTION 'C04 submitted criteria snapshots are immutable' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
  END IF;
  IF NEW.eligibility_criteria_snapshot IS NULL THEN RETURN NEW; END IF;
  SELECT c.*,p.academic_year AS period_year,s.major,s.gpa INTO context
    FROM public.coop_eligibility_criteria_sets c JOIN public.coop_academic_periods p ON p.id=NEW.academic_period_id
    JOIN public.students s ON s.id=NEW.student_id WHERE c.id=NEW.eligibility_criteria_set_id FOR SHARE OF c;
  IF NOT FOUND OR NOT context.is_active OR context.archived_at IS NOT NULL OR context.program IS DISTINCT FROM context.major OR context.academic_year IS DISTINCT FROM context.period_year THEN
    RAISE EXCEPTION 'C04 criteria scope is not current' USING ERRCODE='23514';
  END IF;
  SELECT coalesce(jsonb_agg(jsonb_build_object('course_code',course_code,'course_name',course_name,'english_name',english_name,'minimum_grade',minimum_grade,'display_order',display_order)
    ORDER BY display_order,course_code),'[]'::jsonb) INTO expected FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id=context.id AND program=context.program AND is_active AND archived_at IS NULL;
  expected=jsonb_build_object('id',context.id,'revision',context.revision,'academic_year',context.academic_year,'program',context.program,
    'threshold',context.gpax_threshold::text,'operator',context.gpax_operator,'gpax',context.gpa::text,'courses',expected);
  IF NEW.eligibility_criteria_snapshot IS DISTINCT FROM expected THEN RAISE EXCEPTION 'C04 criteria snapshot drift' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END$c04$;
CREATE FUNCTION public.c04_review_insert_guard() RETURNS trigger LANGUAGE plpgsql AS $c04$DECLARE request_row record; latest integer; academic integer;
BEGIN
  SELECT r.eligibility_criteria_snapshot,s.major INTO request_row FROM public.coop_requests r JOIN public.students s ON s.id=r.student_id WHERE r.id=NEW.coop_request_id;
  IF NOT FOUND OR request_row.eligibility_criteria_snapshot IS NULL OR (request_row.eligibility_criteria_snapshot->>'revision')::integer<>NEW.criteria_revision
    OR request_row.major IS DISTINCT FROM request_row.eligibility_criteria_snapshot->>'program'
    OR NOT EXISTS(SELECT 1 FROM public.department_staffs s JOIN public.coop_prerequisite_catalog_grants g ON g.department_staff_id=s.id
      WHERE s.id=NEW.department_staff_id AND s.is_active AND g.is_active AND g.permission='coop_eligibility.review' AND g.program=request_row.major) THEN
    RAISE EXCEPTION 'C04 review scope or criteria revision invalid' USING ERRCODE='23514';
  END IF;
  SELECT coalesce(max(revision),0) INTO latest FROM public.coop_request_eligibility_reviews WHERE coop_request_id=NEW.coop_request_id;
  SELECT coalesce((SELECT revision FROM public.coop_request_academic_states WHERE coop_request_id=NEW.coop_request_id),0) INTO academic;
  IF NEW.revision<>latest+1 OR NEW.academic_revision<>academic THEN RAISE EXCEPTION 'C04 review revision drift' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END$c04$;
CREATE TRIGGER c04_request_snapshot_guard BEFORE INSERT OR UPDATE ON public.coop_requests FOR EACH ROW EXECUTE FUNCTION public.c04_request_snapshot_guard();
CREATE TRIGGER c04_review_insert_guard BEFORE INSERT ON public.coop_request_eligibility_reviews FOR EACH ROW EXECUTE FUNCTION public.c04_review_insert_guard();
CREATE TRIGGER c04_review_immutable BEFORE UPDATE OR DELETE ON public.coop_request_eligibility_reviews FOR EACH ROW EXECUTE FUNCTION public.coop_academic_immutable();
DO $$ DECLARE old record; n bigint; digest text; BEGIN
 FOR old IN SELECT * FROM c04_phase24_preservation LOOP
  EXECUTE format('SELECT count(*),md5(coalesce(string_agg((to_jsonb(t)-''eligibility_criteria_snapshot''-''eligibility_criteria_set_id'')::text,'''' ORDER BY (to_jsonb(t)-''eligibility_criteria_snapshot''-''eligibility_criteria_set_id'')::text),'''')) FROM public.%I t',old.resource) INTO n,digest;
  IF n IS DISTINCT FROM old.rows OR digest IS DISTINCT FROM old.fingerprint THEN RAISE EXCEPTION 'Preservation failure: %',old.resource; END IF;
 END LOOP;
 IF EXISTS(SELECT 1 FROM public.coop_requests WHERE eligibility_criteria_snapshot IS NOT NULL OR eligibility_criteria_set_id IS NOT NULL)
   OR EXISTS(SELECT 1 FROM public.coop_request_eligibility_reviews) THEN RAISE EXCEPTION 'Unexpected automatic snapshot/review backfill'; END IF;
END $$;
COMMIT;
