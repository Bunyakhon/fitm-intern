-- PREFLIGHT PREPARED — NOT EXECUTED. PostgreSQL 16 / intern_system.
-- Read-only evidence companion; no DDL/DML, temp objects, explicit locks, sequences,
-- advisory locks, set_config, transaction commit/rollback or migration calls.
-- FUTURE AUTHORIZED USE ONLY: collect in one operator-owned REPEATABLE READ /
-- READ ONLY snapshot with effective search path [pg_catalog, public]. Read the
-- identity result FIRST and stop if target/settings are not confirmed. This
-- file does not enforce execution order or configure a session for the operator.
-- Do not copy metadata/captures containing sensitive information into chat/repo.
-- Expected contracts are source expectations, NOT actual verification results.
-- Full generated query plans/pure assessors remain in db/prepared; this fixed
-- SQL companion is not a replacement for all CHECK scans/keyed preservation.

-- Identity: independently confirm cluster/endpoint/database with the operator.
SELECT pg_catalog.current_database() AS database_name,
  pg_catalog.current_setting('server_version_num') AS version_num,
  pg_catalog.inet_server_addr()::text AS server_address,
  pg_catalog.inet_server_port() AS server_port,
  pg_catalog.pg_is_in_recovery() AS recovery,
  pg_catalog.current_setting('transaction_read_only') AS read_only,
  pg_catalog.current_setting('transaction_isolation') AS isolation,
  pg_catalog.current_setting('session_replication_role') AS replication_role,
  pg_catalog.current_schemas(true) AS effective_search_path,
  pg_catalog.txid_current_snapshot()::text AS snapshot;

-- Permission failure is NOT VERIFIED; do not grant privileges just to pass.
SELECT system_identifier::text FROM pg_catalog.pg_control_system();

-- Tables and unsupported public relation behavior, including cleanup descendants.
SELECT c.relname, c.relkind, c.relrowsecurity, c.relforcerowsecurity,
  c.relispartition, c.relhassubclass,
  EXISTS(SELECT 1 FROM pg_catalog.pg_inherits i WHERE i.inhrelid=c.oid OR i.inhparent=c.oid) AS inherited,
  EXISTS(SELECT 1 FROM pg_catalog.pg_rewrite r WHERE r.ev_class=c.oid) AS has_rules
FROM pg_catalog.pg_class c JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname='public' AND c.relkind IN ('r','p','f','v','m') ORDER BY c.relname;

-- Columns/types/defaults: compare with frozen registered source, not assumptions.
SELECT c.relname AS table_name, a.attname AS column_name,
  pg_catalog.format_type(a.atttypid,a.atttypmod) AS data_type,
  a.attnotnull, a.attidentity, a.attgenerated,
  pg_catalog.pg_get_expr(d.adbin,d.adrelid) AS default_sql
FROM pg_catalog.pg_attribute a JOIN pg_catalog.pg_class c ON c.oid=a.attrelid
JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
LEFT JOIN pg_catalog.pg_attrdef d ON d.adrelid=c.oid AND d.adnum=a.attnum
WHERE n.nspname='public' AND c.relkind='r' AND a.attnum>0 AND NOT a.attisdropped
ORDER BY c.relname,a.attnum;

-- PK/FK/CHECK/unique contracts, actual validation/deferred state, cross-schema FKs.
SELECT n.nspname AS schema_name, c.relname AS table_name, k.conname, k.contype,
  k.convalidated, k.condeferrable, k.condeferred,
  rn.nspname AS referenced_schema, rc.relname AS referenced_table,
  pg_catalog.pg_get_constraintdef(k.oid) AS definition
FROM pg_catalog.pg_constraint k JOIN pg_catalog.pg_class c ON c.oid=k.conrelid
JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
LEFT JOIN pg_catalog.pg_class rc ON rc.oid=k.confrelid
LEFT JOIN pg_catalog.pg_namespace rn ON rn.oid=rc.relnamespace
WHERE n.nspname='public' OR rn.nspname='public' ORDER BY n.nspname,c.relname,k.conname;

SELECT c.relname AS table_name, ic.relname AS index_name, i.indisprimary, i.indisunique,
  i.indisvalid, i.indisready, i.indimmediate, i.indnullsnotdistinct,
  pg_catalog.pg_get_indexdef(i.indexrelid) AS definition
FROM pg_catalog.pg_index i JOIN pg_catalog.pg_class c ON c.oid=i.indrelid
JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
JOIN pg_catalog.pg_class ic ON ic.oid=i.indexrelid
WHERE n.nspname='public' ORDER BY c.relname,ic.relname;

SELECT c.relname AS table_name, g.tgname, g.tgenabled, g.tgisinternal,
  pg_catalog.pg_get_triggerdef(g.oid) AS definition,
  pn.nspname AS function_schema, p.proname, p.prosecdef, p.proconfig,
  pg_catalog.pg_get_functiondef(p.oid) AS function_definition
FROM pg_catalog.pg_trigger g JOIN pg_catalog.pg_class c ON c.oid=g.tgrelid
JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
JOIN pg_catalog.pg_proc p ON p.oid=g.tgfoid JOIN pg_catalog.pg_namespace pn ON pn.oid=p.pronamespace
WHERE n.nspname='public' AND NOT g.tgisinternal ORDER BY c.relname,g.tgname;

SELECT evtname, evtenabled FROM pg_catalog.pg_event_trigger ORDER BY evtname;

SELECT d.classid::regclass::text AS object_class, d.deptype,
  pg_catalog.pg_describe_object(d.classid,d.objid,d.objsubid) AS dependent_object,
  pg_catalog.pg_describe_object(d.refclassid,d.refobjid,d.refobjsubid) AS referenced_object
FROM pg_catalog.pg_depend d WHERE d.refclassid='pg_catalog.pg_class'::regclass
AND d.refobjid IN (SELECT c.oid FROM pg_catalog.pg_class c JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
  WHERE n.nspname='public' AND c.relname IN ('coop_request_reviews','super_admins','admin_audit_logs','coop_documents','coop_document_revisions'))
ORDER BY d.classid,d.objid,d.objsubid,d.refobjid,d.refobjsubid;

-- Dynamic counts only: no permanent Student/personnel count from cleanup history.
SELECT 'students' AS table_name, pg_catalog.count(*)::text AS row_count FROM public.students
UNION ALL SELECT 'teachers',pg_catalog.count(*)::text FROM public.teachers
UNION ALL SELECT 'department_staffs',pg_catalog.count(*)::text FROM public.department_staffs
UNION ALL SELECT 'super_admins',pg_catalog.count(*)::text FROM public.super_admins
UNION ALL SELECT 'coop_request_reviews',pg_catalog.count(*)::text FROM public.coop_request_reviews
UNION ALL SELECT 'admin_audit_logs',pg_catalog.count(*)::text FROM public.admin_audit_logs
UNION ALL SELECT 'coop_documents',pg_catalog.count(*)::text FROM public.coop_documents
UNION ALL SELECT 'coop_document_revisions',pg_catalog.count(*)::text FROM public.coop_document_revisions;

-- Missing typed columns are read through whole-row JSON, never direct references.
SELECT r.actor_role, pg_catalog.count(*)::text AS row_count,
  pg_catalog.count(*) FILTER (WHERE r.teacher_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.teachers t WHERE t.id=r.teacher_id))::text AS dangling_teacher,
  pg_catalog.count(*) FILTER (WHERE r.department_staff_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.department_staffs s WHERE s.id=r.department_staff_id))::text AS dangling_staff,
  pg_catalog.count(*) FILTER (WHERE r.actor_role='super_admin' AND NOT EXISTS(SELECT 1 FROM public.super_admins a WHERE a.id::text=pg_catalog.to_jsonb(r)->>'super_admin_id'))::text AS dangling_admin
FROM public.coop_request_reviews r GROUP BY r.actor_role ORDER BY r.actor_role;

SELECT pg_catalog.count(*)::text AS dangling_audit_actor FROM public.admin_audit_logs a
WHERE NOT EXISTS(SELECT 1 FROM public.super_admins s WHERE s.id=a.actor_id);

-- Read evidence only; neither names nor a role imply signatory authority.
SELECT 'current' AS document_source, pg_catalog.count(*)::text AS row_count,
  pg_catalog.count(*) FILTER (WHERE pg_catalog.jsonb_typeof(snapshot) IS DISTINCT FROM 'object')::text AS invalid_snapshot,
  pg_catalog.count(*) FILTER (WHERE rendered_html IS NOT NULL AND content_sha256 IS DISTINCT FROM
    pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(rendered_html,'UTF8')),'hex'))::text AS checksum_mismatch
FROM public.coop_documents
UNION ALL SELECT 'revision',pg_catalog.count(*)::text,
  pg_catalog.count(*) FILTER (WHERE pg_catalog.jsonb_typeof(snapshot) IS DISTINCT FROM 'object')::text,
  pg_catalog.count(*) FILTER (WHERE rendered_html IS NOT NULL AND content_sha256 IS DISTINCT FROM
    pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(rendered_html,'UTF8')),'hex'))::text
FROM public.coop_document_revisions;
