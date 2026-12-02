#!/usr/bin/env bash
set -u

input="$(cat 2>/dev/null || true)"
[[ -z "$input" ]] && exit 0

parsed="$(printf '%s' "$input" | /usr/bin/jq -r '
  (.context_window.current_usage // null) as $cu |
  (if $cu == null then -1 else
    (($cu.input_tokens // 0) + ($cu.cache_creation_input_tokens // 0) + ($cu.cache_read_input_tokens // 0)) as $tot |
    if $tot > 0 then ((($cu.cache_read_input_tokens // 0) * 100 / $tot) | floor) else -1 end
  end) as $cache_pct |
  ((.quota // {} | to_entries | map(select(.value.remaining_fraction != null)) | min_by(.value.remaining_fraction)) // null) as $min_q |
  [
    (.agent_state // "idle"),
    (if .tool_confirmation_pending then "1" else "0" end),
    (.model.display_name // .model.id // "no-model"),
    (.cycle_mode // ""),
    (if .sandbox.enabled then "1" else "0" end),
    ((.context_window.used_percentage // -1) | tostring),
    (if .exceeds_200k_tokens then "1" else "0" end),
    (((.subagents // []) | map(select(.status == "running")) | length) | tostring),
    ((.task_count // 0) | tostring),
    ((.artifact_count // 0) | tostring),
    ((.pending_input_count // 0) | tostring),
    ((.cost.total_usd // -1) | tostring),
    ((if $min_q != null then $min_q.value.remaining_fraction else -1 end) | tostring),
    ((.terminal_width // 120) | tostring),
    (.vim.mode // ""),
    ($cache_pct | tostring),
    ((if ($min_q != null and ($min_q.value.reset_in_seconds // -1) > 0) then ($min_q.value.reset_in_seconds | floor) else -1 end) | tostring)
  ] | join("\u001f")
' 2>/dev/null)" || exit 0

IFS=$'\x1f' read -r state pending model mode sandbox ctx_pct over_200k sub_run tasks arts queued cost_usd quota_frac width vim_mode cache_pct quota_reset_sec <<< "$parsed"

# ANSI (Tokyo Night palette)
RST=$'\033[0m'
DIM=$'\033[2m'
BOLD=$'\033[1m'
GRN=$'\033[38;5;114m'
CYN=$'\033[38;5;117m'
BLU=$'\033[38;5;111m'
YEL=$'\033[38;5;221m'
RED=$'\033[38;5;203m'
MAG=$'\033[38;5;176m'

if [[ "$pending" == "1" ]]; then
  badge="${BOLD}${YEL}APPROVE${RST}"
else
  case "$state" in
    idle)           badge="${GRN}READY${RST}" ;;
    working)        badge="${CYN}WORK${RST}" ;;
    tool_use)       badge="${BLU}TOOL${RST}" ;;
    reviewing)      badge="${YEL}REVIEW${RST}" ;;
    error)          badge="${BOLD}${RED}ERROR${RST}" ;;
    authenticating) badge="${YEL}AUTH${RST}" ;;
    initializing)   badge="${DIM}INIT${RST}" ;;
    *)              badge="${DIM}${state}${RST}" ;;
  esac
fi

out="$badge"
[[ -n "$vim_mode" ]] && out+=" ${MAG}[${vim_mode}]${RST}"
out+=" ${DIM}│${RST} ${BOLD}${model}${RST}"

if [[ -n "$mode" ]]; then
  out+=" ${DIM}(${mode})${RST}"
fi
if [[ "$sandbox" == "1" ]]; then
  out+=" ${GRN}⛨${RST}"
fi

# Context window gauge
if [[ "$ctx_pct" != "-1" && -n "$ctx_pct" ]]; then
  pct_int="$(awk -v p="$ctx_pct" 'BEGIN { printf "%d", (p + 0.5) }')"
  pct_str="$(awk -v p="$ctx_pct" 'BEGIN { printf "%.0f%%", p }')"
  ctx_col="$GRN"
  if [[ "$over_200k" == "1" || "$pct_int" -ge 80 ]]; then
    ctx_col="$RED"
  elif [[ "$pct_int" -ge 60 ]]; then
    ctx_col="$YEL"
  fi
  if [[ "${width:-120}" -ge 95 ]]; then
    filled=$(( (pct_int * 8 + 50) / 100 ))
    (( filled > 8 )) && filled=8
    (( filled < 0 )) && filled=0
    empty=$(( 8 - filled ))
    bar="$(printf '%*s' "$filled" '' | tr ' ' '█')$(printf '%*s' "$empty" '' | tr ' ' '░')"
    out+=" ${DIM}│${RST} ${ctx_col}${bar} ${pct_str}${RST}"
  else
    out+=" ${DIM}│${RST} ${ctx_col}${pct_str}${RST}"
  fi
fi

# Live KV cache hit rate (current_usage)
if [[ "$cache_pct" != "-1" && -n "$cache_pct" && "${width:-120}" -ge 90 ]]; then
  c_col="$GRN"
  (( cache_pct < 50 )) && c_col="$RED"
  (( cache_pct >= 50 && cache_pct < 80 )) && c_col="$YEL"
  out+=" ${DIM}│${RST} ${c_col}C:${cache_pct}%${RST}"
fi

# Quota remaining (lowest bucket) + reset countdown
if [[ "$quota_frac" != "-1" && -n "$quota_frac" && "${width:-120}" -ge 85 ]]; then
  q_pct="$(awk -v q="$quota_frac" 'BEGIN { printf "%.0f", q * 100 }')"
  q_col="$DIM"
  (( q_pct <= 20 )) && q_col="$RED"
  (( q_pct > 20 && q_pct <= 40 )) && q_col="$YEL"
  reset_str=""
  if [[ "${quota_reset_sec:- -1}" -gt 0 ]]; then
    d=$(( quota_reset_sec / 86400 ))
    h=$(( (quota_reset_sec % 86400) / 3600 ))
    m=$(( (quota_reset_sec % 3600) / 60 ))
    if (( d > 0 )); then
      reset_str="(${d}d${h}h)"
    elif (( h > 0 )); then
      reset_str="(${h}h${m}m)"
    else
      reset_str="(${m}m)"
    fi
  fi
  out+=" ${DIM}│${RST} ${q_col}Q:${q_pct}%${reset_str}${RST}"
fi

# Optional active counters
extras=()
(( ${sub_run:-0} > 0 )) && extras+=("${CYN}sub:${sub_run}${RST}")
(( ${tasks:-0} > 0 ))   && extras+=("${BLU}tasks:${tasks}${RST}")
(( ${arts:-0} > 0 ))    && extras+=("${MAG}art:${arts}${RST}")
(( ${queued:-0} > 0 ))  && extras+=("${YEL}q:${queued}${RST}")
if [[ "$cost_usd" != "-1" && -n "$cost_usd" && "${width:-120}" -ge 110 ]]; then
  cost_fmt="$(awk -v c="$cost_usd" 'BEGIN { if (c > 0) printf "$%.2f", c }')"
  [[ -n "$cost_fmt" ]] && extras+=("${DIM}${cost_fmt}${RST}")
fi

if (( ${#extras[@]} > 0 )); then
  out+=" ${DIM}│${RST} ${extras[*]}"
fi

printf '%s\n' "$out"
