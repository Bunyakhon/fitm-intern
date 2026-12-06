-- Read-only. Review the raw CHECK and copy its MD5 independently into the forward command.
\set ON_ERROR_STOP on
BEGIN READ ONLY;
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN
    RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16';
  END IF;
  IF to_regclass('public.system_settings') IS NULL OR to_regclass('public.coop_academic_periods') IS NULL THEN
    RAISE EXCEPTION 'Required existing settings / academic periods missing';
  END IF;
END $$;
SELECT a.attname::text AS column_name,format_type(a.atttypid,a.atttypmod) AS type,a.attnotnull
FROM pg_attribute a WHERE a.attrelid='public.system_settings'::regclass AND a.attname IN ('key','value','version') AND NOT a.attisdropped ORDER BY a.attname;
SELECT c.conname,c.convalidated,pg_get_expr(c.conbin,c.conrelid) AS reviewed_expression,
  md5(pg_get_expr(c.conbin,c.conrelid)) AS reviewed_expression_md5,
  ARRAY(SELECT a.attname::text FROM unnest(c.conkey) k(n) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY a.attname) AS columns
FROM pg_constraint c WHERE c.conrelid='public.system_settings'::regclass AND c.conname='system_settings_allowlist_check' AND c.contype='c';
SELECT key,count(*) AS rows FROM public.system_settings GROUP BY key ORDER BY key;
SELECT academic_year,semester FROM public.coop_academic_periods ORDER BY academic_year DESC,semester;
COMMIT;
