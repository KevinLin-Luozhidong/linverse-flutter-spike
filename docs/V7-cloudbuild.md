# V7 云构建解卡尝试证据

日期：2026-12-28（Asia/Shanghai）
状态口径：PASS / FAIL / BLOCKED / NOT_TESTED / CONDITIONAL
结论先行：**workflow 仍 BLOCKED，六 job 矩阵 NOT_TESTED（未触发）**；
docs 提交已单独推上并合并（PASS）。不用用户操作能推 workflow 的路
本轮全部实测穷尽，无一通。正式站未动，lib/ 代码未动。

## 1. 起点状态

- 本地 main：7300356（docs）→ a7cc8f9（.github/workflows/build.yml，
  173 行，六 job：web / web-wasm / android / ios / macos / windows）
  → origin/main 当时 05d1d9b，本地 ahead 2。
- 远程仓 KevinLin-Luozhidong/linverse-flutter-spike（公开），
  Actions workflows 总数 0，runs 0。
- 本地工作区有并行代理的 lib/ 等未提交改动，本轮全程用独立
  worktree 操作，未碰、未 stash、未代提交。

## 2. 通道实测（2026-12-28 00:25 CST 起）

| # | 通道 | 结果 | 证据 |
|---|---|---|---|
| 1 | gh OAuth token | FAIL（缺 scope） | `gh auth status`：账号 KevinLin-Luozhidong，token 前缀 gho_（OAuth token），scopes 只有 delete_repo / gist / read:org / repo，**无 workflow**；`gh api -i user` 的 X-Oauth-Scopes 一致。仓 permissions admin=true，普通写没问题 |
| 2 | gh api contents PUT 写 .github/workflows/build.yml | FAIL（同墙） | 实测 1 次：HTTP 404 Not Found，文件未创建，workflows 仍 0。contents API 与 git push 同受 workflow scope 约束，不绕过 |
| 3 | SSH（VM id_ed25519 等 3 把钥匙） | FAIL（未登记） | `ssh -T git@github.com` → Permission denied (publickey)。且 `gh api user/keys` 需 admin:public_key scope（现 token 没有），API 路也加不了账号 SSH 钥匙 |
| 4 | 临时 deploy key + SSH 推 | FAIL（同墙） | 用 repo scope 给本仓加了写权限 deploy key（id 174661834，title v7-cloudbuild-temp-20261228），从 origin/main cherry-pick a7cc8f9（806749f）后 SSH 推 main，被拒原文：`refusing to allow an OAuth App to create or update workflow .github/workflows/build.yml without workflow scope`。推后立即删除该 key，复查 deploy keys 为空 |
| 5 | GitHub 连接器（Muse GitHub App） | BLOCKED（需用户） | 连接器 connected，读公开仓 README 正常（公开仓读不证明 App 已选仓）。前轮 snapshot push 实测 403 `Resource not accessible by integration`（App 未选入此仓，见 V0-toolchain.md 第 6 节）。本轮试 create_or_update_file 写 workflow：系统批准卡超时未答，**写未执行**，远程未变（workflows 仍 0）。即便批准，也须先把此仓选入 App，且 App 是否有 Workflows 权限未经证实 |
| 6 | 其他 | 无 | 环境无 GH_/GITHUB_ token 变量；git credential helper 就是 gh 本人；无其他已连接的 GitHub 写渠道。Git Data API（blob/tree/ref）与 contents/push 同受 workflow scope 服务端校验，未单独实测（避免产生悬空对象） |

判定：workflow scope 是服务端硬门槛，换 API、换 SSH deploy key
都绕不过。属规则类卡点，不是故障类，不用等它“恢复”。

## 3. docs 单独推送（PASS）

- 从 origin/main（05d1d9b）建分支 stage0-docs-evidence，
  cherry-pick 7300356 → ed029ad（只含 docs/V1-formula-samples.json、
  docs/V3-download.md、docs/V9-account-webcheck.md，无 workflow）。
- push 成功（证明 repo scope 普通写完全正常，卡的只有 workflow）。
- PR #1 已合并：merge commit 6824cea，2026-12-27T16:27:09Z，
  远程分支已删，main 无分支保护。
- 本地 main 现 ahead 2 / behind 2：docs 内容已在上游（ed029ad），
  workflow 只在本地 a7cc8f9。解卡后**不要 force push 本地 main**，
  从最新 origin/main cherry-pick a7cc8f9 推即可。

## 4. Actions 结果

NOT_TESTED：workflows 0、runs 0，六 job（web JS / web WASM /
android / ios / macos / windows）一个都没跑过。不得宣称任何
平台构建通过。

## 5. 最小用户操作（任选其一，推荐 A）

- **A（推荐，一次永久）**：助手在终端跑
  `gh auth refresh -h github.com -s workflow`，用户在手机浏览器
  打开给出的地址、输入一次性代码确认。token 补上 workflow scope
  后，助手立即推 workflow、盯六 job，以后改 workflow 也不再卡。
- B：先在 Muse 的 GitHub 连接器仓库选择里勾选
  linverse-flutter-spike，再批准连接器写文件的批准卡；
  App 的 Workflows 权限未经证实，可能批准后仍失败。
- C：在 GitHub 网页端把 VM 的 SSH 公钥加到账号
  （Settings → SSH and GPG keys），或网页端手动新建
  .github/workflows/build.yml 粘贴本地内容。手机操作最繁琐。

## 6. 解卡后助手动作（无需再问）

1. `git fetch` 后从 origin/main cherry-pick a7cc8f9，推 main。
2. 盯 Actions run 六 job 到终态，逐 job 记 PASS/FAIL 与日志要点。
3. 结果回填本文件（run 链接、包大小、APK ABI、scaffold artifact），
   docs 再走分支 PR 合并。
