#!/usr/bin/env bash
# Sync team Antigravity configuration from github.com/sparklore/skills (antigravity/).
#
# Usage examples:
#   ./sync-antigravity.sh --dry-run --all --workspace=/path/to/Sparklore/workspace --dao=/path/to/Lab/dao
#   ./sync-antigravity.sh --global --cli
#   ./sync-antigravity.sh --workspace=/path/to/Sparklore/workspace
#   ./sync-antigravity.sh --workspace=/path/to/Sparklore/workspace --projects=workspace,forge,clients,world-studio
#   ./sync-antigravity.sh --dao=/path/to/Lab/dao --git-exclude
#   ./sync-antigravity.sh --install-upstream
#
# Compatible with macOS /bin/bash 3.2. Never deletes unrelated user configs or secrets.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
AG_GLOBAL="$SCRIPT_DIR/global"
AG_PROJECTS="$SCRIPT_DIR/projects"

DRY_RUN=0
DO_GLOBAL=0
DO_CLI=0
DO_UPSTREAM=0
GIT_EXCLUDE=0
WORKSPACE_ROOT=""
DAO_ROOT=""
PROJECTS_FILTER=""

usage() {
  cat <<'EOF'
Usage: sync-antigravity.sh [OPTIONS]

Options:
  --all                 Enable --global, --cli, and auto-detected project packs
  --global              Sync ~/.gemini/config/rules/ and lightweight bundled plugins
  --cli                 Sync ~/.gemini/antigravity-cli/{statusline.sh,title.sh,settings.json}
  --workspace=PATH      Path to Sparklore multi-repo workspace directory
  --dao=PATH            Path to Lab/dao (github.com/sparklore/DAO) repository
  --projects=CSV        Comma subset: workspace,forge,clients,world-studio,atelier,dao
  --git-exclude         Add Antigravity local files to each repo's .git/info/exclude
  --install-upstream    Install recommended upstream skills/plugins via agy / npx skills
  --dry-run             Print planned actions without writing files
  -h, --help            Show this help message
EOF
}

for arg in "$@"; do
  case "$arg" in
    --all)
      DO_GLOBAL=1
      DO_CLI=1
      ;;
    --global)
      DO_GLOBAL=1
      ;;
    --cli)
      DO_CLI=1
      ;;
    --workspace=*)
      raw="${arg#--workspace=}"
      [ -d "$raw" ] || { echo "invalid --workspace: $raw" >&2; exit 1; }
      WORKSPACE_ROOT="$(cd "$raw" && pwd)"
      ;;
    --dao=*)
      raw="${arg#--dao=}"
      [ -d "$raw" ] || { echo "invalid --dao: $raw" >&2; exit 1; }
      DAO_ROOT="$(cd "$raw" && pwd)"
      ;;
    --projects=*)
      PROJECTS_FILTER="$(echo "${arg#--projects=}" | tr ',' ' ')"
      ;;
    --git-exclude)
      GIT_EXCLUDE=1
      ;;
    --install-upstream)
      DO_UPSTREAM=1
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown argument: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [ "$DO_GLOBAL" -eq 0 ] && [ "$DO_CLI" -eq 0 ] && [ -z "$WORKSPACE_ROOT" ] && [ -z "$DAO_ROOT" ] && [ "$DO_UPSTREAM" -eq 0 ]; then
  usage
  exit 1
fi

log() {
  printf '%s\n' "$*"
}

want_project() {
  local name="$1"
  if [ -z "$PROJECTS_FILTER" ]; then
    return 0
  fi
  local p
  for p in $PROJECTS_FILTER; do
    [ "$p" = "$name" ] && return 0
  done
  return 1
}

copy_file() {
  local src="$1"
  local dest="$2"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "[dry-run] copy $src -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  log "wrote $dest"
}

sync_dir() {
  local src="$1"
  local dest="$2"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "[dry-run] rsync $src/ -> $dest/"
    return 0
  fi
  mkdir -p "$dest"
  rsync -a --delete --exclude '.DS_Store' --exclude '__pycache__' "$src/" "$dest/"
  log "synced $dest/"
}

ensure_git_exclude() {
  local repo="$1"
  shift
  [ "$GIT_EXCLUDE" -eq 1 ] || return 0
  [ -d "$repo/.git" ] || [ -f "$repo/.git" ] || return 0
  local git_dir
  git_dir="$(git -C "$repo" rev-parse --git-dir 2>/dev/null || true)"
  [ -n "$git_dir" ] || return 0
  case "$git_dir" in
    /*) ;;
    *) git_dir="$repo/$git_dir" ;;
  esac
  local exclude_file="$git_dir/info/exclude"
  local pattern
  if [ "$DRY_RUN" -eq 1 ]; then
    log "[dry-run] ensure git exclude entries in $exclude_file: $*"
    return 0
  fi
  mkdir -p "$(dirname "$exclude_file")"
  touch "$exclude_file"
  for pattern in "$@"; do
    if ! grep -qxF "$pattern" "$exclude_file"; then
      printf '%s\n' "$pattern" >> "$exclude_file"
      log "excluded in $exclude_file: $pattern"
    fi
  done
}

# 1. Global Antigravity rules + lightweight custom plugins
if [ "$DO_GLOBAL" -eq 1 ]; then
  log "=== Syncing global rules & bundled plugins (~/.gemini/config) ==="
  for rule_file in "$AG_GLOBAL/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    copy_file "$rule_file" "$HOME/.gemini/config/rules/$(basename "$rule_file")"
  done
  for plugin_dir in "$AG_GLOBAL/plugins/"*/; do
    [ -d "$plugin_dir" ] || continue
    pname="$(basename "$plugin_dir")"
    sync_dir "${plugin_dir%/}" "$HOME/.gemini/config/plugins/$pname"
  done
fi

# 2. Antigravity CLI HUD, title, and settings.json merge
if [ "$DO_CLI" -eq 1 ]; then
  log "=== Syncing Antigravity CLI scripts & settings (~/.gemini/antigravity-cli) ==="
  CLI_DIR="$HOME/.gemini/antigravity-cli"
  copy_file "$AG_GLOBAL/cli/statusline.sh" "$CLI_DIR/statusline.sh"
  copy_file "$AG_GLOBAL/cli/title.sh" "$CLI_DIR/title.sh"
  if [ "$DRY_RUN" -eq 0 ]; then
    chmod +x "$CLI_DIR/statusline.sh" "$CLI_DIR/title.sh"
  fi

  SETTINGS_DEST="$CLI_DIR/settings.json"
  TEMPLATE_SRC="$AG_GLOBAL/cli/settings.template.json"
  WS_TRUST="${WORKSPACE_ROOT:-$HOME/Projects/Sparklore/workspace}"
  PROJ_TRUST="$(dirname "$WS_TRUST")"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "[dry-run] merge $TEMPLATE_SRC -> $SETTINGS_DEST (trustedWorkspaces += $PROJ_TRUST, $WS_TRUST)"
  else
    mkdir -p "$CLI_DIR"
    if [ -f "$SETTINGS_DEST" ]; then
      cp "$SETTINGS_DEST" "$SETTINGS_DEST.bak"
      log "backed up existing settings -> $SETTINGS_DEST.bak"
    fi
    python3 - "$TEMPLATE_SRC" "$SETTINGS_DEST" "$HOME" "$PROJ_TRUST" "$WS_TRUST" <<'PY'
import json, pathlib, sys

tpl_path, dst_path, home, proj_root, ws_root = sys.argv[1:6]
raw_tpl = pathlib.Path(tpl_path).read_text()
raw_tpl = (
    raw_tpl.replace("__HOME__", home)
    .replace("__PROJECTS_ROOT__", proj_root)
    .replace("__SPARKLORE_WORKSPACE__", ws_root)
)
tpl = json.loads(raw_tpl)

dst_p = pathlib.Path(dst_path)
if dst_p.is_file():
    try:
        cur = json.loads(dst_p.read_text())
    except Exception:
        cur = {}
else:
    cur = {}

for key in ("$schema", "altScreenMode", "colorScheme", "enableTerminalSandbox", "notifications", "pickerGrouping", "showFeedbackSurvey", "showTips", "statusLine", "title", "toolPermission"):
    if key in tpl:
        cur[key] = tpl[key]

cur_perm = cur.get("permissions") if isinstance(cur.get("permissions"), dict) else {}
tpl_perm = tpl.get("permissions", {})
for bucket in ("allow", "deny", "ask"):
    merged = list(cur_perm.get(bucket, []))
    for item in tpl_perm.get(bucket, []):
        if item not in merged:
            merged.append(item)
    cur_perm[bucket] = merged
cur["permissions"] = cur_perm

trusted = list(cur.get("trustedWorkspaces", []))
for ws in tpl.get("trustedWorkspaces", []):
    if ws and ws not in trusted:
        trusted.append(ws)
cur["trustedWorkspaces"] = trusted

dst_p.write_text(json.dumps(cur, indent=2, ensure_ascii=False) + "\n")
print(f"merged settings -> {dst_p}")
PY
  fi
fi

# 3. Sparklore multi-repo workspace & sibling repos
if [ -n "$WORKSPACE_ROOT" ]; then
  log "=== Syncing Sparklore workspace ($WORKSPACE_ROOT) ==="

  if want_project "workspace"; then
    copy_file "$AG_PROJECTS/sparklore-workspace/AGENTS.md" "$WORKSPACE_ROOT/AGENTS.md"
    copy_file "$AG_PROJECTS/sparklore-workspace/CLAUDE.md" "$WORKSPACE_ROOT/CLAUDE.md"
    copy_file "$AG_PROJECTS/sparklore-workspace/.antigravityignore" "$WORKSPACE_ROOT/.antigravityignore"
    copy_file "$AG_PROJECTS/sparklore-workspace/.agents/product-marketing.md" "$WORKSPACE_ROOT/.agents/product-marketing.md"
    copy_file "$AG_PROJECTS/sparklore-workspace/.agents/rules/workspace-guideline.md" "$WORKSPACE_ROOT/.agents/rules/workspace-guideline.md"
    copy_file "$AG_PROJECTS/sparklore-workspace/.agents/workflows/multi_repo_sync_and_health.py" "$WORKSPACE_ROOT/.agents/workflows/multi_repo_sync_and_health.py"
    sync_dir "$AG_PROJECTS/sparklore-workspace/.agents/plugins/sparklore-engineering" "$WORKSPACE_ROOT/.agents/plugins/sparklore-engineering"
  fi

  if want_project "forge" && [ -d "$WORKSPACE_ROOT/sparklore-forge" ]; then
    FORGE_DIR="$WORKSPACE_ROOT/sparklore-forge"
    if [ "$DRY_RUN" -eq 1 ]; then
      log "[dry-run] run $SKILLS_ROOT/install-local.sh --project-root=$FORGE_DIR"
    else
      "$SKILLS_ROOT/install-local.sh" --project-root="$FORGE_DIR"
    fi
    copy_file "$AG_PROJECTS/sparklore-forge/.antigravityignore" "$FORGE_DIR/.antigravityignore"
    sync_dir "$AG_PROJECTS/sparklore-workspace/.agents/plugins/sparklore-engineering" "$FORGE_DIR/.agents/plugins/sparklore-engineering"
    ensure_git_exclude "$FORGE_DIR" ".antigravityignore" ".agents/plugins/"
  fi

  if want_project "clients" && [ -d "$WORKSPACE_ROOT/sparklore-clients" ]; then
    CLIENTS_DIR="$WORKSPACE_ROOT/sparklore-clients"
    if [ "$DRY_RUN" -eq 1 ]; then
      log "[dry-run] run $SKILLS_ROOT/install-local.sh --project-root=$CLIENTS_DIR"
    else
      "$SKILLS_ROOT/install-local.sh" --project-root="$CLIENTS_DIR"
    fi
    copy_file "$AG_PROJECTS/sparklore-clients/.antigravityignore" "$CLIENTS_DIR/.antigravityignore"
    sync_dir "$AG_PROJECTS/sparklore-workspace/.agents/plugins/sparklore-engineering" "$CLIENTS_DIR/.agents/plugins/sparklore-engineering"
    ensure_git_exclude "$CLIENTS_DIR" ".antigravityignore" ".agents/plugins/"
  fi

  if want_project "world-studio" && [ -d "$WORKSPACE_ROOT/world-studio" ]; then
    WS_STUDIO="$WORKSPACE_ROOT/world-studio"
    copy_file "$AG_PROJECTS/world-studio/.antigravityignore" "$WS_STUDIO/.antigravityignore"
    sync_dir "$AG_PROJECTS/world-studio/.agents/rules" "$WS_STUDIO/.agents/rules"
    copy_file "$AG_PROJECTS/world-studio/.agents/workflows/lookdev_qc_gate.py" "$WS_STUDIO/.agents/workflows/lookdev_qc_gate.py"
    ensure_git_exclude "$WS_STUDIO" ".antigravityignore" ".agents/workflows/" ".agents/plugins/" ".agents/rules/"
  fi

  if want_project "atelier" && [ -d "$WORKSPACE_ROOT/wt-atelier-commerce" ]; then
    copy_file "$AG_PROJECTS/wt-atelier-commerce/.agents/rules/atelier-design-guardrails.md" "$WORKSPACE_ROOT/wt-atelier-commerce/.agents/rules/atelier-design-guardrails.md"
  fi
fi

# 4. Lab/dao pack
if [ -n "$DAO_ROOT" ] && want_project "dao"; then
  log "=== Syncing Lab/dao ($DAO_ROOT) ==="
  copy_file "$AG_PROJECTS/lab-dao/AGENTS.md" "$DAO_ROOT/AGENTS.md"
  copy_file "$AG_PROJECTS/lab-dao/.antigravityignore" "$DAO_ROOT/.antigravityignore"
  sync_dir "$AG_PROJECTS/lab-dao/.agents/rules" "$DAO_ROOT/.agents/rules"
  sync_dir "$AG_PROJECTS/lab-dao/.agents/plugins/hyperframes-video-studio" "$DAO_ROOT/.agents/plugins/hyperframes-video-studio"
  ensure_git_exclude "$DAO_ROOT" ".antigravityignore" ".agents/rules/" ".agents/plugins/"
fi

# 5. Optional upstream skills / plugins installation
if [ "$DO_UPSTREAM" -eq 1 ]; then
  log "=== Installing recommended upstream skills & plugins ==="
  if command -v npx >/dev/null 2>&1; then
    for spec in \
      "google-labs-code/stitch-skills" \
      "kaankiziltug/logo-design-skill" \
      "emilkowalski/skills"; do
      if [ "$DRY_RUN" -eq 1 ]; then
        log "[dry-run] npx --yes skills add $spec -g -y"
      else
        npx --yes skills add "$spec" -g -y || log "warn: failed upstream skill install for $spec"
      fi
    done
  else
    log "warn: npx not found; install Stitch/logo-design skills manually from manifests/plugins-and-skills.json"
  fi
  log "Note: Install official Antigravity plugins (gemini-api, google-cloud-developer, demolab, modern-web-guidance-plugin, egm) from Antigravity Customizations / Marketplace UI, and keep google-developer-knowledge disabled."
fi

log "sync-antigravity done."
