-- MANUAL FORWARD ONLY. Run preflight first; do not rerun an applied migration.
-- Retains every original value; backfills ownership only from the exact request.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
SET LOCAL search_path=pg_catalog,public;
DO $forward$
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  IF to_regclass('public.coop_work_locations') IS NULL OR to_regclass('public.students') IS NULL OR to_regclass('public.coop_requests') IS NULL THEN RAISE EXCEPTION 'Required tables are missing'; END IF;
  LOCK TABLE public.students, public.coop_requests, public.coop_work_locations IN SHARE ROW EXCLUSIVE MODE;
  IF EXISTS (SELECT FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attname IN ('student_id','address_components') AND NOT attisdropped)
    OR (SELECT count(*) FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attnum>0 AND NOT attisdropped)<>7
    OR to_regclass('public.coop_requests_id_student_key') IS NOT NULL THEN RAISE EXCEPTION 'Unexpected/new/partial schema; inspect before applying'; END IF;
  IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid='public.coop_work_locations'::regclass AND attname='coop_request_id' AND atttypid='uuid'::regtype AND attnotnull) THEN RAISE EXCEPTION 'Expected required UUID request reference'; END IF;
  IF (SELECT count(*) FROM pg_constraint WHERE conrelid='public.coop_work_locations'::regclass AND convalidated AND conname IN ('coop_work_locations_pkey','work_locations_request_key','work_locations_request_fk','work_locations_version_check','work_locations_address_check','work_locations_url_check','work_locations_https_check'))<>7 THEN RAISE EXCEPTION 'Original constraints are missing or unvalidated'; END IF;
  IF EXISTS (SELECT FROM public.coop_work_locations l LEFT JOIN public.coop_requests r ON r.id=l.coop_request_id LEFT JOIN public.students s ON s.id=r.student_id WHERE r.id IS NULL OR s.id IS NULL) THEN RAISE EXCEPTION 'Unresolved owner; no data changed'; END IF;
  CREATE TEMP TABLE s20_original_locations ON COMMIT DROP AS SELECT id,coop_request_id,address,google_maps_url,version,created_at,updated_at FROM public.coop_work_locations;
  ALTER TABLE public.coop_work_locations ADD COLUMN student_id uuid, ADD COLUMN address_components jsonb;
  UPDATE public.coop_work_locations l SET student_id=r.student_id FROM public.coop_requests r WHERE r.id=l.coop_request_id;
  ALTER TABLE public.coop_work_locations ALTER COLUMN student_id SET NOT NULL, ALTER COLUMN coop_request_id DROP NOT NULL;
  CREATE UNIQUE INDEX coop_requests_id_student_key ON public.coop_requests(id,student_id);
  CREATE UNIQUE INDEX work_locations_preliminary_student_key ON public.coop_work_locations(student_id) WHERE coop_request_id IS NULL;
  ALTER TABLE public.coop_work_locations
    ADD CONSTRAINT work_locations_student_fk FOREIGN KEY(student_id) REFERENCES public.students(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT work_locations_request_owner_fk FOREIGN KEY(coop_request_id,student_id) REFERENCES public.coop_requests(id,student_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ADD CONSTRAINT work_locations_components_check CHECK(address_components IS NULL OR (jsonb_typeof(address_components)='object' AND pg_column_size(address_components)<=16384));
  -- Original request UNIQUE/FK and URL/address/version CHECKs remain installed.
  IF EXISTS ((SELECT * FROM s20_original_locations EXCEPT ALL SELECT id,coop_request_id,address,google_maps_url,version,created_at,updated_at FROM public.coop_work_locations)
    UNION ALL (SELECT id,coop_request_id,address,google_maps_url,version,created_at,updated_at FROM public.coop_work_locations EXCEPT ALL SELECT * FROM s20_original_locations)) THEN RAISE EXCEPTION 'Original location values changed; rolling back'; END IF;
END;
$forward$;
COMMIT;
