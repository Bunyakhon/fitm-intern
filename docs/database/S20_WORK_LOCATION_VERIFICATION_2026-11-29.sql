-- READ ONLY / MANUAL PROPOSAL. No data, account identity or URL is disclosed.
BEGIN TRANSACTION READ ONLY;
SELECT current_database(),current_setting('server_version_num'),current_schema();
SELECT to_regclass('public.coop_work_locations') AS candidate_table;
SELECT table_name,column_name,data_type,is_nullable,column_default FROM information_schema.columns
WHERE table_schema='public' AND ((table_name='coop_requests' AND column_name IN ('id','student_id','company_id','academic_period_id','job_posting_id','status','work_start_date','work_end_date','started_at'))
  OR table_name='coop_work_locations') ORDER BY table_name,ordinal_position;
SELECT conrelid::regclass AS table_name,conname,contype,convalidated,pg_get_constraintdef(oid,true) AS definition
FROM pg_constraint WHERE conrelid IN (to_regclass('public.coop_requests'),to_regclass('public.coop_work_locations')) ORDER BY conrelid,conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='coop_work_locations';
SELECT count(*) AS request_rows,count(*) FILTER(WHERE status IN ('approved','document_issued','in_progress')) AS active_request_rows
FROM public.coop_requests;
COMMIT;
