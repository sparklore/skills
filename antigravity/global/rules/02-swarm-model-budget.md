---
trigger: always_on
description: "Subagent/swarm concurrency caps, single-owner write seams, compaction checkpoints, and model-tier matching."
---

# Swarm, Subagent & Context Budget

1. **Concurrency & Sprawl Cap**:
   - Default to **at most 3–4 concurrent subagents** and **<= 12 total subagents** per conversation unless the user explicitly asks for a larger swarm.
   - Give every write-capable worker a **single non-overlapping file ownership boundary** so workers never collide on edits or drop cross-file seams.
   - **No Summary Telephone-Game**: Subagents must read primary source files, specs, or diffs directly rather than acting solely on chained summaries from earlier subagents.
2. **Phase Handoff Over Mid-Task Compaction**:
   - Avoid marathon multi-thousand-step chats or mid-task `/compact` (which invalidates prompt caches and drops line-level details). After shipping a phase/wave or approaching ~500–1,000 steps, write a concise handoff note and start a fresh chat (or fork when a second track branches off).
3. **Model-Tier & Effort Routing**:
   - **Default coding & agents**: Stay on `High` effort (`Hydrogen` for fast/routine coding & subagents, `Neon High` for daily planning); reserve `XHigh` / `Carbon` for hard architecture, deep debugging, or evals.
   - **High-craft visual/3D tasks** (Blender, Three.js, GLSL shaders, lookdev, visual QA) MUST use the top reasoning model with high/max effort plus the relevant domain skill — never delegate final 3D/visual craft to lightweight models.
   - **Bulk read-only sweeps** (chat/log extraction, large doc surveys, grep/triage) should use fast lightweight subagents (`flash` / `flash_lite`) with bounded step budgets (8–12 steps) to conserve quota and latency.
