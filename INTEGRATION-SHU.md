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
- Android 调试构建未通过：本机多个插件的 Kotlin 编译报 `Could not close incremental caches`；以环境变量关闭增量编译重试仍失败。尚未完成 Android APK、模拟器、真机与 iOS 构建验收；Web 构建和 Widget 测试不能替代这些检查。

重新构建前运行 `npm ci`、`node tool/legacy_compute/build.mjs` 和 `flutter pub get`，运行或打包入口均为 `src/app/main.dart`。独立工作区本次复用了本机 Node 依赖，计算资源构建临时使用依赖真实路径；该临时脚本已删除，不属于提交内容。服务地址与分享域名按 README 的构建参数配置，本次构建仅验证编译与资源，不用于生产发布。
