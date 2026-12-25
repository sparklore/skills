#!/usr/bin/env bash
# 只停 start.sh 记下的 PID，删掉实例数据，留下 evidence/。
# 用法: stop.sh <运行目录>
set -euo pipefail
RUN="$(cd "${1:?用法: stop.sh <运行目录>}" && pwd)"
[ -f "$RUN/.verify-whiteboard" ] || { echo "$RUN 不是 start.sh 建的目录，不动" >&2; exit 1; }
if [ -f "$RUN/pids" ]; then
  while read -r name pid; do
    cmd="$(ps -p "$pid" -o command= 2>/dev/null || true)"
    case "$cmd" in
      *"$RUN"*) kill "$pid"; for _ in $(seq 1 40); do kill -0 "$pid" 2>/dev/null || break; sleep 0.25; done
        if kill -0 "$pid" 2>/dev/null; then echo "$name ($pid) 10 秒还没退出，数据先不删" >&2; exit 1; fi
        echo "已停 $name ($pid)";;
      "") echo "$name ($pid) 早已退出";;
      *) echo "PID $pid 已经是别的程序，不动：$cmd" >&2;;
    esac
  done < "$RUN/pids"
fi
cp "$RUN"/*.log "$RUN/fake-requests.jsonl" "$RUN/evidence/" 2>/dev/null || true
chmod -R u+w "$RUN/home" "$RUN/work" "$RUN/data" 2>/dev/null || true
rm -rf "$RUN/home" "$RUN/work" "$RUN/data" "$RUN/sparklore" "$RUN/pids" "$RUN/env" "$RUN"/*.log "$RUN/fake-requests.jsonl"
echo "证据留在 $RUN/evidence"
