#!/usr/bin/env bash
set -euo pipefail

SCRIPT_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

exec python3 -c '
import json, os, re, shlex, subprocess, sys

script_repo_root = os.path.realpath(sys.argv[1])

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

arg_cwd = str(args.get("Cwd") or "").strip()
effective_cwd = arg_cwd if (arg_cwd and os.path.isdir(arg_cwd)) else script_repo_root

GIT_PFX = r"\bgit\b(?:\s+(?:-[a-zA-Z]|--[a-zA-Z0-9-]+)(?:[=\s]\S+)?)*\s+"

GOV_PATH_RE = re.compile(
    r"^(?:AGENTS\.md|\.github/pull_request_template\.md|\.agents/(?:hooks\.json|(?:rules|skills|scripts|hooks)/.+)|docs/ai/.+|\.github/ISSUE_TEMPLATE/.+|perf-tests/.+)$"
)

def is_governance_path(rel):
    p = rel.replace("\\", "/").lstrip("./")
    return bool(GOV_PATH_RE.match(p))

def extract_git_cwd(command, fallback_cwd):
    m = re.search(r"\bgit\b\s+-C\s+(\"[^\"]+\"|\x27[^\x27]+\x27|\S+)", command)
    if m:
        val = m.group(1).strip("\"\x27")
        if os.path.isdir(val):
            return val
    return fallback_cwd

def run_git_lines(cwd, git_args):
    try:
        r = subprocess.run(
            ["git", "-C", cwd] + git_args,
            capture_output=True, text=True, timeout=5, check=False,
        )
        if r.returncode != 0:
            return None
        return [line.strip() for line in r.stdout.splitlines() if line.strip()]
    except Exception:
        return None

def check_paths_governance(paths, action_label):
    bad = [p for p in paths if not is_governance_path(p)]
    if bad:
        sample = ", ".join(bad[:6])
        if len(bad) > 6:
            sample += f" (+{len(bad) - 6} more)"
        emit("deny", f"Blocked {action_label}: contains non-governance/application paths: {sample}. AI MUST NOT commit, push, or open PRs with application changes.")

# --- Tier 1: Hard DENY patterns (never permitted) ---
deny_patterns = [
    (r"\bgh\s+pr\s+merge\b", "gh pr merge (AI must never merge pull requests)"),
    (r"\bgh\s+pr\s+review\b[^\n;&|]*(?:--approve\b|(?<!\S)-a(?!\S))", "gh pr review --approve (AI must never substitute for human approval; use --comment or --request-changes)"),
    (r"\bgh\s+release\s+(?:create|delete)\b", "gh release create/delete (AI must never create or delete releases)"),
    (r"\bgh\s+api\b[^\n;&|]*/pulls/\d+/merge\b", "gh api PR merge endpoint (AI must never merge pull requests)"),
    (r"\bgh\s+api\b[^\n;&|]*(?:\"event\"\s*:\s*\"APPROVE\"|\x27event\x27\s*:\s*\x27APPROVE\x27|event=APPROVE\b)", "gh api APPROVE review event (AI must never approve pull requests)"),
    (GIT_PFX + r"push\b[^\n;&|]*(?:--force(?:-with-lease)?\b|(?<!\S)-f(?!\S))", "git push --force (force pushing is prohibited)"),
    (GIT_PFX + r"push\b[^\n;&|]*\s(?:refs/heads/)?(?:main|master)\b(?::|\s|$|;|&|\|)", "git push to main/master (direct pushes to protected branches are prohibited)"),
    (r"\bdocker\s+push\b", "docker push (AI must never publish container images)"),
]

# Detect shell mutations targeting application code/configs or secret/hook files
APP_TARGET_RE = (
    r"(?:domain-services|infrastructure|shared|odc-parent|docker|\.github/workflows)/"
    r"|\.coderabbit\.yaml\b|src/main/|src/test/|\bpom\.xml\b|\bDockerfile\b"
    r"|(?<![a-zA-Z0-9_.-])\.env(?!\.example\b)|firebase-service-account\.json|acme\.json"
    r"|\.agents/hooks(?:\.json|/)|\.(?:pem|key|p12|jks|pfx)\b"
)
# Exclude benign stderr-to-stdout / /dev/null redirections
shell_clean = re.sub(r"\d*>&\d+|>>?\s*/dev/null", " ", cmd)
shell_mut_patterns = [
    (r"(?:>>?|\b(?:tee|rm|mv|cp|chmod|sed\s+-i|perl\s+-pi|patch)\b)[^\n;&|]*(?:" + APP_TARGET_RE + r")",
     "shell mutation/deletion targeting protected application, config, secret, or hook path"),
    (GIT_PFX + r"apply\b", "git apply (direct patch mutation of repository files is blocked; use governance docs or GitHub Issues)"),
]

for pat, label in deny_patterns + shell_mut_patterns:
    if re.search(pat, shell_clean, flags=re.MULTILINE):
        emit("deny", f"Command blocked by governance guard: {label}.")

# --- Tier 2: Dynamic Git/PR governance diff checks ---
git_cwd = extract_git_cwd(cmd, effective_cwd)

# 2a. git commit -> verify all staged files (and tracked modified files if -a/--all) are governance-only
if re.search(GIT_PFX + r"commit\b", cmd):
    staged = run_git_lines(git_cwd, ["diff", "--cached", "--name-only"])
    if staged is None:
        emit("force_ask", "Could not inspect staged files for git commit. Confirm manually that only governance files are staged.")
    paths_to_check = list(staged)
    if re.search(GIT_PFX + r"commit\b[^\n;&|]*(?:--all\b|(?<!\S)-[a-zA-Z]*a[a-zA-Z]*(?!\S))", cmd):
        unstaged = run_git_lines(git_cwd, ["diff", "--name-only"])
        if unstaged:
            paths_to_check.extend(unstaged)
    if paths_to_check:
        check_paths_governance(sorted(set(paths_to_check)), "git commit")

# 2b. git push -> block main/master and verify diff against origin/main is governance-only
if re.search(GIT_PFX + r"push\b", cmd):
    branches = run_git_lines(git_cwd, ["rev-parse", "--abbrev-ref", "HEAD"])
    branch = branches[0] if branches else ""
    if branch in ("main", "master"):
        emit("deny", f"Blocked git push: current branch is protected branch \"{branch}\".")
    diff_files = run_git_lines(git_cwd, ["diff", "--name-only", "origin/main...HEAD"])
    if diff_files is not None:
        if diff_files:
            check_paths_governance(diff_files, "git push")
    else:
        head_files = run_git_lines(git_cwd, ["diff-tree", "--no-commit-id", "--name-only", "-r", "HEAD"])
        if head_files is None:
            emit("force_ask", "Could not verify git push diff against origin/main. Confirm manually that only governance files are pushed.")
        if head_files:
            check_paths_governance(head_files, "git push")
            emit("force_ask", "origin/main ref unavailable; HEAD contains governance-only files. Confirm push explicitly.")

# 2c. gh pr create -> block main/master and verify diff against origin/main is governance-only
if re.search(r"\bgh\s+pr\s+create\b", cmd):
    branches = run_git_lines(git_cwd, ["rev-parse", "--abbrev-ref", "HEAD"])
    branch = branches[0] if branches else ""
    if branch in ("main", "master"):
        emit("deny", f"Blocked gh pr create: cannot open PR from protected branch \"{branch}\".")
    diff_files = run_git_lines(git_cwd, ["diff", "--name-only", "origin/main...HEAD"])
    if diff_files is None:
        emit("force_ask", "Could not verify PR diff against origin/main. Confirm manually that PR contains governance-only files.")
    check_paths_governance(diff_files, "gh pr create")

# --- Tier 3: Guarded operations (force_ask) ---
ask_patterns = [
    (GIT_PFX + r"reset\b[^\n;&|]*--hard\b", "git reset --hard (destructive working tree reset)"),
    (GIT_PFX + r"clean\b[^\n;&|]*(?:\s-[a-zA-Z]*f|\s--force\b)", "git clean -f/--force (deletes untracked files)"),
    (r"\brm\b[^\n;&|]*(?:\s-[a-zA-Z]*r|\s--recursive\b)", "recursive rm (destructive deletion)"),
    (r"(?:^|[;&|\n]\s*)(?:sudo\s+)?(?:/\S*/)?(?:ssh|scp)\s+", "ssh/scp (remote server access / deployment)"),
    (r"\bgh\s+api\b[^\n;&|]*(?:(?:-X|--method)\s*(?:POST|PUT|PATCH|DELETE)\b|\s-[fF]\s)", "gh api write request"),
    (r"\bdocker\s+(?:system\s+prune|volume\s+rm)\b", "docker prune/volume rm (destructive cleanup)"),
    (r"\bdocker\s+compose\b[^\n;&|]*\bdown\b[^\n;&|]*(?:-v|--volumes)\b", "docker compose down -v (deletes volumes)"),
    (r"(?:^|[;&|\n]\s*)sudo\s+", "sudo (privilege escalation)"),
    (r"\b(?:curl|wget)\b[^\n|]*\|\s*(?:ba|z|da)?sh\b", "remote script piped to shell"),
    # Performance / load / stress test execution gate (requires Safety Assessment confirmation)
    (r"(?:^|[;&|\n]\s*)(?:k6\s+run|jmeter\b|gatling\b|locust\b|wrk\b|ab\s+-)", "performance/load test execution (confirm non-prod Safety Assessment first)"),
]

for pat, label in ask_patterns:
    if re.search(pat, cmd, flags=re.MULTILINE):
        emit("force_ask", f"Command matches guarded operation: {label}. Confirm explicitly before executing.")

emit("allow")
' "$SCRIPT_REPO_ROOT"
