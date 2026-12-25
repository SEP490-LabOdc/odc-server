#!/usr/bin/env bash
set -euo pipefail

# Lightweight secret & conflict-marker scanner for odc-server.
# Prints ONLY file path, line number, and rule name (NEVER matched values).
# Usage:
#   ./.agents/scripts/secret-scan.sh [path ...]
#   ./.agents/scripts/secret-scan.sh --changed

SCRIPT_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

python3 - "$SCRIPT_REPO_ROOT" "$@" <<'PY'
import os
import re
import subprocess
import sys

script_repo_root = sys.argv[1]
args = sys.argv[2:]

if "--changed" in args and len(args) > 1:
    print("Usage error: --changed cannot be combined with explicit paths.", file=sys.stderr)
    sys.exit(2)

# Resolve git repo root from caller CWD first, falling back to script location
repo_root = None
for cand in (os.getcwd(), script_repo_root):
    res = subprocess.run(
        ["git", "-C", cand, "rev-parse", "--show-toplevel"],
        capture_output=True, text=True, check=False
    )
    if res.returncode == 0 and res.stdout.strip():
        repo_root = res.stdout.strip()
        break

if not repo_root:
    print("ERROR: Could not determine git repository root.", file=sys.stderr)
    sys.exit(2)

# Build markers dynamically to avoid self-matching during static scans
patterns = [
    ("private-key-block", re.compile("-----BEGIN " + "[A-Z0-9 ]*PRIVATE KEY(?: BLOCK)?-----")),
    ("aws-access-or-sts-key", re.compile(r"\b(?:AK" + r"IA|AS" + r"IA)" + r"[0-9A-Z]{16}\b")),
    ("github-token", re.compile(r"\b(?:gh" + r"p|gh" + r"o|gh" + r"u|gh" + r"s|gh" + r"r)_" + r"[A-Za-z0-9]{36}\b")),
    ("github-fine-grained-pat", re.compile(r"\bgithub_" + r"pat_" + r"[A-Za-z0-9_]{22,}\b")),
    ("google-api-key", re.compile(r"\bAI" + r"za" + r"[0-9A-Za-z\-_]{35}\b")),
    ("slack-token", re.compile(r"\bxo" + r"x[baprs]-" + r"[A-Za-z0-9-]{10,}\b")),
    ("stripe-live-key", re.compile(r"\b(?:s" + r"k|r" + r"k)_li" + r"ve_" + r"[A-Za-z0-9]{16,}\b")),
    ("db-uri-password", re.compile(r"\b(?:postgres(?:ql)?|jdbc:postgresql|rediss?)://" + r"[^/\s:@$]+:(?!\$\{)[^/\s@$]{4,}@")),
    ("merge-conflict-marker", re.compile(r"^(<{7} |>{7} )")),
]

binary_exts = (".jar", ".war", ".class", ".png", ".jpg", ".jpeg", ".gif", ".ico", ".pdf", ".zip", ".gz", ".tar")
skip_dirs = {".git", "target", "node_modules"}

def walk_dir(root_dir):
    found = []
    for dp, dirnames, fns in os.walk(root_dir):
        dirnames[:] = [d for d in dirnames if d not in skip_dirs]
        for fn in fns:
            found.append(os.path.join(dp, fn))
    return found

def gather_files():
    if not args or args == ["--changed"]:
        res = subprocess.run(
            ["git", "-C", repo_root, "status", "--porcelain=v1", "-uall", "-z"],
            capture_output=True, text=True, check=False
        )
        if res.returncode != 0:
            print("ERROR: git status failed.", file=sys.stderr)
            sys.exit(2)
        out = []
        entries = res.stdout.split("\0")
        idx = 0
        while idx < len(entries):
            rec = entries[idx]
            if len(rec) < 4:
                idx += 1
                continue
            xy = rec[:2]
            rel = rec[3:]
            full = os.path.join(repo_root, rel)
            if os.path.isfile(full):
                out.append(full)
            idx += 2 if ("R" in xy or "C" in xy) else 1
        return sorted(set(out))

    out = []
    missing = []
    for p in args:
        if os.path.isabs(p):
            full = p
        elif os.path.exists(os.path.join(os.getcwd(), p)):
            full = os.path.join(os.getcwd(), p)
        else:
            full = os.path.join(repo_root, p)
        if not os.path.exists(full):
            missing.append(p)
        elif os.path.isdir(full):
            out.extend(walk_dir(full))
        elif os.path.isfile(full):
            out.append(full)
    if missing:
        for m in missing:
            print(f"ERROR: path not found: {m}", file=sys.stderr)
        sys.exit(2)
    return sorted(set(out))

findings = 0
scanned = 0
for full in gather_files():
    rel = os.path.relpath(full, repo_root)
    rel_norm = rel.replace("\\", "/")
    if rel_norm.startswith(".git/") or rel_norm.lower().endswith(binary_exts):
        continue
    try:
        if os.path.getsize(full) > 2_000_000:
            continue
        with open(full, "r", encoding="utf-8", errors="ignore") as f:
            lines = f.readlines()
    except Exception:
        continue
    scanned += 1
    for i, line in enumerate(lines, start=1):
        for name, rx in patterns:
            if rx.search(line):
                print(f"FINDING {rel_norm}:{i} rule={name}")
                findings += 1

print(f"secret-scan: scanned={scanned} findings={findings}")
sys.exit(1 if findings > 0 else 0)
PY
