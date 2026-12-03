# EGM 使用

## 作用

EGM 是编码助手插件。先写设计，你同意后再改代码。

Elephant 按项目、需求和已定事项起草。Goldfish 看不到先前对话，只读该文档及其引用的源码，标出未写明却已当成定论的前提。取舍由你定。审查不代替测试，也不代替你的判断。

## 何时用

下一步未定，或已写的设计与代码、另一份规则对不上。审查必须新开子代理。开不出就停，不要在同一段对话里接着改。

| 情况 | 命令 |
|---|---|
| 新能力有取舍，尚无可执行设计 | `egm-brainstorm`，认可简报后 `egm-draft`、`egm-review` |
| 已有设计、PRD 或规则，要对照代码或另一份规则 | `egm-review` 或 `egm-review-loop` |
| 设计目录可能与当前代码分叉 | `egm-drift-report` |
| 拟议修法违反已有设计（静默改写、新业务路由、轮询代替 SSE） | 先 `egm-review` 该设计。不要先写代码 |
| 审查报告已落盘，逐条决定改不改 | `egm-resolve` |
| 已有目录缺 README | `egm-bootstrap`。底稿须人再看 |

不用：改法已写明，只差改调用方或分批。单点 bug 能直接对上现有代码。没有新症状，只把已收口的设计再跑一遍。

## 产物与路径

产物写在当前会话的工作目录：`concepts_brief.md` → `design_draft.md` → 你点头后收入该仓 `docs/designs/`。

两仓并列。目录名固定为 `sparklore-forge` 与 `sparklore-clients`，父目录因人而异。会话开在哪个仓，审查者就读哪个仓。审 clients 的实现，就在 `sparklore-clients` 开会话。forge 文件写 `../sparklore-forge/...`，clients 文件写 `../sparklore-clients/...`。不写本机绝对路径。

## 命令

技能不自动触发。不要把单个 `SKILL.md` 拷进仓库。技能要读同一套包里的 `agents/`、`resources/`、`docs/`。

| 宿主 | 会话 | 调用 |
|---|---|---|
| Cursor | 对应仓的 Agent 会话 | `/egm-brainstorm` |
| Claude Code | 桌面 Code 会话，或终端 `claude`。工作目录为 forge 或 clients。普通聊天没有这些命令 | `/egm:egm-brainstorm` |
| Antigravity | 完全退出再打开。插件列表确认有 `egm`。独立 IDE 开不了新子代理，审查会停 | `/egm:egm-brainstorm` |
| Codex | 未装斜杠 | 技能选择器里选名字，不加 `/egm:`。正文照抄下文 |

Cursor 只有它说找不到技能文件时，补 `EGM_ROOT: ~/.cursor/plugins/local/egm`。Antigravity 菜单里没有斜杠时，命令改为：`读 ~/.gemini/config/plugins/egm/skills/<命令名>/SKILL.md 并按它执行。` Claude 读插件时允许 `~/.claude/plugins/cache/egm/egm/0.1.1/` 下的 `agents`、`docs`、`resources`、`skills`。

| 命令 | 产出 |
|---|---|
| `egm-brainstorm` | 把想法谈成 `concepts_brief.md` |
| `egm-draft` | 按当前简报写成 `design_draft.md`，每节停下来等你改 |
| `egm-review` | 分阶段审一份设计或说明 |
| `egm-resolve` | 处理审查报告里的意见 |
| `egm-drift-report` | 对比一个设计目录和当前代码 |
| `egm-bootstrap` | 给已有目录补 README，人还要再看 |
| `egm-lite` | 小改、修 bug。先有明确症状再用 |
| `egm-review-loop` | 审 PRD、规则这类非实现规格 |

下文示例用 Cursor 写法。Claude 与 Antigravity 在命令前加 `egm:`。Codex 只抄空格后的正文。

### forge

```text
/egm-brainstorm 用户在 Orb 语音会话中切换 workspace。进行中的语音和对话必须留在原来的 workspace。catalog_changed 不能拆掉这个会话。
```

```text
/egm-draft
```

```text
/egm-review docs/design/client-forge-link.md
```

```text
/egm-review docs/design/unified-companion-and-multimodal-orb.md
```

```text
/egm-drift-report docs/design/
```

```text
/egm-lite 对照 docs/design/client-forge-link.md。顶栏「重新检测」失败时，已经保存在本机的改动不能被标成未同步。先读 clients 的 link 与顶栏实现，只有和文档不符才改，不要加新路由。
```

```text
/egm-review-loop 审 docs/02-rules-data-driven.md，对照 AGENTS.md §5。找两边说法不一致的地方。不要改代码。
```

```text
/egm-bootstrap companion
```

### clients

```text
/egm-brainstorm 桌面端和 Web Server 同时开着。一边改了 prefs.voice，另一边正在进行的语音会话要马上用新值，不重开麦克风。私密模式不把这次改动写入 ud_sync。
```

```text
/egm-review ../sparklore-forge/docs/design/end-user-app-customization-and-sync-lifecycle.md
```

```text
/egm-review docs/AI-ORB.zh.md
```

```text
/egm-review-loop docs/FOUNDRY-WHITEBOARD-PRD-v1.1.zh.md
```

```text
/egm-lite 对照 ../sparklore-forge/docs/design/unified-companion-and-multimodal-orb.md。用户这一轮只发文字时，上一轮已消费的 MediaParts 不能再送出。先找清理点，只有仍会重发才改。
```

```text
/egm-resolve goldfish_review_report.md
```

## Foundry

会话开在 `sparklore-clients`。设计稿在 forge，路径写 `../sparklore-forge/...`。命令前缀见上表。

先看症状。改法已写在文档里，且只是改调用方或分批的，直接改，不要开 EGM。

| 症状 | 处理 |
|---|---|
| 框选 9 张便签或连线，`/api/records/ops` 返回 400 | 不用 EGM。`widgetdsl.MaxOps = 8`。`docs/FOUNDRY-WHITEBOARD-REVIEW-FEEDBACK.zh.md` 已要求 `runRecordOps` 按 8 条切批 |
| 补全便签出现在种子板 `foundry-board`，不是当前画布 | 不用 EGM。设计禁止在 Go 里补默认 `record_map`。改发起 run 的前端，显式传当前 `BOARD_ID` |
| 准备按 `docs/FOUNDRY-APP-IMPORT-AND-SYNC-PRD.zh.md` §0 开工，里面仍要求新路由挂到 `/api/admin/foundry/*` 并写进 `admin.go` | 要用。这句话和现行 `AGENTS.md` §5 冲突，照着做会加业务路由 |

开工前标出过期条款：

```text
/egm-review-loop 审 docs/FOUNDRY-APP-IMPORT-AND-SYNC-PRD.zh.md 的开工导语。对照 ../sparklore-forge/AGENTS.md §5。只标和现行铁律冲突的句子。不要改代码，不要按旧导语加路由。
```

再点一次「AI 补全语义」，`pending` 翻倍。`docs/design/foundry-enrich-writeback.md` §9.2（2026-11-30）：同一条 run 重放不加条；再起一条 run 会加，因为 id 由模型现编。该节写「未修，未登」，禁止模糊去重兜底。先打开 `extensions/ext-foundry.json` 的 `decompile-app`，确认 id 仍不是由 `anchor_id` 派生。已经派生则不要再起草。

仍是模型现编时，先写 flow，再审，然后才改 JSON：

```text
/egm-draft 只改 ext-foundry 的 decompile-app。补全条目的 id 由 anchor_id 派生，再跑一次不得把 pending 翻倍。禁止在 Go 或 JS 里做模糊去重。不新增路由。
```

```text
/egm-review design_draft.md
```

`ext-foundry` 勾成私密后，白板只读，Accept 进不了 `notes`。同篇 §9.1：run 在内存易失层，浏览器按同步桶的 rev 做 CAS。测试 store 覆盖不到。该节写已按 `origBucket` 修过。症状再现时先审设计，不要按某张卡的 id 写特例：

```text
/egm-review ../sparklore-forge/docs/design/foundry-enrich-writeback.md
```

题目补一句：私密 bundle 的写回和随后的 Accept 必须落在同一层。只报告设计与 `internal/server/record_ops.go` 不一致处。

切号或重登后，待确认便签不出现，刷新才有。`docs/design/foundry-enrich-sse-refresh.md` 禁止轮询和业务事件。想加 `setInterval` 之前先审：

```text
/egm-review ../sparklore-forge/docs/design/foundry-enrich-sse-refresh.md
```

题目补一句：只判断切号后 SSE 是否还盯着新的 `ud_sync`。不要提议定时器或新的 `/api/foundry/*`。

第二次破冰盖掉第一次的便签，或把已有连线整包清空。反馈文档：提示词示例固定 `n-1`，关系图 `edges` 用顶层 `set` 整组替换。改法在 flow 数据，不在新接口。先对照现稿，确认不是已经改过又被猜成新 bug：

```text
/egm-review docs/FOUNDRY-WHITEBOARD-REVIEW-FEEDBACK.zh.md
```

题目补一句：对照 `extensions/ext-foundry.json` 的破冰写回。固定 id 和 `edges` 的 `set` 还在，就指出该改的 op。不在，就写未复现，停止。

合成结果看起来成功，画布 schema 却是错的。有人想在 Go 里把模型输出改写成合法再返回成功。`docs/design/foundry-orchestration-exit.md` 禁止恢复 `normalizeSynth*` 和静默改写。

```text
/egm-review ../sparklore-forge/docs/design/foundry-orchestration-exit.md
```

题目补一句：失败必须返回给调用方。不要提议在 `bundle_synth` 或 `admin_foundry.go` 里加改写。

## 安装

先有对应宿主的命令行。仓库只克隆一次。四个宿主不要各拷一份 `SKILL.md`。

```sh
git clone https://github.com/google/elephant-goldfish-model.git
cd elephant-goldfish-model
```

Claude Code。桌面应用开 Code 会话，或终端 `claude`。普通聊天和 Cowork 不吃这次安装。Cowork 在插件面板用市场 `google/elephant-goldfish-model` 另装。命令写法官方尚未记录。

```sh
claude plugin marketplace add google/elephant-goldfish-model
claude plugin install egm@egm
```

新开一轮。`Default agents/ folder is ignored` 是预期提示。

Cursor。官方标为实验适配。本地插件只从 `~/.cursor/plugins/local/` 加载。目标已存在时先删再装。

```sh
rm -rf ~/.cursor/plugins/local/egm
mkdir -p ~/.cursor/plugins/local/egm
cp -R .cursor-plugin skills agents resources docs LICENSE ~/.cursor/plugins/local/egm/
git rev-parse HEAD > ~/.cursor/plugins/local/egm/.egm-source-sha
```

重载窗口。斜杠里应出现 `/egm-brainstorm`。

Antigravity。有 `agy` 时：

```sh
agy plugin install https://github.com/google/elephant-goldfish-model
```

没有 `agy`、用桌面 App 时，装到 App 与 IDE 扩展共用目录：

```sh
rm -rf ~/.gemini/config/plugins/egm
mkdir -p ~/.gemini/config/plugins/egm
cp -R plugin.json README.md LICENSE skills agents resources docs assets ~/.gemini/config/plugins/egm/
```

完全退出再打开。插件列表确认有 `egm`。独立 Antigravity IDE 开不了新子代理，审查会停。

Codex。

```sh
codex plugin marketplace add google/elephant-goldfish-model
codex plugin add egm@egm
```

在技能选择器里选技能，不加 `/egm:`。题目照抄上文各仓正文。
