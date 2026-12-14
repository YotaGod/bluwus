# Changelog

All notable changes to `bluwus` will be documented in this file.

## [1.0.0] - 2026-12-14

### Added
- Core Agent Skill (`skills/bluwus/SKILL.md`) following the Agent Skills Open Standard.
- Idempotent PostgreSQL DDL template (`skills/bluwus/references/ddl-template.sql`) for `wakeup_sb` with RLS and Option A (`service_role`) / Option B (`anon`) access control.
- GitHub Actions workflow template (`skills/bluwus/references/workflow-template.yml`) supporting multi-project keep-alive via `SUPABASE_PROJECTS_JSON`, 3x retry with backoff, 404 warning handling, retention `DELETE`, fallback health ping, and `$GITHUB_STEP_SUMMARY` reporting.
- User-facing documentation template (`skills/bluwus/references/docs-template.md`).
- Cross-platform installers (`scripts/install.sh` and `scripts/install.ps1`) supporting `--scope`, `--agent`, `--dry-run`, `--upgrade`, and `--help`.
- Test scenarios (`tests/scenarios/setup-single-project.md` and `tests/scenarios/setup-multi-project.md`).
