-- Optional manual rollback after a committed category migration.
-- Never run together with migration. Tests: NOT RUN — USER-OWNED TESTING.
-- Before COMMIT of migration, use ROLLBACK; instead of this file.
-- Refuse rollback if ANY non-legacy row exists. Never delete/map rows to force it.
-- Coordinate a separately approved source-definition rollback; the old CHECK
-- rejects all new categories again. Preserve unrelated uncommitted source work.
-- Any error: execute ROLLBACK; then review; do not remove guards.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

DO $rollback$
DECLARE
  current_categories CONSTANT text[] := ARRAY[
    'Software Development', 'Web Development', 'Mobile Application Development',
    'Network & Infrastructure', 'Cybersecurity', 'Cloud Computing & DevOps',
    'Data Science & Analytics', 'Artificial Intelligence & Machine Learning',
    'Database Administration', 'IT Support', 'Software Testing / QA',
    'IoT & Embedded Systems',
    'information_technology', 'business', 'design', 'engineering', 'other'
  ];
  legacy_definition CONSTANT text :=
    $legacy$CHECK (((category)::text = ANY (ARRAY[('information_technology'::character varying)::text, ('business'::character varying)::text, ('design'::character varying)::text, ('engineering'::character varying)::text, ('other'::character varying)::text])))$legacy$;
  actual_definition text;
  expected_definition text;
  actual_expression text;
  expected_expression text;
  category_attnum smallint;
  before_rows jsonb;
  after_rows jsonb;
  before_constraints jsonb;
  after_constraints jsonb;
BEGIN
  IF current_database() <> 'intern_system'
     OR current_setting('server_version_num')::integer / 10000 <> 16 THEN
    RAISE EXCEPTION 'Expected PostgreSQL 16 database intern_system';
  END IF;
  LOCK TABLE public.job_postings IN ACCESS EXCLUSIVE MODE;
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'job_postings'
      AND column_name = 'category' AND data_type = 'character varying'
      AND character_maximum_length = 64) THEN
    RAISE EXCEPTION 'Expected public.job_postings.category VARCHAR(64)';
  END IF;
  SELECT attnum INTO STRICT category_attnum FROM pg_attribute
  WHERE attrelid = 'public.job_postings'::regclass
    AND attname = 'category' AND NOT attisdropped;

  SELECT pg_get_constraintdef(oid) INTO actual_definition FROM pg_constraint
  WHERE conrelid = 'public.job_postings'::regclass
    AND conname = 'job_postings_category_check' AND contype = 'c'
    AND convalidated AND NOT connoinherit AND conislocal AND coninhcount = 0
    AND conkey = ARRAY[category_attnum]::smallint[];
  IF actual_definition IS NULL THEN
    RAISE EXCEPTION 'Expected validated local category-only CHECK';
  END IF;
  IF (SELECT count(*) FROM pg_constraint
    WHERE conrelid = 'public.job_postings'::regclass AND contype = 'c'
      AND conname IN ('job_postings_quota_check',
        'job_postings_work_days_check', 'job_postings_status_check')) <> 3 THEN
    RAISE EXCEPTION 'Expected quota, work-days and status CHECKs';
  END IF;

  IF EXISTS (SELECT 1 FROM public.job_postings WHERE category IS NULL
    OR category NOT IN ('information_technology', 'business', 'design', 'engineering', 'other')) THEN
    RAISE EXCEPTION 'Rollback refused: non-legacy categories exist; no data changed';
  END IF;

  SELECT 'CHECK ((category)::text = ANY (ARRAY[' ||
    string_agg(format('%L::text', value), ', ' ORDER BY ordinal) || ']))'
  INTO expected_definition
  FROM unnest(current_categories) WITH ORDINALITY AS categories(value, ordinal);

  IF to_regclass('pg_temp.fitm_job_category_check_probe') IS NOT NULL THEN
    RAISE EXCEPTION 'Temporary probe name already in use; no changes';
  END IF;
  CREATE TEMP TABLE fitm_job_category_check_probe
    (LIKE public.job_postings) ON COMMIT DROP;
  EXECUTE format(
    'ALTER TABLE pg_temp.fitm_job_category_check_probe ADD CONSTRAINT actual_check %s, ADD CONSTRAINT expected_check %s',
    actual_definition, expected_definition
  );
  SELECT pg_get_expr(conbin, conrelid) INTO STRICT actual_expression
  FROM pg_constraint WHERE conrelid = 'pg_temp.fitm_job_category_check_probe'::regclass
    AND conname = 'actual_check';
  SELECT pg_get_expr(conbin, conrelid) INTO STRICT expected_expression
  FROM pg_constraint WHERE conrelid = 'pg_temp.fitm_job_category_check_probe'::regclass
    AND conname = 'expected_check';
  IF actual_expression IS DISTINCT FROM expected_expression THEN
    RAISE EXCEPTION 'Current category CHECK differs from the approved 17-value definition';
  END IF;

  SELECT coalesce(jsonb_agg(to_jsonb(j) ORDER BY j.id), '[]'::jsonb)
  INTO before_rows FROM public.job_postings AS j;
  SELECT jsonb_object_agg(conname, jsonb_build_object(
    'oid', oid::text, 'definition', pg_get_constraintdef(oid),
    'validated', convalidated)) INTO before_constraints
  FROM pg_constraint WHERE conrelid = 'public.job_postings'::regclass
    AND conname <> 'job_postings_category_check';

  ALTER TABLE public.job_postings DROP CONSTRAINT job_postings_category_check;
  EXECUTE format('ALTER TABLE public.job_postings ADD CONSTRAINT job_postings_category_check %s', legacy_definition);

  SELECT coalesce(jsonb_agg(to_jsonb(j) ORDER BY j.id), '[]'::jsonb)
  INTO after_rows FROM public.job_postings AS j;
  SELECT jsonb_object_agg(conname, jsonb_build_object(
    'oid', oid::text, 'definition', pg_get_constraintdef(oid),
    'validated', convalidated)) INTO after_constraints
  FROM pg_constraint WHERE conrelid = 'public.job_postings'::regclass
    AND conname <> 'job_postings_category_check';
  IF before_rows IS DISTINCT FROM after_rows
     OR before_constraints IS DISTINCT FROM after_constraints THEN
    RAISE EXCEPTION 'Row or other-constraint preservation check failed';
  END IF;
END;
$rollback$;

COMMIT;
