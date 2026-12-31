#!/usr/bin/env python3
"""Validate the openspec-store Agent Skills catalog.

Adapted from https://github.com/seb1n/awesome-ai-agent-skills/blob/main/scripts/validate_skills.py
to match this repo's layout:
  - skills/import/<skill>/SKILL.md   locally maintained (strict writing-skills-excellence)
  - skills/<pack>/SKILL.md           upstream-synced at pinned SHA (runtime-safety only)

Usage:
  python3 openspec-store/scripts/validate_skills.py [--root PATH]

Exits non-zero only on failures in locally maintained skills/import/.
"""

from __future__ import annotations

import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAME_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
ACTIVATION_RE = re.compile(r"\b(?:use when|use this skill when|use for|use this skill for)\b", re.I)
LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
DESTRUCTIVE_RE = re.compile(
    r"\b(?:rm\s+-rf|git\s+reset\s+--hard|terraform\s+destroy|DROP\s+(?:TABLE|DATABASE))\b",
    re.I,
)
SAFEGUARD_RE = re.compile(r"\b(?:confirm|approval|authorized|rollback|validate)\b", re.I)


def parse_frontmatter(text: str) -> tuple[dict[str, str], str]:
    """Return (fields, body). Handles YAML block scalars (description: >- ...)."""
    match = re.match(r"\A---\s*\n(.*?)\n---\s*\n(.*)\Z", text, re.S)
    if not match:
        raise ValueError("missing YAML frontmatter delimited by ---")
    fm_text = match.group(1)
    body = match.group(2)
    fields: dict[str, str] = {}
    lines = fm_text.splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        m = re.match(r"^\s*([A-Za-z0-9_-]+):\s*(.*?)\s*$", line)
        if not m:
            i += 1
            continue
        key = m.group(1)
        value = m.group(2).strip()
        # Quoted scalar: key: "value"
        if len(value) >= 2 and value[0] == value[-1] and value[0] in {'"', "'"}:
            fields[key] = value[1:-1]
            i += 1
            continue
        # Block scalar: key: >-  (folded) or key: |-  (literal)
        if value in {'>-', '>', '|-', '|', '>-+', '>+', '|-+', '|+'}:
            collected: list[str] = []
            i += 1
            while i < len(lines):
                nxt = lines[i]
                stripped = nxt.strip()
                if stripped == '' or stripped == '---':
                    i += 1
                    continue
                # stop at a new top-level key (non-indented line containing ':')
                if stripped and not nxt[0].isspace() and ':' in stripped:
                    break
                collected.append(stripped)
                i += 1
            fields[key] = ' '.join(collected)
            continue
        fields[key] = value
        i += 1
    return fields, body


def without_fenced_code(markdown: str) -> str:
    kept: list[str] = []
    fence: str | None = None
    for line in markdown.splitlines():
        marker = line.lstrip()
        if fence is None and (marker.startswith("```") or marker.startswith("~~~")):
            fence = marker[:3]
            continue
        if fence is not None:
            if marker.startswith(fence):
                fence = None
            continue
        kept.append(line)
    return "\n".join(kept)


def validate_python_scripts(skill_dir: Path, errors: list[str]) -> None:
    for script in sorted((skill_dir / "scripts").glob("*.py")):
        try:
            compile(script.read_text(encoding="utf-8"), str(script), "exec")
        except (SyntaxError, UnicodeDecodeError) as exc:
            errors.append(f"{script.relative_to(ROOT)}: Python syntax/read error: {exc}")


def validate_local_links(path: Path, body: str, errors: list[str]) -> None:
    for target in LINK_RE.findall(without_fenced_code(body)):
        target = target.strip().strip("<>").split()[0]
        if not target or target.startswith(("http://", "https://", "mailto:", "#", "/")):
            continue
        clean = target.split("#", 1)[0].split("?", 1)[0]
        if not clean:
            continue
        resolved = (path.parent / clean).resolve()
        try:
            resolved.relative_to(ROOT)
        except ValueError:
            continue
        if not resolved.exists():
            errors.append(f"{path.relative_to(ROOT)}: broken local link {target!r}")


def validate_skill_strict(path: Path, errors: list[str], warnings: list[str]) -> None:
    """Full writing-skills-excellence validation for locally maintained skills."""
    rel = path.relative_to(ROOT)
    text = path.read_text(encoding="utf-8")
    fields, body = parse_frontmatter(text)
    name = fields.get("name")
    description = fields.get("description", "")
    skill_name = path.parent.name

    # name matches directory
    if not name:
        errors.append(f"{rel}: missing name")
    else:
        if not NAME_RE.fullmatch(name) or len(name) > 64:
            errors.append(f"{rel}: invalid skill name {name!r}")
        if name != skill_name:
            errors.append(f"{rel}: name {name!r} does not match directory {skill_name!r}")

    # description: Use when trigger (CSO discovery)
    if not description:
        errors.append(f"{rel}: missing description")
    else:
        if len(description) > 1024:
            errors.append(f"{rel}: description exceeds 1024 characters")
        if not ACTIVATION_RE.search(description):
            errors.append(f"{rel}: description must contain an explicit 'Use when' trigger")

    # license field (locally maintained skills should declare one)
    if not fields.get("license"):
        warnings.append(f"{rel}: locally maintained skill missing license field")

    # line budget
    line_count = len(text.splitlines())
    if line_count > 500:
        errors.append(f"{rel}: {line_count} lines exceeds the 500-line limit")

    # structure
    if not re.search(r"(?m)^# [^#]", body):
        errors.append(f"{rel}: missing H1 title")
    if not re.search(r"(?im)^## (?:workflow|procedure|process)\s*$", body):
        errors.append(f"{rel}: missing Workflow, Procedure, or Process section")
    if re.search(r"(?im)(?:^|\s)(?:TODO|TBD)\s*(?::|$)|\bREPLACE_ME\b", body):
        errors.append(f"{rel}: unresolved placeholder")

    # safety
    risky = DESTRUCTIVE_RE.search(body)
    if risky and not SAFEGUARD_RE.search(body):
        warnings.append(f"{rel}: destructive example lacks an obvious safeguard")

    validate_local_links(path, body, errors)
    validate_python_scripts(path.parent, errors)


def validate_skill_runtime(path: Path, errors: list[str], warnings: list[str]) -> None:
    """Upstream-synced packs: runtime-safety checks only (we don't edit these)."""
    rel = path.relative_to(ROOT)
    text = path.read_text(encoding="utf-8")
    risky = DESTRUCTIVE_RE.search(text)
    if risky and not SAFEGUARD_RE.search(text):
        warnings.append(f"{rel}: destructive example lacks an obvious safeguard")
    try:
        fields, body = parse_frontmatter(text)
    except ValueError:
        return  # not our skill to fix
    validate_local_links(path, body, errors)
    validate_python_scripts(path.parent, errors)


def main() -> int:
    errors: list[str] = []
    warnings: list[str] = []

    import_skills = sorted(ROOT.glob("skills/import/*/SKILL.md"))
    upstream_skills = sorted(
        p for p in ROOT.glob("skills/**/SKILL.md")
        if p.parent.parent.name != "import"
    )

    if not import_skills:
        errors.append("No skills/import/*/SKILL.md files found")

    # Locally maintained skills: full writing-skills-excellence validation.
    seen_names: dict[str, Path] = {}
    for path in import_skills:
        validate_skill_strict(path, errors, warnings)
        rel = path.relative_to(ROOT)
        try:
            fields, _ = parse_frontmatter(path.read_text(encoding="utf-8"))
        except ValueError:
            continue
        name = fields.get("name")
        if name:
            if name in seen_names:
                errors.append(f"{rel}: duplicate name also used by {seen_names[name].relative_to(ROOT)}")
            seen_names[name] = path

    # Cross-pack duplicate names (informational; upstream packs are pinned).
    all_names: dict[str, list[Path]] = {}
    for path in list(import_skills) + list(upstream_skills):
        try:
            fields, _ = parse_frontmatter(path.read_text(encoding="utf-8"))
        except ValueError:
            continue
        name = fields.get("name")
        if name:
            all_names.setdefault(name, []).append(path)
    for name, paths in sorted(all_names.items()):
        if len(paths) > 1:
            rels = ", ".join(str(p.relative_to(ROOT)) for p in paths)
            warnings.append(f"duplicate skill name {name!r} across: {rels}")

    # Upstream-synced packs: runtime-safety only.
    for path in upstream_skills:
        validate_skill_runtime(path, errors, warnings)

    for warning in warnings:
        print(f"WARNING: {warning}")
    for error in errors:
        print(f"ERROR: {error}")

    if errors:
        print(f"\nValidation failed: {len(errors)} error(s), {len(warnings)} warning(s).")
        return 1
    print(f"Validated {len(import_skills)} locally maintained skills in skills/import/ "
          f"(+ {len(upstream_skills)} upstream packs runtime-checked).")
    if warnings:
        print(f"Completed with {len(warnings)} warning(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
