import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import '../src/shared/local_compute/local_compute.dart';

/// Synthetic profiles exercise actual Dart isolates without platform plugins.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const compute = LocalCompute();
  const profile = {
    'date': {'year': 1990, 'month': 7, 'day': 1},
    'time': {'timeKnown': true, 'hour': 12, 'minute': 0},
    'gender': 'female',
    'place': {'id': '1796236'},
  };
  test(
    'native chart, restore and comparison use Dart and keep progress order',
    () async {
      final stages = <String>[];
      expect(compute.isAvailable, isTrue);
      final data = await compute.calculateDestiny(
        profile,
        onProgress: stages.add,
      );
      expect(stages, ['validating', 'normalizing', 'bazi', 'ziwei', 'western']);
      final archive = data['archive'] as Map<String, dynamic>;
      final snapshot = archive['chartSnapshot'] as Map<String, dynamic>;
      for (final method in ['bazi', 'ziwei', 'western']) {
        expect(snapshot[method]['rawResult'], isNotEmpty);
      }
      expect(
        await compute.restoreDestinyPresentation(snapshot),
        data['presentation'],
      );
      final a = await compute.calculateManualSubjectChart(profile);
      final b = await compute.calculateManualSubjectChart({
        ...profile,
        'gender': 'male',
      });
      final match = await compute.compareSynastry(
        {'mode': 'manual_subject', 'chart': a},
        {'mode': 'manual_subject', 'chart': b},
      );
      expect(match['facts'], isNotEmpty);
    },
  );
  test('calendar and preview keep DST and invalid-date semantics', () async {
    final invalid = await compute.queryFortuneCalendar({
      'date': '2026-02-30',
      'time': '12:00',
    });
    expect(invalid['calendar'], isNull);
    final data = await compute.previewFortune(
      DateTime.utc(2026, 11, 1, 9, 30).millisecondsSinceEpoch,
      'day',
      'America/Los_Angeles',
    );
    final window = (data['preview'] as Map)['window'];
    expect(
      window['end'] - window['start'],
      const Duration(hours: 25).inMilliseconds,
    );
  });
  test(
    'invalid profile and cancellation complete with the original error codes',
    () async {
      await expectLater(
        compute.calculateDestiny({...profile, 'gender': 'invalid'}),
        throwsA(
          isA<LocalComputeException>().having((e) => e.code, 'code', 'failed'),
        ),
      );
      final cancel = Completer<void>();
      final pending = compute.calculateDestiny(
        profile,
        cancel: cancel.future,
        onProgress: (stage) {
          if (!cancel.isCompleted) cancel.complete();
        },
      );
      await expectLater(
        pending,
        throwsA(
          isA<LocalComputeException>().having(
            (e) => e.code,
            'code',
            'cancelled',
          ),
        ),
      );
    },
  );
}
