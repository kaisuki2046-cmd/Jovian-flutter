import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';
import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;

class SynastryStartButton extends StatefulWidget {
  const SynastryStartButton({
    super.key,
    required this.relationship,
    required this.onPressed,
  });

  final SynastryRelationship? relationship;
  final VoidCallback? onPressed;

  @override
  State<SynastryStartButton> createState() => _SynastryStartButtonState();
}

class _SynastryStartButtonState extends State<SynastryStartButton>
    with SingleTickerProviderStateMixin {
  late final _current = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3300),
  );

  void _syncCurrent() {
    final animate =
        widget.onPressed != null &&
        !synastryReduceMotion(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (animate && !_current.isAnimating) {
      _current.repeat();
    } else if (!animate && _current.isAnimating) {
      _current.reset();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncCurrent();
  }

  @override
  void didUpdateWidget(covariant SynastryStartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncCurrent();
  }

  @override
  void dispose() {
    _current.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (ink, glow) = synastryConnectionColors(theme, widget.relationship);
    final enabled = widget.onPressed != null;
    final wireLetters = context.uiLanguage == InterfaceLanguage.chinese;
    const corners = BorderRadius.all(Radius.circular(24));
    return FrostedGlass(
      borderRadius: corners,
      hasShadow: true,
      child: TextButton(
        onPressed: widget.onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 88),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
          foregroundColor: ink,
          disabledForegroundColor: colors.onSurfaceVariant.withValues(
            alpha: .73,
          ),
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shape: const RoundedRectangleBorder(borderRadius: corners),
        ),
        child: RepaintBoundary(
          child: CustomPaint(
            key: const ValueKey('synastry-start-circuit'),
            painter: _CircuitPainter(
              ink: enabled ? ink : colors.onSurfaceVariant,
              glow: glow,
              enabled: enabled,
              wireLetters: wireLetters,
              motion: _current.isAnimating ? _current : null,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 72,
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: .68,
                  child: Opacity(
                    opacity: wireLetters ? 0 : 1,
                    alwaysIncludeSemantics: true,
                    child: const UiText(
                      '开始合盘',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  _CircuitPainter({
    required this.ink,
    required this.glow,
    required this.enabled,
    required this.wireLetters,
    required this.motion,
  }) : super(repaint: motion);

  final Color ink;
  final Color glow;
  final bool enabled;
  final bool wireLetters;
  final Animation<double>? motion;
  Size? _wireSize;
  late _Circuit _circuit;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (size != _wireSize) {
      _circuit = _Circuit(_circuitPath(size, wireLetters));
      _wireSize = size;
    }
    if (enabled) {
      canvas.drawPath(
        _circuit.wire,
        synastryConnectionStroke(glow.withValues(alpha: .32), 4.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
    }
    canvas.drawPath(
      _circuit.wire,
      synastryConnectionStroke(ink.withValues(alpha: enabled ? .76 : .62), 1.5),
    );
    if (motion case final travel?) {
      final head = travel.value * _circuit.length;
      final trail = _circuit.length * .26;
      canvas.drawPath(
        _circuit.slice(head - trail * .70, head),
        synastryConnectionStroke(glow.withValues(alpha: .72), 5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.3),
      );
      const segments = 7;
      final step = trail / segments;
      final hot = Color.lerp(glow, Colors.white, .64)!;
      for (var index = 0; index < segments; index++) {
        final start = head - trail + step * index;
        final strength = (index + 1) / segments;
        canvas.drawPath(
          _circuit.slice(start, start + step),
          synastryConnectionStroke(
            Color.lerp(glow, hot, strength)!.withValues(alpha: strength),
            1.55 + strength * .65,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CircuitPainter oldDelegate) =>
      ink != oldDelegate.ink ||
      glow != oldDelegate.glow ||
      enabled != oldDelegate.enabled ||
      wireLetters != oldDelegate.wireLetters ||
      motion != oldDelegate.motion;
}

class _Circuit {
  _Circuit(this.wire) {
    for (final metric in wire.computeMetrics()) {
      _strokes.add((start: length, metric: metric));
      length += metric.length;
    }
  }

  final Path wire;
  final _strokes = <({double start, PathMetric metric})>[];
  var length = 0.0;

  Path slice(double start, double end) {
    final segment = Path();
    void add(double low, double high) {
      for (final (:start, :metric) in _strokes) {
        if (start >= high) break;
        final from = math.max(0.0, low - start);
        final to = math.min(metric.length, high - start);
        if (to > from) {
          segment.addPath(metric.extractPath(from, to), Offset.zero);
        }
      }
    }

    if (end <= 0) {
      add(start + length, end + length);
    } else {
      if (start < 0) add(start + length, length);
      add(math.max(0.0, start), end);
    }
    return segment;
  }
}

Path _circuitPath(Size size, bool wireLetters) {
  final em = math.min(40.0, size.width * .165);
  final wordWidth = wireLetters ? em * 4.24 : size.width * .68;
  final side = (size.width - wordWidth) / 2;
  final mid = size.height / 2;
  final spike = math.min(9.0, side * .29);
  // Two leads enter and leave the single-stroke lettering on the same baseline.
  final circuit = Path()
    ..moveTo(1, mid)
    ..lineTo(side * .29, mid)
    ..lineTo(side * .43, mid + spike * .48)
    ..lineTo(side * .60, mid - spike)
    ..lineTo(side * .76, mid + spike * .21)
    ..lineTo(side * .89, mid)
    ..lineTo(side, mid);
  if (wireLetters) {
    final transform =
        (Matrix4.identity()..scaleByDouble(em / 24, em / 24, 1, 1)).storage;
    for (final (index, glyph) in _wireGlyphs.indexed) {
      circuit.addPath(
        glyph.transform(transform),
        Offset(side + index * em * 1.08, mid - em / 2),
      );
    }
  }
  return circuit
    ..moveTo(size.width - side, mid)
    ..lineTo(size.width - side * .89, mid)
    ..lineTo(size.width - side * .76, mid + spike * .21)
    ..lineTo(size.width - side * .60, mid - spike)
    ..lineTo(size.width - side * .43, mid + spike * .48)
    ..lineTo(size.width - side * .29, mid)
    ..lineTo(size.width - 1, mid);
}

// The paths are the centerlines of each pen stroke on a 24-unit square.
final _wireGlyphs = [
  // 开
  Path()
    ..moveTo(4.8, 5.1)
    ..lineTo(19.2, 5.1)
    ..moveTo(2.8, 11.7)
    ..lineTo(21.2, 11.7)
    ..moveTo(8.2, 5.1)
    ..lineTo(8.2, 13.5)
    ..quadraticBezierTo(8.2, 18.5, 4.1, 21.1)
    ..moveTo(16, 5.1)
    ..lineTo(16, 21.1),
  // 始
  Path()
    ..moveTo(6.2, 3.5)
    ..lineTo(3.6, 13.5)
    ..quadraticBezierTo(7.7, 15.9, 10.8, 19.1)
    ..moveTo(2.4, 8.6)
    ..lineTo(10.6, 8.6)
    ..quadraticBezierTo(9.9, 17.5, 3.0, 21.1)
    ..moveTo(16.1, 3.7)
    ..quadraticBezierTo(14.6, 7.5, 12.1, 10.1)
    ..lineTo(21.0, 9.3)
    ..moveTo(18.5, 6.4)
    ..quadraticBezierTo(20.8, 8.5, 22.0, 10.7)
    ..addRect(const Rect.fromLTRB(13.1, 13.4, 20.8, 20.7)),
  // 合
  Path()
    ..moveTo(11.9, 3.7)
    ..quadraticBezierTo(8.6, 8.6, 2.5, 11.6)
    ..moveTo(12.0, 3.7)
    ..quadraticBezierTo(15.4, 8.5, 21.5, 11.6)
    ..moveTo(7.2, 10.2)
    ..lineTo(16.8, 10.2)
    ..addRect(const Rect.fromLTRB(6.4, 14.1, 17.6, 20.9)),
  // 盘
  Path()
    ..moveTo(11.1, 3.0)
    ..lineTo(9.9, 5.4)
    ..moveTo(6.2, 13.8)
    ..quadraticBezierTo(8.0, 11.8, 8.0, 8.5)
    ..lineTo(8.0, 5.4)
    ..lineTo(17.2, 5.4)
    ..lineTo(17.2, 11.8)
    ..quadraticBezierTo(17.2, 13.2, 15.4, 13.2)
    ..moveTo(11.0, 6.9)
    ..quadraticBezierTo(12.1, 7.6, 12.7, 8.3)
    ..moveTo(4.8, 9.5)
    ..lineTo(20.2, 9.5)
    ..moveTo(11.7, 10.8)
    ..lineTo(13.3, 12.5)
    ..moveTo(5.6, 20.9)
    ..lineTo(5.6, 15.4)
    ..lineTo(18.4, 15.4)
    ..lineTo(18.4, 20.9)
    ..moveTo(9.8, 15.4)
    ..lineTo(9.8, 20.9)
    ..moveTo(14.2, 15.4)
    ..lineTo(14.2, 20.9)
    ..moveTo(3.2, 20.9)
    ..lineTo(20.8, 20.9),
];
