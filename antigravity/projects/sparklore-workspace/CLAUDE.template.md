# Sparklore Workspace — Agent Entry Point

> **Single Source of Truth (SSoT) Routing:** This parent directory hosts sibling Sparklore repositories (`sparklore-forge`, `sparklore-clients`, `world-studio`). Before reading or editing code, follow the target repository's own `AGENTS.md` and `.agents/rules/*.md` (synced from `sparklore-forge/skills/`):
> - **Platform (`sparklore-forge`)**: [`sparklore-forge/AGENTS.md`](sparklore-forge/AGENTS.md) (§2 boundaries, §5 hard gates, §6 Plan-to-Live-Proof) + [`sparklore-forge/docs/README.md`](sparklore-forge/docs/README.md).
> - **Client (`sparklore-clients`)**: [`sparklore-clients/AGENTS.md`](sparklore-clients/AGENTS.md) + [`sparklore-clients/docs/LLM-AUTHORING.md`](sparklore-clients/docs/LLM-AUTHORING.md).
> - **World Studio (`world-studio`)**: [`world-studio/AGENTS.md`](world-studio/AGENTS.md) (standalone runtime stack; do NOT leak Forge Quest rules into `world-studio`).

## Codebase Exploration (Graphify Only — GitNexus Retired)

- Use **Graphify** (`graphify query "<question>"`, `graphify path "<A>" "<B>"`, `graphify explain "<concept>"`; refresh after edits with `graphify update .`) when `graphify-out/graph.json` exists in a repo, or `codegraph_explore` when `.codegraph/` exists.
- **Do NOT use GitNexus** (`gitnexus_*`, `.gitnexus/`): GitNexus has been retired across Sparklore repositories.

## Non-Negotiable Architecture Hard Gates (Forge & Clients)

- **Zero Use-Case Hardcoding (`data-driven`)**: All business workflows, schemas, and interactive UI boards/forms MUST be 100% data-driven (`QuestFlow` AST in `sparklore-forge/genspec/` + generic `Record` in `ud_sync` KV + declarative `WidgetDSL` `body` / `extension_module`). Immediately warn the user if asked for domain Go capabilities, bespoke `/api/<feature>/*` routes, or domain `widgetdsl` kinds.
- **No Silent Orchestration (`no-silent-orchestration`)**: Never add hidden retries, prompts, fallback stubs, or orchestration loops in Go/JS without explaining why, benefits, why not QuestFlow, failure UX, and getting 「可以改」 approval.
- **No Zombie / Dual-Track (`no-zombie-dual-track`)**: No dead code kept alive by tests/compat switches, no dual read/write paths, no SQLite live fallback, no relocating legacy code disguised as deletion.
- **Plan-to-Live-Proof (`verify-before-claiming`)**: Read real `file:line` call chains before planning; never declare completion from compilation or mocks alone.
