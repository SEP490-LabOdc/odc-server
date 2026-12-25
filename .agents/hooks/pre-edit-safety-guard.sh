#!/usr/bin/env bash
set -euo pipefail

exec python3 -c '
import json, os, posixpath, re, sys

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

# 3. Require explicit forced confirmation for high-risk infra/deployment/parent build/hook files
ask_patterns = [
    (r"(^|/)docker/docker-compose(?:\.[^/]+)?\.ya?ml$", "Docker Compose configuration"),
    (r"(^|/)docker/traefik/", "Traefik reverse-proxy configuration"),
    (r"(^|/)\.github/workflows/", "GitHub Actions CI/CD workflow"),
    (r"(^|/)odc-parent/pom\.xml$", "Parent Maven POM (affects all 14 modules)"),
    (r"(^|/)dockerfile(?:\.[^/]+)?$", "Service Dockerfile"),
    (r"(^|/)\.agents/hooks\.json$", "Antigravity hooks configuration"),
    (r"(^|/)\.agents/hooks/", "Antigravity hook script"),
]
for cand in candidates:
    cand_lower = cand.lower()
    for pat, desc in ask_patterns:
        if re.search(pat, cand_lower):
            emit("force_ask", f"Modifying {desc} (\"{cand}\") requires explicit approval per AGENTS.md.")

emit("allow")
'
