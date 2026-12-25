#!/usr/bin/env bash
set -euo pipefail

SCRIPT_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

exec python3 -c '
import json, os, sys

script_repo_root = sys.argv[1]

try:
    payload = json.load(sys.stdin)
except Exception:
    print("{}")
    sys.exit(0)

if not isinstance(payload, dict):
    payload = {}

cwd = payload.get("cwd") or ""
candidates = []
if isinstance(cwd, str) and cwd:
    candidates.append(cwd)
candidates.append(script_repo_root)

repo_root = None
for base in candidates:
    cur = os.path.abspath(base)
    while True:
        if os.path.exists(os.path.join(cur, "AGENTS.md")):
            repo_root = cur
            break
        parent = os.path.dirname(cur)
        if parent == cur:
            break
        cur = parent
    if repo_root:
        break

if not repo_root:
    print(json.dumps({
        "injectSteps": [{
            "systemMessage": {
                "systemMessage": "Warning: AGENTS.md was not found from the current working directory. Verify repository root before proceeding."
            }
        }]
    }))
    sys.exit(0)

has_docs = os.path.exists(os.path.join(repo_root, "docs", "ai", "README.md"))
if has_docs:
    msg = (
        "LabOdc odc-server AI Engineering Governance Assistant active (AGENTS.md + docs/ai/). "
        "Operating mode: governance-only (read-only on application source code and tests; "
        "governance writes restricted to AGENTS.md, .agents/, docs/ai/, .github templates; "
        "isolated perf-tests/ requires explicit authorization). "
        "GitHub autonomous publishing allowed for deduplicated 10-field Issues, comments, "
        "COMMENT/REQUEST_CHANGES reviews, and labeled governance-only PRs; "
        "APPROVE, merge, release, and app-code pushes are prohibited."
    )
else:
    msg = (
        "LabOdc odc-server AGENTS.md active in governance-only mode, but docs/ai/README.md is missing. "
        "Check repository state before proceeding."
    )

print(json.dumps({
    "injectSteps": [{
        "systemMessage": {
            "systemMessage": msg
        }
    }]
}))
' "$SCRIPT_REPO_ROOT"
