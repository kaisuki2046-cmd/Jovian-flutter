import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart' show frostedGlassBlur;
import '../../../ui/interface_language.dart';
import '../requests/guide_forecast.dart';
import 'guide_weather.dart';
import 'jelly_assistant.dart';
import 'jelly_wardrobe.dart';

const _lines = {
  JellyExpression.laugh: ['嘿嘿，又见到你啦！', '今天也想和你聊聊天！'],
  JellyExpression.wink: ['眨个眼，给你一点好运！', '嘘，悄悄许个愿吧！'],
  JellyExpression.surprise: ['咦，你发现我的痒痒肉了！', '哇，吓得我耳机都歪啦！'],
  JellyExpression.puzzled: ['咦？怎么一直戳我呀？', '你在给我发摩斯密码吗？'],
  JellyExpression.teary: ['呜呜，轻一点嘛……', '眼泪都要变成小海洋啦……'],
  JellyExpression.angry: ['别戳我啦！', '哼！再戳我就要喷墨啦！'],
  JellyExpression.love: ['送你一颗小心心！', '八只手一起抱抱你！'],
  JellyExpression.excited: ['快看！我的眼睛会发光！', '好耶！有新鲜事要告诉我吗？'],
  JellyExpression.listening: ['我在听呢，慢慢说。', '戴好耳机啦，说给我听吧！'],
  JellyExpression.sleepy: ['哈欠……再眯五分钟嘛。', '刚才梦见自己会飞了……'],
  JellyExpression.uneven: ['嘿嘿，猜猜我在想什么？', '这可是我的拿手鬼脸！'],
};

typedef _Greeting = ({JellyExpression face, String line});

_Greeting? _weatherGreeting(GuideWeather weather, GuidePeriod period) {
  final live = weather.live;
  if (!weather.preview && live == null) return null;
  final cold = live != null && live.temperature <= 10;
  return switch (weather.sky) {
    GuideSky.storm => (face: JellyExpression.surprise, line: '打雷啦，等雨小点再出门吧！'),
    GuideSky.rain when cold => (
      face: JellyExpression.love,
      line: '天冷又下雨，穿暖点，记得带伞！',
    ),
    GuideSky.rain => (face: JellyExpression.love, line: '滴答滴答，出门记得带伞呀！'),
    GuideSky.snow => (face: JellyExpression.excited, line: '下雪啦！围好围巾，小心脚滑。'),
    _ when cold => (face: JellyExpression.love, line: '天冷啦，记得多加件衣服！'),
    _ when live != null && live.temperature >= 30 => (
      face: JellyExpression.wink,
      line: '天气好热，记得多喝水呀！',
    ),
    _ when live?.windy == true => (
      face: JellyExpression.surprise,
      line: '风好大，快把帽子扶好！',
    ),
    _ when live?.label == '有雾' => (
      face: JellyExpression.puzzled,
      line: '雾蒙蒙的，路上慢点走呀。',
    ),
    GuideSky.sun when period == GuidePeriod.sunrise => (
      face: JellyExpression.laugh,
      line: '早呀，第一缕阳光分你一半！',
    ),
    GuideSky.sun when period == GuidePeriod.dusk => (
      face: JellyExpression.love,
      line: '太阳快下山啦，陪我看一会儿吧。',
    ),
    GuideSky.sun when period == GuidePeriod.afterglow => (
      face: JellyExpression.love,
      line: '快看，云朵都变成粉色啦！',
    ),
    GuideSky.sun => (face: JellyExpression.excited, line: '阳光正好，一起晒晒太阳吧！'),
    GuideSky.overcast => (face: JellyExpression.love, line: '天阴了，借你一点好心情！'),
    GuideSky.clouds => (face: JellyExpression.laugh, line: '那朵云好像一只小章鱼！'),
    GuideSky.moon => (face: JellyExpression.sleepy, line: '月亮出来啦，今晚早点睡哦。'),
  };
}

class GuideAssistantSpeech extends StatefulWidget {
  const GuideAssistantSpeech({
    super.key,
    required this.ambientMotion,
    required this.weather,
    this.period = GuidePeriod.day,
    required this.enabled,
    required this.insets,
    this.greetOnOpen = false,
  });

  final bool ambientMotion, enabled;
  final bool greetOnOpen;
  final GuideWeather weather;
  final GuidePeriod period;
  final EdgeInsets insets;

  @override
  State<GuideAssistantSpeech> createState() => _GuideAssistantSpeechState();
}

class _GuideAssistantSpeechState extends State<GuideAssistantSpeech>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _nextLine = <JellyExpression, int>{};
  _Greeting? _announced;
  bool _introShown = false;
  JellyExpression? _greetingFace;
  late final _visibility = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    reverseDuration: const Duration(milliseconds: 160),
  )..addStatusListener(_onVisibility);
  late final _fade = _visibility.drive(CurveTween(curve: Curves.easeOutCubic));
  late final _lift = _fade.drive(
    Tween(begin: const Offset(0, .09), end: Offset.zero),
  );
  ({JellyTouchZone? zone, Offset position, String line})? _reply;
  Timer? _timer;

  void _onVisibility(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) _portal.hide();
  }

  void _speak(JellyExpression face, JellyTouchZone? zone, Offset position) {
    if (!widget.enabled) return;
    final options = _lines[face]!;
    final i = _nextLine[face] ?? 0;
    _nextLine[face] = (i + 1) % options.length;
    _say(options[i], zone: zone, position: position);
  }

  void _say(
    String line, {
    JellyTouchZone? zone,
    Offset position = const Offset(.5, .32),
    JellyExpression? greeting,
    bool intro = false,
  }) {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _timer?.cancel();
    setState(() {
      _greetingFace = greeting;
      _reply = (zone: zone, position: position, line: line);
    });
    if (!_portal.isShowing) _portal.show();
    if (reduceMotion) {
      _visibility.value = 1;
    } else if (!_visibility.isCompleted) {
      _visibility.forward(from: .25);
    }
    final seconds = intro ? 8 : (greeting == null ? 4 : 6);
    _timer = Timer(Duration(seconds: seconds), () {
      if ((intro || zone != null) && _showPendingWeather()) return;
      if (reduceMotion) {
        _visibility.value = 0;
      } else {
        _visibility.reverse();
      }
    });
  }

  bool get _visible =>
      widget.enabled &&
      TickerMode.valuesOf(context).enabled &&
      ModalRoute.isCurrentOf(context) != false;

  bool _showPendingWeather() {
    final greeting = _weatherGreeting(widget.weather, widget.period);
    if (!_visible || greeting == null || greeting == _announced) return false;
    // Let the opening line or the last tap's bubble finish before live weather.
    // Changing the preview explicitly takes effect immediately.
    if (!widget.weather.preview &&
        _greetingFace == null &&
        _timer?.isActive == true) {
      return false;
    }
    _announced = greeting;
    _say(greeting.line, greeting: greeting.face);
    return true;
  }

  void _syncGreeting() {
    if (widget.greetOnOpen && !_introShown && _visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.greetOnOpen || _introShown || !_visible) return;
        _introShown = true;
        _say('我们算事是西式塔罗加东方六爻哟！', intro: true);
      });
      return;
    }
    final greeting = _weatherGreeting(widget.weather, widget.period);
    if (greeting == null) {
      _announced = null;
      if (_greetingFace != null) {
        _timer?.cancel();
        _reply = null;
        _greetingFace = null;
      }
      return;
    }
    if (!_visible || greeting == _announced) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showPendingWeather();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncGreeting();
  }

  @override
  void didUpdateWidget(covariant GuideAssistantSpeech oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.greetOnOpen) _introShown = false;
    if (!widget.enabled && oldWidget.enabled) {
      _timer?.cancel();
      _reply = null;
      _greetingFace = null;
      _visibility.stop();
    }
    _syncGreeting();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _visibility.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _portal,
      overlayChildBuilder: (context, info) {
        final reply = _reply;
        if (reply == null || !visible) return const SizedBox.shrink();
        return _placeBubble(context, info, reply);
      },
      child: JellyAssistant(
        key: const ValueKey('guide-assistant-head'),
        outfit: JellyWardrobe.of(context),
        greeting: _greetingFace,
        sunlit:
            widget.weather.sky == GuideSky.sun &&
            widget.period == GuidePeriod.day,
        precipitation: switch (widget.weather.sky) {
          GuideSky.rain => JellyPrecipitation.rain,
          GuideSky.storm => JellyPrecipitation.storm,
          GuideSky.snow => JellyPrecipitation.snow,
          _ => null,
        },
        ambientMotion: widget.ambientMotion,
        onExpression: visible ? _speak : null,
      ),
    );
  }

  Widget _placeBubble(
    BuildContext context,
    OverlayChildLayoutInfo info,
    ({JellyTouchZone? zone, Offset position, String line}) reply,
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
    )..layout(maxWidth: math.min(248, safe.width - horizontalPadding * 2));
    final width = textPainter.width.ceilToDouble() + horizontalPadding * 2;
    final height =
        textPainter.height.ceilToDouble() + verticalPadding * 2 + tailHeight;
    textPainter.dispose();
    if (height > safe.height) return const SizedBox.shrink();

    final relativeX = (anchor.dx - stage.center.dx) / stage.width;
    final shift = switch (reply.zone) {
      null => 0.0,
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
