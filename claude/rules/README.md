# Claude 规则包（远程仓备份里的源）

- **四闸与 SSE 铁律**：SSoT 在 `../../sparklore-architecture-gates/rules/`；本目录同名文件由 `sync-tool-rules.sh` 生成，禁止手改。
- **其余 `.md`**：非闸 SSoT（纯 Markdown，不要加 Cursor/Antigravity frontmatter）。**执行正文为英文**；用户触发词保留中文（如「验收通过」「可以改」「C=是」「豁免」）。
- **`zh/`**：中文参考备份，**不**安装到活镜像；Agent 只读顶层英文 `.md`。
- **`worktree.md`**：仅 Claude。
- 活镜像只写「项目根」：`<project>/.claude/rules`（与 `.cursor/rules`、`.agents/rules` 一致）。**不写** `~/.claude` / `~/.cursor` / `~/.gemini`。安装：`../../install-local.sh [--project-root=PATH]`。
- 活镜像里的 `paths:` frontmatter 由安装时生成（glob 取自 `AGENTS_TRIGGER`，裸模式按 basename 匹配）：带 `paths` 的规则只在碰到匹配文件时加载，不占会话启动常驻。本目录的 SSoT 仍是纯正文。
