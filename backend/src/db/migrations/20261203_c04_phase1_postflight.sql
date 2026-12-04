-- User-run read-only verification after forward apply; not runtime acceptance.
BEGIN READ ONLY;
DO $$ DECLARE expected record; BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN RAISE EXCEPTION 'Wrong target'; END IF;
  PERFORM 'public.coop_eligibility_criteria_sets'::regclass;
  IF EXISTS(SELECT 1 FROM public.coop_eligibility_criteria_sets WHERE gpax_threshold NOT BETWEEN 0 AND 4 OR gpax_operator<>'gt' OR revision<1 OR (archived_at IS NOT NULL AND is_active))
    OR EXISTS(SELECT 1 FROM public.coop_eligibility_criteria_sets WHERE is_active GROUP BY academic_year,program HAVING count(*)>1)
    OR EXISTS(SELECT 1 FROM public.coop_prerequisite_catalog_courses c JOIN public.coop_eligibility_criteria_sets s ON s.id=c.criteria_set_id WHERE c.program<>s.program)
    OR EXISTS(SELECT 1 FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id IS NULL AND (minimum_grade IS NOT NULL OR archived_at IS NOT NULL))
    OR EXISTS(SELECT 1 FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id IS NOT NULL AND (minimum_grade IS NULL OR minimum_grade NOT IN ('A','B+','B','C+','C')))
    THEN RAISE EXCEPTION 'C04 integrity violation'; END IF;
  -- Bind each index to its table, exact ordered keys, method, and simple predicate.
  -- Parenthesis/whitespace removal applies ONLY to these UUID/boolean predicates, never CHECK expressions.
  FOR expected IN SELECT * FROM (VALUES
    ('public.coop_eligibility_criteria_sets','coop_criteria_active_year_program',ARRAY['academic_year','program']::text[],'is_active=true'),
    ('public.coop_eligibility_criteria_sets','coop_criteria_id_program',ARRAY['id','program']::text[],NULL),
    ('public.coop_prerequisite_catalog_courses','coop_catalog_program_code_unique',ARRAY['program','course_code']::text[],'criteria_set_idISNULL'),
    ('public.coop_prerequisite_catalog_courses','coop_catalog_set_code_unique',ARRAY['criteria_set_id','course_code']::text[],'criteria_set_idISNOTNULL')
  ) v(relation,name,fields,predicate) LOOP
    IF NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class n ON n.oid=i.indexrelid JOIN pg_am am ON am.oid=n.relam
      WHERE i.indrelid=expected.relation::regclass AND n.relname=expected.name AND am.amname='btree'
        AND i.indisunique AND i.indisvalid AND i.indisready AND i.indislive AND NOT i.indisprimary
        AND NOT i.indnullsnotdistinct AND i.indexprs IS NULL
        AND i.indnkeyatts=cardinality(expected.fields) AND i.indnatts=i.indnkeyatts
        AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey::smallint[]) WITH ORDINALITY k(n,ord)
          JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=k.n ORDER BY k.ord)=expected.fields
        AND NOT EXISTS(SELECT 1 FROM unnest(i.indoption::smallint[]) o(value) WHERE o.value<>0)
        AND ((expected.predicate IS NULL AND i.indpred IS NULL) OR (expected.predicate IS NOT NULL AND i.indpred IS NOT NULL
          AND regexp_replace(pg_get_expr(i.indpred,i.indrelid),'[[:space:]()]','','g')=expected.predicate)))
      THEN RAISE EXCEPTION 'Index definition/predicate drift: %',expected.name; END IF;
  END LOOP;
  IF NOT EXISTS(SELECT 1 FROM pg_constraint c WHERE c.conrelid='public.coop_eligibility_criteria_sets'::regclass AND c.contype='p'
    AND c.convalidated AND NOT c.condeferrable AND NOT c.condeferred
    AND ARRAY(SELECT a.attname::text FROM unnest(c.conkey) WITH ORDINALITY k(n,ord)
      JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY k.ord)=ARRAY['id']::text[])
    THEN RAISE EXCEPTION 'Criteria-set PK drift'; END IF;
  FOR expected IN SELECT * FROM (VALUES
    ('public.coop_eligibility_criteria_sets',ARRAY['program']::text[],'public.coop_prerequisite_catalog_programs',ARRAY['program']::text[],'c','r'),
    ('public.coop_prerequisite_catalog_courses',ARRAY['criteria_set_id']::text[],'public.coop_eligibility_criteria_sets',ARRAY['id']::text[],'c','r'),
    ('public.coop_prerequisite_catalog_courses',ARRAY['criteria_set_id','program']::text[],'public.coop_eligibility_criteria_sets',ARRAY['id','program']::text[],'r','r'),
    ('public.coop_prerequisite_catalog_courses',ARRAY['updated_by']::text[],'public.department_staffs',ARRAY['id']::text[],'c','r')
  ) v(relation,fields,target,target_fields,update_action,delete_action) LOOP
    IF NOT EXISTS(SELECT 1 FROM pg_constraint c WHERE c.conrelid=expected.relation::regclass AND c.contype='f'
      AND c.confrelid=expected.target::regclass AND c.convalidated AND NOT c.condeferrable AND NOT c.condeferred
      AND c.confmatchtype='s' AND c.confupdtype::text=expected.update_action AND c.confdeltype::text=expected.delete_action
      AND ARRAY(SELECT a.attname::text FROM unnest(c.conkey) WITH ORDINALITY k(n,ord)
        JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY k.ord)=expected.fields
      AND ARRAY(SELECT a.attname::text FROM unnest(c.confkey) WITH ORDINALITY k(n,ord)
        JOIN pg_attribute a ON a.attrelid=c.confrelid AND a.attnum=k.n ORDER BY k.ord)=expected.target_fields)
      THEN RAISE EXCEPTION 'FK definition drift: % (%)',expected.relation,expected.fields; END IF;
  END LOOP;
  FOR expected IN SELECT * FROM (VALUES
    ('public.coop_eligibility_criteria_sets','coop_criteria_values'),
    ('public.coop_prerequisite_catalog_courses','coop_catalog_criteria_values'),
    ('public.staff_account_audit_logs','staff_account_audit_values'),
    ('public.super_admins','super_admin_permissions_check')
  ) v(relation,name) LOOP
    IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid=expected.relation::regclass AND conname=expected.name AND contype='c' AND convalidated)
      THEN RAISE EXCEPTION 'Missing/unvalidated CHECK: %',expected.name; END IF;
  END LOOP;
END $$;
-- All affected CHECK definitions are exposed intact for comparison with the reviewed Forward SQL.
-- The structural assertions above do NOT prove CHECK expression equality; this comparison is user-owned.
SELECT conrelid::regclass AS relation,conname,contype,convalidated,pg_get_constraintdef(oid) AS definition,
  CASE WHEN contype='c' THEN pg_get_expr(conbin,conrelid) END AS check_expression FROM pg_constraint
WHERE conrelid IN ('public.coop_eligibility_criteria_sets'::regclass,'public.coop_prerequisite_catalog_courses'::regclass,
  'public.staff_account_audit_logs'::regclass,'public.super_admins'::regclass) ORDER BY conrelid,conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename IN ('coop_eligibility_criteria_sets','coop_prerequisite_catalog_courses');
SELECT table_name,column_name,data_type,character_maximum_length,numeric_precision,numeric_scale,is_nullable,column_default
FROM information_schema.columns WHERE table_schema='public' AND
  (table_name='coop_eligibility_criteria_sets'
   OR table_name='coop_prerequisite_catalog_courses' AND column_name IN ('criteria_set_id','minimum_grade','archived_at','updated_by')
   OR table_name='staff_account_audit_logs' AND column_name='department') ORDER BY table_name,ordinal_position;
SELECT program,count(*) AS legacy_courses FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id IS NULL GROUP BY program;
SELECT count(*) AS prerequisite_snapshots FROM public.coop_request_prerequisite_courses;
SELECT count(*) AS academic_periods FROM public.coop_academic_periods;
SELECT program,revision FROM public.coop_prerequisite_catalog_programs ORDER BY program;
SELECT program,permission,is_active,count(*) AS grants FROM public.coop_prerequisite_catalog_grants GROUP BY program,permission,is_active ORDER BY program,permission,is_active;
-- Immediately after apply the criteria-set count must be 0; existing records remain legacy without a guessed year.
SELECT count(*) AS criteria_sets FROM public.coop_eligibility_criteria_sets;
COMMIT;
