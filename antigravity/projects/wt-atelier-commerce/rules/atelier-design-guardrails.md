---
trigger: model_decision
description: Apply when designing, prototyping, or generating Stitch mockups, CSS, or storefront UI inside wt-atelier-commerce/client-brief/ or u.<brand> luxury atelier storefront bundles. Do NOT apply to general Sparklore engine code or unrelated projects.
---

# Luxury Atelier Storefront Design Guardrails (`wt-atelier-commerce` Scoped)

When generating mockups in Google Stitch or building storefront prototypes for the atelier lingerie project under `wt-atelier-commerce/client-brief/`:

1. **Follow [`DESIGN.md`](../../client-brief/design/DESIGN.md) strictly:**
   - Palette: `#FAF6F2` (ivory), `#120E10` (evening noir), `#181315` (primary ink), `#5E5356` (muted ink), `#E4DCD5` (`1px` hairlines), `#5C1622` (oxblood accent — max 1 primary CTA per view).
   - Typography: `Cormorant Garamond` (editorial display, `300`/`400 italic`, ≥`20px`) + `Manrope` (`400`/`500` with `tabular-nums` for sizing/pricing).
   - Zero SaaS contamination: `border-radius: 0px` everywhere, no Inter/Roboto, no pill badges, no drop shadows, no gradient text, no discount popups, no bouncy springs.
2. **Public vs. Private 3D Boundary:**
   - Keep public storefront pages (`VisPublic`) **100% free of WebGL/3D tech blobs**—use photography, `1px` hairlines, and silk compositor motion (`cubic-bezier(0.22, 1, 0.36, 1)`).
   - Confine the interactive 3-Layer Fitting Room (Three.js body form, local MediaPipe mirror, Selfie AI try-on) strictly to the authenticated Private Fitting Room (`VisPrivate`).
3. **Repo Hygiene:**
   - Never write brand names, lingerie copy, or this rule's domain terms into `sparklore-forge/` or `sparklore-clients/` engine Go/JS files. Keep client-specific mockups, prompts, and `DESIGN.md` inside `wt-atelier-commerce/client-brief/`.
