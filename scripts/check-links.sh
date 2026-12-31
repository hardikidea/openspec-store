#!/usr/bin/env bash
# Check relative markdown links, skipping fenced/inline code blocks (examples).
set -euo pipefail
BASE="${1:-openspec-store/skills}"
python3 - "$BASE" <<'PY'
import os, re, sys

base = sys.argv[1]
broken = []
checked = 0

for root, dirs, files in os.walk(base):
    dirs[:] = [d for d in dirs if not d.startswith('.')]
    for f in files:
        if not f.endswith('.md'):
            continue
        path = os.path.join(root, f)
        rel_dir = os.path.dirname(path)
        text = open(path, encoding='utf-8', errors='ignore').read()

        # Remove fenced code blocks (```...```)
        cleaned = re.sub(r'```[\s\S]*?```', '', text)
        # Remove inline code spans (`...`)
        cleaned = re.sub(r'`[^`]*`', '', cleaned)

        for m in re.finditer(r'\[([^\]]*)\]\(([^)]+)\)', cleaned):
            url = m.group(2)
            if url.startswith('#') or url.startswith('http') or url.startswith('/') or url.startswith('mailto:'):
                continue
            checked += 1
            # Strip anchor/fragment and query before checking file existence
            link_path = url.split("#", 1)[0].split("?", 1)[0]
            if not link_path:
                continue
            target = os.path.normpath(os.path.join(rel_dir, link_path))
            if not os.path.exists(target):
                broken.append((path, url, target))

print(f"Relative links checked (code blocks skipped): {checked}")
print(f"Broken relative links: {len(broken)}")
for b in broken:
    print(f"BROKEN: {b[0]} -> {b[1]} (resolved: {b[2]})")
sys.exit(1 if broken else 0)
PY
