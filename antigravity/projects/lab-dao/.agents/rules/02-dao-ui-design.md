---
trigger: glob
description: "Enforce Lab/dao DESIGN.md UI system: bilingual parity, dual theme, tabular numerals, responsive grids, zero Unicode emojis."
globs: "*.templ, *.css, *.js, *.html"
---

# Lab/dao UI & Design System Rules

1. **Dual-Theme & Bilingual Parity**: Every new component must support Light + Obsidian Dark (`[data-theme="dark"]`) and full `[data-en][data-zh]` bilingual switching without page reloads.
2. **Typography & Clean Crutches**: Use `font-variant-numeric: tabular-nums` on every metric/currency figure; reserve `monospace` strictly for hashes, addresses, and tickers; zero `border-left`/`border-right` > `1px`, zero Unicode emoji icons (SVG only), zero ghost double-elevation cards.
3. **Responsive Grid Discipline**: Every CSS grid track must use `minmax(0, 1fr)`; ensure `scrollWidth <= innerWidth` at `390x844` with `>= 44px` touch targets on mobile and `@media (prefers-reduced-motion: reduce)` support.
4. **CJK IME & Reset**: Guard `Enter`/`Escape` handlers with `if (e.isComposing || e.keyCode === 229) return;` and keep demo/simulator reset actions accessible.
