---
name: release-prod
description: |
  Sparklore production release SOP: release from main directly (or optionally
  from dev with --from-dev / --pr), deploy sparklore-forge and sparklore-clients
  in order, verify deploy-prod succeeds, and align SemVer vX.Y.Z auto-tags. Use
  when the user asks to 发布线上, 部署线上, dev 合到 main, 发版打 tag, or run
  /release-prod.
---

# Sparklore — 生产发版与上线 SOP（默认只认 `main` -> Auto-Tag）

> **铁律**：正式发布默认只操作 `main`，不碰 `dev` 和 `dev-fix`；禁止在 `deploy-prod` 成功前给 `sparklore-forge` 或 `sparklore-clients` 打正式版本 `vX.Y.Z` tag；每次发布结束后两仓最新 `vX.Y.Z` tag 必须保持严格同号（单仓改动时通过未改动仓的 `sync-tag.yml` 秒级同步 git tag 与 GHCR SemVer 标签，不触发重建/重启）；只改文档时 `main` 可以比最新 tag 多出几个文档提交，不构建、不部署、不打新 tag；禁止 force-push `main`；禁止在 `.forge-ref` 尚未锁定要上线的 `sparklore-forge` 提交时发布 `sparklore-clients`；禁止让缺失 `PROD_READY_URLS` / `PROD_HEALTH_URL` 的发布静默通过（CI 已 fail-closed）。

## 1. 一键脚本入口（优先使用）

脚本路径：`sparklore-forge/scripts/ops/release-main.sh`

```bash
# 1) 预演检查（不改 git / PR / 远端）
./sparklore-forge/scripts/ops/release-main.sh --dry-run

# 2) 默认发布：直接基于本地 main 发布上线（不碰 dev/dev-fix，不走 PR，最快）
#    自动锁 clients/.forge-ref -> 推送有变更的 main -> CI 并行跑 test || build -> 串行先 forge 后 clients deploy-prod -> 两仓自动打对齐 vX.Y.Z tag
./sparklore-forge/scripts/ops/release-main.sh

# 3) 按需把 dev 合入 main 再发布（直接 fast-forward，不走 PR）
./sparklore-forge/scripts/ops/release-main.sh --from-dev

# 4) 按需把 dev 通过 PR 测试门禁合入 main 再发布（留 PR 记录，拦失败提交在 main 外）
./sparklore-forge/scripts/ops/release-main.sh --from-dev --pr --title "简短发布摘要"

# 其他可选参数：
#   --from BRANCH      指定任意源分支合入 main 再发布（--from-dev 等价于 --from dev）
#   --sync-dev         发布完成后顺手把本地和远端已有的 dev / dev-fix fast-forward 对齐到 main
#   --include-skills   同步发布 sibling skills 仓的 main
#   --tag vX.Y.Z       预期对齐版本号（用于提交说明与核验）
```

## 2. 执行流程（脚本与人工兜底同一真相）

1. **前置检查（Preflight）**
   - `sparklore-forge`、`sparklore-clients`（以及可选 `skills`）工作区必须干净。
   - `gh auth status` 已登录且具备 `repo` / `workflow` 权限。
   - 执行 `git fetch origin --tags`；确认本地 `main` 与 `origin/main` 无分叉（落后则自动 fast-forward，领先则作为本次发布目标）。
   - 若传了 `--from-dev` / `--from <branch>`，确认 `origin/main` 和本地 `main` 都是源分支的祖先；若同时传了 `--pr`，额外要求本地源分支已推送到远端。

2. **锁定 `sparklore-clients/.forge-ref`**
   - 若目标提交中 `sparklore-clients/.forge-ref` 与 `sparklore-forge` 目标 SHA 不一致，则在 `sparklore-clients` 的目标分支（默认 `main`，传 `--from` 时为源分支）更新 `.forge-ref` 并提交。
   - 原因：`sparklore-clients/.github/workflows/docker.yml` 会按 `.forge-ref` 精确检出 `sparklore-forge` 并校验 `HEAD` 一致。

3. **可选 PR `test` 门禁（仅 `--from-dev --pr` 或 `--from <branch> --pr` 时执行）**
   - 对有变更的仓库并行建 `<branch> -> main` PR，PR 仅运行 `test` job（跳过无用镜像构建），等两仓 `test` 全部变绿再推进。
   - 默认直推 `main` 跳过此步，由 `main` 流水线并行跑 `test || build` 兜底。

4. **推送 `main` 并行构建 + 串行 `deploy-prod` + CI 自动打 Tag**
   - 按顺序推送有变更的 `main`（先 `forge` 再 `clients`，确保 `.forge-ref` 指向的提交已在远端存在）。
   - 两仓 `main` 流水线并行运行：
     - `test-gate` 命中同 SHA 已通过的 PR `test` 时跳过重复单测；直推 `main` 时 `test` 与 `build` 并行跑，且 `deploy-prod` 强制依赖 `test` 和 `build` 全部成功。
     - `sparklore-forge` 先执行 `deploy-prod`（部署前定好版本号并给镜像打 `:X.Y.Z`，线上按这个版本启动，不用 `:dev`；`PROD_READY_URLS` 探针），通过后由 `tag-release` 用 `docker buildx imagetools create` 把 `:X.Y` 指到这个版本并推送 `vX.Y.Z`。
     - `sparklore-clients` 的 `deploy-prod` 自动等待所锁 `.forge-ref` 在 `sparklore-forge` 上出现 `v*` tag 后再重启线上容器，通过后由 `tag-release` 把 `:X.Y` 指到这个版本并推送对齐的 `vX.Y.Z`。
   - 脚本并行 `gh run watch` 监控两仓；若 `forge` 失败会自动取消 `clients` 流水线防止半发布。

5. **两仓 Tag 强同步与核验**
   - 双仓均有改动（含 `forge` 改动自动触发 `clients/.forge-ref` 更新）：若此前因绕过脚本导致 `forge` tag 落后于 `clients`，脚本会先通过 `sparklore-forge` 的 `sync-tag.yml` 补齐旧版本号，再推两仓 `main`，确保双仓一起递增到同一新 `vX.Y.Z`。
   - 仅单仓改动（例如只改了 `sparklore-clients`、`sparklore-forge` 无改动）：`clients` 完成 `deploy-prod` + `tag-release` 打出 `vX.Y.Z` 后，脚本自动触发 `sparklore-forge` 的 `.github/workflows/sync-tag.yml`（仅校验该提交已在 `main` 且已发布过 `v*` tag -> `docker buildx imagetools create` 秒级追加 `:X.Y.Z` / `:X.Y` -> 用 `GITHUB_TOKEN` 推送同号 git tag，不触发 `docker.yml` 重建或重启线上服务）。
   - 无代码改动但检测到历史 tag 漂移时，运行 `release-main.sh` 也会自动补齐落后仓的同号 tag。
   - 仅文档改动（文件全部命中该仓 `docker.yml` 的 `paths-ignore`）：只推 `main`，不启动流水线，不打 tag；`.forge-ref` 和同号 tag 仍指向最后一次发布的 `forge` 提交。名单只在 `docker.yml` 里改，脚本从那里读。
   - 执行 `git fetch origin --tags` 强制断言两仓要上线的提交与两仓最高 `vX.Y.Z` tag 完全一致。
   - 仅当显式传入 `--sync-dev` 时，才把可 fast-forward 的 `dev` / `dev-fix` 对齐到 `main` 并推送。
   - 退出时自动切回两仓原本所在的分支。

## 3. 常见坑与排障

| 现象 | 原因 | 处理 |
| :--- | :--- | :--- |
| 本地 `sparklore-forge` 跑 `go vet ./...` 在 `eval/coding-bench/` 报错 | `eval/coding-bench/` 未入 git 追踪，CI 干净检出不含该目录 | 本地用 `go vet $(go list ./... \| grep -v '/eval/coding-bench/')` |
| `clients` 校验 `sparklore-forge HEAD does not match pinned FORGE_REF` | `.forge-ref` 未更新或 `forge` 目标 SHA 未先推送远端 | 使用 `release-main.sh` 自动先推 `forge` 再推 `clients` |
| 报 `--pr requires --from-dev or --from <branch>` | 默认模式直接基于 `main` 发布，无法建 `main -> main` PR | 去掉 `--pr` 直接推 `main`，或加上 `--from-dev --pr` |
| `deploy-prod` 失败或报 `PROD_READY_URLS`/`PROD_HEALTH_URL` 为空 | 探针变量未配置或探针未返 200 | **不要打 tag**；用 `gh run view <id> --log-failed` 查日志；若改过 VM 脚本需确认生产主机部署脚本已同步 |
| 报 `is not running image version X.Y.Z` | VM 上还是旧部署脚本，没有接收版本号 | 按 `scripts/ops/env.prod.example` 在 `.env` 配好版本号、把 compose 的镜像标签改成取这个版本号，再在 VM 上跑 `preflight-prod-vm.sh --install-deploy-scripts` |
| 报 `has code that was never released` | 上次流水线没跑完或失败，`main` 上有没上线的代码；这次只有文档，推上去不会触发部署 | 先重跑那次 `main` 流水线，成功后再发 |

## 4. 交付汇报必填项

每次线上发版完成后，向用户列出：
1. 发布模式（直推 `main` 或 `--from-dev` / PR 链接）
2. 两仓 `main` `Docker Publish` Run ID 与结论（`test-gate` / `test` / `build` / `deploy-prod` / `tag-release`）
3. 对齐的 `vX.Y.Z` tag 与对应短 SHA（`sparklore-forge`、`sparklore-clients`）
4. `skills` 与 `--sync-dev` 同步状态（如包含）
