-- PROPOSAL / READ ONLY. Run manually in pgAdmin only when reviewing this design.
-- No account identities, review reasons, or credentials are selected.
BEGIN TRANSACTION READ ONLY;
SELECT current_database() AS database_name, current_schema() AS schema_name,
       current_setting('server_version_num') AS server_version_num;
SELECT table_name,column_name,data_type,is_nullable,column_default
FROM information_schema.columns
WHERE table_schema='public' AND table_name IN ('job_posting_reviews','super_admins','department_staffs')
  AND column_name IN ('id','job_posting_id','department_staff_id','super_admin_id','created_at')
ORDER BY table_name,ordinal_position;
SELECT conname,contype,convalidated,pg_get_constraintdef(oid,true) AS definition
FROM pg_constraint WHERE conrelid='public.job_posting_reviews'::regclass ORDER BY conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='job_posting_reviews' ORDER BY indexname;
SELECT count(*) AS review_rows,count(*) FILTER(WHERE r.department_staff_id IS NULL) AS missing_staff,
       count(*) FILTER(WHERE s.id IS NULL) AS orphan_staff,
       count(*) FILTER(WHERE j.id IS NULL) AS orphan_job
FROM public.job_posting_reviews r LEFT JOIN public.department_staffs s ON s.id=r.department_staff_id
LEFT JOIN public.job_postings j ON j.id=r.job_posting_id;
COMMIT;
