-- MANUAL / READ ONLY. Target: PostgreSQL 16 / intern_system / public.
BEGIN READ ONLY;
DO $preflight$
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  IF to_regclass('public.coop_work_locations') IS NULL OR to_regclass('public.students') IS NULL OR to_regclass('public.coop_requests') IS NULL THEN RAISE EXCEPTION 'Required tables are missing'; END IF;
  IF EXISTS (SELECT FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attname IN ('student_id','address_components') AND NOT attisdropped) THEN RAISE EXCEPTION 'New or partial schema already exists; inspect instead of reapplying'; END IF;
  IF (SELECT count(*) FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attnum>0 AND NOT attisdropped)<>7 THEN RAISE EXCEPTION 'Unexpected work location baseline'; END IF;
  IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attname='coop_request_id' AND atttypid='uuid'::regtype AND attnotnull) THEN RAISE EXCEPTION 'Expected required UUID request reference'; END IF;
  IF (SELECT count(*) FROM pg_constraint WHERE conrelid='public.coop_work_locations'::regclass AND convalidated AND conname IN ('coop_work_locations_pkey','work_locations_request_key','work_locations_request_fk','work_locations_version_check','work_locations_address_check','work_locations_url_check','work_locations_https_check'))<>7 THEN RAISE EXCEPTION 'Original constraints are missing or unvalidated'; END IF;
  IF EXISTS (SELECT FROM public.coop_work_locations l LEFT JOIN public.coop_requests r ON r.id=l.coop_request_id LEFT JOIN public.students s ON s.id=r.student_id WHERE r.id IS NULL OR s.id IS NULL) THEN RAISE EXCEPTION 'Unresolved owners; no automatic repair'; END IF;
END;
$preflight$;
SELECT current_database(),current_setting('server_version'),count(*) AS existing_locations FROM public.coop_work_locations;
SELECT a.attname::text,format_type(a.atttypid,a.atttypmod) AS type,a.attnotnull FROM pg_attribute a WHERE a.attrelid='public.coop_work_locations'::regclass AND a.attnum>0 AND NOT a.attisdropped ORDER BY a.attnum;
SELECT conname,convalidated,pg_get_constraintdef(oid) FROM pg_constraint WHERE conrelid='public.coop_work_locations'::regclass ORDER BY conname;
COMMIT;
