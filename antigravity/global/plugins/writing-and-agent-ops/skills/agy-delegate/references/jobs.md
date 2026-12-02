# AGY jobs

Run all commands from the same repository or worktree as the original job. The launcher stores state in `.agy-staff/` there. In a Git repository, exclude `.agy-staff/` using `.git/info/exclude` if needed.

```bash
node "<skill-dir>/scripts/agy-companion.mjs" wait <job-id> --timeout 60s
```

Start a wait when dependent work needs the result or when there is no independent work left. A wait's expiry does not cancel the worker. Reissue it only after exit 2; keep collecting until the task finishes unless the user asked only to launch. In a host with background shell sessions, leave the wait pending and collect its final output later.

| Exit | Meaning | Action |
| --- | --- | --- |
| 0 | Finished; response delivered | Check the answer and artifacts. |
| 2 | Still running after the wait window | Continue independent work or wait again. |
| 3 | Error or crash | Read the returned diagnostic, then investigate the specific failure. |
| 4 | Canceled | Account for any partial edits. |
| 5 | Execution timed out with a resumable conversation | Inspect partial edits and decide whether a narrower follow-up is warranted. |
| 1 | Invalid command or argument | Correct the command. |

Useful commands: `result <id>` reprints a finished result; `observe <id>` gives one bounded progress snapshot when the user explicitly asks; `cancel <id>` stops a running job; `continue --job <id> --prompt-file <brief>` resumes a finished conversation. `status <id>` is available for diagnosis. For a timeout, inspect the workspace and reported recovery data first. Do not retry automatically. Any longer or paid run must fit the user's authorization and be worth its expected cost.

The worker response may describe a task it started without completing it. Verify the actual output, tests, and working tree. The main agent remains responsible for the final answer.
