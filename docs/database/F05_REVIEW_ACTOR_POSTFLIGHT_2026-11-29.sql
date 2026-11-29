-- READ ONLY / MANUAL. Use only after an approved coordinated deployment.
BEGIN TRANSACTION READ ONLY;
SELECT current_database(),current_setting('server_version_num');
SELECT column_name,data_type,is_nullable FROM information_schema.columns
WHERE table_schema='public' AND table_name='job_posting_reviews'
  AND column_name IN ('department_staff_id','super_admin_id') ORDER BY column_name;
SELECT conname,convalidated,pg_get_constraintdef(oid,true) AS definition FROM pg_constraint
WHERE conrelid='public.job_posting_reviews'::regclass ORDER BY conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='job_posting_reviews' ORDER BY indexname;
SELECT count(*) AS review_rows,
  count(*) FILTER(WHERE r.department_staff_id IS NOT NULL AND r.super_admin_id IS NULL) AS staff_rows,
  count(*) FILTER(WHERE r.department_staff_id IS NULL AND r.super_admin_id IS NOT NULL) AS admin_rows,
  count(*) FILTER(WHERE (r.department_staff_id IS NULL)=(r.super_admin_id IS NULL)) AS invalid_actor_rows,
  count(*) FILTER(WHERE r.department_staff_id IS NOT NULL AND s.id IS NULL) AS orphan_staff,
  count(*) FILTER(WHERE r.super_admin_id IS NOT NULL AND a.id IS NULL) AS orphan_admin,
  count(*) FILTER(WHERE j.id IS NULL) AS orphan_job
FROM public.job_posting_reviews r LEFT JOIN public.department_staffs s ON s.id=r.department_staff_id
LEFT JOIN public.super_admins a ON a.id=r.super_admin_id LEFT JOIN public.job_postings j ON j.id=r.job_posting_id;
COMMIT;
