#!/usr/bin/env bash
set -euo pipefail

REPO_RAW_BASE="https://raw.githubusercontent.com/YotaGod/bluwus/main"
SCOPE="global"
AGENT="all"
DRY_RUN=false
UPGRADE=false

usage() {
  cat <<'EOF'
bluwus installer (Linux/macOS)

Usage:
  install.sh [options]

Options:
  --scope <project|global>                Install into current project or user home (default: global)
  --agent <all|codex|claude|antigravity>  Target AI agent directory (default: all)
  --dry-run                               Show planned actions without writing files
  --upgrade                               Overwrite existing bluwus skill files
  --help                                  Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --scope)
      SCOPE="${2:-}"
      shift 2
      ;;
    --agent)
      AGENT="${2:-}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --upgrade)
      UPGRADE=true
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

case "$SCOPE" in
  project|global) ;;
  *)
    echo "Invalid --scope '$SCOPE'. Must be 'project' or 'global'." >&2
    exit 1
    ;;
esac

case "$AGENT" in
  all|codex|claude|antigravity) ;;
  *)
    echo "Invalid --agent '$AGENT'. Must be 'all', 'codex', 'claude', or 'antigravity'." >&2
    exit 1
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || pwd)"
LOCAL_SKILL_DIR="$(cd "$SCRIPT_DIR/.." 2>/dev/null && pwd || pwd)/skills/bluwus"

USE_LOCAL=false
if [[ -f "$LOCAL_SKILL_DIR/SKILL.md" ]]; then
  USE_LOCAL=true
fi

FILES=(
  "SKILL.md"
  "references/ddl-template.sql"
  "references/workflow-template.yml"
  "references/docs-template.md"
)

get_targets() {
  local targets=()
  if [[ "$SCOPE" == "project" ]]; then
    [[ "$AGENT" == "all" || "$AGENT" == "codex" ]] && targets+=(".codex/skills/bluwus")
    [[ "$AGENT" == "all" || "$AGENT" == "claude" ]] && targets+=(".claude/skills/bluwus")
    [[ "$AGENT" == "all" || "$AGENT" == "antigravity" ]] && targets+=(".agent/skills/bluwus")
  else
    [[ "$AGENT" == "all" || "$AGENT" == "codex" ]] && targets+=("$HOME/.codex/skills/bluwus")
    [[ "$AGENT" == "all" || "$AGENT" == "claude" ]] && targets+=("$HOME/.claude/skills/bluwus")
    [[ "$AGENT" == "all" || "$AGENT" == "antigravity" ]] && targets+=("$HOME/.gemini/antigravity/skills/bluwus")
  fi
  printf '%s\n' "${targets[@]}"
}

install_to_target() {
  local target_dir="$1"
  echo "Installing bluwus -> $target_dir"

  if [[ -d "$target_dir" && "$UPGRADE" == false ]]; then
    echo "  [skip] $target_dir already exists (use --upgrade to overwrite)"
    return 0
  fi

  for rel_file in "${FILES[@]}"; do
    local dest_file="$target_dir/$rel_file"
    local dest_parent
    dest_parent="$(dirname "$dest_file")"

    if [[ "$DRY_RUN" == true ]]; then
      echo "  [dry-run] write $dest_file"
      continue
    fi

    mkdir -p "$dest_parent"
    if [[ "$USE_LOCAL" == true ]]; then
      cp -f "$LOCAL_SKILL_DIR/$rel_file" "$dest_file"
    else
      curl -fsSL "$REPO_RAW_BASE/skills/bluwus/$rel_file" -o "$dest_file"
    fi
    echo "  [ok] $dest_file"
  done
}

while IFS= read -r target; do
  [[ -n "$target" ]] && install_to_target "$target"
done < <(get_targets)

echo "Done."
