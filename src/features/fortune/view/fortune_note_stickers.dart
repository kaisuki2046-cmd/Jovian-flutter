part of 'fortune_note_sheet.dart';

enum _NoteSticker {
  car,
  coffee,
  notebook,
  flowers,
  tote,
  sneaker,
  shirt,
  star,
  cookie;

  String get asset => 'src/features/fortune/assets/note_stickers/$name.png';

  Widget animate(Widget art, double t, double size, Color ink) {
    final phase = math.pi * t;
    final envelope = math.sin(phase);
    final lift = envelope * envelope;
    final sway = math.sin(4 * phase) * envelope;
    final hop = math.sin(2 * phase);
    final steps = hop * hop;

    Widget move({
      double x = 0,
      double y = 0,
      double turn = 0,
      double scale = 1,
      Alignment pivot = Alignment.center,
    }) => Transform(
      alignment: pivot,
      transform: Matrix4.identity()
        ..translateByDouble(size * x, size * y, 0, 1)
        ..rotateZ(turn)
        ..scaleByDouble(scale, scale, 1, 1),
      child: art,
    );

    return switch (this) {
      sneaker => move(x: -.08 * lift, y: -.14 * steps, turn: .18 * sway),
      notebook => move(
        y: -.085 * lift,
        turn: .19 * sway,
        pivot: Alignment.bottomCenter,
      ),
      shirt => move(
        y: -.11 * lift,
        turn: .15 * sway,
        pivot: Alignment.topCenter,
      ),
      star => move(turn: .24 * sway, scale: 1 + .18 * steps),
      tote => move(turn: .25 * sway, pivot: Alignment.topCenter),
      flowers => move(
        turn: .19 * sway,
        scale: 1 + .06 * lift,
        pivot: Alignment.bottomCenter,
      ),
      coffee => CustomPaint(
        foregroundPainter: _CoffeeSteam(t, ink),
        child: move(y: -.05 * lift, turn: .09 * sway),
      ),
      car => move(x: -.13 * lift, y: -.04 * steps, turn: .05 * sway),
      cookie => move(y: -.08 * lift, turn: .34 * sway),
    };
  }
}

class _CoffeeSteam extends CustomPainter {
  const _CoffeeSteam(this.progress, this.ink);

  final double progress;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * .038;
    for (var i = 0; i < 2; i++) {
      final t = (progress - i * .18) / .82;
      if (t <= 0 || t >= 1) continue;
      final x = (.30 + i * .12) * w;
      final y = (.20 - .20 * t) * w;
      final bend = math.sin(2 * math.pi * t) * w * .08;
      paint.color = ink.withValues(alpha: .65 * math.sin(math.pi * t));
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..relativeCubicTo(bend, -.07 * w, -bend, -.12 * w, 0, -.21 * w),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CoffeeSteam old) =>
      old.progress != progress || old.ink != ink;
}

const _stickerCues = {
  _NoteSticker.car: [
    '轿车',
    '汽车',
    '开车',
    '自驾',
    '驾车',
    '打车',
    '出租车',
    '网约车',
    '拼车',
    '停车',
  ],
  _NoteSticker.coffee: ['咖啡', '下午茶', '拿铁', '美式'],
  _NoteSticker.cookie: ['曲奇', '饼干', '甜点', '甜品', '下午茶'],
  _NoteSticker.flowers: ['花店', '花束', '赏花', '鲜花', '送花', '约个见面', '约会'],
  _NoteSticker.sneaker: ['散步', '步行', '徒步', '走路', '慢行', '跑步'],
  _NoteSticker.tote: ['购物', '逛街', '超市', '买菜', '采购', '再买'],
  _NoteSticker.notebook: ['路线', '行程', '学习', '清单', '计划', '账单', '预算', '记账'],
};

final _sentenceBreak = RegExp(r'[，。；！？,;!?\n]');
final _discouraged = RegExp(r'避免|不宜|不要|不建议|不适合|不推荐|尽量别|不必|不喝|不开车|别开车');

({_NoteSticker main, _NoteSticker accent}) _stickersFor(
  FortuneNoteTopic topic,
  FortunePeriodSample sample,
) {
  final (summary, detail, defaults) = switch (topic) {
    FortuneNoteTopic.daily => (
      sample.outing.favorable,
      sample.outing.detail,
      [_NoteSticker.notebook, _NoteSticker.star],
    ),
    FortuneNoteTopic.wealth => (
      sample.finances.summary,
      sample.finances.detail,
      [_NoteSticker.notebook, _NoteSticker.tote],
    ),
    FortuneNoteTopic.romance => (
      sample.romance.summary,
      sample.romance.detail,
      [_NoteSticker.flowers, _NoteSticker.coffee],
    ),
    FortuneNoteTopic.outfit => (
      '',
      '',
      [_NoteSticker.shirt, _NoteSticker.star],
    ),
  };
  // Favor the displayed advice over its detail, skipping negative clauses.
  final matches = <_NoteSticker>{};
  for (final text in [summary, detail]) {
    final positive = text
        .split('忌')
        .first
        .split(_sentenceBreak)
        .where((phrase) => !_discouraged.hasMatch(phrase))
        .join(' ');
    for (final cue in _stickerCues.entries) {
      if (cue.value.any(positive.contains)) matches.add(cue.key);
    }
    if (matches.length >= 2) break;
  }
  matches.addAll(defaults);
  return (main: matches.first, accent: matches.elementAt(1));
}

// Mix 20% luminance into each channel, mapping black to a softened
// version of the note ink and white to the tinted paper edge.
ColorFilter _stickerPalette(FortunePaperTone tone) {
  final ink = Color.lerp(tone.noteInk, tone.notePaper, .22)!;
  final edge = Color.lerp(Colors.white, tone.notePaper, .22)!;
  final red = edge.r - ink.r;
  final green = edge.g - ink.g;
  final blue = edge.b - ink.b;
  // dart format off
  return ColorFilter.matrix([
    .84 * red,   .14 * red,   .02 * red,   0, 255 * ink.r,
    .04 * green, .94 * green, .02 * green, 0, 255 * ink.g,
    .04 * blue,  .14 * blue,  .82 * blue,  0, 255 * ink.b,
    0, 0, 0, 1, 0,
  ]);
  // dart format on
}

class _NoteStickers extends StatelessWidget {
  const _NoteStickers({
    required this.motion,
    required this.topic,
    required this.tone,
    required this.sample,
    required this.date,
  });

  final Animation<double>? motion;
  final FortuneNoteTopic topic;
  final FortunePaperTone tone;
  final FortunePeriodSample sample;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final stickers = _stickersFor(topic, sample);
    final english = context.uiLanguage == InterfaceLanguage.english;
    final scale = MediaQuery.textScalerOf(context).scale(23) / 23;
    // Keep the tilt stable throughout a swipe and when revisiting a saved note.
    final tilt = (fortuneDayOrdinal(date) % 5 - 2) * .035;
    final palette = _stickerPalette(tone);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, bounds) {
          final w = bounds.maxWidth;
          final h = bounds.maxHeight;
          final compact = w < 305;
          final mainSize = w * .175;
          final accentSize = w * .13;

          Widget place(
            _NoteSticker sticker,
            double x,
            double y,
            double size,
            double angle,
          ) {
            if (size < 23) return const SizedBox.shrink();
            return Positioned(
              left: x - size / 2,
              top: y - size / 2,
              width: size,
              height: size,
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: motion ?? kAlwaysDismissedAnimation,
                  builder: (context, art) {
                    final interval = sticker == stickers.main
                        ? const Interval(0, .78)
                        : const Interval(.22, 1);
                    final t = interval.transform(motion?.value ?? 0);
                    return sticker.animate(art!, t, size, tone.noteInk);
                  },
                  child: RepaintBoundary(
                    child: Transform.rotate(
                      angle: angle + tilt,
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: .35,
                          sigmaY: .35,
                        ),
                        child: ColorFiltered(
                          colorFilter: palette,
                          child: Image.asset(
                            sticker.asset,
                            excludeFromSemantics: true,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          // Long translations and large type need the full space around the portrait.
          if (english || scale > 1.05) {
            final headerOnLeft = topic == FortuneNoteTopic.outfit;
            final footerOnRight =
                headerOnLeft || topic == FortuneNoteTopic.romance;
            final headerRoom = (w - (english ? 172 : 108) * scale) / 2 - 24;
            final footerRoom = (w - (english ? 135 : 88) * scale) / 2 - 24;
            return Stack(
              children: [
                place(
                  stickers.main,
                  w * (headerOnLeft ? .14 : .86),
                  headerOnLeft ? 65 : 49,
                  math.min(mainSize, headerRoom),
                  headerOnLeft ? -.2 : .14,
                ),
                place(
                  stickers.accent,
                  w * (footerOnRight ? .86 : .14),
                  h - 30,
                  math.min(accentSize, footerRoom),
                  footerOnRight ? .13 : -.17,
                ),
              ],
            );
          }

          // Anchor each pair in the open areas around its own text and callouts.
          final pair = switch (topic) {
            FortuneNoteTopic.daily => [
              place(
                stickers.main,
                w * .86,
                compact ? 52 : math.max(182.0, h * .46),
                mainSize,
                -.15,
              ),
              place(stickers.accent, w * .218, h - w * .098, accentSize, .19),
            ],
            FortuneNoteTopic.outfit => [
              place(stickers.main, w * .14, 76, mainSize, -.21),
              place(
                stickers.accent,
                w * (compact ? .855 : .81),
                compact ? 144 : h * .47,
                accentSize,
                .16,
              ),
            ],
            FortuneNoteTopic.wealth => [
              place(stickers.main, w * .84, 56, mainSize * .87, .20),
              place(stickers.accent, w * .205, h * .85, accentSize, -.24),
            ],
            FortuneNoteTopic.romance => [
              place(
                stickers.main,
                w * .21,
                math.max(154.0, h * .40),
                compact ? w * .15 : mainSize,
                -.24,
              ),
              place(
                stickers.accent,
                w * .855,
                h - w * .12,
                accentSize * 1.1,
                .11,
              ),
            ],
          };
          return Stack(children: pair);
        },
      ),
    );
  }
}
