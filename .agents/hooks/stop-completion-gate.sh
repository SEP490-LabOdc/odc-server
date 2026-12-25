#!/usr/bin/env bash
set -euo pipefail

SCRIPT_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

exec python3 -c '
import json, os, re, subprocess, sys

script_repo_root = sys.argv[1]

def allow():
    print(json.dumps({"decision": "allow"}))
    sys.exit(0)

try:
    payload = json.load(sys.stdin)
except Exception:
    allow()

if not isinstance(payload, dict):
    allow()

# Prevent infinite continuation loops
if payload.get("continuationActive"):
    allow()
if payload.get("terminationReason") and payload.get("terminationReason") != "NO_TOOL_CALL":
    allow()

# Resolve git repository toplevel safely from payload cwd first, then script location
candidates = []
payload_cwd = payload.get("cwd")
if isinstance(payload_cwd, str) and payload_cwd and os.path.isdir(payload_cwd):
    candidates.append(payload_cwd)
if script_repo_root and os.path.isdir(script_repo_root):
    candidates.append(script_repo_root)

repo_root = None
for cand in candidates:
    try:
        top = subprocess.run(
            ["git", "-C", cand, "rev-parse", "--show-toplevel"],
            capture_output=True, text=True, timeout=5, check=False,
        )
        if top.returncode == 0 and top.stdout.strip():
            repo_root = top.stdout.strip()
            break
    except Exception:
        continue

if not repo_root:
    allow()

try:
    res = subprocess.run(
        ["git", "-C", repo_root, "status", "--porcelain=v1", "-uall", "-z"],
        capture_output=True, text=True, timeout=5, check=False,
    )
except Exception:
    allow()

if res.returncode != 0 or not res.stdout:
    allow()

# Parse NUL-delimited status entries safely (handles untracked dirs, spaces, UTF-8, renames)
entries = res.stdout.split("\0")
paths = []
idx = 0
while idx < len(entries):
    rec = entries[idx]
    if len(rec) < 4:
        idx += 1
        continue
    xy = rec[:2]
    rel = rec[3:]
    paths.append(rel)
    if "R" in xy or "C" in xy:
        idx += 2
    else:
        idx += 1

GOV_PATH_RE = re.compile(
    r"^(?:AGENTS\.md|\.github/pull_request_template\.md|\.agents/(?:hooks\.json|(?:rules|skills|scripts|hooks)/.+)|docs/ai/.+|\.github/ISSUE_TEMPLATE/.+|perf-tests/.+)$"
)

sensitive_exact = {
    ".env", ".env.local", ".env.dev", ".env.prod", ".env.staging",
    "firebase-service-account.json", "acme.json",
}
sensitive_exts = (".pem", ".key", ".p12", ".jks", ".pfx")
binary_exts = (".jar", ".war", ".class", ".png", ".jpg", ".jpeg", ".gif", ".ico", ".pdf", ".zip", ".gz", ".tar")

# Build markers dynamically to avoid self-matching during static scans
secret_patterns = [
    ("private key block", "-----BEGIN " + "[A-Z0-9 ]*PRIVATE KEY(?: BLOCK)?-----"),
    ("AWS access/STS key ID", r"\b(?:AK" + r"IA|AS" + r"IA)" + r"[0-9A-Z]{16}\b"),
    ("GitHub token", r"\b(?:gh" + r"p|gh" + r"o|gh" + r"u|gh" + r"s|gh" + r"r)_" + r"[A-Za-z0-9]{36}\b"),
    ("GitHub fine-grained PAT", r"\bgithub_" + r"pat_" + r"[A-Za-z0-9_]{22,}\b"),
    ("Google API key", r"\bAI" + r"za" + r"[0-9A-Za-z\-_]{35}\b"),
    ("Slack token", r"\bxo" + r"x[baprs]-" + r"[A-Za-z0-9-]{10,}\b"),
    ("Stripe live/restricted key", r"\b(?:s" + r"k|r" + r"k)_li" + r"ve_" + r"[A-Za-z0-9]{16,}\b"),
    ("DB/Redis URI password", r"\b(?:postgres(?:ql)?|jdbc:postgresql|rediss?)://" + r"[^/\s:@$]+:(?!\$\{)[^/\s@$]{4,}@"),
]
# Omit standalone ======= to avoid false positives on Markdown Setext H1 headings
conflict_re = re.compile(r"^(<{7} |>{7} )", re.MULTILINE)

issues = []
for rel in paths:
    rel_norm = rel.replace("\\", "/").lstrip("./")
    if not GOV_PATH_RE.match(rel_norm):
        issues.append(f"{rel_norm}: non-governance/application file modified or created (prohibited by AI Engineering Governance Assistant)")
    full = os.path.join(repo_root, rel)
    if not os.path.isfile(full):
        continue
    base_lower = os.path.basename(rel).lower()
    if (
        base_lower in sensitive_exact
        or (base_lower.startswith(".env.") and base_lower != ".env.example")
        or base_lower.endswith(sensitive_exts)
    ):
        issues.append(f"{rel}: sensitive secret file modified or created")
        continue
    if rel.lower().endswith(binary_exts):
        continue
    try:
        if os.path.getsize(full) > 512_000:
            continue
        with open(full, "r", encoding="utf-8", errors="ignore") as f:
            txt = f.read()
    except Exception:
        continue
    if conflict_re.search(txt):
        issues.append(f"{rel}: merge conflict marker detected")
    for label, pat in secret_patterns:
        if re.search(pat, txt):
            issues.append(f"{rel}: potential secret ({label}) detected")

if issues:
    summary = "; ".join(issues[:5])
    if len(issues) > 5:
        summary += f" (+{len(issues) - 5} more)"
    print(json.dumps({
        "decision": "continue",
        "reason": f"Completion gate flagged unresolved issues in changed files: {summary}. Please resolve before finishing."
    }))
    sys.exit(0)

allow()
' "$SCRIPT_REPO_ROOT"
