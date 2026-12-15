part of 'fortune_note_sheet.dart';

class _CalendarBubble extends CustomPainter {
  const _CalendarBubble({required this.tailOnLeft, required this.fill});

  static const tailHeight = 8.0;
  final bool tailOnLeft;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 1.0;
    final width = size.width - 2 * inset;
    final bodyHeight = size.height - 2 * inset - tailHeight;
    if (width <= 0 || bodyHeight <= 0) return;

    final right = inset + width;
    final bottom = inset + bodyHeight;
    final tailOffset = math.min(12.0, width / 3);
    final tailOutside = inset + tailOffset;
    final tailInside = tailOutside + math.min(9.0, width / 3);
    final radius = math.min(7.0, math.min(tailOffset, bodyHeight / 2));
    final bubble = Path()
      ..moveTo(inset + radius, inset)
      ..lineTo(right - radius, inset)
      ..quadraticBezierTo(right, inset, right, inset + radius)
      ..lineTo(right, bottom - radius)
      ..quadraticBezierTo(right, bottom, right - radius, bottom)
      ..lineTo(tailInside, bottom)
      ..lineTo(tailOutside, bottom + tailHeight)
      ..lineTo(tailOutside, bottom)
      ..lineTo(inset + radius, bottom)
      ..quadraticBezierTo(inset, bottom, inset, bottom - radius)
      ..lineTo(inset, inset + radius)
      ..quadraticBezierTo(inset, inset, inset + radius, inset)
      ..close();
    canvas.save();
    if (!tailOnLeft) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawPath(bubble, Paint()..color = fill);
    canvas.drawPath(
      bubble,
      Paint()
        ..color = const Color(0xff494d4d)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CalendarBubble old) =>
      old.tailOnLeft != tailOnLeft || old.fill != fill;
}

enum _AssistantPose { waving, floating, swaying, listening }

enum _AssistantFace { smiling, winking, laughing, curious }

typedef _AssistantVariant = ({
  _AssistantPose pose,
  _AssistantFace face,
  bool mirrored,
  FortuneNoteTopic topic,
});

_AssistantVariant _assistantVariant(DateTime date, FortuneNoteTopic topic) {
  final ordinal = fortuneDayOrdinal(date) + topic.index;
  return (
    pose: _AssistantPose.values[ordinal % _AssistantPose.values.length],
    face: _AssistantFace.values[ordinal % _AssistantFace.values.length],
    mirrored: (ordinal ~/ _AssistantPose.values.length).isOdd,
    topic: topic,
  );
}

class _CalendarAssistant extends CustomPainter {
  const _CalendarAssistant({required this.variant});

  final _AssistantVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    const frame = Rect.fromLTRB(7, 14, 143, 124);
    final scale = math.min(
      size.width / frame.width,
      size.height / frame.height,
    );
    if (scale <= 0) return;

    final line = Paint()
      ..color = const Color(0xff394456)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint();

    void drawHeadset(Path path, List<Color> colors) {
      canvas.drawPath(
        path,
        fill
          ..color = Colors.white
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ).createShader(path.getBounds()),
      );
      fill.shader = null;
      canvas.drawPath(path, line);
    }

    final (tilt, lift, waveX, waveY) = switch (variant.pose) {
      _AssistantPose.waving => (-.08, 0.0, 22.0, -22.0),
      _AssistantPose.floating => (.035, -9.0, 8.0, -5.0),
      _AssistantPose.swaying => (.14, -2.0, 17.0, -9.0),
      _AssistantPose.listening => (-.13, 0.0, 17.0, -14.0),
    };
    canvas.save();
    canvas.translate(
      (size.width - frame.width * scale) / 2,
      (size.height - frame.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-frame.left, -frame.top);

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(75, 122),
        width: 85 - lift.abs() * 2,
        height: 8,
      ),
      fill..color = const Color(0xff566474).withValues(alpha: .13),
    );

    canvas.save();
    canvas.translate(75, 70 + lift);
    canvas.rotate(tilt);
    if (variant.mirrored) canvas.scale(-1, 1);
    canvas.translate(-75, -70);

    final body = Path()
      ..moveTo(34, 47)
      ..cubicTo(42, 36, 58, 31, 74, 31)
      ..cubicTo(99, 29, 112, 38, 124, 61)
      ..cubicTo(136, 82, 126, 97, 112, 103)
      ..cubicTo(
        120 + waveX,
        106 + waveY,
        124 + waveX,
        94 + waveY,
        117 + waveX,
        99 + waveY,
      )
      ..cubicTo(118 + waveX, 109 + waveY, 120, 120, 102, 116)
      ..cubicTo(97, 116, 94, 110, 91, 113)
      ..cubicTo(87, 124, 76, 123, 71, 115)
      ..cubicTo(65, 123, 54, 122, 52, 113)
      ..cubicTo(39, 121, 32, 114, 37, 105)
      ..cubicTo(18, 100, 15, 87, 18, 73)
      ..cubicTo(20, 60, 25, 53, 34, 47)
      ..close();
    canvas.drawPath(body, fill..color = const Color(0xfffffaef));
    canvas.drawPath(body, line);

    final arch = Path()
      ..moveTo(25, 55)
      ..cubicTo(32, 30, 50, 19, 73, 19)
      ..cubicTo(96, 18, 115, 30, 124, 55)
      ..lineTo(115, 58)
      ..cubicTo(109, 37, 95, 28, 74, 29)
      ..cubicTo(55, 29, 40, 39, 34, 58)
      ..close();
    const headset = [Color(0xffd4e5f0), Color(0xff9ab6cc), Color(0xff829bb9)];
    drawHeadset(arch, headset);
    final light = Paint()
      ..color = const Color(0xffeffdff)
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(48, 31)
        ..cubicTo(61, 21, 86, 22, 97, 30)
        ..moveTo(104, 34)
        ..lineTo(109, 38),
      light,
    );

    for (final (x, y, width, angle) in [
      (28.0, 61.0, 21.0, .29),
      (120.0, 61.5, 26.0, -.26),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      drawHeadset(
        Path()..addOval(
          Rect.fromCenter(center: Offset.zero, width: width, height: 31),
        ),
        headset,
      );
      final ear = Rect.fromCenter(
        center: const Offset(.25, .5),
        width: width - 7,
        height: 23,
      );
      canvas.drawOval(ear, fill..color = const Color(0xff688fac));
      canvas.drawOval(ear.deflate(.8), light..strokeWidth = 1.05);
      final star = Path()
        ..moveTo(0, -6)
        ..quadraticBezierTo(1, -1, 5, 0)
        ..quadraticBezierTo(1, 1, 0, 6)
        ..quadraticBezierTo(-1, 1, -5, 0)
        ..quadraticBezierTo(-1, -1, 0, -6)
        ..close();
      canvas.drawPath(star, fill..color = const Color(0xfff2fdff));
      canvas.restore();
    }

    final face = variant.face;
    const faceInk = Color(0xff253447);
    for (final (index, x) in [58.0, 91.0].indexed) {
      final closed =
          face == _AssistantFace.laughing ||
          (face == _AssistantFace.winking && index == 1);
      if (closed) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 5, 79)
            ..quadraticBezierTo(x, 71, x + 5, 78),
          line..color = faceInk,
        );
      } else {
        final eye = Rect.fromCenter(
          center: Offset(x, index == 1 ? 77.5 : 77),
          width: 9.2,
          height: 12,
        );
        canvas.drawOval(eye, fill..color = faceInk);
        canvas.drawCircle(
          eye.center.translate(-1.35, -2.1),
          1.9,
          fill..color = const Color(0xfffbfaff),
        );
        canvas.drawCircle(eye.center.translate(1.4, 2.3), .75, fill);
      }
    }
    for (final x in [48.0, 102.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 86), width: 11, height: 4.8),
        fill..color = const Color(0xffd5a6a7).withValues(alpha: .70),
      );
    }

    final mouth = switch (face) {
      _AssistantFace.curious =>
        Path()..addOval(const Rect.fromLTWH(72.5, 85, 5, 6)),
      _AssistantFace.laughing =>
        Path()
          ..moveTo(70, 85)
          ..quadraticBezierTo(75, 88, 81, 84.5)
          ..quadraticBezierTo(76, 96, 70, 85)
          ..close(),
      _ =>
        Path()
          ..moveTo(70, 85)
          ..quadraticBezierTo(75, 91, 80, 85),
    };
    if (face == _AssistantFace.laughing) {
      canvas.drawPath(mouth, fill..color = const Color(0xffd0adb4));
    }
    canvas.drawPath(
      mouth,
      line
        ..color = faceInk
        ..strokeWidth = 2.25,
    );

    final gesture = Paint()
      ..color = const Color(0xff667b94)
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final marks = switch (variant.pose) {
      _AssistantPose.waving =>
        Path()
          ..moveTo(132, 66)
          ..lineTo(137, 62)
          ..moveTo(137, 72)
          ..lineTo(143, 70),
      _AssistantPose.floating =>
        Path()
          ..addOval(const Rect.fromLTWH(13, 29, 4, 4))
          ..addOval(const Rect.fromLTWH(21, 23, 2.5, 2.5)),
      _AssistantPose.swaying =>
        Path()
          ..moveTo(11, 49)
          ..quadraticBezierTo(9, 54, 11, 60)
          ..moveTo(137, 53)
          ..quadraticBezierTo(140, 59, 138, 64),
      _AssistantPose.listening =>
        Path()
          ..moveTo(126, 26)
          ..lineTo(126, 19)
          ..lineTo(132, 17)
          ..lineTo(132, 23)
          ..addOval(const Rect.fromLTWH(122, 25, 4, 3))
          ..addOval(const Rect.fromLTWH(128, 22, 4, 3)),
    };
    canvas.drawPath(marks, gesture);
    canvas.restore();
    _drawProp(canvas);
    canvas.restore();
  }

  void _drawProp(Canvas canvas) {
    final ink = Paint()
      ..color = const Color(0xff645c60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint();
    switch (variant.topic) {
      case FortuneNoteTopic.daily:
        break;
      case FortuneNoteTopic.outfit:
        canvas.save();
        canvas.translate(121, 103);
        canvas.rotate(.23);
        final green = RRect.fromLTRBR(
          -10,
          -9,
          3,
          9,
          const Radius.circular(2.5),
        );
        final pearl = RRect.fromLTRBR(
          0,
          -7,
          12,
          11,
          const Radius.circular(2.5),
        );
        canvas.drawRRect(green, fill..color = const Color(0xffb6c8a7));
        canvas.drawRRect(green, ink);
        canvas.drawRRect(pearl, fill..color = const Color(0xfff7ebd9));
        canvas.drawRRect(pearl, ink);
        canvas.restore();
      case FortuneNoteTopic.wealth:
        const center = Offset(121, 103);
        canvas.drawCircle(center, 11.5, fill..color = const Color(0xffe4c27f));
        canvas.drawCircle(center, 11.5, ink);
        canvas.drawCircle(center, 8, ink);
        final hole = Rect.fromCenter(center: center, width: 5, height: 5);
        canvas.drawRect(hole, fill..color = const Color(0xfffbf1d5));
        canvas.drawRect(hole, ink);
      case FortuneNoteTopic.romance:
        final heart = Path()
          ..moveTo(120, 110)
          ..cubicTo(115, 106, 108, 103, 109, 97)
          ..cubicTo(110, 91, 118, 91, 121, 97)
          ..cubicTo(125, 90, 133, 92, 133, 98)
          ..cubicTo(133, 104, 126, 108, 120, 110)
          ..close();
        canvas.drawPath(heart, fill..color = const Color(0xffe8a8b4));
        canvas.drawPath(heart, ink);
    }
  }

  @override
  bool shouldRepaint(_CalendarAssistant old) => old.variant != variant;
}
