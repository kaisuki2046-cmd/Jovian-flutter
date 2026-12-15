import 'dart:convert';
import 'dart:io';
import 'package:jovian_civil_time/jovian_civil_time.dart';
import '../../src/shared/local_compute/engine.dart';

/// Run only synthetic inputs from parity.mjs, without a backend or user database.
Future<void> main(List<String> args) async {
  await initializeCivilTime();
  for (final name in args) {
    final timer = Stopwatch()..start();
    final path = '.dart_tool/dart_compute/$name';
    final input = jsonDecode(await File('$path.input.json').readAsString());
    // Test that comparison also works with the freshly computed Dart charts.
    if (name == 'chain') {
      for (final side in ['a', 'b']) {
        final saved = File(
          '.dart_tool/dart_compute/manual${side.toUpperCase()}.actual.json',
        );
        input[side]['chart'] = jsonDecode(await saved.readAsString())['result'];
      }
    }
    final stages = <String>[];
    Map result;
    try {
      result = {
        'result': await calculate(
          input,
          onProgress: stages.add,
          referenceClock: DateTime.utc(2026, 12, 15, 4),
        ),
      };
    } on FormatException catch (e, st) {
      traceFailure(e, st);
      result = {'error': e.message};
    } catch (e, st) {
      print('$name ERROR $e\n$st');
      exitCode = 1;
      continue;
    }
    await File(
      '$path.actual.json',
    ).writeAsString(jsonEncode({...result, 'stages': stages}));
    print('$name ${timer.elapsedMilliseconds}ms');
  }
}
