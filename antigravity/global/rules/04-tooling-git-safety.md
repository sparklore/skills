---
trigger: model_decision
description: "Apply when running shell scripts, Python one-liners, Go tests, gcloud commands, or git branch/merge/PR operations."
---

# Shell Tooling & Git Safety

1. **Shell & Command Hygiene**:
   - For multi-line or quote-heavy Python snippets, always use a single-quoted heredoc (`python3 - <<'EOF' ... EOF`) instead of nested quotes in `python3 -c "..."`.
   - Before running `go test`, confirm `go.mod` or `go.work` exists in the target working directory (never run `go test ./...` from a parent folder without a Go module).
   - Never run interactive `gcloud auth login` inside an agent shell without `--no-launch-browser` and `CLOUDSDK_CORE_DISABLE_PROMPTS=1`.
2. **Git & PR Discipline**:
   - Confirm the current and target branch before committing, merging, or opening a PR; never merge into `main` or `dev` when the user specified a feature branch.
   - Verify created PR URLs with `gh pr view` before reporting them.
   - Never commit stray local dumps (`*.db`, `*.db-wal`, `.DS_Store`, `build-errors.log`, `.env`).
