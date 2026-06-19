#!/usr/bin/env bash
# PostToolUse hook: warns when a JS/TS/React file uses non-standard severity terms.
# CLAUDE.md defines: Critical | Major | Minor | Trivial
# Always exits 0 — never blocks.

PAYLOAD=$(cat)

FILE=$(echo "$PAYLOAD" | python3 -c "
import json, sys
d = json.load(sys.stdin)
print(d.get('tool_input', {}).get('file_path', ''))
" 2>/dev/null || true)

# Only check JS/TS/JSX/TSX files
[[ "$FILE" =~ \.(js|jsx|ts|tsx)$ ]] || exit 0
[[ -f "$FILE" ]]                      || exit 0

python3 - "$FILE" <<'PYEOF'
import sys, re

WRONG = ['high', 'medium', 'low', 'blocker', 'cosmetic']

# Match wrong terms only when they appear as quoted string values,
# e.g. "high", 'medium', `low` — avoids flagging highScore, lowPriority, etc.
PATTERN = re.compile(
    r'["`\'](' + '|'.join(WRONG) + r')["`\']',
    re.IGNORECASE
)

path = sys.argv[1]
with open(path) as f:
    lines = f.readlines()

violations = []
for i, line in enumerate(lines):
    stripped = line.lstrip()
    if stripped.startswith('//') or stripped.startswith('*'):
        continue
    matches = PATTERN.findall(line)
    if matches:
        violations.append((i + 1, line.rstrip(), sorted(set(m.lower() for m in matches))))

if violations:
    print(f"\n\033[33m⚠️  Severity enum warning: {path}\033[0m")
    print("   CLAUDE.md defines: Critical | Major | Minor | Trivial")
    for lineno, content, found in violations:
        print(f"   Line {lineno}: {content.strip()}")
        print(f"   Found       : {', '.join(found)}")
    print()

sys.exit(0)
PYEOF

exit 0
