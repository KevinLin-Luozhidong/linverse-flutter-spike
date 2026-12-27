# V2 PDF 样本三档统计 + pdfrx Web 运行时依赖核查

- 时间：2026-12-28 00:25–01:27 CST
- 范围：只读证据。未改正式站、未动 linverse-flutter-spike 代码、未把课本 PDF 复制进公开仓、未 commit/push。本文只报统计数字，不含课本正文。
- 方法：本地三处目录用 Poppler `pdfinfo`/`pdftotext`/`pdffonts`/`pdfimages`（经沙箱解析，pypdf 未安装故未用）；每本抽第 10 页、中页、3/4 页计非空白字符数（只计数、不留正文）。pdfrx 查 pub.dev 包页与 changelog、官方 GitHub 仓库、Flutter 官方 Web 部署文档。
- 状态口径：PASS / FAIL / BLOCKED / NOT_TESTED / CONDITIONAL。

## 1. 本地 PDF 全量统计

三处共 **35 个 PDF 文件**：必修目录 `~/workspace/linverse/backend/scripts/textbook-ingest/pdfs/` 11 本，选修目录 `~/workspace/linverse/textbook-screening/elective-20261208/pdfs/` 19 本，`~/workspace/textbooks/` 顶层 5 本。

与正式站清单 `~/workspace/linverse/backend/src/kbPdfs.js`（只读核对）逐本比对字节数+页数：**正式 33 本全部在本地找到且字节/页数完全一致**，合计 **501,793,890 字节（478.55 MiB）、4,729 页**。本地多出的 2 个是重复版本，不在正式 33 本内：

- `人教A版高中数学必修第一册-新版.pdf`：66,688,556 字节（63.60 MiB）、270 页——本地最大文件，但**不是正式版**（正式数学必修第一册为 26,138,616 字节版）。
- `人教版高中生物必修一.pdf`（无书签版）：19,106,333 字节、141 页——正式版是同目录 `_带书签` 版（19,771,634 字节）。

全部 35 本均为 A4（约 595.28 × 841.89 pts）、未加密；除生物必修一带书签版为 PDF 1.3 外均为 PDF 1.7。

| 来源 | 文件 | 字节 | MiB | 页数 | 抽样页非空白字符（第10/中/3/4页） |
|---|---|---:|---:|---:|---|
| 必修目录 | 语文必修上.pdf | 6,402,313 | 6.11 | 154 | 573/514/873 |
| 必修目录 | 语文必修下.pdf | 6,715,842 | 6.40 | 170 | 1131/366/1162 |
| 必修目录 | 数学必修第二册.pdf | 13,020,868 | 12.42 | 282 | 908/590/971 |
| 必修目录 | 英语必修三.pdf | 14,202,806 | 13.54 | 130 | 1387/2195/2499 |
| 必修目录 | 英语必修二.pdf | 14,270,612 | 13.61 | 126 | 1628/1643/1718 |
| 必修目录 | 英语必修一.pdf | 14,704,146 | 14.02 | 138 | 887/1870/2083 |
| 必修目录 | 化学必修一.pdf | 14,719,774 | 14.04 | 139 | 239/624/627 |
| 必修目录 | 物理必修二.pdf | 16,251,494 | 15.50 | 114 | 598/823/716 |
| 必修目录 | 物理必修一.pdf | 16,310,933 | 15.56 | 134 | 623/489/629 |
| 必修目录 | 化学必修二.pdf | 20,200,187 | 19.26 | 139 | 437/641/491 |
| 必修目录 | 物理必修三.pdf | 21,556,582 | 20.56 | 143 | 800/451/358 |
| 选修目录 | 语文选择性必修下册.pdf | 5,214,212 | 4.97 | 122 | 1380/739/632 |
| 选修目录 | 语文选择性必修上册.pdf | 5,974,227 | 5.70 | 114 | 825/469/806 |
| 选修目录 | 语文选择性必修中册.pdf | 7,483,875 | 7.14 | 138 | 874/723/452 |
| 选修目录 | 数学选择性必修第三册.pdf | 9,362,033 | 8.93 | 154 | 887/641/918 |
| 选修目录 | 英语选择性必修第二册.pdf | 9,968,316 | 9.51 | 134 | 1797/1522/1885 |
| 选修目录 | 物理选择性必修第一册.pdf | 10,448,338 | 9.96 | 130 | 641/732/517 |
| 选修目录 | 化学选择性必修2.pdf | 10,476,075 | 9.99 | 115 | 672/627/768 |
| 选修目录 | 物理选择性必修第三册.pdf | 12,278,176 | 11.71 | 143 | 610/205/685 |
| 选修目录 | 英语选择性必修第四册.pdf | 12,330,614 | 11.76 | 130 | 1855/1892/2403 |
| 选修目录 | 化学选择性必修1.pdf | 12,347,748 | 11.78 | 139 | 605/559/728 |
| 选修目录 | 英语选择性必修第三册.pdf | 12,684,455 | 12.10 | 130 | 1520/1781/1896 |
| 选修目录 | 英语选择性必修第一册.pdf | 12,809,514 | 12.22 | 130 | 1809/1851/1831 |
| 选修目录 | 数学选择性必修第二册-zxx.pdf | 13,170,114 | 12.56 | 114 | 647/433/569 |
| 选修目录 | 物理选择性必修第二册.pdf | 14,339,668 | 13.68 | 122 | 637/828/727 |
| 选修目录 | 化学选择性必修3.pdf | 14,980,642 | 14.29 | 163 | 573/630/588 |
| 选修目录 | 数学选择性必修第一册-zxx.pdf | 16,337,580 | 15.58 | 154 | 953/602/537 |
| 选修目录 | 生物学选择性必修1.pdf | 21,801,973 | 20.79 | 123 | 230/760/886 |
| 选修目录 | 生物学选择性必修2.pdf | 28,148,776 | 26.84 | 126 | 334/482/602 |
| 选修目录 | 生物学选择性必修3.pdf | 38,564,520 | 36.78 | 130 | 324/721/461 |
| textbooks顶层 | 人教版高中生物必修一.pdf（非正式版） | 19,106,333 | 18.22 | 141 | 403/305/1018 |
| textbooks顶层 | 人教版高中生物必修一_带书签.pdf（正式版） | 19,771,634 | 18.86 | 141 | 403/305/1018 |
| textbooks顶层 | 人教A版高中数学必修第一册.pdf（正式版） | 26,138,616 | 24.93 | 270 | 645/810/377 |
| textbooks顶层 | 人教版高中生物必修二.pdf | 28,807,227 | 27.47 | 138 | 262/930/449 |
| textbooks顶层 | 人教A版高中数学必修第一册-新版.pdf（非正式版） | 66,688,556 | 63.60 | 270 | 0/0/0 |

### 扫描版 / 文字版判定

- **正式 33 本：全部有完整文字层，属文字版（原生排版）而非纯扫描。** 证据：每本三抽样页非空白字符 205–2,499 不等，无一为 0；三档样本 `pdffonts` 显示多套嵌入子集字体（方正书宋/黑体/楷体、Times、HelveticaNeue 等，emb=yes）；`pdfimages` 抽查页无整页扫描图（生物选修3 第 65 页只有一张 202×249 小图+蒙版，语文选修下/英语必修三第 65 页无图片对象）。体积大主要来自嵌入字体与插图，不是整页图片。
- **唯一纯扫描版是被排除的数学必修第一册-新版**：三抽样页文字量均为 0、无任何字体，第 65 页为整页 CMYK JPEG（1704×2392、200 ppi、单页约 264K）。它不在正式 33 本内；若将来换用此版，体积（63.60 MiB）和无文字层（不可选字/搜索）都要单独评估。
- 页数最多：数学必修第二册 282 页（12.42 MiB）；单页体积最重：生物学选择性必修3 约 290 KiB/页。

### 三档样本（正式 33 本内选定）

| 档位 | 样本 | 字节 | MiB（MB 十进制） | 页数 | 抽样文字量 | 选定理由 |
|---|---|---:|---:|---:|---|---|
| 小 | 语文选择性必修下册.pdf（选修目录） | 5,214,212 | 4.97（5.21 MB） | 122 | 1380/739/632 | 正式 33 本最小 |
| 中 | 英语必修三.pdf（必修目录） | 14,202,806 | 13.54（14.20 MB） | 130 | 1387/2195/2499 | 正式 33 本字节中位数本（中位数即此本） |
| 最大 | 生物学选择性必修3.pdf（选修目录） | 38,564,520 | 36.78（38.56 MB） | 130 | 324/721/461 | 正式 33 本最大，与 kbPdfs.js 一致 |

补充压力样本（可选）：数学必修第二册（282 页，页数最多，测翻页/目录）；数学必修第一册-新版（63.60 MiB 纯扫描，仅当考虑换版时测，不进公开仓）。

判定：本地统计与三档选定 **PASS**；三档样本在 pdfrx 里的实际打开/翻页/缩放表现 **NOT_TESTED**（本子任务只读统计，未跑构建）。

## 2. pdfrx 3.9.1 Web 运行时依赖

结论先行：**pdfrx 3.9.1 的 Web PDFium WASM + worker 是打包进构建产物、同源加载，不从 CDN 拉取；旧版 PDF.js 的 jsDelivr/cdnjs CDN 路径已在 1.2/2.x 起移除，3.9.1 不存在该依赖。** 但 Flutter Web 框架自身的 CanvasKit 默认走 Google CDN，这是另一条大陆风险（见 2.3），spike 当前 CI 构建未关。

### 2.1 证据

- pub.dev 包页（pdfrx，更新 2026-12-26）：当前版 `pdfrx: ^3.9.1`，支持 Web (WASM)；原生平台 PDFium 由 `pdfium_flutter`/`pdfium_dart` 打包（Android/Linux/Windows 走 Dart native assets，iOS/macOS 走 XCFramework）。来源：https://pub.dev/packages/pdfrx
- pub.dev changelog 关键条目（3.9.1 继承 2.4.2/1.2 起的架构）：「Removed PDF.js support - PDFium WASM is now the only web implementation」「The separate `pdfrx_wasm` package is no longer needed; WASM assets are now included directly in the main `pdfrx` package」「Removed `dart run pdfrx:remove_wasm_modules`. WASM assets are now exclusively bundled with web builds automatically. (#647)」；PDFium WASM 版本 chromium/7811。来源：https://pub.dev/packages/pdfrx/changelog
- 历史对照：1.1.x 时代 Web 用 PDF.js，默认 CDN 为 `https://cdn.jsdelivr.net/npm/pdfjs-dist@<VERSION>/build/pdf.js`，更早可配 `https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/...`。这两条在 3.9.1 已随 PDF.js 移除而失效，**不要按旧文档给 3.9.1 配 CDN**。
- 运行时同源路径（历史 issue 与第三方包文档一致）：构建产物内 `assets/packages/pdfrx/assets/pdfium_client.js`、`pdfium_worker.js`、`pdfium.wasm`（旧实测 pdfium.wasm 约 3.78 MiB，3.9.1 实际大小未实测），由页面同源加载、worker 在同源启动；旧版 `Pdfrx.pdfiumWasmModulesUrl` 可改指向自有目录。3.9.1 的确切 API 名/默认路径以构建产物实测为准（见卡点）。
- 官方仓库：https://github.com/espresso3389/pdfrx （monorepo，`packages/pdfrx/`）；演示站 https://espresso3389.github.io/pdfrx/ 仅证明官方 Web demo 存在，本次未抓其构建产物清单。

### 2.2 大陆可达风险（pdfrx 本身）

- **运行时：低。** WASM/worker 随站点同源分发，只要 Linverse Web 站本身大陆可达（如现走反代），PDF 引擎不引入新的境外域名。代价是首访要多下约数 MiB 的 pdfium.wasm（+worker JS），弱网首开 PDF 会慢，应靠缓存/预加载而非 CDN 解决。
- **构建时：中。** `flutter pub get` 要从 pub.dev 拉 pdfrx 及传递依赖，CI 在境外无碍；大陆本地构建需镜像/代理。此为构建机问题，不影响终端用户。
- **缺字字体：待查。** pdfrx 有 PdfFontManager/缺字下载机制，示例曾用 Google Fonts 的 Noto 补缺字；正式 33 本字体均已嵌入，理论上不触发缺字下载，但未实测。正式接入时不要照抄示例的 Google Fonts 补字配置。
- curl 域名探针：**NOT_TESTED**。两次尝试（pub.dev / cdn.jsdelivr.net / cdnjs.cloudflare.com / gstatic）执行会话均中途消失、无结果返回，按指令不硬等；且本机经境外 egress 代理出网，探针结果也不能代表大陆真机可达性。

### 2.3 相邻风险：Flutter Web 框架 CDN（非 pdfrx，但同构建）

- Flutter 官方文档：默认 `flutter build web` 从 `www.gstatic.com` CDN 加载 CanvasKit/Skwasm；加 `--no-web-resources-cdn` 才把引擎打进 `build/web/canvaskit/` 同源分发；缺字回退字体仍可能走 `fonts.gstatic.com`。来源：https://docs.flutter.dev/deployment/web
- spike 现状（只读核对 `.github/workflows/build.yml`）：Web 两条构建为 `flutter build web --release` 与 `flutter build web --wasm --release`，**均未带 `--no-web-resources-cdn`**。即当前 spike 的 Web 产物大陆打开时大概率卡在 gstatic 引擎下载——这与 pdfrx 无关，但会让「Web 能不能用」的结论被误判。建议后续构建验证统一加该 flag 并核对产物无 gstatic 引用（本子任务不改代码，仅记录）。

### 2.4 判定

- pdfrx 3.9.1 Web 运行时依赖来源（打包同源、非 CDN）：**PASS**（pub.dev 官方包页+changelog 双证据）。
- 3.9.1 实际构建产物内 WASM/worker 文件清单、大小、默认加载路径、是否零境外请求：**NOT_TESTED**（未跑 Web 构建、未抓包；本机无 Flutter 工具链）。
- 大陆真机可达性（pdfrx 同源资源 + Flutter 引擎）：**NOT_TESTED**（须真机/大陆网络实测；curl 探针失败且不代表大陆）。
- V2 总体：**CONDITIONAL**。限制：样本统计与依赖来源已证，运行时实测未做；关闭条件：CI Web 构建（带 `--no-web-resources-cdn`）后核对产物 `assets/packages/pdfrx/assets/` 清单与大小、浏览器网络面板确认零境外域名、用三档样本（小/中/最大）在大陆网络真机打开验证。

## 卡点

1. curl 探针两次会话消失，无探针数据，已标 NOT_TESTED 收尾；大陆可达性本就须真机验，探针替代不了。
2. 本机无 Flutter/Dart 工具链，未能实测 3.9.1 构建产物（WASM 大小、worker 路径、境外请求清单）——须走 CI 构建后核对。
3. 三档样本未在 pdfrx 中实际打开验证（打开耗时、内存、翻页），最大本 36.78 MiB 在 Web WASM 下的内存表现未知（历史 issue 称 Web 首次显示 PDF 约 +30–40 MB 堆内存，低端机需重点测）。
