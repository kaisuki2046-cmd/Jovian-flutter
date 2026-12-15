import 'dart:math' as math;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/jovian_icon.dart';
import '../../../../ui/swipe_back.dart';
import '../../../../ui/interface_language.dart';

import 'coin_cast_ritual.dart';
import 'tarot_sequence.dart';

class GuideRitualPresentation {
  GuideRitualPresentation({String? readingId})
    : coinSeed = readingId?.codeUnits.fold<int>(
        0,
        (seed, unit) => (31 * seed + unit) & 0x3fffffff,
      );

  final seed = math.Random().nextInt(1 << 30);
  final int? coinSeed;
  final revealed = <int>{};
  final sequence = TarotSequenceState();
  bool tappedShell = false;
}

class GuideRitualDialog extends StatefulWidget {
  const GuideRitualDialog({
    super.key,
    required this.presentation,
    required this.changes,
    required this.snapshot,
    required this.busy,
    required this.error,
    required this.retry,
    required this.toss,
    required this.choose,
    required this.pause,
    this.preparedTarot,
    this.onRevealChanged,
    this.openAiPermissions,
    this.onComplete,
    this.previewOnly = false,
  });

  final GuideRitualPresentation presentation;
  final Listenable changes;
  final GuideRitualSnapshot? Function() snapshot;
  final List<int>? Function()? preparedTarot;
  final bool Function() busy;
  final String? Function() error;
  final VoidCallback? Function() retry;
  final VoidCallback? Function()? openAiPermissions;
  final VoidCallback toss;
  final ValueChanged<int> choose;
  final VoidCallback pause;
  final ValueChanged<Set<int>>? onRevealChanged;
  final VoidCallback? onComplete;
  final bool previewOnly;

  @override
  State<GuideRitualDialog> createState() => _GuideRitualDialogState();
}

class _GuideRitualDialogState extends State<GuideRitualDialog>
    with WidgetsBindingObserver {
  late int _settled;
  bool _active = true;
  bool _cardInFlight = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
    _settled = widget.snapshot()?.tosses.length ?? 0;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _active = state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _settle(int count) {
    if (!mounted || _settled == count) return;
    setState(() => _settled = count);
    final snapshot = widget.snapshot();
    if (!widget.previewOnly &&
        snapshot != null &&
        snapshot.tarotFirst &&
        snapshot.stage == GuideStage.reading &&
        count == snapshot.tosses.length) {
      (widget.onComplete ?? widget.pause)();
    }
  }

  @override
  Widget build(BuildContext context) => BlockSwipeBack(
    child: ListenableBuilder(
      listenable: widget.changes,
      builder: (context, _) => _dialog(context),
    ),
  );

  Widget _dialog(BuildContext context) {
    final theme = Theme.of(context);
    final motionOff = MediaQuery.disableAnimationsOf(context);
    final snapshot = widget.snapshot();
    final presentation = widget.presentation;
    final preparedTarot = widget.preparedTarot?.call();
    final serverTarotFirst = snapshot?.tarotFirst == true;
    final cardInFlight = _cardInFlight && !motionOff;
    final pickingFirst =
        preparedTarot != null &&
        snapshot?.stage == GuideStage.cast &&
        (preparedTarot.length < TarotPosition.values.length || cardInFlight);
    final casting =
        snapshot != null &&
        !pickingFirst &&
        !cardInFlight &&
        (snapshot.stage == GuideStage.cast ||
            snapshot.tosses.length > _settled ||
            (serverTarotFirst && snapshot.stage == GuideStage.reading) ||
            (preparedTarot != null && snapshot.stage == GuideStage.draw));
    final selected = pickingFirst
        ? preparedTarot
        : snapshot?.selectedSlots ?? const <int>[];
    final slotCount = pickingFirst
        ? tarotDeck.length
        : snapshot?.slotCount ?? 0;
    final flipping =
        !casting &&
        !serverTarotFirst &&
        !cardInFlight &&
        snapshot?.stage == GuideStage.reading;
    final fullPage = snapshot != null && !casting;
    final busy = widget.busy();
    final error = widget.error();
    final retry = widget.retry();
    final permission = widget.openAiPermissions?.call();
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final extraStageHeight = math.min(96.0, viewportHeight * 0.09);
    final notices = <Widget>[
      if (error != null && !flipping && !cardInFlight)
        Semantics(
          liveRegion: true,
          child: UiText(
            error,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      if (!busy && permission != null && !flipping && !cardInFlight)
        OutlinedButton(onPressed: permission, child: const UiText('前往 AI 授权')),
      if (!busy && retry != null && !flipping && !cardInFlight)
        TextButton(onPressed: retry, child: const UiText('重试仪式同步')),
    ];
    final previewFinished =
        widget.previewOnly &&
        snapshot?.stage == GuideStage.reading &&
        _settled == snapshot?.tosses.length;
    final pauseButton = IconButton(
      tooltip: context.uiLabel(previewFinished ? '关闭' : '暂停仪式'),
      color: fullPage ? theme.colorScheme.onSurface : null,
      icon: const JovianIcon(Icons.close),
      onPressed: widget.pause,
    );
    const key = ValueKey('guide-ritual-dialog');
    if (snapshot != null && fullPage) {
      return Dialog.fullscreen(
        key: key,
        child: TarotSequence(
          state: presentation.sequence,
          seed: presentation.seed,
          count: slotCount,
          selected: selected,
          active: _active,
          blocked: busy || (retry != null && !flipping),
          choose: widget.choose,
          pause: widget.pause,
          flight: (value) {
            if (mounted) setState(() => _cardInFlight = value);
          },
          notices: notices,
          draw: flipping ? snapshot.tarotDraw : null,
          revealed: presentation.revealed,
          reveal: (slot) {
            setState(() => presentation.revealed.add(slot));
            widget.onRevealChanged?.call(
              Set.unmodifiable(presentation.revealed),
            );
          },
          finish: widget.onComplete ?? widget.pause,
        ),
      );
    }
    final castPanel = casting
        ? CoinCastRitual(
            tosses: snapshot.tosses,
            pending: busy,
            active: _active,
            reducedMotion: motionOff,
            showFirstTossHint: !presentation.tappedShell,
            motionSeed: presentation.coinSeed ?? presentation.seed,
            stageHeightLimit: math.max(144, viewportHeight * .37),
            stageHeadroom: extraStageHeight,
            onToss: () {
              presentation.tappedShell = true;
              widget.toss();
            },
            onSettled: _settle,
          )
        : null;

    return SafeArea(
      child: Dialog(
        key: key,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 900),
        child: Column(
          key: const ValueKey('guide-ritual-surface'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
              child: Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: Semantics(
                      container: true,
                      header: true,
                      child: UiText(
                        casting ? '投掷铜钱' : '选择三张塔罗牌',
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(width: 48, child: pauseButton),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: castPanel == null
                  ? SingleChildScrollView(
                      key: const ValueKey('cards'),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [...notices, const UiText('这次算事的进度暂时无法读取。')],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...notices,
                          Expanded(child: castPanel),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
