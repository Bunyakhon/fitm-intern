-- READ ONLY. User runs in pgAdmin before Forward; save Data Output and a database backup.
-- Quiesce activity/group/account writes across Preflight -> Forward -> Postflight.
-- No assumption of empty tables. If any exception occurs STOP; ROLLBACK the failed transaction.
BEGIN ISOLATION LEVEL REPEATABLE READ, READ ONLY;
SET LOCAL statement_timeout = '120s';
SET LOCAL search_path = pg_catalog, public;
DO $contract$
DECLARE bad integer;
BEGIN
 IF current_setting('session_replication_role')<>'origin' THEN RAISE EXCEPTION 'Normal origin trigger enforcement is required'; END IF;
 IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN
  RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system';
 END IF;
 SELECT count(*) INTO bad FROM (VALUES ('coop_activities'),('coop_activity_history'),('coop_activity_groups'),('coop_activity_targets'),('department_staffs'),('super_admins')) e(tbl)
 LEFT JOIN pg_class c ON c.oid=to_regclass('public.'||e.tbl)
 WHERE c.oid IS NULL OR c.relkind<>'r' OR c.relrowsecurity OR c.relforcerowsecurity
 OR EXISTS(SELECT 1 FROM pg_inherits h WHERE h.inhrelid=c.oid OR h.inhparent=c.oid);
 IF bad<>0 THEN RAISE EXCEPTION 'Required ordinary public tables missing, inherited, or protected by RLS; review actual schema'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','id','uuid'),('coop_activities','created_by','uuid'),('coop_activities','updated_by','uuid'),
 ('coop_activities','version','integer'),('coop_activities','creation_key','uuid'),('coop_activities','creation_hash','character(64)'),
 ('coop_activities','duplicate_key','character(64)'),('coop_activities','academic_year','integer'),
 ('coop_activities','is_all_day','boolean'),('coop_activities','show_on_index','boolean'),('coop_activities','schedule_presentation','jsonb'),
 ('coop_activity_history','id','uuid'),('coop_activity_history','activity_id','uuid'),('coop_activity_history','staff_id','uuid'),
 ('coop_activity_history','version','integer'),('coop_activity_history','snapshot','jsonb'),('coop_activity_history','actor_name','character varying(255)'),
 ('coop_activity_groups','id','uuid'),('coop_activity_groups','academic_year','integer'),('coop_activity_groups','cohort_year','integer'),
 ('coop_activity_groups','year_level','integer'),('coop_activity_groups','display_name','character varying(200)'),
 ('coop_activity_groups','display_order','integer'),('coop_activity_groups','version','integer'),('coop_activity_groups','header_tone','character varying(16)'),
 ('coop_activity_targets','activity_id','uuid'),('coop_activity_targets','group_id','uuid'),('coop_activity_targets','academic_year','integer'),
 ('department_staffs','id','uuid'),('department_staffs','is_active','boolean'),
 ('super_admins','id','uuid'),('super_admins','is_active','boolean'),('super_admins','teacher_id','uuid'),('super_admins','session_version','integer')
 ) e(tbl,col,typ) LEFT JOIN pg_attribute a ON a.attrelid=to_regclass('public.'||e.tbl) AND a.attname::text=e.col AND NOT a.attisdropped
 WHERE a.attnum IS NULL OR format_type(a.atttypid,a.atttypmod)<>e.typ;
 IF bad<>0 THEN RAISE EXCEPTION 'Source/model column contract mismatch; do not repair data or guess types'; END IF;
 -- Existing Staff references MUST retain their original foreign keys (names may differ).
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities',ARRAY['created_by'],'department_staffs',ARRAY['id']),
 ('coop_activities',ARRAY['updated_by'],'department_staffs',ARRAY['id']),
 ('coop_activity_history',ARRAY['staff_id'],'department_staffs',ARRAY['id']),
 ('coop_activity_history',ARRAY['activity_id'],'coop_activities',ARRAY['id']),
 ('coop_activity_targets',ARRAY['activity_id','academic_year'],'coop_activities',ARRAY['id','academic_year']),
 ('coop_activity_targets',ARRAY['group_id','academic_year'],'coop_activity_groups',ARRAY['id','academic_year'])
 ) e(tbl,fields,target,target_fields)
 WHERE NOT EXISTS (SELECT 1 FROM pg_constraint k WHERE k.conrelid=to_regclass('public.'||e.tbl) AND k.contype='f' AND k.convalidated AND NOT k.condeferrable
 AND k.confmatchtype='s' AND k.confrelid=to_regclass('public.'||e.target) AND k.confdeltype='r' AND k.confupdtype='a'
 AND ARRAY(SELECT a.attname::text FROM unnest(k.conkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=x.num ORDER BY ord)=e.fields
 AND ARRAY(SELECT a.attname::text FROM unnest(k.confkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.confrelid AND a.attnum=x.num ORDER BY ord)=e.target_fields);
 IF bad<>0 THEN RAISE EXCEPTION 'Existing Staff/activity/annual foreign key contract mismatch'; END IF;
 -- PK/unique identity is checked by ordered catalog fields, not constraint names.
 SELECT count(*) INTO bad FROM (VALUES
 ('department_staffs',ARRAY['id'],'p'),('super_admins',ARRAY['id'],'p'),('coop_activities',ARRAY['id'],'p'),
 ('coop_activity_history',ARRAY['id'],'p'),('coop_activity_groups',ARRAY['id'],'p'),('coop_activity_targets',ARRAY['activity_id','group_id'],'p'),
 ('coop_activities',ARRAY['id','academic_year'],'u'),('coop_activity_groups',ARRAY['id','academic_year'],'u')
 ) e(tbl,fields,kind) WHERE NOT EXISTS(SELECT 1 FROM pg_constraint k JOIN pg_index i ON i.indexrelid=k.conindid
 WHERE k.conrelid=to_regclass('public.'||e.tbl) AND k.contype::text=e.kind AND k.convalidated AND NOT k.condeferrable
 AND i.indisvalid AND i.indisready AND i.indisunique
 AND ARRAY(SELECT a.attname::text FROM unnest(k.conkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=x.num ORDER BY ord)=e.fields);
 IF bad<>0 THEN RAISE EXCEPTION 'Existing primary/unique key contract mismatch'; END IF;
 SELECT count(*) INTO bad FROM (VALUES ('coop_activities',ARRAY['creation_key']),('coop_activity_history',ARRAY['activity_id','version'])) e(tbl,fields)
 WHERE NOT EXISTS(SELECT 1 FROM pg_index i WHERE i.indrelid=to_regclass('public.'||e.tbl)
 AND i.indisunique AND i.indisvalid AND i.indisready AND i.indimmediate AND i.indpred IS NULL AND i.indexprs IS NULL AND i.indnkeyatts=i.indnatts
 AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey::smallint[]) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=x.num ORDER BY ord)=e.fields);
 IF bad<>0 THEN RAISE EXCEPTION 'Durable creation-key or history-version unique index missing'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activity_groups','coop_activity_groups_cohort_level',ARRAY['academic_year','cohort_year','year_level'],true),
 ('coop_activity_groups','coop_activity_groups_name',ARRAY['academic_year','display_name'],true),
 ('coop_activity_targets','coop_activity_targets_group_year',ARRAY['group_id','academic_year'],false),
 ('coop_activities','coop_activities_annual_lookup',ARRAY['academic_year','starts_at','id'],false),
 ('coop_activities','coop_activity_dates',ARRAY['starts_at','ends_at'],false),
 ('coop_activities','coop_activity_duplicate',ARRAY['duplicate_key'],true)
 ) e(tbl,name,fields,uni) WHERE NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid JOIN pg_am am ON am.oid=c.relam
 WHERE i.indexrelid=to_regclass('public.'||e.name) AND i.indrelid=to_regclass('public.'||e.tbl)
 AND am.amname='btree' AND i.indisvalid AND i.indisready AND i.indisunique=e.uni AND i.indexprs IS NULL AND i.indnkeyatts=i.indnatts
 AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey::smallint[]) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=x.num ORDER BY ord)=e.fields
 AND CASE WHEN e.name='coop_activity_duplicate' THEN pg_get_expr(i.indpred,i.indrelid) = '((status)::text <> ''canceled''::text)' ELSE i.indpred IS NULL END);
 IF bad<>0 THEN RAISE EXCEPTION 'Existing date/duplicate/annual indexes differ'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','coop_activities_integrity_99','CHECK ((length(TRIM(BOTH FROM title)) > 0))'),
 ('coop_activities','coop_activities_integrity_100','CHECK (((category)::text = ANY ((ARRAY[''orientation''::character varying, ''training''::character varying, ''presentation''::character varying, ''other''::character varying])::text[])))'),
 ('coop_activities','coop_activities_integrity_101','CHECK ((ends_at > starts_at))'),
 ('coop_activities','coop_activities_integrity_102','CHECK (((timezone)::text = ''Asia/Bangkok''::text))'),
 ('coop_activities','coop_activities_integrity_103','CHECK (((status)::text = ANY ((ARRAY[''draft''::character varying, ''published''::character varying, ''canceled''::character varying])::text[])))'),
 ('coop_activities','coop_activities_integrity_104','CHECK ((version > 0))'),
 ('coop_activities','coop_activities_integrity_105','CHECK ((((status)::text <> ''published''::text) OR (published_at IS NOT NULL)))'),
 ('coop_activities','coop_activities_integrity_106','CHECK ((((status)::text <> ''draft''::text) OR (published_at IS NULL)))'),
 ('coop_activity_history','coop_activity_history_integrity_107','CHECK ((version > 0))'),
 ('coop_activity_history','coop_activity_history_integrity_108','CHECK (((action)::text = ANY ((ARRAY[''created''::character varying, ''updated''::character varying, ''canceled''::character varying])::text[])))')
 ) e(tbl,name,definition) LEFT JOIN pg_constraint k ON k.conrelid=to_regclass('public.'||e.tbl) AND k.conname=e.name
 WHERE k.oid IS NULL OR k.contype<>'c' OR NOT k.convalidated OR replace(pg_get_constraintdef(k.oid),E'\r\n',E'\n')<>e.definition;
 IF bad<>0 THEN RAISE EXCEPTION 'Existing activity business CHECK definitions differ from source'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','coop_activities_academic_year_check'),('coop_activities','coop_activities_public_year_check'),
 ('coop_activities','coop_activities_all_day_check'),('coop_activities','coop_activities_presentation_check'),
 ('coop_activity_groups','coop_activity_groups_values_check'),('coop_activity_groups','coop_activity_groups_header_tone_check')
 ) e(tbl,name) LEFT JOIN pg_constraint k ON k.conrelid=to_regclass('public.'||e.tbl) AND k.conname=e.name
 WHERE k.oid IS NULL OR k.contype<>'c' OR NOT k.convalidated;
 IF bad<>0 THEN RAISE EXCEPTION 'Annual CHECK constraints missing or unvalidated; retain annual postflight evidence'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activity_history_guard','BEGIN RAISE EXCEPTION ''Activity history is immutable''; END'),
 ('coop_activity_guard','BEGIN
        IF TG_OP=''DELETE'' THEN RAISE EXCEPTION ''Activity history is protected''; END IF;
        IF OLD.status=''canceled'' OR NEW.version<>OLD.version+1 OR
          (NEW.id,NEW.created_by,NEW.creation_key,NEW.creation_hash,NEW.created_at) IS DISTINCT FROM
          (OLD.id,OLD.created_by,OLD.creation_key,OLD.creation_hash,OLD.created_at) OR
          (OLD.published_at IS NOT NULL AND NEW.published_at IS DISTINCT FROM OLD.published_at)
          THEN RAISE EXCEPTION ''Invalid activity transition''; END IF;
        RETURN NEW;
      END')
 ) e(name,body) LEFT JOIN pg_proc p ON p.oid=to_regprocedure('public.'||e.name||'()') JOIN pg_language l ON l.oid=p.prolang
 WHERE p.prorettype<>'trigger'::regtype OR p.prosecdef OR l.lanname<>'plpgsql'
 OR btrim(replace(p.prosrc,E'\r\n',E'\n'),E' \t\n')<>e.body;
 IF bad<>0 OR to_regprocedure('public.coop_activity_guard()') IS NULL OR to_regprocedure('public.coop_activity_history_guard()') IS NULL THEN
  RAISE EXCEPTION 'Existing CAS/immutable history functions differ from source'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','coop_activity_transition','coop_activity_guard'),
 ('coop_activity_history','coop_activity_history_immutable','coop_activity_history_guard')
 ) e(tbl,name,fn) WHERE NOT EXISTS(SELECT 1 FROM pg_trigger t WHERE t.tgrelid=to_regclass('public.'||e.tbl)
 AND t.tgname=e.name AND NOT t.tgisinternal AND t.tgenabled IN ('O','A') AND t.tgtype=27 AND t.tgqual IS NULL AND t.tgnargs=0
 AND t.tgfoid=to_regprocedure('public.'||e.fn||'()'));
 IF bad<>0 THEN RAISE EXCEPTION 'Existing activity transition/history triggers missing or changed'; END IF;
 IF EXISTS(SELECT 1 FROM public.coop_activity_targets t JOIN public.coop_activities a ON a.id=t.activity_id JOIN public.coop_activity_groups g ON g.id=t.group_id
 WHERE t.academic_year IS DISTINCT FROM a.academic_year OR t.academic_year IS DISTINCT FROM g.academic_year) THEN RAISE EXCEPTION 'Cross-year links found'; END IF;
END $contract$;
DO $not_applied$
BEGIN
 IF EXISTS(SELECT 1 FROM pg_attribute WHERE NOT attisdropped AND
 ((attrelid=to_regclass('public.coop_activities') AND attname::text IN ('created_by_admin','updated_by_admin'))
 OR (attrelid=to_regclass('public.coop_activity_history') AND attname::text='admin_id')))
 OR to_regclass('public.coop_activity_group_history') IS NOT NULL
 OR to_regprocedure('public.coop_activity_admin_creator_guard()') IS NOT NULL
 OR to_regprocedure('public.coop_activity_group_history_guard()') IS NOT NULL THEN
  RAISE EXCEPTION 'Actor objects already exist or partial activation detected; stop, do not rerun Forward';
 END IF;
 IF EXISTS(SELECT 1 FROM public.coop_activities a LEFT JOIN public.department_staffs c ON c.id=a.created_by LEFT JOIN public.department_staffs u ON u.id=a.updated_by WHERE c.id IS NULL OR u.id IS NULL)
 OR EXISTS(SELECT 1 FROM public.coop_activity_history h LEFT JOIN public.department_staffs s ON s.id=h.staff_id LEFT JOIN public.coop_activities a ON a.id=h.activity_id WHERE s.id IS NULL OR a.id IS NULL) THEN
  RAISE EXCEPTION 'Missing historical Staff/activity attribution; no automatic repair allowed';
 END IF;
END $not_applied$;
COMMIT;
SELECT current_database() AS database_name,current_setting('server_version') AS postgres_version,
 (SELECT count(*) FROM public.coop_activities) AS activities,
 (SELECT count(*) FROM public.coop_activity_history) AS history,
 (SELECT count(*) FROM public.coop_activity_groups) AS groups,
 (SELECT count(*) FROM public.coop_activity_targets) AS targets,
 (SELECT count(*) FROM public.coop_activities WHERE created_by IS NULL OR updated_by IS NULL) AS invalid_staff_activity_actors,
 (SELECT count(*) FROM public.coop_activity_history WHERE staff_id IS NULL) AS invalid_staff_history_actors,
 false AS admin_writes_enabled_by_this_script;
