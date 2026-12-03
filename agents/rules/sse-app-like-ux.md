---
trigger: glob
description: "SSE 应用级无刷新体验：三层 SSE 响应式模型（record_delta / catalog_changed / hard_reload）；禁止常规 CRUD/目录变更/切换语言触发整页刷新或未托管导航"
globs: "*.go, *.js, *.ts, *.tsx, *.html, *.templ"
---

# SSE App-Like UX (No Unscoped Hard Reloads)

Full design: `docs/design/app-workspace-ssot-and-sse-reactivity.md` and `docs/03-tech-architecture.md`.

All user-facing web/desktop shell updates MUST preserve live DOM state (`#workspace`, open `Orb` conversation/voice session, and shared SSE connection) via incremental reactivity rather than full-page browser reloads.

## Three-Tier SSE Reactivity Model

| Tier | Trigger / Payload | Client Behavior |
|---|---|---|
| **1. `record_delta`** | `Event.Records`, `Deletes`, `Space`, `QuestEvents`, `WorkflowEvents`, `ThreadScopes`, `PrefsUpdated`, `ConfigUpdated` | Patch only affected widget bindings, record views, active Orb thread, or preferences in place (`hydrate.js` / `shell.js`) |
| **2. `catalog_changed`** | `Event.CatalogChanged` (emitted on `bundle/*`, `profile/*`, `widget/*`, `theme/*` mutations and admin catalog endpoints) | Fetch `GET /api/shell/chrome?w=<w>&p=<p>` and incrementally patch topbar workspace switcher, sidebar rail, theme list, localized strings (`i18n` / `data-i18n`), `record_kinds`, and widget catalog **without** disposing `#workspace` (navigate via SPA swap to `fallback_url` only when `current_deleted == true`) |
| **3. `hard_reload`** | `Event.Reload == true` / `BroadcastReload()` / `location.reload()` | **Strictly restricted** to binary self-upgrade (`update.go`) and auth/session or tenant boundary switch |

## Always Forbidden

- `location.reload()` or `location.replace()` in JS (`assets/`, `extensions/`) or Go-rendered HTML for normal CRUD, bundle/collection install/uninstall/refresh/reset, workspace create/rename/visibility/delete, language toggles (`setShellLangLive`), or settings saves.
- Unwrapped internal `<a href="/...">` / `<a href="/?w=...">` navigation links in shell topbar, rail, or extension panels that cause full-document navigation instead of SPA in-place swaps.
- Unscoped `BroadcastReload()` or emitting `Reload: true` from `eventFromSync` / `tenant_runtime.go` / `entry_bridge.go` / `admin_package.go` on `widget/*`, `theme/*`, `bundle/*`, or `profile/*` changes (must emit `CatalogChanged`).
- Hardcoding static chrome text in `page.go` without `data-i18n` attributes (which blocks live language switching without reload).

## Allowed Hard-Reload Exceptions (Exhaustive Allowlist)

1. **Binary self-upgrade** (`internal/server/update.go` / host binary upgrade).
2. **Auth / session switch** (sign-in, sign-out, or account/tenant runtime swap where security context and cookies change).

## Gate Test

```bash
cd sparklore-clients && go test ./internal/server/ -run TestNoForbiddenHardReloads -count=1
```

## Related rules

- Single `Bundle` SSoT & atomic uninstall → `no-zombie-dual-track`
- Orb progressive disclosure & in-place controls → `orb-unified-interface`
