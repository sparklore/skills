---
name: release-prod
description: |
  Sparklore production release SOP: merge dev into main via PR CI gate, deploy
  sparklore-forge and sparklore-clients in order, verify deploy-prod succeeds,
  then create and align SemVer vX.Y.Z tags. Use when the user asks to 发布线上,
  部署线上, dev 合到 main, 发版打 tag, or run /release-prod.
---

# Sparklore — 生产发版与上线 SOP（`dev` -> `main` -> Auto-Tag）

> **铁律**：禁止在 `deploy-prod` 成功前给 `sparklore-forge` 或 `sparklore-clients` 打正式版本 `vX.Y.Z` tag；禁止直接 force-push `main`；禁止在 `.forge-ref` 尚未锁定目标 `sparklore-forge/dev` SHA 时发布 `sparklore-clients`；禁止让缺失 `PROD_READY_URLS` / `PROD_HEALTH_URL` 的发布静默通过（CI 已 fail-closed）。

## 1. 一键脚本入口（优先使用）

脚本路径：`sparklore-forge/scripts/ops/release-main.sh`

```bash
# 1) 预演检查（不改 git / PR / 远端）
./sparklore-forge/scripts/ops/release-main.sh --dry-run

# 2) 标准上线（锁 .forge-ref -> 并行 PR test 门禁 -> 并行推 main 复用 PR test 并行构建 linux/amd64 -> 串行先 forge 后 clients deploy-prod -> 两仓 CI 自动 imagetools 重打 SemVer 镜像标签并推 vX.Y.Z tag）
./sparklore-forge/scripts/ops/release-main.sh --title "简短发布摘要"

# 可选参数：
#   --tag vX.Y.Z       预期对齐版本号（用于提交说明与核验）
#   --include-skills   同步把 sibling skills 仓的 dev 合到 main
#   --direct           跳过 dev -> main PR 门禁，直接推 main 并行跑 test || build -> deploy-prod -> auto-tag
```

## 2. 标准执行顺序（脚本与人工兜底同一真相）

1. **前置检查（Preflight）**
   - `sparklore-forge`、`sparklore-clients`（以及可选 `skills`）工作区必须干净。
   - `gh auth status` 已登录且具备 `repo` / `workflow` 权限。
   - 执行 `git fetch origin --tags`；确认 `dev == origin/dev`，且 `origin/main` 是 `dev` 的祖先（可严格 fast-forward）。

2. **锁定 `sparklore-clients/.forge-ref`**
   - 若 `sparklore-clients/.forge-ref` 与 `sparklore-forge` 的 `dev` 40 位 SHA 不一致：
     - 在 `sparklore-clients` 的 `dev` 分支更新 `.forge-ref` 为 `sparklore-forge/dev` 完整 40 位 SHA 并提交。
     - 将 `dev` fast-forward 到 `dev-fix`（若可 ff），推送 `origin dev`（与 `dev-fix`）。

3. **并行 PR `test` 门禁（`dev` -> `main`，PR 不做镜像构建）**
   - 对有变更的仓库并行建 `dev` -> `main` PR（标题 `release: merge dev into main (...)`）。
   - PR 仅运行 `test` job（跳过无用的 `push: false` 镜像构建），等待两仓 `test` 全部变绿再进入部署。

4. **并行推 `main` 构建 + 串行 `deploy-prod` + CI 自动打 Tag**
   - 用 **fast-forward 推送**同时将两仓 `dev` 推到 `main`（`git push origin <dev_sha>:refs/heads/main`）。
     - **不要用会产生新 SHA 的 `gh pr merge --rebase` 或 squash**：fast-forward 推送既自动将 PR 标为 `MERGED`，又保持 `main` 与 `.forge-ref` 的 40 位 SHA 一致，并命中 `test-gate` 的同 SHA PR 测试复用。
   - 两仓 `main` 流水线自动执行：
     - `test-gate` 命中同 SHA 已通过的 PR `test` 后跳过重复单测；若未命中（例如 `--direct`）则 `test` 与 `build` 并行执行，且 `deploy-prod` 强制要求 `test` 与 `build` 都成功。
     - 两仓并行构建 `linux/amd64` 镜像（通过 `mirror.gcr.io` 规避 Docker Hub 限流/504；多架构保留在 `workflow_dispatch` 参数）。
     - `sparklore-forge` 先执行 `deploy-prod`（VM 脚本带 `--wait --wait-timeout 90` 等待 `quest`/`bff`/`bridge`/`agent` 全部 `healthy` + `PROD_READY_URLS` 探针），通过后由 `tag-release` 用 `docker buildx imagetools create` 秒级追加 `:X.Y.Z` / `:X.Y` 标签并推送 `vX.Y.Z`（用 `GITHUB_TOKEN` 推送，不触发第三遍 CI）。
     - `sparklore-clients` 的 `deploy-prod` 自动等待所锁 `.forge-ref` 在 `sparklore-forge` 上出现 `v*` tag 后才重启线上 `sparklore-clients`（VM 脚本带 `--wait --wait-timeout 90` + `PROD_HEALTH_URL` fail-closed 探针），通过后由 `tag-release` 追加 SemVer 镜像标签并推送对齐的 `vX.Y.Z` tag。

5. **收尾与本地分支对齐**
   - 两仓执行 `git fetch origin --tags` 核验 `vX.Y.Z` 均已存在且指向各自 `origin/main`。
   - 保持本地 `main` / `dev` / `dev-fix` 对齐远端且工作区干净。

## 3. 常见坑与排障

| 现象 | 原因 | 处理 |
| :--- | :--- | :--- |
| 本地 `sparklore-forge` 跑 `go vet ./...` 在 `eval/coding-bench/` 报错 | `eval/coding-bench/` 未入 git 追踪，CI 干净检出不含该目录 | 本地用 `go vet $(go list ./... \| grep -v '/eval/coding-bench/')` |
| `clients` PR 校验 `sparklore-forge HEAD does not match pinned FORGE_REF` | `.forge-ref` 未更新或 `forge` 目标 SHA 未推送远端 | 先推 `forge/dev`，再更新 `.forge-ref` 并推 `clients/dev` |
| `gh pr merge --rebase` 导致 `main` SHA 与 `dev` 不同 | GitHub 重写 committer 生成新 SHA，破坏 `.forge-ref` 与 `test-gate` 复用 | 始终使用 fast-forward 推送 `git push origin <sha>:refs/heads/main` |
| `deploy-prod` 失败或报 `PROD_READY_URLS`/`PROD_HEALTH_URL` 为空 | 探针变量未配置、容器未在 90s 内 `healthy` 或探针未返 200 | **不要打 tag**；用 `gh run view <id> --log-failed` 查日志；若改过 VM 脚本需确认生产主机 `/opt/stacks/sparklore` 或 forced-command 路径已同步 |

## 4. 交付汇报必填项

每次线上发版完成后，向用户列出：
1. 两仓 PR 编号与链接（若走 PR 门禁）
2. 两仓 `main` `Docker Publish` Run ID 与结论（`test-gate` / `test` / `build` / `deploy-prod` / `tag-release`）
3. 对齐的 `vX.Y.Z` tag 与对应短 SHA（`sparklore-forge`、`sparklore-clients`）
4. `skills` 同步状态（如包含）
