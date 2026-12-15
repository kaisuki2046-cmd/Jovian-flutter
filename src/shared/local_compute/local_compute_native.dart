import 'dart:async';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:jovian_civil_time/jovian_civil_time.dart';

import 'engine.dart';
import 'local_compute_exchange.dart';

const isLocalComputeAvailable = true;

typedef _Request = ({
  SendPort reply,
  Map<String, Object?> operation,
  Map<String, int Function(int)> offsets,
});

/// The final message transfers ownership instead of copying large fact lists.
Future<void> _run(_Request request) async {
  final reply = request.reply;
  try {
    final result = await calculate(
      request.operation,
      offsets: request.offsets,
      onProgress: (stage) => reply.send({'stage': stage}),
    );
    Isolate.exit(reply, {'result': result});
  } on FormatException catch (error) {
    Isolate.exit(reply, {'error': error.message});
  } catch (error, stack) {
    traceFailure(error, stack);
    Isolate.exit(reply, {'error': '本机计算失败，请重试。'});
  }
}

/// Preserve cancellation while loading timezone assets and during CPU-heavy work.
Future<Map<String, Object?>> runLocalCompute(
  Map<String, Object?> operation, {
  void Function(String stage)? onProgress,
  Future<void>? cancel,
}) async {
  final job = LocalComputeExchange(onProgress, cancel);
  final port = ReceivePort();
  Isolate? worker;
  port.listen((event) {
    if (event == null || event is List) {
      job.fail(unavailableCompute);
    } else {
      job.accept(event);
    }
  });
  Future<void> start() async {
    try {
      await initializeCivilTime(flutterAssets: rootBundle);
      if (job.done) return;
      final offsets = await prepareClocks(operation);
      if (job.done) return;
      worker = await Isolate.spawn<_Request>(
        _run,
        (reply: port.sendPort, operation: operation, offsets: offsets),
        onError: port.sendPort,
        onExit: port.sendPort,
        debugName: 'jovian-${operation["name"]}',
      );
      if (job.done) worker?.kill(priority: Isolate.immediate);
    } catch (error, stack) {
      traceFailure(error, stack);
      job.fail(unavailableCompute);
    }
  }

  unawaited(start());
  try {
    return await job.result;
  } finally {
    port.close();
    worker?.kill(priority: Isolate.immediate);
  }
}
