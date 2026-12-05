-- USER-RUN READ ONLY. No backup, data export, seed or persistent objects.
-- Run through the accompanying PowerShell wrapper; do not use old reset scripts.
\set ON_ERROR_STOP on
\set reset_preflight_complete false
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='120s';
SET LOCAL search_path=pg_catalog,public;
SET LOCAL TIME ZONE 'UTC';
SET LOCAL datestyle='ISO,YMD';
SET LOCAL bytea_output='hex';
SET LOCAL extra_float_digits=3;
DO $guard$
DECLARE p jsonb:=current_setting('fitm.reset_policy')::jsonb; expected text[]; actual text[]; k record; join_sql text; not_null_sql text; bad boolean;
BEGIN
 IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16
   OR p->>'database'<>'intern_system' OR (p->>'version')::int<>1 THEN RAISE EXCEPTION 'RESET_TARGET_OR_POLICY_MISMATCH'; END IF;
 SELECT array_agg(name ORDER BY name) INTO expected FROM (
  SELECT value name FROM jsonb_array_elements_text(p->'deleteAll') UNION ALL
  SELECT value FROM jsonb_array_elements_text(p->'preserve') UNION ALL SELECT key FROM jsonb_each(p->'targeted')) x;
 SELECT array_agg(relname::text ORDER BY relname::text) INTO actual FROM pg_class WHERE relnamespace='public'::regnamespace AND relkind IN('r','p','f');
 IF actual IS DISTINCT FROM expected THEN RAISE EXCEPTION 'UNCLASSIFIED_OR_MISSING_TABLE_STOP'; END IF;
 IF EXISTS(SELECT 1 FROM pg_class WHERE relnamespace='public'::regnamespace AND relkind IN('p','f') OR relnamespace='public'::regnamespace AND relrowsecurity)
  OR EXISTS(SELECT 1 FROM pg_constraint WHERE connamespace='public'::regnamespace AND NOT convalidated
    AND NOT (contype='c' AND conrelid='public.coop_request_reviews'::regclass
      AND conname IN('coop_reviews_transition_check','coop_reviews_reason_check')
      AND NOT EXISTS(SELECT 1 FROM public.coop_request_reviews)))
  OR EXISTS(SELECT 1 FROM pg_class c WHERE c.relnamespace='public'::regnamespace AND c.relkind='r' AND NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid=c.oid AND contype='p'))
  OR EXISTS(SELECT 1 FROM pg_index i JOIN pg_class c ON c.oid=i.indrelid WHERE c.relnamespace='public'::regnamespace AND (NOT i.indisvalid OR NOT i.indisready))
  OR EXISTS(SELECT 1 FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid WHERE c.relnamespace='public'::regnamespace AND t.tgisinternal AND t.tgenabled<>'O')
 THEN RAISE EXCEPTION 'UNSUPPORTED_TABLE_RLS_OR_INTEGRITY_STOP'; END IF;
 IF EXISTS(SELECT 1 FROM pg_rewrite r JOIN pg_class c ON c.oid=r.ev_class WHERE c.relnamespace='public'::regnamespace AND c.relkind='r')
 THEN RAISE EXCEPTION 'TABLE_REWRITE_RULE_REQUIRES_REVIEW'; END IF;
 FOR k IN SELECT * FROM pg_constraint WHERE contype='f' AND (connamespace='public'::regnamespace OR confrelid IN(SELECT oid FROM pg_class WHERE relnamespace='public'::regnamespace)) LOOP
  IF (SELECT relnamespace FROM pg_class WHERE oid=k.conrelid)<>'public'::regnamespace
    OR (SELECT relnamespace FROM pg_class WHERE oid=k.confrelid)<>'public'::regnamespace OR k.confmatchtype<>'s'
  THEN RAISE EXCEPTION 'CROSS_SCHEMA_OR_UNSUPPORTED_FK_STOP'; END IF;
  IF (SELECT relname FROM pg_class WHERE oid=k.conrelid) IN(SELECT jsonb_array_elements_text(p->'preserve'))
    AND (SELECT relname FROM pg_class WHERE oid=k.confrelid) IN(SELECT jsonb_array_elements_text(p->'deleteAll'))
  THEN RAISE EXCEPTION 'PROTECTED_CHILD_REFERENCES_DELETE_PARENT'; END IF;
  SELECT string_agg(format('c.%I=p.%I',a.attname,b.attname),' AND ' ORDER BY x.ord),
    string_agg(format('c.%I IS NOT NULL',a.attname),' AND ' ORDER BY x.ord)
  INTO join_sql,not_null_sql FROM unnest(k.conkey,k.confkey) WITH ORDINALITY x(cn,pn,ord)
    JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=x.cn JOIN pg_attribute b ON b.attrelid=k.confrelid AND b.attnum=x.pn;
  EXECUTE format('SELECT EXISTS(SELECT 1 FROM %s c WHERE %s AND NOT EXISTS(SELECT 1 FROM %s p WHERE %s))',k.conrelid::regclass,not_null_sql,k.confrelid::regclass,join_sql) INTO bad;
  IF bad THEN RAISE EXCEPTION 'EXISTING_ORPHAN_STOP: %',k.conname; END IF;
 END LOOP;
 IF EXISTS(SELECT 1 FROM public.google_identities WHERE actor_type='student' AND (student_id IS NULL OR teacher_id IS NOT NULL OR staff_id IS NOT NULL))
  OR EXISTS(SELECT 1 FROM public.google_identities WHERE actor_type IS DISTINCT FROM 'student' AND student_id IS NOT NULL)
  OR EXISTS(SELECT 1 FROM public.google_identities WHERE actor_type IS NULL OR actor_type NOT IN('student','teacher','department_staff'))
  OR EXISTS(SELECT 1 FROM public.admin_account_controls WHERE actor_type IS NULL OR actor_type NOT IN('student','teacher','department_staff','super_admin'))
  OR EXISTS(SELECT 1 FROM public.google_auth_requests WHERE role IS NULL OR role NOT IN('auto','student','teacher','department_head','department_staff'))
  OR EXISTS(SELECT 1 FROM public.students s WHERE EXISTS(SELECT 1 FROM public.teachers WHERE id=s.id) OR EXISTS(SELECT 1 FROM public.department_staffs WHERE id=s.id) OR EXISTS(SELECT 1 FROM public.super_admins WHERE id=s.id))
 THEN RAISE EXCEPTION 'SHARED_OR_UNKNOWN_IDENTITY_REQUIRES_REVIEW'; END IF;
 -- Every DELETE-capable business trigger must be explicitly reviewed. F05 guards stay enabled.
 IF EXISTS(SELECT 1 FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_proc f ON f.oid=t.tgfoid
  WHERE c.relnamespace='public'::regnamespace AND NOT t.tgisinternal AND (t.tgtype::int & 8)=8
    AND c.relname IN(SELECT jsonb_array_elements_text(p->'deleteAll'))
    AND (t.tgenabled<>'O' OR NOT EXISTS(SELECT 1 FROM jsonb_array_elements((p->'temporaryDeleteTriggers')||(p->'enabledDeleteGuards')) a
      WHERE a->>0=c.relname AND a->>1=t.tgname AND a->>2=f.proname AND f.pronamespace='public'::regnamespace)))
 THEN RAISE EXCEPTION 'UNREVIEWED_DELETE_TRIGGER_OR_STATE_STOP'; END IF;
 IF (SELECT count(*) FROM pg_trigger WHERE tgrelid='public.student_consent_documents'::regclass
   AND tgname IN('student_consent_append','student_consent_no_truncate') AND tgenabled='O')<>2
 THEN RAISE EXCEPTION 'CONSENT_IMMUTABILITY_NOT_READY'; END IF;
END $guard$;
\ir 00_snapshot.sql
\set reset_before_catalog :reset_catalog
\set reset_before_data :reset_data
\set reset_before_protected :reset_protected
SELECT key table_name,value->>'action' classification,(value->>'count')::bigint rows
FROM jsonb_each(:'reset_data'::jsonb) ORDER BY key;
SELECT 'FITM_PREFLIGHT:'||jsonb_build_object('catalog_md5',md5(:'reset_catalog'::jsonb::text),
 'baseline_md5',md5(:'reset_data'::jsonb::text),'counts',:'reset_data'::jsonb,
 'protected',:'reset_protected'::jsonb,'catalog',:'reset_catalog'::jsonb)::text;
COMMIT;
\set reset_preflight_complete true
