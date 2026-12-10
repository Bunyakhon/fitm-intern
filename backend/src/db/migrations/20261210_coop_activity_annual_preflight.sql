-- READ ONLY. Run in pgAdmin; do not run Forward again when already activated.
DO $guard$ BEGIN
  IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN
    RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system';
  END IF;
  IF to_regclass('public.coop_activities') IS NULL OR to_regclass('public.coop_activity_history') IS NULL THEN
    RAISE EXCEPTION 'Existing F06 schema is required';
  END IF;
END $guard$;

SELECT current_database() AS database_name, current_setting('server_version') AS postgres_version,
 (SELECT count(*) FROM public.coop_activities) AS preserved_activities,
 (SELECT count(*) FROM public.coop_activity_history) AS preserved_history,
 to_regclass('public.coop_activity_groups') IS NOT NULL AS groups_table_exists,
 to_regclass('public.coop_activity_targets') IS NOT NULL AS targets_table_exists,
 (SELECT count(*) FROM information_schema.columns WHERE table_schema='public' AND table_name='coop_activities' AND column_name IN ('academic_year','is_all_day','show_on_index','schedule_presentation')) AS annual_columns;
