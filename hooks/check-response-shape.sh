#!/usr/bin/env bash
# PostToolUse hook: warns when a server/routes/ file has res.json() calls
# that are missing the {success, data, error} envelope required by CLAUDE.md.
# Always exits 0 — never blocks the tool call.

PAYLOAD=$(cat)

FILE=$(echo "$PAYLOAD" | python3 -c "
import json, sys
d = json.load(sys.stdin)
print(d.get('tool_input', {}).get('file_path', ''))
" 2>/dev/null || true)

# Only check .js files under server/routes/
[[ "$FILE" == *"/server/routes/"* ]] || exit 0
[[ -f "$FILE" ]]                      || exit 0
[[ "$FILE" == *.js ]]                 || exit 0

python3 - "$FILE" <<'PYEOF'
import sys

path = sys.argv[1]
with open(path) as f:
    lines = f.readlines()

violations = []
for i, line in enumerate(lines):
    stripped = line.lstrip()
    if stripped.startswith('//') or stripped.startswith('*'):
        continue
    if 'res.json(' not in line and '.json({' not in line:
        continue
    # Scan a 6-line window for all three envelope keys
    window = ''.join(lines[i:i+6])
    missing = [k for k in ('success', 'data', 'error') if k not in window]
    if missing:
        violations.append((i + 1, line.rstrip(), missing))

if violations:
    print(f"\n\033[33m⚠️  Response shape warning: {path}\033[0m")
    for lineno, content, missing in violations:
        print(f"   Line {lineno}: {content.strip()}")
        print(f"   Missing keys : {', '.join(missing)}")
    print("   Expected     : { success: bool, data: ..., error: null | string }\n")

sys.exit(0)
PYEOF

exit 0
