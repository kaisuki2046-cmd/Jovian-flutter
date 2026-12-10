import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/fortune_note_content.dart';
import 'fortune_period_overview.dart' show FortuneColorDot;

part 'fortune_note_illustration.dart';

const _noteHorizontalPadding = 15.0;

class FortuneNoteLayout {
  FortuneNoteLayout.of(BuildContext context, double deckWidth)
    : width = math.min(374.0, deckWidth * .89) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    height = width * 1.20 + 16 + math.max(0, scale - 1) * 350;
    sideOverhang = ((deckWidth - width) / 2 + sideBleed - 3).clamp(0.0, 28.0);
  }

  static const sideBleed = 11.0;
  final double width;
  late final double height;
  late final double sideOverhang;

  double get stageHeight => height + 52;
  Size get previewSize => Size(width + 2 * sideOverhang + 8, stageHeight);
}

class FortuneNoteSheet extends StatelessWidget {
  const FortuneNoteSheet({
    super.key,
    required this.date,
    this.topic = FortuneNoteTopic.daily,
    required this.tone,
    required this.sample,
    required this.onOpen,
    this.luckyColors = dailyFortuneColors,
    this.sideOverhang = 0,
    this.assistantMaxHeight = double.infinity,
    this.mouseCursor = SystemMouseCursors.click,
  });

  final DateTime date;
  final FortuneNoteTopic topic;
  final FortunePaperTone tone;
  final FortunePeriodSample sample;
  final List<FortuneLuckyColor> luckyColors;
  final VoidCallback onOpen;
  final double sideOverhang;
  final double assistantMaxHeight;
  final MouseCursor mouseCursor;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xff262825);
    final accent = tone.noteInk;
    return FortuneNotePaper(
      tone: tone,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onOpen,
          mouseCursor: mouseCursor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              _noteHorizontalPadding,
              24,
              _noteHorizontalPadding,
              12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                _CalendarDate(date: date, title: topic.label, ink: accent),
                if (topic == FortuneNoteTopic.daily)
                  _CalendarOutings(
                    advice: sample.outing,
                    ink: ink,
                    accent: accent,
                  )
                else if (topic == FortuneNoteTopic.outfit)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      for (final shade in luckyColors)
                        Column(
                          spacing: 4,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 58,
                              height: 28,
                              decoration: BoxDecoration(
                                color: shade.color,
                                border: Border.all(
                                  color: accent.withValues(alpha: .27),
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            UiText(
                              shade.label,
                              style: TextStyle(color: accent, fontSize: 13),
                            ),
                          ],
                        ),
                    ],
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: UiText(
                      topic == FortuneNoteTopic.wealth
                          ? sample.finances.summary
                          : sample.romance.summary,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: accent,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                Expanded(
                  child: _CalendarNotes(
                    sample: sample,
                    date: date,
                    topic: topic,
                    luckyColors: luckyColors,
                    accent: accent,
                    calloutOutset: _noteHorizontalPadding + sideOverhang,
                    assistantMaxHeight: assistantMaxHeight,
                  ),
                ),
                UiText(
                  '点击查看详细',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ink.withValues(alpha: .72),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarDate extends StatelessWidget {
  const _CalendarDate({
    required this.date,
    required this.title,
    required this.ink,
  });

  final DateTime date;
  final String title;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final english = context.uiLanguage == InterfaceLanguage.english;
    final caption = MaterialLocalizations.of(context).formatMediumDate(date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Column(
        spacing: 5,
        children: [
          UiText(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink,
              fontSize: 23,
              height: 1.2,
              letterSpacing: english ? 0 : 1.7,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            caption,
            key: const ValueKey('destiny-note-date'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink.withValues(alpha: .84),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarOutings extends StatelessWidget {
  const _CalendarOutings({
    required this.advice,
    required this.ink,
    required this.accent,
  });

  final FortuneOutingAdvice advice;
  final Color ink;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final english = context.uiLanguage == InterfaceLanguage.english;
    const avoidInk = Color(0xff84483f);
    return Center(
      child: IntrinsicWidth(
        key: const ValueKey('destiny-note-outings'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            for (final (label, text, color) in [
              (english ? 'Do' : '宜', advice.favorable, accent),
              (english ? 'Skip' : '忌', advice.unfavorable, avoidInk),
            ])
              Row(
                spacing: 8,
                children: [
                  SizedBox(
                    width: english ? 43 : 27,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: color,
                          fontSize: 25,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: UiText(
                      text,
                      style: TextStyle(
                        color: ink,
                        fontSize: 17,
                        height: 1.24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CalendarNotes extends StatelessWidget {
  const _CalendarNotes({
    required this.sample,
    required this.date,
    required this.topic,
    required this.luckyColors,
    required this.accent,
    required this.calloutOutset,
    required this.assistantMaxHeight,
  });

  final FortunePeriodSample sample;
  final DateTime date;
  final FortuneNoteTopic topic;
  final List<FortuneLuckyColor> luckyColors;
  final Color accent;
  final double calloutOutset;
  final double assistantMaxHeight;

  @override
  Widget build(BuildContext context) {
    final outline = accent.withValues(alpha: .38);
    const panel = Color(0xfffaf5ec);
    const ink = Color(0xff242722);
    const body = TextStyle(
      color: ink,
      fontSize: 14.5,
      height: 1.15,
      fontWeight: FontWeight.w600,
    );
    final label = body.copyWith(
      color: accent,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    Widget callout(String title, Widget content, {bool tailOnLeft = false}) =>
        CustomPaint(
          painter: _CalendarBubble(
            fill: panel,
            outline: outline,
            tailOnLeft: tailOnLeft,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              tailOnLeft ? 12 : 7,
              7,
              tailOnLeft ? 7 : 11,
              7,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 3,
              children: [
                UiText(title, style: label),
                content,
              ],
            ),
          ),
        );

    Widget fitCallouts(Widget child, double width, Alignment alignment) =>
        Align(
          alignment: alignment,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(width: width, child: child),
          ),
        );

    Widget tip(String title, String message, {bool tailOnLeft = false}) =>
        callout(title, UiText(message, style: body), tailOnLeft: tailOnLeft);
    final left = switch (topic) {
      FortuneNoteTopic.daily => [
        tip('桃花运', sample.romance.summary),
        tip('财运', sample.finances.summary),
      ],
      FortuneNoteTopic.outfit => [tip('主色', '今天把主色穿在上衣上。')],
      FortuneNoteTopic.wealth => [tip('账单', '看看有没有重复扣费。')],
      FortuneNoteTopic.romance => [tip('开场', '发一句轻松的问候吧。')],
    };
    final right = switch (topic) {
      FortuneNoteTopic.daily => callout(
        '幸运色',
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            for (final color in luckyColors)
              Row(
                spacing: 3,
                children: [
                  FortuneColorDot(color: color.color, border: outline),
                  Expanded(child: UiText(color.label, style: body)),
                ],
              ),
          ],
        ),
        tailOnLeft: true,
      ),
      FortuneNoteTopic.outfit => tip('搭配', '用浅色内搭或配饰提亮。', tailOnLeft: true),
      FortuneNoteTopic.wealth => tip('购物', '想买的先放进清单。', tailOnLeft: true),
      FortuneNoteTopic.romance => tip('见面', '有空就约杯咖啡。', tailOnLeft: true),
    };

    return LayoutBuilder(
      builder: (context, bounds) {
        final paperWidth = bounds.maxWidth + 2 * _noteHorizontalPadding;
        final calloutWidth = math.min(104.0, paperWidth * .26);
        final portraitInset = math.max(0.0, calloutWidth - calloutOutset + 3);
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              left: portraitInset,
              right: portraitInset,
              child: Center(
                child: SizedBox(
                  key: const ValueKey('destiny-note-assistant'),
                  width: double.infinity,
                  height: math.min(bounds.maxHeight, assistantMaxHeight),
                  child: CustomPaint(
                    painter: _CalendarAssistant(
                      variant: _assistantVariant(date, topic),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              key: const ValueKey('destiny-note-left-callouts'),
              left: -calloutOutset,
              top: -4,
              bottom: -4,
              width: calloutWidth,
              child: fitCallouts(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: left,
                ),
                calloutWidth,
                const Alignment(0, -.07),
              ),
            ),
            Positioned(
              key: const ValueKey('destiny-note-right-callouts'),
              right: -calloutOutset,
              top: 0,
              bottom: 0,
              width: calloutWidth,
              child: fitCallouts(right, calloutWidth, const Alignment(0, .35)),
            ),
          ],
        );
      },
    );
  }
}

class FortuneNotePaper extends StatelessWidget {
  const FortuneNotePaper({super.key, required this.tone, this.child});

  final FortunePaperTone tone;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PaperPainter(
      tone,
      Theme.of(context).brightness == Brightness.dark,
    ),
    child: child,
  );
}

class FortuneNotePin extends StatelessWidget {
  const FortuneNotePin({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: const Size(44, 46),
      painter: _GlassPushPin(
        dark: Theme.of(context).brightness == Brightness.dark,
      ),
    ),
  );
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.tone, this.dark);

  final FortunePaperTone tone;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 20 || h < 20) return;
    final paper = tone.notePaper;
    final ink = tone.noteInk;
    final sheet = Path()
      ..moveTo(1, 1.5)
      ..lineTo(w - 3, .5)
      ..quadraticBezierTo(w - 1, h * .54, w - 1, h - 5)
      ..quadraticBezierTo(w * .6, h + 1, 2, h - 1.5)
      ..quadraticBezierTo(0, h * .52, 1, 1.5)
      ..close();
    final rect = Offset.zero & size;
    canvas.drawPath(
      sheet.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0xff22251e).withValues(alpha: dark ? .53 : .23)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.5),
    );
    canvas.drawPath(
      sheet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(paper, Colors.white, .43)!,
            Color.lerp(paper, Colors.white, .28)!,
            Color.lerp(paper, Colors.white, .08)!,
            paper,
            Color.lerp(paper, Colors.black, .028)!,
          ],
          stops: const [0, .115, .145, .63, 1],
        ).createShader(rect),
    );
    final random = math.Random(23);
    final grain = Paint()..color = ink.withValues(alpha: .08);
    for (var i = 0; i < 360; i++) {
      final point = Offset(
        5 + random.nextDouble() * (w - 10),
        6 + random.nextDouble() * (h - 12),
      );
      canvas.drawCircle(point, .12 + random.nextDouble() * .43, grain);
    }
    canvas.drawPath(
      Path()
        ..moveTo(2, h - 1.3)
        ..quadraticBezierTo(w * .58, h + .9, w - 1.5, h - 5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: .16),
    );
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.tone != tone || old.dark != dark;
}

class _GlassPushPin extends CustomPainter {
  const _GlassPushPin({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, 0);
    final shade = dark ? const Color(0x990a1013) : const Color(0x88646762);
    final rim = dark ? const Color(0x9bd8ddd8) : const Color(0x8a626b68);

    canvas.drawOval(
      const Rect.fromLTWH(-12, 34, 26, 6),
      Paint()
        ..color = shade.withValues(alpha: .26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
    );

    void fill(Path path, Gradient gradient) {
      canvas.drawPath(
        path,
        Paint()..shader = gradient.createShader(path.getBounds()),
      );
    }

    void stroke(Path path, Color color, double width) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    final base = Path()
      ..moveTo(-6, 24)
      ..cubicTo(-10.8, 25.3, -13.2, 29, -13, 33.6)
      ..cubicTo(-12.5, 39.6, 12.7, 40, 13, 33.5)
      ..cubicTo(13.4, 29, 10.6, 25.3, 6, 24)
      ..close();
    fill(
      base,
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          shade,
          const Color(0xbdffffff),
          const Color(0x076b695d),
          shade,
        ],
        stops: [0, .29, .55, 1],
      ),
    );
    stroke(base, rim, .65);

    final baseBevel = Path()
      ..moveTo(-12.5, 31.5)
      ..cubicTo(-9.8, 37.3, 8.3, 37.6, 12.4, 31.2)
      ..lineTo(12.7, 34.3)
      ..cubicTo(10, 39.8, -10.6, 39.1, -12.7, 34.3)
      ..close();
    fill(
      baseBevel,
      LinearGradient(
        colors: [
          const Color(0xd9ffffff),
          shade,
          const Color(0x44f7f2df),
          const Color(0xe7ffffff),
          shade,
        ],
        stops: [0, .22, .5, .79, 1],
      ),
    );

    final stem = Path()
      ..moveTo(-6.4, 19.7)
      ..cubicTo(-4.8, 23, -3.3, 24, -6, 27.5)
      ..cubicTo(-9.5, 32.9, 8.9, 33.2, 6, 27.5)
      ..cubicTo(3.2, 24, 4.8, 23, 6.4, 19.7)
      ..close();
    fill(
      stem,
      LinearGradient(
        colors: [shade, const Color(0xc7ffffff), const Color(0x00ffffff), rim],
        stops: [0, .22, .51, 1],
      ),
    );
    stroke(stem, rim, .55);
    stroke(
      Path()
        ..moveTo(7.8, 26.2)
        ..cubicTo(12, 30.3, 5.7, 33.5, -.8, 33.4),
      const Color(0xe6fffdfa),
      1.15,
    );

    final head = Path()..addOval(const Rect.fromLTRB(-11.8, 2, 11.8, 24.3));
    fill(
      head,
      RadialGradient(
        center: const Alignment(-.19, -.22),
        radius: .67,
        colors: [const Color(0x07fffef7), const Color(0x0a969d95), rim],
        stops: const [0, .59, 1],
      ),
    );
    fill(
      Path()
        ..moveTo(-10.9, 16.4)
        ..cubicTo(-7, 20.2, 5.9, 22.1, 11, 16.5)
        ..cubicTo(8.8, 25.4, -7, 27.9, -10.9, 16.4)
        ..close(),
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0x00686d64), shade, const Color(0xd7ffffff)],
        stops: const [0, .55, 1],
      ),
    );
    stroke(head, rim, .7);
    stroke(
      Path()
        ..moveTo(-8.6, 7.1)
        ..quadraticBezierTo(-4.2, 2.2, 2.4, 3.4),
      const Color(0xd6fffffc),
      .8,
    );
    final highlight = Paint()..color = const Color(0xf4fffffa);
    canvas.drawOval(const Rect.fromLTWH(-6.5, 7.1, 2.2, 3.6), highlight);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2.9, 15.8, 2, 2.5),
        const Radius.circular(.6),
      ),
      highlight..color = const Color(0xb9fffefc),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassPushPin old) => old.dark != dark;
}
