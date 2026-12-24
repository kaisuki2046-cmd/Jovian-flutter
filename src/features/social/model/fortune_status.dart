import '../../fortune/model/fortune_note_content.dart';

/// Only the day and selection travel between accounts. Both screens use
/// FortuneDailyNote.forDate, so no chart or birth details are sent.
class FortuneStatus {
  FortuneStatus._(this.date, this.topics, this.expiresAt);

  factory FortuneStatus.forDay(
    DateTime day,
    Iterable<FortuneNoteTopic> topics,
  ) {
    if (topics.isEmpty) throw ArgumentError.value(topics, 'topics');
    return FortuneStatus._(
      DateTime(day.year, day.month, day.day),
      List.unmodifiable(FortuneNoteTopic.values.where(topics.contains)),
      DateTime(day.year, day.month, day.day + 1),
    );
  }

  final DateTime date;
  final List<FortuneNoteTopic> topics;
  final DateTime expiresAt;
  bool get active => DateTime.now().isBefore(expiresAt);

  Map<String, Object?> toJson() => {
    'day': date.toIso8601String().substring(0, 10),
    'topics': [for (final topic in topics) topic.name],
    'expiresAt': expiresAt.millisecondsSinceEpoch,
  };

  static FortuneStatus? parse(Object? value) {
    if (value case {
      'day': final String day,
      'topics': final List names,
      'expiresAt': final int end,
    }) {
      final now = DateTime.now().millisecondsSinceEpoch;
      if (end <= now ||
          end > now + const Duration(hours: 25).inMilliseconds ||
          day.length != 10 ||
          names.isEmpty ||
          names.length > FortuneNoteTopic.values.length)
        return null;
      final date = DateTime.tryParse(day);
      if (date == null || date.toIso8601String().substring(0, 10) != day)
        return null;
      final topics = [
        for (final topic in FortuneNoteTopic.values)
          if (names.contains(topic.name)) topic,
      ];
      if (topics.length != names.length) return null;
      return FortuneStatus._(
        date,
        List.unmodifiable(topics),
        DateTime.fromMillisecondsSinceEpoch(end),
      );
    }
    return null;
  }
}
