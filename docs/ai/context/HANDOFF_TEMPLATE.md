# Cross-Agent / Cross-Session Handoff Template

Use this format whenever handing work from one specialist agent to another, pausing a multi-session task, or escalating from a subagent to the Antigravity Orchestrator. Keep it concise so the next session can resume without reconstructing full conversation history.

```markdown
## Handoff: <TASK-ID> — <Short Title>

- **Task Identifier:** <e.g., TD-005 / FEAT-102 / SEC-2026-12>
- **From → To:** <e.g., Security Reviewer → GitHub Coordinator, or Performance Reviewer → Orchestrator>
- **Objective:** <1–2 sentences describing the exact governance goal and scope boundary>
- **Lifecycle Status:** <PROPOSED | DISCUSSION | ACCEPTED | IMPLEMENTED | VERIFIED>
- **Current Status:** <In Progress | Blocked | Ready for Review | Ready for Publishing | Completed>

### Completed Work
- <Bullet list of concrete steps finished>

### Files Inspected (Read-Only)
- `<path/to/file>` — <why inspected / key observation>

### Governance Files Modified
- `<path/to/file>` — <summary of change> (or `None (read-only analysis)`)

### Published GitHub Artifacts
- <Issue/PR/Review URLs and event type (`COMMENT` / `REQUEST_CHANGES`), or `None`>

### Important Findings
- `<FINDING-ID>` (`Confirmed`|`Hypothesis`, `<Severity>`, `<Confidence>`): <1-line summary + file ref>

### Decisions Made
- <Decision + rationale + ADR link if applicable>

### Outstanding Questions / Blockers
- <Open question needing human decision or missing info/env> (or `None`)

### Validation Results
| Check / Command | Status (`Passed`/`Failed`/`Not executed`/`Not applicable`) | Notes / Output Summary |
| :--- | :--- | :--- |
| `<command or gate>` | `<status>` | `<concise evidence>` |

### Next Recommended Action
- <Single clear next step with owner role (human vs. AI governance) and skill to invoke>
```
