---
name: bluwus
description: Automates daily Supabase free-tier keep-alive via real INSERT/DELETE activity on a dedicated wakeup_sb table using GitHub Actions. Use when setting up Supabase anti-pause automation, multi-project wakeup workflows, or Supabase retention migrations.
license: MIT
metadata:
  version: "1.0.0"
  author: "bluwus"
---

# bluwus — Wake Up Supabase Skill

This skill sets up automated daily keep-alive for Supabase free-tier projects using real write activity (`INSERT` + retention `DELETE`) on a dedicated `wakeup_sb` table via GitHub Actions.

## Mandatory Workflow

Follow these 4 steps in order when setting up Supabase anti-pause automation in a target repository:

### Step 1: Detect Repository Setup
Inspect the target repository root:
- If `supabase/` directory exists (Supabase CLI project), place the SQL migration at `supabase/migrations/0001_create_wakeup_sb.sql`.
- Otherwise (manual SQL project), place the SQL migration at `sql/create_wakeup_sb.sql`.

### Step 2: Database DDL
Create the idempotent PostgreSQL migration file using `references/ddl-template.sql`:
- Target path: `supabase/migrations/0001_create_wakeup_sb.sql` (CLI) or `sql/create_wakeup_sb.sql` (manual).
- Ensure the table name is strictly `wakeup_sb` (all lowercase, snake_case, no quotes).
- Include `create table if not exists wakeup_sb`, index on `created_at`, table/column comments, and `alter table wakeup_sb enable row level security;`.
- Preserve both access-control options in the DDL comments (Option A: `service_role` recommended, no public policies; Option B: `anon` key with explicit `INSERT` and `DELETE` policies for `note = 'SYSTEM_WAKEUP'`, never public `SELECT`).

### Step 3: GitHub Actions Workflow
Create `.github/workflows/wake-supabase.yml` based on `references/workflow-template.yml`:
- Scheduled daily at `0 6 * * *` (06:00 UTC / 13:00 WIB) plus `workflow_dispatch` with optional `strict` boolean input.
- Concurrency group `wake-supabase`, `timeout-minutes: 10`, `permissions: contents: read`, no repo checkout.
- Reads a single repository secret `SUPABASE_PROJECTS_JSON` (JSON array supporting `name`, `url`, `api_key` or legacy `anon_key`, `table` defaulting to `wakeup_sb`, and `retention_days` defaulting to `7`).
- Validates `SUPABASE_PROJECTS_JSON` in Step 1 (fail fast with `exit 1` only in Step 1).
- Loops through projects in Step 2 with `set -uo pipefail` (never `set -e` or `exit 1` inside the loop), normalizes `url`, masks `api_key` with `::add-mask::`, performs `POST /rest/v1/{table}` with 3x retry on 429/5xx (backoff 5s, 15s), treats 404 as warning, runs `DELETE` retention for `note=eq.SYSTEM_WAKEUP` and `created_at=lt.{cutoff}` (URL-encoded via `jq @uri`), runs fallback `GET /auth/v1/health`, and writes a summary table to `$GITHUB_STEP_SUMMARY`.

### Step 4: Documentation
Create `docs/WAKEUP_SUPABASE.md` (or add a dedicated section to `README.md` if appropriate) based on `references/docs-template.md`:
- Explain how to run the SQL (Supabase Dashboard SQL Editor and `supabase db push` for CLI).
- Explain how to add the `SUPABASE_PROJECTS_JSON` GitHub repository secret (noting Secrets vs Variables and write-only visibility).
- Explain how to test manually via the Actions tab and verify rows in Supabase Table Editor.
- Include a manual `curl` verification command.
- Include operational notes (GitHub cron delays, 60-day repo inactivity auto-disable, and `service_role` key security).

## Strict Rules & Prohibitions

- **Table name**: MUST be `wakeup_sb` (all lowercase, snake_case) everywhere—DDL, workflow, queries, and docs. Never use uppercase or mixed case (e.g. `Wakeup_SB`).
- **Real write activity**: NEVER use `/auth/v1/health` or `SELECT` as the primary keep-alive mechanism.
- **Fault isolation**: NEVER use `exit 1` inside the project loop. One failing project must not stop other projects.
- **No placeholders**: NEVER leave `YOUR_URL`, `TODO`, or unfinished placeholders in generated files.
- **Key masking**: NEVER echo or print API keys. Always mask keys with `::add-mask::`.
- **RLS safety**: NEVER enable RLS without policies when using `anon` key, and NEVER open public `SELECT` on `wakeup_sb`.
