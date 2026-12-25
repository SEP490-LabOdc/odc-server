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
        "LabOdc odc-server AI governance active (AGENTS.md + docs/ai/). "
        "Use progressive context loading: check docs/ai/architecture/PROJECT_OVERVIEW.md "
        "and docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md before inspecting code, "
        "and activate only matching skills in .agents/skills/."
    )
else:
    msg = (
        "LabOdc odc-server AGENTS.md active, but docs/ai/README.md is missing. "
        "Check repository state before making architectural assumptions."
    )

print(json.dumps({
    "injectSteps": [{
        "systemMessage": {
            "systemMessage": msg
        }
    }]
}))
' "$SCRIPT_REPO_ROOT"
