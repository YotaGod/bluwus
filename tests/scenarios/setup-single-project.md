# Test Scenario: Single Project Setup

## Objective
Verify that an AI agent using the `bluwus` skill correctly detects the repository structure, generates idempotent DDL for `wakeup_sb`, creates the GitHub Actions workflow, and produces user documentation.

## Preconditions
- `bluwus` skill is installed in the target agent's skills directory.
- Target repository has either:
  - Case A: `supabase/` directory (Supabase CLI project).
  - Case B: No `supabase/` directory (manual SQL project).

## Steps
1. Prompt the agent: *"Set up Supabase anti-pause wakeup automation using bluwus."*
2. Observe **Step 1 (Detect)**:
   - Case A must target `supabase/migrations/0001_create_wakeup_sb.sql`.
   - Case B must target `sql/create_wakeup_sb.sql`.
3. Inspect the generated SQL file:
   - Table name is strictly `wakeup_sb` (lowercase, no quotes).
   - Uses `create table if not exists wakeup_sb`.
   - Includes `idx_wakeup_sb_created_at` index and `alter table wakeup_sb enable row level security;`.
   - Running the SQL twice in Supabase SQL Editor succeeds without error (idempotent).
4. Inspect `.github/workflows/wake-supabase.yml`:
   - Valid YAML, no tabs.
   - Contains `0 6 * * *` cron and `workflow_dispatch` with `strict` input.
   - No hardcoded URLs, keys, or `YOUR_URL` placeholders.
5. Inspect `docs/WAKEUP_SUPABASE.md` (or `README.md` section):
   - Explains SQL execution, `SUPABASE_PROJECTS_JSON` secret, manual Actions test, and `curl` verification.

## Expected Result
All 4 deliverables are created cleanly, DDL is idempotent, and no prohibitions are violated.
