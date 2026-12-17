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
    required this.background,
    required this.preview,
  });

  final ValueGetter<Rect> bounds;
  final CustomPainter background;
  final Widget preview;
}

class SynastryReportTransition extends StatelessWidget {
  const SynastryReportTransition({
    super.key,
    required this.animation,
    required this.historyTarget,
    required this.orbColor,
    this.archiveCard,
    this.fullScreen = false,
    required this.child,
  });

  final Animation<double> animation;
  final ValueGetter<Offset?>? historyTarget;
  final Color? orbColor;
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
            final opacity = target == null
                ? Curves.easeOut.transform(animation.value)
                : 1 - const Interval(.22, .96).transform(collapse);
            final orb = Rect.fromCircle(center: panel.center, radius: 24);
            final paperBounds = Rect.lerp(panel, orb, collapse)!;

            return Stack(
              fit: StackFit.expand,
              children: [
                if (opacity > 0)
                  Positioned.fromRect(
                    rect: paperBounds,
                    child: IgnorePointer(
                      ignoring: closing,
                      child: ExcludeSemantics(
                        excluding: closing,
                        child: Opacity(
                          opacity: opacity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            clipBehavior: collapse == 0
                                ? Clip.none
                                : Clip.antiAlias,
                            child: FittedBox(fit: BoxFit.fill, child: paper),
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
    final progress = Curves.easeInOutCubic.transform(animation.value);
    final noteInk =
        1 -
        const Interval(.14, .43, curve: Curves.easeInOut).transform(progress);
    final reveal = const Interval(
      .43,
      .82,
      curve: Curves.easeInOut,
    ).transform(progress);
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
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fromRect(
          key: const ValueKey('synastry-archive-card-flight'),
          rect: Rect.lerp(origin, panel, progress)!,
          child: IgnorePointer(
            ignoring: moving,
            child: ExcludeSemantics(
              excluding: moving,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8 + 16 * progress),
                clipBehavior: moving ? Clip.antiAlias : Clip.none,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (reveal < 1)
                      CustomPaint(
                        painter: card.background,
                        child: Opacity(opacity: noteInk, child: card.preview),
                      ),
                    Opacity(
                      opacity: reveal,
                      child: FittedBox(fit: BoxFit.fill, child: paper),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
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
