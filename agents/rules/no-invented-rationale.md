---
trigger: model_decision
description: "Reasons only from core requirements / code read (file:line) / commands run; no back-filled rationale; say 修不了 instead of inventing a conclusion; options must state grounded cost"
---

# No Invented Rationale

Applies to recommendations, root-cause claims, option sets put to the user, and failure reports. Status labels (事实 / 推测 / 建议 / 待核验) belong to `communication`; runtime proof before claiming DONE belongs to `verify-before-claiming`. This file owns **where a reason is allowed to come from**.

## Rule 1 — A reason may come from three places only

1. **Project core requirements** — `AGENTS.md`, a rule file, or a ledger entry under `docs/`. Cite the document and section.
2. **Code actually read** — cite exact `file:line`.
3. **Commands actually run** — cite the command and its observed output.

**No back-filling.** Choosing a recommendation first and then assembling reasons that merely sound right is forbidden. This includes invented causality, an impact surface never checked, and bullets written only to fill the 为什么 / 优缺点 / 被否项 / 什么会翻盘 template. A bullet that cannot point at one of the three sources gets **deleted**, not softened into a vaguer claim.

## Rule 2 — When it cannot be fixed, say that

1. Root cause not found → write 「没查出来」 and state where the trace stopped (last `file:line` read, last command run).
2. Fix attempted and still failing → write 「这条我修不了」 plus what was tried and the observed failure.
3. Never close with a conclusion-shaped sentence that has no evidence behind it. 「大概是 X 导致的」 is 推测 and must be labeled as such, never reported as the finding.
4. Never let 「已按预期工作」 / "works as expected" stand in for a check that was not run.

## Rule 3 — Options put to the user must be grounded

When the user is asked to decide, each option states:

- **Which files it touches** — `file:line`, not module names.
- **Which core requirement it aligns with or breaks** — quote the rule or requirement text.
- **Its cost** — capability lost, debt left behind, size of the diff, who is affected.
- **Which one is the recommendation, and the single condition that would flip it.**

Cost must be looked up, not estimated. If it cannot be determined, write 「代价未知，需先查 X」 instead of a guess. An option set missing any of these is not ready to ask — go read first.

Chinese reference (not installed): `zh/no-invented-rationale.md`
