# V3 PDF 下载链路只读验证证据

- 时间：2026-12-28 00:02 CST（服务器 Date 头 2026-12-27 16:02 GMT）
- 范围：只读 curl 探针。未登录正式账号、未带任何凭证、未下载整本 PDF、未改限额。单次最大下载 100 字节（首页 Range 探针）；PDF 接口探针只收到 64 字节 401 JSON。
- 计划依据：阶段0详细计划 V3 + 第九章第 5 条（正式下载限额隔离）、第十章 R5/R6。完整下载/断点续传/超限提示须测试账号或环境授权后才能测，本次不吃正式流量。

## 探针结果

| # | 请求 | 结果 | 关键头/正文 |
|---|---|---|---|
| 1 | `HEAD https://linverse.us.ci/` | **200** | `Server: nginx/1.31.10`（Cloady 反代）、`Accept-Ranges: bytes`、`Content-Length: 3059`、`X-Vercel-Cache: HIT`、ETag `"7eb489582a8c10cf9909d5e17330ee0c"` |
| 2 | `HEAD https://linverse.vercel.app/` | **200** | `Server: Vercel`、`Accept-Ranges: bytes`、`Content-Length: 3059`、ETag 与 us.ci 相同（同一构建） |
| 3 | `GET https://linverse.us.ci/` + `Range: bytes=0-99` | **206 Partial Content** | `Content-Range: bytes 0-99/3059`、`Content-Length: 100`、实际下载 100 字节。经反代后 Range 仍生效 |
| 4 | `GET https://linverse.vercel.app/` + `Range: bytes=0-99` | **206 Partial Content** | `Content-Range: bytes 0-99/3059`、`Content-Length: 100` |
| 5 | `GET https://linverse.us.ci/api/kb/pdf?book=<人教A版高中数学必修第一册>` + `Range: bytes=0-1023`，无凭证 | **401 Unauthorized** | 正文 `{"error":"need_site_password","message":"请输入访问密码"}`（64 字节）；无 `Accept-Ranges`/`Content-Range`（鉴权在前，未进入 PDF 处理器） |
| 6 | 同上走 `linverse.vercel.app`，无凭证 | **401 Unauthorized** | 正文与 #5 逐字相同；两入口鉴权行为一致 |
| 7 | `HEAD /api/kb/pdf?book=<同上>`（us.ci，无凭证） | **401 Unauthorized** | 与 GET 一致，HEAD 不绕过站点门 |
| 8 | `GET /api/kb/pdf?book=__nope__` + Range（us.ci，无凭证） | **401 Unauthorized** | 鉴权先于书名白名单校验，无效书名不泄露目录信息 |

注：curl 输出首行 `HTTP/1.1 200 Connection Established` 是 VM egress 代理的 CONNECT 应答，非站点响应；上表为站点实际状态。

## 代码侧核对（~/workspace/linverse，只读）

- 接口：`GET /api/kb/pdf?book=<精确书名>`（`backend/src/routes/kb.js:783-785`），全局中间件先校验站点门与账号，与探针 #5–#8 的 401 一致。
- 代理实现 `backend/src/kbPdfProxy.js`：
  - 书名白名单映射到固定 object 名（33 本，`backend/src/kbPdfs.js`；最大一本 38,564,520 字节），参数不拼路径。
  - 请求头转发：`range`、`if-range`、`if-none-match`、`if-modified-since`；响应头转发：`content-type`、`content-length`、`content-range`、`accept-ranges`、`etag`、`last-modified`；缺省补 `Accept-Ranges: bytes`。上游状态码原样透传（含 206/304），正文 `Readable.fromWeb(upstream.body).pipe(res)` 流式转发，非整文件缓冲；客户端断开时 abort 上游。
  - 限额：仅整本下载计数（`download=1` 或无 Range 的 GET）；Range 分段在线查阅、HEAD、304 不计数。超限回 429 大白话（账号每天约 300MB / 全站每月上限两档文案）；计数失败时放行并记日志。
  - `Cache-Control: private, no-cache`，每次回源校验鉴权，ETag 可走 304。

## 判定（第九章状态口径）

- 首页双入口可达 + 静态 Range 206（含经 Cloady 反代）：**PASS**（探针 #1–#4）。
- PDF 接口未授权行为（401、鉴权在前、不泄露目录、HEAD 不绕过）：**PASS**（探针 #5–#8）。
- PDF 接口已授权 Range/206/Content-Range/断点续传、最大本完整下载完整性（大小/哈希）、弱网中断恢复、超限 429 提示触发：**NOT_TESTED**。原因：须正式账号凭证或隔离测试账号/环境授权（第九章第 5 条限额隔离），本次任务明确不碰正式账号、不吃正式流量。代码侧实现与上述行为一致（见上），但按第十章口径未验证 ≠ 通过。
- V3 总体：**CONDITIONAL**。限制：已授权链路未实测；负责人：阶段0执行方；关闭条件：拿到测试账号/环境授权后，按 V3 验收门补测最大本完整下载 + 断点续传 + 超限提示，证据回填本文件。

## 卡点

1. 无隔离测试账号/环境授权，已授权 PDF 下载链路无法在不碰正式账号、不吃正式限额的前提下实测。
2. 本机 curl 经 egress 代理出网，探针时延（us.ci 首页 Range 约 1.7s、PDF 401 约 2–4s）不代表大陆真机链路，大陆可用性仍须真机验（计划第十一章第 4 条）。
