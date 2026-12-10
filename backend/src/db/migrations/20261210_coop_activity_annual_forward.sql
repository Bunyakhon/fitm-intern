-- USER APPLIES ONCE after reviewing Preflight. No backfill, seeds, history edits or destructive operations.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';
SET LOCAL search_path = public, pg_catalog;
DO $guard$ BEGIN
  IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN
    RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system';
  END IF;
  IF to_regclass('public.coop_activities') IS NULL OR to_regclass('public.coop_activity_history') IS NULL THEN
    RAISE EXCEPTION 'Existing F06 schema is required';
  END IF;
END $guard$;

ALTER TABLE public.coop_activities
 ADD COLUMN academic_year integer NULL,
 ADD COLUMN is_all_day boolean NOT NULL DEFAULT false,
 ADD COLUMN show_on_index boolean NOT NULL DEFAULT false,
 ADD COLUMN schedule_presentation jsonb NOT NULL DEFAULT '{}'::jsonb;
CREATE TABLE public.coop_activity_groups (
 id uuid PRIMARY KEY, academic_year integer NOT NULL, cohort_year integer NOT NULL,
 year_level integer NOT NULL, display_name varchar(200) NOT NULL,
 display_order integer NOT NULL DEFAULT 0, version integer NOT NULL DEFAULT 1,
 header_tone varchar(16) NOT NULL DEFAULT 'neutral'
);
CREATE TABLE public.coop_activity_targets (
 activity_id uuid NOT NULL, group_id uuid NOT NULL, academic_year integer NOT NULL,
 PRIMARY KEY (activity_id,group_id)
);
ALTER TABLE public.coop_activities ADD CONSTRAINT coop_activities_id_year_key UNIQUE (id, academic_year);
ALTER TABLE public.coop_activity_groups ADD CONSTRAINT coop_activity_groups_id_year_key UNIQUE (id, academic_year);
ALTER TABLE public.coop_activities ADD CONSTRAINT coop_activities_academic_year_check CHECK (academic_year IS NULL OR academic_year BETWEEN 1 AND 9999);
ALTER TABLE public.coop_activities ADD CONSTRAINT coop_activities_public_year_check CHECK (NOT show_on_index OR academic_year IS NOT NULL);
ALTER TABLE public.coop_activities ADD CONSTRAINT coop_activities_all_day_check CHECK (NOT is_all_day OR ((starts_at AT TIME ZONE 'Asia/Bangkok')::time = TIME '00:00' AND (ends_at AT TIME ZONE 'Asia/Bangkok')::time = TIME '00:00'));
ALTER TABLE public.coop_activity_groups ADD CONSTRAINT coop_activity_groups_values_check CHECK (academic_year BETWEEN 1 AND 9999 AND cohort_year BETWEEN 1 AND 9999 AND year_level >= 1 AND display_order >= 0 AND version >= 1 AND length(btrim(display_name)) BETWEEN 1 AND 200);
ALTER TABLE public.coop_activity_groups ADD CONSTRAINT coop_activity_groups_header_tone_check CHECK (header_tone IN ('neutral','yellow','blue'));
ALTER TABLE public.coop_activities ADD CONSTRAINT coop_activities_presentation_check CHECK (
    jsonb_typeof(schedule_presentation) = 'object'
    AND schedule_presentation - ARRAY['row_order','column_ids','tone','text_format'] = '{}'::jsonb
    AND CASE WHEN jsonb_typeof(schedule_presentation->'row_order') = 'number' THEN
      (schedule_presentation->>'row_order')::numeric BETWEEN 0 AND 2147483647 AND trunc((schedule_presentation->>'row_order')::numeric) = (schedule_presentation->>'row_order')::numeric
      ELSE NOT (schedule_presentation ? 'row_order') END
    AND CASE WHEN jsonb_typeof(schedule_presentation->'column_ids') = 'array' THEN
      academic_year IS NOT NULL AND jsonb_array_length(schedule_presentation->'column_ids') BETWEEN 1 AND 200
      AND NOT jsonb_path_exists(schedule_presentation, '$.column_ids[*] ? (@.type() != "string")')
      ELSE NOT (schedule_presentation ? 'column_ids') END
    AND CASE WHEN schedule_presentation ? 'tone' THEN jsonb_typeof(schedule_presentation->'tone') = 'string' AND schedule_presentation->>'tone' IN ('neutral','exam','practice') ELSE true END
    AND CASE WHEN schedule_presentation ? 'text_format' THEN jsonb_typeof(schedule_presentation->'text_format') = 'string' AND schedule_presentation->>'text_format' IN ('plain','marks') ELSE true END
  );
ALTER TABLE public.coop_activity_targets ADD CONSTRAINT coop_activity_targets_activity_year_fk FOREIGN KEY (activity_id, academic_year) REFERENCES coop_activities(id, academic_year) ON DELETE RESTRICT;
ALTER TABLE public.coop_activity_targets ADD CONSTRAINT coop_activity_targets_group_year_fk FOREIGN KEY (group_id, academic_year) REFERENCES coop_activity_groups(id, academic_year) ON DELETE RESTRICT;
CREATE UNIQUE INDEX coop_activity_groups_cohort_level ON public.coop_activity_groups (academic_year,cohort_year,year_level);
CREATE UNIQUE INDEX coop_activity_groups_name ON public.coop_activity_groups (academic_year,display_name);
CREATE INDEX coop_activity_targets_group_year ON public.coop_activity_targets (group_id,academic_year);
CREATE INDEX coop_activities_annual_lookup ON public.coop_activities (academic_year,starts_at,id);
COMMIT;
SELECT '20261210_coop_activity_annual' AS activated_change, 'Run Postflight; existing academic years and targets were not backfilled' AS next_step;
