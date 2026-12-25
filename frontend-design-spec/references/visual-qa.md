# Visual QA

Run this after creating or changing a frontend surface.

## Render

1. Confirm the user client is listening (`http://127.0.0.1:8090` unless the task names another host).
2. Open the real entry for the change. Do not invent a demo route.
3. Screenshot at desktop width (~1440) and compact width (~390).
4. If the surface has light and dark pages, capture both when the change can affect either.

## Check

- Alignment: related labels share a leading edge; icons share a centre line.
- Spacing: gaps match `--space-*`; related items closer than unrelated groups.
- Hierarchy: one lead; one primary action; accent used at most once as “needs you”.
- Overflow: no clipped text, no horizontal scroll on compact, no control under `--inset-*`.
- Compact: one pane; rail/header still usable; touch targets still ≥ 44px.
- Tokens: no new raw spacing / radius / font-size / colour in the edited files, except the exceptions in `SKILL.md`.

## Fix

Fix what the screenshot shows. Screenshot the same entry again. Stop when the listed defects are gone.

If the client is not running, say so and do not claim visual QA passed.
