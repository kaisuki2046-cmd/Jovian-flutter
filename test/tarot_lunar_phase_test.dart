import 'package:flutter_test/flutter_test.dart';
import '../src/features/divination/view/ritual/tarot_moon.dart';

import '../src/features/divination/view/ritual/tarot_lunar_phase.dart';

void main() {
  test(
    'the gilded area follows the lunar cycle without reversing the artwork',
    () {
      const east = Offset(55, 0);
      const west = Offset(-55, 0);
      for (final (phase, onEast, onWest) in [
        (0.0, false, false),
        (.25, true, false),
        (.5, true, true),
        (.75, false, true),
        (1.0, false, false),
      ]) {
        final lit = TarotMoonArt.boundary(phase, fill: true);
        expect(lit.contains(east), onEast);
        expect(lit.contains(west), onWest);
      }
      for (final direction in [1.0, -1.0]) {
        final lit = TarotMoonArt.boundary(
          direction > 0 ? .125 : .875,
          fill: true,
        );
        expect(lit.contains(Offset(85 * direction, 0)), isTrue);
        expect(lit.contains(Offset(60 * direction, 0)), isFalse);
      }
    },
  );

  test('the moon repaints only on phase or appearance change', () {
    const original = TarotMoonArt(.2, false);
    expect(const TarotMoonArt(.2, true).shouldRepaint(original), isTrue);
    expect(const TarotMoonArt(.3, false).shouldRepaint(original), isTrue);
    expect(const TarotMoonArt(.2, false).shouldRepaint(original), isFalse);
  });
  // Fred Espenak's UTC phase tables, rounded to the nearest minute.
  // https://www.astropixels.com/ephemeris/phasescat/phases2001.html
  test('longitude difference matches published lunar phases', () {
    for (final (utc, expected) in [
      (DateTime.utc(2024, 4, 8, 18, 21), 0.0),
      (DateTime.utc(2026, 12, 1, 6, 9), .75),
      (DateTime.utc(2026, 12, 9, 0, 52), 0.0),
      (DateTime.utc(2026, 12, 17, 5, 43), .25),
      (DateTime.utc(2026, 12, 24, 1, 28), .5),
      (DateTime.utc(2026, 12, 30, 19), .75),
    ]) {
      final phase = tarotLunarPhase(utc);
      // A new moon can fall on either side of the wrap from 1 to 0.
      final error = (phase - expected + .5) % 1 - .5;
      expect(error.abs() * 360, lessThan(.2), reason: utc.toIso8601String());
    }
  });

  test('local and explicit time zones represent the same instant', () {
    final utc = DateTime.utc(2026, 12, 9, 0, 52);
    for (final sameTime in [
      utc.toLocal(),
      DateTime.parse('2026-12-09T08:52:00+08:00'),
      DateTime.parse('2026-12-08T16:52:00-08:00'),
    ]) {
      expect(tarotLunarPhase(sameTime), tarotLunarPhase(utc));
    }
  });

  test(
    'phase advances continuously across midnight and wraps only at new moon',
    () {
      final start = DateTime.utc(2026, 12);
      var previous = tarotLunarPhase(start);
      var wraps = 0;
      for (var hour = 1; hour < 31 * 24; hour++) {
        final instant = start.add(Duration(hours: hour));
        final phase = tarotLunarPhase(instant);
        expect(phase, inClosedOpenRange(0, 1));
        expect((phase - previous) % 1, inExclusiveRange(.0009, .002));
        if (phase < previous) {
          wraps++;
          expect(instant.day, 9);
        }
        previous = phase;
      }
      expect(wraps, 1);
    },
  );
}
