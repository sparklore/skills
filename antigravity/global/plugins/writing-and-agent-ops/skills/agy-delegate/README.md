# Portable AGY delegate skill

Copy this entire `agy-delegate` folder into the skills directory used by your IDE or agent. Point the agent at `SKILL.md` if it does not discover skills automatically. Requires Node.js, the Antigravity `agy` CLI, and an active AGY login. The skill bundles the launcher; it does not depend on the original agy-staff plugin.

Example from a project directory:

```bash
node /path/to/agy-delegate/scripts/agy-companion.mjs review --prompt "Review the current working-tree diff for concrete bugs. Stop after the highest-impact findings."
```

The command returns a job ID. Collect it with `node /path/to/agy-delegate/scripts/agy-companion.mjs wait <job-id> --timeout 60s`. Keep the entire folder together when copying it. The bundled launcher is based on [agy-staff 0.7.3](https://github.com/keli-wen/agy-staff) and retains its MIT license.
