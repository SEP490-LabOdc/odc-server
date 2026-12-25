#!/usr/bin/env bash
set -euo pipefail

SCRIPT_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

exec python3 -c '
import json, os, posixpath, re, sys

script_repo_root = os.path.realpath(sys.argv[1]).replace("\\", "/").rstrip("/")

def emit(decision, reason=None):
    out = {"decision": decision}
    if reason:
        out["reason"] = reason
    print(json.dumps(out))
    sys.exit(0)

try:
    payload = json.load(sys.stdin)
except Exception:
    emit("allow")

if not isinstance(payload, dict):
    emit("allow")

tool_call = payload.get("toolCall")
args = tool_call.get("args") if isinstance(tool_call, dict) else {}
if not isinstance(args, dict):
    args = {}

raw_target = (
    args.get("TargetFile")
    or args.get("AbsolutePath")
    or args.get("file_path")
    or args.get("path")
    or ""
)
target = str(raw_target).strip()

# Build normalized and realpath candidates to prevent traversal / symlink / trailing-slash bypasses
candidates = []
if target:
    norm = target.replace("\\", "/").rstrip("/")
    if norm:
        candidates.append(posixpath.normpath(norm))
    if os.path.exists(target):
        real = os.path.realpath(target).replace("\\", "/").rstrip("/")
        if real:
            real_norm = posixpath.normpath(real)
            if real_norm not in candidates:
                candidates.append(real_norm)

# 1. Hard deny sensitive secret files (allow .env.example) and .git internals
sensitive_exact = {
    ".env", ".env.local", ".env.dev", ".env.prod", ".env.staging",
    "firebase-service-account.json", "acme.json",
}
sensitive_exts = (".pem", ".key", ".p12", ".jks", ".pfx")

for cand in candidates:
    cand_lower = cand.lower()
    base_lower = os.path.basename(cand_lower)
    if re.search(r"(^|/)\.git(/|$)", cand_lower):
        emit("deny", f"Editing Git internal path \"{cand}\" is blocked by .agents/hooks/pre-edit-safety-guard.sh.")
    if (
        base_lower in sensitive_exact
        or (base_lower.startswith(".env.") and base_lower != ".env.example")
        or base_lower.endswith(sensitive_exts)
    ):
        emit("deny", f"Editing sensitive secret file \"{os.path.basename(cand)}\" is blocked by .agents/hooks/pre-edit-safety-guard.sh.")

# 2. Hard deny high-confidence secret literals in proposed content
content_parts = [
    str(args.get("CodeContent") or ""),
    str(args.get("ReplacementContent") or ""),
]
chunks = args.get("ReplacementChunks")
if isinstance(chunks, list):
    for chunk in chunks:
        if isinstance(chunk, dict):
            content_parts.append(str(chunk.get("ReplacementContent") or ""))
combined = "\n".join(content_parts)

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
display_base = os.path.basename(candidates[0]) if candidates else "target"
for label, pat in secret_patterns:
    if re.search(pat, combined):
        emit("deny", f"Blocked potential secret literal ({label}) in edit to \"{display_base}\". Use environment variables instead.")

# 3. Governance Write Allowlist Enforcement inside repository root
ALLOWED_GOV_RE = re.compile(
    r"^(?:AGENTS\.md|\.github/pull_request_template\.md|\.agents/(?:rules|skills|scripts)/.+|docs/ai/.+|\.github/ISSUE_TEMPLATE/.+)$"
)
GUARDED_HOOK_RE = re.compile(r"^(?:\.agents/hooks\.json|\.agents/hooks/.+)$")
GUARDED_PERF_RE = re.compile(r"^perf-tests/.+$")

repo_prefix = script_repo_root + "/"
repo_rels = []
for cand in candidates:
    if not cand.startswith("/"):
        repo_rels.append(cand.lstrip("./"))
    elif cand == script_repo_root:
        repo_rels.append("")
    elif cand.startswith(repo_prefix):
        repo_rels.append(cand[len(repo_prefix):])

# Deduplicate while preserving order
seen = set()
unique_rels = []
for rel in repo_rels:
    if rel not in seen:
        seen.add(rel)
        unique_rels.append(rel)

decision_rank = {"allow": 0, "force_ask": 1, "deny": 2}
final_decision = "allow"
final_reason = None

def tighten(decision, reason):
    global final_decision, final_reason
    if decision_rank[decision] > decision_rank[final_decision]:
        final_decision = decision
        final_reason = reason

for rel in unique_rels:
    if GUARDED_HOOK_RE.match(rel):
        tighten(
            "force_ask",
            f"Modifying Antigravity safety hook (\"{rel}\") requires explicit approval per AGENTS.md."
        )
    elif GUARDED_PERF_RE.match(rel):
        tighten(
            "force_ask",
            f"Creating/modifying isolated performance test artifact (\"{rel}\") requires explicit authorization and must not affect application behavior."
        )
    elif ALLOWED_GOV_RE.match(rel):
        continue
    else:
        tighten(
            "deny",
            f"Governance boundary violation: editing non-governance/application path \"{rel}\" is blocked by .agents/hooks/pre-edit-safety-guard.sh. AI MUST NOT modify application source code, tests, builds, schemas, or deployment configs."
        )

emit(final_decision, final_reason)
' "$SCRIPT_REPO_ROOT"
