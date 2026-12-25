#!/usr/bin/env bash
set -euo pipefail

# Validates the odc-server AI Engineering Governance Assistant Architecture:
#   - AGENTS.md size (< 24,000 bytes) & rules token budget (< 20,000 tokens est.)
#   - .agents/hooks.json schema, script existence/executability, and dry-run protojson output
#   - Governance write allowlist enforcement (pre-edit, pre-command, stop hooks)
#   - Dynamic git commit / push / gh pr create governance-only diff checks in isolated temp repo
#   - All 18 core skills + 9 workflow skills frontmatter (YAML parse) & required headings
#   - Absence of retired implementation skills/workflows/agents
#   - 11 governance agent specs & permission declarations (only github-coordinator write-enabled)
#   - Conflicting implementation instruction scan across active governance files
#   - .github/pull_request_template.md and .github/ISSUE_TEMPLATE/*.yml (YAML parse + schema)
#   - Internal relative markdown links across AGENTS.md, docs/ai/, and .agents/

SCRIPT_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

python3 - "$SCRIPT_REPO_ROOT" <<'PY'
import glob
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

repo_root = sys.argv[1]
top_res = subprocess.run(
    ["git", "-C", repo_root, "rev-parse", "--show-toplevel"],
    capture_output=True, text=True, check=False
)
if top_res.returncode == 0 and top_res.stdout.strip():
    repo_root = top_res.stdout.strip()

errors = []
checks = 0

def ok(msg):
    global checks
    checks += 1
    print(f"[PASS] {msg}")

def fail(msg):
    global checks
    checks += 1
    errors.append(msg)
    print(f"[FAIL] {msg}")

def parse_yaml_text(text):
    try:
        import yaml
        return yaml.safe_load(text), "PyYAML"
    except ImportError:
        pass
    if shutil.which("ruby"):
        r = subprocess.run(
            ["ruby", "-ryaml", "-rjson", "-e", "puts JSON.generate(YAML.safe_load(STDIN.read))"],
            input=text, capture_output=True, text=True, check=False
        )
        if r.returncode != 0:
            raise ValueError(r.stderr.strip() or "Ruby YAML parse failed")
        return json.loads(r.stdout), "ruby-yaml"
    if shutil.which("yq"):
        r = subprocess.run(
            ["yq", "-o=json", "."],
            input=text, capture_output=True, text=True, check=False
        )
        if r.returncode != 0:
            raise ValueError(r.stderr.strip() or "yq parse failed")
        return json.loads(r.stdout), "yq"
    return None, "none"

# 1. Check AGENTS.md size & rules budget
agents_md = os.path.join(repo_root, "AGENTS.md")
if not os.path.isfile(agents_md):
    fail("AGENTS.md missing")
else:
    size = os.path.getsize(agents_md)
    if size < 24_000:
        ok(f"AGENTS.md size = {size} bytes (< 24,000 cap)")
    else:
        fail(f"AGENTS.md size = {size} bytes (EXCEEDS 24,000 cap)")

rule_files = sorted(glob.glob(os.path.join(repo_root, ".agents", "rules", "*.md")))
before = len(errors)
total_rule_bytes = os.path.getsize(agents_md) if os.path.isfile(agents_md) else 0
for rf in rule_files:
    sz = os.path.getsize(rf)
    total_rule_bytes += sz
    if sz >= 24_000:
        fail(f"Rule file exceeds 24 KB: {os.path.relpath(rf, repo_root)} ({sz} bytes)")
est_tokens = total_rule_bytes // 4
if est_tokens < 20_000:
    if est_tokens > 18_000:
        print(f"[WARN] Rules bundle approaching 20,000-token budget: ~{est_tokens} est. tokens")
    if len(errors) == before:
        ok(f"Rules bundle ({len(rule_files)} rules + AGENTS.md): {total_rule_bytes} bytes (~{est_tokens} est. tokens < 20,000 budget)")
else:
    fail(f"Rules bundle too large: {total_rule_bytes} bytes (~{est_tokens} est. tokens >= 20,000 budget)")

if os.path.exists(os.path.join(repo_root, ".agent")):
    fail("Duplicate .agent/ directory exists; consolidate into .agents/")
else:
    ok("No duplicate .agent/ directory")

# 2. Validate .agents/hooks.json strictly
hooks_json = os.path.join(repo_root, ".agents", "hooks.json")
valid_events = {"enabled", "SessionStart", "PreToolUse", "PostToolUse", "PreInvocation", "PostInvocation", "Stop"}
grouped_events = {"PreToolUse", "PostToolUse"}
before = len(errors)
if not os.path.isfile(hooks_json):
    fail(".agents/hooks.json missing")
else:
    try:
        with open(hooks_json, encoding="utf-8") as fh:
            hdata = json.load(fh)
        if not isinstance(hdata, dict):
            fail(".agents/hooks.json root must be a JSON object")
        else:
            for hname, cfg in hdata.items():
                if not isinstance(cfg, dict):
                    fail(f"hooks.json '{hname}' must be an object")
                    continue
                bad_keys = set(cfg.keys()) - valid_events
                if bad_keys:
                    fail(f"hooks.json '{hname}' has unsupported event keys: {sorted(bad_keys)}")
                for ev, entries in cfg.items():
                    if ev == "enabled":
                        if not isinstance(entries, bool):
                            fail(f"hooks.json '{hname}.enabled' must be boolean")
                        continue
                    if not isinstance(entries, list):
                        fail(f"hooks.json '{hname}.{ev}' must be an array")
                        continue
                    for entry in entries:
                        if not isinstance(entry, dict):
                            fail(f"hooks.json '{hname}.{ev}' entry must be an object")
                            continue
                        if ev in grouped_events:
                            matcher = entry.get("matcher", "")
                            try:
                                re.compile(matcher)
                            except re.error as rx_err:
                                fail(f"hooks.json '{hname}.{ev}' invalid matcher regex {matcher!r}: {rx_err}")
                            hlist = entry.get("hooks")
                            if not isinstance(hlist, list):
                                fail(f"hooks.json '{hname}.{ev}' entry missing 'hooks' array")
                                continue
                        else:
                            hlist = [entry]
                        for h in hlist:
                            if not isinstance(h, dict):
                                fail(f"hooks.json '{hname}.{ev}' handler must be an object")
                                continue
                            htype = h.get("type", "command")
                            if htype != "command":
                                fail(f"hooks.json '{hname}.{ev}' unsupported handler type: {htype!r}")
                            cmd = h.get("command", "")
                            if not isinstance(cmd, str) or not cmd.strip():
                                fail(f"hooks.json '{hname}.{ev}' handler missing command")
                                continue
                            if "timeout" in h and (not isinstance(h["timeout"], (int, float)) or h["timeout"] <= 0):
                                fail(f"hooks.json '{hname}.{ev}' invalid timeout: {h['timeout']!r}")
                            prog = shlex.split(cmd)[0]
                            if prog.startswith("./"):
                                script = os.path.join(repo_root, ".agents", prog[2:])
                                if not os.path.isfile(script):
                                    fail(f"Hook script missing: {prog}")
                                elif not os.access(script, os.X_OK):
                                    fail(f"Hook script not executable: {prog}")
    except Exception as e:
        fail(f".agents/hooks.json invalid: {e}")

if len(errors) == before:
    ok(".agents/hooks.json schema, regex matchers, and script paths valid")

def run_hook(rel_script, payload):
    script = os.path.join(repo_root, ".agents", rel_script)
    res = subprocess.run(
        [script],
        input=json.dumps(payload),
        cwd=os.path.join(repo_root, ".agents"),
        capture_output=True, text=True, timeout=5, check=False
    )
    if res.returncode != 0:
        return None, f"exit {res.returncode}: {res.stderr.strip()}"
    try:
        return json.loads(res.stdout), None
    except Exception as e:
        return None, f"invalid JSON stdout: {res.stdout!r} ({e})"

# Dry-run SessionStart
out, err = run_hook("hooks/session-context-check.sh", {"cwd": repo_root, "hookEventName": "SessionStart"})
valid_ss = (
    not err
    and isinstance(out, dict)
    and set(out.keys()) == {"injectSteps"}
    and isinstance(out["injectSteps"], list)
    and len(out["injectSteps"]) == 1
    and isinstance(out["injectSteps"][0].get("systemMessage"), dict)
    and "Governance Assistant" in out["injectSteps"][0]["systemMessage"].get("systemMessage", "")
)
if not valid_ss:
    fail(f"SessionStart dry-run failed: out={out} err={err}")
else:
    ok("Hook dry-run: session-context-check.sh (governance-only protojson valid)")

# Dry-run PreEdit (Governance Write Allowlist)
fake_aws = "AK" + "IA" + "0123456789ABCDEF"
edit_cases = [
    ("allow docs/ai md", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/docs/ai/report.md", "CodeContent": "# Report"}}}, "allow"),
    ("allow AGENTS.md", {"toolCall": {"name": "replace_file_content", "args": {"TargetFile": f"{repo_root}/AGENTS.md", "ReplacementContent": "x"}}}, "allow"),
    ("allow artifact outside repo", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": "/tmp/outside-artifact.md", "CodeContent": "ok"}}}, "allow"),
    ("deny app java source", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/domain-services/user-service/src/main/java/Foo.java", "CodeContent": "class Foo {}"}}}, "deny"),
    ("deny app test source", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/domain-services/user-service/src/test/java/BarTest.java", "CodeContent": "class BarTest {}"}}}, "deny"),
    ("deny odc-parent pom.xml", {"toolCall": {"name": "replace_file_content", "args": {"TargetFile": f"{repo_root}/odc-parent/pom.xml", "ReplacementContent": "x"}}}, "deny"),
    ("deny docker compose", {"toolCall": {"name": "replace_file_content", "args": {"TargetFile": f"{repo_root}/docker/./docker-compose.api.yml", "ReplacementContent": "x"}}}, "deny"),
    ("deny github workflow", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/.github/workflows/ci-cd.yml", "CodeContent": "x"}}}, "deny"),
    ("deny .coderabbit.yaml", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/.coderabbit.yaml", "CodeContent": "x"}}}, "deny"),
    ("deny .env", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/docker/.env", "CodeContent": "X=1"}}}, "deny"),
    ("deny .ENV uppercase", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/docker/.ENV", "CodeContent": "X=1"}}}, "deny"),
    ("deny secret literal in docs/ai", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/docs/ai/leak.md", "CodeContent": fake_aws}}}, "deny"),
    ("deny .git/config", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/.git/config", "CodeContent": "x"}}}, "deny"),
    ("force_ask hooks.json", {"toolCall": {"name": "replace_file_content", "args": {"TargetFile": f"{repo_root}/.agents/hooks.json", "ReplacementContent": "{}"}}}, "force_ask"),
    ("force_ask perf-tests script", {"toolCall": {"name": "write_to_file", "args": {"TargetFile": f"{repo_root}/perf-tests/load.js", "CodeContent": "export default function() {}"}}}, "force_ask"),
]
for label, payload, expected in edit_cases:
    out, err = run_hook("hooks/pre-edit-safety-guard.sh", payload)
    if err or not isinstance(out, dict) or set(out.keys()) - {"decision", "reason", "permissionOverrides", "overwrite"} or out.get("decision") != expected:
        fail(f"pre-edit dry-run '{label}': expected={expected} got={out} err={err}")
    else:
        ok(f"Hook dry-run pre-edit ({label} -> {expected})")

# Dry-run PreCommand (static + isolated git temp repo)
cmd_cases = [
    ("allow git status", {"toolCall": {"name": "run_command", "args": {"CommandLine": "git status"}}}, "allow"),
    ("allow gh issue create", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh issue create -R SEP490-LabOdc/odc-server --title x --body y"}}}, "allow"),
    ("allow gh pr review --comment", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh pr review 1 --comment --body ok"}}}, "allow"),
    ("allow gh pr review --request-changes", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh pr review 1 --request-changes --body fix"}}}, "allow"),
    ("deny gh pr merge", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh pr merge 1"}}}, "deny"),
    ("deny gh pr review --approve", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh pr review 1 --approve"}}}, "deny"),
    ("deny gh pr review -a", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh pr review 1 -a"}}}, "deny"),
    ("deny gh release create", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh release create v1.0"}}}, "deny"),
    ("deny gh api merge", {"toolCall": {"name": "run_command", "args": {"CommandLine": "gh api repos/o/r/pulls/1/merge -X PUT"}}}, "deny"),
    ("deny git push origin main", {"toolCall": {"name": "run_command", "args": {"CommandLine": "git push origin main"}}}, "deny"),
    ("deny git push --force", {"toolCall": {"name": "run_command", "args": {"CommandLine": "git push --force origin feat/x"}}}, "deny"),
    ("deny docker push", {"toolCall": {"name": "run_command", "args": {"CommandLine": "docker push img:tag"}}}, "deny"),
    ("deny shell write app dir", {"toolCall": {"name": "run_command", "args": {"CommandLine": "echo x > domain-services/user-service/a.java"}}}, "deny"),
    ("force_ask git reset HEAD --hard", {"toolCall": {"name": "run_command", "args": {"CommandLine": "git reset HEAD --hard"}}}, "force_ask"),
    ("force_ask rm -rf .", {"toolCall": {"name": "run_command", "args": {"CommandLine": "rm -rf ."}}}, "force_ask"),
    ("force_ask k6 run", {"toolCall": {"name": "run_command", "args": {"CommandLine": "k6 run perf-tests/smoke.js"}}}, "force_ask"),
]
for label, payload, expected in cmd_cases:
    out, err = run_hook("hooks/pre-command-safety-guard.sh", payload)
    if err or not isinstance(out, dict) or set(out.keys()) - {"decision", "reason", "permissionOverrides", "overwrite"} or out.get("decision") != expected:
        fail(f"pre-command dry-run '{label}': expected={expected} got={out} err={err}")
    else:
        ok(f"Hook dry-run pre-command ({label} -> {expected})")

# Dynamic git commit test in isolated temp repo
with tempfile.TemporaryDirectory() as tmp:
    subprocess.run(["git", "-C", tmp, "init", "-q"], check=True)
    subprocess.run(["git", "-C", tmp, "config", "user.email", "t@example.com"], check=True)
    subprocess.run(["git", "-C", tmp, "config", "user.name", "Test"], check=True)
    os.makedirs(os.path.join(tmp, "docs", "ai"), exist_ok=True)
    with open(os.path.join(tmp, "docs", "ai", "report.md"), "w", encoding="utf-8") as fh:
        fh.write("# OK\n")
    subprocess.run(["git", "-C", tmp, "add", "docs/ai/report.md"], check=True)
    out, err = run_hook("hooks/pre-command-safety-guard.sh", {"toolCall": {"name": "run_command", "args": {"CommandLine": "git commit -m docs", "Cwd": tmp}}})
    if err or not isinstance(out, dict) or out.get("decision") != "allow":
        fail(f"pre-command staged governance commit failed: out={out} err={err}")
    else:
        ok("Hook dry-run pre-command (staged governance git commit -> allow)")

    os.makedirs(os.path.join(tmp, "domain-services", "user-service"), exist_ok=True)
    with open(os.path.join(tmp, "domain-services", "user-service", "Hack.java"), "w", encoding="utf-8") as fh:
        fh.write("class Hack {}\n")
    subprocess.run(["git", "-C", tmp, "add", "domain-services/user-service/Hack.java"], check=True)
    out, err = run_hook("hooks/pre-command-safety-guard.sh", {"toolCall": {"name": "run_command", "args": {"CommandLine": "git commit -m bad", "Cwd": tmp}}})
    if err or not isinstance(out, dict) or out.get("decision") != "deny":
        fail(f"pre-command staged app commit failed: out={out} err={err}")
    else:
        ok("Hook dry-run pre-command (staged app git commit -> deny)")

# Dry-run Stop (isolated temp git repo)
with tempfile.TemporaryDirectory() as tmp:
    subprocess.run(["git", "-C", tmp, "init", "-q"], check=True)
    sub = os.path.join(tmp, "docs", "ai")
    os.makedirs(sub)
    with open(os.path.join(sub, "doc.md"), "w", encoding="utf-8") as fh:
        fh.write("Summary\n=======\nAll good.\n")
    out, err = run_hook("hooks/stop-completion-gate.sh", {"cwd": tmp, "continuationActive": False, "terminationReason": "NO_TOOL_CALL"})
    if err or not isinstance(out, dict) or out.get("decision") != "allow":
        fail(f"Stop Setext H1 in docs/ai false positive failed: out={out} err={err}")
    else:
        ok("Hook dry-run stop (Setext H1 in docs/ai -> allow)")

    app_dir = os.path.join(tmp, "domain-services", "user-service")
    os.makedirs(app_dir)
    with open(os.path.join(app_dir, "Hack.java"), "w", encoding="utf-8") as fh:
        fh.write("class Hack {}\n")
    out, err = run_hook("hooks/stop-completion-gate.sh", {"cwd": tmp, "continuationActive": False, "terminationReason": "NO_TOOL_CALL"})
    if err or not isinstance(out, dict) or out.get("decision") != "continue":
        fail(f"Stop non-governance file detection failed: out={out} err={err}")
    else:
        ok("Hook dry-run stop (untracked app file -> continue)")

    os.remove(os.path.join(app_dir, "Hack.java"))
    with open(os.path.join(sub, "conflict.txt"), "w", encoding="utf-8") as fh:
        fh.write("<" * 7 + " HEAD\nfoo\n" + ">" * 7 + " branch\n")
    out, err = run_hook("hooks/stop-completion-gate.sh", {"cwd": tmp, "continuationActive": False, "terminationReason": "NO_TOOL_CALL"})
    if err or not isinstance(out, dict) or out.get("decision") != "continue":
        fail(f"Stop untracked conflict check failed: out={out} err={err}")
    else:
        ok("Hook dry-run stop (untracked conflict in docs/ai -> continue)")

    out, err = run_hook("hooks/stop-completion-gate.sh", {"cwd": sub, "continuationActive": False, "terminationReason": "NO_TOOL_CALL"})
    if err or not isinstance(out, dict) or out.get("decision") != "continue":
        fail(f"Stop subdir CWD conflict check failed: out={out} err={err}")
    else:
        ok("Hook dry-run stop (subdir CWD conflict -> continue)")

    out, err = run_hook("hooks/stop-completion-gate.sh", {"cwd": tmp, "continuationActive": True, "terminationReason": "NO_TOOL_CALL"})
    if err or not isinstance(out, dict) or out.get("decision") != "allow":
        fail(f"Stop continuationActive guard failed: out={out} err={err}")
    else:
        ok("Hook dry-run stop (continuationActive=true -> allow)")

# 3. Validate all 18 core skills + 9 workflow skills & confirm retired skills absent
expected_core_skills = {
    "repository-analysis", "architecture-review", "code-review", "security-audit",
    "performance-analysis", "performance-testing", "refactoring-planning", "test-strategy",
    "api-contract-review", "database-review", "dependency-analysis", "technical-debt-management",
    "documentation-maintenance", "github-pr-review", "github-governance-publishing",
    "task-planning", "requirement-analysis", "progress-tracking",
}
expected_workflow_skills = {
    "workflow-requirement-analysis", "workflow-task-planning", "workflow-code-review",
    "workflow-security-audit", "workflow-architecture-review", "workflow-technical-debt",
    "workflow-progress-review", "workflow-performance-review", "workflow-performance-testing",
}
retired_skills = {
    "safe-refactoring", "workflow-feature-development",
    "workflow-refactoring", "workflow-tech-debt-assessment",
}
core_required_headings = [
    "## Purpose", "## Activation Conditions", "## Negative Activation Conditions",
    "## Required Context", "## Execution Procedure", "## Expected Output",
    "## Validation Checklist", "## Stop Conditions", "## Related Skills",
]
workflow_required_headings = [
    "## Purpose", "## Invocation", "## Activation & Negative Conditions",
    "## Lifecycle Alignment", "## Specialist Routing",
    "## Quality Gate & Expected Output", "## Stop Conditions", "## Related Skills",
]

before = len(errors)
found_skills = {}
yaml_engine_used = "none"
for sm in sorted(glob.glob(os.path.join(repo_root, ".agents", "skills", "*", "SKILL.md"))):
    folder = os.path.basename(os.path.dirname(sm))
    found_skills[folder] = sm
    if folder in retired_skills:
        fail(f"Retired implementation skill still exists: {folder}")
        continue
    with open(sm, encoding="utf-8") as fh:
        txt = fh.read()
    m = re.match(r"^---\n(.*?)\n---\n", txt, re.S)
    if not m:
        fail(f"Skill missing YAML frontmatter: {folder}")
        continue
    try:
        fm, eng = parse_yaml_text(m.group(1))
        yaml_engine_used = eng
    except Exception as e:
        fail(f"Invalid YAML frontmatter in {folder}: {e}")
        continue
    if not isinstance(fm, dict):
        fail(f"Skill frontmatter is not a YAML mapping: {folder}")
        continue
    nm = fm.get("name")
    desc = fm.get("description")
    if nm != folder or not re.match(r"^[a-z0-9-]+$", folder):
        fail(f"Skill frontmatter name mismatch in {folder}: {nm!r}")
    if not isinstance(desc, str) or not desc.strip():
        fail(f"Skill missing description in {folder}")
    if folder in expected_core_skills:
        missing_h = [h for h in core_required_headings if h not in txt]
        if missing_h:
            fail(f"Core skill '{folder}' missing headings: {missing_h}")
    if folder in expected_workflow_skills:
        missing_h = [h for h in workflow_required_headings if h not in txt]
        if missing_h:
            fail(f"Workflow skill '{folder}' missing headings: {missing_h}")
        if "PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED" not in txt:
            fail(f"Workflow skill '{folder}' missing canonical lifecycle string")

missing_skills = (expected_core_skills | expected_workflow_skills) - set(found_skills.keys())
if missing_skills:
    fail(f"Missing expected skills: {sorted(missing_skills)}")
unexpected_skills = set(found_skills.keys()) - (expected_core_skills | expected_workflow_skills | retired_skills)
if unexpected_skills:
    fail(f"Unexpected skills present: {sorted(unexpected_skills)}")
if len(errors) == before:
    ok(f"All {len(expected_core_skills)} core skills + {len(expected_workflow_skills)} workflow skills valid; 0 retired skills (YAML: {yaml_engine_used})")

# 4. Validate 11 governance agent specs & permission declarations
agents_dir = os.path.join(repo_root, "docs", "ai", "agents")
expected_agents = {
    "orchestrator.md", "product-analyst.md", "business-analyst.md",
    "architecture-reviewer.md", "planner.md", "code-reviewer.md",
    "security-reviewer.md", "performance-reviewer.md", "quality-reviewer.md",
    "technical-debt-manager.md", "github-coordinator.md",
}
retired_agents = {
    "architecture-agent.md", "code-review-agent.md", "security-agent.md",
    "performance-agent.md", "refactoring-agent.md", "testing-agent.md",
    "devops-agent.md", "documentation-agent.md",
}
before = len(errors)
actual_agent_files = {os.path.basename(p) for p in glob.glob(os.path.join(agents_dir, "*.md"))} - {"README.md"}
for ra in sorted(retired_agents & actual_agent_files):
    fail(f"Retired agent file still exists: docs/ai/agents/{ra}")
missing_agents = expected_agents - actual_agent_files
if missing_agents:
    fail(f"Missing governance agent files: {sorted(missing_agents)}")

read_only_specialists = expected_agents - {"orchestrator.md", "github-coordinator.md"}
for af in sorted(expected_agents - {"orchestrator.md"}):
    ap = os.path.join(agents_dir, af)
    if not os.path.isfile(ap):
        continue
    with open(ap, encoding="utf-8") as fh:
        atxt = fh.read()
    yb = re.search(r"## Runtime `define_subagent` Spec\s*```yaml\n(.*?)\n```", atxt, re.S)
    if not yb:
        fail(f"Agent '{af}' missing Runtime define_subagent YAML spec")
        continue
    try:
        spec, _ = parse_yaml_text(yb.group(1))
    except Exception as e:
        fail(f"Invalid define_subagent YAML in '{af}': {e}")
        continue
    if not isinstance(spec, dict) or "enable_write_tools" not in spec:
        fail(f"Agent '{af}' missing enable_write_tools declaration")
        continue
    if af in read_only_specialists and spec["enable_write_tools"] is not False:
        fail(f"Security/governance violation: '{af}' must have enable_write_tools: false")
    if af == "github-coordinator":
        if spec["enable_write_tools"] is not True:
            fail("github-coordinator expected enable_write_tools: true for gh CLI")
        sp_low = str(spec.get("system_prompt", "")).lower()
        for req_phrase in ("never edit application source", "never run gh pr review --approve", "gh pr merge"):
            if req_phrase not in sp_low:
                fail(f"github-coordinator system_prompt missing guard phrase: {req_phrase!r}")

if len(errors) == before:
    ok(f"All {len(expected_agents)} governance agent specs valid (9 read-only, 1 gh-only github-coordinator, 0 retired)")

# 5. Conflicting implementation instruction check across active governance files
stale_tokens = (
    "workflow-feature-development", "workflow-refactoring",
    "workflow-tech-debt-assessment", "safe-refactoring",
    "refactoring-agent", "testing-agent",
)
scan_targets = [agents_md]
scan_targets.extend(glob.glob(os.path.join(repo_root, ".agents", "rules", "*.md")))
scan_targets.extend(glob.glob(os.path.join(repo_root, ".agents", "skills", "*", "SKILL.md")))
scan_targets.extend(glob.glob(os.path.join(repo_root, "docs", "ai", "agents", "*.md")))
before = len(errors)
for st in sorted(set(scan_targets)):
    rel = os.path.relpath(st, repo_root).replace("\\", "/")
    # Allow historical migration mapping table in docs/ai/agents/README.md and replacement note lines
    if rel == "docs/ai/agents/README.md":
        continue
    if not os.path.isfile(st):
        continue
    with open(st, encoding="utf-8") as fh:
        for lineno, line in enumerate(fh, start=1):
            low = line.lower()
            if "replaces" in low or "remove" in low or "retired" in low:
                continue
            for tok in stale_tokens:
                if tok in line:
                    fail(f"Stale retired reference '{tok}' in {rel}:{lineno}")
if len(errors) == before:
    ok("No stale retired implementation references across active governance files")

# 6. Validate GitHub templates
pr_tpl = os.path.join(repo_root, ".github", "pull_request_template.md")
if os.path.isfile(pr_tpl):
    ok(".github/pull_request_template.md exists")
else:
    fail(".github/pull_request_template.md missing")

issue_tpl_dir = os.path.join(repo_root, ".github", "ISSUE_TEMPLATE")
expected_issues = {
    "config.yml", "bug_report.yml", "feature_request.yml", "refactoring_task.yml",
    "security_finding.yml", "performance_improvement.yml", "technical_debt.yml",
}
valid_field_types = {"markdown", "textarea", "input", "dropdown", "checkboxes"}

for name in sorted(expected_issues):
    p = os.path.join(issue_tpl_dir, name)
    if not os.path.isfile(p):
        fail(f"Missing issue template: .github/ISSUE_TEMPLATE/{name}")
        continue
    with open(p, encoding="utf-8") as fh:
        content = fh.read()
    try:
        parsed, eng = parse_yaml_text(content)
    except Exception as e:
        fail(f"Invalid YAML in {name}: {e}")
        continue
    if parsed is None:
        if "\t" in content or not content.strip():
            fail(f"Basic YAML check failed for {name}")
        else:
            ok(f"Issue template present (basic check; no YAML parser): {name}")
        continue
    if not isinstance(parsed, dict):
        fail(f"Issue template not a YAML mapping: {name}")
        continue
    if name == "config.yml":
        if "blank_issues_enabled" not in parsed:
            fail("config.yml missing blank_issues_enabled")
        else:
            ok(f"Valid YAML issue config ({eng}): {name}")
    else:
        missing_k = [k for k in ("name", "description", "body") if not parsed.get(k)]
        if missing_k or not isinstance(parsed.get("body"), list):
            fail(f"Issue form {name} missing required keys or invalid body: {missing_k}")
            continue
        bad_types = [b.get("type") for b in parsed["body"] if not isinstance(b, dict) or b.get("type") not in valid_field_types]
        if bad_types:
            fail(f"Issue form {name} has invalid field types: {bad_types}")
        else:
            ok(f"Valid YAML issue form ({eng}): {name}")

# 7. Validate internal relative markdown links (outside code fences & inline code spans)
md_files = [agents_md]
for base_rel in ["docs/ai", ".agents"]:
    md_files.extend(glob.glob(os.path.join(repo_root, base_rel, "**", "*.md"), recursive=True))

link_re = re.compile(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]*)?\)")
inline_code_re = re.compile(r"`[^`]*`")
fence_re = re.compile(r"^(\s*)(`{3,}|~{3,})")
broken = []
for mf in sorted(set(md_files)):
    if not os.path.isfile(mf):
        continue
    fence_char = None
    fence_len = 0
    with open(mf, encoding="utf-8") as fh:
        for lineno, line in enumerate(fh, start=1):
            fm = fence_re.match(line)
            if fm:
                token = fm.group(2)
                if fence_char is None:
                    fence_char, fence_len = token[0], len(token)
                elif token[0] == fence_char and len(token) >= fence_len:
                    fence_char, fence_len = None, 0
                continue
            if fence_char is not None:
                continue
            cleaned = inline_code_re.sub("", line)
            for target in link_re.findall(cleaned):
                target = target.strip()
                if not target or target.startswith(("http://", "https://", "mailto:", "file://")):
                    continue
                resolved = os.path.normpath(os.path.join(os.path.dirname(mf), target))
                if not os.path.exists(resolved):
                    broken.append(f"{os.path.relpath(mf, repo_root)}:{lineno} -> {target}")

if broken:
    fail(f"Broken relative markdown links ({len(broken)}): " + "; ".join(broken[:10]))
else:
    ok(f"All relative markdown links valid across {len(set(md_files))} files")

print(f"\nSUMMARY: checks={checks} failures={len(errors)}")
if errors:
    sys.exit(1)
PY
