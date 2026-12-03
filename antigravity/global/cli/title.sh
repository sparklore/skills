#!/usr/bin/env bash
set -u

input="$(cat 2>/dev/null || true)"
[[ -z "$input" ]] && exit 0

parsed="$(printf '%s' "$input" | /usr/bin/jq -r '
  [
    (.agent_state // "idle"),
    (if .tool_confirmation_pending then "1" else "0" end),
    (.workspace.current_dir // .cwd // ""),
    (.conversation_title // "")
  ] | join("\u001f")
' 2>/dev/null)" || exit 0

IFS=$'\x1f' read -r state pending dir title <<< "$parsed"

if [[ "$pending" == "1" ]]; then
  icon="✋"
else
  case "$state" in
    working|tool_use|reviewing|initializing) icon="●" ;;
    error) icon="⚠" ;;
    *)     icon="✓" ;;
  esac
fi

folder=""
if [[ -n "$dir" ]]; then
  folder="$(basename "$dir")"
fi

if [[ -n "$title" ]]; then
  if (( ${#title} > 42 )); then
    title="${title:0:41}…"
  fi
  if [[ -n "$folder" ]]; then
    printf '%s %s — %s\n' "$icon" "$folder" "$title"
  else
    printf '%s agy — %s\n' "$icon" "$title"
  fi
elif [[ -n "$folder" ]]; then
  printf '%s agy · %s\n' "$icon" "$folder"
else
  printf '%s agy\n' "$icon"
fi
