import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'tarot_daylight.dart';
import 'tarot_deck.dart';

void _spark(Canvas c, Offset at, double r, Color color) {
  final x = at.dx, y = at.dy, w = .78 * r;
  final path = Path()
    ..moveTo(x, y - r)
    ..quadraticBezierTo(x + .12 * w, y - .12 * r, x + w, y)
    ..quadraticBezierTo(x + .12 * w, y + .12 * r, x, y + r)
    ..quadraticBezierTo(x - .12 * w, y + .12 * r, x - w, y)
    ..quadraticBezierTo(x - .12 * w, y - .12 * r, x, y - r)
    ..close();
  c.drawPath(path, Paint()..color = color);
}

void paintOrbitBase(Canvas canvas, Offset center, double diameter, bool dark) {
  if (diameter <= 0) return;
  final radius = diameter * .497;
  final halo = dark ? const Color(0x404c426f) : const Color(0x6afff3cd);
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..shader = ui.Gradient.radial(center, radius, [
        halo,
        halo.withValues(alpha: 0),
      ]),
  );
}

void paintOrbitDust(
  Canvas canvas,
  Offset center,
  double diameter,
  bool dark,
  double seconds,
  double energy,
) {
  if (diameter <= 0) return;
  // Fixed independent pinlights. Nothing traces or connects the card positions.
  const flecks = [
    (-.356, -.391, 1.2),
    (.414, -.314, 4.3),
    (-.428, .330, 2.9),
    (.321, .414, 0.0),
  ];
  for (final (x, y, phase) in flecks) {
    final fade = .5 + .5 * math.sin(seconds * 1.6 + phase);
    final at = center + Offset(x, y + .008 * fade) * diameter;
    final ink = dark ? const Color(0xffd6b990) : const Color(0xffac7944);
    _spark(
      canvas,
      at,
      diameter * (.006 + .006 * fade + .002 * energy),
      ink.withValues(alpha: .3 + .46 * fade),
    );
  }
}

// The next card covers about two fifths of each resting back. Project the
// engraving onto the visible part and unfold it onto the full sheet on lift.
void paintOrbitCard(
  Canvas canvas,
  Rect rect,
  ui.Image? image,
  bool dark,
  double focus,
  double seconds, {
  double exposure = 0,
}) {
  if (rect.isEmpty) return;
  final w = rect.width;
  final amount = focus.clamp(0.0, 1.0);
  final opened = Curves.easeOutCubic.transform(amount);
  final panel = RRect.fromRectAndRadius(rect, Radius.circular(w * .043));
  if (amount > 0) {
    canvas.drawRRect(
      panel.shift(Offset(0, w * .083 * amount)),
      Paint()
        ..color = (dark ? const Color(0xff04030e) : const Color(0xff33202c))
            .withValues(alpha: amount * (dark ? .74 : .37))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .072 * amount),
    );
    canvas.drawRRect(
      panel.shift(Offset(0, w * .035 * amount)),
      Paint()..color = dark ? const Color(0xff988571) : const Color(0xffb29262),
    );
  }
  final paper = dark ? const Color(0xff15120f) : TarotDaylight.paper;
  canvas.drawRRect(panel, Paint()..color = paper);
  if (image == null) return;
  final source = Rect.fromLTRB(
    tarotBackBounds.left * image.width / tarotBackSource.width,
    tarotBackBounds.top * image.height / tarotBackSource.height,
    tarotBackBounds.right * image.width / tarotBackSource.width,
    (tarotBackBounds.bottom - 1) * image.height / tarotBackSource.height,
  );
  // The orbit is circular in the print. Re-centre it on the exposed strip
  // without stretching it, including when a neighbour has moved aside.
  final reveal = math.max(opened, exposure);
  final faceWidth = rect.height * tarotAspectRatio;
  final focusX = rect.left + w * (.316 + .184 * reveal);
  final dst = Rect.fromCenter(
    center: Offset(focusX, rect.center.dy),
    width: faceWidth,
    height: rect.height,
  );
  canvas.save();
  canvas.clipRRect(panel);
  // Only the tiny overlapping backs need reduced glare.
  final ink = Paint()..filterQuality = FilterQuality.medium;
  if (dark && opened < 1) {
    ink.colorFilter = ColorFilter.mode(
      const Color(0xff100e0c).withValues(alpha: .28 * (1 - opened)),
      BlendMode.srcATop,
    );
  }
  canvas.drawImageRect(image, source, dst, ink);
  if (opened < 1) {
    canvas.drawRRect(
      panel.deflate(w * .01),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .021
        ..color = (dark ? const Color(0xffecd298) : const Color(0xff89706b))
            .withValues(alpha: (dark ? .43 : .7) * (1 - opened)),
    );
  }
  if (amount > 0) {
    final shift = (math.sin(seconds * 1.55) * .65 + .5) * w + rect.left;
    final glint = const Color(
      0xffffe7b1,
    ).withValues(alpha: amount * (dark ? .13 : .16));
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(shift - w * .46, rect.center.dy - w * .24),
          Offset(shift + w * .46, rect.center.dy + w * .24),
          [glint.withValues(alpha: 0), glint, glint.withValues(alpha: 0)],
          const [0, .5, 1],
        ),
    );
  }
  canvas.restore();
}
