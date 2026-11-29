-- PROPOSAL / MANUAL ONLY. Never delete Admin history to make rollback possible.
-- Coordinate application/model rollback separately; no CASCADE is used.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
SET LOCAL search_path=pg_catalog,public;
DO $rollback$
DECLARE before_count bigint; after_count bigint; before_digest numeric; after_digest numeric;
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN
    RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system'; END IF;
  LOCK TABLE public.job_posting_reviews IN ACCESS EXCLUSIVE MODE;
  IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='job_posting_reviews' AND column_name='super_admin_id') THEN
    RAISE EXCEPTION 'Expected proposed actor schema; inspect deployment'; END IF;
  IF (SELECT count(*) FROM pg_constraint WHERE conrelid='public.job_posting_reviews'::regclass
        AND conname IN ('job_reviews_super_admin_fk','job_reviews_exactly_one_actor_check') AND convalidated)<>2 THEN
    RAISE EXCEPTION 'Proposed actor constraints unavailable'; END IF;
  IF EXISTS(SELECT 1 FROM public.job_posting_reviews WHERE super_admin_id IS NOT NULL OR department_staff_id IS NULL) THEN
    RAISE EXCEPTION 'Admin review history exists or Staff actor is missing; rollback refused without deleting history'; END IF;
  SELECT count(*),COALESCE(sum(hashtextextended((to_jsonb(r)-'super_admin_id')::text,0)::numeric),0)
    INTO before_count,before_digest FROM public.job_posting_reviews r;
  ALTER TABLE public.job_posting_reviews ALTER COLUMN department_staff_id SET NOT NULL;
  ALTER TABLE public.job_posting_reviews DROP CONSTRAINT job_reviews_exactly_one_actor_check;
  ALTER TABLE public.job_posting_reviews DROP CONSTRAINT job_reviews_super_admin_fk;
  DROP INDEX public.job_reviews_super_admin_idx;
  ALTER TABLE public.job_posting_reviews DROP COLUMN super_admin_id;
  SELECT count(*),COALESCE(sum(hashtextextended(to_jsonb(r)::text,0)::numeric),0)
    INTO after_count,after_digest FROM public.job_posting_reviews r;
  IF before_count<>after_count OR before_digest<>after_digest THEN RAISE EXCEPTION 'Existing review rows changed'; END IF;
END;
$rollback$;
COMMIT;
