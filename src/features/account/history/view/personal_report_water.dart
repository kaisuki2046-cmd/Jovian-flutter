part of 'personal_report_page.dart';

class _BottleWater {
  _BottleWater(this.clock);

  static const period = Duration(minutes: 2);
  final Animation<double> clock;
  final _offset = math.Random().nextDouble();

  Path surface(double level, int depth, double clearance) {
    // One broad sway takes about ten seconds. The other, smaller waves
    // change its shape gradually, with a slight delay between layers.
    final t = 2 * math.pi * (clock.value + _offset);
    final phase = 12 * t + .52 * math.sin(3 * t) - depth * .48;
    final swell = .8 + .20 * math.sin(5 * t - depth * .8);
    final scale = math.min(1.0, clearance / 40);
    final a = 4.6 * scale * swell * math.sin(phase);
    final b = 1.9 * scale * math.sin(9 * t - depth * .65);
    final c = .75 * scale * math.cos(14 * t - depth * .6);

    // Four smooth sections approximate the three standing waves across the vial.
    const step = (168 - 10) / 4;
    const k = math.pi / 12;
    final path = Path()..moveTo(10, level + a + b + c);
    var y = level + a + b + c;
    var tangent = 0.0;
    for (var i = 1; i <= 4; i++) {
      final x = 10 + i * step;
      final u = math.pi * i / 4;
      final end =
          level + a * math.cos(u) + b * math.cos(2 * u) + c * math.cos(3 * u);
      final slope =
          -k *
          (a * math.sin(u) + 2 * b * math.sin(2 * u) + 3 * c * math.sin(3 * u));
      path.cubicTo(
        x - 2 * step / 3,
        y + tangent,
        x - step / 3,
        end - slope,
        x,
        end,
      );
      y = end;
      tangent = slope;
    }
    return path;
  }
}
