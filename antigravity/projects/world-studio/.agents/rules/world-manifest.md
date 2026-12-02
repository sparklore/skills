---
trigger: always_on
description: "World Manifest + Asset Registry are SSoT; no second world truth; patch manifest not mesh vertices"
---

# World Manifest SSoT

## Invariants

1. **World Manifest** (`world_manifest.json` and the active project’s manifest path) is the source of truth for the authored world, camera, and related parameters.
2. **Asset Registry** is the source of truth for replaceable assets. Plugins/tools are adapters, not assets.
3. Tools (Go compilers, Blender add-on, web editor, agent) **write the manifest** (or validated artifacts derived from it). They do not invent a parallel topology store as entity truth.

## Always forbidden

- Dual-write / dual-read of world topology (e.g. hand-edited runtime mesh **and** manifest as equal authorities)
- Silent fallback to a second store when the manifest is missing or invalid — fail closed or empty, do not fake a world
- Product write path that edits mesh vertices / GLB buffers instead of patching the manifest (preview / validate / undo)
- Treating cache, in-memory scene graph, or export folder as the only persistence for authored world state

## Allowed

- Deterministic **compiler artifacts** (heightmaps, tiles, water maps) derived from the manifest — labeled as artifacts, versioned by manifest hash when applicable
- Runtime projections (`WorldField`, nav grid, Three.js scene) that rebuild from manifest + artifacts
- Read-only diagnostics that dump current runtime state without promoting it to SSoT

## When capability is missing

1. Extend the manifest / schema / registry shape  
2. Add a **generic** adapter or compiler stage a second project can reuse  
3. If it touches persistence or concurrency → short note in `docs/` or design doc first
