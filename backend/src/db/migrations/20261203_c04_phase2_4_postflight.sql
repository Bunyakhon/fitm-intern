-- User-run READ ONLY after successful forward COMMIT / exit 0. Not manual acceptance.
BEGIN READ ONLY;
DO $$ BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int/10000<>16 THEN RAISE EXCEPTION 'Expected intern_system / PostgreSQL 16'; END IF;
END $$;
DO $$ DECLARE expected record; actual text; BEGIN
 PERFORM 'public.coop_request_eligibility_reviews'::regclass;
 FOR expected IN SELECT * FROM (VALUES
  ('id','uuid',NULL::integer),('coop_request_id','uuid',NULL::integer),('department_staff_id','uuid',NULL::integer),
  ('revision','integer',NULL::integer),('academic_revision','integer',NULL::integer),('criteria_revision','integer',NULL::integer),
  ('decision','character varying',16),('reason','character varying',2000),('operation_id','uuid',NULL::integer),('created_at','timestamp with time zone',NULL::integer)
 ) v(name,kind,size) LOOP
  IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='coop_request_eligibility_reviews'
   AND column_name=expected.name AND data_type=expected.kind AND is_nullable='NO' AND character_maximum_length IS NOT DISTINCT FROM expected.size) THEN RAISE EXCEPTION 'Review column drift: %',expected.name; END IF;
 END LOOP;
 IF NOT EXISTS(SELECT 1 FROM pg_attrdef d JOIN pg_attribute a ON a.attrelid=d.adrelid AND a.attnum=d.adnum
  WHERE d.adrelid='public.coop_request_eligibility_reviews'::regclass AND a.attname='created_at' AND pg_get_expr(d.adbin,d.adrelid)='now()') THEN RAISE EXCEPTION 'Review timestamp default drift'; END IF;
 IF (SELECT count(*) FROM pg_attribute WHERE attrelid='public.coop_requests'::regclass AND attname IN ('eligibility_criteria_snapshot','eligibility_criteria_set_id') AND NOT attisdropped AND NOT attnotnull) IS DISTINCT FROM 2 THEN RAISE EXCEPTION 'Snapshot columns missing or NOT NULL'; END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='coop_requests' AND column_name='eligibility_criteria_snapshot' AND data_type='jsonb')
   OR NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='coop_requests' AND column_name='eligibility_criteria_set_id' AND data_type='uuid') THEN RAISE EXCEPTION 'Snapshot column type drift'; END IF;
 FOR expected IN SELECT * FROM (VALUES
  ('coop_requests','c04_request_snapshot_pair'),('coop_request_eligibility_reviews','c04_review_values'),('coop_prerequisite_catalog_grants','coop_catalog_grant_permission_check')
 ) v(relation,name) LOOP
  IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid=to_regclass('public.'||expected.relation) AND conname=expected.name AND contype='c' AND convalidated) THEN RAISE EXCEPTION 'CHECK missing/invalid: %',expected.name; END IF;
 END LOOP;
 FOR expected IN SELECT * FROM (VALUES
  ('coop_requests','c04_request_criteria_fk',ARRAY['eligibility_criteria_set_id']::text[],'coop_eligibility_criteria_sets',ARRAY['id']::text[]),
  ('coop_request_eligibility_reviews','c04_review_request_fk',ARRAY['coop_request_id']::text[],'coop_requests',ARRAY['id']::text[]),
  ('coop_request_eligibility_reviews','c04_review_staff_fk',ARRAY['department_staff_id']::text[],'department_staffs',ARRAY['id']::text[])
 ) v(relation,name,keys,target,target_keys) LOOP
  IF NOT EXISTS(SELECT 1 FROM pg_constraint c WHERE conrelid=to_regclass('public.'||expected.relation) AND conname=expected.name AND contype='f' AND convalidated
    AND confrelid=to_regclass('public.'||expected.target) AND confupdtype='r' AND confdeltype='r'
    AND ARRAY(SELECT a.attname::text FROM unnest(c.conkey) WITH ORDINALITY k(n,ord) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY k.ord)=expected.keys
    AND ARRAY(SELECT a.attname::text FROM unnest(c.confkey) WITH ORDINALITY k(n,ord) JOIN pg_attribute a ON a.attrelid=c.confrelid AND a.attnum=k.n ORDER BY k.ord)=expected.target_keys) THEN RAISE EXCEPTION 'FK drift: %',expected.name; END IF;
 END LOOP;
 IF NOT EXISTS(SELECT 1 FROM pg_constraint c WHERE conrelid='public.coop_request_eligibility_reviews'::regclass AND contype='p'
  AND ARRAY(SELECT a.attname::text FROM unnest(c.conkey) k(n) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n)=ARRAY['id']::text[]) THEN RAISE EXCEPTION 'Review PK drift'; END IF;
 FOR expected IN SELECT * FROM (VALUES
  ('c04_review_revision_unique',ARRAY['coop_request_id','revision']::text[]),
  ('c04_review_operation_unique',ARRAY['coop_request_id','operation_id']::text[]),
  ('c04_review_academic_unique',ARRAY['coop_request_id','academic_revision','criteria_revision']::text[])
 ) v(name,keys) LOOP
  IF NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid JOIN pg_am am ON am.oid=c.relam
   WHERE i.indrelid='public.coop_request_eligibility_reviews'::regclass AND c.relname=expected.name AND am.amname='btree' AND i.indisunique AND i.indisvalid AND i.indisready
    AND i.indpred IS NULL AND i.indexprs IS NULL AND i.indnatts=cardinality(expected.keys) AND i.indnkeyatts=cardinality(expected.keys)
    AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey::smallint[]) WITH ORDINALITY k(n,ord) JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=k.n ORDER BY k.ord)=expected.keys) THEN RAISE EXCEPTION 'Index drift: %',expected.name; END IF;
 END LOOP;
 SELECT replace(prosrc,E'\r\n',E'\n') INTO actual FROM pg_proc WHERE oid=to_regprocedure('public.c04_request_snapshot_guard()') AND prorettype='trigger'::regtype AND prolang=(SELECT oid FROM pg_language WHERE lanname='plpgsql');
 IF actual IS DISTINCT FROM $c04_expected$DECLARE expected jsonb; context record;
BEGIN
  IF TG_OP='UPDATE' THEN
    IF NEW.eligibility_criteria_snapshot IS DISTINCT FROM OLD.eligibility_criteria_snapshot OR NEW.eligibility_criteria_set_id IS DISTINCT FROM OLD.eligibility_criteria_set_id
      OR (OLD.eligibility_criteria_snapshot IS NOT NULL AND (NEW.academic_period_id IS DISTINCT FROM OLD.academic_period_id OR NEW.student_id IS DISTINCT FROM OLD.student_id)) THEN
      RAISE EXCEPTION 'C04 submitted criteria snapshots are immutable' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
  END IF;
  IF NEW.eligibility_criteria_snapshot IS NULL THEN RETURN NEW; END IF;
  SELECT c.*,p.academic_year AS period_year,s.major,s.gpa INTO context
    FROM public.coop_eligibility_criteria_sets c JOIN public.coop_academic_periods p ON p.id=NEW.academic_period_id
    JOIN public.students s ON s.id=NEW.student_id WHERE c.id=NEW.eligibility_criteria_set_id FOR SHARE OF c;
  IF NOT FOUND OR NOT context.is_active OR context.archived_at IS NOT NULL OR context.program IS DISTINCT FROM context.major OR context.academic_year IS DISTINCT FROM context.period_year THEN
    RAISE EXCEPTION 'C04 criteria scope is not current' USING ERRCODE='23514';
  END IF;
  SELECT coalesce(jsonb_agg(jsonb_build_object('course_code',course_code,'course_name',course_name,'english_name',english_name,'minimum_grade',minimum_grade,'display_order',display_order)
    ORDER BY display_order,course_code),'[]'::jsonb) INTO expected FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id=context.id AND program=context.program AND is_active AND archived_at IS NULL;
  expected=jsonb_build_object('id',context.id,'revision',context.revision,'academic_year',context.academic_year,'program',context.program,
    'threshold',context.gpax_threshold::text,'operator',context.gpax_operator,'gpax',context.gpa::text,'courses',expected);
  IF NEW.eligibility_criteria_snapshot IS DISTINCT FROM expected THEN RAISE EXCEPTION 'C04 criteria snapshot drift' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END$c04_expected$ THEN RAISE EXCEPTION 'Function drift: c04_request_snapshot_guard'; END IF;
 SELECT replace(prosrc,E'\r\n',E'\n') INTO actual FROM pg_proc WHERE oid=to_regprocedure('public.c04_review_insert_guard()') AND prorettype='trigger'::regtype AND prolang=(SELECT oid FROM pg_language WHERE lanname='plpgsql');
 IF actual IS DISTINCT FROM $c04_expected$DECLARE request_row record; latest integer; academic integer;
BEGIN
  SELECT r.eligibility_criteria_snapshot,s.major INTO request_row FROM public.coop_requests r JOIN public.students s ON s.id=r.student_id WHERE r.id=NEW.coop_request_id;
  IF NOT FOUND OR request_row.eligibility_criteria_snapshot IS NULL OR (request_row.eligibility_criteria_snapshot->>'revision')::integer<>NEW.criteria_revision
    OR request_row.major IS DISTINCT FROM request_row.eligibility_criteria_snapshot->>'program'
    OR NOT EXISTS(SELECT 1 FROM public.department_staffs s JOIN public.coop_prerequisite_catalog_grants g ON g.department_staff_id=s.id
      WHERE s.id=NEW.department_staff_id AND s.is_active AND g.is_active AND g.permission='coop_eligibility.review' AND g.program=request_row.major) THEN
    RAISE EXCEPTION 'C04 review scope or criteria revision invalid' USING ERRCODE='23514';
  END IF;
  SELECT coalesce(max(revision),0) INTO latest FROM public.coop_request_eligibility_reviews WHERE coop_request_id=NEW.coop_request_id;
  SELECT coalesce((SELECT revision FROM public.coop_request_academic_states WHERE coop_request_id=NEW.coop_request_id),0) INTO academic;
  IF NEW.revision<>latest+1 OR NEW.academic_revision<>academic THEN RAISE EXCEPTION 'C04 review revision drift' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END$c04_expected$ THEN RAISE EXCEPTION 'Function drift: c04_review_insert_guard'; END IF;
 FOR expected IN SELECT * FROM (VALUES
 ('coop_requests','c04_request_snapshot_guard','c04_request_snapshot_guard',23),
 ('coop_request_eligibility_reviews','c04_review_insert_guard','c04_review_insert_guard',7),
 ('coop_request_eligibility_reviews','c04_review_immutable','coop_academic_immutable',27)
 ) v(relation,name,func,kind) LOOP
  IF NOT EXISTS(SELECT 1 FROM pg_trigger WHERE tgrelid=to_regclass('public.'||expected.relation) AND tgname=expected.name AND NOT tgisinternal AND tgenabled='O'
   AND tgfoid=to_regprocedure('public.'||expected.func||'()') AND tgtype=expected.kind) THEN RAISE EXCEPTION 'Trigger drift: %',expected.name; END IF;
 END LOOP;
 IF EXISTS(SELECT 1 FROM public.coop_prerequisite_catalog_grants WHERE program NOT IN ('IT','INE') OR permission NOT IN ('coop_prerequisite_catalog.manage','coop_eligibility.review')) THEN RAISE EXCEPTION 'Invalid permission data'; END IF;
END $$;
DO $$ DECLARE actual text; BEGIN
 SELECT replace(prosrc,E'\r\n',E'\n') INTO actual FROM pg_proc WHERE oid=to_regprocedure('public.coop_academic_immutable()') AND prorettype='trigger'::regtype AND prolang=(SELECT oid FROM pg_language WHERE lanname='plpgsql');
 IF actual IS DISTINCT FROM $c04_immutable_expected$BEGIN RAISE EXCEPTION 'Submitted course snapshots and academic history are immutable' USING ERRCODE='23514'; END$c04_immutable_expected$ THEN RAISE EXCEPTION 'Academic append-only function drift'; END IF;
END $$;
-- CHECK expressions are printed verbatim for comparison with the forward proposal (no fragile probe).
SELECT conrelid::regclass AS relation,conname,contype,convalidated,pg_get_constraintdef(oid) AS definition,pg_get_expr(conbin,conrelid) AS check_expression FROM pg_constraint
 WHERE conrelid IN ('public.coop_request_eligibility_reviews'::regclass,'public.coop_requests'::regclass,'public.coop_prerequisite_catalog_grants'::regclass)
 AND (conname LIKE 'c04_%' OR conname='coop_catalog_grant_permission_check') ORDER BY 1,2;
SELECT program,count(*) AS legacy_courses FROM public.coop_prerequisite_catalog_courses WHERE criteria_set_id IS NULL GROUP BY program ORDER BY program;
SELECT (SELECT count(*) FROM public.coop_academic_periods) AS periods,(SELECT count(*) FROM public.coop_requests) AS requests,
 (SELECT count(*) FROM public.coop_request_prerequisite_courses) AS prerequisite_snapshots,(SELECT count(*) FROM public.coop_request_eligibility_reviews) AS c04_reviews,
 (SELECT count(*) FROM public.coop_prerequisite_catalog_grants) AS grants,
 (SELECT count(*) FROM public.coop_requests WHERE eligibility_criteria_snapshot IS NOT NULL) AS new_criteria_snapshots;
COMMIT;
