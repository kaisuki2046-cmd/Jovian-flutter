import 'dart:io';

/// Only copy the compiled Dart worker. Keep compiler dependency lists and
/// absolute development paths outside the public web directory.
Future<void> main() async {
  final temp = Directory('.dart_tool/dart_compute');
  await temp.create(recursive: true);
  final output = File('${temp.path}/dart-compute.js');
  final compiler = await Process.start(Platform.resolvedExecutable, [
    'compile',
    'js',
    '-O2',
    '--no-source-maps',
    'tool/dart_compute/worker.dart',
    '-o',
    output.path,
  ], mode: ProcessStartMode.inheritStdio);
  final status = await compiler.exitCode;
  if (status != 0) {
    exitCode = status;
    return;
  }
  await output.copy('web/dart-compute.js');
}
