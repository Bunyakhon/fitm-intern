-- READ ONLY / MANUAL. No opinions, reasons or student identities are selected.
BEGIN TRANSACTION READ ONLY;
SELECT current_database(),current_setting('server_version_num'),current_schema();
SELECT to_regclass('public.company_recommendations') AS candidate_table;
SELECT table_name,column_name,data_type,is_nullable,column_default FROM information_schema.columns
WHERE table_schema='public' AND ((table_name='coop_requests' AND column_name IN ('id','student_id','company_id','status','work_start_date','work_end_date','started_at'))
  OR table_name IN ('company_recommendations','company_recommendation_reviews')) ORDER BY table_name,ordinal_position;
SELECT conrelid::regclass AS table_name,conname,contype,convalidated,pg_get_constraintdef(oid,true) AS definition
FROM pg_constraint WHERE conrelid IN (to_regclass('public.coop_requests'),to_regclass('public.company_recommendations'),to_regclass('public.company_recommendation_reviews')) ORDER BY conrelid,conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename IN ('company_recommendations','coop_requests') ORDER BY tablename,indexname;
SELECT count(*) AS request_rows,count(*) FILTER(WHERE company_id IS NOT NULL AND status='in_progress' AND started_at IS NOT NULL) AS rows_with_candidate_experience_evidence
FROM public.coop_requests;
-- This count is factual evidence, not university eligibility or publication approval.
COMMIT;
