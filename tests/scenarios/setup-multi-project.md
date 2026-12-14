# Test Scenario: Multi-Project Fault Isolation & Secret Masking

## Objective
Verify that `.github/workflows/wake-supabase.yml` handles multiple Supabase projects in `SUPABASE_PROJECTS_JSON`, isolates failures (404 / 401 / 5xx), and never leaks API keys in logs.

## Preconditions
- `.github/workflows/wake-supabase.yml` is deployed in a test GitHub repository.
- `SUPABASE_PROJECTS_JSON` secret contains at least 3 entries:
  1. **Project A (Healthy)**: Valid `url`, valid `service_role` `api_key`, `wakeup_sb` table exists.
  2. **Project B (Missing Table / 404)**: Valid `url`, valid `api_key`, `wakeup_sb` table not yet created.
  3. **Project C (Invalid Key / 401)**: Valid `url`, invalid `api_key`.

## Steps
1. Trigger **Wake Up Supabase** via `workflow_dispatch` with `strict: false`.
2. Inspect the workflow run logs:
   - Project A logs `✅` for `INSERT`, `DELETE`, and `Health`.
   - Project B logs `⚠️` for `404` on `INSERT`, skips `DELETE`, and runs `Health` ping.
   - Project C logs `❌` for `401` on `INSERT`, continues without `exit 1`.
   - Verify no `api_key` values appear in plain text anywhere in the logs (`::add-mask::` applied).
3. Inspect `$GITHUB_STEP_SUMMARY`:
   - Summary table lists all 3 projects with accurate `Insert | Delete | Health | Catatan` columns.
   - Overall job status is **success** (exit code 0).
4. Trigger **Wake Up Supabase** again with `strict: true`:
   - Overall job status is **failure** (exit code 1) because `failure_count > 0`.

## Expected Result
- One failing or 404 project never halts subsequent projects.
- Secrets remain masked in all logs.
- `strict: false` exits 0; `strict: true` exits 1 when any project fails.
