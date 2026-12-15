import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/jovian_icon.dart';
import '../../../../ui/app_background.dart';
import '../../../../ui/interface_language.dart';
import '../../../../ui/theme.dart';
import '../tarot_cards.dart';
import 'guide_ritual_dialog.dart';
import 'tarot_ritual.dart';

// Only the preview builds expose this practice draw. Its state never enters
// the signed-in controller, report history or AI request pipeline.
class LocalTarotEntry extends StatefulWidget {
  const LocalTarotEntry({super.key});

  @override
  State<LocalTarotEntry> createState() => _LocalTarotEntryState();
}

class _LocalTarotEntryState extends State<LocalTarotEntry> {
  LocalRitualSession? _paused;

  Future<void> _open({bool restart = false}) async {
    var draw = restart
        ? LocalRitualSession.practice()
        : _paused ?? LocalRitualSession.practice();
    final completed = await showDialog<bool>(
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      builder: (_) => _Practice(
        draw: draw,
        onRestart: () => draw = LocalRitualSession.practice(),
      ),
    );
    if (mounted) setState(() => _paused = completed == true ? null : draw);
  }

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 6,
    children: [
      OutlinedButton.icon(
        key: const ValueKey('try-tarot'),
        icon: const JovianIcon(Icons.auto_awesome_outlined, size: 18),
        label: UiText(_paused == null ? '塔罗 · 试抽三张' : '继续抽牌'),
        onPressed: () => _open(),
      ),
      if (_paused != null)
        TextButton(
          onPressed: () => _open(restart: true),
          child: const UiText('重新洗牌'),
        ),
    ],
  );
}

/// In-memory inputs for the preview dialogs. No gateway, history or report.
class LocalRitualSession {
  LocalRitualSession.forQuestion(String question)
    : ritual = GuideRitual(
        question: question,
        focus: question,
        tarotFirst: true,
      );

  LocalRitualSession.practice()
    : ritual = GuideRitual(question: '今天适合做点什么？', focus: '安排今天的生活') {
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
  const _Practice({required this.draw, required this.onRestart});
  final LocalRitualSession draw;
  final LocalRitualSession Function() onRestart;

  @override
  State<_Practice> createState() => _PracticeState();
}

class _PracticeState extends State<_Practice> {
  final _changes = ValueNotifier(0);
  late LocalRitualSession _draw = widget.draw;
  bool _showReading = false;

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
  Widget build(BuildContext context) {
    if (!_showReading) {
      return GuideRitualDialog(
        presentation: _draw.presentation,
        changes: _changes,
        snapshot: () => _draw.ritual.snapshot,
        busy: () => false,
        error: () => null,
        retry: () => null,
        toss: () {},
        choose: _pick,
        pause: () => Navigator.pop(context, false),
        onComplete: () => setState(() => _showReading = true),
      );
    }
    final draw = _draw.ritual.snapshot.tarotDraw!;
    final text = Theme.of(context).textTheme;
    return Dialog.fullscreen(
      child: JovianAppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: jovianPageWidth),
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(child: UiText('本地牌义', style: text.titleLarge)),
                      CloseButton(
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TarotReveal(draw: draw),
                  for (final card in draw.cards) ...[
                    const SizedBox(height: 20),
                    UiText(
                      tarotPositionLabels[card.position.index],
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(card.face.plainMeaning, textAlign: TextAlign.start),
                  ],
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _draw = widget.onRestart();
                      _showReading = false;
                    }),
                    child: const UiText('重新洗牌'),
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
