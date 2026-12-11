---
name: release-prod
description: |
  Sparklore production release SOP: merge dev into main via PR CI gate, deploy
  sparklore-forge and sparklore-clients in order, verify deploy-prod succeeds,
  then create and align SemVer vX.Y.Z tags. Use when the user asks to 发布线上,
  部署线上, dev 合到 main, 发版打 tag, or run /release-prod.
---

# Sparklore — 生产发版与上线 SOP（`dev` -> `main` -> Tag）

> **铁律**：禁止在 `deploy-prod` 成功前给 `sparklore-forge` 或 `sparklore-clients` 打正式版本 `vX.Y.Z` tag；禁止直接 force-push `main`；禁止在 `.forge-ref` 尚未锁定目标 `sparklore-forge/dev` SHA 时发布 `sparklore-clients`。

## 1. 一键脚本入口（优先使用）

脚本路径：`sparklore-forge/scripts/ops/release-main.sh`

```bash
# 1) 预演检查（不改 git / PR / 远端）
./sparklore-forge/scripts/ops/release-main.sh --dry-run

# 2) 标准上线（自动锁 .forge-ref -> 建 PR 过 CI -> 先发 forge 并等 deploy-prod 成功再打 tag -> 再发 clients 等 deploy-prod + 自动对齐 tag）
./sparklore-forge/scripts/ops/release-main.sh --title "简短发布摘要"

# 可选参数：
#   --tag vX.Y.Z       手动指定对齐版本号（默认 max(forge_tags, clients_tags) + 1 patch）
#   --include-skills   同步把 sibling skills 仓的 dev 合到 main
#   --direct           跳过 dev -> main PR 门禁，直接 ff-push main（仍会等 deploy-prod 通过再打 tag）
```

## 2. 标准执行顺序（脚本与人工兜底同一真相）

1. **前置检查（Preflight）**
   - `sparklore-forge`、`sparklore-clients`（以及可选 `skills`）工作区必须干净。
   - `gh auth status` 已登录且具备 `repo` / `workflow` 权限。
   - 执行 `git fetch origin --tags`；确认 `dev == origin/dev`，且 `origin/main` 是 `dev` 的祖先（可严格 fast-forward）。
   - 计算下一个对齐版本：`max(forge v*, clients v*) + 1 patch`。

2. **锁定 `sparklore-clients/.forge-ref`**
   - 若 `sparklore-clients/.forge-ref` 与 `sparklore-forge` 的 `dev` 40 位 SHA 不一致：
     - 在 `sparklore-clients` 的 `dev` 分支更新 `.forge-ref` 为 `sparklore-forge/dev` 完整 40 位 SHA 并提交。
     - 将 `dev` fast-forward 到 `dev-fix`（若可 ff），推送 `origin dev`（与 `dev-fix`）。
   - 原因：`sparklore-clients/.github/workflows/docker.yml` 会按 `.forge-ref` 精确检出 `sparklore-forge` 并校验 `HEAD` 一致。

3. **PR CI 门禁（`dev` -> `main`，不触发线上部署）**
   - 对有变更的仓库建 `dev` -> `main` PR（标题 `release: merge dev into main (...)`）。
   - 等待两个仓的 `Docker Publish` PR Checks（`test` + `build`）全部变绿再进入部署。
   - 任一 PR 检查失败立即停止，回 `dev-fix` 修复后再重跑。

4. **先部署 `sparklore-forge`，成功后再打 Tag**
   - 用 **fast-forward 推送**合并到 `main`（`git push origin <forge_dev_sha>:refs/heads/main`）。
     - **不要用会产生新 SHA 的 `gh pr merge --rebase` 或 squash**：fast-forward 推送既自动将 GitHub PR 标为 `MERGED`，又保持 `main` 与 `.forge-ref` 的 40 位 SHA 完全一致。
   - 盯住 `sparklore-forge` `main` 触发的 `Docker Publish`（`test` -> `build` -> `deploy-prod` + readiness 探针），执行 `gh run watch <run_id> --exit-status`。
   - **只有 `deploy-prod` 成功后**，才在 `sparklore-forge` 打 annotated tag `vX.Y.Z` 并推送 `origin refs/tags/vX.Y.Z`。
     - 注意：`sparklore-forge` 的 `docker.yml` 监听 `tags: ['v*']`，推送 tag 会补发 `:X.Y.Z` / `:X.Y` SemVer 镜像标签并做一次发布验证。

5. **再部署 `sparklore-clients`，验证自动对齐 Tag**
   - 同样用 fast-forward 推送 `git push origin <clients_dev_sha>:refs/heads/main`（自动关闭 PR 为 `MERGED`）。
   - 盯住 `sparklore-clients` `main` 触发的 `Docker Publish`（`test` -> `build` -> `deploy-prod` + 健康检查 -> `tag-release`）。
   - `sparklore-clients` 的 `tag-release` job 会在 `deploy-prod` 成功后自动读取 `sparklore-forge` 远端 tag，并给 `sparklore-clients` 打出对齐的 `vX.Y.Z` tag（用 `GITHUB_TOKEN` 推送，不触发重复流水线）。
   - 执行 `git fetch origin --tags` 核验两仓均已存在 `vX.Y.Z` 且指向各自 `origin/main`。

6. **收尾与本地分支对齐**
   - 可选：将 `skills` 的 `dev` fast-forward 到 `main` 并推送 `origin/main`（`skills` 无发布 CI 与 SemVer tag）。
   - 本地 `main` / `dev` / `dev-fix` 对齐远端，确认工作区干净。

## 3. 常见坑与排障

| 现象 | 原因 | 处理 |
| :--- | :--- | :--- |
| 本地 `sparklore-forge` 跑 `go vet ./...` 在 `eval/coding-bench/` 报错 | `eval/coding-bench/` 未入 git 追踪，CI 干净检出不含该目录 | 本地用 `go vet $(go list ./... \| grep -v '/eval/coding-bench/')` |
| `clients` PR 校验 `sparklore-forge HEAD does not match pinned FORGE_REF` | `.forge-ref` 未更新或 `forge` 目标 SHA 未推送远端 | 先推 `forge/dev`，再更新 `.forge-ref` 并推 `clients/dev` |
| `gh pr merge --rebase` 导致 `main` SHA 与 `dev` 不同 | GitHub 重写 committer 生成新 SHA，破坏 `.forge-ref` 对齐 | 始终使用 fast-forward 推送 `git push origin <sha>:refs/heads/main` |
| `deploy-prod` 失败 | 健康探针未返回 200 或远端容器启动失败 | **不要打 tag**；用 `gh run view <id> --log-failed` 查日志，必要时回滚到上一个 `vX.Y.Z` 镜像 |

## 4. 交付汇报必填项

每次线上发版完成后，向用户列出：
1. 两仓 PR 编号与链接（若走 PR 门禁）
2. 两仓 `main` `Docker Publish` Run ID 与结论（`test` / `build` / `deploy-prod` / `tag-release`）
3. 对齐的 `vX.Y.Z` tag 与对应短 SHA（`sparklore-forge`、`sparklore-clients`）
4. `skills` 同步状态（如包含）
