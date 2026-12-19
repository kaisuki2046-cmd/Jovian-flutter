part of 'guide_weather_painter.dart';

extension _Thunderstorm on GuideWeatherPainter {
  // Keep the bright trunk outside the question field. The thinner branches
  // split off at the bends and disappear into the mist above the portrait.
  static final _bolt = Path()
    ..moveTo(97, 6)
    ..lineTo(84, 46)
    ..lineTo(86, 56)
    ..lineTo(64, 87)
    ..lineTo(67, 95)
    ..lineTo(46, 123)
    ..lineTo(66, 116)
    ..lineTo(55, 143)
    ..lineTo(57, 150)
    ..lineTo(30, 189)
    ..lineTo(36, 192)
    ..lineTo(20, 218)
    ..lineTo(46, 207)
    ..lineTo(35, 235)
    ..lineTo(39, 245)
    ..lineTo(28, 265)
    ..lineTo(31, 270)
    ..lineTo(10, 306);
  static final _forks = Path()
    ..moveTo(64, 87)
    ..lineTo(38, 99)
    ..lineTo(32, 118)
    ..lineTo(19, 123)
    ..lineTo(-4, 151)
    ..moveTo(55, 143)
    ..lineTo(79, 169)
    ..lineTo(81, 180)
    ..lineTo(90, 188)
    ..moveTo(39, 245)
    ..lineTo(66, 269)
    ..lineTo(62, 274)
    ..lineTo(91, 292)
    ..lineTo(99, 314)
    ..lineTo(127, 342)
    ..moveTo(91, 292)
    ..lineTo(117, 299)
    ..lineTo(127, 310);

  // Draw once from each five-second window of the hour-long weather clock.
  // Randomising the time within the window keeps strikes 2.4–7.6 s apart.
  // The schedule is stable across repaints, including rebuilding the composer.
  static const _window = 5.0;
  static final _random = math.Random();
  static final _strikes = List.generate(
    3600 ~/ _window,
    (_) => (
      start: .85 + 2.6 * _random.nextDouble(),
      right: _random.nextBool(),
      inset: 18 * _random.nextDouble(),
      length: .82 + .36 * _random.nextDouble(),
    ),
    growable: false,
  );

  void _lightning(Canvas c, Size s, double t) {
    final strike = _strikes[(t ~/ _window) % _strikes.length];
    final age = t % _window - strike.start;
    if (age < 0 || age >= .36) return;

    // One quick rise and a soft decay. The forks disappear a little before
    // the diffuse illumination of the clouds, leaving only rain between hits.
    final rise = (age / .055).clamp(0.0, 1.0);
    final fall = ((.36 - age) / .26).clamp(0.0, 1.0);
    final flash = rise * fall * fall * (dark ? .58 : 1);
    const skyLight = Color(0xffe4ebff);
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, s.height),
          [
            skyLight.withValues(alpha: .40 * flash),
            skyLight.withValues(alpha: .28 * flash),
            skyLight.withValues(alpha: .14 * flash),
          ],
          const [0, .48, 1],
        ),
    );

    c.save();
    c.translate(strike.right ? s.width : 0, s.height * .026);
    c.scale(s.width / 390 * (strike.right ? -1 : 1), s.height / 800);
    c.translate(strike.inset, 0);
    c.drawCircle(
      const Offset(67, 96),
      170,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(67, 96),
          170,
          [
            const Color(0xffe6eaff).withValues(alpha: flash * .62),
            const Color(0xffb2a2ff).withValues(alpha: flash * .29),
            const Color(0x00998bff),
          ],
          const [0, .46, 1],
        ),
    );
    if (age < .27) {
      final intensity = rise * ((.27 - age) / .16).clamp(0.0, 1.0);
      c.scale(1, strike.length);
      final ink = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final (width, color, alpha) in const [
        (13.0, Color(0xffaa9aff), .20),
        (6.0, Color(0xffbecaff), .44),
        (2.5, Color(0xfff9faff), 1.0),
      ]) {
        ink
          ..color = color.withValues(alpha: intensity * alpha)
          ..strokeWidth = width;
        c.drawPath(_bolt, ink);
        c.drawPath(_forks, ink..strokeWidth = width * .48);
      }
    }
    c.restore();
  }
}
