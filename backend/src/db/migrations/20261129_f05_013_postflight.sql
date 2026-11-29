\set ON_ERROR_STOP on
-- Read-only catalog verification; not a runtime acceptance test.
BEGIN READ ONLY;
DO $postflight$
DECLARE allowed jsonb; expression text; col record;
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::integer NOT BETWEEN 160000 AND 169999 OR pg_is_in_recovery() THEN
    RAISE EXCEPTION 'Expected writable PostgreSQL 16 intern_system; review target';
  END IF;
  FOR col IN SELECT * FROM (VALUES
    ('f05_mutation_audits','id','uuid',true),
    ('f05_mutation_audits','department_staff_id','uuid',false),
    ('f05_mutation_audits','super_admin_id','uuid',false),
    ('f05_mutation_audits','action','text',true),
    ('f05_mutation_audits','target_type','text',true),
    ('f05_mutation_audits','resource_name','text',true),
    ('f05_mutation_audits','reason','text',true),
    ('f05_mutation_audits','target_id','uuid',true),
    ('f05_mutation_audits','request_id','uuid',true),
    ('f05_mutation_audits','before_snapshot','jsonb',true),
    ('f05_mutation_audits','after_snapshot','jsonb',true),
    ('f05_mutation_audits','created_at','timestamp with time zone',true),
    ('f05_staff_permissions','department_staff_id','uuid',true),
    ('f05_staff_permissions','permissions','jsonb',true),
    ('f05_staff_permissions','scope','text',true),
    ('f05_staff_permissions','version','integer',true),
    ('f05_staff_permissions','granted_by','uuid',true),
    ('f05_staff_permissions','updated_at','timestamp with time zone',true)
  ) v(table_name,column_name,type_name,required) LOOP
    IF NOT EXISTS(SELECT 1 FROM pg_attribute a WHERE a.attrelid=to_regclass('public.'||col.table_name) AND a.attname=col.column_name AND a.attnum>0 AND NOT a.attisdropped AND a.attnotnull=col.required AND format_type(a.atttypid,a.atttypmod)=col.type_name) THEN RAISE EXCEPTION 'Missing/different column %.%',col.table_name,col.column_name; END IF;
  END LOOP;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND contype='p' AND pg_get_constraintdef(oid,true)='PRIMARY KEY (id)') OR NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_staff_permissions'::regclass AND contype='p' AND pg_get_constraintdef(oid,true)='PRIMARY KEY (department_staff_id)') THEN RAISE EXCEPTION 'Missing F05 primary keys'; END IF;
  IF (SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND c.relname IN ('companies','job_postings','coop_requests','f05_mutation_audits','f05_staff_permissions') AND c.relkind='r' AND NOT c.relrowsecurity)<>5 THEN RAISE EXCEPTION 'Missing tables or restricted visibility'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND conname='f05_audit_actor_check' AND contype='c' AND convalidated AND replace(regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g'),'public.','')='num_nonnullsdepartment_staff_id,super_admin_id=1') THEN RAISE EXCEPTION 'Missing/different check f05_audit_actor_check'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND conname='f05_audit_action_check' AND contype='c' AND convalidated AND replace(regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g'),'public.','')='action=ANYARRAY[''COMPANY_DELETE''::text,''JOB_POSTING_DELETE''::text,''JOB_POSTING_WITHDRAW''::text]') THEN RAISE EXCEPTION 'Missing/different check f05_audit_action_check'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND conname='f05_audit_target_check' AND contype='c' AND convalidated AND replace(regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g'),'public.','')='action=''COMPANY_DELETE''::textANDtarget_type=''company''::textORaction=ANYARRAY[''JOB_POSTING_DELETE''::text,''JOB_POSTING_WITHDRAW''::text]ANDtarget_type=''job_posting''::text') THEN RAISE EXCEPTION 'Missing/different check f05_audit_target_check'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND conname='f05_audit_text_check' AND contype='c' AND convalidated AND replace(regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g'),'public.','')='char_lengthbtrimresource_name>0ANDchar_lengthresource_name<=255ANDchar_lengthbtrimreason>0ANDchar_lengthreason<=2000') THEN RAISE EXCEPTION 'Missing/different check f05_audit_text_check'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND conname='f05_audit_snapshot_check' AND contype='c' AND convalidated AND replace(regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g'),'public.','')='jsonb_typeofbefore_snapshot=''object''::textANDjsonb_typeofafter_snapshot=''object''::text') THEN RAISE EXCEPTION 'Missing/different check f05_audit_snapshot_check'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_staff_permissions'::regclass AND conname='f05_staff_scope_check' AND contype='c' AND convalidated AND replace(regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g'),'public.','')='scope=''directory''::textANDversion>0') THEN RAISE EXCEPTION 'Missing/different check f05_staff_scope_check'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_staff_permissions'::regclass AND conname='f05_staff_permissions_check' AND contype='c' AND convalidated AND replace(regexp_replace(pg_get_expr(conbin,conrelid),'[[:space:]()]','','g'),'public.','')='jsonb_typeofpermissions=''array''::textANDpermissions<@''["companies.delete","job-postings.delete","job-postings.withdraw"]''::jsonb') THEN RAISE EXCEPTION 'Missing/different check f05_staff_permissions_check'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND contype='f' AND convalidated AND NOT condeferrable AND replace(regexp_replace(pg_get_constraintdef(oid,true),'[[:space:]()]','','g'),'public.','')='FOREIGNKEYdepartment_staff_idREFERENCESdepartment_staffsidONUPDATECASCADEONDELETERESTRICT') THEN RAISE EXCEPTION 'Missing RESTRICT FK f05_mutation_audits.department_staff_id'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND contype='f' AND convalidated AND NOT condeferrable AND replace(regexp_replace(pg_get_constraintdef(oid,true),'[[:space:]()]','','g'),'public.','')='FOREIGNKEYsuper_admin_idREFERENCESsuper_adminsidONUPDATECASCADEONDELETERESTRICT') THEN RAISE EXCEPTION 'Missing RESTRICT FK f05_mutation_audits.super_admin_id'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_staff_permissions'::regclass AND contype='f' AND convalidated AND NOT condeferrable AND replace(regexp_replace(pg_get_constraintdef(oid,true),'[[:space:]()]','','g'),'public.','')='FOREIGNKEYdepartment_staff_idREFERENCESdepartment_staffsidONUPDATECASCADEONDELETERESTRICT') THEN RAISE EXCEPTION 'Missing RESTRICT FK f05_staff_permissions.department_staff_id'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_staff_permissions'::regclass AND contype='f' AND convalidated AND NOT condeferrable AND replace(regexp_replace(pg_get_constraintdef(oid,true),'[[:space:]()]','','g'),'public.','')='FOREIGNKEYgranted_byREFERENCESsuper_adminsidONUPDATECASCADEONDELETERESTRICT') THEN RAISE EXCEPTION 'Missing RESTRICT FK f05_staff_permissions.granted_by'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.coop_requests'::regclass AND contype='f' AND convalidated AND NOT condeferrable AND replace(regexp_replace(pg_get_constraintdef(oid,true),'[[:space:]()]','','g'),'public.','')='FOREIGNKEYcompany_idREFERENCEScompaniesidONUPDATECASCADEONDELETERESTRICT') THEN RAISE EXCEPTION 'Missing RESTRICT FK coop_requests.company_id'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.coop_requests'::regclass AND contype='f' AND convalidated AND NOT condeferrable AND replace(regexp_replace(pg_get_constraintdef(oid,true),'[[:space:]()]','','g'),'public.','')='FOREIGNKEYjob_posting_idREFERENCESjob_postingsidONUPDATECASCADEONDELETERESTRICT') THEN RAISE EXCEPTION 'Missing RESTRICT FK coop_requests.job_posting_id'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace JOIN pg_language l ON l.oid=p.prolang WHERE n.nspname='public' AND p.proname='f05_audit_immutable' AND p.pronargs=0 AND p.prorettype='trigger'::regtype AND NOT p.prosecdef AND l.lanname='plpgsql' AND btrim(p.prosrc)=btrim('BEGIN RAISE EXCEPTION ''F05 mutation audit is append-only'' USING ERRCODE=''23514''; END;') AND EXISTS(SELECT 1 FROM unnest(p.proconfig) cfg WHERE replace(cfg,' ','')='search_path=pg_catalog,public')) THEN RAISE EXCEPTION 'Missing/different function f05_audit_immutable'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace JOIN pg_language l ON l.oid=p.prolang WHERE n.nspname='public' AND p.proname='f05_resource_delete_guard' AND p.pronargs=0 AND p.prorettype='trigger'::regtype AND NOT p.prosecdef AND l.lanname='plpgsql' AND btrim(p.prosrc)=btrim('DECLARE ref record; found_ref boolean; target uuid := OLD.id;
BEGIN
  IF TG_TABLE_NAME = ''job_postings'' THEN
    IF OLD.status NOT IN (''pending_email_verification'',''pending_review'') OR OLD.published_at IS NOT NULL OR OLD.reviewed_at IS NOT NULL OR OLD.withdrawn_at IS NOT NULL THEN
      RAISE EXCEPTION ''Job publication or review history must be retained'' USING ERRCODE=''23503'';
    END IF;
    IF EXISTS(SELECT 1 FROM public.company_access_tokens WHERE job_submission_id=OLD.submission_id AND purpose=''email_verification'' AND used_at IS NULL AND revoked_at IS NULL AND expires_at>clock_timestamp()) THEN
      RAISE EXCEPTION ''Submission verification is still outstanding'' USING ERRCODE=''23503'';
    END IF;
  END IF;
  IF EXISTS(SELECT 1 FROM public.f05_mutation_audits WHERE target_id=target AND target_type=CASE WHEN TG_TABLE_NAME=''companies'' THEN ''company'' ELSE ''job_posting'' END)
     OR EXISTS(SELECT 1 FROM public.admin_audit_logs WHERE target_id=target::text AND target_type=CASE WHEN TG_TABLE_NAME=''companies'' THEN ''company'' ELSE ''job_posting'' END) THEN
    RAISE EXCEPTION ''Resource has retained audit history'' USING ERRCODE=''23503'';
  END IF;
  FOR ref IN
    SELECT n.nspname,c.relname,c.relrowsecurity,k.convalidated,k.confdeltype,k.conkey,k.confkey,a.attname,b.attname target_column
    FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace
    LEFT JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=k.conkey[1]
    LEFT JOIN pg_attribute b ON b.attrelid=k.confrelid AND b.attnum=k.confkey[1]
    WHERE k.contype=''f'' AND k.confrelid=TG_RELID
  LOOP
    IF NOT ref.convalidated OR ref.relrowsecurity OR cardinality(ref.conkey)<>1 OR cardinality(ref.confkey)<>1 OR ref.target_column<>''id'' THEN
      RAISE EXCEPTION ''Reference schema cannot be safely inspected'' USING ERRCODE=''23503'';
    END IF;
    IF TG_TABLE_NAME=''job_postings'' AND ref.nspname=''public'' AND ref.relname=''job_posting_work_modes'' AND ref.attname=''job_posting_id'' AND ref.confdeltype=''c'' THEN CONTINUE; END IF;
    EXECUTE format(''SELECT EXISTS(SELECT 1 FROM %I.%I WHERE %I=$1)'',ref.nspname,ref.relname,ref.attname) INTO found_ref USING target;
    IF found_ref THEN RAISE EXCEPTION ''Resource has retained references'' USING ERRCODE=''23503''; END IF;
  END LOOP;
  RETURN OLD;
END;') AND EXISTS(SELECT 1 FROM unnest(p.proconfig) cfg WHERE replace(cfg,' ','')='search_path=pg_catalog,public')) THEN RAISE EXCEPTION 'Missing/different function f05_resource_delete_guard'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_trigger t JOIN pg_proc p ON p.oid=t.tgfoid JOIN pg_namespace n ON n.oid=p.pronamespace WHERE t.tgrelid='public.f05_mutation_audits'::regclass AND t.tgname='f05_audit_immutable_rows' AND NOT t.tgisinternal AND t.tgtype=27 AND t.tgenabled IN ('O','A') AND p.proname='f05_audit_immutable' AND n.nspname='public') THEN RAISE EXCEPTION 'Missing/disabled trigger f05_audit_immutable_rows'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_trigger t JOIN pg_proc p ON p.oid=t.tgfoid JOIN pg_namespace n ON n.oid=p.pronamespace WHERE t.tgrelid='public.f05_mutation_audits'::regclass AND t.tgname='f05_audit_immutable_truncate' AND NOT t.tgisinternal AND t.tgtype=34 AND t.tgenabled IN ('O','A') AND p.proname='f05_audit_immutable' AND n.nspname='public') THEN RAISE EXCEPTION 'Missing/disabled trigger f05_audit_immutable_truncate'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_trigger t JOIN pg_proc p ON p.oid=t.tgfoid JOIN pg_namespace n ON n.oid=p.pronamespace WHERE t.tgrelid='public.companies'::regclass AND t.tgname='f05_company_delete_guard' AND NOT t.tgisinternal AND t.tgtype=11 AND t.tgenabled IN ('O','A') AND p.proname='f05_resource_delete_guard' AND n.nspname='public') THEN RAISE EXCEPTION 'Missing/disabled trigger f05_company_delete_guard'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_trigger t JOIN pg_proc p ON p.oid=t.tgfoid JOIN pg_namespace n ON n.oid=p.pronamespace WHERE t.tgrelid='public.job_postings'::regclass AND t.tgname='f05_job_delete_guard' AND NOT t.tgisinternal AND t.tgtype=11 AND t.tgenabled IN ('O','A') AND p.proname='f05_resource_delete_guard' AND n.nspname='public') THEN RAISE EXCEPTION 'Missing/disabled trigger f05_job_delete_guard'; END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_index i WHERE i.indrelid='public.f05_mutation_audits'::regclass AND i.indisunique AND i.indisvalid AND i.indisready AND i.indpred IS NULL AND i.indkey::text=(SELECT attnum::text FROM pg_attribute WHERE attrelid=i.indrelid AND attname='request_id')) THEN RAISE EXCEPTION 'Missing request id uniqueness'; END IF;
  SELECT pg_get_expr(conbin,conrelid) INTO STRICT expression FROM pg_constraint WHERE conrelid='public.super_admins'::regclass AND conname='super_admin_permissions_check' AND convalidated;
  allowed := substring(expression FROM 'permissions <@ ''([^'']+)''::jsonb')::jsonb;
  -- Accept only the known complete CHECK shape, including identity/session guards.
  IF allowed IS NULL OR jsonb_typeof(allowed)<>'array' THEN
    RAISE EXCEPTION 'Admin permission allowlist missing or not an array';
  END IF;
  IF replace(regexp_replace(replace(expression,quote_literal(allowed::text)||'::jsonb','''__ALLOWLIST__''::jsonb'),'[[:space:]()]','','g'),'::text','')
    <> 'jsonb_typeofpermissions=''array''ANDpermissions<@''__ALLOWLIST__''::jsonbANDsession_version>=0ANDemail=lowerbtrimemail' THEN
    RAISE EXCEPTION 'Admin permission CHECK shape differs; email/session validation must be preserved';
  END IF;
  IF jsonb_array_length(allowed)<>15 OR NOT (allowed @> '["companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb AND allowed <@ '["companies.read","companies.manage","job-postings.review","companies.delete","job-postings.delete","job-postings.withdraw","coop-search.read","topic-exams.manage","overview.read","accounts.read","accounts.write","accounts.status","permissions.write","settings.write","audit.read"]'::jsonb) THEN RAISE EXCEPTION 'Admin allowlist differs from current 15-key source policy'; END IF;
END;
$postflight$;
SELECT 'F05 schema contract inspected; application acceptance still pending' AS status;
COMMIT;
