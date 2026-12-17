import 'dart:convert';

import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../account/profile/model/profile_details_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/profile_details_storage_web.dart';
import '../../account/profile/model/profile_device_scope.dart'
    show serializeProfileDeviceWrite;
import 'fortune_note_content.dart';

class FortuneDailyNote {
  const FortuneDailyNote({
    required this.date,
    required this.sample,
    required this.luckyColors,
  });

  factory FortuneDailyNote.forDate(DateTime date) {
    final day = fortunePeriodSamples[FortunePeriod.day]!;
    return FortuneDailyNote(
      date: DateUtils.dateOnly(date),
      sample: (
        summary: day.summary,
        reading: day.reading,
        advice: day.advice,
        outing: day.outing,
        romance: (summary: '打个招呼，约个见面呀！', detail: day.romance.detail),
        finances: (summary: '先核对账单，晚点再买哦。', detail: day.finances.detail),
      ),
      luckyColors: fortuneLuckyColorsForDate(date),
    );
  }

  final DateTime date;
  final FortunePeriodSample sample;
  final List<FortuneLuckyColor> luckyColors;

  String get dateKey => date.toIso8601String().split('T').first;

  Map<String, Object?> _toJson() => {
    'date': dateKey,
    'summary': sample.summary,
    'reading': sample.reading,
    'advice': sample.advice,
    'outing': [
      sample.outing.favorable,
      sample.outing.unfavorable,
      sample.outing.detail,
    ],
    'romance': [sample.romance.summary, sample.romance.detail],
    'finances': [sample.finances.summary, sample.finances.detail],
    'colors': [
      for (final color in luckyColors) [color.label, color.color.toARGB32()],
    ],
  };

  static FortuneDailyNote? _fromJson(Object? json) {
    if (json case {
      'date': final String date,
      'summary': final String summary,
      'reading': final String reading,
      'advice': final String advice,
      'outing': [
        final String favorable,
        final String unfavorable,
        final String outingDetail,
      ],
      'romance': [final String romance, final String romanceDetail],
      'finances': [final String finances, final String financesDetail],
      'colors': final List<Object?> colors,
    }) {
      final parsed = DateTime.tryParse(date);
      if (parsed == null || parsed.toIso8601String().split('T').first != date) {
        return null;
      }
      return FortuneDailyNote(
        date: parsed,
        sample: (
          summary: summary,
          reading: reading,
          advice: advice,
          outing: (
            favorable: favorable,
            unfavorable: unfavorable,
            detail: outingDetail,
          ),
          romance: (summary: romance, detail: romanceDetail),
          finances: (summary: finances, detail: financesDetail),
        ),
        luckyColors: [
          for (final color in colors)
            if (color case [final String label, final int argb])
              (label: label, color: Color(argb)),
        ],
      );
    }
    return null;
  }
}

class FortuneDailyNoteArchive {
  const FortuneDailyNoteArchive();

  static const _key = 'jovian.fortune-daily-notes.v1';
  static final _pending = <String, FortuneDailyNote>{};

  Future<List<FortuneDailyNote>> read() async {
    final visible = {..._pending};
    try {
      visible.addAll(await _readStored());
    } catch (_) {
      // Storage can be unavailable in private browsing or an embedded preview.
    }
    final notes = visible.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return notes;
  }

  Future<void> remember(FortuneDailyNote note) async {
    _pending.putIfAbsent(note.dateKey, () => note);
    try {
      await serializeProfileDeviceWrite(_key, (key) async {
        final stored = await _readStored();
        if (stored.containsKey(note.dateKey)) {
          _pending.remove(note.dateKey);
          return;
        }
        final snapshot = {..._pending, ...stored};
        await writeProfileDetailsDevice(
          key,
          jsonEncode([for (final entry in snapshot.values) entry._toJson()]),
        );
        _pending.removeWhere((date, _) => snapshot.containsKey(date));
      });
    } catch (_) {
      // The latest notes remain readable for this session if storage is blocked.
    }
  }

  Future<Map<String, FortuneDailyNote>> _readStored() async {
    final contents = await readProfileDetailsDevice(_key);
    if (contents == null) return {};
    try {
      final decoded = jsonDecode(contents);
      if (decoded is! List<Object?>) return {};
      return {
        for (final value in decoded)
          if (FortuneDailyNote._fromJson(value) case final note?)
            note.dateKey: note,
      };
    } on FormatException {
      return {};
    }
  }
}
