import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../ui/interface_language.dart';
import 'tarot_deck.dart';

/// A fixed landing rectangle per draw. The card never changes slots when the
/// deck rotates or a network response arrives during the flight.
class TarotTable extends StatelessWidget {
  const TarotTable({
    super.key,
    required this.deck,
    required this.targets,
    required this.positions,
    required this.occupied,
    required this.reducedMotion,
  });

  final Widget Function(Size size) deck;
  final List<GlobalKey> targets;
  final List<String> positions;
  final int occupied;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;
      final sideBySide = h < 365 && w > h;
      final width = sideBySide
          ? math.min(w * .17, (h / 3 - 12).clamp(4.0, 65.0) * tarotAspectRatio)
          : math.min(w * .145, h * .089);
      final dockHeight = width / tarotAspectRatio;
      final dockWidth = sideBySide ? math.min(w * .28, 118.0) : w * .84;
      final bottom = sideBySide ? 0.0 : (h * .115).clamp(0.0, 94.0);
      final field = sideBySide
          ? Size(w - dockWidth, h)
          : Size(w, h - dockHeight - bottom);
      final diameter = math.min(
        field.width - math.min(field.width * .052, 20.0),
        field.height,
      );
      final top = (field.height - diameter) * .5;
      return Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: bottom,
            right: sideBySide ? 0 : (w - dockWidth) * .5,
            width: dockWidth,
            height: sideBySide ? h : dockHeight,
            child: Semantics(
              container: true,
              liveRegion: true,
              label: context
                  .uiLabel('已选 {count} / 3 张')
                  .replaceFirst('{count}', occupied.toString()),
              explicitChildNodes: true,
              child: Flex(
                key: const ValueKey('tarot-selection-docks'),
                direction: sideBySide ? Axis.vertical : Axis.horizontal,
                children: [
                  for (final (index, label) in positions.indexed)
                    Expanded(
                      child: _CardPlace(
                        position: label,
                        target: targets[index],
                        width: width,
                        active: occupied == index,
                        filled: occupied > index,
                        reducedMotion: reducedMotion,
                        index: index,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: field.width,
            height: field.height,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: top,
                  left: (field.width - diameter) * .5,
                  child: SizedBox.square(
                    dimension: diameter,
                    child: RepaintBoundary(child: deck(Size.square(diameter))),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _CardPlace extends StatelessWidget {
  const _CardPlace({
    required this.position,
    required this.target,
    required this.width,
    required this.active,
    required this.filled,
    required this.reducedMotion,
    required this.index,
  });
  final String position;
  final GlobalKey target;
  final double width;
  final bool active, filled, reducedMotion;
  final int index;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final caption = context.uiLabel(position);
    return Center(
      child: Tooltip(
        message: caption,
        triggerMode: TooltipTriggerMode.longPress,
        excludeFromSemantics: true,
        preferBelow: false,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: dark ? const Color(0xff403850) : const Color(0xfff8efff),
          border: Border.all(
            color: dark ? const Color(0xff756880) : const Color(0xffd3c6dd),
          ),
        ),
        textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: dark ? const Color(0xfff1e7fa) : const Color(0xff473757),
        ),
        verticalOffset: width / tarotAspectRatio / 2 + 8,
        waitDuration: const Duration(milliseconds: 480),
        showDuration: const Duration(milliseconds: 1100),
        child: SizedBox(
          key: target,
          width: width,
          height: width / tarotAspectRatio,
          child: Semantics(
            container: true,
            excludeSemantics: true,
            label: context
                .uiLabel(filled ? '{position}已选牌' : '{position}空白卡位')
                .replaceFirst('{position}', caption),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: filled ? 1 : 0),
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 210),
              child: filled
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(width * .032),
                      child: const TarotBackArt(),
                    )
                  : null,
              builder: (context, t, child) => CustomPaint(
                painter: _LandingPlace(index, dark, active, filled, t),
                child: child == null
                    ? null
                    : Transform.scale(
                        scale: 1 - .035 * math.sin(math.pi * t),
                        child: child,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void _spark(Canvas canvas, Offset center, double size, Color color) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(size * .77, size);
  final ray = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.13, -.15, 1, 0)
    ..quadraticBezierTo(.13, .15, 0, 1)
    ..quadraticBezierTo(-.13, .15, -1, 0)
    ..quadraticBezierTo(-.13, -.15, 0, -1)
    ..close();
  canvas.drawPath(ray, Paint()..color = color);
  canvas.restore();
}

// Draw each role directly into the empty paper. The existing position labels
// remain available on long press and to assistive technologies.
void _roleMark(Canvas c, Offset center, double w, int index, Color metal) {
  c.save();
  c.translate(center.dx, center.dy);
  c.scale(w / 60);
  final ink = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 1.35
    ..color = metal;
  final wash = Paint()..color = metal.withValues(alpha: .16);
  switch (index) {
    case 0: // A sun just above the horizon.
      final rise = Path()
        ..moveTo(-7, 3)
        ..arcToPoint(const Offset(7, 3), radius: const Radius.circular(7));
      c.drawPath(rise, wash);
      c.drawPath(rise, ink);
      for (int i = -2; i <= 2; i++) {
        final n = Offset.fromDirection(i * math.pi / 5 - math.pi / 2);
        final origin = const Offset(0, 3);
        c.drawLine(origin + n * 10, origin + n * (i == 0 ? 14 : 12.2), ink);
      }
      c.drawLine(const Offset(-12, 3), const Offset(12, 3), ink);
      c.drawLine(const Offset(-7, 6.5), const Offset(7, 6.5), ink);
      c.drawLine(const Offset(-2.5, 10), const Offset(2.5, 10), ink);
    case 1: // Two intersecting bodies with a point of contact.
      c.rotate(-.52);
      for (final d in [-1.0, 1.0]) {
        final p = Offset(5.25 * d, 0);
        c.drawCircle(p, 8.2, ink);
        if (d > 0) c.drawCircle(p, 8.2, wash);
      }
      c.rotate(.52);
      _spark(c, Offset.zero, 3.65, metal);
      _spark(c, const Offset(-8, -10), 2.1, metal);
      _spark(c, const Offset(8, 10), 2.1, metal);
    default: // A shooting star and two curved trails.
      c.drawPath(
        Path()
          ..moveTo(-12, 8)
          ..quadraticBezierTo(-7, -2, 1, -4),
        ink,
      );
      c.drawPath(
        Path()
          ..moveTo(-7, 10)
          ..quadraticBezierTo(-4, 2, 3, .4),
        ink,
      );
      _spark(c, const Offset(6.7, -6), 7.9, metal);
      _spark(c, const Offset(7.5, 7.4), 2.7, metal);
      c.drawCircle(const Offset(-8, -7), 1.2, Paint()..color = metal);
  }
  c.restore();
}

class TarotProgressStars extends StatelessWidget {
  const TarotProgressStars({
    super.key,
    required this.occupied,
    required this.reducedMotion,
  });
  final int occupied;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 32,
      width: 100,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: occupied.toDouble()),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        builder: (_, step, _) =>
            CustomPaint(painter: _ProgressStars(step, dark)),
      ),
    );
  }
}

class _ProgressStars extends CustomPainter {
  const _ProgressStars(this.step, this.dark);
  final double step;
  final bool dark;
  @override
  void paint(Canvas c, Size size) {
    final ink = dark ? const Color(0xffd6bc95) : const Color(0xff9e754b);
    final center = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final t = (step - i).clamp(0.0, 1.0);
      final current = (1 - (step - i).abs()).clamp(0.0, 1.0);
      final pos = center + Offset((i - 1) * 20, 0);
      final amount = math.max(t, current * .76);
      _spark(
        c,
        pos,
        3.8 + current * 3 + t,
        ink.withValues(alpha: .44 + amount * .56),
      );
      if (t > 0)
        c.drawCircle(pos + const Offset(0, 9), t * 1.25, Paint()..color = ink);
    }
  }

  @override
  bool shouldRepaint(_ProgressStars old) =>
      old.step != step || old.dark != dark;
}

class _LandingPlace extends CustomPainter {
  const _LandingPlace(
    this.index,
    this.dark,
    this.active,
    this.filled,
    this.progress,
  );
  final int index;
  final bool dark, active, filled;
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.center(Offset.zero);
    final w = size.width;
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(filled ? w * .032 : w * .09),
    );
    final metal = active || filled
        ? dark
              ? const Color(0xffdeb989)
              : const Color(0xffa47332)
        : dark
        ? const Color(0xffada7bd)
        : const Color(0xff8d7b99);
    final ink = Paint()..color = metal;
    if (filled) {
      canvas.drawShadow(
        Path()..addRRect(frame),
        const Color(0x80513820),
        4,
        true,
      );
      canvas.drawRRect(frame.inflate(.35), ink);
      final t = progress;
      if (t > 0 && t < 1) {
        for (int i = 0; i < 10; i++) {
          final a = i * math.pi / 5;
          final pos =
              mid +
              Offset(
                math.cos(a) * (w * .54 + t * 11),
                math.sin(a) * (size.height * .53 + t * 10),
              );
          _spark(canvas, pos, (1 - t) * (i.isEven ? 4.4 : 3.1), metal);
        }
      }
      return;
    }
    final pale = dark ? const Color(0xff2d263e) : const Color(0xffede7fa);
    // A landing place should stay visibly empty, even when it is next.
    canvas.drawRRect(
      frame,
      Paint()..color = pale.withValues(alpha: dark ? .44 : .35),
    );
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..color = metal.withValues(alpha: active ? .68 : .58);
    canvas.drawRRect(frame, rim);
    if (active) {
      final bracket = Path()
        ..moveTo(0, w * .23)
        ..lineTo(0, w * .09)
        ..quadraticBezierTo(0, 0, w * .09, 0)
        ..lineTo(w * .23, 0);
      rim
        ..strokeCap = StrokeCap.round
        ..color = metal
        ..strokeWidth = 1.55;
      for (final x in [1.0, -1.0]) {
        for (final y in [1.0, -1.0]) {
          canvas.save();
          canvas.translate(x > 0 ? 0 : w, y > 0 ? 0 : size.height);
          canvas.scale(x, y);
          canvas.drawPath(bracket, rim);
          canvas.restore();
        }
      }
    }
    _roleMark(canvas, mid, w, index, metal.withValues(alpha: active ? 1 : .87));
  }

  @override
  bool shouldRepaint(_LandingPlace old) =>
      index != old.index ||
      active != old.active ||
      filled != old.filled ||
      dark != old.dark ||
      progress != old.progress;
}
