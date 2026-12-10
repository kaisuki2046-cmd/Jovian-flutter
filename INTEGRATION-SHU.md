# shu 界面与功能整合

本分支以 `shu` 的 `77ab10c69ef874d3cc30092eea00cb10a7cde843` 为起点，合入功能版本 `7a49a55751a2de33c9628fbf2b06b7642b75d6b1`。目标是交付给 shu 继续开发的完整版本，不要求先合入 flutter。

## 整合规则

- 保留 shu 的页面布局、光球合盘、关系转盘、书本记录、算事仪式、运势便签和导航外观。
- 保留功能版本的模块目录、实际服务入口、会话续期、账户与隐私流程、报告审核、游客报告保留、私信和合盘邀请。
- 合盘首页的邀请入口调用真实邀请服务，支持站内邀请与多人分享链接；记录入口同时可到达普通历史和邀请记录。
- 多人分享继续使用现有授权、固定盘面、独立报告、重复提交恢复、繁忙重试、撤回和身份隔离规则。出生时间估算和示例盘不用于正式分享邀请。
- shu 的报告分享预览与创建邀请是不同操作；本轮不把尚未接通的平台图标标记成可发送功能。
- 旧 backend 路径的改动迁到对应模块，保留服务端删除合盘历史的权限验证与测试。邀请报告不改存为普通历史，避免绕过撤回和共享权限。

## 验收

核对全部冲突及自动合并的调用方，执行 Dart 静态分析、Flutter 界面与流程测试、受影响 Node 服务测试和可用平台构建。重点覆盖邀请入口、链接导航、游客接续、普通报告及邀请报告回看、账号切换、审核展示、历史删除和旧流程。模拟数据测试、构建、模拟器及真机验证分别记录。

## 交付状态

本地交付分支：`codex/integration/shu-functions`。两侧提交历史一并保留，22 个冲突路径已解决；后续可由 shu 继续开发或合回 shu，不要求先合回 flutter。原 flutter 工作区的未提交协议草稿不包含在本分支。未推送、未部署。

2026-12-10 验证结果：

- `flutter analyze --no-pub`：无问题。
- `flutter test --no-pub test src/features/synastry/test src/features/divination/test src/ui/tab_lens_test.dart --reporter expanded`：274 项通过。
- 账户、社交、合盘邀请和总结服务 Node 测试：87 项通过。shu 新增的历史删除入口已沿用功能版的会话续期。
- 已生成 Web 和原生 WebView 共用的本机计算资源；`flutter build web --no-pub --target src/app/main.dart` 成功。
- 新版合盘首页的多人链接创建、授权确认、分享回调和邀请记录导航，使用模拟服务覆盖了 Android / iOS Widget 环境。此结果不等同于真机分享、真实 AI 生成、部署后链接唤起或 iOS 构建验收。
- Android 初次调试构建受 Kotlin 缓存问题阻碍；后续已完成 Release 测试 APK 构建与签名核验，见下方补充。尚未进行该安装包的模拟器、真机和 iOS 验收。

重新构建前运行 `npm ci`、`node tool/legacy_compute/build.mjs` 和 `flutter pub get`，运行或打包入口均为 `src/app/main.dart`。独立工作区本次复用了本机 Node 依赖，计算资源构建临时使用依赖真实路径；该临时脚本已删除，不属于提交内容。服务地址与分享域名按 README 的构建参数配置，本次构建仅验证编译与资源，不用于生产发布。

## Android 安装包补充

本轮继续按用户要求生成可安装的整合测试包。详细异常显示 Kotlin 增量缓存重复注册；使用 Gradle 命令参数 `-Pkotlin.incremental=false -Pkotlin.compiler.execution.strategy=in-process --no-daemon` 后，原先失败的 `:flutter_timezone:compileDebugKotlin` 已单独通过。完整构建沿用这些参数，不修改业务源码或全局 Gradle 设置。

安装包沿用本机既有合盘测试服务配置。核对测试域名的 `assetlinks.json` 后，最终包使用该域名已认可的 `com.jovian.preview` 包名及本机既有测试签名（SHA-256 指纹以 `96:64:B7:77` 开头），显示名为「木星环（shu 整合）」。这是可覆盖原测试版的 Release 测试构建，不用于生产发布。版本标识为 `0.1.15-shu.1`（115）。配置、构建脚本、输出包放在 Git 忽略的本地目录。

Release Lint 检查发现 `android/app/src/main/res/xml/jovian_local_network.xml` 的三个本地地址缺少 `includeSubdomains` 属性。本轮将其显式设为 `false`，明确仅匹配既有本地地址，不扩大明文网络例外。保留 Lint 检查，不跳过错误。

最终结果：`:app:assembleRelease` 成功，包含 `lintVitalRelease`；`apksigner verify` 通过，APK v2 签名与测试域名认可的证书完全匹配。`aapt` 核对包名、版本、显示名、三个 CPU 架构（arm64-v8a / armeabi-v7a / x86_64）、HTTPS 分享域名和 `/invites/synastry/` 路径均正确。包大小 112.5 MiB，最低 Android 7.0（API 24）。这属于构建与静态包检查，尚未安装到设备实测。

本机产物：`E:/app-flutter/.local/shu-package/Jovian-shu-0.1.15-shu.1.apk`。SHA-256：`7AD94E175F3E418B253CD47DE5B129B2C5BAB83B5688A51C9D0EF07F71CCE634`。同目录的 `build.ps1` 可按本机配置复现构建，签名密码仅从已有 DPAPI 文件读取到进程环境，不写入脚本或提交。服务地址为 `https://jovian-182-92-206-237.sslip.io`，未上传安装包、未部署后端。

## 2026-12-10 第二次整合

按用户要求在 `codex/integration/shu-functions` 的 `45bc0ef` 基础上合入远端 shu 最新提交 `c6408be5e88f9e77f0203a99a0dea06f44e8f05a`（2026-12-10）。本轮范围为该提交涉及的页面、公共 UI、路由、测试、资源和必要的功能兼容；保留首次整合的真实合盘邀请、游客授权、报告来源与保留、精确归档入口和 Android 构建修复。原 flutter 工作区的未提交协议文档保持独立。

新版安装包标识为 `0.1.17-shu.2`（117），沿用原包名、测试签名与服务器配置，旧 APK 保留。只进行本地整合和打包，不推送分支或更新服务器。前次查到的服务器命理 OOM 和手机浏览器链接关联问题不由这次 UI 合并自动修复。

本轮 10 个代码冲突已解决。保留新版命理／运势组合入口、合盘多关系选择、算事仪式与报告展示、返回手势；接回精确命盘归档路由、真实邀请及邀请记录、游客报告保留和报告来源。旧 backend 文档修改跟随既有目录迁移落入算事模块。新增测试补充账户参数；主题测试的固定取色点被新版关系玻璃面板覆盖，改为在面板上方的空白区域检查背景，不改变页面配色。

验证记录：

- `flutter analyze --no-pub`：无问题。
- 完整 Flutter 回归：287 项通过，2 项主题像素断言失败；修正上述取色位置后，独立复跑两项全部通过，共覆盖 289 项。真实邀请、权限撤回、游客接续和报告归档测试保留。
- 账户、社交、合盘邀请和总结服务 Node 回归：87 项通过。
- `flutter build web --no-pub --target src/app/main.dart`：成功，Wasm dry run 通过；未发布 Web 产物。
- Android `:app:assembleRelease` 成功，包含 Release Lint；APK 签名验证通过，证书与上一版一致。包名 `com.jovian.preview`，版本 `0.1.17-shu.2`（117），最低 API 24，包含 arm64-v8a、armeabi-v7a、x86_64；HTTPS 分享域名及 `/invites/synastry/` 路径匹配。
- 本次未进行真机或模拟器安装验收，未调用真实 AI 生成报告。上游新增字体许可证的一处行末空格按原文保留，其余暂存内容通过空白及冲突标记检查。

新版产物：`E:/app-flutter/.local/shu-package/shu2/Jovian-shu-0.1.17-shu.2.apk`，164415572 字节（156.8 MiB）。SHA-256：`E6B06A1F5C6030E55506331B153DA88150AE5DE618BD619D4C3D9FC7C81EB0B8`。同目录保存构建脚本、服务配置、校验值和检查日志；签名仍只从已有 DPAPI 文件读取到进程环境。新增资源使包体较上一版增大，未擅自压缩或替换 shu 的图片。
