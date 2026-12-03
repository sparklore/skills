# Antigravity 规则包（生成物）

本目录由 `../../sync-tool-rules.sh` 生成，禁止手改。活镜像只写项目根 `<project>/.agents/rules/*.md`（全局与跨仓套件见 `../../antigravity/`）。
采用三档触发（`always_on` / `glob` / `model_decision`），确保常驻规则远低于 Antigravity 20,000-token 上限与单文件 24 KB 上限。
安装：`../../install-local.sh [--project-root=PATH]`。
