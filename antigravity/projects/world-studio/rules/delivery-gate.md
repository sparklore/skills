---
trigger: model_decision
description: "Acceptance reply format and human gates; wait for 「验收通过」; Chinese reply headings"
---

# Delivery and acceptance

This file only defines how to report and when work counts as done. Coding/testing practice → `engineering`. Charter before complex work → `session-plan`.

**Replies to the user use the Chinese section headings below** (developers operate in Chinese). English here is for the LLM.

## Per-step reply

```markdown
### 本步已完成
- One sentence

### 验收证据
- 命令：`<command already run>`
- 结果：PASS | FAIL — summary

### 验收步骤（可复制）
**前置：** repo root, deps, where accounts come from, which env vars are shell-local only.

1. What to start / not start: process or container names, ports, who is the entry. Note port conflicts. If the project has a local console, name the card, which button, status and port; otherwise give commands.
2. One action per step. When dependent on the previous step, write 「同一终端」 or 「另开终端」.
3. **期望：** exit code, fields, on-page text, log keywords.
4. **若失败：** most likely cause, which log, which step to return to.

### 下一步动作
- FAIL → fix only that, re-run the same command, do not switch topics or advance. Same failure symptom ≤3 repair attempts; then stop, report the blocker and what was tried; do not delete/weaken tests to force green (see `engineering`)
- Same plan unfinished and this stage PASS → next step id
- Whole plan PASS → stop and wait for the user 「验收通过」 (or `LGTM` / 「验收 OK」)
```

One primary instruction per step. Commands already run must still appear in human-reproducible steps. One-line renames / pure formatting may collapse to 1–2 steps but still need observable expectations.

Forbidden: dumping only a start or test command; putting steps only in a doc; asking the user to open a page before the process is confirmed listening; on failure, telling the user to change unrelated inputs.

When the user asks to finish in one go, pauses between steps may be skipped. A stage that is not green does not count as passed; required end-to-end checks for the close-out must not be skipped.

When user acceptance points out a rule blind spot or repeated low-level mistakes: after fixing, ask whether to write it into the matching rule under `.cursor/rules/` or `AGENTS.md` §5; process rules go into `session-plan` / `engineering` / `delivery-gate` etc.

## UI

For user-visible pages: state base URL, menu or route, and the text/columns/buttons that must appear. Pure APIs → command output. Whether a visible entry exists → `visible-entry` only. Visual baseline → `DESIGN.md`.

### Verification loop（先复现再改）

For UI or “behavior visible on the page”: **reproduce first, then edit**.

**Copyable steps:**

1. **起页：** confirm `world-studio` is listening (`http://127.0.0.1:19473/healthz`) or run `make build && ./bin/world-studio`; open `http://127.0.0.1:19473/world` (or the route under change).
2. **复现：** Agent: `cursor-ide-browser` → `browser_navigate` → (if tab exists) `browser_lock` → `browser_snapshot` / screenshot. Record **bad** evidence. Cannot reproduce → **stop without editing**; report 「未能复现」 and steps tried.
3. **再改：** only the located chain; no drive-by refactors.
4. **验证消失：** same entry, same steps; the bad symptom must be gone. Evidence same shape as step 2.

In the report paste: route / entry → reproduce evidence → fix summary → evidence that it no longer reproduces.

## Multiple options

When two or more reasonable next options exist: list pros/cons, recommend exactly one. If more than three, expand only the first three. If the user does not object, follow the recommendation.

Chinese reference (not installed): `zh/delivery-gate.md`
