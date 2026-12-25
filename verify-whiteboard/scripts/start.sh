#!/usr/bin/env bash
# 起一套独立的白板临时实例：模拟模型 + 假桌面服务 + sparklore。
# 用法: start.sh [运行目录]   不给目录就新建一个。最后一行打印 RUN=<目录>。
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
find_clients() {
  local d="$HERE"
  while [ "$d" != / ]; do
    [ -d "$d/cmd/sparklore" ] && { echo "$d"; return; }
    [ -d "$d/sparklore-clients/cmd/sparklore" ] && { echo "$d/sparklore-clients"; return; }
    d="$(dirname "$d")"
  done
}
CLIENTS="${CLIENTS:-$(find_clients)}"
RUN="${1:-$(mktemp -d "${TMPDIR:-/tmp}/verify-whiteboard.XXXXXX")}"
[ -d "$CLIENTS/cmd/sparklore" ] || { echo "找不到 sparklore-clients：$CLIENTS（用 CLIENTS=路径 指定）" >&2; exit 1; }
mkdir -p "$RUN"
RUN="$(cd "$RUN" && pwd)"
[ -e "$RUN/pids" ] && { echo "$RUN 已经起过实例，先跑 stop.sh" >&2; exit 1; }
[ -z "$(ls -A "$RUN")" ] || { echo "$RUN 不是空目录，换一个" >&2; exit 1; }
mkdir -p "$RUN"/{home,data,work,evidence}
touch "$RUN/.verify-whiteboard"
echo "$CLIENTS" > "$RUN/clients-path"
trap 'code=$?; if [ $code -ne 0 ]; then echo "启动失败，日志在 $RUN" >&2; tail -5 "$RUN"/*.log >&2 2>/dev/null || true; "$HERE/stop.sh" "$RUN" >&2 || true; fi' EXIT

GO="${GO:-$HOME/sdk/go1.27.1/bin/go}"
[ -x "$GO" ] || GO="$(command -v go)"
PY="${PY:-python3}"
REAL_CACHE="$("$GO" env GOCACHE)"; REAL_MOD="$("$GO" env GOMODCACHE)"
(cd "$CLIENTS" && GOWORK=off GOCACHE="$REAL_CACHE" GOMODCACHE="$REAL_MOD" \
  SDKROOT="${SDKROOT:-/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk}" "$GO" build -o "$RUN/sparklore" ./cmd/sparklore)
cp -R "$CLIENTS/extensions" "$CLIENTS/assets" "$RUN/work/"
{
  echo "clients $(git -C "$CLIENTS" rev-parse --short HEAD) $(git -C "$CLIENTS" branch --show-current) 未提交文件数=$(git -C "$CLIENTS" status --porcelain | wc -l | tr -d ' ')"
  echo "forge $(git -C "$CLIENTS/../sparklore-forge" rev-parse --short HEAD) $(git -C "$CLIENTS/../sparklore-forge" branch --show-current) 未提交文件数=$(git -C "$CLIENTS/../sparklore-forge" status --porcelain | wc -l | tr -d ' ')"
} > "$RUN/evidence/commits.txt"

free_port() { "$PY" -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])'; }
wait_up() { for _ in $(seq 1 120); do kill -0 "$2" 2>/dev/null || return 1; curl -s -o /dev/null "$1" && return 0; sleep 0.5; done; return 1; }

FAKE_PORT="$(free_port)"
"$PY" "$HERE/fake_services.py" "$FAKE_PORT" "$RUN/fake-requests.jsonl" "$RUN/work/extensions/ext-foundry.json" > "$RUN/fake.log" 2>&1 &
FAKE_PID=$!; echo "fake $FAKE_PID" >> "$RUN/pids"
wait_up "http://127.0.0.1:$FAKE_PORT/health" "$FAKE_PID"

PORT="$(free_port)"
cd "$RUN/work"
# env -i：不带进本机的登录、模型密钥和 SPARKLORE_* 设置
env -i PATH="/usr/bin:/bin:/usr/sbin:/sbin" HOME="$RUN/home" TMPDIR="$RUN" LANG=en_US.UTF-8 \
  AUTH0_DOMAIN=off SPARKLORE_FORGE=off SPARKLORE_TOKEN_STORE=file SPARKLORE_DISABLE_AUTO_PACKAGES=1 \
  SPARKLORE_LOCAL_RUNTIME_ROOT="$RUN/home/runtimes" \
  SPARKLORE_LOCAL_COMPUTER_USE_URL="http://127.0.0.1:$FAKE_PORT/computer" OS_AGENT_TOKEN=fake-local \
  SPARKLORE_LOCAL_VOICE_URL="http://127.0.0.1:$FAKE_PORT/voice" SPARKLORE_VEC_EMBED_URL="http://127.0.0.1:$FAKE_PORT/embed" SPARKLORE_VEC_INDEX_URL="http://127.0.0.1:$FAKE_PORT/vecindex" \
  "$RUN/sparklore" -mode local -forge off -host 127.0.0.1 -addr "127.0.0.1:$PORT" \
  -data-dir "$RUN/data" -ext-dir "$RUN/work/extensions" > "$RUN/server.log" 2>&1 &
APP_PID=$!; echo "sparklore $APP_PID" >> "$RUN/pids"
wait_up "http://127.0.0.1:$PORT/" "$APP_PID"
printf 'BASE=http://127.0.0.1:%s\nFAKE=http://127.0.0.1:%s\n' "$PORT" "$FAKE_PORT" > "$RUN/env"
cat "$RUN/env" "$RUN/evidence/commits.txt"
echo "RUN=$RUN"
