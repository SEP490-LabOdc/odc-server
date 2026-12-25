#!/usr/bin/env bash
set -euo pipefail

exec python3 -c '
import json, re, sys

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

cmd = str(args.get("CommandLine") or "").strip()
if not cmd:
    emit("allow")

GIT_PFX = r"\bgit\b(?:\s+(?:-[a-zA-Z]|--[a-zA-Z0-9-]+)(?:[=\s]\S+)?)*\s+"

risky_patterns = [
    (GIT_PFX + r"push\b", "git push (no automatic pushing without explicit authorization)"),
    (GIT_PFX + r"reset\b[^\n;&|]*--hard\b", "git reset --hard (destructive working tree reset)"),
    (GIT_PFX + r"clean\b[^\n;&|]*(?:\s-[a-zA-Z]*f|\s--force\b)", "git clean -f/--force (deletes untracked files)"),
    (r"\brm\b[^\n;&|]*(?:\s-[a-zA-Z]*r|\s--recursive\b)", "recursive rm (destructive deletion)"),
    (r"(?:^|[;&|\n]\s*)(?:sudo\s+)?(?:/\S*/)?(?:ssh|scp)\s+", "ssh/scp (remote server access / deployment)"),
    (r"\bgh\s+(?:pr\s+(?:merge|create)|release\s+create)\b", "gh mutating PR/release command"),
    (r"\bgh\s+api\b[^\n;&|]*(?:(?:-X|--method)\s*(?:POST|PUT|PATCH|DELETE)\b|\s-[fF]\s)", "gh api write request"),
    (r"\bdocker\s+(?:push|system\s+prune|volume\s+rm)\b", "docker push/prune/volume rm (image publish or destructive cleanup)"),
    (r"\bdocker\s+compose\b[^\n;&|]*\bdown\b[^\n;&|]*(?:-v|--volumes)\b", "docker compose down -v (deletes volumes)"),
    (r"(?:^|[;&|\n]\s*)sudo\s+", "sudo (privilege escalation)"),
    (r"\b(?:curl|wget)\b[^\n|]*\|\s*(?:ba|z|da)?sh\b", "remote script piped to shell"),
    (r"(?:>>?|\b(?:tee|rm|mv|cp|chmod|sed\s+-i)\b)[^\n;&|]*(?:(?<![a-zA-Z0-9_.-])\.env(?!\.example\b)|firebase-service-account\.json|acme\.json|\.agents/hooks(?:\.json|/)|\.(?:pem|key|p12|jks|pfx)\b)", "shell mutation/deletion of protected secret or hook file"),
]

for pat, label in risky_patterns:
    if re.search(pat, cmd, flags=re.MULTILINE):
        emit("force_ask", f"Command matches guarded operation: {label}. Confirm explicitly before executing.")

emit("allow")
'
