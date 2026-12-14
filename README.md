# bluwus — Wake Up Supabase AI Agent Skill

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**bluwus** is an open-standard AI Agent Skill that automates daily Supabase free-tier keep-alive using real `INSERT` and retention `DELETE` write activity on a dedicated `wakeup_sb` table via GitHub Actions.

> **Ringkasan (ID):** `bluwus` adalah AI Agent Skill untuk mencegah project Supabase free-tier terkena *auto-pause* (~7 hari inaktivitas) dengan melakukan aktivitas tulis nyata (`INSERT` harian + `DELETE` retensi) ke tabel `wakeup_sb` melalui GitHub Actions.

---

## Why `bluwus`?

Supabase pauses free-tier projects after ~7 days of inactivity. Simple health pings (`GET /auth/v1/health`) or `SELECT` queries are not always counted as active compute/database write activity.

**bluwus** solves this by:
- Creating an idempotent `wakeup_sb` table with Row Level Security (RLS) enabled.
- Running a daily GitHub Actions workflow (`0 6 * * *` UTC) that inserts 1 row (`source = 'github-actions'`, `note = 'SYSTEM_WAKEUP'`) and deletes rows older than `retention_days` (default: `7`).
- Supporting **1..N Supabase projects** in a single `SUPABASE_PROJECTS_JSON` repository secret.
- Isolating failures: if one project fails (e.g. wrong key or `404`), the workflow logs a clear status, continues to the remaining projects, and writes a summary table to `$GITHUB_STEP_SUMMARY`.

---

## Quick Installation

### Linux / macOS (`install.sh`)

```bash
curl -fsSL https://raw.githubusercontent.com/YotaGod/bluwus/main/scripts/install.sh | bash
```

Or with options:
```bash
curl -fsSL https://raw.githubusercontent.com/YotaGod/bluwus/main/scripts/install.sh | bash -s -- --scope project --agent all
```

### Windows PowerShell (`install.ps1`)

```powershell
irm https://raw.githubusercontent.com/YotaGod/bluwus/main/scripts/install.ps1 | iex
```

Or locally:
```powershell
.\scripts\install.ps1 -Scope global -Agent all
```

### Supported Agents
- `codex` (`.codex/skills/bluwus` or `~/.codex/skills/bluwus`)
- `claude` (`.claude/skills/bluwus` or `~/.claude/skills/bluwus`)
- `antigravity` (`.agent/skills/bluwus` or `~/.gemini/antigravity/skills/bluwus`)
- `all` (installs to all supported agent directories)

---

## Usage in Your AI Agent

Once installed, prompt your AI agent in any repository:

> *"Set up Supabase anti-pause wakeup automation using bluwus."*

The agent will automatically:
1. **Detect** whether your repo uses Supabase CLI (`supabase/`) or manual SQL (`sql/`).
2. **Generate** the idempotent `wakeup_sb` migration (`supabase/migrations/0001_create_wakeup_sb.sql` or `sql/create_wakeup_sb.sql`).
3. **Create** `.github/workflows/wake-supabase.yml`.
4. **Document** setup, `SUPABASE_PROJECTS_JSON` secret configuration, and manual `curl` verification in `docs/WAKEUP_SUPABASE.md`.

---

## Repository Structure

```text
bluwus/
├── skills/bluwus/
│   ├── SKILL.md
│   └── references/
│       ├── ddl-template.sql
│       ├── workflow-template.yml
│       └── docs-template.md
├── scripts/
│   ├── install.sh
│   └── install.ps1
├── tests/scenarios/
│   ├── setup-single-project.md
│   └── setup-multi-project.md
├── CHANGELOG.md
├── LICENSE
├── README.md
└── .gitignore
```

---

## License

MIT License — see [LICENSE](LICENSE).
Repository: [https://github.com/YotaGod/bluwus](https://github.com/YotaGod/bluwus)
