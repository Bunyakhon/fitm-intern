-- READ ONLY. Final SELECT stays last for pgAdmin Data Output.
DO $guard$ BEGIN
  IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN
    RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system';
  END IF;
  IF to_regclass('public.coop_activities') IS NULL OR to_regclass('public.coop_activity_history') IS NULL THEN
    RAISE EXCEPTION 'Existing F06 schema is required';
  END IF;
END $guard$;

DO $verify$ DECLARE bad integer; BEGIN
 IF to_regclass('public.coop_activity_groups') IS NULL OR to_regclass('public.coop_activity_targets') IS NULL THEN RAISE EXCEPTION 'Annual tables missing'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','academic_year','integer',false),('coop_activities','is_all_day','boolean',true),('coop_activities','show_on_index','boolean',true),
 ('coop_activities','schedule_presentation','jsonb',true),('coop_activity_groups','header_tone','character varying(16)',true),
 ('coop_activity_groups','id','uuid',true),('coop_activity_groups','academic_year','integer',true),('coop_activity_groups','cohort_year','integer',true),
 ('coop_activity_groups','year_level','integer',true),('coop_activity_groups','display_name','character varying(200)',true),('coop_activity_groups','display_order','integer',true),('coop_activity_groups','version','integer',true),
 ('coop_activity_targets','activity_id','uuid',true),('coop_activity_targets','group_id','uuid',true),('coop_activity_targets','academic_year','integer',true)
 ) e(tbl,col,typ,required) LEFT JOIN pg_attribute a ON a.attrelid=to_regclass('public.'||e.tbl) AND a.attname::text=e.col AND NOT a.attisdropped
 WHERE a.attnum IS NULL OR format_type(a.atttypid,a.atttypmod)<>e.typ OR a.attnotnull<>e.required;
 IF bad<>0 THEN RAISE EXCEPTION 'Annual column type/nullability mismatch'; END IF;
 SELECT count(*) INTO bad FROM (VALUES ('coop_activities','coop_activities_id_year_key','u'),
('coop_activity_groups','coop_activity_groups_id_year_key','u'),
('coop_activities','coop_activities_academic_year_check','c'),
('coop_activities','coop_activities_public_year_check','c'),
('coop_activities','coop_activities_all_day_check','c'),
('coop_activity_groups','coop_activity_groups_values_check','c'),
('coop_activity_groups','coop_activity_groups_header_tone_check','c'),
('coop_activities','coop_activities_presentation_check','c'),
('coop_activity_targets','coop_activity_targets_activity_year_fk','f'),
('coop_activity_targets','coop_activity_targets_group_year_fk','f')) e(tbl,name,kind)
 LEFT JOIN pg_constraint k ON k.conrelid=to_regclass('public.'||e.tbl) AND k.conname=e.name
 WHERE k.oid IS NULL OR NOT k.convalidated OR k.contype::text<>e.kind;
 IF bad<>0 THEN RAISE EXCEPTION 'Annual constraints missing or unvalidated'; END IF;
 IF EXISTS (SELECT 1 FROM public.coop_activity_targets t JOIN public.coop_activities a ON a.id=t.activity_id JOIN public.coop_activity_groups g ON g.id=t.group_id WHERE t.academic_year IS DISTINCT FROM a.academic_year OR t.academic_year IS DISTINCT FROM g.academic_year) THEN RAISE EXCEPTION 'Cross-year target links'; END IF;
END $verify$;
WITH expected(tbl,name,fields,is_unique) AS (VALUES
 ('coop_activity_groups','coop_activity_groups_cohort_level',ARRAY['academic_year','cohort_year','year_level'],true),
 ('coop_activity_groups','coop_activity_groups_name',ARRAY['academic_year','display_name'],true),
 ('coop_activity_targets','coop_activity_targets_group_year',ARRAY['group_id','academic_year'],false),
 ('coop_activities','coop_activities_annual_lookup',ARRAY['academic_year','starts_at','id'],false)
), index_checks AS (
 SELECT e.name, i.indisvalid AND i.indisready AND i.indisunique=e.is_unique AND
 ARRAY(SELECT a.attname::text FROM unnest(i.indkey::smallint[]) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=x.num ORDER BY ord)=e.fields AS ready
 FROM expected e LEFT JOIN pg_class c ON c.oid=to_regclass('public.'||e.name) LEFT JOIN pg_index i ON i.indexrelid=c.oid AND i.indrelid=to_regclass('public.'||e.tbl)
), keys AS (
 SELECT k.conname,k.contype,k.convalidated,
 ARRAY(SELECT a.attname::text FROM unnest(k.conkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=x.num ORDER BY ord) AS fields,
 ARRAY(SELECT a.attname::text FROM unnest(k.confkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.confrelid AND a.attnum=x.num ORDER BY ord) AS target_fields,
 rc.relname AS target,rc.relnamespace='public'::regnamespace AS target_public,k.confdeltype,k.confupdtype,pg_get_constraintdef(k.oid) AS definition
 FROM pg_constraint k LEFT JOIN pg_class rc ON rc.oid=k.confrelid WHERE k.conrelid IN ('public.coop_activity_groups'::regclass,'public.coop_activity_targets'::regclass,'public.coop_activities'::regclass)
 AND (k.conname LIKE 'coop_activity_%' OR k.conname LIKE 'coop_activities_%')
), expected_keys(name,kind,fields,target,target_fields) AS (VALUES
 ('coop_activities_id_year_key','u',ARRAY['id','academic_year'],NULL::text,NULL::text[]),
 ('coop_activity_groups_id_year_key','u',ARRAY['id','academic_year'],NULL::text,NULL::text[]),
 ('coop_activity_groups_pkey','p',ARRAY['id'],NULL::text,NULL::text[]),
 ('coop_activity_targets_pkey','p',ARRAY['activity_id','group_id'],NULL::text,NULL::text[]),
 ('coop_activity_targets_activity_year_fk','f',ARRAY['activity_id','academic_year'],'coop_activities',ARRAY['id','academic_year']),
 ('coop_activity_targets_group_year_fk','f',ARRAY['group_id','academic_year'],'coop_activity_groups',ARRAY['id','academic_year'])
), key_checks AS (
 SELECT e.name,k.convalidated AND k.contype::text=e.kind AND k.fields=e.fields AND
 (e.kind<>'f' OR (k.target_public AND k.target=e.target AND k.target_fields=e.target_fields AND k.confdeltype='r' AND k.confupdtype='a')) AS ready
 FROM expected_keys e LEFT JOIN keys k ON k.conname=e.name
)
SELECT current_database() AS database_name,
 (SELECT count(*) FROM information_schema.columns WHERE table_schema='public' AND ((table_name='coop_activities' AND column_name IN ('academic_year','is_all_day','show_on_index','schedule_presentation')) OR table_name IN ('coop_activity_groups','coop_activity_targets'))) AS annual_column_count,
 (SELECT count(*) FROM keys WHERE convalidated AND conname IN ('coop_activities_id_year_key','coop_activity_groups_id_year_key','coop_activities_academic_year_check','coop_activities_public_year_check','coop_activities_all_day_check','coop_activity_groups_values_check','coop_activity_groups_header_tone_check','coop_activities_presentation_check','coop_activity_targets_activity_year_fk','coop_activity_targets_group_year_fk')) AS annual_validated_constraints,
 (SELECT count(*) FROM public.coop_activities) AS total_activities,
 (SELECT count(*) FROM public.coop_activity_history) AS total_history,
 (SELECT count(*) FROM public.coop_activities WHERE academic_year IS NULL) AS preserved_legacy_without_year,
 (SELECT coalesce(bool_and(coalesce(ready,false)),false) FROM index_checks) AS annual_indexes_ready,
 (SELECT coalesce(bool_and(coalesce(ready,false)),false) FROM key_checks) AS annual_keys_ready,
 (SELECT jsonb_agg(to_jsonb(key_checks)) FROM key_checks) AS keys,
 (SELECT jsonb_agg(to_jsonb(index_checks)) FROM index_checks) AS indexes,
 (SELECT jsonb_agg(to_jsonb(keys)) FROM keys) AS constraint_catalog;
