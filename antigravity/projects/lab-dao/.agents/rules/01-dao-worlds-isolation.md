---
trigger: always_on
description: "Enforce 4 role-authentic worlds, single-SPV isolation, zero-jargon showroom, and non-custodial RBAC in Lab/dao."
---

# Lab/dao Domain & Isolation Invariants

1. **Zero-Jargon Showroom**: Customer `/showroom/*` views must use warm real-world hospitality/collector/club language — zero crypto/blockchain jargon and zero issuer/system admin controls.
2. **Single-SPV Isolation**: `project_admin` endpoints and queries MUST scope strictly to the operator's assigned SPV; never leak cross-SPV records or platform-wide governance.
3. **Non-Custodial RBAC**: Enforce role checks (`investor`, `customer`, `project_admin`, `system_admin`, `compliance`) in Go handlers; never trust client-side role toggles without server-side guardrails.
4. **Regenerate & Test**: Any edit to `internal/web/views/*.templ` requires regenerating `*_templ.go` and running `go test ./...`.
