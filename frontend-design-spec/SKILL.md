---
name: frontend-design-spec
description: >-
  Enforces Sparklore layout, spacing, token, and visual-QA rules when creating
  or editing frontend pages, widgets, shell chrome, admin UI, or CSS. Use when
  the user asks to build or change a page, layout, spacing, DESIGN.md, design
  tokens, responsive UI, or visual polish.
---

# Frontend design spec

## Before any frontend edit

1. Read [references/layout-contract.md](references/layout-contract.md). If the workspace root also has `DESIGN.md`, treat that copy as the same contract.
2. Read `sparklore-clients/DESIGN.md` for world laws, accent reservation, and Calm UI floor.
3. Reuse existing tokens in `sparklore-clients/assets/shell.css` `:root` and the active theme JSON. If a needed spacing / radius / type / size token is missing, add the token first.

Do not import Material, Ant Design, Carbon, Fluent, or Atlassian palettes, type, or component kits. Those sources already contributed layout rules into `DESIGN.md`.

## Token rules

- Spacing: `var(--space-*)` only. Scale is in `DESIGN.md`.
- Radius: `var(--r)`, `var(--r-sm)`, `var(--r-pill)`.
- Type size: `var(--fs-*)`.
- Colour: semantic theme tokens (`--ink`, `--accent`, `--interactive`, …). Never spend `--accent` on decoration.
- Hit targets: ≥ 44×44 CSS px.
- Parent `gap` owns sibling spacing. Do not add child margins for the same gap.

Raw px is allowed for `1px` hairlines, safe-area insets, and GridStack cell math.

## Layout rules

- Board: 12-column GridStack. Placement is profile data.
- Shell: left rail + fluid work area. Compact rail collapse stays at the incumbent 700px query.
- New breakpoints: 600 / 840 / 1200 / 1600 as named in `DESIGN.md`.
- Compact: one pane, margin `--space-16`. Medium and up: margin `--space-24`.
- Honour `--inset-*`.

## After the edit

Follow [references/visual-qa.md](references/visual-qa.md). Screenshot desktop and compact. Fix alignment, whitespace, hierarchy, and compact layout before claiming done.

Optional token scan on files you touched:

```bash
python3 skills/frontend-design-spec/scripts/check_tokens.py sparklore-clients/assets/shell.css
```
