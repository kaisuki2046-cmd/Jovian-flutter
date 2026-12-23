import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

// Figma's 658 x 302 reference uses a clear fill and no strokes. Scale the
// 33px refraction radius with the short side, even for circular thumbs.
const _refraction = 33 / 302;

void paintLiquidGlass(
  Canvas canvas,
  Rect box,
  Path silhouette, {
  required bool dark,
  Color? tint,
  double lift = 0,
  double tilt = 0,
  double opacity = 1,
}) {
  if (box.isEmpty || opacity <= 0) return;
  const effect = .15;
  const specular = .80;
  final level = lift.clamp(0.0, 1.0);
  final strength = effect * opacity;
  final accent =
      tint ?? (dark ? const Color(0xffd9edff) : const Color(0xff546d86));
  // Project the capsule onto the -45 degree lighting axis. A single wash
  // keeps the centre clear and avoids a seam between bevel and face.
  final reach =
      (box.longestSide - box.shortestSide) / 4 + box.shortestSide * .35355339;
  final diagonal = Offset(reach, reach);
  final center = box.center.translate(tilt * level * reach * .14, 0);
  canvas.drawPath(
    silhouette,
    Paint()
      ..shader = ui.Gradient.linear(
        center - diagonal,
        center + diagonal,
        [
          Colors.white.withValues(alpha: strength * specular * (1 + level)),
          accent.withValues(alpha: strength * (dark ? .83 : .70)),
          accent.withValues(alpha: strength * (dark ? .55 : .40)),
          accent.withValues(alpha: strength * (dark ? .95 : 1)),
          Colors.white.withValues(alpha: strength * specular),
        ],
        const [0, .23, .51, .82, 1],
      ),
  );
}

Path liquidCapsule(Rect rect) => Path()
  ..addRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2)),
  );

/// Sample the whole lens once so text and artwork never cross a second rim.
class LiquidRefraction extends StatelessWidget {
  const LiquidRefraction({super.key, required this.amount});
  final double amount;

  @override
  Widget build(BuildContext context) {
    if (amount < .005) return const SizedBox.expand();
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, bounds) {
          final size = bounds.biggest;
          final scale = 1 + _refraction * amount;
          final c = size.center(Offset.zero);
          final transform = Matrix4.identity()
            ..translateByDouble(c.dx, c.dy, 0, 1)
            ..scaleByDouble(scale, scale, 1, 1)
            ..translateByDouble(-c.dx, -c.dy, 0, 1);
          return ClipRRect(
            borderRadius: BorderRadius.circular(size.shortestSide / 2),
            child: BackdropFilter(
              filter: ui.ImageFilter.matrix(
                transform.storage,
                filterQuality: FilterQuality.low,
              ),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }
}

/// Track movement for highlights without changing the glass material.
class GlassMotion extends StatefulWidget {
  const GlassMotion({
    super.key,
    required this.position,
    required this.builder,
    this.duration = const Duration(milliseconds: 96),
  });

  final Object position;
  final Widget Function(BuildContext, double) builder;
  final Duration duration;

  @override
  State<GlassMotion> createState() => _GlassMotionState();
}

class _GlassMotionState extends State<GlassMotion>
    with SingleTickerProviderStateMixin {
  late final _decay = AnimationController(vsync: this, value: 1);
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    if (_reduced) _decay.value = 1;
  }

  @override
  void didUpdateWidget(GlassMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reduced && oldWidget.position != widget.position) {
      _decay.duration = widget.duration;
      _decay.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _decay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _decay,
    builder: (context, _) =>
        widget.builder(context, 1 - Curves.easeInCubic.transform(_decay.value)),
  );
}

/// Keep the glass beneath the labels, even while the thumb moves.
class LiquidSegments extends StatelessWidget {
  const LiquidSegments({
    super.key,
    required this.position,
    required this.count,
    required this.thumbKey,
    required this.child,
    this.thumbDecoration,
    this.restingColor = Colors.transparent,
    this.tint,
    this.focused = false,
  });
  final double position;
  final int count;
  final Key thumbKey;
  final Widget child;
  final Decoration? thumbDecoration;
  final Color restingColor;
  final Color? tint;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final p = position.clamp(0.0, count - 1.0);
    final alignment = AlignmentDirectional(2 * p / (count - 1) - 1, 0);
    return GlassMotion(
      position: p,
      builder: (context, lift) {
        Widget place(Widget surface) => Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: alignment,
              child: FractionallySizedBox(
                widthFactor: (1 + .035 * lift) / count,
                heightFactor: 1,
                child: surface,
              ),
            ),
          ),
        );
        return Stack(
          fit: StackFit.passthrough,
          children: [
            if (thumbDecoration case final decoration?)
              place(DecoratedBox(key: thumbKey, decoration: decoration))
            else
              place(
                // The track already blurs its backdrop. A second moving sample
                // can pick up a grey seam between adjacent button layers.
                CustomPaint(
                  key: thumbKey,
                  painter: _LiquidPainter(
                    dark,
                    tint,
                    lift,
                    alignment.start,
                    focused,
                    restingColor,
                  ),
                ),
              ),
            child,
          ],
        );
      },
    );
  }
}

class _LiquidPainter extends CustomPainter {
  const _LiquidPainter(
    this.dark,
    this.tint,
    this.lift,
    this.tilt,
    this.focused,
    this.restingColor,
  );
  final Color restingColor;
  final bool dark, focused;
  final Color? tint;
  final double lift, tilt;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final path = liquidCapsule(box);
    final fill = focused
        ? (tint ?? Colors.blue).withValues(alpha: .32)
        : restingColor.withValues(alpha: restingColor.a * (.55 - .30 * lift));
    canvas.drawPath(path, Paint()..color = fill);
    paintLiquidGlass(
      canvas,
      box,
      path,
      dark: dark,
      tint: tint,
      lift: lift,
      tilt: tilt,
    );
  }

  @override
  bool shouldRepaint(_LiquidPainter old) =>
      old.dark != dark ||
      old.tint != tint ||
      old.lift != lift ||
      old.tilt != tilt ||
      old.restingColor != restingColor ||
      old.focused != focused;
}

/// Use the TabBar's own animation for taps, page swipes and keyboard input.
class SlidingTabs extends StatelessWidget {
  const SlidingTabs({super.key, required this.builder});
  final TabBar Function(bool moving) builder;

  @override
  Widget build(BuildContext context) => builder(true);
}

/// TabBar supplies the continuously interpolated rectangle itself.
class LiquidIndicator extends Decoration {
  const LiquidIndicator(this.dark);
  final bool dark;
  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _Indicator(dark);
}

class _Indicator extends BoxPainter {
  _Indicator(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = (offset & configuration.size!).deflate(1);
    paintLiquidGlass(canvas, rect, liquidCapsule(rect), dark: dark);
  }
}
