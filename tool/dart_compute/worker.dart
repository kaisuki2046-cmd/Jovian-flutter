import 'dart:convert';
import 'dart:js_interop';

import 'package:jovian_civil_time/jovian_civil_time.dart';
import 'package:web/web.dart' as web;

import '../../src/shared/local_compute/engine.dart';

/// Worker I/O is browser-specific. The same Dart calculation runs on the VM.
@JS('postMessage')
external void _post(JSString message);
@JS('onmessage')
external set _onMessage(JSFunction value);

void send(Map reply) => _post(jsonEncode(reply).toJS);
Future<void> run(String input) async {
  try {
    await initializeCivilTime();
    final result = await calculate(
      jsonDecode(input),
      onProgress: (stage) => send({'stage': stage}),
    );
    send({'result': result});
  } on FormatException catch (error) {
    send({'error': error.message});
  } catch (error, stack) {
    traceFailure(error, stack);
    send({'error': '本机计算失败，请重试。'});
  }
}

void main() {
  _onMessage = ((web.MessageEvent event) {
    run((event.data as JSString).toDart);
  }).toJS;
}
