-- Read-only metadata / activation state. No accounts or personal data.
\set ON_ERROR_STOP on
BEGIN READ ONLY;
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN
    RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16';
  END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.system_settings'::regclass
    AND conname='system_settings_allowlist_check' AND contype='c' AND convalidated
    AND position('coop.request_period' IN pg_get_expr(conbin,conrelid))>0) THEN RAISE EXCEPTION 'C04 request period CHECK not installed'; END IF;
END $$;
SELECT conname,convalidated,pg_get_expr(conbin,conrelid) AS expression,md5(pg_get_expr(conbin,conrelid)) AS expression_md5
FROM pg_constraint WHERE conrelid='public.system_settings'::regclass AND conname='system_settings_allowlist_check';
SELECT CASE WHEN s.key IS NULL OR s.value->'academic_period_id'='null'::jsonb THEN 'not_configured_or_closed'
  WHEN p.id IS NULL THEN 'configured_period_missing' ELSE 'configured' END AS request_period_state,
  p.academic_year,p.semester,s.version
FROM (VALUES (1)) AS singleton(n) LEFT JOIN public.system_settings s ON s.key='coop.request_period'
LEFT JOIN public.coop_academic_periods p ON p.id::text=s.value->>'academic_period_id';
COMMIT;
