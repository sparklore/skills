# 白板功能清单

先按 [SKILL.md](SKILL.md) 起好实例，`doctor.sh` 报「可用」再操作。

- **入口**：都是 `/?w=Foundry&p=foundry_storming`，白板在页面内的 iframe 里。首次打开要填名字（每个实例只一次），`wb.py` 会自动处理。按钮名照英文界面写。
- **代码**：只写函数名或元素 id，用它搜索。没写文件名的，在 `sparklore-clients/extensions/foundry-whiteboard/` 目录里搜；`quest-bridge.js`、`dev-xray.js` 也在这个目录；其他从 `sparklore-clients/` 算起。
- **状态**（2026-12-25，clients `6a62ac3` 加当天的 7 项修复）：
  - **脚本**：`checks.py` 里有，可直接重跑。
  - **点过**：在真实页面点通过一次，没有现成脚本。
  - **没测**：没运行过，「应看到什么」来自读代码，不能算通过。
- **报告**：真实页面跑过、有截图才能写通过。产品有问题就如实写，不要改检查去迁就。
- **没有样例的 AI 步骤**：假模型回 501，只能证明失败提示正常。标「自编回答」的，是在临时副本的 `fake_services.py` 里补了回答，只证明页面走得通。用真模型会产生费用，先问用户。

## 便签和箭头

在画布上贴便签、连箭头、画页面框，内容自动保存。进 Foundry 工作区就是白板。工具在底栏，选中东西后浮条出现在它上方。

| 功能 | 入口和操作 | 应看到什么 | 代码 | 状态 |
|---|---|---|---|---|
| 贴便签 | 双击空白处；填标题、说明，按 Cmd/Ctrl+Enter | 便签出现，刷新后还在 | `createStickyAt` | 脚本 |
| 贴便签（工具） | 按 N 或点「+ Note」，再点画布 | 同上 | `#toolNote`，同上 | 点过 |
| 改内容 | 双击便签；点别处或按 Escape 也会保存 | 新文字留在便签上 | `editNote` | 点过 |
| 换类型 | 选中便签，点浮条上的色点 | 颜色和类型名跟着变 | `updateContextBarPosition` | 点过 |
| 认领 | 浮条「Claim」 | 便签显示认领人 | 同上 | 点过 |
| 移动、框选 | 拖便签；空白处拖框选多张 | 位置保存，连线跟着走 | `endGesture` | 点过 |
| 删除 | 选中后按 Delete，或浮条「Delete」 | 便签和相关连线消失 | `deleteSelected` | 点过 |
| 连箭头 | 指向便签，从边上圆点拖到另一张 | 出现箭头，提示「Causal link added」 | `renderEdges` | 脚本 |
| 连箭头（工具） | 按 C 或点「Link」，再从一张拖到另一张（依次点两张不会连） | 同上 | `#toolConnect` | 点过 |
| 改箭头 | 选中线，浮条改关系名、虚实线、删除 | 线上文字或样式变化，或线消失 | `updateContextBarPosition` | 点过 |
| 筛选连线 | 底栏「Links: core」轮换 | 核心、全部、聚焦三种显示 | `#edgeFilterBtn` | 点过 |
| 疑问卡 | 粉色卡片点「Yes」或「Ignore」 | 采纳后上板，忽略后消失 | `resolveHotspotYes` | 点过 |
| 页面框 | 按 D 或点「Page frame」，拖出一个框 | 框出现；可改名、换色、缩放；删框不删便签 | `renderDomains` | 点过 |

**准备**：新实例；用 `wb.new_canvas` 建空画布。

跑 `checks.py <运行目录> notes`。单步用 `wb.add_note(标题, x, y)`、`wb.link(起, 止)`；落库用 `wb.saved(slug)` 核对，得到（便签，连线）。

注意：

- 标题里按 Enter 只会跳到说明栏，不会保存。
- 坐标避开上方约 110 像素和下方约 70 像素的工具栏。
- 画面先变，落库稍慢，用 `wb.until` 等。
- 改关系名用的是浏览器自带输入框，要先挂 `page.on("dialog", …)`。

## 视图、撤销和多画布

移动视野、撤销、自动排版，以及管理多张画布。画布菜单在左上角的画布名上，排版和清空在顶栏，缩放在底栏。

| 功能 | 入口和操作 | 应看到什么 | 代码 | 状态 |
|---|---|---|---|---|
| 撤销上一步 | 焦点不在输入框时按 Cmd/Ctrl+Z | 只退一步；刷新后仍是撤销后的样子 | `undoLastStep` | 脚本 |
| 自动排版 | 「Auto layout」 | 便签从左到右排开，出现撤销按钮 | `layoutBoardByDomains` | 点过 |
| 清空 | 「Clear」并确认 | 画布变空，提示可撤销 | `#clearBoardBtn` | 点过 |
| 撤销大操作 | 排版、清空后点「↩ Undo」 | 便签和连线全部回来 | `undoOperation` | 点过 |
| 平移、缩放 | 空格或 H 拖动；Cmd+滚轮；底栏 −、+、适应 | 视野变化，便签位置不变 | `#zoomInBtn` | 点过 |
| 泳道 | 「Lanes」 | 显示分栏底纹；没分栏时提示先排版 | `#toggleLanesBtn` | 点过 |
| 新建画布 | 点左上角画布名，填标题和 slug | 切到空画布 | `createCanvas` | 脚本 |
| 载入示例 | 新建时勾选示例，或空画布上的示例按钮 | 双页面示例，10 张便签 9 条线 | `loadTwoDomainSampleIntoCurrentCanvas` | 点过 |
| 切换画布 | 画布菜单点另一张 | 内容换成那张的 | `switchCanvas` | 点过 |
| 改名 | 画布菜单里改名 | 名字更新 | `commitInlineRename` | 点过 |
| 复制 | 画布菜单里复制 | 多一张内容相同的画布 | `duplicateCanvas` | 点过 |
| 删除画布 | 画布菜单里删除并确认 | 画布消失；最后一张不让删 | `performDeleteCanvas` | 点过 |
| 没存上的提示 | 保存失败时出现的横条：重试或丢弃 | 重试成功后横条消失 | `retryUnsaved`、`discardUnsaved` | 点过 |
| 创作者/开发者视图 | 顶栏「Creator」「Developer」 | 开发者视图多出梳理、找风险、代码审查 | `setLensMode` | 点过 |

**准备**：新实例。需要现成内容时用 `wb.new_canvas(标题, slug, sample=True)`。

撤销由 `checks.py … notes` 覆盖。清空和删除会弹确认，先写 `wb.page.on("dialog", lambda d: d.accept())`。撤销后用 `wb.saved(slug)` 核对数量。

注意：

- 当前画布是整个实例共用的，两个浏览器会一起切换。
- 焦点在输入框或弹层开着时，Cmd/Ctrl+Z 不会撤销画布。
- 地址加 `&wbdemo=1` 才会出现撒测试便签的按钮，普通用户看不到。

## AI 提案和访谈

用一句话让 AI 起草便签，确认后才写进画布。输入框在底栏右侧。没设模型时顶栏显示「No model yet · click to set one」。

| 功能 | 入口和操作 | 应看到什么 | 代码 | 状态 |
|---|---|---|---|---|
| 起草 | 底栏输入一句话，点「Break the ice」 | 出现提案框；采纳前画布不变 | `runFacilitator` | 脚本（假模型） |
| 采纳 | 提案框主按钮 | 便签和连线上板 | `confirmProposal` | 脚本（假模型） |
| 微调 | 「Tweak」改完再采纳 | 改后的内容存进画布的推荐答案；便签照原提案上板 | 同上 | 点过（假模型） |
| 仅挂疑问 | 只保留疑问的按钮 | 只多出疑问卡 | 同上 | 点过（自编回答） |
| 取消 | 提案框取消 | 提案消失，画布不变 | `cancelActiveProposal` | 点过 |
| 针对一张便签 | 选中便签点「Ask AI」 | 输入框旁显示这张便签名 | `updateContextBarPosition` | 点过（假模型） |
| 破冰访谈 | 「Interview」 | 逐题提问，结束后生成页面框和便签 | `grillMeBtn` quest-bridge.js | 点过（自编回答） |
| 梳理 | 开发者视图「Tidy meaning」 | 补角色和连线、重新排开，不改原标题；可撤销；空画布提示先加便签 | `#organizeBtn` | 点过（自编回答） |
| 找风险 | 开发者视图「Find risks」 | 出疑问卡，不改原便签 | `#hotspotBtn` | 点过（自编回答） |
| AI 历史 | 底栏时钟按钮 | 列出以前的对话 | `openWbOrbHistory` | 点过 |
| 语音 | 麦克风按钮；旁边切换中英文、常驻监听 | 识别的文字进入输入框；麦克风被拦截时提示去浏览器里允许，常驻监听自动关掉 | `#pttMicBtn` | 点过（模拟识别） |
| 模型设置 | 顶栏模型状态 | 打开模型设置；设好后显示模型名 | `#llmStatusBtn` | 点过（只打开过设置） |

**准备**：新实例；先 `wb.use_fake_model()`，再建画布。

`checks.py … compile` 的前半段就是起草和采纳。在 `#aiPromptInput` 填字，点 `#aiSubmitBtn`，等 `#proposalTray` 出现「FAKE MODEL」，再点 `#propConfirmBtn`。

注意：

- 起草的假回应是写死的两张便签一条线，不反映真模型质量。
- 访谈、梳理、找风险没有自带样例，真模型的效果没测。
- 语音用浏览器自带的识别，只用模拟识别测过，真麦克风没测。查「被拦截」要用完整版 Chromium（`channel="chromium"`）并把麦克风权限设为拒绝；默认的无头浏览器不报错，页面会一直显示在录音。
- 「梳理」「找风险」在创作者视图里看不到，不是缺失。

## 编译、预览和试运行

把画布变成能用的应用，在右侧工作台里调试。画布上有便签后点顶栏绿色的「Compile and preview」，完成后自动进入工作台。

| 功能 | 入口和操作 | 应看到什么 | 代码 | 状态 |
|---|---|---|---|---|
| 编译并安装 | 「Compile and preview」 | 状态变成「Synthesized and mounted」，左侧是应用页面 | `openStudio`、`runWholeAppSynthesis` quest-bridge.js | 脚本（假模型） |
| 打开应用 | 「Open the local app」 | 新标签页打开应用 | `#studioOpenAppLink` | 脚本 |
| 重新编译 | 「Compile again」 | 重新生成，预览刷新 | `compileStudio` | 点过 |
| 重做流程 | 「Redo the topology」 | 流程重新生成 | `#studioAiRecompileBtn` | 点过 |
| 整站重设计 | 「Redesign the app」 | 页面和流程按新设计重做 | `studioRedesignBtn` quest-bridge.js | 点过 |
| 重置测试数据 | 「Reset test data」 | 预览回到初始数据 | `#studioResetSeedBtn` | 点过 |
| 安装或更新 | 「Install or update here」 | 本机应用更新 | `installStudio` | 点过 |
| 指哪改哪 | 预览上方「Point to edit」，点一个区块；改标题或宽高，点「Apply」 | 测试版里只有改过的那项变了，线上不变；锁着的板块或页面自动解锁 | `setStudioInspectMode`、`renderQuickWidgetBar` | 点过 |
| 流程编排 | 「Quest topology」页签 | 看到步骤；可切换视图、保存 | `renderStudioTopology` | 点过 |
| 试运行 | 「Quest run debug」，勾 Dry-run，点「Trigger / interaction debug」 | 出现运行卡，标着 dryrun | `triggerStudioQuest` | 脚本 |
| 回答和确认 | 运行卡里回复，最后「Write and apply」（勾了 Dry-run 时是「Finish dry-run」） | 走到 FINISHED | `renderStudioRuns` | 脚本 |
| 停止、单步、重放 | 运行卡上的「Stop」「Step」「Replay」 | 每点一次「Step」走一步，停下显示「Paused」；正在提问时自动选第一个选项 | `studioQuestRunAction` | 点过 |
| 看和改源码 | 「Blocks and tools」页签 | 保存后提示先建测试版，线上不变 | `saveCandidateFile` | 点过 |
| 本机执行器状态 | 顶栏「Worker」 | 弹出各执行器是否就绪 | `refreshWorkersStatus` | 点过 |
| 代码审查 | 开发者视图里的代码审查按钮 | 打开助手的「Customize App」面板；审查结果没测 | `#compileCodeBtn` | 只确认能打开 |
| 返回白板 | 「Back to the board」 | 画布还在原处 | `leaveStudio` | 点过 |

**准备**：新实例；`wb.use_fake_model()`；画布 slug 必须是 `field-ops`。

跑 `checks.py <运行目录> compile`。

注意：

- 假模型用的是流程自带样例，应用固定叫 `u.field-ops`；slug 不同会对不上。
- 所以编译出来的内容与便签无关。这项只证明流程、安装、页面走得通。
- Dry-run 的输出以 `mock_` 开头，不写真实数据，也不会安装或改动应用。
- 「Redesign the app」和「Reset test data」会清掉用户填的数据，都会先弹窗确认；取消则不变。
- 编译会用到向量服务，`start.sh` 已指向假的。

## 发布、导入和诊断

先做测试版再上线；把现有应用搬进白板；检查和修复页面问题；导出后装回。版本相关在工作台右侧页签。导入和诊断在白板顶栏。导出和装回在 Admin 工作区。

| 功能 | 入口和操作 | 应看到什么 | 代码 | 状态 |
|---|---|---|---|---|
| 建测试版 | 「Build test edition」 | 左侧切到测试版，线上不变 | `renderStudioVersions` | 点过 |
| 验证 | 「Versions, test swap, and sync」里点 Verify | 提示验证通过 | 同上 | 点过 |
| 上线 | 验证后点 Promote | 版本号加一，旧版旁出现回滚按钮 | 同上 | 点过 |
| 丢弃测试版 | 同一页签的丢弃按钮 | 测试版消失，线上不变 | 同上 | 点过 |
| 回滚 | 旧版旁的回滚按钮 | 提示「Rolled back to …」，应用回到旧版 | `runRollbackVersion` | 点过 |
| 发布为新应用 | 同一页签，填新名字和 slug | 多出一个独立应用 | 同上 | 点过 |
| 从磁盘拉回 | 同一页签 | 提示已拉回，解锁的修改保留 | `runPullFromDisk` | 点过 |
| 导入现有应用 | 「Import an app」选一个 | 应用变成便签和连线 | `openImportAppModal` | 点过 |
| 补全语义 | 导入后「Fill in domain meaning」 | 多出待确认的疑问卡，原便签不变 | `triggerAiEnrichOnCanvas` | 点过（自编回答） |
| 锁定方式 | 导入的便签上切换锁定、允许修改 | 标记变化，保存后保持 | `openAnchorPopover`、`unlockAnchorMode` | 点过 |
| 诊断 | 「Diagnose」或工作台「X-Ray」 | 弹窗列出检查报告 | `openStandalone` dev-xray.js | 点过 |
| 对比、修复 | 诊断里的对比、应用、批量修复 | 对比不改线上；修复进测试版 | `runDSLCompare` dev-xray.js、`applyOrRollbackWidget` dev-xray.js | 对比、应用、回滚点过；AI 修复没测 |
| 导出（管理页） | `/?w=Admin` 应用卡片「Export」 | 下载应用文件 | `/api/admin/export` extensions/admin/admin.js | 点过 |
| 导出（菜单） | 用户菜单「Export this workspace」 | 只下载当前应用 | `__exportApp` assets/shell.js | 点过 |
| 装回 | Admin「Paste an exported app」贴入内容 | 提示「Installed: …」，应用能打开 | `installExportedApp` internal/server/admin.go | 点过 |

**准备**：先跑通 `checks.py … compile`，同一实例里已装好 Field Ops。导入现有应用不需要编译，选 `ext-foundry` 即可。

导出用 `page.expect_download()` 接文件。装回时点「Install」后还要在确认条里再点一次「Install」。

注意：

- 导出必须经 `__exportApp` assets/shell.js。换成普通下载链接会被 `entryGate` internal/server/entry.go 拒绝，页面跳到 `USE_BRIDGE` 错误。
- clients `55a7648` 及更早的版本，导出按钮是坏的。
- 再次编译或装回后，「User App」标签和版本号应保持；已公开的应用重新编译后仍公开，卸载后装回则默认私有。
- 先勾「I tried the test edition…」再点 Verify，通过后才能 Promote。

## 多人房间

几个人在同一张画布上一起贴便签，结束时写回工作区。白板顶栏右侧「Room」，或外壳右上角「Multiplayer」。

| 功能 | 入口和操作 | 应看到什么 | 代码 | 状态 |
|---|---|---|---|---|
| 开房间 | 「Room」，填昵称，点开启 | 出现邀请链接 | `#roomToggleBtn` | 脚本 |
| 访客加入 | 另一个浏览器打开邀请链接，填名字 | 进入同一张画布 | `maybePromptGuestNickname` | 脚本 |
| 互相看见 | 双方各贴一张便签 | 两边都有两张，成员名单有两人 | `pollRoomState` | 脚本 |
| 保存并关闭 | 房主「Save and close the room」 | 提示已存回；刷新后便签还在，房间已关 | `#roomSettleBtn` | 脚本 |
| 不保存关闭 | 「Close room (don't save)」并确认 | 房间关闭，未保存的内容丢弃 | `#roomToggleBtn` | 点过 |
| 复制邀请 | 「Copy link」 | 提示「Invite link copied」 | `#copyInviteBtn` | 点过 |
| 举手 | 「Hands up: I'm done」 | 名单里标记已完成 | `#voteReadyBtn` | 点过 |
| 提案怎么通过 | 开房前选：任何人、房主、提问者 | 房主方式下访客只能投票，等房主决定 | `approvePendingProposal`、`rejectPendingProposal` | 点过 |

后端在 `internal/server/local_room.go`。

**准备**：新实例，单独给房间用。访客要用新的浏览器 context，不能只开新标签页。

跑 `checks.py <运行目录> room`。

注意：

- 临时实例只听本机，邀请链接旁的黄色提示是正常的。跨设备加入没测。
- 整个实例只有一个房间，会影响同一实例里的其他检查。

## 手机：窄屏和副屏

窄屏打开白板时换成手机布局；副屏是用手机扫码，给电脑端当摄像头和遥控。窄屏直接用手机宽度打开白板。副屏从法球进入，不在白板工具栏里。

| 功能 | 入口和操作 | 应看到什么 | 代码 | 状态 |
|---|---|---|---|---|
| 更多菜单 | 窄屏下点「⋯」 | 弹出放不下的工具 | `#wbMobileMoreBtn` | 点过 |
| AI 面板 | 窄屏下点 AI 按钮 | 底部滑出输入面板，可关闭 | `setMobileAiSheetOpen` | 点过 |
| 配对副屏 | 打开法球，点手机图标 | 出现二维码和链接 | `data-orb-companion` assets/orb-companion.js | 点过 |
| 副屏连上 | 另一个浏览器打开配对链接 | 副屏页打开，电脑端显示「1 phone connected」 | `phone connected` assets/orb-companion.js | 点过 |
| 拍照 | 副屏「Snap / Upload」选一张照片 | 电脑端对话出现照片卡 | `newCompanionLANMux` internal/server/orb_companion.go | 点过（AI 读图没测） |
| 批准 | 副屏切到「Live Approvals」，点「Approve」 | 电脑端的请求继续执行 | `companionCommandPost` internal/server/orb_companion.go | 点过 |

**准备**：新实例。窄屏用 `wb.open(viewport={"width": 390, "height": 844}, has_touch=True)`；副屏用新的 context 打开 `[data-orb-companion-url]` 里的链接。

注意：

- 副屏页刷新后 404 是有意设计，不是故障。
- 点配对会在所有网卡上开一个随机端口，局域网能访问。测完立刻停实例。
- 真手机、摄像头没测过。
