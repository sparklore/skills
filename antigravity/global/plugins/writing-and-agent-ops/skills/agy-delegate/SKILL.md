---
name: agy-delegate
description: "Delegate bounded coding, review, or research sub-tasks to the Antigravity CLI (`agy`) as an asynchronous worker."
---

# AGY delegate

Use AGY as a worker. The main agent owns the user's request, decisions, review of results, and final delivery. AGY sees only its brief and its own conversation, so include the necessary context and existing authorization. Do not delegate a task when preparing and checking the handoff would cost more than doing it directly.

The skill directory contains its own launcher and prompt templates. It requires Node.js, an installed `agy` CLI, and an AGY login. Run the launcher with access to AGY's OAuth file and localhost service; use the host IDE's permission mechanism if its sandbox blocks those resources. No plugin installation is needed.

```bash
node "<skill-dir>/scripts/agy-companion.mjs" <mode> --prompt-file "<brief-path>"
```

Choose the mode by outcome:

| Need | Mode | Default budget |
| --- | --- | --- |
| Short question without tools | `ask` | low effort, 2 minutes; foreground |
| Independent code or plan critique | `review` | low effort, 3 minutes |
| Source-backed investigation | `research` | medium effort, 5 minutes |
| Scoped code edit and verification | `implement` | medium effort, 5 minutes |
| Other tool-using task | `staffer` | low effort, 5 minutes |

The four tool-using modes immediately return a job ID and run in the background. They default to AGY's unrestricted profile; `ask` is tool-free. An explicit `--model`, `--effort`, or `--timeout` overrides the defaults. Use a longer budget only when the requested scope justifies it. The launcher accepts up to 120 minutes, but that ceiling is not a target.

## Delegate well

Write a short brief with the exact outcome, relevant files or subject, scope, existing decisions, authorized actions, and a concise answer format. Preserve the user's explicit authorizations. For review, name the exact diff, PR, files, or decision; ask for actionable findings with locations, trigger, and impact. Ask for a broad audit only when the user needs one. For implementation, give acceptance criteria and relevant verification; the worker should leave a reviewable diff by default.

Dispatch independent work early. Continue useful local work or launch other independent AGY jobs without waiting for the first one. Collect each result before a decision or edit that depends on it. Avoid duplicate investigations. Read-only jobs may overlap. Jobs editing the same working tree must run serially; use separate git worktrees for independent parallel edits. Keep each job ID with its assignment.

The CLI cannot accept a follow-up to a running conversation. Wait for that job, or cancel it if the direction must change immediately. Do not treat a quiet worker as stuck. Do not inspect progress logs for routine reassurance. See [job handling](references/jobs.md) for collection, exit codes, and recovery.

Assess the returned evidence and artifacts yourself. For edits, inspect the diff and run focused verification when needed. For review, validate consequential findings before acting on them. Report AGY's limitations rather than silently filling gaps. Narrow any follow-up to the unanswered question; do not automatically restart a timed-out task or double its budget.

This portable skill is adapted from agy-staff 0.7.3. The bundled launcher retains its original command modes and license.
