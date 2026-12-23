import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/fortune_daily_note_archive.dart';
import '../model/fortune_note_content.dart';
import 'fortune_note_sheet.dart';

/// Shared by the interactive preview and the native widget artwork exporter.
/// Launchers supply today's date inside the reserved line, even with the app closed.
class FortuneWidgetDeck extends StatelessWidget {
  const FortuneWidgetDeck({
    super.key,
    required this.note,
    required this.topic,
    this.reserveDate = false,
  });

  static const size = Size(360, 424);
  final FortuneDailyNote note;
  final FortuneNoteTopic topic;
  final bool reserveDate;

  @override
  Widget build(BuildContext context) {
    final index = topic.index;
    final topics = FortuneNoteTopic.values;
    final ink = topic.tone.noteInk;
    final date = note.date;
    final caption = context.uiLanguage == InterfaceLanguage.english
        ? MaterialLocalizations.of(context).formatMediumDate(date)
        : '${date.month}月${date.day}日  星期${'一二三四五六日'[date.weekday - 1]}';

    Widget behind(int step) {
      final back = topics[(index + step) % topics.length];
      return Transform.translate(
        offset: Offset(step * 10, 9),
        child: Transform.rotate(
          angle: step * .062,
          child: Transform.scale(
            scale: .966,
            child: FortuneNotePaper(topic: back, tone: back.tone),
          ),
        ),
      );
    }

    return IgnorePointer(
      child: FittedBox(
        child: SizedBox.fromSize(
          size: size,
          child: MediaQuery.withNoTextScaling(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(29, 14, 29, 32),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  behind(-1),
                  behind(1),
                  FortuneNoteSheet(
                    date: date,
                    topic: topic,
                    tone: topic.tone,
                    sample: note.sample,
                    luckyColors: note.luckyColors,
                    sideOverhang: 23,
                    assistantMaxHeight: 189,
                    onOpen: _ignore,
                    dateLine: SizedBox(
                      key: const ValueKey('widget-note-date'),
                      height: 20,
                      child: reserveDate
                          ? null
                          : Center(
                              child: Text(
                                caption,
                                style: TextStyle(
                                  color: ink.withValues(alpha: .84),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                    ),
                    footer: SizedBox(
                      height: 20,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 5,
                        children: [
                          for (final item in topics)
                            Container(
                              height: 5,
                              width: item == topic ? 15 : 5,
                              decoration: BoxDecoration(
                                color: ink.withValues(
                                  alpha: item == topic ? .85 : .26,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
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

  static void _ignore() {}
}
