import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../guide_assistant_sprite.dart';
import '../reading_background.dart';
import 'ritual_finger.dart';

/// A layer anchored to the real shell. It has no gesture handlers and
/// never generates a toss. The underlying button and sensor remain live.
class CoinCastGuide extends StatefulWidget {
  const CoinCastGuide({
    super.key,
    required this.shellHeight,
    required this.reducedMotion,
    required this.onEnd,
  });

  final double shellHeight;
  final bool reducedMotion;

  /// With no callback the guide holds its final frame until the first toss.
  final VoidCallback? onEnd;

  @override
  State<CoinCastGuide> createState() => _CoinCastGuideState();
}

class _CoinCastGuideState extends State<CoinCastGuide>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 5100);
  late final _motion = AnimationController(vsync: this, duration: _duration);
  Timer? _stillTimer;

  @override
  void initState() {
    super.initState();
    if (widget.reducedMotion) {
      if (widget.onEnd != null) _stillTimer = Timer(_duration, _finish);
    } else {
      _motion.forward().then((_) => _finish());
    }
  }

  void _finish() {
    if (mounted) widget.onEnd?.call();
  }

  @override
  void dispose() {
    _stillTimer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final night = Theme.of(context).brightness == Brightness.dark;
    final wash = ReadingBackground.baseColor(night);
    final ink = night ? const Color(0xffb9caff) : const Color(0xff455d9b);
    final tap = context.uiLabel('轻点下方的龟壳');
    final shake = context.uiLabel('也可以上下摇一摇手机');
    return IgnorePointer(
      child: Semantics(
        container: true,
        liveRegion: true,
        label: '$tap。$shake',
        excludeSemantics: true,
        child: RepaintBoundary(
          key: const ValueKey('coin-ritual-gesture'),
          child: AnimatedBuilder(
            animation: _motion,
            child: const RepaintBoundary(child: GuideAssistantStill()),
            builder: (context, assistant) {
              final still = widget.reducedMotion;
              final t = _motion.value;
              double ease(double begin, double end) =>
                  Interval(begin, end, curve: Curves.easeInOut).transform(t);
              final reveal = still || widget.onEnd == null
                  ? 1.0
                  : ease(0, .075) * (1 - ease(.9, 1));
              final phone = still ? 1.0 : ease(.36, .5);
              final tapAlpha = still ? 1.0 : 1 - ease(.36, .46);
              final press = still ? .88 : (1 - math.cos(10 * math.pi * t)) / 2;
              final rise = still ? 0.0 : math.sin(t * math.pi * 4);
              // Move the phone straight up and down, with soft starts and stops.
              final lift = still
                  ? 0.0
                  : math.sin((t - .48) * math.pi * 16) *
                        ease(.47, .55) *
                        (1 - ease(.83, .92));
              return Opacity(
                opacity: reveal,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      bottom: widget.shellHeight + 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            radius: .5,
                            colors: [
                              wash,
                              wash.withValues(alpha: .93),
                              wash.withValues(alpha: 0),
                            ],
                            stops: const [0, .6, 1],
                          ),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final compact = constraints.maxHeight < 225;
                            final bubbleHeight = compact ? 61.0 : 81.0;
                            final size = math.min(
                              constraints.maxWidth * .58,
                              math.min(
                                168.0,
                                (constraints.maxHeight - bubbleHeight) * .79,
                              ),
                            );
                            return Column(
                              children: [
                                SizedBox(
                                  height: bubbleHeight,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Transform.translate(
                                      offset: Offset(0, 8 * (1 - reveal)),
                                      child: _Speech(
                                        tap: tap,
                                        shake: shake,
                                        compact: compact,
                                        phone: phone,
                                        accent: ink,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: SizedBox(
                                    width: size * 1.64,
                                    height: size,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      clipBehavior: Clip.none,
                                      children: [
                                        Transform.translate(
                                          offset: Offset(
                                            -size * .16 * phone,
                                            -rise * 3.5,
                                          ),
                                          child: SizedBox.square(
                                            dimension: size,
                                            child: assistant,
                                          ),
                                        ),
                                        if (phone > 0)
                                          Positioned(
                                            left: size * 1.00,
                                            child: Opacity(
                                              opacity: phone,
                                              child: Transform.translate(
                                                offset: Offset(
                                                  0,
                                                  size *
                                                      (.09 * lift +
                                                          .06 * (1 - phone)),
                                                ),
                                                child: Transform.scale(
                                                  scale: .82 + .18 * phone,
                                                  child: CustomPaint(
                                                    key: const ValueKey(
                                                      'coin-guide-phone',
                                                    ),
                                                    size: Size(
                                                      size * .54,
                                                      size * .78,
                                                    ),
                                                    painter: _Phone(ink),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: compact ? 16 : 29,
                                  child: Opacity(
                                    opacity: .42 + tapAlpha * .58,
                                    child: Transform.translate(
                                      offset: Offset(0, press * 4),
                                      child: CustomPaint(
                                        size: const Size(24, 18),
                                        painter: _PointDown(ink),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    if (tapAlpha > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        height: widget.shellHeight,
                        bottom: 0,
                        child: Opacity(
                          opacity: tapAlpha,
                          child: CustomPaint(
                            key: const ValueKey('coin-guide-fingertip'),
                            painter: _TapShell(press),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Speech extends StatelessWidget {
  const _Speech({
    required this.tap,
    required this.shake,
    required this.accent,
    required this.phone,
    required this.compact,
  });
  final String tap, shake;
  final Color accent;
  final double phone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final font = TextStyle(
      fontSize: compact ? 14 : 16,
      height: 1.36,
      fontWeight: FontWeight.w500,
    );
    final fill = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xff373743)
        : const Color(0xfffffefa);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          constraints: BoxConstraints(minWidth: compact ? 198 : 226),
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 8 : 14,
          ),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(19),
            boxShadow: [
              BoxShadow(
                color: colors.shadow.withValues(alpha: .13),
                offset: const Offset(0, 6),
                blurRadius: 21,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tap,
                style: font.copyWith(
                  color: Color.lerp(
                    colors.onSurface,
                    colors.onSurfaceVariant,
                    phone,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(shake, style: font.copyWith(color: accent)),
            ],
          ),
        ),
        Positioned(
          bottom: -6,
          left: 56,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TapShell extends CustomPainter {
  const _TapShell(this.press);
  final double press;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(1.0, size.height / 73);
    canvas.save();
    canvas.translate(size.width / 2, size.height * .43);
    canvas.scale(scale);
    final highlight = Paint()
      ..color = const Color(0xffffe6a5).withValues(alpha: press)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset.zero, 13 + press * 9, highlight);
    for (var i = 0; i < 5; i++) {
      final direction = Offset.fromDirection(math.pi * (1 + i / 4));
      canvas.drawLine(direction * 25, direction * (25 + press * 7), highlight);
    }
    canvas.translate(7 * (1 - press), 11 * (1 - press));
    canvas.rotate(-.55);
    canvas.scale(1.22 - press * .15);
    paintRitualFinger(canvas, press);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TapShell old) => press != old.press;
}

class _PointDown extends CustomPainter {
  const _PointDown(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final offset in [0.0, 8.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(4, offset)
          ..lineTo(12, offset + 6)
          ..lineTo(20, offset),
        line..color = ink.withValues(alpha: offset == 0 ? .5 : 1),
      );
    }
  }

  @override
  bool shouldRepaint(_PointDown old) => ink != old.ink;
}

/// The assistant's miniature phone echoes the six lines and three coins.
class _Phone extends CustomPainter {
  const _Phone(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 90, size.height / 130);
    final motion = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (final sign in [-1.0, 1.0]) {
      final y = 65 + sign * 55;
      canvas.drawLine(
        Offset(45, y + 2 * sign),
        Offset(45, y - 5 * sign),
        motion,
      );
      for (final side in [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(45 + side * 14, y),
          Offset(45 + side * 10, y - 6 * sign),
          motion,
        );
      }
    }
    canvas.translate(45, 65);
    canvas.rotate(-.14);
    final phone = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-24, -41, 24, 41),
      const Radius.circular(8),
    );
    canvas.drawShadow(
      Path()..addRRect(phone),
      const Color(0xff30253f),
      5,
      false,
    );
    final fill = Paint()..color = const Color(0xff30334a);
    canvas.drawRRect(phone, fill);
    canvas.drawRRect(phone.deflate(2.6), fill..color = const Color(0xfffaf9fa));
    canvas.drawRRect(
      RRect.fromLTRBR(-7, -36, 7, -33, const Radius.circular(1.5)),
      fill..color = const Color(0xff30334a),
    );
    for (var i = 0; i < 6; i++) {
      final y = -27.0 + i * 2.8;
      canvas.drawRect(
        Rect.fromLTWH(-7, y, 14, 1.4),
        fill..color = const Color(0xff85858a),
      );
    }
    canvas.drawOval(
      const Rect.fromLTWH(-17, -8, 34, 21),
      fill..color = const Color(0xffd8d5ce),
    );
    for (final center in const [Offset(-7, 0), Offset(7, 0), Offset(0, 6)]) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 10, height: 6),
        fill..color = const Color(0xff996331),
      );
      canvas.drawCircle(center, 1.2, fill..color = const Color(0xffffe7be));
    }
    canvas.drawOval(
      const Rect.fromLTWH(-10, 20, 20, 12),
      fill..color = const Color(0xff85542d),
    );
    canvas.drawCircle(
      const Offset(0, 25),
      4.5,
      fill..color = const Color(0xffc79251),
    );
    canvas.drawCircle(
      const Offset(-22, 23),
      10,
      fill
        ..shader = const RadialGradient(
          center: Alignment(-.3, -.4),
          radius: .8,
          colors: [Color(0xfffcfaff), Color(0xffc4c8e6)],
        ).createShader(const Rect.fromLTWH(-32, 13, 20, 20)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Phone old) => ink != old.ink;
}
