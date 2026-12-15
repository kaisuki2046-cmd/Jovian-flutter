import 'package:jovian_fortune_model/jovian_fortune_model.dart';

import 'calendar.dart';

AlmanacDay buildAlmanacDay(int instant) {
  final date = fortuneReferenceFields(instant).date;
  final lunar = lunarAtBeijing(
    DateTime.parse('${date}T12:00:00+08:00').millisecondsSinceEpoch,
  );
  List<String> activities(List<String> items) =>
      items.where((item) => item.isNotEmpty && item != '无').toSet().toList();
  final term = lunar.getJieQi();
  return AlmanacDay(
    date: date,
    lunarDate: lunar.toString(),
    dayPillar: lunar.getDayInGanZhi(),
    solarTerm: term.isEmpty ? null : term,
    officer: lunar.getZhiXing(),
    yi: activities(lunar.getDayYi()),
    ji: activities(lunar.getDayJi()),
  );
}

typedef FortuneCalendarDayMark = ({String lunarDay, String? solarTerm});

/// Day labels for the Beijing civil calendar, in Gregorian date order.
List<FortuneCalendarDayMark> fortuneMonthCalendarMarks(DateTime month) {
  if (month.year < 1900 || month.year > 2099) return const [];
  final days = DateTime.utc(month.year, month.month + 1, 0).day;
  return List.generate(days, (index) {
    final day = DateTime.utc(month.year, month.month, index + 1, 12);
    final lunar = lunarAtCivilClock(day.millisecondsSinceEpoch);
    final term = lunar.getJieQi();
    final lunarDay = lunar.getDay() == 1
        ? '${lunar.getMonthInChinese()}月'
        : lunar.getDayInChinese();
    return (lunarDay: lunarDay, solarTerm: term.isEmpty ? null : term);
  }, growable: false);
}
