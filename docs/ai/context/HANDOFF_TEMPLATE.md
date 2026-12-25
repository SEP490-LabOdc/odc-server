# Cross-Agent / Cross-Session Handoff Template

Use this format whenever handing work from one specialist agent to another, pausing a multi-session task, or escalating from a subagent to the Antigravity Orchestrator. Keep it concise so the next session can resume without reconstructing full conversation history.

```markdown
## Handoff: <TASK-ID> — <Short Title>

- **Task Identifier:** <e.g., TD-005 / FEAT-102 / SEC-2026-12>
- **From → To:** <e.g., Security Agent → Orchestrator, or Session 1 → Session 2>
- **Objective:** <1–2 sentences describing the exact goal and scope boundary>
- **Current Status:** <In Progress | Blocked | Ready for Review | Ready for Approval | Completed>

### Completed Work
- <Bullet list of concrete steps finished>

### Files Inspected
- `<path/to/file>` — <why inspected / key observation>

### Files Modified
- `<path/to/file>` — <summary of change> (or `None (read-only analysis)`)

### Important Findings
- `<FINDING-ID>` (`Confirmed`|`Hypothesis`, `<Severity>`, `<Confidence>`): <1-line summary + file ref>

### Decisions Made
- <Decision + rationale + ADR link if applicable>

### Outstanding Questions / Blockers
- <Open question needing user approval or missing info> (or `None`)

### Validation Results
| Check / Command | Status (`Passed`/`Failed`/`Not executed`/`Not applicable`) | Notes / Output Summary |
| :--- | :--- | :--- |
| `<command or gate>` | `<status>` | `<concise evidence>` |

### Next Recommended Action
- <Single clear next step with owner/skill to invoke>
```
