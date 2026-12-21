import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/theme.dart' show jovianTabToolbarActionMetrics;

const synastryReportDismissDuration = Duration(milliseconds: 1200);
const synastryArchiveOpenDuration = Duration(milliseconds: 720);
const synastryArchiveCloseDuration = Duration(milliseconds: 580);
const _collapseEnd = .18;
const _arrivalTime = .78;
const _orbColors = [
  Color(0xffc58543), // Amber
  Color(0xffbe5d69), // Rose
  Color(0xffb0659c), // Orchid
  Color(0xff8466bf), // Violet
  Color(0xff5e75bd), // Indigo
  Color(0xff3f90c2), // Sky
  Color(0xff358e88), // Teal
  Color(0xff658c55), // Jade
  Color(0xffa08839), // Gold
  Color(0xffce7154), // Coral
];
final _orbRandom = math.Random();
int? _lastOrbColor;

Color nextSynastryOrbColor() {
  final previous = _lastOrbColor;
  final pick = _orbRandom.nextInt(
    previous == null ? _orbColors.length : _orbColors.length - 1,
  );
  final index = previous != null && pick >= previous ? pick + 1 : pick;
  _lastOrbColor = index;
  return _orbColors[index];
}

class SynastryArchiveCardFlight {
  const SynastryArchiveCardFlight({
    required this.bounds,
    required this.binding,
    required this.cover,
  });

  final ValueGetter<Rect> bounds;
  final Color binding;
  final Widget cover;
}

class SynastryReportDialogRoute extends RawDialogRoute<void> {
  SynastryReportDialogRoute({
    required super.pageBuilder,
    required super.barrierLabel,
    required super.barrierColor,
    required super.transitionDuration,
    required super.transitionBuilder,
    required this.flyOnClose,
    this.shrinkToCard = false,
  });

  final bool flyOnClose;
  final bool shrinkToCard;

  @override
  Duration get reverseTransitionDuration {
    if (shrinkToCard) return synastryArchiveCloseDuration;
    if (flyOnClose) return synastryReportDismissDuration;
    return super.reverseTransitionDuration;
  }

  @override
  Curve get barrierCurve => flyOnClose
      ? const Interval(.63, 1, curve: Curves.easeIn)
      : super.barrierCurve;
}

class SynastryReportTransition extends StatelessWidget {
  const SynastryReportTransition({
    super.key,
    required this.animation,
    required this.historyTarget,
    required this.orbColor,
    this.openingButton,
    this.archiveCard,
    this.fullScreen = false,
    required this.child,
  });

  final Animation<double> animation;
  final ValueGetter<Offset?>? historyTarget;
  final Color? orbColor;
  final Rect? openingButton;
  final SynastryArchiveCardFlight? archiveCard;
  final bool fullScreen;
  final Widget child;

  @override
  Widget build(BuildContext routeContext) => SafeArea(
    left: !fullScreen,
    top: !fullScreen,
    right: !fullScreen,
    bottom: !fullScreen,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        final width = fullScreen
            ? viewport.width
            : math.min(640.0, math.max(0.0, viewport.width - 16));
        final height = fullScreen
            ? viewport.height
            : viewport.width < 600
            ? math.max(0.0, viewport.height - 16)
            : math.min(790.0, math.max(0.0, viewport.height - 24));
        final panel = Rect.fromCenter(
          center: viewport.center(Offset.zero),
          width: width,
          height: height,
        );
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnimatedBuilder(
          animation: animation,
          child: SizedBox(width: width, height: height, child: child),
          builder: (context, paper) {
            if (archiveCard case final card?) {
              final safeArea = MediaQuery.paddingOf(routeContext);
              return _archiveTransition(
                context,
                card,
                panel,
                paper!,
                Offset(safeArea.left, safeArea.top),
              );
            }
            final closing = animation.status == AnimationStatus.reverse;
            final color = orbColor;
            final globalTarget = closing && color != null
                ? historyTarget?.call()
                : null;
            final renderBox = context.findRenderObject();
            final target = globalTarget != null && renderBox is RenderBox
                ? renderBox.globalToLocal(globalTarget)
                : null;
            final elapsed = 1 - animation.value;
            final historyLight = target == null
                ? 0.0
                : const Interval(
                        .72,
                        .83,
                        curve: Curves.easeOutCubic,
                      ).transform(elapsed) *
                      (1 -
                          const Interval(
                            .83,
                            1,
                            curve: Curves.easeInOut,
                          ).transform(elapsed));
            final collapse = target == null
                ? 0.0
                : const Interval(
                    0,
                    _collapseEnd,
                    curve: Curves.easeInCubic,
                  ).transform(elapsed);
            final button = openingButton;
            final unfolding = button != null && (!closing || target == null);
            final opacity = unfolding
                ? const Interval(
                    0,
                    .32,
                    curve: Curves.easeOut,
                  ).transform(animation.value)
                : target == null
                ? Curves.easeOut.transform(animation.value)
                : 1 - const Interval(.22, .96).transform(collapse);
            final orb = Rect.fromCircle(center: panel.center, radius: 24);
            // Cover the growing window without stretching the report text.
            final paperBounds = unfolding
                ? Rect.lerp(
                    button,
                    panel,
                    Curves.easeInOutCubic.transform(animation.value),
                  )!
                : Rect.lerp(panel, orb, collapse)!;
            final revealing = unfolding && animation.value < 1;
            return Stack(
              fit: StackFit.expand,
              children: [
                if (opacity > 0)
                  Positioned.fromRect(
                    rect: paperBounds,
                    child: IgnorePointer(
                      ignoring: closing || revealing,
                      child: ExcludeSemantics(
                        excluding: closing,
                        child: Opacity(
                          opacity: opacity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            key: openingButton == null
                                ? null
                                : const ValueKey('playful-opening-window'),
                            clipBehavior: collapse == 0 && !revealing
                                ? Clip.none
                                : Clip.antiAlias,
                            child: FittedBox(
                              fit: unfolding ? BoxFit.cover : BoxFit.fill,
                              child: paper,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (target != null && color != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: const ValueKey('synastry-report-dismiss-orb'),
                        painter: _ReportOrb(
                          elapsed: elapsed,
                          start: panel.center,
                          target: target,
                          color: color,
                          dark: dark,
                        ),
                      ),
                    ),
                  ),
                if (target != null && color != null && historyLight > 0)
                  _historyIconGlow(
                    target,
                    historyLight,
                    color,
                    dark,
                    jovianTabToolbarActionMetrics(context).iconSize,
                  ),
              ],
            );
          },
        );
      },
    ),
  );

  Widget _archiveTransition(
    BuildContext context,
    SynastryArchiveCardFlight card,
    Rect panel,
    Widget paper,
    Offset safeInset,
  ) {
    final moving = animation.status != AnimationStatus.completed;
    var origin = panel;
    if (moving) {
      final bounds = card.bounds();
      final renderBox = context.findRenderObject();
      final hasLayout = renderBox is RenderBox && renderBox.hasSize;
      final anchor = hasLayout
          ? renderBox
          : Navigator.of(context).overlay?.context.findRenderObject();
      Offset local(Offset global) {
        final local = anchor is RenderBox
            ? anchor.globalToLocal(global)
            : global;
        return hasLayout ? local : local - safeInset;
      }

      origin = Rect.fromPoints(
        local(bounds.topLeft),
        local(bounds.bottomRight),
      );
    }
    // Bring the spine to the middle of the spread, then move into the right
    // page. Both phases use the route clock so a back gesture can reverse them.
    final t = animation.value;
    final lift = const Interval(0, .52, curve: Curves.easeInOut).transform(t);
    final zoom = const Interval(.42, 1, curve: Curves.easeInOut).transform(t);
    final half = math.min(panel.width * .46, panel.height * .56);
    final spread = Rect.fromLTWH(
      panel.center.dx,
      panel.center.dy - half * .68,
      half,
      half * 1.36,
    );
    final bounds = Rect.lerp(Rect.lerp(origin, spread, lift), panel, zoom)!;
    final cover = const Interval(
      .10,
      .64,
      curve: Curves.easeInOutSine,
    ).transform(t);
    final leaf = const Interval(
      .30,
      .81,
      curve: Curves.easeInOutSine,
    ).transform(t);
    final radius = BorderRadius.circular(7 + 17 * zoom);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sheet = dark ? const Color(0xff39363b) : const Color(0xfffffaf0);
    final jacket = _bookCover(card, origin.size, bounds.width, cover, sheet);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fromRect(
          key: const ValueKey('synastry-archive-card-flight'),
          rect: bounds,
          child: IgnorePointer(
            ignoring: moving,
            child: ExcludeSemantics(
              excluding: moving,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: radius,
                    clipBehavior: moving ? Clip.antiAlias : Clip.none,
                    child: FittedBox(
                      alignment: Alignment.topCenter,
                      fit: BoxFit.cover,
                      child: RepaintBoundary(child: paper),
                    ),
                  ),
                  if (moving)
                    Opacity(
                      opacity: 1 - const Interval(.72, .98).transform(t),
                      child: Stack(
                        clipBehavior: Clip.none,
                        fit: StackFit.expand,
                        children: [
                          if (cover >= .5) jacket,
                          CustomPaint(
                            key: const ValueKey('synastry-turning-page'),
                            painter: _TurningPage(cover, leaf, sheet),
                          ),
                          if (cover < .5) jacket,
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _bookCover(
    SynastryArchiveCardFlight card,
    Size size,
    double width,
    double turn,
    Color sheet,
  ) {
    final front = turn < .5;
    final inside = Color.lerp(card.binding, sheet, .68)!;
    return Transform(
      key: const ValueKey('synastry-book-cover'),
      alignment: Alignment.centerLeft,
      transform: Matrix4.identity()
        ..setEntry(3, 2, -.27 / width)
        ..rotateY(-math.pi * turn),
      child: front
          ? FittedBox(
              fit: BoxFit.fill,
              child: SizedBox.fromSize(size: size, child: card.cover),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: card.binding, width: 4),
                gradient: LinearGradient(
                  colors: [
                    Color.lerp(inside, Colors.black, .18)!,
                    inside,
                    sheet,
                    inside,
                  ],
                  stops: const [0, .10, .84, 1],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40211a1c),
                    blurRadius: 9,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.join_inner_rounded,
                  size: 34,
                  color: Color(0x889e8052),
                ),
              ),
            ),
    );
  }
}

// The free edge rises and bends independently of the rigid front cover.
class _TurningPage extends CustomPainter {
  const _TurningPage(this.cover, this.turn, this.sheet);

  final double cover, turn;
  final Color sheet;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final angle = math.pi * turn;
    final reach = w * math.cos(angle);
    final curl = math.min(w * .15 * math.sin(angle), reach.abs() * .48);
    final page = Path()
      ..moveTo(0, 1)
      ..quadraticBezierTo(reach * .42, -curl, reach - curl * .35, 1)
      ..quadraticBezierTo(reach + curl * .30, h * .5, reach + curl * .35, h - 2)
      ..quadraticBezierTo(reach * .42, h + curl, 0, h - 2)
      ..close();
    canvas.drawShadow(page, const Color(0x80221514), 2 + curl * .22, false);
    final tint = Color.lerp(sheet, Colors.black, .15)!;
    final light = Color.lerp(sheet, Colors.white, .10)!;
    canvas.drawPath(
      page,
      Paint()
        ..shader = LinearGradient(
          colors: [
            tint,
            sheet,
            light,
            Color.lerp(sheet, tint, math.sin(angle))!,
          ],
          stops: const [0, .12, .74, 1],
          begin: turn < .5 ? Alignment.centerLeft : Alignment.centerRight,
          end: turn < .5 ? Alignment.centerRight : Alignment.centerLeft,
        ).createShader(page.getBounds()),
    );
    // The moving shadow contracts to the gutter as the pages settle.
    final shadow = Rect.fromLTWH(
      0,
      0,
      w * (.065 + .64 * math.sin(math.pi * cover)),
      h,
    );
    final shade = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x33000000), Colors.transparent],
      ).createShader(shadow);
    if (turn < .5) {
      canvas.drawPath(page, shade);
    } else {
      canvas.drawRect(shadow, shade);
    }
  }

  @override
  bool shouldRepaint(_TurningPage old) =>
      (cover, turn, sheet) != (old.cover, old.turn, old.sheet);
}

Widget _historyIconGlow(
  Offset center,
  double intensity,
  Color color,
  bool dark,
  double iconSize,
) => Positioned.fromRect(
  rect: Rect.fromCircle(center: center, radius: 20),
  child: IgnorePointer(
    child: ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: intensity * (dark ? .25 : .22)),
              Colors.transparent,
            ],
          ),
        ),
        child: JovianIcon(
          Icons.history_rounded,
          key: const ValueKey('synastry-history-absorb-light'),
          size: iconSize,
          color: Color.lerp(
            color,
            dark ? Colors.white : Colors.black,
            .20,
          )!.withValues(alpha: intensity * .72),
        ),
      ),
    ),
  ),
);

Offset _orbPosition(Offset start, Offset icon, double progress) {
  final lift = Offset(
    start.dx + (icon.dx - start.dx) * .21,
    icon.dy + (start.dy - icon.dy) * .1,
  );
  return Offset.lerp(
    Offset.lerp(start, lift, progress),
    Offset.lerp(lift, icon, progress),
    progress,
  )!;
}

void _paintBloom(
  Canvas canvas,
  Offset center,
  double radius,
  double alpha,
  Color hue,
  bool dark,
) {
  final color = Color.lerp(hue, Colors.white, dark ? .24 : 0)!;
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..shader = RadialGradient(
        colors: [
          Color.lerp(hue, Colors.white, .78)!.withValues(alpha: alpha),
          color.withValues(alpha: alpha * .86),
          color.withValues(alpha: alpha * .41),
          color.withValues(alpha: 0),
        ],
        stops: const [0, .35, .67, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius)),
  );
}

class _ReportOrb extends CustomPainter {
  const _ReportOrb({
    required this.elapsed,
    required this.start,
    required this.target,
    required this.color,
    required this.dark,
  });

  final double elapsed;
  final Offset start;
  final Offset target;
  final Color color;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final arrival = const Interval(
      _collapseEnd,
      _arrivalTime,
      curve: Curves.easeOutQuad,
    ).transform(elapsed);
    final intake = const Interval(
      .65,
      .83,
      curve: Curves.easeInCubic,
    ).transform(elapsed);
    final opacity =
        const Interval(
          .08,
          _collapseEnd,
          curve: Curves.easeIn,
        ).transform(elapsed) *
        (1 - const Interval(.76, .83, curve: Curves.easeIn).transform(elapsed));
    if (opacity == 0) return;
    Offset along(double progress) => _orbPosition(start, target, progress);

    if (arrival > 0) {
      final trail = .35 * (1 - arrival) * (1 - intake) * opacity;
      _paintBloom(
        canvas,
        along(math.max(0, arrival - .10)),
        14,
        trail,
        color,
        dark,
      );
      _paintBloom(
        canvas,
        along(math.max(0, arrival - .045)),
        17,
        trail,
        color,
        dark,
      );
    }
    final center = Offset.lerp(along(arrival), target, intake)!;
    final radius = (24 - 10 * arrival) * (1 - .88 * intake);
    _paintBloom(canvas, center, radius, opacity, color, dark);
  }

  @override
  bool shouldRepaint(_ReportOrb previous) =>
      elapsed != previous.elapsed ||
      start != previous.start ||
      target != previous.target ||
      color != previous.color ||
      dark != previous.dark;
}
