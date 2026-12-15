import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// All mobile lenses use the same light, fixed above and to the left of
/// the screen. Only the angle of the bevel changes during a gesture.
void paintLiquidGlass(
  Canvas canvas,
  Rect box,
  Path silhouette, {
  required bool dark,
  Color? tint,
  double lift = 0,
  double tilt = 0,
  bool shadow = true,
}) {
  if (box.isEmpty) return;
  final h = box.shortestSide;
  final unit = (h / 44).clamp(.55, 1.45);
  final level = lift.clamp(0.0, 1.0);
  final ink = dark ? const Color(0xff07090c) : const Color(0xff465463);
  final accent =
      tint ?? (dark ? const Color(0xffc3d5e2) : const Color(0xff8598a7));
  Color white(double alpha) => Colors.white.withValues(alpha: alpha);
  Color shade(double alpha) => ink.withValues(alpha: alpha);
  if (shadow) {
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.inflate(22 * unit))
        ..addPath(silhouette, Offset.zero),
    );
    canvas.drawPath(
      silhouette.shift(Offset(0, unit * (2 + level * 1.4))),
      Paint()
        ..color = shade((dark ? .35 : .16) + .08 * level)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          unit * (3.2 + level * 1.6),
        ),
    );
    canvas.restore();
  }
  canvas.save();
  canvas.clipPath(silhouette);
  final light = Alignment(-.65 + .24 * tilt, -1);
  final edge = Color.lerp(ink, accent, dark ? .50 : .42)!;
  final clear = dark ? const Color(0xff344049) : Colors.white;
  // A clear core transmits the track colour. The meniscus picks up the
  // reflected environment, with short highlights separated by quiet areas.
  canvas.drawPath(
    silhouette,
    Paint()
      ..shader = LinearGradient(
        begin: light,
        end: Alignment(.45, .98),
        stops: const [0, .30, .64, 1],
        colors: [
          white(dark ? .20 : .66),
          clear.withValues(alpha: (dark ? .26 : .40) * (1 - level * .67)),
          Color.lerp(
            clear,
            accent,
            dark ? .36 : .23,
          )!.withValues(alpha: (dark ? .23 : .22) * (1 - level * .54)),
          white(dark ? .09 : .57),
        ],
      ).createShader(box),
  );
  final angle = -.22 + .15 * tilt;
  final reflected = SweepGradient(
    transform: GradientRotation(angle),
    stops: const [0, .10, .17, .28, .38, .50, .57, .66, .78, .86, .94, 1],
    colors: [
      edge.withValues(alpha: .28),
      white(.22),
      white(.93),
      white(.30),
      shade(.23),
      edge.withValues(alpha: .36),
      white(.52),
      white(.98),
      white(.56),
      shade(.09),
      accent.withValues(alpha: .27),
      edge.withValues(alpha: .28),
    ],
  ).createShader(box);
  // The inner reflection softens towards the centre, never over the label.
  canvas.drawPath(
    silhouette,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * (5.0 + 2.8 * level)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        unit * (1.35 + level * .65),
      )
      ..shader = reflected,
  );
  final rim = SweepGradient(
    transform: GradientRotation(angle),
    stops: const [
      0,
      .068,
      .145,
      .21,
      .29,
      .45,
      .53,
      .61,
      .70,
      .80,
      .88,
      .97,
      1,
    ],
    colors: [
      edge.withValues(alpha: .56),
      shade(.22),
      white(.95),
      white(.82),
      edge.withValues(alpha: .38),
      shade(.16),
      const Color(0x8a93c6dc),
      white(.96),
      white(1),
      white(.60),
      edge.withValues(alpha: .45),
      shade(.24),
      edge.withValues(alpha: .56),
    ],
  ).createShader(box);
  canvas.drawPath(
    silhouette,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (2.0 + level * .85) * unit
      ..shader = rim,
  );
  canvas.restore();
}

Path liquidCapsule(Rect rect) => Path()
  ..addRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2)),
  );

/// Magnify only the curved outer band of content crossing the moving lens.
/// The filter is centred in the local coordinate system of the clip.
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
          final scale = 1 + .13 * amount;
          final c = size.center(Offset.zero);
          final transform = Matrix4.identity()
            ..translateByDouble(c.dx, c.dy, 0, 1)
            ..scaleByDouble(scale, scale, 1, 1)
            ..translateByDouble(-c.dx, -c.dy, 0, 1);
          return ClipPath(
            clipper: const _BevelClip(),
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

class _BevelClip extends CustomClipper<Path> {
  const _BevelClip();
  @override
  Path getClip(Size size) {
    final box = Offset.zero & size;
    return liquidCapsule(box.deflate(1))
      ..fillType = PathFillType.evenOdd
      ..addPath(
        liquidCapsule(box.deflate(size.shortestSide * .14)),
        Offset.zero,
      );
  }

  @override
  bool shouldReclip(_BevelClip old) => false;
}

/// Drive the effect from actual changes of position. A stationary contact,
/// including a pause between two destinations, returns to the normal fill.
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

/// The stationary decoration belongs to each feature. Only moving controls
/// share a lens. Keep the labels mounted through the entire gesture.
class LiquidSegments extends StatelessWidget {
  const LiquidSegments({
    super.key,
    required this.position,
    required this.count,
    required this.thumbKey,
    required this.child,
    required this.resting,
    this.tint,
    this.focused = false,
  });
  final double position;
  final int count;
  final Key thumbKey;
  final Widget child;
  final BoxDecoration resting;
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
                widthFactor: (1 + .095 * lift) / count,
                heightFactor: 1,
                child: surface,
              ),
            ),
          ),
        );
        return Stack(
          fit: StackFit.passthrough,
          children: [
            place(
              Stack(
                key: thumbKey,
                fit: StackFit.expand,
                children: [
                  if (lift < 1)
                    Opacity(
                      opacity: 1 - lift,
                      child: DecoratedBox(decoration: resting),
                    ),
                  if (lift > 0)
                    Opacity(
                      opacity: lift,
                      child: CustomPaint(
                        painter: _LiquidPainter(
                          dark,
                          tint,
                          lift,
                          alignment.start,
                          focused,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            child,
            if (lift > .005) place(LiquidRefraction(amount: lift)),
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
  );
  final bool dark, focused;
  final Color? tint;
  final double lift, tilt;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final path = liquidCapsule(box);
    paintLiquidGlass(
      canvas,
      box,
      path,
      dark: dark,
      tint: tint,
      lift: lift,
      tilt: tilt,
    );
    if (focused)
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = (tint ?? Colors.blue).withValues(alpha: .62),
      );
  }

  @override
  bool shouldRepaint(_LiquidPainter old) =>
      old.dark != dark ||
      old.tint != tint ||
      old.lift != lift ||
      old.tilt != tilt ||
      old.focused != focused;
}

/// Use the TabBar's own animation for taps, page swipes and keyboard input.
class SlidingTabs extends StatelessWidget {
  const SlidingTabs({super.key, required this.builder});
  final TabBar Function(bool moving) builder;

  @override
  Widget build(BuildContext context) {
    final position = DefaultTabController.of(context).animation!;
    return AnimatedBuilder(
      animation: position,
      builder: (context, _) => GlassMotion(
        position: position.value,
        builder: (context, lift) => builder(lift > 0),
      ),
    );
  }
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
