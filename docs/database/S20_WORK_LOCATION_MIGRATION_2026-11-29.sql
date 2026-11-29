-- Final Activation authorized 29 November 2026. Fresh local preflight required.
-- Independent from S19 and F05. No existing row is updated or backfilled.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
SET LOCAL search_path=pg_catalog,public;
DO $s20$
DECLARE request_id_column smallint; before_rows bigint;
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN
    RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  IF to_regclass('public.coop_requests') IS NULL THEN RAISE EXCEPTION 'Existing request table unavailable'; END IF;
  IF to_regclass('public.coop_work_locations') IS NOT NULL THEN RAISE EXCEPTION 'Candidate table already exists; inspect definitions instead of rerunning'; END IF;
  LOCK TABLE public.coop_requests IN SHARE MODE;
  SELECT attnum INTO request_id_column FROM pg_attribute WHERE attrelid='public.coop_requests'::regclass
    AND attname='id' AND atttypid='uuid'::regtype AND attnotnull AND NOT attisdropped;
  IF request_id_column IS NULL OR NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.coop_requests'::regclass
    AND contype='p' AND convalidated AND conkey=ARRAY[request_id_column]::smallint[]) THEN RAISE EXCEPTION 'Expected existing UUID request primary key'; END IF;
  IF (SELECT count(*) FROM information_schema.columns WHERE table_schema='public' AND table_name='coop_requests'
       AND ((column_name IN ('student_id','company_id','academic_period_id','job_posting_id') AND data_type='uuid')
        OR (column_name IN ('work_start_date','work_end_date') AND data_type='date') OR (column_name='started_at' AND data_type='timestamp with time zone')
        OR (column_name='status' AND data_type='USER-DEFINED')))<>8 THEN RAISE EXCEPTION 'Request placement baseline differs; inspect source/schema'; END IF;
  SELECT count(*) INTO before_rows FROM public.coop_requests;
  CREATE TABLE public.coop_work_locations (
    id uuid CONSTRAINT coop_work_locations_pkey PRIMARY KEY,
    coop_request_id uuid NOT NULL,
    address text,
    google_maps_url text NOT NULL,
    version integer NOT NULL DEFAULT 1,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT work_locations_request_key UNIQUE(coop_request_id),
    CONSTRAINT work_locations_request_fk FOREIGN KEY(coop_request_id) REFERENCES public.coop_requests(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT work_locations_version_check CHECK(version > 0),
    CONSTRAINT work_locations_address_check CHECK(address IS NULL OR char_length(address) <= 2000),
    CONSTRAINT work_locations_url_check CHECK(char_length(google_maps_url) > 0 AND char_length(google_maps_url) <= 2048),
    CONSTRAINT work_locations_https_check CHECK(google_maps_url LIKE 'https://%')
  );
  COMMENT ON TABLE public.coop_work_locations IS 'S20 candidate: one student-owned work location per coop request; no public directory publication';
  IF (SELECT count(*) FROM public.coop_requests)<>before_rows THEN RAISE EXCEPTION 'Existing request row count changed'; END IF;
END;
$s20$;
-- On any error: ROLLBACK before continuing. No automatic retries or force sync.
COMMIT;
