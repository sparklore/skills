# AGENTS.md — RWA / DAO Ecosystem Platform (`Lab/dao`)

> Concise workspace entry point. Full design system & product specs live in [`DESIGN.md`](DESIGN.md), [`PRODUCT.md`](PRODUCT.md), and [`docs/INSTITUTIONAL_MECHANISM_DESIGN.md`](docs/INSTITUTIONAL_MECHANISM_DESIGN.md).

## 1. Architecture & 4 Role-Authentic Worlds

1. **Wealth / Investor World (`/`, `/markets`, `/launchpad`, `/portfolio`, `/exchange/{symbol}`, `/sandbox`, `/map`, `/vision`, `/simulator`, `/credit-shield`, `/marketplace`)**:
   - Investors care about yield source, downside protection, valuation spread, liquidity, and net worth — never expose raw smart-contract plumbing unless in explicit Technical X-Ray mode.
2. **Showroom / Consumer World (`/showroom/*`)**:
   - Non-crypto guests, collectors, and club hosts (`hospitality-01`, `fine-art-01`, `interactive-ip-01`). **Zero blockchain jargon** and **zero admin controls** on customer-facing showroom pages.
3. **Single-SPV Issuer World (`project_admin`)**:
   - Strict **single-SPV isolation**: each issuer manages only their own SPV company's fundraising, Smart POs, staked QC/KOL bounties, and treasury locks — never leak other SPVs' data or platform governance controls.
4. **System Admin & Compliance World (`/system-admin`)**:
   - Non-custodial RBAC (`system_admin`, `compliance`), SPV listings, composable `ArchetypeTemplate` categories, KYC/wallet recovery, `CORE-INDEX` distributions, and solvency/ZKP audits.

## 2. Hard Invariants

- **Non-Custodial RBAC & Single-SPV Isolation**: Verify role and SPV ownership server-side on every handler; never rely on UI-hidden buttons for authorization.
- **No Uncommitted Build Binaries**: Never commit compiled Go binaries (`./dashboard`), local `data/`, or `.env`.
- **Self-Hosted Compose Hygiene**: Keep `hardhat` RPC localhost-bound (`127.0.0.1:8545:8545`); pass `RWA_BRAND_NAME` and `GEMINI_API_KEY` via env.
- **Templ Parity**: After editing any `*.templ` file, regenerate `*_templ.go` (`templ generate`) and run `go test ./...` before declaring done.
- **Demo Reset & Live Proof**: Every interactive simulator/demo state must expose a clean reset control; verify live HTTP responses and responsive layouts (`390x844` + desktop) before claiming completion.
