import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../daily_entry_icon.dart';
import '../../../../ui/interface_language.dart';
import '../reading_report_dialog.dart';
import 'guide_ritual_dialog.dart';

// Only completed draws go into history. Paused draws stay in this widget.
class LocalTarotEntry extends StatefulWidget {
  const LocalTarotEntry({super.key, this.onReading});
  final ValueChanged<GuideHistoryEntry>? onReading;

  @override
  State<LocalTarotEntry> createState() => _LocalTarotEntryState();
}

class _LocalTarotEntryState extends State<LocalTarotEntry> {
  LocalRitualSession? _paused;

  Future<void> _open(BuildContext button, {bool restart = false}) async {
    final draw = restart
        ? LocalRitualSession.practice()
        : _paused ?? LocalRitualSession.practice();
    final box = button.findRenderObject() as RenderBox;
    draw.presentation.sequence.entryCenter = box.localToGlobal(
      box.size.center(Offset.zero),
    );
    final media = MediaQuery.of(context);
    final snapshot = await showDialog<GuideRitualSnapshot>(
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      animationStyle: media.disableAnimations || media.accessibleNavigation
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: Duration(milliseconds: 420),
              curve: Curves.easeInOutCubic,
              reverseCurve: Curves.easeOutCubic,
            ),
      builder: (_) => _Practice(draw: draw),
    );
    if (!mounted) return;
    setState(() => _paused = snapshot == null ? draw : null);
    if (snapshot == null) return;
    final entry = GuideHistoryEntry(
      id: draw.session,
      updatedAt: DateTime.now(),
      reading: OnlineReading(snapshot),
      tarotOnly: true,
    );
    if (widget.onReading case final show?) {
      show(entry);
    } else {
      await Navigator.of(
        context,
        rootNavigator: true,
      ).push(readingReportRoute(context, entry.reading, history: entry));
    }
  }

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 6,
    children: [
      Builder(
        builder: (button) => OutlinedButton.icon(
          key: const ValueKey('try-tarot'),
          style: dailyEntryButtonStyle,
          icon: const DailyEntryIcon.tarot(),
          label: UiText(_paused == null ? '每日塔罗' : '继续抽牌'),
          onPressed: () => _open(button),
        ),
      ),
      if (_paused != null)
        Builder(
          builder: (button) => TextButton(
            onPressed: () => _open(button, restart: true),
            child: const UiText('重新洗牌'),
          ),
        ),
    ],
  );
}

/// In-memory inputs for the local ritual dialogs.
class LocalRitualSession {
  LocalRitualSession.forQuestion(String question)
    : ritual = GuideRitual(
        question: question,
        focus: question,
        tarotFirst: true,
      );

  LocalRitualSession.practice()
    : ritual = GuideRitual(question: '塔罗解读', focus: '塔罗解读') {
    // Match the supplied three-card demo's local deck preparation.
    for (var step = 0; step < 6; step++) {
      ritual.toss(GuideCoinEvent(actionId: guideEventId(), step: step));
    }
  }

  final GuideRitual ritual;
  final presentation = GuideRitualPresentation();
  final clock = Stopwatch()..start();
  final session = guideEventId();

  void toss() {
    final state = ritual.snapshot;
    if (state.stage != GuideStage.cast) return;
    ritual.toss(
      GuideCoinEvent(actionId: guideEventId(), step: state.tosses.length),
    );
  }

  void pick(int slot) {
    final state = ritual.snapshot;
    if (state.stage != GuideStage.draw || state.selectedSlots.contains(slot))
      return;
    ritual.pick(
      GuideCardEvent(
        actionId: guideEventId(),
        step: state.selectedSlots.length,
        slot: slot,
        epochMs: DateTime.now().millisecondsSinceEpoch.toString(),
        monotonicMs: clock.elapsedMicroseconds / 1000,
        clockSessionId: session,
      ),
    );
  }
}

class _Practice extends StatefulWidget {
  const _Practice({required this.draw});
  final LocalRitualSession draw;

  @override
  State<_Practice> createState() => _PracticeState();
}

class _PracticeState extends State<_Practice> {
  final _changes = ValueNotifier(0);
  LocalRitualSession get _draw => widget.draw;

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  void _pick(int slot) {
    _draw.pick(slot);
    _changes.value++;
  }

  @override
  Widget build(BuildContext context) => GuideRitualDialog(
    presentation: _draw.presentation,
    changes: _changes,
    snapshot: () => _draw.ritual.snapshot,
    busy: () => false,
    error: () => null,
    retry: () => null,
    toss: () {},
    choose: _pick,
    pause: () => Navigator.pop(context),
    onComplete: () => Navigator.pop(context, _draw.ritual.snapshot),
  );
}
