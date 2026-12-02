# Sparklore Copilot Instructions (Generated from `skills/` SSoT)

> Do not hand-edit this file; regenerate via `skills/sync-tool-rules.sh` and install via `skills/install-local.sh`.

## Authoritative Entry Points
1. Read root `AGENTS.md` (especially §2 repo boundaries, §5 prohibited patterns, §6 Plan-to-Live-Proof gate) before planning or editing.
2. Architecture Hard Gates SSoT: `skills/sparklore-architecture-gates/rules/` (`data-driven`, `no-silent-orchestration`, `no-zombie-dual-track`, `sse-app-like-ux`, `audit-evidence`).
3. Codebase exploration: Use **Graphify** (`graphify query|path|explain`, `graphify update .`) when `graphify-out/graph.json` exists, or `.codegraph/` (`codegraph_explore`). **Never use GitNexus** (retired).

## Mandatory Hard Gates
- **Zero Use-Case Hardcoding (`data-driven`)**: All business workflows, schemas, and interactive boards/forms MUST be 100% data-driven (`QuestFlow` AST + `ud_sync` KV generic `Record` + declarative `WidgetDSL` `body` / `extension_module`). Never add domain Go capabilities, bespoke `/api/<feature>/*` routes, or domain `widgetdsl` kinds; warn the user immediately if asked.
- **No Silent Orchestration (`no-silent-orchestration`)**: Never add hidden retries, prompts, fallback stubs, or orchestration loops in Go/JS without explaining why, benefits, why not QuestFlow, failure UX, and getting explicit 「可以改」 approval.
- **No Zombie / Dual-Track (`no-zombie-dual-track`)**: No dead code kept alive by tests/compat switches, no dual read/write paths, no relocating legacy code disguised as deletion, single `Bundle` SSoT.
- **SSE App-Like UX (`sse-app-like-ux`)**: Preserve `#workspace`, active `Orb`, and shared SSE via `record_delta` / `catalog_changed` / allowlisted `hard_reload`; never use `location.reload()` or unwrapped `<a href>` on normal CRUD, bundle, or i18n updates.
- **Evidence & Live Verification (`verify-before-claiming`, `delivery-gate`, `no-invented-rationale`)**: Trace real `file:line` call chains before planning; never claim completion from compilation or mocks alone; wait for 「验收通过」 between waves.

## Rule Index (Full Texts in `.agents/rules/` & `.claude/rules/`)
- **`architecture`**: Short design first for ownership/txn/auth/cross-service/events/schedulers/cache; no open-ended bridges
- **`audit-evidence`**: 审计证据分级：每条发现标 G1 已确认 / G2 读过链 / G3 推断；G3 不得带预估或波次；差集不是结论
- **`change-record`**: After code/config/script changes: comments (default none), CHANGELOG, copy-pasteable commit message. Skip for pure Q&A
- **`codegraph`**: When .codegraph/ exists, use codegraph_explore for structure before reading files
- **`communication`**: Default reply/doc style (internal STE): one point per sentence, one term per concept, active voice, risks before action, label 事实/推测/建议/待核验
- **`data-driven`**: 数据驱动铁律：禁止业务硬编码、专用路由/capability、往冻结段加行；缺能力先改数据再加通用构件
- **`db-change`**: After migrations, Agent runs this repo's migrate command and syncs schema snapshot; do not only ask the user
- **`delivery-gate`**: Acceptance reply format and human gates; wait for 「验收通过」; Chinese reply headings
- **`dont-read-junk`**: Do not read vendor/build/logs/bulk test dumps
- **`engineering`**: Daily coding: short plan, minimal diff, no over-coding, reuse first, no any bypass, run related tests and fix red checks before ending, no fake verified claims
- **`frontend`**: Follow existing page patterns, tokens, API layer; do not reshape APIs for UI convenience
- **`graphify`**: graphify knowledge graph context
- **`legacy-align`**: When aligning to legacy, preserve cache-key semantics; document behavior diffs
- **`no-fake-data`**: No invented business data; empty is valid; shapes match real samples
- **`no-invented-rationale`**: Reasons only from core requirements / code read (file:line) / commands run; no back-filled rationale; say 修不了 instead of inventing a conclusion; options must state grounded cost
- **`no-silent-orchestration`**: 禁止在 Go/JS 里静默加编排、重试、兜底；动手前必须如实说明为什么、好处、为何不进 QuestFlow
- **`no-zombie-dual-track`**: 禁止僵尸代码与双轨：生产零调用却靠测试/迁移/开关续命；删旧不搬家；单真相源
- **`orb-unified-interface`**: Orb is the unified multi-form/XR-ready interface; keep voice/interaction controls inside Orb via progressive disclosure (zero idle sliders); keep tuning thresholds data-driven (voice-timing-config + synced prefs.voice)
- **`session-plan`**: Charter first; verifiable slices; sign-off with C=是; one wave per chat; filled handoff block
- **`sse-app-like-ux`**: SSE 应用级无刷新体验：三层 SSE 响应式模型（record_delta / catalog_changed / hard_reload）；禁止常规 CRUD/目录变更/切换语言触发整页刷新或未托管导航
- **`sync-privacy-policy`**: Data-driven UserSyncPolicy; Two-Layer Privacy Gate (PolicyFilter + VolatileOverlay ZeroPersist); CME/KG exclusion; fail-closed outbound PII redaction; single-source orbthread/*
- **`system-settings-cloud-sync`**: All system/Admin settings must cloud-sync via Forge PG SSoT (/v1/me/admin/*); closed machine-local exemption list; honest forge_synced status; strict secret hygiene & deploy parity
- **`test-data`**: Short unique test names; delete before close; fail on delete errors; no seed litter
- **`ui-designer`**: Tokens/components first; WCAG AA; checkable numbers; page code is frontend
- **`verify-before-claiming`**: Trace real runtime chain before planning; zero dropped swarm promises or fake shims; live runtime proof + Requirement Proof Table required before claiming done
- **`visible-entry`**: Require uncommented visible entry before API work unless 「强制做这条、不管有没有入口」
