-- USER APPLIES ONCE after approved Preflight + backup. NOT EXECUTED by Codex.
-- Keep Admin write endpoints disabled. Stop activity/group/account writes for this maintenance window.
-- Any exception aborts this entire transaction; issue ROLLBACK, inspect, do not continue individual statements.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '120s';
SET LOCAL search_path = pg_catalog, public;
DO $target$ BEGIN
 IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system'; END IF;
END $target$;
-- SHARE retains real principals; ACCESS EXCLUSIVE freezes all four F06 tables for exact preservation.
LOCK TABLE public.department_staffs,public.super_admins IN SHARE MODE;
LOCK TABLE public.coop_activities,public.coop_activity_history,public.coop_activity_groups,public.coop_activity_targets IN ACCESS EXCLUSIVE MODE;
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
CREATE TEMP TABLE f06_actor_preserved ON COMMIT DROP AS
SELECT 'activities'::text AS kind,to_jsonb(t) AS data FROM public.coop_activities t
 UNION ALL SELECT 'history',to_jsonb(t) FROM public.coop_activity_history t
 UNION ALL SELECT 'groups',to_jsonb(t) FROM public.coop_activity_groups t
 UNION ALL SELECT 'targets',to_jsonb(t) FROM public.coop_activity_targets t;
ALTER TABLE public.coop_activities
 ADD COLUMN created_by_admin uuid NULL,
 ADD COLUMN updated_by_admin uuid NULL,
 ALTER COLUMN created_by DROP NOT NULL,
 ALTER COLUMN updated_by DROP NOT NULL;
ALTER TABLE public.coop_activity_history ADD COLUMN admin_id uuid NULL, ALTER COLUMN staff_id DROP NOT NULL;
ALTER TABLE public.coop_activities
 ADD CONSTRAINT coop_activities_created_admin_fk FOREIGN KEY(created_by_admin) REFERENCES public.super_admins(id) ON DELETE RESTRICT ON UPDATE NO ACTION,
 ADD CONSTRAINT coop_activities_updated_admin_fk FOREIGN KEY(updated_by_admin) REFERENCES public.super_admins(id) ON DELETE RESTRICT ON UPDATE NO ACTION,
 ADD CONSTRAINT coop_activities_creator_actor_check CHECK(num_nonnulls(created_by,created_by_admin)=1),
 ADD CONSTRAINT coop_activities_updater_actor_check CHECK(num_nonnulls(updated_by,updated_by_admin)=1);
ALTER TABLE public.coop_activity_history
 ADD CONSTRAINT coop_activity_history_admin_fk FOREIGN KEY(admin_id) REFERENCES public.super_admins(id) ON DELETE RESTRICT ON UPDATE NO ACTION,
 ADD CONSTRAINT coop_activity_history_actor_check CHECK(num_nonnulls(staff_id,admin_id)=1);
CREATE INDEX coop_activities_created_admin ON public.coop_activities(created_by_admin) WHERE created_by_admin IS NOT NULL;
CREATE INDEX coop_activities_updated_admin ON public.coop_activities(updated_by_admin) WHERE updated_by_admin IS NOT NULL;
CREATE INDEX coop_activity_history_admin ON public.coop_activity_history(admin_id) WHERE admin_id IS NOT NULL;
-- The legacy trigger remains untouched and still enforces CAS, immutable creator/key/hash/time,
-- terminal cancellation and stable published_at. This additional trigger protects the Admin creator.
CREATE FUNCTION public.coop_activity_admin_creator_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog AS $body$
BEGIN
 IF NEW.created_by_admin IS DISTINCT FROM OLD.created_by_admin THEN RAISE EXCEPTION 'Activity Admin creator is immutable'; END IF;
 RETURN NEW;
END; $body$;
CREATE TRIGGER coop_activity_admin_creator_immutable BEFORE UPDATE ON public.coop_activities
 FOR EACH ROW EXECUTE FUNCTION public.coop_activity_admin_creator_guard();
-- Group revision history is separate from generic Admin/staff-account/F05 audit adapters:
-- none of those provides both typed actors, a group FK and unique(group_id,version).
-- Existing groups remain intact; do NOT invent a creator or backfill historical events.
CREATE TABLE public.coop_activity_group_history (
 id uuid CONSTRAINT coop_activity_group_history_pkey PRIMARY KEY,
 group_id uuid NOT NULL,
 version integer NOT NULL,
 action varchar(16) NOT NULL,
 staff_id uuid NULL,
 admin_id uuid NULL,
 actor_name varchar(255) NOT NULL,
 reason text NOT NULL DEFAULT '',
 snapshot jsonb NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 CONSTRAINT coop_activity_group_history_group_fk FOREIGN KEY(group_id) REFERENCES public.coop_activity_groups(id) ON DELETE RESTRICT ON UPDATE NO ACTION,
 CONSTRAINT coop_activity_group_history_staff_fk FOREIGN KEY(staff_id) REFERENCES public.department_staffs(id) ON DELETE RESTRICT ON UPDATE NO ACTION,
 CONSTRAINT coop_activity_group_history_admin_fk FOREIGN KEY(admin_id) REFERENCES public.super_admins(id) ON DELETE RESTRICT ON UPDATE NO ACTION,
 CONSTRAINT coop_activity_group_history_version_key UNIQUE(group_id,version),
 CONSTRAINT coop_activity_group_history_actor_check CHECK(num_nonnulls(staff_id,admin_id)=1),
 CONSTRAINT coop_activity_group_history_version_check CHECK(version>0),
 CONSTRAINT coop_activity_group_history_action_check CHECK(action IN ('created','updated')),
 CONSTRAINT coop_activity_group_history_snapshot_check CHECK(jsonb_typeof(snapshot)='object')
);
CREATE INDEX coop_activity_group_history_staff ON public.coop_activity_group_history(staff_id) WHERE staff_id IS NOT NULL;
CREATE INDEX coop_activity_group_history_admin ON public.coop_activity_group_history(admin_id) WHERE admin_id IS NOT NULL;
CREATE FUNCTION public.coop_activity_group_history_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog AS $body$
BEGIN
 RAISE EXCEPTION 'Activity group history is immutable';
END; $body$;
CREATE TRIGGER coop_activity_group_history_immutable BEFORE UPDATE OR DELETE ON public.coop_activity_group_history
 FOR EACH ROW EXECUTE FUNCTION public.coop_activity_group_history_guard();
CREATE TRIGGER coop_activity_group_history_no_truncate BEFORE TRUNCATE ON public.coop_activity_group_history
 FOR EACH STATEMENT EXECUTE FUNCTION public.coop_activity_group_history_guard();
-- Reuse the original immutable-history guard for TRUNCATE retention as well.
CREATE TRIGGER coop_activity_history_no_truncate BEFORE TRUNCATE ON public.coop_activity_history
 FOR EACH STATEMENT EXECUTE FUNCTION public.coop_activity_history_guard();
DO $preservation$
BEGIN
 IF EXISTS(
  (SELECT kind,data FROM pg_temp.f06_actor_preserved EXCEPT ALL
   SELECT kind,data FROM (SELECT 'activities'::text AS kind,to_jsonb(t) - ARRAY['created_by_admin','updated_by_admin'] AS data FROM public.coop_activities t
 UNION ALL SELECT 'history',to_jsonb(t) - 'admin_id' FROM public.coop_activity_history t
 UNION ALL SELECT 'groups',to_jsonb(t) FROM public.coop_activity_groups t
 UNION ALL SELECT 'targets',to_jsonb(t) FROM public.coop_activity_targets t) current_rows)
  UNION ALL
  (SELECT kind,data FROM (SELECT 'activities'::text AS kind,to_jsonb(t) - ARRAY['created_by_admin','updated_by_admin'] AS data FROM public.coop_activities t
 UNION ALL SELECT 'history',to_jsonb(t) - 'admin_id' FROM public.coop_activity_history t
 UNION ALL SELECT 'groups',to_jsonb(t) FROM public.coop_activity_groups t
 UNION ALL SELECT 'targets',to_jsonb(t) FROM public.coop_activity_targets t) current_rows EXCEPT ALL
   SELECT kind,data FROM pg_temp.f06_actor_preserved)
 ) THEN RAISE EXCEPTION 'F06 preservation failed: all original columns, links and history must remain identical'; END IF;
 IF EXISTS(SELECT 1 FROM public.coop_activity_group_history) THEN RAISE EXCEPTION 'No group history backfill is permitted'; END IF;
END $preservation$;
DO $actor_readiness$
DECLARE bad integer;
BEGIN
 IF to_regclass('public.coop_activity_group_history') IS NULL THEN RAISE EXCEPTION 'Actor/group history migration missing'; END IF;
 IF EXISTS(SELECT 1 FROM pg_class WHERE oid='public.coop_activity_group_history'::regclass AND (relkind<>'r' OR relrowsecurity OR relforcerowsecurity)) THEN RAISE EXCEPTION 'Group history table contract mismatch'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','created_by','uuid',false),('coop_activities','updated_by','uuid',false),
 ('coop_activities','created_by_admin','uuid',false),('coop_activities','updated_by_admin','uuid',false),
 ('coop_activity_history','staff_id','uuid',false),('coop_activity_history','admin_id','uuid',false),
 ('coop_activity_group_history','id','uuid',true),('coop_activity_group_history','group_id','uuid',true),
 ('coop_activity_group_history','version','integer',true),('coop_activity_group_history','action','character varying(16)',true),
 ('coop_activity_group_history','staff_id','uuid',false),('coop_activity_group_history','admin_id','uuid',false),
 ('coop_activity_group_history','actor_name','character varying(255)',true),('coop_activity_group_history','reason','text',true),
 ('coop_activity_group_history','snapshot','jsonb',true),('coop_activity_group_history','created_at','timestamp with time zone',true)
 ) e(tbl,col,typ,required) LEFT JOIN pg_attribute a ON a.attrelid=to_regclass('public.'||e.tbl) AND a.attname::text=e.col AND NOT a.attisdropped
 WHERE a.attnum IS NULL OR format_type(a.atttypid,a.atttypmod)<>e.typ OR a.attnotnull<>e.required;
 IF bad<>0 THEN RAISE EXCEPTION 'Actor/group-history column type or nullability mismatch'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','coop_activities_created_admin_fk',ARRAY['created_by_admin'],'super_admins'),
 ('coop_activities','coop_activities_updated_admin_fk',ARRAY['updated_by_admin'],'super_admins'),
 ('coop_activity_history','coop_activity_history_admin_fk',ARRAY['admin_id'],'super_admins'),
 ('coop_activity_group_history','coop_activity_group_history_group_fk',ARRAY['group_id'],'coop_activity_groups'),
 ('coop_activity_group_history','coop_activity_group_history_staff_fk',ARRAY['staff_id'],'department_staffs'),
 ('coop_activity_group_history','coop_activity_group_history_admin_fk',ARRAY['admin_id'],'super_admins')
 ) e(tbl,name,fields,target) WHERE NOT EXISTS(SELECT 1 FROM pg_constraint k WHERE k.conrelid=to_regclass('public.'||e.tbl)
 AND k.conname=e.name AND k.contype='f' AND k.convalidated AND NOT k.condeferrable AND k.confmatchtype='s'
 AND k.confrelid=to_regclass('public.'||e.target) AND k.confdeltype='r' AND k.confupdtype='a'
 AND ARRAY(SELECT a.attname::text FROM unnest(k.conkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=x.num ORDER BY ord)=e.fields
 AND ARRAY(SELECT a.attname::text FROM unnest(k.confkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.confrelid AND a.attnum=x.num ORDER BY ord)=ARRAY['id']);
 IF bad<>0 THEN RAISE EXCEPTION 'Typed actor/group history FK contract mismatch'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activity_group_history_pkey','p',ARRAY['id']),('coop_activity_group_history_version_key','u',ARRAY['group_id','version'])
 ) e(name,kind,fields) WHERE NOT EXISTS(SELECT 1 FROM pg_constraint k JOIN pg_index i ON i.indexrelid=k.conindid
 WHERE k.conrelid='public.coop_activity_group_history'::regclass AND k.conname=e.name AND k.contype::text=e.kind AND k.convalidated AND NOT k.condeferrable
 AND i.indisvalid AND i.indisready AND i.indisunique
 AND ARRAY(SELECT a.attname::text FROM unnest(k.conkey) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=x.num ORDER BY ord)=e.fields);
 IF bad<>0 THEN RAISE EXCEPTION 'Group history primary/revision key mismatch'; END IF;
 -- Strict, fail-closed CHECK definition comparison; only whitespace is normalized.
 -- Any harmless server rendering difference still requires review, never silent acceptance.
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','coop_activities_creator_actor_check','CHECK ((num_nonnulls(created_by, created_by_admin) = 1))'),
 ('coop_activities','coop_activities_updater_actor_check','CHECK ((num_nonnulls(updated_by, updated_by_admin) = 1))'),
 ('coop_activity_history','coop_activity_history_actor_check','CHECK ((num_nonnulls(staff_id, admin_id) = 1))'),
 ('coop_activity_group_history','coop_activity_group_history_actor_check','CHECK ((num_nonnulls(staff_id, admin_id) = 1))'),
 ('coop_activity_group_history','coop_activity_group_history_version_check','CHECK ((version > 0))'),
 ('coop_activity_group_history','coop_activity_group_history_action_check','CHECK (((action)::text = ANY ((ARRAY[''created''::character varying, ''updated''::character varying])::text[])))'),
 ('coop_activity_group_history','coop_activity_group_history_snapshot_check','CHECK ((jsonb_typeof(snapshot) = ''object''::text))')
 ) e(tbl,name,definition) LEFT JOIN pg_constraint k ON k.conrelid=to_regclass('public.'||e.tbl) AND k.conname=e.name
 WHERE k.oid IS NULL OR k.contype<>'c' OR NOT k.convalidated
 OR regexp_replace(pg_get_constraintdef(k.oid),'\s+','','g')<>regexp_replace(e.definition,'\s+','','g');
 IF bad<>0 THEN RAISE EXCEPTION 'Exactly-one actor or group-history CHECK definition mismatch'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','coop_activities_created_admin','created_by_admin'),('coop_activities','coop_activities_updated_admin','updated_by_admin'),
 ('coop_activity_history','coop_activity_history_admin','admin_id'),
 ('coop_activity_group_history','coop_activity_group_history_staff','staff_id'),('coop_activity_group_history','coop_activity_group_history_admin','admin_id')
 ) e(tbl,name,col) WHERE NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid JOIN pg_am am ON am.oid=c.relam
 WHERE i.indexrelid=to_regclass('public.'||e.name) AND i.indrelid=to_regclass('public.'||e.tbl) AND i.indisvalid AND i.indisready AND NOT i.indisunique
 AND am.amname='btree' AND i.indexprs IS NULL AND i.indnkeyatts=1 AND i.indnatts=1
 AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey::smallint[]) WITH ORDINALITY x(num,ord) JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=x.num ORDER BY ord)=ARRAY[e.col]
 AND pg_get_expr(i.indpred,i.indrelid)='('||e.col||' IS NOT NULL)');
 IF bad<>0 THEN RAISE EXCEPTION 'Actor retention indexes missing or invalid'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activity_admin_creator_guard', $expected$BEGIN
 IF NEW.created_by_admin IS DISTINCT FROM OLD.created_by_admin THEN RAISE EXCEPTION 'Activity Admin creator is immutable'; END IF;
 RETURN NEW;
END;$expected$),
 ('coop_activity_group_history_guard', $expected$BEGIN
 RAISE EXCEPTION 'Activity group history is immutable';
END;$expected$)
 ) e(name,body) WHERE NOT EXISTS(SELECT 1 FROM pg_proc p JOIN pg_language l ON l.oid=p.prolang
 WHERE p.oid=to_regprocedure('public.'||e.name||'()') AND p.prorettype='trigger'::regtype AND NOT p.prosecdef AND l.lanname='plpgsql'
 AND p.proconfig=ARRAY['search_path=pg_catalog'] AND btrim(replace(p.prosrc,E'\r\n',E'\n'),E' \t\n')=e.body);
 IF bad<>0 THEN RAISE EXCEPTION 'Admin creator/group history guard function mismatch'; END IF;
 SELECT count(*) INTO bad FROM (VALUES
 ('coop_activities','coop_activity_admin_creator_immutable','coop_activity_admin_creator_guard',19),
 ('coop_activity_group_history','coop_activity_group_history_immutable','coop_activity_group_history_guard',27),
 ('coop_activity_group_history','coop_activity_group_history_no_truncate','coop_activity_group_history_guard',34),
 ('coop_activity_history','coop_activity_history_no_truncate','coop_activity_history_guard',34)
 ) e(tbl,name,fn,kind) WHERE NOT EXISTS(SELECT 1 FROM pg_trigger t WHERE t.tgrelid=to_regclass('public.'||e.tbl) AND t.tgname=e.name
 AND NOT t.tgisinternal AND t.tgenabled IN ('O','A') AND t.tgtype=e.kind AND t.tgqual IS NULL AND t.tgnargs=0 AND t.tgfoid=to_regprocedure('public.'||e.fn||'()'));
 IF bad<>0 THEN RAISE EXCEPTION 'Actor/group history lifecycle trigger mismatch'; END IF;
 IF EXISTS(SELECT 1 FROM public.coop_activities WHERE num_nonnulls(created_by,created_by_admin)<>1 OR num_nonnulls(updated_by,updated_by_admin)<>1)
 OR EXISTS(SELECT 1 FROM public.coop_activity_history WHERE num_nonnulls(staff_id,admin_id)<>1)
 OR EXISTS(SELECT 1 FROM public.coop_activity_group_history WHERE num_nonnulls(staff_id,admin_id)<>1) THEN RAISE EXCEPTION 'Invalid typed actor rows'; END IF;
END $actor_readiness$;
COMMIT;
SELECT '20261212_coop_activity_admin_actor' AS prepared_change,
 'Check Messages for successful COMMIT and NO errors; then run Postflight' AS next_step,
 false AS admin_writes_enabled_by_this_script;
