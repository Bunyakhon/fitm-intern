-- READ ONLY. Final activation schema: identity snapshot, consent and moderation.
BEGIN TRANSACTION READ ONLY;
SELECT current_database(),current_setting('server_version_num');
SELECT column_name,data_type,is_nullable,column_default FROM information_schema.columns
WHERE table_schema='public' AND table_name IN ('company_recommendations','company_recommendation_reviews') ORDER BY table_name,ordinal_position;
SELECT conname,convalidated,pg_get_constraintdef(oid,true) AS definition,pg_get_expr(conbin,conrelid) AS check_expression
FROM pg_constraint WHERE conrelid IN ('public.company_recommendations'::regclass,'public.company_recommendation_reviews'::regclass) ORDER BY conrelid,conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename IN ('company_recommendations','company_recommendation_reviews') ORDER BY tablename,indexname;
SELECT count(*) AS opinion_rows,count(*) FILTER(WHERE r.id IS NULL) AS orphan_requests,
  count(*) FILTER(WHERE co.id IS NULL) AS orphan_companies,
  count(*) FILTER(WHERE c.company_id IS DISTINCT FROM r.company_id) AS changed_company_relationships,
  count(*) FILTER(WHERE c.version<1 OR c.recommendation NOT IN ('recommended','not_recommended','unsure') OR c.reason !~ '[^[:space:]]' OR char_length(c.reason)>2000 OR (c.moderation_status='approved' AND (c.approved_version IS DISTINCT FROM c.version OR NOT c.publication_consent))) AS invalid_records
FROM public.company_recommendations c LEFT JOIN public.coop_requests r ON r.id=c.coop_request_id LEFT JOIN public.companies co ON co.id=c.company_id;
SELECT count(*) AS duplicate_placement_groups FROM (SELECT coop_request_id FROM public.company_recommendations GROUP BY coop_request_id HAVING count(*)>1) duplicates;
SELECT count(*) moderation_rows,count(*) FILTER(WHERE (v.department_staff_id IS NULL)=(v.super_admin_id IS NULL)) invalid_actors,
  count(*) FILTER(WHERE n.id IS NULL) orphan_recommendations FROM public.company_recommendation_reviews v LEFT JOIN public.company_recommendations n ON n.id=v.recommendation_id;
SELECT tgname,tgenabled FROM pg_trigger WHERE tgrelid='public.company_recommendation_reviews'::regclass AND NOT tgisinternal ORDER BY tgname;
COMMIT;
