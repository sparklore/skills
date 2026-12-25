# Sparklore Design Contract

Agent-facing layout, token, and visual-QA law for this workspace.

Visual identity (four worlds, colour, type, scene) lives in [`sparklore-clients/DESIGN.md`](sparklore-clients/DESIGN.md). This file does not replace that document. It adds the spacing scale, grid, alignment, hierarchy, whitespace, and breakpoint rules that keep dozens of surfaces consistent.

## Product fit

Sparklore is a local-first workflow workspace: desktop window, local web, iOS, and phone Companion. People scan boards, review sheets, and talk to the Orb. The product is an efficiency / collaboration tool with operational dashboards, not a marketing site and not a generic Ant Design admin.

| Source | What we take | What we leave |
|---|---|---|
| Existing Sparklore worlds | Colour, type, radius, depth, accent laws, GridStack board | — |
| Apple HIG Layout | Hierarchy, alignment, grouping, progressive disclosure, safe areas, size-class thinking | Liquid Glass, tvOS grids |
| Material Design 3 | Compact / medium / expanded panes; feed, list-detail, supporting pane | Material colour, type, components |
| Fluent 2 | 4px spacing ramp; proximity = relationship; 12-column grid | Fluent palette and React kit |
| Atlassian Design | One global spacing scale across many pages; group by proximity | Atlassian tokens and colour |
| IBM Carbon | Dense operational spacing; 2 / 4 / 8 multiples; stack via parent gap | Carbon 2x Grid as a second layout engine |
| Ant Design | Left rail + fluid work area; even numbers | 24-column raster (would fight GridStack 12) |

Do not import a second palette, a second type stack, or a second component kit. Mixing Material colour with Zen paper, or Ant 24-col with GridStack 12-col, is a visual conflict.

## Token law

New or edited UI reads tokens. Raw spacing, radius, type size, or control size is allowed only when a token cannot express the value (hairline `1px`, safe-area `env()`, GridStack cell math).

| Kind | Tokens | Source of truth |
|---|---|---|
| Colour / type / radius / depth | `--paper` `--ink` `--accent` `--fs-*` `--r` `--r-sm` `--r-pill` `--shadow` … | Theme JSON + `assets/shell.css` `:root` |
| Spacing | `--space-0` … `--space-64` | `assets/shell.css` `:root` |
| Safe area | `--inset-top/bottom/left/right` | `assets/shell.css` |
| Type size | `--fs-*` named for the pixel value | Theme JSON; every world currently ships Zen's numbers |

Missing token → add the token first. Do not hardcode a near-miss (`13px` gap, `15px` radius).

### Spacing scale

4px base (Fluent 2). 2px and 6px exist for icon optical alignment (Fluent / Atlassian / Carbon). Values outside this ramp need a one-line reason in the change.

| Token | px | Use |
|---|---|---|
| `--space-0` | 0 | Reset |
| `--space-2` | 2 | Hairline optical nudge, icon align |
| `--space-4` | 4 | Tight inline gap |
| `--space-6` | 6 | Icon-to-label optical |
| `--space-8` | 8 | Compact control padding, related inline items |
| `--space-12` | 12 | Default control padding, card inner stack |
| `--space-16` | 16 | Compact page margin, card padding |
| `--space-20` | 20 | Regular-width Apple margin analogue |
| `--space-24` | 24 | Medium+ page margin, pane spacer |
| `--space-32` | 32 | Section gap |
| `--space-40` | 40 | Large section gap |
| `--space-48` | 48 | Page block separation |
| `--space-64` | 64 | Sparse hero / empty-state breathing room |

Parent owns gap. Children do not carry margin for sibling spacing (Carbon stack). Prefer `gap: var(--space-*)`.

### Radius and type

Radius comes from the active world: `--r`, `--r-sm`, `--r-pill`. Do not invent `border-radius: 7px`.

Type size comes from `--fs-*`. Operational body copy stays at `--fs-15` / `--fs-16`. Metadata chips stay at `--fs-12`–`--fs-13`, sentence case.

### Touch

Interactive targets: at least 44×44 CSS px (Apple / Fluent web). Coarse pointers already raise some chrome in `shell.css`. Do not shrink a hit target to fit a denser layout.

## Grid and alignment

The workspace board is a **12-column modular grid** (GridStack). 12 divides into 2 / 3 / 4 / 6. Widget placement (`w`, `min_w`) is profile data, not CSS guesswork.

Shell chrome is **left rail + fluid work area** (Ant Design left-right adaptation). Below 700px the live shell turns the rail into a strip under the header. That 700px threshold is incumbent behaviour; do not change it in a drive-by.

Alignment:

- Align related text to one leading edge.
- Align icons and thumbnails on one centre line; text stays leading-aligned (Fluent object alignment).
- Indentation means subordinate (Apple HIG).
- One primary action per card. Extra actions go to overflow or a drawer.

## Visual hierarchy and whitespace

Reading order is top → bottom, leading → trailing (Apple HIG). The most important item sits near the top and leading side.

Proximity encodes relationship (Fluent / Carbon / Atlassian / Material):

- Related items sit close (`--space-8` / `--space-12`).
- Unrelated groups sit farther (`--space-24` / `--space-32`).
- The lead of a view gets more surrounding space than supporting rows.

Whitespace separates groups. Hairlines are for structure, not for every gap. A dense operational sheet may be tight inside the sheet; the page around it still needs rest.

Accent laws in `sparklore-clients/DESIGN.md` still apply: one “needs you” colour per view. Emphasis everywhere is emphasis nowhere.

Progressive disclosure: L0 glance, L1 in-place expand, L2 drawer, L3 Orb. Do not dump every field onto the first screen.

## Responsive breakpoints

Design for available width, not device names (Apple size classes / Material breakpoints).

| Name | Width | Layout |
|---|---|---|
| Compact | `< 600px` | One pane. Page margin `--space-16`. Rail becomes a strip (live shell at 700px). |
| Medium | `600–839px` | One pane recommended. Page margin `--space-24`. |
| Expanded | `840–1199px` | One or two panes. Supporting pane ≈ one third. |
| Large | `1200–1599px` | Two panes allowed. Board max width already `min(1440px, 100%)`. |
| Extra-large | `≥ 1600px` | Two or three panes. Keep content from stretching unreadably. |

Canonical patterns (Material 3):

- **Feed** — cards in a grid (workspace board).
- **List-detail** — list beside detail on expanded+; stacked on compact.
- **Supporting pane** — primary ≈ two thirds, secondary the rest (Orb review split is 52 / 48).

Keep function across breakpoints. Compact may hide secondary metadata; it must not drop the task.

Respect `--inset-*` so notches, home indicators, and Companion chrome do not cover controls.

Live CSS still contains older queries (`700`, `900`, `1080`, …). New work uses the table above unless it must join an incumbent query in the same file.

## Visual QA (required after frontend edits)

1. Read this file and `sparklore-clients/DESIGN.md` before editing.
2. Render the real page. Screenshot desktop (~1440) and compact (~390).
3. Check alignment, spacing rhythm, hierarchy, overflow, and compact layout.
4. Fix what the screenshot shows. Screenshot again.
5. Do not claim done from CSS reading alone.

Skill: `skills/frontend-design-spec/SKILL.md`.
