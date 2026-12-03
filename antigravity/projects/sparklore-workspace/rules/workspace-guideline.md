---
trigger: always_on
description: "Sparklore multi-repo workspace routing, Graphify navigation, and non-negotiable architecture pointers."
---

# Sparklore Workspace Guideline

1. **Repo-Specific Truth**: Each repo inside `Sparklore/workspace/` owns its own `AGENTS.md` and `.agents/rules/*.md`. Never mix `sparklore-forge` Quest rules into standalone `world-studio`.
2. **Code Navigation**: Use **Graphify** (`graphify query|path|explain` + `graphify update .`) or `.codegraph/`. Never invoke GitNexus (`gitnexus_*` is retired).
3. **Architecture Gates (Forge & Clients)**: Follow [`sparklore-forge/AGENTS.md`](../../sparklore-forge/AGENTS.md) §2/§5/§6 and [`sparklore-forge/skills/sparklore-architecture-gates/SKILL.md`](../../sparklore-forge/skills/sparklore-architecture-gates/SKILL.md) (`data-driven`, `no-silent-orchestration`, `no-zombie-dual-track`, `audit-evidence`, `system-settings-cloud-sync`, `sync-privacy-policy`, `orb-unified-interface`, `verify-before-claiming`).
4. **Cross-Repo Go Testing**: Run cross-module `go test` from `sparklore-clients/` (which holds the relative `replace => ../` and sibling `../go.work`), never from an empty parent folder.
5. **Engineering Craft**: Fix root causes rather than patching symptoms; keep diffs minimal and modular; verify live runtime behavior before reporting completion.
