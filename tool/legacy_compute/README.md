# TypeScript 本机计算对照工具

客户端已使用 [Dart 本机计算](../dart_compute/README.md)。本目录的 worker.ts 仍定义原九个操作，供源代码转换与回归测试使用。原生客户端不再加载这里的 HTML，Web 启动也无需构建 TypeScript 资源。

从根目录运行 `node tool/legacy_compute/build.mjs` 会在 `.dart_tool/legacy_compute/` 和本目录 `native_assets/` 生成旧测试资源。运行 `dart tool/dart_compute/build_web.dart` 生成当前 Dart Worker 后，执行 `node tool/legacy_compute/test.mjs`，通过本地 Chromium 对照 Dart Worker、旧版原生测试文件和 TypeScript 实现。可用 `CHROME_EXECUTABLE` 和 `JOVIAN_DART_EXECUTABLE` 指定可执行文件。测试只使用虚构资料，并拦截外部请求。
