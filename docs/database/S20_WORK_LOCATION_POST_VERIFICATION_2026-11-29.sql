-- READ ONLY / MANUAL. Run only after separately approved installation.
BEGIN TRANSACTION READ ONLY;
SELECT current_database(),current_setting('server_version_num');
SELECT column_name,data_type,is_nullable,column_default FROM information_schema.columns
WHERE table_schema='public' AND table_name='coop_work_locations' ORDER BY ordinal_position;
SELECT conname,convalidated,pg_get_constraintdef(oid,true) AS definition,pg_get_expr(conbin,conrelid) AS check_expression
FROM pg_constraint WHERE conrelid='public.coop_work_locations'::regclass ORDER BY conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='coop_work_locations' ORDER BY indexname;
SELECT count(*) AS location_rows,count(*) FILTER(WHERE r.id IS NULL) AS orphan_requests,
  count(*) FILTER(WHERE l.version<1) AS invalid_versions,
  count(*) FILTER(WHERE char_length(l.google_maps_url) NOT BETWEEN 1 AND 2048 OR l.google_maps_url NOT LIKE 'https://%') AS invalid_url_shapes
FROM public.coop_work_locations l LEFT JOIN public.coop_requests r ON r.id=l.coop_request_id;
SELECT count(*) AS duplicate_placement_groups FROM (SELECT coop_request_id FROM public.coop_work_locations GROUP BY coop_request_id HAVING count(*)>1) duplicates;
COMMIT;
