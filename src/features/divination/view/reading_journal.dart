import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';

const journalHand = TextStyle(
  fontFamily: 'JovianJournal',
  fontFamilyFallback: ['JovianSansSC'],
  fontWeight: FontWeight.w400,
  letterSpacing: .15,
);

// Both bundled fonts only provide regular weight. Reinforce the strokes
// symmetrically without blurring the text or changing the line breaks.
TextStyle journalEmphasis(Color ink) {
  final edge = ink.withValues(alpha: .52);
  return TextStyle(
    fontWeight: FontWeight.w500,
    shadows: [
      Shadow(color: edge, offset: const Offset(-.14, 0)),
      Shadow(color: edge, offset: const Offset(.14, 0)),
    ],
  );
}

TextStyle journalHeading(BuildContext context) =>
    journalHand.merge(journalEmphasis(Theme.of(context).colorScheme.onSurface));

Color journalRule(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface.withValues(
      alpha: Theme.of(context).brightness == Brightness.dark ? .29 : .26,
    );

class JournalDate extends StatelessWidget {
  const JournalDate(this.date, {super.key});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final local = date.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    final day = context.uiLanguage == InterfaceLanguage.chinese
        ? '周${'一二三四五六日'[local.weekday - 1]}'
        : const [
            'Mon',
            'Tue',
            'Wed',
            'Thu',
            'Fri',
            'Sat',
            'Sun',
          ][local.weekday - 1];
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '${local.year}.${two(local.month)}.${two(local.day)}  $day',
        key: const ValueKey('report-date'),
        style: journalHeading(context).copyWith(fontSize: 16),
      ),
    );
  }
}

class JournalWriting extends StatelessWidget {
  const JournalWriting({
    super.key,
    required this.child,
    this.tinted = true,
    required this.figureWidth,
  });

  final Widget child;
  final bool tinted;
  final double figureWidth;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // One piece of paper behind the whole column, including the space between rows.
    return Stack(
      children: [
        Positioned.fill(
          left: figureWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tinted
                  ? const Color(
                      0xffffdf64,
                    ).withValues(alpha: dark ? .0225 : .055)
                  : null,
              border: Border(
                left: BorderSide(color: journalRule(context), width: .8),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class JournalEntry extends StatelessWidget {
  static const figureGap = 12.0;

  const JournalEntry({
    super.key,
    required this.figure,
    required this.width,
    required this.title,
    required this.index,
    required this.open,
    required this.writing,
  });

  final Widget figure;
  final double width;
  final String title;
  final int index;
  final bool open;
  final List<Widget> writing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = journalHeading(context).copyWith(fontSize: 19);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 9, figureGap, 9),
            child: SizedBox(width: width, child: figure),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 2, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        CustomPaint(
                          size: const Size.square(14),
                          painter: _Tick(theme.colorScheme.onSurface, open),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: UiText(title, style: titleStyle),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          (index + 1).toString().padLeft(2, '0'),
                          style: journalHand.copyWith(
                            fontSize: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...writing,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tick extends CustomPainter {
  const _Tick(this.ink, this.checked);
  final Color ink;
  final bool checked;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = ink.withValues(alpha: .54)
      ..strokeWidth = .8
      ..style = PaintingStyle.stroke;
    canvas.drawOval((Offset.zero & size).deflate(.7), pen);
    if (!checked) return;
    final mark = Path()
      ..moveTo(3.8, 5.7)
      ..quadraticBezierTo(5, 7, 6.8, 10)
      ..quadraticBezierTo(11, 4, 16, 1.5)
      ..quadraticBezierTo(11, 7, 6.9, 11.3)
      ..quadraticBezierTo(4.2, 9.3, 3.8, 5.7);
    canvas.drawPath(mark, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Tick old) => old.ink != ink || old.checked != checked;
}

class JournalMemo extends StatelessWidget {
  const JournalMemo({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MemoPaper(
      journalRule(context),
      Theme.of(context).colorScheme.onSurface,
    ),
    child: Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 41),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'tips',
            style: journalHeading(context).copyWith(fontSize: 18, height: 1.35),
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    ),
  );
}

class _MemoPaper extends CustomPainter {
  const _MemoPaper(this.rule, this.ink);
  final Color rule, ink;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = rule
      ..strokeWidth = .8;
    canvas.drawLine(Offset.zero, Offset(size.width, 0), pen);
    pen
      ..strokeWidth = .55
      ..color = rule.withValues(alpha: rule.a * .56);
    for (double x = 2; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, x < 60 ? 38 : 15), Offset(x, size.height), pen);
    }

    // The two little pen sketches sign off the page, away from the diagrams.
    canvas.save();
    canvas.translate(size.width - 70, size.height - 31);
    final cat = Path()
      ..moveTo(3, 10)
      ..lineTo(5, 1)
      ..quadraticBezierTo(6, 0, 10, 5)
      ..quadraticBezierTo(15, 4, 19, 5)
      ..quadraticBezierTo(24, -1, 24.5, 1)
      ..lineTo(26, 10)
      ..cubicTo(35, 27, -5, 27, 3, 10)
      ..close();
    final face = Paint()
      ..color = ink
      ..strokeWidth = 1.15
      ..strokeJoin = StrokeJoin.round;
    final eyes = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.4;
    for (final fill in [false, true]) {
      face.style = fill ? PaintingStyle.fill : PaintingStyle.stroke;
      canvas.drawPath(cat, face);
      eyes.color = !fill
          ? ink
          : ink.computeLuminance() < .4
          ? Colors.white
          : Colors.black;
      for (final x in [10.0, 19.0]) {
        canvas.drawLine(Offset(x, 11), Offset(x + .1, 13.5), eyes);
      }
      canvas.translate(34, 0);
      canvas.rotate(-.045);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MemoPaper old) => old.rule != rule || old.ink != ink;
}
