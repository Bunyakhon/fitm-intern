-- MANUAL PROPOSAL. Retain the table when ANY saved location exists.
BEGIN;
SET LOCAL lock_timeout='5s'; SET LOCAL statement_timeout='60s';
DO $s20_rollback$
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Wrong target'; END IF;
  IF to_regclass('public.coop_work_locations') IS NULL THEN RAISE EXCEPTION 'Candidate table unavailable; inspect deployment'; END IF;
  LOCK TABLE public.coop_work_locations IN ACCESS EXCLUSIVE MODE;
  IF EXISTS(SELECT 1 FROM public.coop_work_locations) THEN RAISE EXCEPTION 'Saved locations exist; rollback refused without deleting data. Retain schema and plan a forward fix'; END IF;
  IF (SELECT count(*) FROM pg_constraint WHERE conrelid='public.coop_work_locations'::regclass AND convalidated
    AND conname IN ('work_locations_request_key','work_locations_request_fk','work_locations_version_check','work_locations_address_check','work_locations_url_check','work_locations_https_check'))<>6 THEN
    RAISE EXCEPTION 'Candidate definitions differ; inspect before rollback'; END IF;
  DROP TABLE public.coop_work_locations; -- Empty table only; NO CASCADE.
END;
$s20_rollback$;
COMMIT;
