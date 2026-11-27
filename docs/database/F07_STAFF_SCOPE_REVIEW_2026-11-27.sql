-- F07-B01 / 27 November 2026 (Asia/Bangkok)
-- Prepared for user review in pgAdmin. Codex has NOT executed this file.
-- The email below is the single account explicitly identified by the user.
-- Select the intended PostgreSQL deployment before executing the read-only part.
-- Round 3 user evidence (pgAdmin, 27 November 2026): two active Staff rows have
-- department=NULL/position=NULL; 23 Teacher rows use department
-- "เทคโนโลยีสารสนเทศ". These are user-reported results, not queries run by Codex.
-- Re-read the target account before applying an assignment; do not update all Staff.

BEGIN TRANSACTION READ ONLY;

SELECT current_database() AS target_database, current_schema() AS target_schema;

-- Actual current value: do not infer NULL from the UI message alone.
SELECT id AS staff_id, email, department AS current_department,
       quote_nullable(department) AS exact_department_value,
       length(department) AS department_characters,
       CASE WHEN department IS NULL THEN 'NULL'
            WHEN department = '' THEN 'EMPTY'
            WHEN btrim(department) = '' THEN 'WHITESPACE'
            ELSE 'ASSIGNED_TEXT' END AS scope_value_state,
       position, is_active
FROM public.department_staffs
WHERE lower(email) = lower('uraiwan.w@itm.kmutnb.ac.th')
ORDER BY id;

-- Exact stored department names and counts; no teacher personal information.
SELECT department, quote_nullable(department) AS exact_department_value,
       length(department) AS department_characters,
       count(*) AS total_teachers,
       count(*) FILTER (WHERE status = 'active') AS active_teachers
FROM public.teachers
GROUP BY department
ORDER BY department NULLS FIRST;

-- Current authorization is an exact match, not a substring/trimmed grant.
SELECT s.id AS staff_id, s.department AS current_department,
       count(t.id) AS teachers_in_exact_scope
FROM public.department_staffs s
LEFT JOIN public.teachers t ON t.department = s.department
WHERE lower(s.email) = lower('uraiwan.w@itm.kmutnb.ac.th')
GROUP BY s.id, s.department;

-- Candidate names only. An administrator must verify the intended assignment.
-- Zero/multiple matches are NOT permission to choose a default department.
SELECT department, count(*) AS total_teachers
FROM public.teachers
WHERE department ILIKE '%เทคโนโลยีสารสนเทศ%'
GROUP BY department
ORDER BY department;

ROLLBACK;

/*
PROPOSED SINGLE-ACCOUNT CHANGE -- NOT APPROVED / NOT EXECUTED

Current department: NULL, reported by the user from pgAdmin on 27 November 2026.
Proposed department: 'เทคโนโลยีสารสนเทศ', the exact teachers.department value
confirmed by the user. Re-read this account to detect any intervening assignment.

After reviewing the SELECT results and explicitly approving the assignment:
1. Set v_expected_database to the reviewed database and copy the observed Staff
   UUID into v_staff_id.
2. Set v_expected_department to the exact observed value (retain NULL only if
   the actual current value is SQL NULL; empty string is distinct from NULL).
3. Set v_approved_department to the exact department value confirmed by the user.
4. Execute only this transaction in the intended deployment. The default ending
   is ROLLBACK. Use COMMIT only after checking the single returned account.
5. If the account/department has changed since review, this transaction aborts.

BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '15s';
SELECT pg_advisory_xact_lock(63828018);

DO $assignment$
DECLARE
  v_expected_database text := NULL;        -- required: reviewed database name
  v_staff_id uuid := NULL;                 -- required: reviewed account UUID
  v_expected_department text := NULL;      -- required: actual previous value
  v_approved_department text := 'เทคโนโลยีสารสนเทศ'; -- user-confirmed exact name
  v_staff record;
  v_changed integer;
BEGIN
  IF v_expected_database IS NULL OR current_database() <> v_expected_database THEN
    RAISE EXCEPTION 'Select and explicitly confirm the intended database first';
  END IF;
  IF v_staff_id IS NULL OR v_approved_department IS NULL
     OR btrim(v_approved_department) = '' OR length(v_approved_department) > 255 THEN
    RAISE EXCEPTION 'Reviewed account UUID and approved department are required';
  END IF;

  SELECT id, department INTO v_staff
  FROM public.department_staffs
  WHERE id = v_staff_id
    AND lower(email) = lower('uraiwan.w@itm.kmutnb.ac.th')
  FOR UPDATE;

  IF NOT FOUND THEN RAISE EXCEPTION 'The reviewed account was not found'; END IF;
  IF v_staff.department IS DISTINCT FROM v_expected_department THEN
    RAISE EXCEPTION 'Current department differs from the reviewed value';
  END IF;
  IF v_staff.department IS NOT DISTINCT FROM v_approved_department THEN
    RAISE EXCEPTION 'No assignment change is needed';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.teachers WHERE department = v_approved_department) THEN
    RAISE EXCEPTION 'Approved department does not exactly match stored teacher data';
  END IF;

  UPDATE public.department_staffs
  SET department = v_approved_department, updated_at = CURRENT_TIMESTAMP
  WHERE id = v_staff_id
    AND lower(email) = lower('uraiwan.w@itm.kmutnb.ac.th')
    AND department IS NOT DISTINCT FROM v_expected_department;

  GET DIAGNOSTICS v_changed = ROW_COUNT;
  IF v_changed <> 1 THEN RAISE EXCEPTION 'Expected exactly one account'; END IF;
END;
$assignment$;

SELECT id AS staff_id, department, is_active
FROM public.department_staffs
WHERE lower(email) = lower('uraiwan.w@itm.kmutnb.ac.th');

ROLLBACK; -- REVIEW DEFAULT: no persisted change. COMMIT requires user approval.

Post-commit correction: retain the observed previous value privately. If needed,
review and approve a second single-account transaction with expected/approved
department reversed. Do not overwrite a later assignment made by another admin.
This proposal changes only department/updated_at, never role/status/password or
teacher records. Do not paste credentials or personal query results into reports.
*/
