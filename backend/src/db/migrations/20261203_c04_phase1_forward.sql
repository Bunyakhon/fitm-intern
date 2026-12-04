-- Forward-only PROPOSAL. No seeds, grants, account changes, legacy year assignment or request mutations.
-- User applies after reviewing preflight against the actual schema. psql -X -v ON_ERROR_STOP=1 ... -f <this file>
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='120s';
SELECT pg_advisory_xact_lock(624120304);
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  IF to_regclass('public.coop_eligibility_criteria_sets') IS NOT NULL THEN RAISE EXCEPTION 'C04 already exists; stop and review'; END IF;
  IF EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='coop_prerequisite_catalog_courses' AND column_name IN ('criteria_set_id','minimum_grade','archived_at')) THEN RAISE EXCEPTION 'Partial C04 installation'; END IF;
END $$;
LOCK TABLE public.coop_prerequisite_catalog_programs, public.coop_prerequisite_catalog_courses,
  public.coop_prerequisite_catalog_grants, public.coop_academic_periods,
  public.coop_request_prerequisite_courses, public.super_admins,
  public.staff_account_audit_logs, public.admin_audit_logs IN ACCESS EXCLUSIVE MODE;
-- Fingerprints are transaction-local, never persist account fields or course/request contents.
CREATE TEMP TABLE c04_preservation ON COMMIT DROP AS
SELECT 'courses' AS resource,count(*) AS rows,md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY id),'')) AS fingerprint FROM public.coop_prerequisite_catalog_courses t
UNION ALL SELECT 'snapshots',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY id),'')) FROM public.coop_request_prerequisite_courses t
UNION ALL SELECT 'periods',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY id),'')) FROM public.coop_academic_periods t
UNION ALL SELECT 'grants',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY id),'')) FROM public.coop_prerequisite_catalog_grants t
UNION ALL SELECT 'programs',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY program),'')) FROM public.coop_prerequisite_catalog_programs t;
DO $$ BEGIN
  IF EXISTS(SELECT 1 FROM pg_constraint WHERE contype='f' AND confrelid='public.coop_prerequisite_catalog_courses'::regclass)
    THEN RAISE EXCEPTION 'Catalog external FK dependencies changed; review partial-index compatibility'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint c WHERE c.conrelid='public.coop_prerequisite_catalog_courses'::regclass
    AND c.contype='f' AND c.convalidated AND c.confrelid='public.department_staffs'::regclass
    AND ARRAY(SELECT a.attname::text FROM unnest(c.conkey) WITH ORDINALITY k(n,ord) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY k.ord)=ARRAY['updated_by']::text[]
    AND ARRAY(SELECT a.attname::text FROM unnest(c.confkey) WITH ORDINALITY k(n,ord) JOIN pg_attribute a ON a.attrelid=c.confrelid AND a.attnum=k.n ORDER BY k.ord)=ARRAY['id']::text[])
    THEN RAISE EXCEPTION 'Expected Staff updated_by FK; never store Admin IDs here'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class n ON n.oid=i.indexrelid
    WHERE n.relname='coop_catalog_program_code_unique' AND i.indrelid='public.coop_prerequisite_catalog_courses'::regclass
      AND i.indisunique AND i.indisvalid AND i.indisready AND i.indpred IS NULL AND i.indexprs IS NULL
      AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey::smallint[]) WITH ORDINALITY k(n,ord)
        JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=k.n ORDER BY k.ord)=ARRAY['program','course_code']::text[])
    THEN RAISE EXCEPTION 'Legacy unique index drift'; END IF;
  IF (SELECT count(*) FROM pg_trigger WHERE tgrelid='public.staff_account_audit_logs'::regclass
    AND tgname IN ('staff_account_audit_logs_immutable','staff_account_audit_logs_no_truncate') AND tgenabled IN ('O','A') AND NOT tgisinternal)<>2
    OR NOT EXISTS(SELECT 1 FROM pg_trigger WHERE tgrelid='public.admin_audit_logs'::regclass AND tgname='admin_audit_logs_immutable' AND tgenabled IN ('O','A') AND NOT tgisinternal)
    THEN RAISE EXCEPTION 'Shared audit guards required'; END IF;
END $$;
-- Direct exact comparison with immutable raw pg_get_expr evidence supplied by the user.
-- Do not reparse expected expressions as probe constraints or normalize their casts/ordering.
DO $$ DECLARE target record; actual text; BEGIN
  FOR target IN SELECT * FROM (VALUES
    ('public.staff_account_audit_logs','staff_account_audit_values',$c04_staff_expected$(((actor_type)::text = 'department_staff'::text) AND ((action)::text = ANY ((ARRAY['CREATE_TEACHER'::character varying, 'UPDATE_TEACHER'::character varying, 'RESET_PASSWORD'::character varying, 'DEACTIVATE_TEACHER'::character varying, 'REACTIVATE_TEACHER'::character varying, 'DELETE_TEACHER'::character varying])::text[])) AND ((result)::text = 'SUCCESS'::text) AND ((reason)::text = ANY ((ARRAY['STAFF_REQUEST'::character varying, 'RETENTION_CLEARED'::character varying])::text[])) AND (length(btrim((department)::text)) > 0) AND (jsonb_typeof(changes) = 'object'::text))$c04_staff_expected$),
    ('public.super_admins','super_admin_permissions_check',$c04_admin_expected$((jsonb_typeof(permissions) = 'array'::text) AND (permissions <@ '["companies.read", "companies.manage", "job-postings.review", "companies.delete", "job-postings.delete", "job-postings.withdraw", "coop-search.read", "topic-exams.manage", "overview.read", "accounts.read", "accounts.write", "accounts.status", "permissions.write", "settings.write", "audit.read"]'::jsonb) AND (session_version >= 0) AND ((email)::text = lower(btrim((email)::text))))$c04_admin_expected$)
  ) v(relation,name,expected_expression) LOOP
    actual := NULL;
    SELECT pg_get_expr(conbin,conrelid) INTO actual FROM pg_constraint WHERE conrelid=target.relation::regclass AND conname=target.name AND contype='c' AND convalidated=true;
    IF actual IS DISTINCT FROM target.expected_expression THEN RAISE EXCEPTION 'Existing CHECK drift: %',target.name; END IF;
  END LOOP;
END $$;
CREATE TABLE public.coop_eligibility_criteria_sets (
  id uuid PRIMARY KEY, program varchar(3) NOT NULL REFERENCES public.coop_prerequisite_catalog_programs(program) ON UPDATE CASCADE ON DELETE RESTRICT,
  academic_year integer NOT NULL, gpax_threshold numeric(3,2) NOT NULL DEFAULT 2.50, gpax_operator varchar(2) NOT NULL DEFAULT 'gt',
  is_active boolean NOT NULL DEFAULT false, archived_at timestamptz, revision integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL, updated_at timestamptz NOT NULL,
  CONSTRAINT coop_criteria_values CHECK (program IN ('IT','INE') AND academic_year BETWEEN 1 AND 9999 AND gpax_threshold BETWEEN 0.00 AND 4.00 AND gpax_operator='gt' AND revision>0 AND (archived_at IS NULL OR NOT is_active))
);
CREATE UNIQUE INDEX coop_criteria_active_year_program ON public.coop_eligibility_criteria_sets(academic_year,program) WHERE is_active=true;
CREATE UNIQUE INDEX coop_criteria_id_program ON public.coop_eligibility_criteria_sets(id,program);
ALTER TABLE public.coop_prerequisite_catalog_courses
  ADD COLUMN criteria_set_id uuid REFERENCES public.coop_eligibility_criteria_sets(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  -- No global C default/backfill: legacy rows stay NULL; scoped course creation supplies C.
  ADD COLUMN minimum_grade varchar(2), ADD COLUMN archived_at timestamptz,
  ADD CONSTRAINT coop_catalog_set_program_fk FOREIGN KEY(criteria_set_id,program) REFERENCES public.coop_eligibility_criteria_sets(id,program) ON UPDATE RESTRICT ON DELETE RESTRICT,
  ADD CONSTRAINT coop_catalog_criteria_values CHECK ((archived_at IS NULL OR NOT is_active) AND ((criteria_set_id IS NULL AND minimum_grade IS NULL AND archived_at IS NULL) OR (criteria_set_id IS NOT NULL AND minimum_grade IS NOT NULL AND minimum_grade IN ('A','B+','B','C+','C'))));
DROP INDEX public.coop_catalog_program_code_unique;
CREATE UNIQUE INDEX coop_catalog_program_code_unique ON public.coop_prerequisite_catalog_courses(program,course_code) WHERE criteria_set_id IS NULL;
CREATE UNIQUE INDEX coop_catalog_set_code_unique ON public.coop_prerequisite_catalog_courses(criteria_set_id,course_code) WHERE criteria_set_id IS NOT NULL;
ALTER TABLE public.staff_account_audit_logs DROP CONSTRAINT staff_account_audit_values, ALTER COLUMN department DROP NOT NULL,
  ADD CONSTRAINT staff_account_audit_values CHECK (actor_type='department_staff' AND ((action IN ('CREATE_TEACHER','UPDATE_TEACHER','RESET_PASSWORD','DEACTIVATE_TEACHER','REACTIVATE_TEACHER','DELETE_TEACHER') AND department IS NOT NULL AND length(btrim(department))>0) OR (action='C04_CATALOG_CHANGE' AND (department IS NULL OR length(btrim(department))>0))) AND result='SUCCESS' AND reason IN ('STAFF_REQUEST','RETENTION_CLEARED') AND jsonb_typeof(changes)='object');
ALTER TABLE public.super_admins DROP CONSTRAINT super_admin_permissions_check,
  ADD CONSTRAINT super_admin_permissions_check CHECK (jsonb_typeof(permissions)='array' AND permissions <@ '["coop-prerequisite-catalog.IT.manage","coop-prerequisite-catalog.INE.manage","companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb AND session_version>=0 AND email=lower(btrim(email)));
DO $$ BEGIN
  IF EXISTS (SELECT * FROM c04_preservation EXCEPT
    (SELECT 'courses',count(*),md5(coalesce(string_agg((to_jsonb(t)-'criteria_set_id'-'minimum_grade'-'archived_at')::text,'' ORDER BY id),'')) FROM public.coop_prerequisite_catalog_courses t
    UNION ALL SELECT 'snapshots',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY id),'')) FROM public.coop_request_prerequisite_courses t
    UNION ALL SELECT 'periods',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY id),'')) FROM public.coop_academic_periods t
    UNION ALL SELECT 'grants',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY id),'')) FROM public.coop_prerequisite_catalog_grants t
    UNION ALL SELECT 'programs',count(*),md5(coalesce(string_agg(to_jsonb(t)::text,'' ORDER BY program),'')) FROM public.coop_prerequisite_catalog_programs t))
    OR EXISTS(SELECT 1 FROM public.coop_eligibility_criteria_sets)
    OR EXISTS(SELECT 1 FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id IS NOT NULL OR minimum_grade IS NOT NULL OR archived_at IS NOT NULL)
    THEN RAISE EXCEPTION 'Data preservation failed; rollback'; END IF;
END $$;
COMMIT;
