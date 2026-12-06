-- Forward only: expand one existing CHECK. No row writes, period selection, seed or grants.
-- User must review preflight and supply: psql -v c04_settings_check_md5=<reviewed_expression_md5> -f <this file>
\set ON_ERROR_STOP on
\if :{?c04_settings_check_md5}
\else
\echo 'Missing c04_settings_check_md5: review the read-only preflight CHECK first.'
\quit 3
\endif
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='120s';
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN
    RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16';
  END IF;
  IF to_regclass('public.system_settings') IS NULL OR to_regclass('public.coop_academic_periods') IS NULL THEN
    RAISE EXCEPTION 'Required existing settings / academic periods missing';
  END IF;
END $$;
SELECT pg_advisory_xact_lock(63828018);
LOCK TABLE public.system_settings IN ACCESS EXCLUSIVE MODE;
SELECT set_config('c04.expected_settings_check_md5', :'c04_settings_check_md5', true);
DO $$ DECLARE actual record; before_hash text; after_hash text; BEGIN
  IF (SELECT count(*) FROM pg_attribute WHERE attrelid='public.system_settings'::regclass AND NOT attisdropped AND attnotnull
    AND ((attname='key' AND atttypid='varchar'::regtype AND atttypmod=84) OR (attname='value' AND atttypid='jsonb'::regtype) OR (attname='version' AND atttypid='int4'::regtype)))<>3 THEN
    RAISE EXCEPTION 'Settings column contract drift';
  END IF;
  SELECT c.oid,c.convalidated,pg_get_expr(c.conbin,c.conrelid) AS expression,md5(pg_get_expr(c.conbin,c.conrelid)) AS reviewed_md5,
    ARRAY(SELECT a.attname::text FROM unnest(c.conkey) k(n) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY a.attname) AS columns INTO actual
    FROM pg_constraint c WHERE c.conrelid='public.system_settings'::regclass AND c.conname='system_settings_allowlist_check' AND c.contype='c';
  IF actual.oid IS NULL OR actual.convalidated IS DISTINCT FROM true OR actual.columns IS DISTINCT FROM ARRAY['key','value','version']::text[]
    OR current_setting('c04.expected_settings_check_md5') !~ '^[0-9a-f]{32}$'
    OR actual.reviewed_md5 IS DISTINCT FROM current_setting('c04.expected_settings_check_md5') THEN
    RAISE EXCEPTION 'Settings CHECK drift from user-reviewed preflight';
  END IF;
  IF position('coop.request_period' IN actual.expression)>0 THEN RAISE EXCEPTION 'Already applied or partial installation; do not reapply'; END IF;
  SELECT md5(coalesce(string_agg(to_jsonb(s)::text,'' ORDER BY key),'')) INTO before_hash FROM public.system_settings s;
  ALTER TABLE public.system_settings DROP CONSTRAINT system_settings_allowlist_check;
  ALTER TABLE public.system_settings ADD CONSTRAINT system_settings_allowlist_check CHECK (version >= 0 AND CASE
    WHEN key = 'admin.page_size' AND jsonb_typeof(value) = 'number' AND value::text ~ '^[0-9]+$' THEN (value::text)::numeric BETWEEN 10 AND 100
    WHEN key = 'coop.request_period' AND jsonb_typeof(value) = 'object' THEN value - 'academic_period_id' = '{}'::jsonb
      AND value ? 'academic_period_id' AND (value->'academic_period_id' = 'null'::jsonb OR (jsonb_typeof(value->'academic_period_id') = 'string'
      AND value->>'academic_period_id' ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'))
    ELSE false END);
  SELECT md5(coalesce(string_agg(to_jsonb(s)::text,'' ORDER BY key),'')) INTO after_hash FROM public.system_settings s;
  IF before_hash IS DISTINCT FROM after_hash THEN RAISE EXCEPTION 'Settings data preservation failure'; END IF;
END $$;
COMMIT;
