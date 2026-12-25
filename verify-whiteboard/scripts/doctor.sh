#!/usr/bin/env bash
# 只读检查：这个实例还能不能用来检查。用法: doctor.sh <运行目录>
set -euo pipefail
RUN="$(cd "${1:?用法: doctor.sh <运行目录>}" && pwd)"
bad() { echo "不可用：$1" >&2; exit 1; }
[ -f "$RUN/.verify-whiteboard" ] && [ -f "$RUN/env" ] || bad "不是 start.sh 起好的目录"
. "$RUN/env"
while read -r name pid; do
  case "$(ps -p "$pid" -o command= 2>/dev/null || true)" in *"$RUN"*) ;; *) bad "$name ($pid) 不在运行";; esac
  port="${BASE##*:}"; [ "$name" = fake ] && port="${FAKE##*:}"
  lsof -nP -a -p "$pid" -iTCP:"$port" -sTCP:LISTEN >/dev/null || bad "端口 $port 不是 $name ($pid) 在听"
done < "$RUN/pids"
curl -fsS -o /dev/null "$BASE/" || bad "首页打不开"
curl -fsS "$FAKE/health" >/dev/null || bad "模拟服务没回应"
CLIENTS="$(cat "$RUN/clients-path")"
built="$(awk '$1=="clients"{print $2}' "$RUN/evidence/commits.txt")"; now="$(git -C "$CLIENTS" rev-parse --short HEAD)"
[ "$built" = "$now" ] || bad "实例是 $built 构建的，代码已到 $now，重起一个"
echo "可用：$BASE，clients $built"
