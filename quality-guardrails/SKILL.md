---
name: quality-guardrails
description: >-
  On-demand report template for a coding change: Plan, file-by-file Changes,
  Tests/verification with PASS/FAIL, and the anti-fake-test list. Use when
  the user asks for the quality report, 质量汇报, or /quality-guardrails.
disable-model-invocation: true
---

# Quality Guardrails（汇报模板）

短约束在规则 `engineering`。验收怎么写在规则 `delivery-gate`。本 skill 只给汇报格式，点名才用。

## Output Format

1) Plan（bullet）：范围、数据流、edge cases、**NOT be changed**
2) Changes（file-by-file）：Minimal, localized diffs
3) Tests/verification：怎么跑，以及已经执行的 PASS / FAIL
4) Notes（仅必要时）

## 阶段门禁

- 需求不清：编码前先澄清，最多 3 个问题。禁止猜着实现。
- 一阶段未 PASS，不进下一阶段。FAIL 先定位，再同命令重跑。
- 禁止造假过测：删测、空断言、弱化断言、`skip` / `t.Skip` / `Only`、改期望迁就实现、口头「应该过」。
- 全量套件只在 Charter 或用户点名时跑。没点名就跑全库，不算这一阶段的要求。
- 不可自动化时给可勾选的手动清单，禁止空话。

## 整单

按 `delivery-gate` 写验收证据。用户要验收门时用 skill `acceptance-gate`。
