---
trigger: always_on
description: "Blender + Three.js only; permissive runtime licenses; plugins off = zero cost"
---

# Runtime stack

## Locked direction (from README)

1. **Only Blender + Three.js.** No Houdini, Unreal, or Unity as runtime or ship path.
2. **Film in Blender; web in Three.js.** Same World Manifest feeds both.
3. **Runtime is permissive-only** (MIT / Apache-2.0). GPL tools may be authoring-only, optional, and never distributed with the runtime.
4. **Live vs bake:** roads, vegetation, and parameters may be live; terrain and water hydrology topology are baked; water animation may run in shaders from baked flow data.
5. **Thin orchestration:** prefer mature MIT/Apache libraries; do not grow a custom engine where an adapter suffices.
6. **Plugins / outputs:** when a simulation or export plugin is off, it must incur **zero** steady-state cost on the frame loop.

## Always forbidden

- Adding a second game-engine runtime “just for this feature”
- Shipping GPL code inside the web runtime or Go host distribution
- Wiring a business plugin into the core `requestAnimationFrame` / sim tick with no off-switch or with leftover work when disabled
- Blocking the WebGL loop with `alert()` / `confirm()` / `prompt()`

## UI

Follow `DESIGN.md`: the 3D canvas stays the hero; no SaaS dashboard card grids or high-glare gamer chrome that obscure the world.
