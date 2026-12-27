# V9 账号链路与 Web 风险桌面核查（阶段 0 前置）

- 日期：2026-12-28
- 范围：只查官方文档 / pub.dev / 公开实测，不碰正式账号、不发邮件、不改 DNS、不注册服务。
- 依据：`Linverse-阶段0详细计划-20261227.md` V9 与十一章；账号选型对比（推荐方案② Supabase Auth 经自有后端代理 + Resend SMTP）。
- 状态口径：桌面核查 ≠ 实测通过。V9 验收门（大陆真机全链路、QQ/163 进收件箱）仍为 NOT_TESTED，须独立验证环境实测。

## 结论先行

1. **账号链路桌面可行，无架构性阻断**：邮箱验证码（OTP）、后端中转、Resend SMTP、注册总闸四件都有官方支持的接入点（见 §1）。
2. **最大新卡点在公式包选型**：计划 V1 写的 `ratex_flutter` 在 pub.dev 明确**不支持 Web**（FFI 原生包）；支持 Web 的是另一个新包 `ratex`（Wasm 后端），但要自己用 Rust 编 `ratex_ffi.wasm` 并自托管，成熟度未验。V0 工具链冻结前必须先定这个包，否则网站端公式验证无从下手（见 §2.4）。
3. **Flutter Web 大陆可达的前提是全自托管**：默认构建会向 `www.gstatic.com` 拉渲染引擎、向 `fonts.gstatic.com` 拉回退字体（含中文），大陆大概率被墙/极慢；`--no-web-resources-cdn` + 自托管回退字体 + 中文字体子集打包是硬要求，不是优化项（见 §3）。
4. **首屏体积典型量级 2–5 MB（压缩后传输）**，中文站还要加中文字体子集（约 1–2 MB 量级）；须开测前冻结预算、生产构建实测，不能拿本文数字当验收（见 §2.1）。

---

## 1. Supabase Auth 能力核查

### 1.1 邮箱验证码（OTP）——官方支持，适合大陆链路

- Supabase Auth 无密码邮箱登录两种：魔法链接 / 六位 OTP 码，**由邮件模板决定发链接还是发码**。发码需在 "Magic link or OTP" 与 "Confirm sign up" 两个模板都加入 `{{ .Token }}` 变量。
- 默认：同一用户 60 秒才能重发一次，码 1 小时过期；过期时长可在 Dashboard（Authentication > Sign In / Providers > Email > Email OTP expiration）改。改这个值会连带改魔法链接/确认/找回/改邮箱等所有邮件链接有效期。
- 流程两步：`signInWithOtp({email})` 发码 → `verifyOtp({email, token, type})` 换 session。未注册邮箱默认自动建号，`shouldCreateUser: false` 可阻止（但这是**客户端选项，不是安全控制**，见 §1.4）。
- 对大陆的意义：验证码模式下用户**不用点邮件里的链接**，避开链接域名（supabase.co 或回调域名）大陆可达问题；邮件只需送达。注册确认、找回密码同理可走码/自有域名确认页（PKCE 流官方给出 token_hash + 自有 `/auth/confirm` 端点换 session 的做法）。
- 来源：Supabase 官方《Passwordless email sign-in》https://supabase.com/docs/guides/auth/auth-email-passwordless

### 1.2 后端中转（客户端只连 linverse.us.ci）——可行，需自担代理层细节

- 选型文档方案②：客户端只连自有 API（如 `/api/auth/*`），Vercel 函数（sin1）在服务端调 Supabase Auth（新加坡），supabase.co 只出现在境外服务器之间。Auth 本质是 REST 接口（`/auth/v1/*`），服务端转发在技术上成立；admin 建号等走 secret/service_role key，**只能放服务端**，浏览器用会 401。
- 桌面核查能确认的：OTP/密码登录/刷新/找回都有对应 REST 端点；邮件链接可指向自有域名（Site URL + redirect URLs 配置 + token_hash 确认页）。
- **查不到/未验证（V9 实测必须逐项验）**：
  - 全部请求经 Vercel 出口 IP 转发后，Supabase 按 IP 的限流/风控是否会把全站用户看成同一 IP 而误伤——官方文档未查到对代理转发 IP（如 X-Forwarded-For）的明确口径，**明说查不到**，须在验证环境压测/查限流配置。
  - refresh token 轮换、冷启动恢复在自有代理 + Flutter Web 存储（localStorage）下的行为，未实测。
  - 代理层须自己处理：错误码透传大白话化、限流（防刷码）、CORS、cookie/token 存储策略。这些是阶段 1 后端工作量，不是现成能力。
- 备选官方路：Supabase 自定义域名（Pro + 附加费，CNAME 到 supabase.co）——但子域名直连境外边缘的大陆可达性未实测，且要付费，不优于方案②，仅记录。

### 1.3 SMTP（Resend）接入点——官方明确，DNS 动手前须报用户

- Supabase 内置邮件**不能上生产**：只发项目团队成员邮箱、2 封/小时。必须配自定义 SMTP（或 Send Email Hook，见下）。
- 接入点：Dashboard → Authentication → Emails → SMTP Settings 启用自定义 SMTP；也可走 Management API。启用后默认限额 30 封/小时，可在 Rate Limits 调高（API 方式启用时限额保持 2/小时，须手动设 `rate_limit_email_sent`）。
- Resend 参数（Supabase 官方列 Resend 为可用服务商之一；Resend 官方 Supabase 指南口径）：Host `smtp.resend.com`、Port `465`（SSL；587 STARTTLS 亦可）、Username `resend`、Password = Resend API key、发件地址须在已验证域名上（如 `no-reply@<发信子域>`）。
- Resend 域名验证要加的 DNS（**本核查未动 DNS，动手前报用户拍板发信域名**）：DKIM TXT（`resend._domainkey`）、`send` 子域 MX + SPF TXT；DMARC TXT 官方推荐另加（先 `p=none`）。建议用发信子域隔离信誉，不用根域。
- Resend 免费档：3,000 封/月、100 封/天（多源一致，含 2026-12 口径）；超出 Pro $20/月 50,000 封。当前规模够用。
- 备选接入点 Send Email Hook：Auth 把每封邮件交给自有端点发送（可走 Resend API 而非 SMTP），能完全控制模板与链接域名；代价是自己维护发信端点与签名校验。SMTP 路更简单，先走 SMTP，送达/链接控制不够再评估 Hook。
- **未验证**：Resend 海外 IP 发 QQ/163 的进箱率（选型文档已标：无保证、必须真机实测；备选国内邮件推送或双通道）。
- 来源：https://supabase.com/docs/guides/auth/auth-smtp ；Resend 参数经多源转述其官方指南（resend.com/docs/send-with-supabase-smtp），接入时以 Resend 控制台当时显示为准。

### 1.4 注册总闸（Hook / 后端受控建号）——三层，按强度选

| 层 | 机制 | 强度与代价 |
|---|---|---|
| A. 关总闸 + 后端建号（最严） | Dashboard 关 "Allow new users to sign up"：所有自助建号路径（密码注册、OTP 新邮箱、OAuth 首次、匿名）全拒（`signup_disabled` 422），老用户照常登录；建号只走服务端 `auth.admin.createUser`（secret key），admin 调用不受总闸影响 | 真正的总闸，绕不过。代价：注册流程全自写（校验→建号→发确认码/信；注意 `createUser` 本身不发确认邮件，须再调 resend 或自发）。与方案②后端中转天然契合 |
| B. Before User Created Hook | 建号前钩子（Postgres 函数或 HTTPS 端点，Free/Pro 均可用）：收到待建用户对象（含 email、IP 等 metadata），返回 error 即拒、返回 `{}`/204 放行。官方用途含拦一次性邮箱、限域名/地区/IP。HTTP 钩子须 5 秒内返回、验 Standard Webhooks 签名；Postgres 钩子 2 秒 | 适合白名单/域名规则；但**区分不了建号来源**（密码注册与 OTP 建号在 payload 里同为 email provider，无可信字段标明原端点——此点来自 Supabase 社区答复转述，未在官方文档核实，标未验证）。若要求"只许密码注册、不许 OTP 自动建号"，单靠 Hook 不够，须配 A 或 `shouldCreateUser:false`+后端校验 |
| C. `shouldCreateUser: false` | OTP 发码时客户端选项 | 只是客户端行为，任何人拿公开 key 直调 Auth API 即可绕过，**不能当总闸**；在方案②里客户端不直连 Supabase，此选项由自有后端在转发时强制，才有意义 |

- 建议（供阶段 1 定案，V9 前不实施）：方案②下用 A 为主（总闸关 + 后端受控建号），B 作第二层规则（域名/一次性邮箱）；C 由后端强制。
- 来源：https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook ；总闸开关见 Supabase 官方 general-configuration（经多源转述，Dashboard 路径 Authentication → Sign In / Providers → Allow new users to sign up）。

---

## 2. Flutter Web 已知风险核查

### 2.1 首屏体积典型值——无官方典型值，公开实测 2–5 MB 量级

- **官方文档查不到"典型首屏体积"数字**，明说查不到；以下为公开实测（版本/应用各异，只作量级参考，验收须以本项目生产构建实测为准）：
  - 中等应用（Flutter 3.47 实测）：CanvasKit 路径总传输约 1.98 MB（brotli，Chromium 变体）/ 2.70 MB（全变体），其中引擎约 1.54–2.26 MB、应用代码约 0.41 MB；skwasm 路径约 1.65 MB。
  - 另一实测（Flutter 3.44）：`main.dart.js` 2.57 MB 原始 / 0.76 MB gzip；`build/web` 全目录 41 MB（多引擎变体，浏览器只下载用到的一个，约数 MB）。
  - 优化前真实站点案例：首访 14 MB（引擎 wasm 7.2 MB 未压缩传输 + 应用 3.7 MB + 韩文字体 3.1 MB），压缩+缓存+预加载后 4.6 MB。教训：**传输压缩（brotli/gzip）与缓存头没配好，体积直接翻数倍**；Cloudflare 默认不缓存 `.wasm` 需自加规则（经 Cloady 反代时同样要验）。
- Linverse 额外项：中文字体子集（§3，约 1–2 MB 量级）、pdfrx PDFium Wasm（约 4 MB，见 §2.3，应按需加载不进首屏）、RaTeX Wasm（体积查不到，见 §2.4）。
- 对策（十一章已列，桌面确认可行）：`--no-web-resources-cdn` 自托管引擎、延迟加载拆包（JS 路径 deferred import 成熟；Wasm/skwasm 路径 deferred 默认关、实验性——大应用拆包需求与 Wasm 路径有冲突，V0 冻结时二选一并实测）、brotli/gzip、哈希文件名长缓存（Flutter 3.50+ 有 `--web-content-hash`，版本冻结时确认）、首屏性能预算开测前冻结。

### 2.2 中文输入法 / 剪贴板——无权威结论，必须真机矩阵实测

- **中文输入法**：查不到 Flutter 官方对 Web 端中文 IME 的兼容性结论，明说查不到。已知机制风险：Web 端靠隐藏原生 input 元素承接输入，IME 组字（composition）期间若代码重置 controller 值/选区会打断组字；CJK 组字在各浏览器（Chrome/Edge/Safari/Firefox + 移动浏览器）行为不一致，富文本编辑器类包普遍为此做专门修复——说明这是真实风险面，不是杞人忧天。Linverse 输入框是普通文本输入（非富文本），风险低于编辑器，但**必须**在 V8 浏览器矩阵里逐项测：拼音组字上屏、选词、退格删组字、长句、混排英文/数字、移动端软键盘。测前不得宣称可用。
- **剪贴板**：
  - 复制文本（`Clipboard.setData`）：Web 上走 `navigator.clipboard.writeText()`，需 HTTPS + 用户手势（点击），正常可用。
  - 程序读剪贴板（`Clipboard.getData`）：受权限模型限制——Chromium 弹 clipboard-read 授权；Firefox/Safari 不支持该权限名，改为弹系统 Paste 菜单需用户再点，脚本化静默读做不到；失败时 Flutter 返回 null 不抛错。**设计上不能依赖"点按钮自动读剪贴板"**，应走用户 Ctrl/Cmd+V 的 paste 事件（浏览器可信路径）或让用户粘进输入框。
  - 粘贴图片（拍照/截图题图）：Flutter 核心 Clipboard 只支持文本；图片粘贴须自接 paste 事件取 `clipboardData.files` 或用第三方包（如 imclipboard，Web 仅 PNG、需 HTTPS+手势+权限）。V5 拍照上传原型须把"桌面端 Ctrl+V 粘图"单列验证，别默认有。
- 来源：公开技术实测文（blog.redlinesoft.net Flutter Web 剪贴板实测等），非官方；结论方向与浏览器 Clipboard API 规范一致，仍须真机复核。

### 2.3 PDF Web 方案——pdfrx Web 已转 PDFium Wasm，PDF.js 互操作作备选

- **pdfrx 现状（pub.dev）**：支持 Web，但实现已变——1.2.0 起**移除 PDF.js，Web 唯一实现是 PDFium Wasm**，Wasm 资产并入主包（旧版约 4 MB 量级，当前版体积以冻结版本实测为准）；已实现大文件渐进/懒加载页、`preferRangeAccess`（Range 请求，CORS 不支持时回退整文件 GET）、自定义 headers/withCredentials（对接自有后端鉴权下载有用）。
- 注意点：①Wasm 资产会进构建产物，非 Web 端发布时官方建议跑 `dart run pdfrx:remove_wasm_modules` 剔除；②Web 端开 URI 可能被 CORS 拦——Linverse 走自有域名同源/反代可避；③选字、连续滚动、大扫描本内存仍是 V2 实测项，桌面核查不能替代；纯扫描 PDF 不以选字为失败依据（R3）。
- **PDF.js 互操作备选**（十一章允许局部互操作）：自托管 PDF.js（pdf.min.js + worker + cmaps，**禁止用 jsdelivr 等境外 CDN**，见 §3），经 platform view / iframe 嵌入 + JS interop 传页码/缩放。成熟度高、选字好；代价是与 Flutter 画布的层级/手势/滚动嵌套问题、双套 UI 风格。旧包 pdf_render 即此路线（已维护模式，官方推荐迁 pdfrx）。
- 建议：V2 先验 pdfrx Wasm（与安卓同引擎、代码一份）；不过门再评估 PDF.js 互操作，不预先双线。

### 2.4 RaTeX Web 支持——⚠️ 计划写的包不支持 Web，须改选型

- **`ratex_flutter`（计划 V1 写的包）不支持 Web**：pub.dev 评分页明确 "Package does not support platform Web"，仅 Android/iOS/Windows/macOS/Linux，靠 Dart FFI + 预编译原生库，Web 无 `dart:ffi`。
- **支持 Web 的是另一个包 `ratex`**（pub.dev，2026-10-29 发布，版本尚早）：号称全平台含 Web，Web 走 Rust 引擎编的 WebAssembly；但接入要**自己编** `ratex_ffi.wasm`（`cargo build --target wasm32-unknown-unknown` 或仓库 melos 脚本），再把 wasm 放进 `web/` 自托管或作 asset 传入；原生端构建需 Rust 工具链（cargokit 现场编译，预编译包"计划中"）。KaTeX 字体随包打包。
- RaTeX 引擎本身另有 Web 形态（npm `ratex-wasm` + Canvas 2D / web component），可作 JS interop 备选，但与 Flutter 组件树整合方式、行内混排（公式嵌在中文段落里）怎么做，未见公开实测，**查不到**。
- 卡点与处置：V0 冻结前必须三选一并小样验证——(a) `ratex` 包（自编 wasm、Rust 构建链进 CI）；(b) RaTeX wasm JS interop；(c) Web 端公式换引擎（如 flutter_math_fork 补数学、化学服务端渲图，计划 V1 失败处置已留此路）。200 条样本验收门不变。**在定案前，V1 网站端公式验证处于 BLOCKED（选型未定），不是 FAIL。**
- 来源：https://pub.dev/packages/ratex_flutter/score ；https://pub.dev/packages/ratex ；https://ratex.lites.dev/get-started

---

## 3. 大陆可达逐项清单（字体 / Wasm / 依赖 CDN）

原则（十一章）：自有域名 ≠ 大陆可用；下列每项默认来源与处置，验收时逐请求抓包核域名（V9/V8 网络日志只许出现 linverse.us.ci 及已批准域名）。

| # | 资源 | 默认来源 | 大陆风险 | 处置（是否自托管） |
|---|---|---|---|---|
| 1 | Flutter 渲染引擎 CanvasKit/Skwasm（wasm+js） | `www.gstatic.com/flutter-canvaskit/<版本>/` | gstatic 大陆被墙/极慢，引擎拉不到 = 白屏 | **必须自托管**：构建加 `--no-web-resources-cdn`，引擎进 `build/web/canvaskit/` 随站走 linverse.us.ci；注意该目录文件名无哈希，缓存头用 revalidate 不用 immutable |
| 2 | 引擎回退字体（缺字时运行时下载 Noto，含中文/emoji） | `fonts.gstatic.com/s/`（fontFallbackBaseUrl 默认值） | 同上；且是首帧后异步下载，先豆腐块后重排；大陆拉不到 = 永久豆腐块 | **必须自托管或打包覆盖**：①打包中文字体子集作主字体/fallback（见 #3）让回退不触发；②和/或 bootstrap 配置 `fontFallbackBaseUrl` 指向自有域名并镜像所需 Noto 切片。`--no-web-resources-cdn` **不覆盖**回退字体，须单独处理 |
| 3 | 中文字体（UI+正文） | 无默认（CanvasKit 不认系统字体名如微软雅黑/苹方，只认打包注册的字体） | 不打包 = 全靠 #2 运行时下载；全量 Noto Sans SC 约 16–18 MB 不可直接打包 | **必须打包子集**：按常用字表+教材/题库字符集子集化（公开案例：6110 字子集约 1.88 MB；GB2312 全集约 2.3 MB）。生僻字（化学/生物术语、人名）须进字符集并留回退。子集体积计入首屏预算 |
| 4 | KaTeX/RaTeX 公式字体 | 随包打包（ratex 包内置；ratex_flutter 须在 pubspec 手动声明字体） | 低（打包即自托管）；漏声明则静默回退系统字体、公式变样 | 打包并在 V1 对照截图里验字体生效 |
| 5 | pdfrx PDFium Wasm | 随包资产，自有域名下发 | 低；体积约 4 MB 量级 | 自托管（随站）；按需加载（进 PDF 页才拉），不进首屏；验反代对 .wasm 的压缩与缓存 |
| 6 | RaTeX Wasm（若选 `ratex` 包） | 自己编译后放 `web/` 或 asset | 低（自托管）；体积查不到 | 自托管；首屏是否预载按公式出现频率定（问答页大概率要预载，计入预算） |
| 7 | PDF.js（若走互操作备选） | 常见教程用 jsdelivr CDN | jsdelivr 大陆不稳 | **必须自托管** pdf.min.js/worker/cmaps/标准字体全套，禁止 CDN 引用 |
| 8 | Google Fonts（google_fonts 包等） | fonts.googleapis.com + fonts.gstatic.com | 大陆被墙 | **禁用运行时拉取**；所需字体下载打包 |
| 9 | Supabase Auth/数据/文件 | `*.supabase.co` 直连 | SNI 阻断实证（选型文档），随机登不上 | **禁止客户端直连**；全经 linverse.us.ci 自有后端中转（§1.2）；邮件链接指向自有域名或用验证码免链接（§1.1） |
| 10 | 邮件发信（Resend SMTP/API） | 服务端到服务端，大陆用户不直连 | 用户侧无直连风险；风险在 QQ/163 进箱率 | 无需自托管；发信域名 DNS 按 §1.3，动手前报用户 |
| 11 | 其他第三方 CDN（图标/图片/统计/验证码等） | 各包默认不一 | 逐个未知 | 原则：默认全自托管/打包；引入任何新依赖时查其 Web 端运行时请求域名，进抓包白名单才许上 |
| 12 | PWA/service worker | 自有域名 | 无域名风险；风险在缓存旧版/敏感数据缓存 | 十一章口径：可选增强、不默认承诺离线；新版 Flutter 不再自带缓存型 service worker（官方指向 Workbox 自建），更新策略单独设计 |

---

## 4. 卡点与待定（汇总）

1. **【BLOCKED·选型】公式 Web 包**：`ratex_flutter` 不支持 Web；`ratex` 包新、要自编 wasm + Rust 构建链。V0 冻结前定案并小样跑通（§2.4）。
2. **【NOT_TESTED】V9 全链路**：桌面可行 ≠ 大陆可用。QQ/163 进箱、代理 IP 限流口径（查不到官方说法）、令牌刷新/冷启动，须独立验证环境 + 大陆真机实测；SMTP 发信域名与 DNS 动手前报用户。
3. **【NOT_TESTED】中文 IME / 剪贴板图片粘贴**：无权威结论，进 V8 浏览器矩阵逐项测（§2.2）。
4. **【预算未冻结】首屏体积**：典型 2–5 MB + 中文字体子集 1–2 MB 量级；开测前冻结阈值（十一章/R4），生产构建 + 反代链路实测压缩与缓存（.wasm 缓存规则单验）。
5. **【构建路线二选一】JS+CanvasKit vs Wasm+skwasm**：后者传输略小、性能好，但 deferred 拆包实验性、Safari/Firefox 回退 JS；与 pdfrx/RaTeX 的 wasm 共存（多 wasm 同页内存）未验。V0 冻结时定。
6. 查不到清单（明说）：Flutter 官方首屏典型体积；Flutter Web 中文 IME 官方兼容结论；Supabase 代理转发 IP 限流口径；RaTeX wasm 体积与 Flutter 行内混排实测；Before User Created Hook 区分建号来源的官方口径。

## 5. 主要来源

- Supabase 官方：auth-email-passwordless、auth-smtp、auth-hooks/before-user-created-hook（supabase.com/docs，2026-12-28 查）
- pub.dev：pdfrx（含 changelog 1.2.0 移除 PDF.js）、ratex_flutter/score（不支持 Web）、ratex（Web Wasm 接入说明）
- Flutter 官方：docs.flutter.dev/deployment/web（`--no-web-resources-cdn`、gstatic 默认来源、缓存口径）
- 公开实测（非官方，仅量级）：CanvasKit vs skwasm 体积实测（Flutter 3.47）、Flutter Web 首访优化案例、剪贴板/字体回退实测文
