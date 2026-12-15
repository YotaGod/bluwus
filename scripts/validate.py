#!/usr/bin/env python3
"""Validate bluwus skill files, table naming consistency, and template structure."""

from pathlib import Path
import re
import sys


ROOT = Path(__file__).resolve().parent.parent
SKILL_DIR = ROOT / "skills" / "bluwus"

REQUIRED_FILES = [
    SKILL_DIR / "SKILL.md",
    SKILL_DIR / "references" / "ddl-template.sql",
    SKILL_DIR / "references" / "workflow-template.yml",
    SKILL_DIR / "references" / "docs-template.md",
]


def check_required_files() -> list[str]:
    errors: list[str] = []
    for path in REQUIRED_FILES:
        if not path.is_file():
            errors.append(f"Missing required file: {path.relative_to(ROOT)}")
    return errors


def check_table_name_consistency() -> list[str]:
    errors: list[str] = []
    mixed_case_pattern = re.compile(r"(?!wakeup_sb)wakeup_sb", re.IGNORECASE)

    for path in REQUIRED_FILES:
        if not path.is_file():
            continue
        content = path.read_text(encoding="utf-8")
        if "wakeup_sb" not in content:
            errors.append(f"Missing 'wakeup_sb' in {path.relative_to(ROOT)}")
        for match in mixed_case_pattern.finditer(content):
            errors.append(
                f"Invalid casing '{match.group(0)}' in {path.relative_to(ROOT)} (must be lowercase 'wakeup_sb')"
            )
    return errors


def check_yaml_structure() -> list[str]:
    errors: list[str] = []
    yml_path = SKILL_DIR / "references" / "workflow-template.yml"
    if not yml_path.is_file():
        return errors

    content = yml_path.read_text(encoding="utf-8")
    if "\t" in content:
        errors.append("Tab character found in workflow-template.yml (YAML requires spaces)")

    for key in ("name: Wake Up Supabase", "on:", "permissions:", "concurrency:", "jobs:"):
        if key not in content:
            errors.append(f"Missing expected YAML key '{key}' in workflow-template.yml")
    return errors


def check_sql_structure() -> list[str]:
    errors: list[str] = []
    sql_path = SKILL_DIR / "references" / "ddl-template.sql"
    if not sql_path.is_file():
        return errors

    content = sql_path.read_text(encoding="utf-8").lower()
    for clause in (
        "create table if not exists wakeup_sb",
        "create index if not exists",
        "enable row level security",
    ):
        if clause not in content:
            errors.append(f"Missing expected SQL clause '{clause}' in ddl-template.sql")
    return errors


def main() -> int:
    all_errors: list[str] = []
    all_errors.extend(check_required_files())
    all_errors.extend(check_table_name_consistency())
    all_errors.extend(check_yaml_structure())
    all_errors.extend(check_sql_structure())

    if all_errors:
        print("Validation FAILED:")
        for err in all_errors:
            print(f"  - {err}")
        return 1

    print("Validation PASSED: all required files, wakeup_sb naming, YAML, and SQL checks succeeded.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
