# 法球统一界面、多模态输入与副屏协议（中文参考）

> **非执行正文。** 活镜像只加载英文版 `../orb-unified-interface.md`。

本规则对 `sparklore-forge` 与 `sparklore-clients` 中所有面向用户的助手、语音、多模态附件与移动副屏改动强制生效。

## 规则 1 — 法球是统一系统界面（多形态、副屏、面向未来 XR）

1. 法球正在收敛为用户与 Sparklore 交互的**唯一主界面**，跨宿主与形态（桌面浮窗、侧栏、移动端底抽屉、配对手机副屏，以及未来 XR/AR 全息）。
2. 所有对话、语音、多模态附件与助手交互控件必须收在**法球内部**。严禁把法球/语音/附件控件散落到外层 2D 壳（如 `#userMenu`、工作区顶栏、仅壳层模态）；这些壳在副屏或空间/XR 呈现里不存在。
3. 法球保持**薄的、领域无关的呈现层**，与引擎/大脑解耦：它消费数据驱动契约（`Context`、`Proposal`、`Anchor`、`voice-timing-config`、`prefs.voice`、`orb_companion_mode`），不内嵌业务逻辑，也不写死领域流程。

## 规则 2 — 常态聊天零杂物（渐进披露下限）

1. 法球内的普通文字聊天必须保持干净。初次打开聊天时，严禁渲染常驻滑杆、调参条、空的附件暂存条或调试控件。
2. 语音时序/打断控件只通过情境渐进披露出现：当前语音条上的安静触发器打开顶层 `[popover="auto"]`，底层 DSP/VAD 参数放在折叠的 `<details>` 里。附件预览芯片只在媒体文件正被暂存或已附到当前回合时渲染。

## 规则 3 — 调参与阈值数据驱动（零写死魔术常量）

1. 用户或操作者可调的交互参数（语音停顿耐心、Smart Turn 比例、打断阈值、dip-tolerance 宽限帧、预设、回合超时）必须由数据记录驱动（`extensions/ext-quest.json` 中的 `voice-timing-config`，经 `GET /api/gen/voice/status` 下发）以及按用户同步的偏好（`user_config["*"].prefs.voice`，经 `GET/POST /api/prefs`）。严禁锁成不可配置的魔术常量，以致要改代码才能试。
2. 语音时序/灵敏度的改动必须在不重启语音会话的情况下即时生效（本地浏览器 AudioWorklet DSP 与 `/api/gen/voice/ws` 的实时 `config` 控制帧都要生效）。
3. 隐私/无痕模式（`ZeroPersist`）下，调参改动与已暂存/已发送的媒体只留在内存，严禁写入 `ud_sync` 或 `localStorage`。

## 规则 4 — 统一多模态 `MediaParts` 与副屏协议唯一真相

1. **单条多模态管线（`MediaParts`）：** 法球直接附件（`+` 选择器、拖放、剪贴板粘贴）与配对副屏采集（`CaptureEnvelope`）必须进入同一条回合作用域的 `[]genloop.MediaPart` 契约，覆盖 `/api/quest/start`、`/api/quest/reply`、`/api/gen/ask`。多回合 Quest 在目标 agent 回合消费完 `st.MediaParts` 后必须清空，后续纯文本回合不得重发先前回合的媒体。
2. **`ud_sync` / `orbthread/*` 零原始 Base64：** 严禁把原始 `data_base64` 写入 `orbthread/*`、`LocalRunState` KV 检查点、CME 记忆或 SSE 载荷。`orbthread/*` 里序列化的用户消息只可存紧凑附件元数据加一张小预览图（`≤ 12 KB`）；隐私模式（`ZeroPersist`）下为零字节。
3. **共享副屏引擎与数据驱动模式：** 共享的二维码配对、局域网发现、角色令牌鉴权、SSE 扇出与 `CaptureEnvelope` 类型只在 `sparklore-forge/companion` 存一份（线协议对齐 `world-studio` Companion Protocol v1，严禁再分叉出第二个不兼容的二维码/副屏中枢）。应用专有的手机传感器/相机行为（`auto_steady` 智能扫描、`voice_frame` 注视回合融合、对讲、审阅钉）必须声明为 `orb_companion_mode` 数据记录（`ModeSpec`），严禁在 Go 或 JS 里按垂类写死。
