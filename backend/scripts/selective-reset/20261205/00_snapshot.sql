-- Internal SELECT-only include. Policy is supplied by Invoke-SelectiveReset.ps1.
-- Never export account values: table fingerprints are calculated inside PostgreSQL.
SELECT jsonb_build_object(
 'database',current_database(),'major',current_setting('server_version_num')::int/10000,
 'cluster',(SELECT system_identifier::text FROM pg_control_system()),
 'relations',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.name) FROM (
   SELECT c.oid::text id,c.relname name,c.relkind,c.relrowsecurity,c.relforcerowsecurity,c.relacl,c.relowner,
     CASE WHEN c.relkind IN ('v','m') THEN pg_get_viewdef(c.oid,true) END view_definition
   FROM pg_class c WHERE c.relnamespace='public'::regnamespace AND c.relkind IN ('r','p','f','v','m','S')) x),
 'columns',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.table_name,x.attnum) FROM (
   SELECT c.relname table_name,a.attnum,a.attname,format_type(a.atttypid,a.atttypmod) type,
     a.attnotnull,a.attidentity,a.attgenerated,pg_get_expr(d.adbin,d.adrelid) default_expression,a.attcollation
   FROM pg_attribute a JOIN pg_class c ON c.oid=a.attrelid
   LEFT JOIN pg_attrdef d ON d.adrelid=a.attrelid AND d.adnum=a.attnum
   WHERE c.relnamespace='public'::regnamespace AND c.relkind IN ('r','p','f') AND a.attnum>0 AND NOT a.attisdropped) x),
 'constraints',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.table_name,x.name) FROM (
   SELECT k.conrelid::regclass::text table_name,k.conname name,k.contype,k.convalidated,k.condeferrable,k.condeferred,
     k.conkey,k.confkey,k.confrelid,k.confdeltype,k.confupdtype,pg_get_constraintdef(k.oid,true) definition
   FROM pg_constraint k WHERE k.connamespace='public'::regnamespace
     OR k.confrelid IN(SELECT oid FROM pg_class WHERE relnamespace='public'::regnamespace)) x),
 'indexes',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.name) FROM (
   SELECT c.relname name,i.indisvalid,i.indisready,i.indisunique,i.indisprimary,pg_get_indexdef(i.indexrelid) definition
   FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid WHERE c.relnamespace='public'::regnamespace) x),
 'triggers',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.table_name,x.name) FROM (
   SELECT t.tgrelid::regclass::text table_name,t.tgname name,t.tgenabled,t.tgtype,t.tgfoid,
     pg_get_triggerdef(t.oid,true) definition,pg_get_functiondef(t.tgfoid) function_definition
   FROM pg_trigger t WHERE NOT t.tgisinternal AND t.tgrelid IN(SELECT oid FROM pg_class WHERE relnamespace='public'::regnamespace)) x),
 'internal_triggers',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.tgrelid,x.tgname) FROM (
   SELECT t.tgrelid,t.tgname,t.tgenabled,t.tgtype,t.tgfoid,pg_get_triggerdef(t.oid,true) definition
   FROM pg_trigger t WHERE t.tgisinternal AND t.tgrelid IN(SELECT oid FROM pg_class WHERE relnamespace='public'::regnamespace)) x),
 'functions',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.id) FROM (
   SELECT p.oid::regprocedure::text id,pg_get_functiondef(p.oid) definition,p.proacl,p.proowner
   FROM pg_proc p WHERE p.pronamespace='public'::regnamespace AND p.prokind IN ('f','p')) x),
 'enums',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.name,x.enumsortorder) FROM (
   SELECT t.typname name,e.enumsortorder,e.enumlabel FROM pg_enum e JOIN pg_type t ON t.oid=e.enumtypid
   WHERE t.typnamespace='public'::regnamespace) x),
 'rules',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.oid) FROM (
   SELECT r.oid,pg_get_ruledef(r.oid,true) definition FROM pg_rewrite r
   WHERE r.ev_class IN(SELECT oid FROM pg_class WHERE relnamespace='public'::regnamespace)) x),
 'policies',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.tablename,x.policyname) FROM pg_policies x WHERE schemaname='public'),
 'sequence_definitions',(SELECT jsonb_agg(to_jsonb(x)-'last_value' ORDER BY x.sequencename) FROM pg_sequences x WHERE schemaname='public'),
 'roles',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.rolname) FROM (
   SELECT oid,rolname,rolsuper,rolinherit,rolcreaterole,rolcreatedb,rolcanlogin,rolreplication,rolbypassrls,rolconnlimit,rolvaliduntil,rolconfig FROM pg_roles) x),
 'role_memberships',(SELECT jsonb_agg(to_jsonb(x) ORDER BY x.roleid,x.member,x.grantor) FROM pg_auth_members x)
) AS reset_catalog
\gset

WITH policy AS (
 SELECT value name,'DELETE ALL ROWS' action,'' predicate FROM jsonb_array_elements_text(current_setting('fitm.reset_policy')::jsonb->'deleteAll')
 UNION ALL SELECT value,'PRESERVE ALL ROWS','' FROM jsonb_array_elements_text(current_setting('fitm.reset_policy')::jsonb->'preserve')
 UNION ALL SELECT key,'DELETE TARGETED ROWS ONLY',value FROM jsonb_each_text(current_setting('fitm.reset_policy')::jsonb->'targeted')
), fingerprints AS (
 SELECT *,query_to_xml(format($q$SELECT count(*) n,md5(coalesce(string_agg(h,'' ORDER BY h),'')) digest
 FROM(SELECT md5(to_jsonb(t)::text) h FROM public.%I t) v$q$,name),false,true,'') all_xml,
 CASE WHEN action<>'DELETE ALL ROWS' THEN query_to_xml(format($q$SELECT count(*) n,md5(coalesce(string_agg(h,'' ORDER BY h),'')) digest
 FROM(SELECT md5(to_jsonb(t)::text) h FROM public.%I t %s) v$q$,name,CASE WHEN predicate='' THEN '' ELSE 'WHERE ('||predicate||') IS NOT TRUE' END),false,true,'') END protected_xml
 FROM policy
)
SELECT jsonb_object_agg(name,jsonb_build_object('count',(xpath('/row/n/text()',all_xml))[1]::text::bigint,
 'digest',(xpath('/row/digest/text()',all_xml))[1]::text,'action',action)) reset_data,
 jsonb_object_agg(name,jsonb_build_object('count',(xpath('/row/n/text()',protected_xml))[1]::text::bigint,
 'digest',(xpath('/row/digest/text()',protected_xml))[1]::text)) FILTER(WHERE protected_xml IS NOT NULL) reset_protected
FROM fingerprints
\gset
