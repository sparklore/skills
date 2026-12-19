---
trigger: model_decision
description: "After code/config/script changes: comments (default none), CHANGELOG, copy-pasteable commit message. Skip for pure Q&A"
---

# Change record

Skip all three sections below for pure Q&A / read-only work with no diff. This file is the single source for comments, CHANGELOG, and commit-message guidance.

Chinese reference (backup only; not installed to live mirrors): `zh/change-record.md`

## Comments

**Default: no comments.** Do not add or rewrite code comments unless they pass the “Allowed only when” gate below. Readable code is the deliverable; comments are not. When in doubt, leave no comment.

If a comment must be written, use **plain speech**: one short sentence, direct, no throat-clearing. Say the footgun or invariant — do not define the type, walk fields, or wrap the point in jargon.

### Prefer types and tests over comments

Express constraints with the type system and tests — clear parameter and return types, enums, immutable values, nullable/optional types, validators, and assertions. Do **not** paper over weak types with comments like "pass a legal value".

Product / architecture **contracts** (docs, ADR, QuestFlow, schemas) live in those documents and in enforceable code/tests — **not** in comments. Do not copy `docs/*` / ADR clauses into `//`.

### Always forbidden (common agent failure modes)

- Restating what the code already does ("iterate the list", "return the result")
- Multi-line essays that restate a type or its fields when names already say it
- Roundabout / academic phrasing when a plain sentence would do
- **Historical narrative** (who said what, which PR, which review, "temporary until later" timelines)
- Promoting **one-off feedback** into a standing rule (anti-example: `// Lauren said not to do this`)
- Step-by-step comments on **hot paths**, frequently changed business branches, or ad-hoc fixes (they rot faster than the code and mislead more)
- Ceremonial function headers or inline notes added to look thorough
- Restating product contracts from docs/ADR ("per docs/27 must…", "ADR-023 forbids…") when the type, test, or document already owns the rule

### Allowed only when all of the following hold

Comments only add what **types and tests cannot express**. Typical content: **why** the restriction exists, concurrency or lifecycle conventions, compatibility promises. State precondition, outcome, and failure mode when those are not obvious from signatures and tests — never restate the code.

Before writing a comment, ask: if this line were deleted, would a future reader misuse the API or hit a known footgun within months? Write it only if the answer is yes — and only if **all** of these are true:

1. Types and tests cannot already enforce or demonstrate the point
2. The surrounding code is expected to be **rarely changed** (stable surface), not a walkthrough of this change
3. One short plain sentence for **why** (or concurrency / lifecycle / compatibility) — never what/how, never a person's name, never a specific PR, never a pasted docs/ADR paragraph

Allowed shape: `// CAS: final failure must return error; never swallow as success`  
Forbidden shapes: `// per Lauren's review` / `// fix yesterday's nil deref` / `// docs/27: perpetual may omit output` / long field-by-field type essays

Skip comments on getters, pure pass-throughs, and fragments that already match the surrounding pattern.

If the user **explicitly** asks in the same message to comment a specific place, add only that place — keep it plain and short; historical narrative and docs-contract copies remain forbidden.

## CHANGELOG

When the repo has `CHANGELOG.md`, append under `[未发布]` or `[Unreleased]`. Write the entry in Chinese: module, what changed, 1–3 key paths. Docs/rules-only → docs or maintenance subsection. Skip if the file does not exist.

## Commit message (draft only; do not commit / push)

```text
<type>(optional-scope): <Chinese summary>
```

type: `feat` `fix` `docs` `style` `refactor` `perf` `chore` `test`. Summary ≈ 50 characters, no trailing period. Separate repos → separate messages. If mixed with unrelated uncommitted work, note which files to stage. Theme must match this round's CHANGELOG entry.

The subject says what is different now for someone who reads the code or doc. Never describe the editing act or repeat the user's style feedback (anti-examples: 「精简说明」, 「改成大白话」, 「更正文档」). Example: 「列出撤销和结算时可能丢记录的写入」.

Commit the same passage once, after its wording is settled. Do not stack commits that only rewrite it.
