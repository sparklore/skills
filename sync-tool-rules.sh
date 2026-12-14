#!/usr/bin/env bash
# Regenerate skills/{claude,cursor,agents,copilot} rule packs from SSoT.
# SSoT:
#   - 四闸与 SSE 铁律: sparklore-architecture-gates/rules/*.md
#   - 其余共享规则: claude/rules/*.md（不含闸规则；无 Cursor/Antigravity frontmatter）
#   - Graphify 规则: overlays/graphify.md（生成到 cursor + agents + copilot）
#   - Claude 专用: claude/rules/worktree.md（不生成到 cursor / agents）
# Usage:
#   ./sync-tool-rules.sh
#   ./sync-tool-rules.sh --check
#   ./sync-tool-rules.sh --install-local [--project-root=PATH]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
export SYNC_TOOL_RULES_ROOT="$ROOT"
export SYNC_TOOL_RULES_FORGE="$(cd "$ROOT/.." && pwd)"
exec python3 - "$@" <<'PY'
import os, re, sys, pathlib, shutil

ROOT = pathlib.Path(os.environ["SYNC_TOOL_RULES_ROOT"])
FORGE = pathlib.Path(os.environ["SYNC_TOOL_RULES_FORGE"])
GATES_DIR = ROOT / "sparklore-architecture-gates" / "rules"
CLAUDE_DIR = ROOT / "claude" / "rules"
CURSOR_DIR = ROOT / "cursor" / "rules"
AGENTS_DIR = ROOT / "agents" / "rules"
COPILOT_DIR = ROOT / "copilot"
OVERLAYS = ROOT / "overlays"

GATES = {
    "audit-evidence",
    "data-driven",
    "no-silent-orchestration",
    "no-zombie-dual-track",
}

EXTRA_GATE_RULES = {
    "sse-app-like-ux",
}

ALL_GATE_RULES = GATES | EXTRA_GATE_RULES

DESC = {
    "architecture": "Short design first for ownership/txn/auth/cross-service/events/schedulers/cache; no open-ended bridges",
    "change-record": "After code/config/script changes: comments (default none), CHANGELOG, copy-pasteable commit message. Skip for pure Q&A",
    "communication": "Default reply/doc style (internal STE): one point per sentence, one term per concept, active voice, risks before action, label 事实/推测/建议/待核验",
    "codegraph": "When .codegraph/ exists, use codegraph_explore for structure before reading files",
    "db-change": "After migrations, Agent runs this repo's migrate command and syncs schema snapshot; do not only ask the user",
    "delivery-gate": "Acceptance reply format and human gates; wait for 「验收通过」; Chinese reply headings",
    "dont-read-junk": "Do not read vendor/build/logs/bulk test dumps",
    "engineering": "Daily coding: short plan, minimal diff, no over-coding, reuse first, no any bypass, run related tests and fix red checks before ending, no fake verified claims",
    "frontend": "Follow existing page patterns, tokens, API layer; do not reshape APIs for UI convenience",
    "graphify": "graphify knowledge graph context",
    "legacy-align": "When aligning to legacy, preserve cache-key semantics; document behavior diffs",
    "no-fake-data": "No invented business data; empty is valid; shapes match real samples",
    "orb-unified-interface": "Orb is the unified multi-form/XR-ready interface; keep voice/interaction controls inside Orb via progressive disclosure (zero idle sliders); keep tuning thresholds data-driven (voice-timing-config + synced prefs.voice)",
    "no-invented-rationale": "Reasons only from core requirements / code read (file:line) / commands run; no back-filled rationale; say 修不了 instead of inventing a conclusion; options must state grounded cost",
    "session-plan": "Charter first; verifiable slices; sign-off with C=是; one wave per chat; filled handoff block",
    "sse-app-like-ux": "SSE 应用级无刷新体验：三层 SSE 响应式模型（record_delta / catalog_changed / hard_reload）；禁止常规 CRUD/目录变更/切换语言触发整页刷新或未托管导航",
    "sync-privacy-policy": "Data-driven UserSyncPolicy; Two-Layer Privacy Gate (PolicyFilter + VolatileOverlay ZeroPersist); CME/KG exclusion; fail-closed outbound PII redaction; single-source orbthread/*",
    "system-settings-cloud-sync": "All system/Admin settings must cloud-sync via Forge PG SSoT (/v1/me/admin/*); closed machine-local exemption list; honest forge_synced status; strict secret hygiene & deploy parity",
    "test-data": "Short unique test names; delete before close; fail on delete errors; no seed litter",
    "ui-designer": "Tokens/components first; WCAG AA; checkable numbers; page code is frontend",
    "verify-before-claiming": "Trace real runtime chain before planning; zero dropped swarm promises or fake shims; live runtime proof + Requirement Proof Table required before claiming done",
    "visible-entry": "Require uncommented visible entry before API work unless 「强制做这条、不管有没有入口」",
}
# Gate descriptions are owned by the gates skill; sync-adapters.sh installs after us and would overwrite any copy here.
for _m in re.finditer(r"^DESC_(\w+)='(.*)'$", (ROOT / "sparklore-architecture-gates" / "sync-adapters.sh").read_text(), re.M):
    DESC[_m.group(1).replace("_", "-")] = _m.group(2)

# Antigravity 3-tier activation policy (keeps aggregate always_on well under the 20,000-token cap):
#   - always_on: Graphify navigation + the five architecture gates + verify-before-claiming (must be present while a plan is being discussed, before any file is touched)
#   - glob: file-scoped domain rules (0 tokens until matching files are touched)
#   - model_decision: task/process rules (progressive disclosure via description)
AGENTS_TRIGGER = {
    "graphify": ("always_on", None),
    "audit-evidence": ("always_on", None),
    "data-driven": ("always_on", None),
    "no-silent-orchestration": ("always_on", None),
    "no-zombie-dual-track": ("always_on", None),
    "sse-app-like-ux": ("always_on", None),
    "verify-before-claiming": ("always_on", None),
    "frontend": ("glob", "*.html, *.css, *.js, *.jsx, *.ts, *.tsx, *.templ"),
    "ui-designer": ("glob", "*.html, *.css, *.js, *.jsx, *.ts, *.tsx, *.templ"),
    "db-change": ("glob", "*sql*, *migrat*, *schema*"),
    "test-data": ("glob", "*_test.go, *.test.js, *.test.ts, *.spec.ts"),
    "orb-unified-interface": ("glob", "*orb*, *voice*, *companion*, *ext-quest*"),
    "system-settings-cloud-sync": ("glob", "*admin*, *setting*, *system_model*, *config*, *prefs*"),
    "sync-privacy-policy": ("glob", "*sync*, *privacy*, *redact*, *policy*, *ud_*, *volatile*"),
    "visible-entry": ("glob", "*server*, *handler*, *route*, *api*, *http*"),
}

CLAUDE_README = """# Claude 规则包（远程仓备份里的源）

- **四闸与 SSE 铁律**：SSoT 在 `../../sparklore-architecture-gates/rules/`；本目录同名文件由 `sync-tool-rules.sh` 生成，禁止手改。
- **其余 `.md`**：非闸 SSoT（纯 Markdown，不要加 Cursor/Antigravity frontmatter）。**执行正文为英文**；用户触发词保留中文（如「验收通过」「可以改」「C=是」「豁免」）。
- **`zh/`**：中文参考备份，**不**安装到活镜像；Agent 只读顶层英文 `.md`。
- **`worktree.md`**：仅 Claude。
- 活镜像只写「项目根」：`<project>/.claude/rules`（与 `.cursor/rules`、`.agents/rules` 一致）。**不写** `~/.claude` / `~/.cursor` / `~/.gemini`。安装：`../../install-local.sh [--project-root=PATH]`。
- 活镜像里的 `paths:` frontmatter 由安装时生成（glob 取自 `AGENTS_TRIGGER`，裸模式按 basename 匹配）：带 `paths` 的规则只在碰到匹配文件时加载，不占会话启动常驻。本目录的 SSoT 仍是纯正文。
"""

CURSOR_README = """# Cursor 规则包（生成物）

本目录由 `../../sync-tool-rules.sh` 生成，禁止手改。`skills/` 整仓是远程备份；Agent 读的是项目活镜像：

- `<project>/.cursor/rules`

与 `<project>/.claude/rules`、`<project>/.agents/rules` 条文一致。**不写**用户全局 `~/.cursor`。安装：`../../install-local.sh [--project-root=PATH]`。
"""

AGENTS_README = """# Antigravity 规则包（生成物）

本目录由 `../../sync-tool-rules.sh` 生成，禁止手改。活镜像只写项目根 `<project>/.agents/rules/*.md`（全局与跨仓套件见 `../../antigravity/`）。
采用三档触发（`always_on` / `glob` / `model_decision`）：`always_on` 给 `graphify`、`verify-before-claiming` 与五条架构闸（`data-driven` / `no-silent-orchestration` / `no-zombie-dual-track` / `sse-app-like-ux` / `audit-evidence`；两仓活镜像另保留常驻的 `worktree`），其余按 `glob` / `model_decision`；常驻规则须远低于 Antigravity 20,000-token 上限与单文件 24 KB 上限。
安装：`../../install-local.sh [--project-root=PATH]`。
"""


def body_of(text: str) -> str:
    if text.startswith("---"):
        parts = text.split("---", 2)
        if len(parts) >= 3:
            text = parts[2].lstrip("\n")
    if text and not text.endswith("\n"):
        text += "\n"
    return text


def mdc(desc: str, body: str) -> str:
    if body and not body.endswith("\n"):
        body += "\n"
    return f"---\ndescription: {desc}\nalwaysApply: true\n---\n\n{body}"


def ag_rule(name: str, desc: str, body: str) -> str:
    if body and not body.endswith("\n"):
        body += "\n"
    trigger, globs = AGENTS_TRIGGER.get(name, ("model_decision", None))
    safe_desc = desc.replace('"', '\\"')
    lines = ["---", f"trigger: {trigger}", f'description: "{safe_desc}"']
    if globs:
        lines.append(f'globs: "{globs}"')
    lines.append("---")
    return "\n".join(lines) + "\n\n" + body


# Claude Code 只认 rule frontmatter 的 paths；无 paths 的规则每次会话启动全文常驻。
# 这几条判的是「怎么说话 / 何时算做完」，与文件类型无关，给了 paths 反而在最需要时不在场。
CLAUDE_ALWAYS = frozenset({"verify-before-claiming"})


def claude_rule(name: str, body: str) -> str:
    if body and not body.endswith("\n"):
        body += "\n"
    trigger, globs = AGENTS_TRIGGER.get(name, ("model_decision", None))
    if trigger != "glob" or not globs or name in CLAUDE_ALWAYS:
        return body
    pats = ", ".join(f'"{g}"' for g in (s.strip() for s in globs.split(",")) if g)
    return f"---\npaths: [{pats}]\n---\n\n{body}"


def build_copilot_instructions(rule_names: list[str]) -> str:
    rows = "\n".join(f"- **`{n}`**: {DESC[n]}" for n in rule_names)
    return f"""# Sparklore Copilot Instructions (Generated from `skills/` SSoT)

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
{rows}
"""


def write_or_check(path: pathlib.Path, content: str, check: bool) -> bool:
    if check:
        if not path.is_file() or path.read_text() != content:
            print(f"DRIFT {path}", file=sys.stderr)
            return False
        return True
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content)
    print(f"wrote {path}")
    return True


def main() -> int:
    check = "--check" in sys.argv[1:]
    install = "--install-local" in sys.argv[1:]
    project_root = FORGE
    unknown = []
    for a in sys.argv[1:]:
        if a in ("--check", "--install-local"):
            continue
        if a.startswith("--project-root="):
            raw = a.split("=", 1)[1]
            p = pathlib.Path(raw).expanduser().resolve()
            if not p.is_dir():
                print(f"invalid --project-root: {raw}", file=sys.stderr)
                return 1
            project_root = p
            continue
        unknown.append(a)
    if unknown:
        print(f"unknown arg: {unknown[0]}", file=sys.stderr)
        print("usage: sync-tool-rules.sh [--check] [--install-local] [--project-root=PATH]", file=sys.stderr)
        return 1

    ok = True
    generated_names = []

    # 1) 四闸与 SSE 铁律全文进三包（不省略条文）
    for name in sorted(ALL_GATE_RULES):
        src = GATES_DIR / f"{name}.md"
        if not src.is_file():
            print(f"missing gate SSoT: {src}", file=sys.stderr)
            return 1
        body = body_of(src.read_text())
        ok &= write_or_check(CLAUDE_DIR / f"{name}.md", body, check)
        ok &= write_or_check(CURSOR_DIR / f"{name}.mdc", mdc(DESC[name], body), check)
        ok &= write_or_check(AGENTS_DIR / f"{name}.md", ag_rule(name, DESC[name], body), check)
        generated_names.append(name)

    # 2) 共享非闸：claude SSoT → 去 frontmatter；生成 cursor + agents
    for src in sorted(CLAUDE_DIR.glob("*.md")):
        name = src.stem
        if name in ("README",) or name in ALL_GATE_RULES or name == "worktree":
            continue
        body = body_of(src.read_text())
        if name not in DESC:
            print(f"missing DESC for {name}", file=sys.stderr)
            return 1
        if check:
            if src.read_text() != body:
                print(f"DRIFT {src} (frontmatter/body)", file=sys.stderr)
                ok = False
        else:
            if src.read_text() != body:
                src.write_text(body)
                print(f"normalized {src}")
        ok &= write_or_check(CURSOR_DIR / f"{name}.mdc", mdc(DESC[name], body), check)
        ok &= write_or_check(AGENTS_DIR / f"{name}.md", ag_rule(name, DESC[name], body), check)
        generated_names.append(name)

    # 3) Graphify overlay -> cursor + agents
    gsrc = OVERLAYS / "graphify.md"
    if not gsrc.is_file():
        print(f"missing {gsrc}", file=sys.stderr)
        return 1
    gbody = body_of(gsrc.read_text())
    ok &= write_or_check(CURSOR_DIR / "graphify.mdc", mdc(DESC["graphify"], gbody), check)
    ok &= write_or_check(AGENTS_DIR / "graphify.md", ag_rule("graphify", DESC["graphify"], gbody), check)
    generated_names.append("graphify")

    # 4) 不应有 worktree.mdc / worktree.md
    for forbidden in (CURSOR_DIR / "worktree.mdc", AGENTS_DIR / "worktree.md"):
        if forbidden.exists():
            if check:
                print(f"DRIFT unexpected {forbidden}", file=sys.stderr)
                ok = False
            else:
                forbidden.unlink()
                print(f"removed {forbidden}")

    # 5) Thin Copilot adapter
    ok &= write_or_check(
        COPILOT_DIR / "copilot-instructions.md",
        build_copilot_instructions(sorted(set(generated_names))),
        check,
    )

    ok &= write_or_check(CLAUDE_DIR / "README.md", CLAUDE_README if CLAUDE_README.endswith("\n") else CLAUDE_README + "\n", check)
    ok &= write_or_check(CURSOR_DIR / "README.md", CURSOR_README if CURSOR_README.endswith("\n") else CURSOR_README + "\n", check)
    ok &= write_or_check(AGENTS_DIR / "README.md", AGENTS_README if AGENTS_README.endswith("\n") else AGENTS_README + "\n", check)

    if check:
        if not ok:
            print("sync-tool-rules --check FAILED", file=sys.stderr)
            return 1
        print("sync-tool-rules --check OK")
        return 0

    if install:
        # 只写项目根；skills/ 仓内文件只是远程备份，不是运行时真相。不写 ~/.claude / ~/.cursor / ~/.gemini。
        print(f"sync-tool-rules project-root={project_root}")
        rule_targets = [
            ("claude-rules-project", project_root / ".claude" / "rules", CLAUDE_DIR, "md"),
            ("cursor-rules-project", project_root / ".cursor" / "rules", CURSOR_DIR, "mdc"),
            ("agents-rules-project", project_root / ".agents" / "rules", AGENTS_DIR, "ag"),
        ]
        for label, dest, src_dir, kind in rule_targets:
            dest.mkdir(parents=True, exist_ok=True)
            if kind == "md":
                for p in src_dir.glob("*.md"):
                    if p.name == "README.md":
                        continue
                    (dest / p.name).write_text(claude_rule(p.stem, body_of(p.read_text())))
            elif kind == "mdc":
                for p in src_dir.glob("*.mdc"):
                    shutil.copy2(p, dest / p.name)
                shutil.copy2(src_dir / "README.md", dest / "README.md")
            elif kind == "ag":
                for p in src_dir.glob("*.md"):
                    if p.name == "README.md":
                        continue
                    shutil.copy2(p, dest / p.name)
                for obsolete in ("worktree.md", "engineering-guardrails.md"):
                    old_p = dest / obsolete
                    if old_p.exists():
                        old_p.unlink()
                        print(f"removed obsolete {old_p}")
            print(f"installed {label} -> {dest}")

        gh_dir = project_root / ".github"
        gh_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy2(COPILOT_DIR / "copilot-instructions.md", gh_dir / "copilot-instructions.md")
        print(f"installed copilot-instructions -> {gh_dir / 'copilot-instructions.md'}")

    print("done.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
PY
