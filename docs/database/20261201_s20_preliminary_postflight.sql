-- MANUAL / READ ONLY. No sample rows or personal data are printed.
BEGIN READ ONLY;
DO $postflight$
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attname='student_id' AND atttypid='uuid'::regtype AND attnotnull)
    OR NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attname='address_components' AND atttypid='jsonb'::regtype AND NOT attnotnull)
    OR NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attname='coop_request_id' AND NOT attnotnull) THEN RAISE EXCEPTION 'New column contract is incomplete'; END IF;
  IF (SELECT count(*) FROM pg_constraint WHERE conrelid='public.coop_work_locations'::regclass AND convalidated AND conname IN ('work_locations_request_key','work_locations_request_fk','work_locations_request_owner_fk','work_locations_student_fk','work_locations_version_check','work_locations_address_check','work_locations_url_check','work_locations_https_check','work_locations_components_check'))<>9 THEN RAISE EXCEPTION 'Required constraints are missing or unvalidated'; END IF;
  IF NOT EXISTS (SELECT FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid WHERE c.relnamespace='public'::regnamespace AND c.relname='work_locations_preliminary_student_key' AND i.indrelid='public.coop_work_locations'::regclass AND i.indisunique AND i.indisvalid AND i.indisready
    AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey) WITH ORDINALITY k(num,ord) JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=k.num ORDER BY k.ord)=ARRAY['student_id']::text[]
    AND regexp_replace(pg_get_expr(i.indpred,i.indrelid),'[()[:space:]]','','g')='coop_request_idISNULL') THEN RAISE EXCEPTION 'Preliminary unique index is unavailable'; END IF;
  IF EXISTS (SELECT FROM public.coop_work_locations l LEFT JOIN public.students s ON s.id=l.student_id LEFT JOIN public.coop_requests r ON r.id=l.coop_request_id WHERE s.id IS NULL OR (l.coop_request_id IS NOT NULL AND (r.id IS NULL OR r.student_id<>l.student_id))) THEN RAISE EXCEPTION 'Owner mismatch detected'; END IF;
  IF EXISTS (SELECT FROM public.coop_work_locations WHERE coop_request_id IS NULL GROUP BY student_id HAVING count(*)>1) THEN RAISE EXCEPTION 'Duplicate preliminary locations'; END IF;
END;
$postflight$;
SELECT count(*) AS total_locations,count(*) FILTER(WHERE coop_request_id IS NULL) AS preliminary_locations,count(*) FILTER(WHERE coop_request_id IS NOT NULL) AS linked_locations FROM public.coop_work_locations;
SELECT conname,convalidated,pg_get_constraintdef(oid) FROM pg_constraint WHERE conrelid='public.coop_work_locations'::regclass ORDER BY conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename IN ('coop_work_locations','coop_requests') AND indexname IN ('work_locations_preliminary_student_key','work_locations_request_key','coop_requests_id_student_key') ORDER BY indexname;
COMMIT;
