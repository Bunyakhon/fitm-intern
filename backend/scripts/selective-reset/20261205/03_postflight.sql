-- Same psql session; original baselines remain variables, never persistent database tables.
\set ON_ERROR_STOP on
\if :reset_commit_complete
\else
 \echo 'NO CONFIRMED RESET COMMIT IN THIS SESSION'
 \quit 3
\endif
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL search_path=pg_catalog,public;
SET LOCAL TIME ZONE 'UTC';
SET LOCAL datestyle='ISO,YMD';
SET LOCAL bytea_output='hex';
SET LOCAL extra_float_digits=3;
SET LOCAL statement_timeout='120s';
\ir 00_snapshot.sql
SELECT :'reset_catalog'::jsonb=:'reset_before_catalog'::jsonb
 AND :'reset_protected'::jsonb=:'reset_before_protected'::jsonb
 AND :'reset_data'::jsonb=:'reset_expected_after'::jsonb AS reset_postflight_ok
\gset
\if :reset_postflight_ok
\else
 \echo 'POST-COMMIT DRIFT: DO NOT CLEAN STORAGE OR REAPPLY RESET; RECONCILE'
 \quit 3
\endif
COMMIT;
SELECT 'FITM_RESET_RECEIPT:'||jsonb_build_object('version',1,'status','COMMITTED_AND_POSTFLIGHT_VERIFIED',
 'database',current_database(),'catalog_md5',md5(:'reset_catalog'::jsonb::text),
 'baseline_md5',:'manifest_baseline_md5','manifest_sha256',:'reviewed_manifest_sha256',
 'protected',:'reset_protected'::jsonb,'after',:'reset_data'::jsonb)::text;
