#!/usr/bin/env bash
# SessionEnd hook: generates a structured QA summary of all work done this session.
# Sources: git status (uncommitted changes) + git log --since=midnight (today's commits).
# Always exits 0 — never blocks session completion.

PAYLOAD=$(cat)
PROJECT_ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel 2>/dev/null || pwd)"

python3 - "$PROJECT_ROOT" <<'PYEOF'
import sys, os, subprocess, json
from datetime import datetime

root = sys.argv[1]
now  = datetime.now().strftime('%Y-%m-%d %H:%M')

def run(cmd):
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, cwd=root)
        return r.stdout.strip()
    except Exception:
        return ''

# ── Collect changed files ────────────────────────────────────────────────────
# Uncommitted changes
unstaged  = run(['git', 'diff', '--name-only'])
staged    = run(['git', 'diff', '--cached', '--name-only'])
untracked = run(['git', 'ls-files', '--others', '--exclude-standard'])

# Today's commits
today_files = run([
    'git', 'log', '--since=midnight', '--name-only',
    '--pretty=format:', '--diff-filter=ACM',
])

changed = set()
for block in [unstaged, staged, untracked, today_files]:
    for line in block.splitlines():
        f = line.strip()
        if f:
            changed.add(f)

# ── Categorize ───────────────────────────────────────────────────────────────
test_manual   = [f for f in changed if 'tests/manual' in f]
test_bugs_dir = [f for f in changed if 'tests/bugs'   in f]
route_files   = [f for f in changed if 'server/routes' in f]
api_client    = [f for f in changed if 'client/src/api' in f]
pages         = [f for f in changed if f.endswith(('.jsx','.tsx')) and 'pages' in f]
hook_files    = [f for f in changed if '.claude/hooks' in f]
suite_related = [f for f in changed if 'suite' in f.lower() and f not in route_files]

# Today's commits log
commits_log = run([
    'git', 'log', '--since=midnight', '--oneline',
])
commits = [l.strip() for l in commits_log.splitlines() if l.strip()]

# ── DB snapshot ──────────────────────────────────────────────────────────────
db = {}
try:
    with open(os.path.join(root, 'server', 'db.json')) as f:
        db = json.load(f)
except Exception:
    pass

bug_count      = len(db.get('bugs', []))
test_case_count= len(db.get('testCases', []))
suite_count    = len(db.get('suites', []))
run_count      = len(db.get('testRunsV2', []))
open_bugs      = sum(1 for b in db.get('bugs', []) if b.get('status') == 'open')

# ── Risk assessment ──────────────────────────────────────────────────────────
risk_reasons = []
risk = 'LOW'

if route_files:
    risk_reasons.append(f'{len(route_files)} route file(s) modified — re-test affected endpoints')
    risk = 'MEDIUM'
if pages and not test_manual:
    risk_reasons.append('UI pages changed with no manual test updates')
    if risk == 'LOW':
        risk = 'MEDIUM'
if len(pages) > 3:
    risk_reasons.append(f'{len(pages)} UI components changed — broad regression risk')
    risk = 'HIGH'
if open_bugs > 3:
    risk_reasons.append(f'{open_bugs} open bugs in tracker')
    if risk == 'LOW':
        risk = 'MEDIUM'
if not risk_reasons:
    risk_reasons.append('no high-impact changes detected')

health = {'LOW': 'GOOD', 'MEDIUM': 'MEDIUM', 'HIGH': 'HIGH RISK'}[risk]
health_color = {'GOOD': '\033[32m', 'MEDIUM': '\033[33m', 'HIGH RISK': '\033[31m'}[health]
RESET = '\033[0m'
BOLD  = '\033[1m'
YEL   = '\033[33m'

# ── Print report ─────────────────────────────────────────────────────────────
W = 56
div = '─' * W

def section(title):
    print(f'\n{div}')
    print(f'  {BOLD}{title}{RESET}')
    print(div)

def item(label, value=None):
    if value:
        print(f'  • {label}: {value}')
    else:
        print(f'  • {label}')

print()
print(f'{BOLD}╔{"═"*W}╗{RESET}')
title = f'SESSION QA SUMMARY — {now}'
pad   = W - len(title) - 2
print(f'{BOLD}║  {title}{" "*pad}║{RESET}')
print(f'{BOLD}╚{"═"*W}╝{RESET}')

section('TEST WORK')
if test_manual:
    for f in test_manual: item(f'Test file touched', f)
else:
    item('No manual test files modified this session')
if suite_related:
    for f in suite_related: item('Suite file touched', f)
print(f'  DB snapshot : {test_case_count} test cases · {suite_count} suites · {run_count} runs')

section('BUG WORK')
if test_bugs_dir:
    for f in test_bugs_dir: item('Bug report file', f)
else:
    item('No bug report files modified this session')
print(f'  DB snapshot : {bug_count} total bugs · {open_bugs} open')

section('API / BACKEND CHANGES')
if route_files:
    for f in route_files: item('Route modified', f)
else:
    item('No route files modified')
if api_client:
    for f in api_client: item('API client modified', f)
elif not route_files:
    item('No API client files modified')

section('UI CHANGES')
if pages:
    for f in pages: item('Page component', f)
else:
    item('No page components modified')

section('QA HOOKS / VALIDATION')
if hook_files:
    for f in hook_files: item('Hook modified', f)
else:
    item('No hook files modified')

section('COMMITS THIS SESSION')
if commits:
    for c in commits: item(c)
else:
    item('No commits made today')

section('RISK SUMMARY')
print(f'  Risk level  : {YEL}{risk}{RESET}')
for r in risk_reasons:
    item(r)

section('OVERALL STATUS')
print(f'  QA Health   : {health_color}{BOLD}{health}{RESET}')
print(f'  Files in scope : {len(changed)}')
print(div)
print()

sys.exit(0)
PYEOF

exit 0
