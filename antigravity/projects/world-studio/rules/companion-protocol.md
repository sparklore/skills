---
trigger: glob
description: "Companion Protocol v1 wire parity across World Studio and Sparklore Orb Companion"
globs: "pkg/worldhost/companion*.go, internal/web/static/*companion*.js, internal/web/static/world/*companion*.js, internal/web/static/review-overlay.js"
---

# Companion Protocol v1 Parity

1. **Shared Wire Schema (`Companion Protocol v1`):** `pkg/worldhost/companion.go` MUST maintain wire-protocol parity with `sparklore-forge/companion` (`sessions`, `events` SSE, `state`, `capture` / `CaptureEnvelope`, `command` with data-driven `modes` / `allowedActions`, `reviews`, and `reviews/status`) so mobile Companion clients and Sparklore embed bridges operate against a single session/SSE/capture contract without bespoke forks.
2. **Standalone MIT/Apache-2.0 Boundary Preserved:** Keep `world-studio` standalone-buildable (`go.mod` runtime dependencies strictly MIT / Apache-2.0 per `AGENTS.md` §5 #2); align via wire protocol and stdlib-clean types rather than pulling database/broker dependencies into `world-studio`.
3. **Role Isolation & Public Mode Lockdown:**
   - `-mode public` MUST return `404` on all `/companion`, `/review`, and `/api/world/companion/*` routes.
   - Session tokens MUST use constant-time comparison (`subtle.ConstantTimeCompare`), and `review` tokens MUST remain strictly read-only for director/world state (never mutating `world_manifest.json` directly; review pins enter the session queue only).
4. **Docs Sync:** Any route or payload addition on `/api/world/companion/*` MUST update `docs/HTTP_API.md` and `docs/MODULE_MAP.md` and pass `make check-docs`.
