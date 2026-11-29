-- MANUAL PROPOSAL. Never delete opinions to make rollback possible.
BEGIN;
SET LOCAL lock_timeout='5s'; SET LOCAL statement_timeout='60s';
DO $s19_rollback$
BEGIN
  IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Wrong target'; END IF;
  IF to_regclass('public.company_recommendations') IS NULL THEN RAISE EXCEPTION 'Candidate table unavailable; inspect deployment'; END IF;
  LOCK TABLE public.company_recommendations, public.company_recommendation_reviews IN ACCESS EXCLUSIVE MODE;
  IF EXISTS(SELECT 1 FROM public.company_recommendation_reviews) THEN RAISE EXCEPTION 'Moderation history exists; rollback refused'; END IF;
  IF EXISTS(SELECT 1 FROM public.company_recommendations) THEN RAISE EXCEPTION 'Opinions exist; rollback refused without deleting data. Retain schema and plan a forward fix'; END IF;
  IF (SELECT count(*) FROM pg_constraint WHERE conrelid='public.company_recommendations'::regclass AND convalidated
    AND conname IN ('recommendations_request_key','recommendations_request_fk','recommendations_company_fk','recommendations_version_check','recommendations_value_check','recommendations_reason_check','recommendations_consent_check','recommendations_moderation_check'))<>8 THEN
    RAISE EXCEPTION 'Candidate definitions differ; inspect before rollback'; END IF;
  DROP TABLE public.company_recommendation_reviews; -- Empty history only; NO CASCADE.
  DROP TABLE public.company_recommendations; -- Empty table only; NO CASCADE.
  DROP FUNCTION public.recommendation_review_history_guard();
END;
$s19_rollback$;
COMMIT;
