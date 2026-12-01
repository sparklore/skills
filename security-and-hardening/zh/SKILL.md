---
name: security-and-hardening
description: 加固会碰到不可信输入的代码。审计输入处理、用户输入、认证、数据存储、外部集成，或检查登录流是否扛得住 OWASP Top Ten 时使用。做接受不可信数据、管理会话或 cookie、调用第三方服务的功能时使用。审计依赖已知漏洞、处理包管理器 audit 结果、评估新包供应链风险时使用。涉及个人数据或 GDPR、CCPA 时使用。
---

# 安全加固（中文参考）

> **非执行正文。** 活镜像只加载英文版 `../SKILL.md`。与本仓铁律冲突时，以本仓规则为准。出站脱敏、密钥和系统设置走 `sync-privacy-policy` 与 `system-settings-cloud-sync`，不按这份通用清单另开一条业务接口。

## 概述

Web 应用先考虑安全再写代码。每一份外部输入都当敌对数据处理。每一个密钥都当不可泄露的资产。每一次授权检查都是必做项。安全不是一个阶段。凡是碰到用户数据、认证或外部系统的代码，都受这条约束。

## 何时使用

- 做任何接受用户输入的功能
- 实现认证或授权
- 存储或传输敏感数据
- 对接外部 API 或服务
- 增加文件上传、webhook 或回调
- 处理支付或个人身份信息

## 流程：先做威胁建模

没有威胁模型就往上贴控制，只是猜测。加固前先用大约五分钟，按攻击者的方式看一遍：

1. **标出信任边界。** 不可信数据从哪里进入系统？HTTP 请求、表单字段、文件上传、webhook、第三方 API、消息队列，以及 **LLM 输出**。还有那些看起来像内部值、其实是操作系统递过来的东西：另一个进程的命令行或环境变量、共享卷上的文件名、任务载荷里的路径。信任看的是谁**写下**了这个值，不是它从哪条通道进来。每条边界都是攻击面。
2. **点名资产。** 什么值得偷或值得破坏？凭据、个人身份信息、支付数据、管理操作、资金移动。
3. **对每条边界过一遍 STRIDE。** 这是一个镜头，不是仪式：

| 威胁 | 问 | 常见缓解 |
|---|---|---|
| **S**poofing 伪装 | 能否冒充用户或服务？ | 认证、签名校验 |
| **T**ampering 篡改 | 传输中或静止时数据能否被改？ | 完整性校验、参数化查询、HTTPS |
| **R**epudiation 抵赖 | 事后能否否认做过某动作？ | 安全事件审计日志 |
| **I**nformation disclosure 信息泄露 | 数据能否漏出去？ | 加密、字段白名单、通用错误 |
| **D**enial of service 拒绝服务 | 能否被打满？ | 限流、输入大小上限、超时 |
| **E**levation of privilege 权限提升 | 用户能否拿到不该有的权利？ | 授权检查、最小权限 |

4. **滥用案例写在用例旁边。** 每个功能都问「我会怎么误用它」，然后把这个写成第一条测试。

说不出一个功能的信任边界，就还没准备好加固它。这对应 OWASP **A06:2025 不安全设计**。多数入侵从设计开始，不是从某一行代码开始。

## 三层边界

### 始终做（无例外）

- **在系统边界校验全部外部输入**（API 路由、表单处理）
- **所有数据库查询参数化**。禁止把用户输入拼进 SQL
- **对输出编码**以防 XSS（用框架自动转义，不要绕过）
- **对外通信使用 HTTPS**
- **密码用 bcrypt、scrypt 或 argon2 哈希**。禁止存明文
- **设置安全响应头**（CSP、HSTS、X-Frame-Options、X-Content-Type-Options）
- **会话 cookie 使用 httpOnly、secure、sameSite**
- **每次发布前，对已提交的 lockfile 跑当前包管理器自带的 audit**

### 先问人（需要人工批准）

- 新增认证流或修改认证逻辑
- 存储新一类敏感数据（个人身份信息、支付信息）
- 新增外部服务集成
- 修改 CORS 配置
- 增加文件上传处理
- 修改限流或节流
- 授予更高权限或角色

### 永不做

- **永不把密钥提交进版本库**（API key、密码、token）
- **永不记录敏感数据**（密码、token、完整卡号）
- **永不把客户端校验当成安全边界**
- **永不为了方便关掉安全响应头**
- **永不把用户提供的数据放进 `eval()` 或 `innerHTML`**
- **永不把会话放进客户端可读存储**（用 localStorage 存认证 token）
- **永不向用户暴露栈或内部错误细节**

## 加固控制

下面是工作流。每一条的具体写法在 [references/hardening-patterns.md](../references/hardening-patterns.md)。写到那段代码时再打开对应小节。

### 注入、XSS 与访问控制

- 每条查询都参数化。禁止用输入字符串拼 SQL、NoSQL 或 shell 命令。
- 输出走框架自动转义。原始 HTML 无法避免时，先用白名单清洗器清洗。
- 每个请求都检查**授权**，不只是认证：已登录用户必须拥有或被允许访问这一条资源（A01:2025，IDOR）。

样例见英文参考：[Injection](../references/hardening-patterns.md#injection)、[XSS](../references/hardening-patterns.md#cross-site-scripting-xss)、[Access control](../references/hardening-patterns.md#broken-access-control)。

### 认证与会话

- 密码用 bcrypt（至少 12 轮）、scrypt 或 argon2。会话密钥来自环境变量，不来自代码。
- 会话 cookie 为 `httpOnly`、`secure`，`sameSite` 取 `'lax'` 或 `'strict'`（这是 CSRF 防护；`'none'` 会在跨站请求里带上 cookie），并设置有界的 `maxAge`。

样例：[Authentication](../references/hardening-patterns.md#broken-authentication)。

### 响应头、CORS 与响应体

- 每个响应都带安全头（helmet 或框架等价物）。CSP 从 `default-src 'self'` 收紧，不放宽。
- CORS 限制为配置里的显式源列表。禁止在带凭据时使用 `*`。
- 任何响应发出前去掉敏感字段（`passwordHash`、重置 token）。错误体用通用文案。内部细节只进服务端日志。

样例：[Misconfiguration](../references/hardening-patterns.md#security-misconfiguration)、[Sensitive data exposure](../references/hardening-patterns.md#sensitive-data-exposure)。

### 输入校验与上传

- 在边界用 schema 校验：白名单形状、长度、枚举、格式。不合法返回 422 和结构化细节。下游只用解析后的类型化值。
- 上传：MIME 白名单、大小上限、必要时用魔数核对内容。扩展名什么也证明不了。

样例：[Schema validation](../references/hardening-patterns.md#schema-validation-at-boundaries)、[File upload](../references/hardening-patterns.md#file-upload-safety)。

### 服务端抓取（SSRF）

用户能影响的 URL（webhook、从 URL 导入、图片代理、链接预览）可以被指到内网服务。白名单限制 scheme 和 host。解析**全部** DNS 记录，拒绝任何私有或保留地址（环回、链路本地 `169.254.169.254`、私网、唯一本地，IPv4 和 IPv6 都算），并禁止重定向。这个检查仍有 DNS 重绑定的检查/使用时间差。高风险面要钉住已解析 IP，或在前面放过滤代理。

样例：[SSRF](../references/hardening-patterns.md#server-side-request-forgery-ssrf)。

### 由派生路径触发的破坏性操作

删除、移动或覆盖是否安全，取决于命名目标的那个值。信任看谁**写下**了它，不看它从哪条通道来：另一个进程的命令行和表单字段一样，都可能是攻击者控制的。形状检查只证明格式合法，不证明有权操作。调用前三条都要满足：解析后的目标（符号链接已解析）位于**白名单根**之下；至少比该根**深一层**；并且带有**操作前读到的所有权证据**。拒绝时记录被拒目标并停下。禁止退回到更宽的默认路径。

为什么这条检查比字面读起来更弱（标记自证、检查/使用竞态）：[Destructive paths](../references/hardening-patterns.md#destructive-operations-on-derived-paths)。示例代码在 `../references/shared/security-checklist.md`。

### 限流

API 一般限流。认证端点严格限流（大约 15 分钟 10 次）。一旦多于一个进程对外服务，内存计数会静默变成 `上限 × 实例数`，在 serverless 上则可能根本不触发。限流器要有共享存储。

样例：[Rate limiting](../references/hardening-patterns.md#rate-limiting)。

### 密钥

密钥来自环境。`.env.example` 用占位符提交。真实 `.env*` 和密钥材料进 gitignore。提交前检查暂存 diff。**密钥一旦到达远端，落地那一刻就算泄露：先轮换，再清历史。**

样例：[Secrets management](../references/hardening-patterns.md#secrets-management)。

### 依赖与供应链

1. **找到安装边界和包管理器。** 用拥有 lockfile 的工作区根。只有独立嵌套项目在该工作区之外时才单独处理。用 `packageManager`（若有）、lockfile 和 CI 互相印证。不一致或出现竞争 lockfile 就停下。钉住管理器版本。
2. **第一次执行前挡住依赖脚本。** 用禁用脚本或写明的失败即关闭策略做引导。检查待执行脚本源码。只批准最小集合。把策略提交进去。再用干净的冻结/不可变安装验证。禁止一次性全部批准。
3. **每次发布前对已提交 lockfile 跑原生 audit。** 按**可达性**（运行时、构建、测试、部署路径）和是否有修复来分流 critical/high。禁止自动做强制修复（`npm audit fix --force` 或等价命令），因为强制修复可能越过声明的依赖范围。先预览，读变更说明，逐个升级并测试。每次推迟都写原因和复查日期。
4. **Audit 只匹配已知公告。** 它抓不到新出现的恶意包或抢注包（`cross-env` 对 `crossenv`）。新依赖、lockfile diff 和脚本策略要一起看：所有权、维护状态、发布年龄、来源、传递依赖图。支持签名的注册表要核签名（`npm audit signatures`、`pnpm audit signatures`）。没有签名是要继续查的信号，不是自动证明已被攻破（A03:2025，LLM03）。

分流决策树：[Dependency audit triage](../references/hardening-patterns.md#dependency-audit-triage)。管理器矩阵和安装脚本闸在 `../references/shared/security-checklist.md`。

### 个人数据与隐私

加固问的是「攻击者能不能读到」。隐私问的是「我们该不该持有，持有多久」。最便宜的保护、泄露应对和合规，是根本不收集。把个人数据当成要尽量减少的负债。

- **加字段时就分类**（非个人、个人身份信息、敏感），按类处理。找不到的数据，既保护不了，也履行不了删除请求。
- **只为写明的目的收集。**「以后可能有用」是潜在的泄露范围，不是目的。遥测里不要放个人身份信息。
- **先定保留期，然后真的删。** 每处个人数据存储都要有 TTL 和能工作的删除路径，包括备份、缓存、搜索索引和分析副本。
- **支持管辖区要求的数据主体权利**（GDPR、CCPA 等）：导出、更正、删除。schema 要让一个用户的数据找得到、删得掉，而不是不可逆地涂在多个系统上。
- **同意约束收集和向第三方共享，并且可审计。** 把个人身份信息发给分析、广告或 LLM 供应商就是共享。供应商需要数据处理协议。地区做成可配置策略，不要写成死假设。

分类表：[Data classification](../references/hardening-patterns.md#data-classification)。隐私事件会启动泄露通知时钟。事后复盘用 `debugging-and-error-recovery`。

### AI / LLM 功能

调用 LLM（聊天、摘要、代理、RAG）会多出一块攻击面。对照 [OWASP Top 10 for LLM Applications (2025)](https://genai.owasp.org/llm-top-10/)：

- **模型输出是不可信输入**（LLM05）。禁止直接进 `eval`、SQL、shell、`innerHTML` 或文件路径。先防御性解析，按 schema 校验，再编码。
- **提示可以被劫持**（LLM01）。上下文里的不可信文本（用户消息、抓来的网页、PDF）可以夹带指令。系统提示不是安全边界。权限在代码里执行。
- **密钥、其他租户的数据、完整系统提示不要放进上下文窗口**（LLM02、LLM07）。收窄工具权限，校验每个工具参数，破坏性动作要确认（LLM06）。限制 token、请求速率和递归深度（LLM10）。RAG 嵌入按租户隔离，入库前校验文档（LLM08）。

样例：[LLM output handling](../references/hardening-patterns.md#llm-output-handling)。

## 审查清单

签字前走一遍 `../references/shared/security-checklist.md`。它覆盖认证、授权、输入、数据保护与隐私、响应头与 CORS、依赖与供应链、AI/LLM、错误处理，以及 OWASP 速查表。清单正文保持上游英文。

## 常见借口

| 借口 | 事实 |
|---|---|
| 「这是内部工具，安全无所谓」 | 内部工具也会被攻破。攻击者打最弱的一环。 |
| 「安全以后再加」 | 事后补安全比一开始做进去难一个数量级。现在加。 |
| 「没人会利用这个」 | 自动扫描器会找到。靠隐蔽不是安全。 |
| 「框架已经处理了安全」 | 框架提供工具，不提供保证。仍要正确使用。 |
| 「这只是原型」 | 原型会变成生产。安全习惯从第一天开始。 |
| 「这里做威胁建模是过度」 | 五分钟问「我会怎么攻击」能挡住以后没有任何控制能补上的设计缺陷。 |
| 「这只是 LLM 输出，只是文本」 | 那段「文本」可以是 SQL、script 标签或 shell 命令。把它当任何不可信输入。 |
| 「audit 过了，依赖就安全」 | Audit 只匹配已知公告。它发现不了新的恶意包，也不会让未审查的安装脚本变得可以执行。 |
| 「先收集着，以后也许要用」 | 你不持有的数据不会被泄露、被传唤或被误删。「也许要用」是泄露范围，不是目的。 |
| 「删除请求我们手工处理」 | 手工擦除会漏掉备份、缓存和分析副本。schema 找不到用户的数据，就履行不了请求。设计时就要能找到。 |
| 「合规是法务的事」 | 导出、删除、保留和同意是 schema 和代码。个人数据已经涂进十个系统之后，法务补不上去。 |

## 红旗

- 用户输入直接进数据库查询、shell 命令或 HTML 渲染
- 删除、移动或覆盖的目标来自载荷、配置或另一个进程的命令行，却只做了路径形状检查
- 密钥在源码或提交历史里
- API 端点没有认证或授权检查
- 缺少 CORS 配置，或使用通配源 `*`
- 认证端点没有限流，或在多实例前使用内存限流器
- 栈或内部错误暴露给用户
- 依赖有已知严重漏洞、同一安装边界有竞争 lockfile、安装不可复现，或脚本被一次性全部批准
- 服务端抓取用户提供的 URL 却没有白名单（SSRF）
- LLM/模型输出进入查询、DOM、shell 或 `eval`
- 密钥、个人身份信息或完整系统提示放进 LLM 上下文
- 收集个人数据却没有写明目的、保留期限或删除路径
- 个人身份信息发给分析/广告/LLM 供应商，却没有同意或数据处理协议
- 「删除我的账号」只翻一个标志，个人数据仍留在存储和备份里

## 验证

写完与安全相关的代码之后：

- [ ] 原生 audit 没有未缓解且可达的 critical/high。CI 保住权威 lockfile，并挡住未审查的依赖脚本
- [ ] 源码和 git 历史里没有密钥
- [ ] 全部用户输入在系统边界被校验
- [ ] 破坏性文件系统操作先解析符号链接，再核对白名单根、最小深度和所有权
- [ ] 每个受保护端点都检查了认证和授权
- [ ] 响应里有安全头
- [ ] 错误响应不暴露内部细节
- [ ] 认证端点有限流；多于一个实例时由共享存储支撑
- [ ] 服务端 URL 抓取经过白名单（无 SSRF）
- [ ] 若有 AI 功能，LLM/模型输出在使用前经过校验和编码
- [ ] 个人数据已分类，收窄到写明的目的，并有保留期限
- [ ] 删除和导出请求端到端可用（含备份、缓存和分析副本）
