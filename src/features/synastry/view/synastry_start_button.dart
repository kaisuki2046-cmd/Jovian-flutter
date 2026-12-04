import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;

final _heartbeat = TweenSequence<double>([
  for (final (start, end, weight) in const [
    (0.0, 1.0, 10.0),
    (1.0, .12, 14.0),
    (.12, .76, 7.0),
    (.76, 0.0, 20.0),
  ])
    TweenSequenceItem(
      tween: Tween(
        begin: start,
        end: end,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: weight,
    ),
  TweenSequenceItem(tween: ConstantTween<double>(0), weight: 49),
]);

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
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final _light = _pulse.drive(_heartbeat);

  void _syncPulse() {
    final animate =
        widget.onPressed != null &&
        !synastryReduceMotion(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!animate && _pulse.isAnimating) {
      _pulse.reset();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant SynastryStartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (ink, glow) = synastryConnectionColors(theme, widget.relationship);
    final enabled = widget.onPressed != null;
    final lineInk = enabled ? ink : colors.onSurfaceVariant;
    final motion = _pulse.isAnimating ? _light : null;

    Widget line({required bool mirrored}) => Expanded(
      child: SizedBox(
        height: 36,
        child: CustomPaint(
          key: ValueKey(('synastry-start-wire', mirrored)),
          painter: _HeartbeatLine(
            ink: lineInk,
            glow: glow,
            enabled: enabled,
            mirrored: mirrored,
            light: motion,
          ),
        ),
      ),
    );

    Widget label(double light) => UiText(
      '开始合盘',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.15,
        shadows: enabled
            ? [
                Shadow(
                  color: glow.withValues(alpha: .26 + light * .45),
                  blurRadius: 9 + light * 6,
                ),
                Shadow(
                  color: glow.withValues(alpha: .15 + light * .22),
                  blurRadius: 3 + light * 3,
                ),
              ]
            : null,
      ),
    );

    return TextButton(
      onPressed: widget.onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 60),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 12),
        foregroundColor: ink,
        disabledForegroundColor: colors.onSurfaceVariant.withValues(alpha: .67),
      ),
      child: LayoutBuilder(
        builder: (context, bounds) => Row(
          children: [
            line(mirrored: false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: bounds.maxWidth * .64),
                child: motion == null
                    ? label(0)
                    : AnimatedBuilder(
                        animation: motion,
                        builder: (context, _) => label(motion.value),
                      ),
              ),
            ),
            line(mirrored: true),
          ],
        ),
      ),
    );
  }
}

class _HeartbeatLine extends CustomPainter {
  _HeartbeatLine({
    required this.ink,
    required this.glow,
    required this.enabled,
    required this.mirrored,
    required this.light,
  }) : super(repaint: light);

  final Color ink;
  final Color glow;
  final bool enabled;
  final bool mirrored;
  final Animation<double>? light;
  Size? _wireSize;
  late Path _wire;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 7) return;
    final width = size.width;
    final middle = size.height / 2;
    if (_wireSize != size) {
      final spike = (width * .23).clamp(4.0, 10.0);
      _wire = Path()
        ..moveTo(2, middle)
        ..lineTo(width * .26, middle)
        ..lineTo(width * .39, middle - spike * .30)
        ..lineTo(width * .49, middle + spike * .68)
        ..lineTo(width * .63, middle - spike)
        ..lineTo(width * .74, middle + spike * .22)
        ..lineTo(width * .83, middle)
        ..lineTo(width - 1, middle);
      _wireSize = size;
    }

    final intensity = light?.value ?? 0.0;
    canvas.save();
    if (mirrored) {
      canvas.translate(width, 0);
      canvas.scale(-1, 1);
    }
    if (enabled) {
      canvas.drawPath(
        _wire,
        synastryConnectionStroke(
          glow.withValues(alpha: .22 + intensity * .53),
          3.5,
        )..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.3),
      );
    }
    canvas.drawPath(
      _wire,
      synastryConnectionStroke(ink, 1.2)
        ..shader = LinearGradient(
          colors: [
            ink.withValues(alpha: .16 + intensity * .18),
            ink.withValues(alpha: enabled ? .64 + intensity * .34 : .45),
            ink.withValues(alpha: .26 + intensity * .28),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeartbeatLine oldDelegate) =>
      ink != oldDelegate.ink ||
      glow != oldDelegate.glow ||
      enabled != oldDelegate.enabled ||
      mirrored != oldDelegate.mirrored ||
      light != oldDelegate.light;
}
