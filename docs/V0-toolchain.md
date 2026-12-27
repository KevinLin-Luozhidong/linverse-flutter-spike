# V0 工具链冻结与云构建骨架证据

日期：2026-12-28（Asia/Shanghai）
状态口径：PASS / FAIL / BLOCKED / NOT_TESTED / CONDITIONAL（计划第九章第 9 条）
结论先行：**CONDITIONAL**。冻结与骨架完成；pdfrx 支持 Web，但计划指定的
ratex_flutter 不支持 Web，Web 公式渲染未验证（BLOCKER-1），不得据此宣称
V1 Web 公式过关。云构建结果见文末（触发后回填）。

## 1. VM 现有工具链实查（只读，2026-12-28）

| 项 | 结果 |
|---|---|
| Flutter | 未装（command not found） |
| Dart | 未装 |
| Java / javac | 未装 |
| Android SDK | 未装（ANDROID_HOME / ANDROID_SDK_ROOT 均空） |
| Git | 2.43.0 |
| GitHub CLI | gh 2.102.0，已登录 KevinLin-Luozhidong，token scopes 含 repo / read:org / gist / delete_repo |
| VM 内存 | 总 7.8Gi，可用约 463Mi（实查时）；不跑重构建，云构建为主路 |
| 磁盘 | 150G 总量，约 89G 可用 |

处置：VM 不装 Flutter 全家桶（计划 P5：云构建主路）。本地只写代码与文档，
构建、analyze、test 全走 GitHub Actions。

## 2. 版本冻结表（查证日 2026-12-28，来源 pub.dev 原页与 Flutter 版本记录）

| 组件 | 冻结版 | 查证依据 | 平台支持 |
|---|---|---|---|
| Flutter stable | **3.50.4**（2026-12-21 发布） | 多源一致（Shorebird 版本页、awesomeflutter、patchletter 均报 3.50.4 / Dart 3.14.4） | — |
| Dart（随 Flutter） | **3.14.4** | 同上 | — |
| pdfrx | **3.9.1**（pub.dev 更新于 2026-12-26） | https://pub.dev/packages/pdfrx 原页 `pdfrx: ^3.9.1` | Android / iOS / Windows / macOS / Linux / **Web (WASM)**，6/6，WASM-ready，160/160 pub points |
| ratex_flutter | **0.1.16**（pub.dev 更新于 2026-11-16） | https://pub.dev/packages/ratex_flutter 原页 `ratex_flutter: ^0.1.16` | Android / iOS / Windows / macOS / Linux，5/6，**不支持 Web** |

冻结规则：pubspec 里 pdfrx / ratex_flutter 用精确版（非 ^），CI 用
flutter-version 3.50.4 精确版。任一版本变更须重跑受影响验证项（第九章第 1 条）。

### pdfrx 3.9.1 要点

- 要求 Flutter 3.50 / Dart 3.14 或更新，iOS 15+，macOS 12+（与冻结版刚好对齐）。
- Web 走 WASM（PDFium），有官方 Flutter Web demo；Web 运行时是否从 CDN 拉
  PDFium WASM/worker、大陆可达性，属 V2/V7 实测项，本轮 NOT_TESTED
  （第十一章第 4 条：自有域名≠大陆可用，依赖逐项核）。
- 原生构建需 C 工具链（CI runner 自带）；Windows 构建须开 Developer Mode
  （符号链接），workflow 已加注册表开启步骤。
- 其 Material 组件用 material_ui 包；不提供 material_ui 主题时 PDF 菜单
  文案回退英文。骨架暂用 Flutter Material，菜单文案问题记为 V2 观察项。

### BLOCKER-1：ratex_flutter 不支持 Web（命门）

- 证据：pub.dev score 页明示 “Package does not support platform Web”，
  声明平台只有 Android/iOS/Windows/Linux/macOS；实现为 Dart FFI +
  预编译原生库（Android .so / iOS XCFramework / macOS .dylib /
  Windows .dll / Linux .so），Web 无 dart:ffi，结构上跑不了。
- 影响：顺序已改令为网站先行，V1 公式命门在 Web 端用 ratex_flutter
  **无法验证**。骨架用条件导入隔离：原生端真渲染，Web 端占位文本。
  Web 构建能过 ≠ Web 公式能过，证据口径必须分开。
- 备选（未验证，须单独 spike 后裁决）：
  1. `ratex` 0.0.1（2026-10-29 首发，另一作者包）：宣称全平台含 Web，
     Web 走自编译 `ratex_ffi.wasm`（cargo wasm32 手工构建后放 web/），
     原生端走 cargokit 现场编译 Rust（CI 须装 Rust）。但版本 0.0.1 极早期，
     pub score 同样判定“不支持 Web 平台声明”，且 WASM 二进制要自己构建
     托管——成熟度与大陆托管都要实测，不能直接当答案。
  2. Web 端公式换单项引擎（如 flutter_math_fork 补数学，计划 V1 失败处置
     已预留），化学 \ce/\pu 覆盖须实测；或服务端渲图兜底极少数。
  3. Web 端局部互操作 KaTeX JS（第十一章允许 PDF.js 式局部互操作，
     但禁止把原 React 网站嵌入冒充重写；公式互操作是否合规须 GPT/用户裁决）。
- 状态：**BLOCKED**（等裁决选备选并单独验证）。原生五端公式不受影响。

## 3. 验证仓与骨架

- 本地路径：~/workspace/linverse-flutter-spike/
- 远程仓：KevinLin-Luozhidong/linverse-flutter-spike（公开，建仓前查无此仓）
- 内容：lib/（假数据公式页 + pdfrx 假 PDF 页，条件导入隔离 Web）、
  assets/sample.pdf（自制 615 字节假 PDF）、test/ 冒烟测试、
  docs/ 证据目录、tool/scaffold.sh、.github/workflows/build.yml。
- 平台文件夹（android/ios/macos/windows/web）不在本地手写：CI 用冻结版
  SDK 模板生成（tool/scaffold.sh），避免手写 runner 与 3.50.4 模板漂移；
  生成后作为 artifact 回收并提交，仓随后自包含。
- 无密钥：提交前扫描（见第 5 节），.gitignore 排除 .env/签名文件/secrets/。

## 4. 云构建矩阵（.github/workflows/build.yml）

完整依赖构建（第九章第 6 条，不用空壳冒充）：每个 job 都带
pdfrx 3.9.1 + ratex_flutter 0.1.16 真依赖与假 PDF/公式代码。

| Job | Runner | 命令 | 备注 |
|---|---|---|---|
| Web (JS) | ubuntu | flutter build web --release | 含 analyze + test；记录包体积；回收平台 scaffold artifact |
| Web (WASM) | ubuntu | flutter build web --wasm --release | pdfrx Web 路径单独判定 |
| Android | ubuntu + Java 17 | flutter build apk --release | 记录 APK 大小与内含 ABI/.so 清单（ABI 三层验证的第三层证据） |
| iOS | macos | flutter build ios --release --no-codesign | 无签名，只验能出包 |
| macOS | macos | flutter build macos --release | 只验能出包 |
| Windows | windows | flutter build windows --release | 先开 Developer Mode（pdfrx 符号链接） |

无真机端体验一律标“构建通过、体验未验”（V7 口径）。

## 5. 密钥扫描与提交

提交前 grep 扫描 `api_key|secret|password|token|private_key|ghp_|gho_|sk-|AKIA`
等模式：命中全是文档里的普通词（如 “no secrets”、token scopes 说明），
无任何真实密钥值。只提交本轮文件清单内的文件，同目录其他并行工作文件不代提交。

## 6. 云构建结果

**BLOCKED（2026-12-28，未能触发）**：workflow 文件推不上 GitHub，三条路实测：

1. `git push`（gh OAuth token）：被拒
   `refusing to allow an OAuth App to create or update workflow
   .github/workflows/build.yml without workflow scope`。
   现 token scopes 只有 delete_repo / gist / read:org / repo，缺 workflow。
2. SSH：VM 的 id_ed25519 未登记到 GitHub 账号，Permission denied (publickey)。
3. GitHub 连接器（Muse GitHub App）snapshot push：403
   `Resource not accessible by integration`——App 未选入这个新建仓
   （读公开仓可以，写不行）。

已成功推送：骨架提交 a892f70（不含 workflow）到公开仓 main。
workflow 提交 cc3f281 在本地 main，未推送；文件在
`.github/workflows/build.yml`，内容完整待推。

解卡任选其一（都只需用户一次操作，之后助手推 workflow 并触发矩阵）：
- A. 终端跑 `gh auth refresh -h github.com -s workflow` 做设备授权，给 token 补 workflow scope；
- B. 在 Muse 的 GitHub 连接器仓库选择里勾选 linverse-flutter-spike；
- C. 在 GitHub 网页端手动新建 `.github/workflows/build.yml` 并粘贴本地文件内容。

解卡后：`git push` 本地 main → Actions 自动触发六 job 矩阵 → 结果回填本节
（run 链接、各 job PASS/FAIL、包大小、APK ABI 清单、scaffold artifact 回收提交）。
故障类失败按死路登记复查，不判死刑。

## 7. 本轮判定

| 项 | 状态 |
|---|---|
| V0 版本冻结 | PASS（表已冻结，精确 pin） |
| VM 工具链实查 | PASS（无 Flutter/Dart/Java/Android SDK，云构建主路成立） |
| 验证仓骨架（无密钥假数据） | PASS（见第 5 节扫描） |
| pdfrx Web 支持（声明层） | PASS（6/6 平台含 Web WASM；运行时大陆可达 NOT_TESTED） |
| ratex_flutter Web 支持 | **FAIL/BLOCKED**（结构性不支持，见 BLOCKER-1） |
| 云构建矩阵 | **BLOCKED**（workflow 推不上，见第 6 节三条实测与解卡法） |
| V1 Web 公式渲染 | NOT_TESTED（被 BLOCKER-1 挡住） |
