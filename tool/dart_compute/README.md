# 本机计算迁移与验收

本次结果和设备验证范围见[核对记录](VERIFICATION.md)。

目标是 Android、iOS、Web 共用 Dart 计算代码，保持原来九个操作的输入、进度、错误、归档、报告请求和版本字段。仅本地计算参与转换。在线报告、存储、权限等服务端代码沿用原接口。入口见 src/shared/local_compute/local_compute.dart。

## 规则来源

- 命理负责出生时刻、排盘、档案展示、手填盘面和报告投影。用项目已有的 Dart 时区库和农历库，保持原算法的民用时间与节气口径。
- 合盘负责两盘比较、事实标识、解读摘要。数组顺序、空字段、数值文本都会影响标识。
- 运势负责预览、黄历、历法、周期准备、事实提交及报告归档。保留原有的方法状态与版本，尤其要核对部分失败、日界和跨夏令时结果。
- 以 tool/legacy_compute/worker.ts 为操作契约，从原模块静态生成 Dart 函数与数据表。生成器仅在开发机运行，不随客户端运行。转换范围只包括本项目实际用到的语法和计算依赖。无法翻译的语法须报错。生成物与来源文件对应，修正规则时同步更新来源和对照用例。
- 时区、数值、日期、集合、缺省字段等跨语言差异集中在 Dart 适配代码。离线计算不得把出生资料发往第三方。每次调用独立管理中断和超时。

## 运行与更新

客户端的公开入口为 [LocalCompute](../../src/shared/local_compute/local_compute.dart)。Android 和 iOS 在独立 Dart Isolate 内运行，主线程提供时区数据并接收结果。Web 的独立 Worker 由同一套 Dart 代码编译。切换任务时调用方可取消，仍有三分钟超时。保持引擎名与版本字段兼容，以便读取历史盘面和通过服务器的规则版本校验。

常规移动端构建只需要源码中的 Dart 文件和 Flutter 依赖。Web 首次构建和改动计算代码后运行以下命令，Windows 的 Start-web.cmd 也会执行这两步。

```sh
flutter pub get
dart tool/dart_compute/build_web.dart
```

开发机修改上游算法时，在仓库根目录安装锁定的 npm 依赖，确保 Dart SDK 可执行，再运行以下命令。

```sh
node tool/dart_compute/generate.cjs
node tool/dart_compute/parity.mjs
dart tool/dart_compute/build_web.dart
flutter test --no-pub test/local_compute_native_test.dart
```

生成器按静态引用读取原业务文件及固定版本的计算库。各业务的 `control/dart_rules/`、`src/shared/local_compute/rules/` 和 `engine.dart` 是随源码交付的生成文件。不要单独手改。生成过程和手写数值内核都需要复核，尤其是升级 npm 依赖时。集合与 JSON 适配在 `values.dart`，时区和农历适配在 `libraries.dart`，星历计算与数值精度在 `ephemeris.dart` 和 `orbit_math.dart`。第三方声明见 [NOTICE.txt](../../src/shared/local_compute/NOTICE.txt)。

离线测试只使用虚构资料，结果保存在 Git 忽略的 `.dart_tool/dart_compute/`。AOT 对照可用 `dart compile exe tool/dart_compute/compare.dart -o .dart_tool/dart_compute/compare.exe` 和 `node tool/dart_compute/parity.mjs --aot`（Windows）。浏览器另按[旧版对照说明](../legacy_compute/README.md)运行。完整年度数据量大，宜单独执行测试并在目标设备检查耗时和内存。

## 验收

对照脚本给原计算和 Dart 使用同一测试时钟，逐字段比较 JSON，包含时间戳、警告、事实编号、内容和顺序。脚本会报告小于 1e-9 的数值偏移，仍将其计作失败。合盘另用 Dart 生成的双方盘面串联验证，日、周、月、年运势还要经过服务端现有的本地数据校验函数。浏览器测试沿用原项目的 1e-9 浮点误差限制和实时生成时间的归一化方式。测试结果只覆盖所列输入和运行环境。
