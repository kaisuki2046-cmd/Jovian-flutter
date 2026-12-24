import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/report_glass_surface.dart' show reportModuleGap;
import '../model/fortune_note_content.dart';
import 'fortune_lucky_color_swatches.dart';

part 'fortune_note_frame.dart';
part 'fortune_note_illustration.dart';
part 'fortune_note_stickers.dart';

const _noteHorizontalPadding = 15.0;

class FortuneNoteLayout {
  FortuneNoteLayout.of(BuildContext context, double deckWidth)
    : width = math.min(374.0, deckWidth * .89) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    height = width * 1.20 + 16 + math.max(0, scale - 1) * 350;
    sideOverhang = ((deckWidth - width) / 2 + sideBleed - 3).clamp(0.0, 28.0);
  }

  static const sideBleed = 11.0;
  static const stageInset = reportModuleGap;
  final double width;
  late final double height;
  late final double sideOverhang;

  double get stageHeight => height + 2 * stageInset;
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
    required this.luckyColors,
    this.sideOverhang = 0,
    this.assistantMaxHeight = double.infinity,
    this.mouseCursor = SystemMouseCursors.click,
    this.stickerMotion,
    this.dateLine,
    this.footer,
  });

  final DateTime date;
  final FortuneNoteTopic topic;
  final FortunePaperTone tone;
  final FortunePeriodSample sample;
  final List<FortuneLuckyColor> luckyColors;
  final VoidCallback? onOpen;
  final double sideOverhang;
  final double assistantMaxHeight;
  final MouseCursor mouseCursor;
  final Animation<double>? stickerMotion;
  final Widget? dateLine;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xff262825);
    final accent = tone.noteInk;
    return FortuneNotePaper(
      topic: topic,
      tone: tone,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onOpen,
          mouseCursor: mouseCursor,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: _NoteStickers(
                  motion: stickerMotion,
                  topic: topic,
                  tone: tone,
                  sample: sample,
                  date: date,
                ),
              ),
              Padding(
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
                    _CalendarDate(
                      date: date,
                      topic: topic,
                      ink: accent,
                      dateLine: dateLine,
                    ),
                    if (topic == FortuneNoteTopic.outfit)
                      FortuneLuckyColorSwatches(
                        colors: luckyColors,
                        artworkHeight: 64,
                        labelColor: accent,
                      )
                    else
                      _NoteSummary(
                        topic: topic,
                        sample: sample,
                        ink: ink,
                        accent: accent,
                      ),
                    Expanded(
                      child: _CalendarNotes(
                        date: date,
                        topic: topic,
                        accent: accent,
                        calloutOutset: _noteHorizontalPadding + sideOverhang,
                        assistantMaxHeight: assistantMaxHeight,
                      ),
                    ),
                    footer ??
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
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarDate extends StatelessWidget {
  const _CalendarDate({
    required this.date,
    required this.topic,
    required this.ink,
    required this.dateLine,
  });

  final Widget? dateLine;
  final DateTime date;
  final FortuneNoteTopic topic;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final english = context.uiLanguage == InterfaceLanguage.english;
    final caption = MaterialLocalizations.of(context).formatMediumDate(date);

    return Padding(
      padding: EdgeInsets.only(
        bottom: topic == FortuneNoteTopic.outfit ? 7 : 0,
      ),
      child: Column(
        spacing: 5,
        children: [
          UiText(
            topic.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink,
              fontSize: 23,
              height: 1.2,
              letterSpacing: english ? 0 : 1.7,
              fontWeight: FontWeight.w800,
            ),
          ),
          dateLine ??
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

class _NoteSummary extends StatelessWidget {
  const _NoteSummary({
    required this.topic,
    required this.sample,
    required this.ink,
    required this.accent,
  });

  final FortuneNoteTopic topic;
  final FortunePeriodSample sample;
  final Color ink;
  final Color accent;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 272,
      child: CustomPaint(
        key: const ValueKey('destiny-note-summary-frame'),
        painter: _NoteFramePainter(topic),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 11),
          child: LayoutBuilder(builder: _buildText),
        ),
      ),
    ),
  );

  Widget _buildText(BuildContext context, BoxConstraints bounds) {
    // Size every frame for the same 12 characters, including 宜/忌,
    // with room for the label gap and a little rounding at the edges.
    final fontSize = ((bounds.maxWidth - 10) / 12).clamp(14.0, 17.0);
    final style = TextStyle(
      color: accent,
      fontSize: fontSize,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    );
    if (topic == FortuneNoteTopic.daily) {
      return _CalendarOutings(advice: sample.outing, ink: ink, style: style);
    }
    final text = context.uiLabel(
      topic == FortuneNoteTopic.wealth
          ? sample.finances.summary
          : sample.romance.summary,
    );
    // Break between clauses before a final particle wraps onto its own line.
    final em = MediaQuery.textScalerOf(context).scale(fontSize);
    final wrap = text.contains('，') && text.length * em > bounds.maxWidth;
    return Text(
      wrap ? text.replaceFirst('，', '，\n') : text,
      textAlign: TextAlign.start,
      style: style,
    );
  }
}

class _CalendarOutings extends StatelessWidget {
  const _CalendarOutings({
    required this.advice,
    required this.ink,
    required this.style,
  });

  final FortuneOutingAdvice advice;
  final Color ink;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final avoidStyle = style.copyWith(color: const Color(0xff84483f));
    const key = ValueKey('destiny-note-outings');
    final body = style.copyWith(color: ink);
    // An inline label lets wrapped English advice use the full frame width.
    if (context.uiLanguage == InterfaceLanguage.english) {
      return Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          for (final (label, text, labelStyle) in [
            ('Do', advice.favorable, style),
            ('Skip', advice.unfavorable, avoidStyle),
          ])
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$label  ', style: labelStyle),
                  TextSpan(text: context.uiLabel(text)),
                ],
              ),
              style: body,
            ),
        ],
      );
    }
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        for (final (label, text, labelStyle) in [
          ('宜', advice.favorable, style),
          ('忌', advice.unfavorable, avoidStyle),
        ])
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(label, style: labelStyle),
              Expanded(child: UiText(text, style: body)),
            ],
          ),
      ],
    );
  }
}

class _CalendarNotes extends StatelessWidget {
  const _CalendarNotes({
    required this.date,
    required this.topic,
    required this.accent,
    required this.calloutOutset,
    required this.assistantMaxHeight,
  });

  final DateTime date;
  final FortuneNoteTopic topic;
  final Color accent;
  final double calloutOutset;
  final double assistantMaxHeight;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xff242722);
    const body = TextStyle(
      color: ink,
      fontSize: 13,
      height: 1.22,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    );
    final label = body.copyWith(
      color: Color.lerp(accent, ink, .2),
      fontWeight: FontWeight.w700,
    );
    final tips = switch (topic) {
      FortuneNoteTopic.daily => null,
      FortuneNoteTopic.outfit => (
        left: ('主色', '今天的上衣就选它啦！'),
        right: ('搭配', '用浅色内搭或小配饰提亮。'),
      ),
      FortuneNoteTopic.wealth => (
        left: ('账单', '看看有没有重复扣费。'),
        right: ('购物', '想买的先放进心愿单吧。'),
      ),
      FortuneNoteTopic.romance => (
        left: ('开场', '先说声嗨，聊两句吧。'),
        right: ('见面', '要不要一起喝杯咖啡？'),
      ),
    };

    Widget callout(
      (String, String) tip, {
      required bool left,
      required double width,
    }) {
      final (title, message) = tip;
      Widget text = UiText(message, style: body);
      if (context.uiLanguage == InterfaceLanguage.chinese) {
        // Balance the two short lines without changing the translation key.
        final columns = (message.length / 2).ceil();
        final em = MediaQuery.textScalerOf(context).scale(body.fontSize!);
        text = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: columns * em + 1),
          child: text,
        );
      }
      return Positioned(
        key: left
            ? const ValueKey('destiny-note-left-callouts')
            : const ValueKey('destiny-note-right-callouts'),
        left: left ? -calloutOutset : null,
        right: left ? null : -calloutOutset,
        top: 0,
        bottom: 0,
        width: width,
        child: Align(
          alignment: Alignment(0, left ? -.07 : .35),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: width,
              child: CustomPaint(
                painter: _CalendarBubble(
                  tailOnLeft: !left,
                  fill: left
                      ? const Color(0xfff9faef)
                      : const Color(0xffa4d7f2),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    7,
                    6,
                    7,
                    6 + _CalendarBubble.tailHeight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 3,
                    children: [
                      UiText(title, style: label),
                      text,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, bounds) {
        final paperWidth = bounds.maxWidth + 2 * _noteHorizontalPadding;
        // Fit five characters at 13 logical pixels, even on a narrow phone.
        // Keep the portrait in the same position on all four sheets.
        final calloutWidth = (paperWidth * .29).clamp(80.0, 104.0);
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
            if (tips != null) ...[
              callout(tips.left, left: true, width: calloutWidth),
              callout(tips.right, left: false, width: calloutWidth),
            ],
          ],
        );
      },
    );
  }
}

class FortuneNotePaper extends StatelessWidget {
  const FortuneNotePaper({
    super.key,
    required this.topic,
    required this.tone,
    this.child,
  });

  final FortuneNoteTopic topic;
  final FortunePaperTone tone;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PaperPainter(
      topic,
      tone,
      Theme.of(context).brightness == Brightness.dark,
      foreground: child != null,
    ),
    child: child,
  );
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter(
    this.topic,
    this.tone,
    this.dark, {
    required this.foreground,
  });

  final FortuneNoteTopic topic;
  final FortunePaperTone tone;
  final bool dark;
  final bool foreground;

  Path _paperOutline(Size size) {
    final w = size.width;
    final h = size.height;
    final sheet = Path()..moveTo(0, 0);
    if (topic == FortuneNoteTopic.wealth) {
      // Open slots cut through the paper so the sheet below shows through.
      final count = (w / 33).round();
      final pitch = w / (count + 1);
      for (var i = 1; i <= count; i++) {
        final x = i * pitch;
        sheet
          ..lineTo(x - 2, 0)
          ..lineTo(x - 2, 9)
          ..lineTo(x - 5, 9)
          ..lineTo(x - 5, 17)
          ..lineTo(x + 5, 17)
          ..lineTo(x + 5, 9)
          ..lineTo(x + 2, 9)
          ..lineTo(x + 2, 0);
      }
    }
    sheet
      ..lineTo(w, 0)
      ..lineTo(w, h);
    if (topic == FortuneNoteTopic.romance) {
      final edge = math.Random(13);
      for (var x = w - 4; x > 0; x -= 3 + edge.nextDouble() * 6) {
        sheet.lineTo(x, h - 3 - edge.nextDouble() * 3 + x / w * 4);
      }
      sheet.lineTo(0, h - 4);
    } else {
      sheet.lineTo(0, h);
    }
    return sheet..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 20 || h < 20) return;
    final sheet = _paperOutline(size);
    final paper = tone.notePaper;
    final ink = tone.noteInk;
    final rect = Offset.zero & size;
    final showBackingSheet = topic == FortuneNoteTopic.romance && foreground;
    canvas.drawPath(
      sheet.shift(const Offset(1, 5)),
      Paint()
        ..color = const Color(0xff26202e).withValues(alpha: dark ? .42 : .17)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    if (showBackingSheet) {
      canvas.save();
      canvas.translate(w / 2, h / 2 + 3);
      canvas.rotate(-.025);
      canvas.translate(-w / 2, -h / 2);
      canvas.drawPath(
        sheet,
        Paint()..color = Color.lerp(paper, tone.accent, .34)!,
      );
      canvas.restore();
    }
    canvas.drawPath(
      sheet.shift(const Offset(1, 2.5)),
      Paint()..color = ink.withValues(alpha: .22),
    );
    canvas.drawPath(
      sheet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(paper, Colors.white, .32)!,
            paper,
            Color.lerp(paper, ink, .034)!,
          ],
          stops: const [0, .35, 1],
        ).createShader(rect),
    );
    if (!foreground) return;
    final random = math.Random(23);
    final grain = Paint()..color = ink.withValues(alpha: .08);
    for (var i = 0; i < 360; i++) {
      final point = Offset(
        5 + random.nextDouble() * (w - 10),
        19 + random.nextDouble() * (h - 26),
      );
      canvas.drawCircle(point, .12 + random.nextDouble() * .43, grain);
    }
    switch (topic) {
      case FortuneNoteTopic.outfit:
        _drawRules(canvas, size, tone.accent.withValues(alpha: .26), 92);
        _drawTape(canvas, w);
      case FortuneNoteTopic.wealth:
        _drawRules(canvas, size, const Color(0x555588b5), 94);
      case FortuneNoteTopic.daily:
        _drawRules(
          canvas,
          size,
          tone.accent.withValues(alpha: .32),
          89,
          fullWidth: true,
        );
        // Keep the margin outside the text column on narrow screens.
        final margin = math.min(w * .095, math.max(11.0, (w - 232) / 2));
        canvas.drawLine(
          Offset(margin, 0),
          Offset(margin, h),
          Paint()
            ..color = const Color(0x9cd36769)
            ..strokeWidth = .9,
        );
      case FortuneNoteTopic.romance:
        _drawClip(canvas, w * .14);
    }
  }

  void _drawRules(
    Canvas canvas,
    Size size,
    Color color,
    double start, {
    bool fullWidth = false,
  }) {
    final inset = fullWidth ? 0.0 : size.width * .065;
    final pen = Paint()
      ..color = color
      ..strokeWidth = .8;
    for (var y = start; y < size.height - 35; y += 31) {
      canvas.drawLine(Offset(inset, y), Offset(size.width - inset, y), pen);
    }
  }

  void _drawTape(Canvas canvas, double width) {
    final half = width * .19;
    canvas.save();
    canvas.translate(width / 2, 0);
    canvas.rotate(-.035);
    final tape = Path()
      ..moveTo(-half, -15)
      ..lineTo(half, -15);
    final edge = math.Random(5);
    for (var y = -14.0; y < 16; y += 2) {
      tape.lineTo(half - edge.nextDouble() * 2.5, y);
    }
    tape
      ..lineTo(half, 16)
      ..lineTo(-half, 16);
    for (var y = 15.0; y > -15; y -= 2) {
      tape.lineTo(-half + edge.nextDouble() * 2.5, y);
    }
    tape.close();
    canvas.drawPath(tape, Paint()..color = const Color(0xb7e6c589));
    canvas.save();
    canvas.clipPath(tape);
    canvas.rotate(.035);
    canvas.drawRect(
      Rect.fromLTRB(-half - 1, 0, half + 1, 20),
      Paint()..color = const Color(0x33936427),
    );
    canvas.restore();
    canvas.restore();
  }

  void _drawClip(Canvas canvas, double x) {
    canvas.save();
    canvas.translate(x, 0);
    canvas.rotate(.055);
    final clip = Path()
      ..moveTo(-8, 0)
      ..lineTo(-8, -4)
      ..cubicTo(-8, -15, 8, -15, 8, -4)
      ..lineTo(8, 33)
      ..cubicTo(8, 41, -3, 41, -3, 33)
      ..lineTo(-3, 6);
    final wire = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      clip.shift(const Offset(1, 1.5)),
      wire
        ..color = const Color(0x44543138)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .8),
    );
    canvas.drawPath(
      clip,
      wire
        ..maskFilter = null
        ..color = const Color(0xffc55530),
    );
    canvas.drawPath(
      clip.shift(const Offset(-.4, -.4)),
      wire
        ..color = const Color(0xffffac72)
        ..strokeWidth = .8,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.topic != topic ||
      old.tone != tone ||
      old.dark != dark ||
      old.foreground != foreground;
}
