-- USER-OWNED execution only. No runtime/manual acceptance is implied by this check.
BEGIN READ ONLY;
DO $$ BEGIN
  IF current_database() <> 'intern_system' OR current_setting('server_version_num')::int / 10000 <> 16 THEN
    RAISE EXCEPTION 'Wrong target: expected PostgreSQL 16 / intern_system';
  END IF;
  IF (SELECT count(*) FROM pg_constraint WHERE convalidated AND
    ((conrelid='public.f05_mutation_audits'::regclass AND conname IN ('f05_audit_action_check','f05_audit_target_check'))
    OR (conrelid='public.job_postings'::regclass AND conname='job_postings_category_check'))) <> 3 THEN
    RAISE EXCEPTION 'Expected validated checks missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_index i WHERE indexrelid=to_regclass('public.coop_requests_job_capacity_idx')
    AND indrelid='public.coop_requests'::regclass AND indisvalid AND indisready AND indpred IS NULL
    AND ARRAY(SELECT a.attname::text FROM unnest(i.indkey) WITH ORDINALITY k(num,ord)
      JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=k.num ORDER BY k.ord)=ARRAY['job_posting_id','status']::text[]) THEN
    RAISE EXCEPTION 'Capacity index missing or invalid';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid='public.f05_mutation_audits'::regclass AND conname='f05_audit_action_check'
    AND pg_get_expr(conbin,conrelid) LIKE '%JOB_POSTING_PUBLISH%')
    OR NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid='public.job_postings'::regclass AND conname='job_postings_category_check'
    AND pg_get_expr(conbin,conrelid) LIKE '%IT Other%') THEN RAISE EXCEPTION 'Expanded contract missing'; END IF;
END $$;
SELECT conrelid::regclass relation,conname,convalidated,pg_get_constraintdef(oid) definition FROM pg_constraint
 WHERE (conrelid='public.f05_mutation_audits'::regclass AND conname IN ('f05_audit_action_check','f05_audit_target_check'))
 OR (conrelid='public.job_postings'::regclass AND conname='job_postings_category_check');
SELECT count(*) historically_overbooked_jobs FROM public.job_postings j WHERE j.quota <
 (SELECT count(*) FROM public.coop_requests r WHERE r.job_posting_id=j.id AND r.status NOT IN ('rejected','cancelled'));
COMMIT;
