-- NOT APPROVED / NOT APPLIED. Review the design and preflight first.
-- Deploy coordinated model/integrity/consumer changes in a separately approved task.
-- This proposal alone does NOT enable Admin review. Do not run db:init afterward
-- with the current (Staff-only) model integrity definitions.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
SET LOCAL search_path=pg_catalog,public;
DO $proposal$
DECLARE before_count bigint; after_count bigint; before_digest numeric; after_digest numeric;
        staff_column smallint; staff_pk smallint;
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN
    RAISE EXCEPTION 'Expected PostgreSQL 16 / intern_system';
  END IF;
  IF to_regclass('public.job_posting_reviews') IS NULL OR to_regclass('public.super_admins') IS NULL
     OR to_regclass('public.department_staffs') IS NULL THEN RAISE EXCEPTION 'Required tables unavailable'; END IF;
  LOCK TABLE public.job_posting_reviews IN ACCESS EXCLUSIVE MODE;
  IF EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid='public.job_posting_reviews'::regclass AND attname='super_admin_id' AND NOT attisdropped)
    THEN RAISE EXCEPTION 'Actor column already exists; inspect deployment, do not rerun'; END IF;
  SELECT attnum INTO staff_column FROM pg_attribute WHERE attrelid='public.job_posting_reviews'::regclass
    AND attname='department_staff_id' AND atttypid='uuid'::regtype AND attnotnull AND NOT attisdropped;
  SELECT attnum INTO staff_pk FROM pg_attribute WHERE attrelid='public.department_staffs'::regclass
    AND attname='id' AND atttypid='uuid'::regtype AND NOT attisdropped;
  IF staff_column IS NULL OR staff_pk IS NULL OR NOT EXISTS(SELECT 1 FROM pg_constraint
      WHERE conrelid='public.job_posting_reviews'::regclass AND contype='f' AND convalidated
        AND conkey=ARRAY[staff_column]::smallint[] AND confrelid='public.department_staffs'::regclass
        AND confkey=ARRAY[staff_pk]::smallint[] AND confdeltype='r' AND confupdtype='c') THEN
    RAISE EXCEPTION 'Expected NOT NULL UUID Staff actor with validated RESTRICT/CASCADE FK';
  END IF;
  IF NOT EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid='public.super_admins'::regclass AND attname='id' AND atttypid='uuid'::regtype AND NOT attisdropped)
     OR (SELECT count(*) FROM pg_constraint WHERE conrelid='public.job_posting_reviews'::regclass
          AND conname IN ('job_reviews_transition_check','job_reviews_reason_check') AND contype='c' AND convalidated)<>2 THEN
    RAISE EXCEPTION 'Expected Admin UUID and existing validated review checks';
  END IF;
  SELECT count(*),COALESCE(sum(hashtextextended(to_jsonb(r)::text,0)::numeric),0)
    INTO before_count,before_digest FROM public.job_posting_reviews r;
  ALTER TABLE public.job_posting_reviews ADD COLUMN super_admin_id uuid;
  ALTER TABLE public.job_posting_reviews ALTER COLUMN department_staff_id DROP NOT NULL;
  ALTER TABLE public.job_posting_reviews ADD CONSTRAINT job_reviews_super_admin_fk
    FOREIGN KEY(super_admin_id) REFERENCES public.super_admins(id) ON DELETE RESTRICT ON UPDATE CASCADE;
  ALTER TABLE public.job_posting_reviews ADD CONSTRAINT job_reviews_exactly_one_actor_check CHECK (
    (department_staff_id IS NOT NULL AND super_admin_id IS NULL)
    OR (department_staff_id IS NULL AND super_admin_id IS NOT NULL));
  CREATE INDEX job_reviews_super_admin_idx ON public.job_posting_reviews(super_admin_id) WHERE super_admin_id IS NOT NULL;
  SELECT count(*),COALESCE(sum(hashtextextended((to_jsonb(r)-'super_admin_id')::text,0)::numeric),0)
    INTO after_count,after_digest FROM public.job_posting_reviews r;
  IF before_count<>after_count OR before_digest<>after_digest THEN RAISE EXCEPTION 'Existing review rows changed'; END IF;
END;
$proposal$;
-- Review the result in this transaction. An error requires ROLLBACK before any next action.
COMMIT;
