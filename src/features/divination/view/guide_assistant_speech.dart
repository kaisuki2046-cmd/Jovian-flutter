import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show MatrixUtils;
import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart' show frostedGlassBlur;
import '../../../ui/interface_language.dart';
import 'jelly_assistant.dart';

const _lines = {
  JellyTouchZone.leftCheek: ['想看眼下的局面？塔罗可以从三张牌聊起。', '塔罗的三张牌，分别看现状、关键影响和趋势。'],
  JellyTouchZone.rightCheek: ['六爻要投六次铜钱，一次定一爻。', '投铜钱时，记得在心里想着你的问题。'],
  JellyTouchZone.forehead: ['挑一件最想弄清的事，问具体一点就好。', '不知道怎么问？点加号看看快捷提问。'],
  JellyTouchZone.feet: ['梅花易数会从起卦时的信息里找线索。', '报告里可以切换塔罗、六爻和梅花易数。'],
};

class GuideAssistantSpeech extends StatefulWidget {
  const GuideAssistantSpeech({
    super.key,
    required this.ambientMotion,
    required this.enabled,
    required this.insets,
  });

  final bool ambientMotion, enabled;
  final EdgeInsets insets;

  @override
  State<GuideAssistantSpeech> createState() => _GuideAssistantSpeechState();
}

class _GuideAssistantSpeechState extends State<GuideAssistantSpeech>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _nextLine = <JellyTouchZone, int>{};
  late final _visibility = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    reverseDuration: const Duration(milliseconds: 160),
  )..addStatusListener(_onVisibility);
  late final _fade = _visibility.drive(CurveTween(curve: Curves.easeOutCubic));
  late final _lift = _fade.drive(
    Tween(begin: const Offset(0, .09), end: Offset.zero),
  );
  ({JellyTouchZone zone, Offset position, String line})? _reply;
  Timer? _timer;

  void _onVisibility(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) _portal.hide();
  }

  void _speak(JellyTouchZone zone, Offset position) {
    if (!widget.enabled) return;
    final options = _lines[zone]!;
    final i = _nextLine[zone] ?? 0;
    _nextLine[zone] = (i + 1) % options.length;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _timer?.cancel();
    setState(() => _reply = (zone: zone, position: position, line: options[i]));
    if (!_portal.isShowing) _portal.show();
    if (reduceMotion) {
      _visibility.value = 1;
    } else {
      _visibility.forward(from: .25);
    }
    _timer = Timer(const Duration(seconds: 4), () {
      if (reduceMotion) {
        _visibility.value = 0;
      } else {
        _visibility.reverse();
      }
    });
  }

  @override
  void didUpdateWidget(covariant GuideAssistantSpeech oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled) {
      _timer?.cancel();
      _reply = null;
      _visibility.stop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _visibility.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible =
        widget.enabled &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _portal,
      overlayChildBuilder: (context, info) {
        final reply = _reply;
        if (reply == null || !visible) return const SizedBox.shrink();
        return _placeBubble(context, info, reply);
      },
      child: JellyAssistant(
        key: const ValueKey('guide-assistant-head'),
        ambientMotion: widget.ambientMotion,
        onContact: visible ? _speak : null,
      ),
    );
  }

  Widget _placeBubble(
    BuildContext context,
    OverlayChildLayoutInfo info,
    ({JellyTouchZone zone, Offset position, String line}) reply,
  ) {
    const gutter = 12.0;
    const horizontalPadding = 15.0;
    const verticalPadding = 9.0;
    const tailHeight = 10.0;
    final safe = Rect.fromLTRB(
      widget.insets.left + gutter,
      widget.insets.top + 4,
      info.overlaySize.width - widget.insets.right - gutter,
      info.overlaySize.height - widget.insets.bottom - 6,
    );
    if (safe.width < 72 || safe.height < 40) return const SizedBox.shrink();
    final transform = info.childPaintTransform;
    final stage = MatrixUtils.transformRect(
      transform,
      Offset.zero & info.childSize,
    );
    final anchor = MatrixUtils.transformPoint(
      transform,
      Offset(
        reply.position.dx * info.childSize.width,
        reply.position.dy * info.childSize.height,
      ),
    );
    if (!safe.inflate(6).contains(anchor)) return const SizedBox.shrink();

    final text = context.uiLabel(reply.line);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final style = TextStyle(
      inherit: false,
      color: dark ? const Color(0xfff5edf7) : const Color(0xff46394a),
      fontSize: 14,
      fontFamily: 'JovianSansSC',
      height: 1.38,
    );
    final locale = Localizations.maybeLocaleOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: textScaler,
      locale: locale,
    )..layout(maxWidth: math.min(212, safe.width - horizontalPadding * 2));
    final width = textPainter.width.ceilToDouble() + horizontalPadding * 2;
    final height =
        textPainter.height.ceilToDouble() + verticalPadding * 2 + tailHeight;
    textPainter.dispose();
    if (height > safe.height) return const SizedBox.shrink();

    final relativeX = (anchor.dx - stage.center.dx) / stage.width;
    final shift = switch (reply.zone) {
      JellyTouchZone.leftCheek => -46.0,
      JellyTouchZone.rightCheek => 46.0,
      JellyTouchZone.forehead => relativeX > 0 ? 31.0 : -31.0,
      JellyTouchZone.feet => relativeX > 0 ? 43.0 : -43.0,
    };
    final left = (anchor.dx + shift - width / 2).clamp(
      safe.left,
      safe.right - width,
    );

    final aboveStart = math.max(safe.top, stage.top - 9);
    final aboveEnd = math.min(safe.bottom - height, anchor.dy - height - 7);
    final below =
        aboveEnd < aboveStart && anchor.dy + 8 + height <= safe.bottom;
    final top = below
        ? math.max(safe.top, anchor.dy + 8)
        : (stage.top + stage.height * .16 - height).clamp(
            math.min(aboveStart, math.max(safe.top, aboveEnd)),
            math.max(safe.top, aboveEnd),
          );
    final outline = _speechBubbleOutline(
      Size(width, height),
      targetX: anchor.dx - left,
      tailHeight: tailHeight,
      tailOnTop: below,
    );

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: left,
            top: top.toDouble(),
            width: width,
            height: height,
            child: SlideTransition(
              position: _lift,
              child: FadeTransition(
                opacity: _fade,
                child: ClipPath(
                  key: const ValueKey('guide-assistant-speech-bubble'),
                  clipper: _SpeechBubbleClipper(outline),
                  child: BackdropFilter(
                    filter: frostedGlassBlur,
                    blendMode: BlendMode.src,
                    child: CustomPaint(
                      painter: _SpeechBubbleGlass(outline, dark: dark),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          verticalPadding + (below ? tailHeight : 0),
                          horizontalPadding,
                          verticalPadding + (below ? 0 : tailHeight),
                        ),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            text,
                            style: style,
                            textAlign: TextAlign.center,
                            locale: locale,
                            textScaler: textScaler,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Path _speechBubbleOutline(
  Size size, {
  required double targetX,
  required double tailHeight,
  required bool tailOnTop,
}) {
  final seam = size.height - tailHeight;
  final radius = math.min(22.0, seam / 2);
  final body = Path()
    ..addRRect(
      RRect.fromLTRBAndCorners(
        0,
        0,
        size.width,
        seam,
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(radius),
        bottomLeft: Radius.circular(radius),
        bottomRight: Radius.circular(radius),
      ),
    );
  final inset = math.min(radius + 8, size.width / 2);
  final root = targetX.clamp(inset, size.width - inset);
  final lean = targetX < size.width / 2 ? -1.0 : 1.0;
  final tip = (root + lean * 18).clamp(2.0, size.width - 2);
  final tail = Path()
    ..moveTo(root - lean * 9, seam - 3)
    ..cubicTo(
      root - lean * 5,
      seam + 2,
      tip - lean * 4,
      seam + 8,
      tip,
      size.height - 1,
    )
    ..cubicTo(
      tip - lean * 6,
      size.height,
      root + lean * 7,
      seam + 7,
      root + lean * 8,
      seam - 2,
    )
    ..close();
  final outline = Path.combine(PathOperation.union, body, tail);
  if (!tailOnTop) return outline;
  final flip = Matrix4.identity()
    ..setEntry(1, 1, -1)
    ..setEntry(1, 3, size.height);
  return outline.transform(flip.storage);
}

class _SpeechBubbleClipper extends CustomClipper<Path> {
  const _SpeechBubbleClipper(this.outline);

  final Path outline;

  @override
  Path getClip(Size size) => outline;

  @override
  bool shouldReclip(_SpeechBubbleClipper oldClipper) =>
      oldClipper.outline != outline;
}

class _SpeechBubbleGlass extends CustomPainter {
  const _SpeechBubbleGlass(this.outline, {required this.dark});

  final Path outline;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final tint = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: dark
          ? const [Color(0xbd423b4c), Color(0xb5282331)]
          : const [Color(0xbaffffff), Color(0x86eee8f2)],
    );
    final rim = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: dark
          ? const [Color(0x64f5e9ff), Color(0x26dcc5e6)]
          : const [Color(0xf2ffffff), Color(0x54aa94ad)],
    );
    canvas.drawRect(bounds, Paint()..shader = tint.createShader(bounds));
    canvas.drawPath(
      outline,
      Paint()
        ..shader = rim.createShader(bounds)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_SpeechBubbleGlass oldDelegate) =>
      oldDelegate.outline != outline || oldDelegate.dark != dark;
}
