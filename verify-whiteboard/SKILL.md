---
name: verify-whiteboard
description: 像用户一样操作 sparklore-clients 的 Foundry 白板（便签、连线、撤销、多画布、AI 提案、编译安装、试运行、多人房间、手机副屏），在独立临时实例里检查页面还能不能用，并留截图。改了 extensions/foundry-whiteboard、Foundry 流程或白板相关后端之后用。
---

# 检查 Foundry 白板

脚本会起一套临时的 sparklore，用无界面 Chromium 真点真按，核对画面和落库结果。
不碰 8090 和其他实例，不用真模型。功能清单在 [features.md](features.md)，动手前先读要查的那一项。

下面的命令都在本目录（`verify-whiteboard/`）执行。

## Launch

```bash
scripts/start.sh
```

最后一行是 `RUN=<运行目录>`，后面每条命令都要用它。也可以自己给一个空目录：`scripts/start.sh <目录>`。

- 需要 Go、带 playwright 和 Chromium 的 Python。位置不对时用 `GO=`、`PY=`、`CLIENTS=`（sparklore-clients 路径）指定。
- 端口随机，只听 127.0.0.1；HOME、数据、扩展副本都在运行目录里，不带入本机的登录和密钥。
- 模型、向量、语音、桌面操作都指向假服务。不要改成本机的真服务。
- 检查的是启动那一刻的代码。改了代码要重新起。

## Doctor

```bash
scripts/doctor.sh <运行目录>
```

看到「可用」再往下做。它只读不改：查进程、端口、首页、假服务，以及构建时的提交是否还是当前提交。

## Drive

三项现成的检查，**每项各起一个实例**（当前画布和房间是整个实例共用的），可以同时跑：

```bash
python3 scripts/checks.py <运行目录> notes
```

| 名称 | 查什么 |
|---|---|
| `notes` | 贴两张便签、拖箭头、撤销，刷新后仍对 |
| `compile` | 假模型出提案、采纳、编译安装、试运行走完、打开应用 |
| `room` | 房主和访客互相看见便签，结算后写回画布 |

输出「通过」且退出码为 0 才算过。其他功能按清单写临时脚本，用 `scripts/wb.py`：

```python
import sys; sys.path.insert(0, "<本目录>/scripts")
from wb import Board, expect
with Board("<运行目录>") as wb:
    wb.new_canvas("Demo", "demo")
    wb.f.locator("#toolNote").click()   # wb.f 是白板，wb.page 是外壳页
    wb.shot("demo")
```

被检查的动作要真的点；`wb.api` 只用来做准备和核对落库。

## Evidence

都在 `<运行目录>/evidence/`：截图、`<检查名>.json`（结果和两仓提交号）、`commits.txt`；停掉后还会有服务日志和假模型请求记录。没过时多一张 `FAILED.png`。
报告里写：提交号、跑了哪几项、截图路径、哪些没测。凡是用了假模型的都要写明。

## Cleanup

```bash
scripts/stop.sh <运行目录>
```

只按记下的 PID 停本次进程，删掉数据和程序，留下 `evidence/`。没过也要执行。不要用 `pkill`、`killall`。

## Helpers

| 文件 | 用途 |
|---|---|
| `scripts/start.sh` `doctor.sh` `stop.sh` | 起、查、停临时实例 |
| `scripts/checks.py` | 三项现成检查 |
| `scripts/wb.py` | 打开白板、新建画布、贴便签、连线、截图、读落库结果 |
| `scripts/fake_services.py` | 假模型、假向量、假桌面服务。没有样例的步骤回 501 |

功能变了就同步改清单；可用 `/maintain-verification-skill` 维护。
