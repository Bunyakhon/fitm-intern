# Week 2 Final Activation Report — CWIE-IT CoopConnect

29 November 2026, 18:11 Asia/Bangkok (final verification and documentation). Scope: F05/T03/S16/S20/S19/Super Admin integration. **SOURCE/SCHEMA IMPLEMENTED; FULL WEEK 2 ACCEPTANCE IS NOT COMPLETE.** This task explicitly authorizes local migration, testing and build, overriding earlier task-only pauses. It does not authorize commits, pushes, PRs, tracker changes, production access or Week 3.

## Git baseline and preservation

Local HEAD and GitHub Connector Remote HEAD: `1a70cfcc1911405e72c5fba252e43a6538f6c740`. Baseline was **17 Modified + 24 Untracked, 0 Deleted**, all from the previous S16/S20/S19 delivery. These files were read before extending them; no reset/restore/stash/clean or user-work deletion occurred. The final inventory below distinguishes baseline files from new task files. Git status remains uncommitted. Handoff retains both previous delivery histories.

## Source and permissions delivered

- F05: shared Staff/Admin job-review transaction, genuine principal FK/XOR, status/expiry/verified-submission guards, mandatory atomic Admin audit, unified history and permitted actor projections in Staff/Admin/O02. Live `job-postings.review` permission for Admin; existing Staff active-account scope. No fake Staff/Teacher actor or automatic grants.
- T03: original advisor/search scope retained; exact authorized Work Location read plus published S19 projections. System scope only with genuine Admin `coop-search.read`.
- S16: original three tabs/matching/job-browser/request flow retained. Directory remains eligible published nonexpired jobs only, one company UUID per card, page 12. Summary/count/province/search queries exercised read-only against existing local company/job data with an explicitly injected fixture student boundary. Visible result: 3 companies / 5 jobs / 2 provinces; filtered Network total 1. This is **not authenticated real-student API acceptance**.
- S20: active model/discovery/association/integrity, owner persistence/version/expected request guards and authorized read-only integrations. No existing Request snapshot or Company Master mutation.
- S19: active owner/review models; private/consented pending/approved/rejected states; required plain reason <=2,000 Unicode code points; real-work and Bangkok work-period eligibility; one opinion per placement; versioned edits invalidate approval. Stored company UUID never relinks from request/name. Withdrawal remains available to the live owner outside the edit window through the dedicated consent endpoint.
- Moderation: F05 third tab, search/status/page 12/detail/history, Staff/Admin decisions on the exact pending revision, no owner text/choice edits. Uses **companies.manage**, with companies.read for Workspace access; no new capability/grant. Genuine Admin moderation audit is atomic. Teacher/Student cannot moderate; Admin/Staff/Teacher cannot write owner Work Location/opinions.
- Public Set requires consent, matching current approval revision and approval audit, matching stored/current company relationship, reliable placement/co_op student and enabled-account scope. At least **5 distinct students**, including within a selected choice filter, before returning counts or reasons. No hidden counts, author/opinion/request IDs or internal moderator details below/above the threshold. Matching and S12 scores stay separate.

## Database execution — actual results

Verified target **Local PostgreSQL16.15 / server_version_num=160015 / intern_system / public**. Existing `.env` uses Docker host `postgres`; Docker API access was denied. The existing Compose mapping `127.0.0.1:5432` reached that same database using existing credentials without printing them or changing `.env`. Helper rejects other database/host/port/PG-major targets. No remote/Supabase connection was used.

| Order | Executed mutation file | Result / actual checks |
|---|---|---|
| 1 | `docs/database/F05_REVIEW_ACTOR_FORWARD_PROPOSAL_2026-11-29.sql` | COMMIT; nullable Staff/Admin UUIDs; validated Admin FK/XOR; retained PK/Staff+Job FKs/reason/transition; original indexes retained + partial Admin index; 0 invalid/orphan rows |
| 2 | `docs/database/S20_WORK_LOCATION_MIGRATION_2026-11-29.sql` | COMMIT; Work Location PK/Unique Request/FK RESTRICT-CASCADE/4 CHECKs/defaults; 0 rows/orphans/duplicates/invalid versions/URL shapes |
| 3 | `docs/database/S19_COMPANY_RECOMMENDATION_MIGRATION_2026-11-29.sql` | COMMIT; recommendation snapshot-company FK + consent/revision/state fields; unique placement/5 CHECKs; moderation PK/unique revision/3 genuine FKs/3 CHECKs/append-only triggers/indexes; 0 invalid/orphan/duplicate rows |
| 4 | `docs/database/S19_REASON_UNICODE_FORWARD_FIX_2026-11-29.sql` | COMMIT; tightened reason CHECK to include Unicode U+0085; baseline-expression and existing-row checks; 0 opinion rows before/after; no data rewrites/deletes |

Preflight and postflight ran separately for each of the first three migrations. Transaction/lock/statement timeouts and source/target checks were retained. U+0085 was found during final Unicode review; no incompatible data was forced through. Main S19 SQL was updated for fresh installations to match the forward fix; its first-executed SHA256 was `DE217D49A112015FF70131449E642D8BE0B7151BDF27C9C4BD6F6B240520C680`. Do not rerun committed migrations blindly.

Actual before/after counts:

| Table | Before | After tests/deployment |
|---|---:|---:|
| students | 1 | 1 |
| companies | 6 | 6 |
| job_postings | 13 | 13 |
| coop_requests | 0 | 0 |
| job_posting_reviews | 0 | 0 |
| coop_work_locations | absent | 0 |
| company_recommendations | absent | 0 |
| company_recommendation_reviews | absent | 0 |

These are counts/DDL preservation evidence, not a database backup or a claim of arbitrary data equivalence. No existing row was updated by migrations/tests. All synthetic actors/requests/opinions used in SQL tests lived in session-local TEMP tables inside a rolled-back transaction; no public-table fixtures were inserted. No reset/drop database/truncate/volume deletion/init/sync occurred. Rollback scripts were reviewed/updated but **not executed**; they refuse saved opinions/locations/Admin review/moderation history. Existing account deletion already scans real FK dependencies and maps FK conflicts to 409; TEMP tests verify RESTRICT stops Request deletion/Student cascade. No account deletion API was exercised.

## Model/readiness verification

Active discovery registers Work Location/Recommendation/RecommendationReview once. Former candidate helper reuses factories; no duplicate registration. Models/schemaIntegrity/postgresIntegrity share references/indexes/CHECK source. Read-only inspection of four affected models matched all actual columns/nullability/defaults. All affected constraints validated. Runtime readiness called from current source: **F05=true, S20=true, S19=true**.

Fixed the old candidate catalog reader's PostgreSQL `name[]` decoding by selecting `attname::text`. Expected CHECKs are canonicalized from **shared expected source** on empty TEMP relations, then compared with installed definitions. They are not copied blindly from actual DB. Drift fixtures for missing column/wrong default/wrong CHECK stay closed. No guard returns unconditional true.

## Runtime and tool limitations

| Observation | Actual result | Limit |
|---|---|---|
| Backend `/health/db` | HTTP 200 | Reachability/DB authentication; not signed-in feature acceptance |
| Frontend `/login.html` | HTTP 200 | No login/provider action performed |
| Student Directory / S20 / S19 / Admin moderation without token | HTTP 401 | Anonymous rejection only; does not replace authorized/IDOR tests |
| New Student Placement / Recommendation Moderation / Published View JS assets | HTTP 200 | Assets served, not browser execution |
| Explicit Docker restart/container state/logs | BLOCKED | Docker named-pipe permission denied; no repeated escalation or bypass |
| Headless Edge acceptance | BLOCKED | Launched isolated headless helper, but it exited and CDP endpoint was unavailable; no responsive/browser result claimed |
| Real Student save, Teacher/Admin scoped detail, real Staff/Admin decisions | BLOCKED | No supplied authenticated sessions/credentials; real coop_requests=0; no fabricated accounts/experience/grants |
| Multi-connection concurrency with real workflows | BLOCKED | No eligible real fixture/isolated shared test database; TEMP tests prove sequential stale revision/atomic rollback, not parallel scheduling |

Services were already reachable. Their explicit restart/startup logs and authenticated activation could not be verified because of the tool/account limitations above. Source is compatible with installed schema; current-source service/readiness/ORM probes ran successfully. Do not label every feature's production/runtime state as accepted from these observations. Production Admin guard/MFA policy remains unchanged; other Admin workflow modules outside this task retain their existing read-only/disabled actions.

## Commands and automated results

| Evidence | Command / method | Final result |
|---|---|---|
| Backend isolated tests | `node --test --test-isolation=none test/week2Activation.test.js test/companyJobFixes.test.js` | **66 PASS / 0 FAIL**: 53 Week2 cases + 13 regression cases |
| Frontend in-memory Matching tests | `node --test --test-isolation=none test/jobMatching.test.js` | **14 PASS / 0 FAIL** |
| Syntax | `node --check` on changed JS files | PASS: 54 changed JS files |
| Frontend build | `npm run build -- --configLoader native` | **PASS**, 236 modules transformed, all multipage entries built |
| Catalog readiness/counts | `node scripts/week2Readiness.js` | all three true; counts above preserved |
| Expected CHECK parsing | `node scripts/prepareWeek2Readiness.js` | 8 expected CHECKs parsed/compared; public data writes 0 |
| Actual ORM/model query integration | `node scripts/week2ReadOnlyProbe.js` | PASS; read-only fixture-auth directory + four-model column/default match; 0 unvalidated constraints |
| SQL scripts | `node scripts/week2LocalDatabase.js <allowlisted filename>` | Preflight/forward/postflight results above; separate COMMITs |

**80 automated cases PASS; none of these are a blanket PASS for the 203 acceptance rows.** Their evidence overlaps acceptance mappings, so do not add the two populations as independent coverage totals. Backend TEMP adapter injects fixture authentication, maps business DML exclusively to TEMP tables and ignores inner read-only mode while the outer fixture transaction contains TEMP writes; it does not exercise signed JWT middleware, true parallel connections or production isolation scheduling. Actual schema/readonly ORM/runtime anonymous checks are listed separately. No Email/CAPTCHA/provider external effects were triggered. Lint/typecheck scripts are not configured in the inspected packages and were not invented.

Test/build history and fixes:

- Existing regression harnesses initially had stale teacher-password dependency, category-catalog and DOM/new-callback assumptions. Updated fixtures to current contracts without changing production Auth/Matching policy; final regression result 27/27.
- TEMP fixture adapter initially returned pg Date objects where Sequelize DATEONLY returns strings; corrected the test adapter. No production eligibility rule was loosened to pass fixtures.
- S19 CHECK now requires a non-null approved_version, preventing SQL NULL from passing an approval state. Unicode U+0085 is handled consistently by backend/model/UI normalization/DB CHECK.
- Default Vite config bundling failed with `spawn EPERM`/native module bundling on this Windows execution environment. The supported **native config loader** reached the real build without changing project config/dependencies. It then exposed four missing exports in T03/Shared Workspace imports; fixed both import paths to `teacherListView.js`. The final native-loader build passed. Default-loader environment limitation remains, but a successful production build was completed.
- Former S19 policy stubs, Admin Review blocker and generic unready summaries were replaced with actual guarded implementations; no flags were flipped as a substitute for policy logic.

## Acceptance result conventions

Existing F05/T03 78 + Student/Integration 105 + new ACT 20 = **203 acceptance rows**. Original 183 interactive/regression cases remain BLOCKED/NOT RUN where no real-account/browser/workflow evidence exists. New ACT SQL/Policy cases may PASS **only for the explicitly named TEMP/isolated scope**. They do not assert that equivalent UI/end-to-end acceptance passed. User-reported acceptance from prior tasks is not reused as a new result.

The generated per-case table and inventory follow. No real account identity, credential, token, URL saved by a student, private reason or secret is included.

## Week 2 status

| Requirement | Source implemented | Schema applied | Runtime active evidence | Acceptance passed | Pending/blocked |
|---|---|---|---|---|---|
| O01 | Existing; preserved | Existing; unchanged | Relevant regression fixtures/build only | No full new acceptance | Public/CAPTCHA/company workflow |
| O02 | Existing + compatible review actor display | Existing; unchanged outside F05 relation | Build/regression fixtures | No full new acceptance | Real Magic Link/session/company acceptance |
| O03 | Existing; preserved | Existing; unchanged | No verification email sent | No new acceptance | External email/provider step not authorized |
| F05 | Yes, shared genuine Admin/Staff Review | Yes | Readiness true; TEMP transaction/policy tests | Partial isolated evidence | Real actors/job, UI, restart/logs/concurrency |
| T03 | Yes, scoped read integrations | No separate migration | Build and scoped source; no real session | No full acceptance | Teacher/Admin credentials + placement/browser |
| S16 | Yes, matching preserved + published S19 | No separate migration | Read-only real ORM with fixture-auth boundary | Partial query/Matching fixtures | Real login/UI/pagination across larger data |
| S20 | Yes, active model/persistence/read scope | Yes | Readiness true; TEMP save/read/edit | Partial isolated evidence | Legitimate placement/actors/browser/concurrency |
| S19 | Yes, consent/moderation/revision/privacy | Yes, including Unicode forward fix | Readiness true; TEMP business/public queries | Partial isolated evidence | Real placement/actors/browser/concurrency |

**Week 2 is NOT declared completed.** No C03 whole-system completion claim is made.

## Remaining user actions and restrictions

Review this report/source/diffs. Complete account/legitimate placement/browser/concurrency acceptance still unavailable here. Explicit Docker restart/log inspection needs a working authorized Docker tool/session; migration/schema steps already completed must not be repeated. Use normal workflow for real experience; do not seed/alter status/started_at/grants to make acceptance pass. Commit/push and tracker update remain user actions after review.

Git commit NOT PERFORMED; Git push NOT PERFORMED; PR NOT CREATED; Project Tracker/Supabase Tracker NOT MODIFIED; Database Backup NOT PERFORMED; Database Reset NOT PERFORMED; Docker Volumes PRESERVED; existing counts/rows preserved as above; Week 3 NOT STARTED. No .env/secrets/Login/OAuth/Google flags were changed.

NEXT TASK: **Await User Review of Week 2 Final Activation Report. Do not start the next requirement.**

## Per-case acceptance results

| Source / Case | Status | Evidence / dependency |
|---|---|---|
| F05-T03 / F05-01 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-03 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-04 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-05 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-06 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-07 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-08 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-09 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-10 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-11 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-12 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-13 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-14 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-15 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-16 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-17 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-18 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-19 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-20 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-21 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-22 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-23 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-24 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-25 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-26 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-27 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / F05-28 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-01 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-03 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-04 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-05 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-06 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-07 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-08 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-09 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-10 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-11 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-12 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-13 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-14 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-15 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-16 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-17 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-18 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-19 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / T03-20 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-01 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-03 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-04 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-05 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-06 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-07 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-08 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-09 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-10 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-11 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-12 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-13 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-14 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-15 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-16 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-17 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-18 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-19 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / SA-20 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| F05-T03 / RG-01 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-02 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-03 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-04 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-05 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-06 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-07 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-08 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-09 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| F05-T03 / RG-10 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / S16-01 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-03 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-04 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-05 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-06 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-07 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-08 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-09 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-10 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-11 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-12 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-13 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-14 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-15 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-16 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-17 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-18 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-19 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-20 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-21 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-22 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-23 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S16-24 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-01 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-03 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-04 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-05 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-06 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-07 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-08 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-09 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-10 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-11 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-12 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-13 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-14 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-15 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-16 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-17 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-18 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-19 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-20 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-21 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-22 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-23 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S20-24 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-01 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-03 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-04 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-05 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-06 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-07 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-08 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-09 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-10 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-11 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-12 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-13 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-14 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-15 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-16 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-17 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-18 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-19 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-20 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-21 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-22 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-23 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-24 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-25 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-26 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-27 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-28 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / S19-29 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-01 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-03 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-04 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-05 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-06 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-07 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-08 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-09 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-10 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-11 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-12 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / INT-13 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / RG-01 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-02 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-03 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-04 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-05 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-06 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-07 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-08 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-09 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-10 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-11 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-12 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-13 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-14 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / RG-15 | NOT RUN | Full interactive/external regression workflow not executed; relevant source/build and 27 isolated regression tests are separate evidence. |
| Student-Integration / ACT-01 | BLOCKED | Headless browser exited without CDP; responsive/session/DOM execution not observed. |
| Student-Integration / ACT-02 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / ACT-03 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-04 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-05 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-06 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-07 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-08 | BLOCKED | No real eligible records or safe shared isolated multi-connection database; single-connection TEMP tests do not prove parallel timing. |
| Student-Integration / ACT-09 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-10 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-11 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-12 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-13 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-14 | BLOCKED | Headless browser exited without CDP; responsive/session/DOM execution not observed. |
| Student-Integration / ACT-15 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-16 | BLOCKED | Real account/session, legitimate workflow data and browser acceptance unavailable; source/fixture coverage is not a full runtime result. |
| Student-Integration / ACT-17 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-18 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-19 | PASS | Explicit SQL/TEMP or isolated policy scope only: week2Activation.test.js; ACT-17 also actual readiness/model read-only probes. Not signed-in UI acceptance. |
| Student-Integration / ACT-20 | BLOCKED | Headless browser exited without CDP; responsive/session/DOM execution not observed. |

Acceptance rows: 203; PASS=14, FAIL=0, BLOCKED=164, NOT RUN=25. PASS rows are the explicitly scoped ACT fixtures/probes only.

## Actual file inventory / final Git state

Final cumulative state: **32 Modified / 42 Untracked / 0 Deleted** (74 paths). This task adds 18 files and modifies 37 existing baseline/previously tracked files; 19 baseline paths are preserved without further edits. Baseline 17 Modified/24 Untracked is not counted as new work. Build output is ignored by existing Git rules.

| Path | Git state | Baseline / task handling |
|---|---|---|
| `HANDOFF_fitm-intern.md` | M | Baseline Modified; extended this task |
| `README.md` | M | Baseline Modified; extended this task |
| `backend/src/app.js` | M | Baseline preserved; no further edit this task |
| `backend/src/controllers/jobMatching.controller.js` | M | Baseline preserved; no further edit this task |
| `backend/src/controllers/roleWorkflow.controller.js` | M | New in this task |
| `backend/src/db/postgresIntegrity.js` | M | New in this task |
| `backend/src/models/jobPostingReview.model.js` | M | New in this task |
| `backend/src/models/schemaIntegrity.js` | M | New in this task |
| `backend/src/routes/coopWorkspace.routes.js` | M | New in this task |
| `backend/src/routes/studentCoop.routes.js` | M | Baseline preserved; no further edit this task |
| `backend/src/services/companyDirectory.service.js` | M | Baseline Modified; extended this task |
| `backend/src/services/companyManagement.service.js` | M | New in this task |
| `backend/src/services/coopSearch.service.js` | M | Baseline Modified; extended this task |
| `backend/src/services/roleWorkflow.service.js` | M | New in this task |
| `backend/src/services/superAdmin.policy.js` | M | New in this task |
| `backend/src/services/supervision.service.js` | M | Baseline preserved; no further edit this task |
| `backend/test/companyJobFixes.test.js` | M | New in this task |
| `docs/database/F05_REVIEW_ACTOR_DESIGN_2026-11-29.md` | M | New in this task |
| `docs/database/F05_REVIEW_ACTOR_FORWARD_PROPOSAL_2026-11-29.sql` | M | New in this task |
| `docs/testing/F05_T03_SUPER_ADMIN_MANUAL_CHECKLIST.md` | M | New in this task |
| `frontend/src/api/jobMatching.api.js` | M | Baseline preserved; no further edit this task |
| `frontend/src/pages/companyDirectory.js` | M | Baseline Modified; extended this task |
| `frontend/src/pages/companyManagement.js` | M | New in this task |
| `frontend/src/pages/coopSearch.js` | M | Baseline Modified; extended this task |
| `frontend/src/pages/coopWorkspaceUi.js` | M | New in this task |
| `frontend/src/pages/studentDashboardAccess.js` | M | Baseline preserved; no further edit this task |
| `frontend/src/pages/studentJobRecommendations.js` | M | Baseline preserved; no further edit this task |
| `frontend/src/pages/studentSupervision.js` | M | Baseline preserved; no further edit this task |
| `frontend/src/pages/student_coop.js` | M | Baseline preserved; no further edit this task |
| `frontend/src/pages/teacherSupervision.js` | M | Baseline preserved; no further edit this task |
| `frontend/src/student_coop/student_coop.html` | M | Baseline preserved; no further edit this task |
| `frontend/test/jobMatching.test.js` | M | New in this task |
| `backend/scripts/prepareWeek2Readiness.js` | ?? | New in this task |
| `backend/scripts/week2LocalDatabase.js` | ?? | New in this task |
| `backend/scripts/week2ReadOnlyProbe.js` | ?? | New in this task |
| `backend/scripts/week2Readiness.js` | ?? | New in this task |
| `backend/src/candidates/placementModels.js` | ?? | Baseline Untracked; extended this task |
| `backend/src/db/week2Integrity.js` | ?? | New in this task |
| `backend/src/models/companyRecommendation.model.js` | ?? | New in this task |
| `backend/src/models/companyRecommendationReview.model.js` | ?? | New in this task |
| `backend/src/models/coopWorkLocation.model.js` | ?? | New in this task |
| `backend/src/models/placement.schema.js` | ?? | New in this task |
| `backend/src/routes/studentCompany.routes.js` | ?? | Baseline Untracked; extended this task |
| `backend/src/services/companyRecommendation.service.js` | ?? | Baseline Untracked; extended this task |
| `backend/src/services/jobReview.service.js` | ?? | New in this task |
| `backend/src/services/placementCandidateSchema.js` | ?? | Baseline Untracked; extended this task |
| `backend/src/services/placementReadinessExpected.js` | ?? | New in this task |
| `backend/src/services/recommendationModerationSchema.js` | ?? | New in this task |
| `backend/src/services/studentCompanyDirectory.service.js` | ?? | Baseline Untracked; extended this task |
| `backend/src/services/studentPlacementAccess.js` | ?? | Baseline preserved; no further edit this task |
| `backend/src/services/workLocation.service.js` | ?? | Baseline preserved; no further edit this task |
| `backend/src/validators/googleMapsUrl.js` | ?? | Baseline preserved; no further edit this task |
| `backend/src/validators/recommendationReason.js` | ?? | New in this task |
| `backend/test/week2Activation.test.js` | ?? | New in this task |
| `docs/database/S19_COMPANY_RECOMMENDATION_DESIGN_2026-11-29.md` | ?? | Baseline Untracked; extended this task |
| `docs/database/S19_COMPANY_RECOMMENDATION_MIGRATION_2026-11-29.sql` | ?? | Baseline Untracked; extended this task |
| `docs/database/S19_COMPANY_RECOMMENDATION_POST_VERIFICATION_2026-11-29.sql` | ?? | Baseline Untracked; extended this task |
| `docs/database/S19_COMPANY_RECOMMENDATION_ROLLBACK_2026-11-29.sql` | ?? | Baseline Untracked; extended this task |
| `docs/database/S19_COMPANY_RECOMMENDATION_VERIFICATION_2026-11-29.sql` | ?? | Baseline Untracked; extended this task |
| `docs/database/S19_REASON_UNICODE_FORWARD_FIX_2026-11-29.sql` | ?? | New in this task |
| `docs/database/S20_WORK_LOCATION_DESIGN_2026-11-29.md` | ?? | Baseline Untracked; extended this task |
| `docs/database/S20_WORK_LOCATION_MIGRATION_2026-11-29.sql` | ?? | Baseline Untracked; extended this task |
| `docs/database/S20_WORK_LOCATION_POST_VERIFICATION_2026-11-29.sql` | ?? | Baseline preserved; no further edit this task |
| `docs/database/S20_WORK_LOCATION_ROLLBACK_2026-11-29.sql` | ?? | Baseline preserved; no further edit this task |
| `docs/database/S20_WORK_LOCATION_VERIFICATION_2026-11-29.sql` | ?? | Baseline preserved; no further edit this task |
| `docs/testing/S16_S20_S19_INTEGRATION_MANUAL_CHECKLIST.md` | ?? | Baseline Untracked; extended this task |
| `docs/testing/WEEK2_FINAL_ACTIVATION_REPORT_2026-11-29.md` | ?? | New in this task |
| `frontend/src/api/studentPlacement.api.js` | ?? | Baseline preserved; no further edit this task |
| `frontend/src/pages/recommendationModeration.js` | ?? | New in this task |
| `frontend/src/pages/recommendationView.js` | ?? | New in this task |
| `frontend/src/pages/studentCompanyDirectory.js` | ?? | Baseline Untracked; extended this task |
| `frontend/src/pages/studentPlacementWorkspaces.js` | ?? | Baseline Untracked; extended this task |
| `frontend/src/pages/workLocationView.js` | ?? | Baseline preserved; no further edit this task |
| `frontend/src/styles/student_placements.css` | ?? | Baseline Untracked; extended this task |