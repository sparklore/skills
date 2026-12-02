# Antigravity Team Sync Pack (`sparklore/skills`)

本目录用于让团队里同样使用 **Google Antigravity（App + `agy` CLI）** 的成员一键对齐整套配置，包含：
- **全局规则与 CLI 工具栏**（4 条轻量全局规则、`statusline.sh` 缓存命中率 + 配额倒计时、`title.sh`、`settings.template.json`、`spec-engineering-workflow` 与 `writing-and-agent-ops` 自定义插件）
- **项目级 `.agents/` 配置包**（`Sparklore/workspace` 多仓父目录、`sparklore-forge`、`sparklore-clients`、`world-studio`、`Lab/dao`、`wt-atelier-commerce`）
- **推荐插件与模型配置清单**（`manifests/plugins-and-skills.json`）

> ⚠️ 仓库分支提示：最新共享规则与本目录在 **`dev`** 分支；`install-local.sh` 保持只写单个项目根，而全套全局 + 多仓同步请使用本目录的 **`SYNC_PROMPT.md`** 或 **`sync-antigravity.sh`**。
> 🛡️ 防误扫设计：`antigravity/projects/` 内的模板统一使用 `AGENTS.template.md` 与 `rules/`（而不是字面 `AGENTS.md` 或 `.agents/rules/`），避免 `skills/` 检出在仓库内时被 Antigravity 误扫为常驻规则；配合 `.antigravityignore` 隔离 `wt-*/`、`skills/`、`.claude/` 与 `.cursor/`，确保工作区远低于 20K rules token 预算。

---

## 快速同步方式（二选一）

### 方式 A：直接发 1 段 Prompt 给同事的 Antigravity（推荐，零心智负担）

打开 [`SYNC_PROMPT.md`](SYNC_PROMPT.md)，把里面的 `<prompt>...</prompt>` 复制发给同事的 Antigravity（App 或 `agy` CLI）。Agent 会先扫描本机与工作区路径、列出计划并等待确认 `yes`，再自动完成同步与自检。

### 方式 B：直接跑脚本

先用 `--dry-run` 预览将要写入的文件，再实际执行：

```bash
# 1) 预览（不写磁盘）
./antigravity/sync-antigravity.sh --dry-run --all \
  --workspace=/path/to/Sparklore/workspace \
  --dao=/path/to/Lab/dao

# 2) 实际同步（--git-exclude 会把本地 .antigravityignore / .agents/plugins 等写入 .git/info/exclude，保持 git status 干净）
./antigravity/sync-antigravity.sh --all \
  --workspace=/path/to/Sparklore/workspace \
  --dao=/path/to/Lab/dao \
  --git-exclude

# 3) 可选：补充安装 Stitch / Logo / UI 上游 skills
./antigravity/sync-antigravity.sh --install-upstream
```

---

## 收录内容清单

| 层级 | 目录 / 文件 | 用途说明 |
|---|---|---|
| **Global Rules** | [`global/rules/`](global/rules/) | `~/.gemini/config/rules/01..04.md`（`always_on` 仅 `4,160 B`：Live-Proof、Read-Before-Edit、Swarm/模型预算、CJK IME 守卫、shell/git 安全） |
| **CLI HUD & Settings** | [`global/cli/`](global/cli/) | `statusline.sh`（显示 `C:xx%` 实时 KV Cache 命中率与 `Q:xx%(XhYm)` 配额重置倒计时）、`title.sh`、可移植 `settings.template.json` |
| **Global Plugins** | [`global/plugins/`](global/plugins/) | 轻量自定义插件：`spec-engineering-workflow`（`192 KB`）与 `writing-and-agent-ops`（`344 KB`） |
| **Plugin & Skill Manifest** | [`manifests/plugins-and-skills.json`](manifests/plugins-and-skills.json) | 官方 Marketplace 插件清单、`npx skills add` 上游命令（避免在 git 存 ~50 MB 图片/SVG 资源）及重复插件避坑清单 |
| **Sparklore Workspace** | [`projects/sparklore-workspace/`](projects/sparklore-workspace/) | 父目录 `AGENTS.md`、`CLAUDE.md`、`.antigravityignore`、`workspace-guideline.md`、`multi_repo_sync_and_health.py`、`sparklore-engineering` 插件（已将 GitNexus 更新为 Graphify） |
| **Forge & Clients** | [`projects/sparklore-forge/`](projects/sparklore-forge/) · [`projects/sparklore-clients/`](projects/sparklore-clients/) | 各仓 `.antigravityignore`，配合根目录 `./install-local.sh` 安装 **三档 `trigger:`** 的 `.agents/rules/*.md`（`always_on` 仅 `graphify`，总计 `< 2 KB`，彻底避开 20K token 截断）与 `vendor/` 技能 |
| **World Studio** | [`projects/world-studio/`](projects/world-studio/) | 20 条三档 `.agents/rules/*.md`（`always_on` 仅 `4,531 B`）、`.antigravityignore`、`lookdev_qc_gate.py`、`AGENTS.companion.patch.md` |
| **Lab / DAO** | [`projects/lab-dao/`](projects/lab-dao/) | `AGENTS.md`、`.antigravityignore`、2 条作用域规则（四角色世界 / 单 SPV 隔离 / UI 规范）、`hyperframes-video-studio` 插件 |
| **Atelier Worktree** | [`projects/wt-atelier-commerce/`](projects/wt-atelier-commerce/) | `atelier-design-guardrails.md` 门店视觉隔离规则 |

---

## Antigravity App 与环境建议

1. **Orchestrator 思考档位（App → `Settings → Models → Orchestrator Settings`）**：
   - 日常推荐：**Planner = `Gemini 4 Neon (High)`**，**Executor = `Gemini 4 Hydrogen (High)` 或 `Medium`**。
   - 原因：Orchestrator 会在每轮消息前、Executor 遇到阻滞和阶段复查时反复调用 Planner；常驻开 `XHigh` 会成倍消耗配额，建议把 `XHigh` / `Carbon` 留给复杂架构、评测和深度调试会话。
2. **避免 Skill 上下文溢出**：
   - 保持 `google-developer-knowledge` 禁用（与 `google-cloud-developer` 重叠）；不要把插件内已提供的 skill 重复安装到 `~/.agents/skills/`。
3. **本机 CLI 工具链**：
   - 建议安装 `brew install ripgrep gh`，并在 `~/.zshrc` 里确保 `/opt/homebrew/bin` 与 Homebrew Python 排在 `/Library/Developer/CommandLineTools/usr/bin` 之前。
