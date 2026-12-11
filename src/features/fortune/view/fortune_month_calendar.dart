import 'dart:math' as math;

import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'fortune_period_palette.dart';

class FortuneMonthCalendar extends StatefulWidget {
  const FortuneMonthCalendar({super.key, required this.today});

  final DateTime today;

  @override
  State<FortuneMonthCalendar> createState() => _FortuneMonthCalendarState();
}

class _FortuneMonthCalendarState extends State<FortuneMonthCalendar> {
  DateTime? _browsedMonth;

  void _moveMonth(DateTime month, int step) {
    final next = DateTime.utc(month.year, month.month + step);
    final today = widget.today;
    setState(() {
      _browsedMonth = DateUtils.isSameMonth(next, today) ? null : next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);
    final today = widget.today;
    final month = _browsedMonth ?? DateTime.utc(today.year, today.month);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final firstWeekday = month.weekday % DateTime.daysPerWeek;
    final dayCount = DateUtils.getDaysInMonth(month.year, month.month);
    final weekCount = (firstWeekday + dayCount + 6) ~/ 7;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .30 : .10),
            offset: const Offset(0, 4),
            blurRadius: 11,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: _CalendarCover(
              month: month,
              browseBack: () => _moveMonth(month, -1),
              browseForward: () => _moveMonth(month, 1),
              returnToToday: _browsedMonth == null
                  ? null
                  : () => setState(() => _browsedMonth = null),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 9),
            child: CustomPaint(
              painter: const _CalendarPaper(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 15, 10, 12),
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    final cellWidth = (bounds.maxWidth - 3 * 6) / 7;
                    final dayHeight =
                        cellWidth.clamp(34.0, 56.0).toDouble() +
                        math.max(
                          0,
                          MediaQuery.textScalerOf(context).scale(13) - 13,
                        );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 3,
                      children: [
                        Row(
                          children: [
                            for (final weekday in format.narrowWeekdays)
                              Expanded(
                                child: Center(
                                  child: Text(
                                    weekday,
                                    style: const TextStyle(
                                      color: Color(0xff795a68),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        for (var week = 0; week < weekCount; week++)
                          Row(
                            spacing: 3,
                            children: [
                              for (var col = 0; col < 7; col++)
                                Expanded(
                                  child: _dayTile(
                                    context,
                                    month,
                                    week * 7 + col - firstWeekday + 1,
                                    dayCount,
                                    dayHeight,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayTile(
    BuildContext context,
    DateTime month,
    int day,
    int dayCount,
    double height,
  ) {
    if (day < 1 || day > dayCount) {
      return SizedBox(height: height);
    }
    final date = DateTime.utc(month.year, month.month, day);
    return _CalendarDay(
      key: ValueKey(('fortune-calendar-day', date.year, date.month, date.day)),
      date: date,
      today: DateUtils.isSameDay(date, widget.today),
      height: height,
    );
  }
}

class _CalendarCover extends StatelessWidget {
  const _CalendarCover({
    required this.month,
    required this.browseBack,
    required this.browseForward,
    required this.returnToToday,
  });

  final DateTime month;
  final VoidCallback browseBack;
  final VoidCallback browseForward;
  final VoidCallback? returnToToday;

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);
    // The illustrated cover is printed on light paper in either app theme.
    final palette = fortunePeriodColors(FortunePeriod.month, Brightness.light);
    return LayoutBuilder(
      builder: (context, bounds) {
        final height = (bounds.maxWidth * .43).clamp(128.0, 170.0).toDouble();
        return SizedBox(
          height: height,
          child: CustomPaint(
            painter: _CoverPaper(palette),
            child: Stack(
              children: [
                PositionedDirectional(
                  end: 8,
                  top: 5,
                  bottom: 2,
                  width: bounds.maxWidth * .55,
                  child: const Image(
                    image: AssetImage(
                      'src/features/fortune/assets/calendar-assistant-hand-drawn.png',
                    ),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
                if (returnToToday case final reset?)
                  PositionedDirectional(
                    end: 3,
                    top: 2,
                    child: _monthButton(
                      icon: Icons.today_outlined,
                      tooltip: context.uiLabel('今日'),
                      onPressed: reset,
                    ),
                  ),
                PositionedDirectional(
                  start: 16,
                  top: 8,
                  bottom: 4,
                  width: bounds.maxWidth * .43 - 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          label: format.formatMonthYear(month),
                          excludeSemantics: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  format.formatYear(month),
                                  style: TextStyle(
                                    color: palette.ink,
                                    fontSize: 13,
                                    height: 1,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Transform.rotate(
                                  angle: -.065,
                                  child: Text(
                                    format
                                        .formatDecimal(month.month)
                                        .padLeft(2, '0'),
                                    key: const ValueKey(
                                      'fortune-calendar-month',
                                    ),
                                    style: TextStyle(
                                      color: palette.ink,
                                      fontSize: height * .48,
                                      height: 1,
                                      letterSpacing: -2,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          _monthButton(
                            key: const ValueKey(
                              'fortune-calendar-previous-month',
                            ),
                            icon: Icons.chevron_left_rounded,
                            tooltip: format.previousMonthTooltip,
                            onPressed: browseBack,
                          ),
                          _monthButton(
                            key: const ValueKey('fortune-calendar-next-month'),
                            icon: Icons.chevron_right_rounded,
                            tooltip: format.nextMonthTooltip,
                            onPressed: browseForward,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _monthButton({
    Key? key,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) => IconButton(
    key: key,
    tooltip: tooltip,
    icon: Icon(icon),
    iconSize: 19,
    padding: EdgeInsets.zero,
    color: fortunePeriodColors(FortunePeriod.month, Brightness.light).ink,
    constraints: const BoxConstraints(minWidth: 38, minHeight: 40),
    onPressed: onPressed,
  );
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    super.key,
    required this.date,
    required this.today,
    required this.height,
  });

  final DateTime date;
  final bool today;
  final double height;

  static const _papers = [
    Color(0xfff5edcc),
    Color(0xfff2dfed),
    Color(0xffe4eddb),
    Color(0xffdfeaf5),
    Color(0xffede4f5),
    Color(0xfff7e2d7),
  ];

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);
    final sticker = switch (date.day % 7) {
      0 => (Icons.auto_awesome_rounded, Color(0xff9b702a)),
      2 => (Icons.favorite_rounded, Color(0xffac6a7b)),
      4 => (Icons.local_florist_rounded, Color(0xff568571)),
      5 => (Icons.nights_stay_rounded, Color(0xff8a73a7)),
      _ => null,
    };
    return Semantics(
      label: format.formatFullDate(date),
      selected: today,
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: today
                ? const Color(0xffeab2c4)
                : _papers[(date.day + date.day ~/ 7) % _papers.length],
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(5),
              topRight: Radius.circular(8),
              bottomLeft: Radius.circular(7),
              bottomRight: Radius.circular(4),
            ),
            border: today ? Border.all(color: const Color(0xffa45f7a)) : null,
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                start: 4,
                top: 2,
                end: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.topStart,
                  child: Text(
                    format.formatDecimal(date.day),
                    style: TextStyle(
                      color: today
                          ? const Color(0xff652d49)
                          : const Color(0xff5c4d50),
                      fontSize: 12,
                      height: 1.1,
                      fontWeight: today ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (today || sticker != null)
                PositionedDirectional(
                  end: 5,
                  bottom: 4,
                  child: Icon(
                    today ? Icons.star_rounded : sticker!.$1,
                    color: today ? const Color(0xff984e6d) : sticker!.$2,
                    size: 12,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverPaper extends CustomPainter {
  const _CoverPaper(this.palette);

  final FortunePeriodColors palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * .52, h * .24)
        ..cubicTo(w * .62, h * .05, w * .83, h * .11, w * .92, h * .24)
        ..cubicTo(w * 1.02, h * .39, w * .96, h * .75, w * .88, h * .85)
        ..cubicTo(w * .77, h * .99, w * .52, h * .91, w * .46, h * .74)
        ..cubicTo(w * .40, h * .56, w * .47, h * .35, w * .52, h * .24)
        ..close(),
      Paint()..color = palette.secondary,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * .44, h * .32)
        ..lineTo(w * .46, h * .28)
        ..moveTo(w * .43, h * .26)
        ..lineTo(w * .45, h * .22)
        ..moveTo(w * .91, h * .68)
        ..quadraticBezierTo(w * .935, h * .65, w * .947, h * .60),
      Paint()
        ..color = palette.secondaryInk.withValues(alpha: .51)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CoverPaper old) => old.palette != palette;
}

class _CalendarPaper extends CustomPainter {
  const _CalendarPaper();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final edge = math.Random(54);
    final paper = Path()..moveTo(3, 4);
    for (double x = 6; x < w - 4; x += 3) {
      paper.lineTo(x, 3 + edge.nextDouble() * 2.5);
    }
    for (double y = 5; y < h - 4; y += 3) {
      paper.lineTo(w - 3 - edge.nextDouble() * 2, y);
    }
    for (double x = w - 4; x > 4; x -= 3) {
      paper.lineTo(x, h - 3 - edge.nextDouble() * 2);
    }
    for (double y = h - 5; y > 5; y -= 3) {
      paper.lineTo(3 + edge.nextDouble() * 2, y);
    }
    paper.close();
    canvas.drawShadow(paper, const Color(0x80666666), 2, false);
    canvas.drawPath(paper, Paint()..color = Colors.white);

    final stitch = Paint()
      ..color = const Color(0xffa36478)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final (fraction, lean) in const [
      (.11, 1.0),
      (.30, -1.0),
      (.69, 1.0),
      (.91, -1.0),
    ]) {
      final x = w * fraction;
      canvas.drawLine(Offset(x - 2 * lean, 1), Offset(x + 2 * lean, 9), stitch);
      canvas.drawLine(
        Offset(x + 2 * lean, h - 8),
        Offset(x - 2 * lean, h - 1),
        stitch,
      );
    }
  }

  @override
  bool shouldRepaint(_CalendarPaper old) => false;
}
