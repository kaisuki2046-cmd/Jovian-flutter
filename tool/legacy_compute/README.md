# Flutter 本机计算

> **注释是底线。** 文档、注释、代码必须对齐。没有文档依据的代码不得直接编写，须先补齐或更新文档。没有注释的代码不得提交。

从 Flutter 根目录运行 `npm ci`，再运行 `node tool/legacy_compute/build.mjs`。命理、合盘和运势的 TypeScript 源码与依赖都由本仓库的各业务模块和根锁文件提供。计算源码更新后重新运行构建命令。

`LocalCompute` 在浏览器或系统 WebView 的 Worker 里运行同一个 TypeScript 产物。Web 加载 `web/legacy-compute.js`，原生端加载 `tool/legacy_compute/native_assets/legacy-compute.html`，两个文件均由构建脚本生成。原生页面从应用资源加载，跳转受限，计算 Worker 可离线运行。出生资料通过消息传递，结果分段返回。用户取消或计算超时会终止 Worker。归档及在线解读由 Flutter 业务模块通过现有接口发起。命盘归档重开时，完整出生时刻的快照通过同一个 Worker 格式化，直接展示保存时的计算结果。更早或无法展开的档案显示其原有摘要。[Flutter WebView 插件](https://pub.dev/packages/webview_flutter)

在 Flutter 根目录运行 `node tool/legacy_compute/test.mjs`，用 Chromium 对照普通浏览器入口、生成的本机资源和原 TypeScript 结果，覆盖命理、合盘、运势周期、黄历和历法查询。先运行 `flutter pub get`。测试依赖 Playwright Core、Chromium 和 Dart，可分别用 `JOVIAN_BROWSER_TEST_ROOT`、`CHROME_EXECUTABLE` 和 `JOVIAN_DART_EXECUTABLE` 指定路径。测试运行于本机临时端口，使用固定测试资料。Flutter 的 `test/local_compute_native_test.dart` 验证原生调用协议、资源限制和取消。Android、iOS 的实际系统 WebView 仍待设备验收。
