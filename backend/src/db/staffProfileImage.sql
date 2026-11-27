-- F07 Round 3: explicit additive deployment DDL, not an application startup task.
-- Approval: user authorized Staff profile-image schema on 27 November 2026.
-- PENDING APPLICATION: Codex could not access Docker desktop-linux.
-- In pgAdmin select the approved local intern_system database, review/backup,
-- then execute this file. Do not run db:init/reset/sync/alter as a substitute.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '15s';

DO $staff_photo$
BEGIN
  IF current_database() <> 'intern_system' THEN
    RAISE EXCEPTION 'Staff photo deployment requires the reviewed intern_system database';
  END IF;
  IF to_regclass('public.department_staffs') IS NULL THEN
    RAISE EXCEPTION 'Expected public.department_staffs is missing';
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema = 'public' AND table_name = 'department_staffs' AND column_name = 'profile_image') THEN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                   WHERE table_schema = 'public' AND table_name = 'department_staffs' AND column_name = 'profile_image'
                     AND data_type = 'character varying' AND character_maximum_length = 255
                     AND is_nullable = 'YES' AND column_default IS NULL) THEN
      RAISE EXCEPTION 'Existing Staff photo column differs from the approved nullable varchar(255) definition';
    END IF;
  ELSE
    ALTER TABLE public.department_staffs ADD COLUMN profile_image varchar(255) NULL;
  END IF;
END;
$staff_photo$;

COMMIT;

-- No backfill, account assignment, role/status/password change or file deletion.
-- Before COMMIT, use ROLLBACK to abort. After deployment, roll back only the app's
-- Staff photo feature and retain this nullable column, references and private
-- bytes. DROP COLUMN or storage cleanup requires separate explicit approval.
