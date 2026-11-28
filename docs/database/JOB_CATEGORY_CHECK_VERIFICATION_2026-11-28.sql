-- Read-only pgAdmin verification, also usable for preflight inspection.
-- Database Migration: PENDING USER EXECUTION. Runtime Acceptance: NOT TESTED.
-- Tests: NOT RUN — USER-OWNED TESTING. This file has not been executed by Codex.
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

DO $target$
BEGIN
  IF current_database() <> 'intern_system'
     OR current_setting('server_version_num')::integer / 10000 <> 16 THEN
    RAISE EXCEPTION 'Expected PostgreSQL 16 database intern_system';
  END IF;
END;
$target$;

SELECT current_database() AS database_name,
  current_setting('server_version') AS postgres_version;

SELECT table_schema, table_name, column_name, data_type,
  character_maximum_length, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'job_postings'
  AND column_name = 'category';

SELECT conname, contype, convalidated,
  pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conrelid = 'public.job_postings'::regclass AND contype = 'c'
ORDER BY conname;

SELECT category, count(*) AS record_count
FROM public.job_postings GROUP BY category ORDER BY category;
SELECT count(*) AS total_records FROM public.job_postings;

COMMIT;
-- Immediately after migration, before further application writes:
-- VARCHAR(64) remains unchanged; category CHECK contains 17 exact storage values
-- and convalidated=true; quota/work-days/status definitions match preflight;
-- information_technology=4, design=1, total=5. Do not infer runtime acceptance
-- from these queries. New submissions and legacy editing are user-owned tests.
