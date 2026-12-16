import 'dart:math' as math;

import 'package:jovian_fortune/jovian_fortune.dart'
    show FortuneCalendarDayMark, fortuneMonthCalendarMarks;
import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';

class FortuneMonthCalendar extends StatefulWidget {
  const FortuneMonthCalendar({super.key, required this.today});

  final DateTime today;

  @override
  State<FortuneMonthCalendar> createState() => _FortuneMonthCalendarState();
}

class _FortuneMonthCalendarState extends State<FortuneMonthCalendar> {
  DateTime? _browsedMonth;
  DateTime? _markedMonth;
  List<FortuneCalendarDayMark> _marks = const [];

  void _moveMonth(DateTime month, int step) {
    final next = DateTime.utc(month.year, month.month + step);
    setState(() {
      _browsedMonth = DateUtils.isSameMonth(next, widget.today) ? null : next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = widget.today;
    final month = _browsedMonth ?? DateTime.utc(today.year, today.month);
    if (_markedMonth != month) {
      _marks = fortuneMonthCalendarMarks(month);
      _markedMonth = month;
    }

    final firstWeekday = month.weekday - DateTime.monday;
    final dayCount = DateUtils.getDaysInMonth(month.year, month.month);
    final weeks = (firstWeekday + dayCount + 6) ~/ DateTime.daysPerWeek;
    final chinese = context.uiLanguage == InterfaceLanguage.chinese;
    final scaler = MediaQuery.textScalerOf(context);

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: _calendarRule),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CalendarCover(
            month: month,
            browseBack: () => _moveMonth(month, -1),
            browseForward: () => _moveMonth(month, 1),
            returnToToday: _browsedMonth == null
                ? null
                : () => setState(() => _browsedMonth = null),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
            child: LayoutBuilder(
              builder: (context, box) {
                final lineHeight = scaler.scale(19) + scaler.scale(11) + 11;
                final dayHeight = math.max(
                  lineHeight,
                  (box.maxWidth / 7 * 1.14).clamp(44.0, 55.0),
                );
                final rule = BorderSide(color: _calendarRule, width: .75);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Table(
                    border: TableBorder.all(
                      color: rule.color,
                      width: rule.width,
                    ),
                    children: [
                      TableRow(
                        decoration: const BoxDecoration(color: _weekdayFill),
                        children: [
                          for (
                            var column = 0;
                            column < _weekdays.length;
                            column++
                          )
                            Semantics(
                              header: true,
                              label: chinese
                                  ? '星期${_chineseWeekdays[column]}'
                                  : null,
                              excludeSemantics: chinese,
                              child: SizedBox(
                                height: math.max(34, scaler.scale(14) + 11),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      _weekdays[column],
                                      style: TextStyle(
                                        color: _weekdayInk(column),
                                        fontFamily: _calendarDisplayFont,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        fontVariations: const [
                                          FontVariation.weight(650),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      for (var week = 0; week < weeks; week++)
                        TableRow(
                          children: [
                            for (var column = 0; column < 7; column++)
                              _dayTile(
                                month,
                                week * 7 + column - firstWeekday + 1,
                                dayCount,
                                dayHeight,
                              ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayTile(DateTime month, int day, int dayCount, double height) {
    if (day < 1 || day > dayCount) {
      return SizedBox(height: height);
    }
    final date = DateTime.utc(month.year, month.month, day);
    return _CalendarDay(
      key: ValueKey(('fortune-calendar-day', date.year, date.month, date.day)),
      date: date,
      isToday: DateUtils.isSameDay(date, widget.today),
      height: height,
      mark: day <= _marks.length ? _marks[day - 1] : null,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, bounds) => SizedBox(
            height: (bounds.maxWidth * .40).clamp(108.0, 156.0),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Image(
                    image: AssetImage(
                      'src/features/fortune/assets/calendar-assistant-hand-drawn.png',
                    ),
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    excludeFromSemantics: true,
                  ),
                ),
                if (returnToToday case final reset?)
                  PositionedDirectional(
                    end: 2,
                    top: 1,
                    child: _monthButton(
                      key: const ValueKey('fortune-calendar-current-month'),
                      icon: Icons.today_outlined,
                      tooltip: context.uiLabel('今日'),
                      onPressed: reset,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 1, 4, 2),
          child: Row(
            children: [
              _monthButton(
                key: const ValueKey('fortune-calendar-previous-month'),
                icon: Icons.chevron_left_rounded,
                tooltip: format.previousMonthTooltip,
                onPressed: browseBack,
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  label: format.formatMonthYear(month),
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 9,
                      children: [
                        const CustomPaint(
                          size: Size(16, 24),
                          painter: _MonthAccent(),
                        ),
                        Text(
                          '${month.year} / ${month.month.toString().padLeft(2, '0')}',
                          key: const ValueKey('fortune-calendar-month'),
                          style: const TextStyle(
                            color: _calendarInk,
                            fontFamily: _calendarDisplayFont,
                            fontSize: 36,
                            height: 1.18,
                            fontWeight: FontWeight.w700,
                            fontVariations: [FontVariation.weight(700)],
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const CustomPaint(
                          size: Size(16, 24),
                          painter: _MonthAccent(mirror: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _monthButton(
                key: const ValueKey('fortune-calendar-next-month'),
                icon: Icons.chevron_right_rounded,
                tooltip: format.nextMonthTooltip,
                onPressed: browseForward,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _monthButton({
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) => IconButton(
    key: key,
    tooltip: tooltip,
    icon: JovianIcon(icon),
    iconSize: 22,
    padding: EdgeInsets.zero,
    style: IconButton.styleFrom(
      overlayColor: Colors.transparent,
      foregroundColor: _calendarInk,
    ),
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    onPressed: onPressed,
  );
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    super.key,
    required this.date,
    required this.isToday,
    required this.height,
    required this.mark,
  });

  final DateTime date;
  final bool isToday;
  final double height;
  final FortuneCalendarDayMark? mark;

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);
    final solarTerm = mark?.solarTerm;
    final lunarDay = mark?.lunarDay;
    final caption = solarTerm ?? lunarDay;
    final accessibleDate = [
      format.formatFullDate(date),
      if (lunarDay != null) lunarDay,
      if (solarTerm != null) solarTerm,
    ].join(' · ');
    return Semantics(
      label: accessibleDate,
      selected: isToday,
      excludeSemantics: true,
      child: ColoredBox(
        color: isToday ? _todayFill : Colors.white,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 3,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      format.formatDecimal(date.day),
                      style: TextStyle(
                        color: isToday
                            ? _todayInk
                            : _weekdayInk(date.weekday - DateTime.monday),
                        fontFamily: _calendarDisplayFont,
                        fontSize: 19,
                        height: 1,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                        fontVariations: [
                          FontVariation.weight(isToday ? 700 : 625),
                        ],
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (caption != null)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: solarTerm != null ? _solarTermFill : null,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Text(
                            caption,
                            style: TextStyle(
                              color: solarTerm != null
                                  ? _solarTermInk
                                  : _calendarMuted,
                              fontSize: 11,
                              height: 1.14,
                              fontWeight: solarTerm != null
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthAccent extends CustomPainter {
  const _MonthAccent({this.mirror = false});

  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirror) {
      canvas.save();
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final ink = Paint()
      ..color = const Color(0xffdf9da4)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;
    canvas.drawLine(const Offset(7, 3), const Offset(13, 7), ink);
    canvas.drawLine(const Offset(2, 12), const Offset(9, 13), ink);
    canvas.drawLine(const Offset(6, 21), const Offset(13, 19), ink);
    if (mirror) canvas.restore();
  }

  @override
  bool shouldRepaint(_MonthAccent oldDelegate) => oldDelegate.mirror != mirror;
}

const _weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
const _chineseWeekdays = ['一', '二', '三', '四', '五', '六', '日'];
const _calendarDisplayFont = 'JovianCalendar';
const _calendarInk = Color(0xff322722);
const _calendarMuted = Color(0xff6e5c53);
const _calendarRule = Color(0xffd4bdbb);
const _weekdayFill = Color(0xffffecee);
const _todayFill = Color(0xfff9e5dc);
const _todayInk = Color(0xff814630);
const _solarTermFill = Color(0xffe1edd9);
const _solarTermInk = Color(0xff3d604a);

Color _weekdayInk(int column) => switch (column) {
  5 => const Color(0xff275f93),
  6 => const Color(0xffa73548),
  _ => _calendarInk,
};
