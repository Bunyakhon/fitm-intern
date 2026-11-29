\set ON_ERROR_STOP on
-- Read-only target/contract inspection; this does not apply the migration.
BEGIN READ ONLY;
SELECT current_database() database_name,current_setting('server_version') postgres_version,pg_is_in_recovery() standby;
DO $preflight$
DECLARE ref record; allowed jsonb; expression text;
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::integer NOT BETWEEN 160000 AND 169999 OR pg_is_in_recovery() THEN
    RAISE EXCEPTION 'Expected writable PostgreSQL 16 intern_system; review target before applying';
  END IF;
  IF to_regclass('public.f05_mutation_audits') IS NOT NULL OR to_regclass('public.f05_staff_permissions') IS NOT NULL THEN
    RAISE EXCEPTION 'F05 schema already/partially exists; do not replay migration; inspect postflight';
  END IF;
  IF EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public' AND p.proname IN ('f05_audit_immutable','f05_resource_delete_guard')) THEN
    RAISE EXCEPTION 'F05 function name already exists; review partial deployment';
  END IF;
  PERFORM 'public.companies'::regclass,'public.job_postings'::regclass,'public.job_submissions'::regclass,'public.company_access_tokens'::regclass,
    'public.coop_requests'::regclass,'public.super_admins'::regclass,'public.department_staffs'::regclass,'public.admin_audit_logs'::regclass;
  FOR ref IN SELECT * FROM (VALUES ('company_id','companies'),('job_posting_id','job_postings')) v(field,parent)
  LOOP
    IF (SELECT count(*) FROM pg_constraint k WHERE k.conrelid='public.coop_requests'::regclass AND k.contype='f'
      AND k.conkey=ARRAY[(SELECT attnum FROM pg_attribute WHERE attrelid='public.coop_requests'::regclass AND attname=ref.field)]::smallint[]
      AND k.confrelid=to_regclass('public.'||ref.parent) AND k.confkey=ARRAY[(SELECT attnum FROM pg_attribute WHERE attrelid=to_regclass('public.'||ref.parent) AND attname='id')]::smallint[]
      AND k.confdeltype IN ('n','r') AND k.confupdtype='c' AND k.convalidated AND NOT k.condeferrable)<>1 THEN
      RAISE EXCEPTION 'Unexpected request FK for %; no changes applied',ref.field;
    END IF;
  END LOOP;
  SELECT pg_get_expr(conbin,conrelid) INTO STRICT expression FROM pg_constraint WHERE conrelid='public.super_admins'::regclass AND conname='super_admin_permissions_check' AND contype='c' AND convalidated;
  allowed := substring(expression FROM 'permissions <@ ''([^'']+)''::jsonb')::jsonb;
  -- Accept only the known complete CHECK shape, including identity/session guards.
  IF allowed IS NULL OR jsonb_typeof(allowed)<>'array' THEN
    RAISE EXCEPTION 'Admin permission allowlist missing or not an array';
  END IF;
  IF replace(regexp_replace(replace(expression,quote_literal(allowed::text)||'::jsonb','''__ALLOWLIST__''::jsonb'),'[[:space:]()]','','g'),'::text','')
    <> 'jsonb_typeofpermissions=''array''ANDpermissions<@''__ALLOWLIST__''::jsonbANDsession_version>=0ANDemail=lowerbtrimemail' THEN
    RAISE EXCEPTION 'Admin permission CHECK shape differs; email/session validation must be preserved';
  END IF;
  -- CO-09 baseline (8), previous F05/T03 source (12), or current policy (15).
  -- Compare sets and lengths: order is irrelevant; unknown/duplicate/missing keys fail closed.
  IF NOT EXISTS (
    SELECT 1 FROM (VALUES
      ('["topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb),
      ('["companies.read","companies.manage","job-postings.review","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb),
      ('["companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb)
    ) known(permissions)
    WHERE jsonb_array_length(allowed)=jsonb_array_length(known.permissions)
      AND allowed @> known.permissions AND allowed <@ known.permissions
  ) THEN
    RAISE EXCEPTION 'Unknown admin permission baseline; no changes applied';
  END IF;
  IF EXISTS (SELECT 1 FROM public.super_admins
    WHERE permissions IS NULL OR jsonb_typeof(permissions)<>'array'
      OR NOT (permissions <@ '["companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb)
      OR session_version IS NULL OR session_version<0 OR email::text IS DISTINCT FROM lower(btrim(email::text))) THEN
    RAISE EXCEPTION 'Existing account data violates target contract; no automatic repair or grants';
  END IF;
END;
$preflight$;
SELECT 'F05 preflight inspected; no schema/account changes; forward not executed' AS status;
COMMIT;
