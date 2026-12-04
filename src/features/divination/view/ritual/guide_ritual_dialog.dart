import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerScrollEvent, VelocityTracker;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

import 'coin_cast_ritual.dart';
import 'tarot_preparation.dart';
import 'tarot_ritual.dart';
import 'tarot_deck.dart';
import 'tarot_foil.dart' show tarotFoilStillImage;

const _dialogEnterMs = 110;
const _slideMs = 470;
const _staggerMs = 75;
const _handoffMs = _dialogEnterMs + _slideMs + 2 * _staggerMs;

class GuideRitualPresentation {
  final seed = math.Random().nextInt(1 << 30);
  final revealed = <int>{};
  double preparation = 0;
  bool fanOpened = false;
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
    this.showingEarlyTarot,
    this.finishTarot,
    this.onRevealChanged,
    this.openAiPermissions,
    this.onComplete,
  });

  final GuideRitualPresentation presentation;
  final Listenable changes;
  final GuideRitualSnapshot? Function() snapshot;
  final List<int>? Function()? preparedTarot;
  final bool Function()? showingEarlyTarot;
  final VoidCallback? finishTarot;
  final bool Function() busy;
  final String? Function() error;
  final VoidCallback? Function() retry;
  final VoidCallback? Function()? openAiPermissions;
  final VoidCallback toss;
  final ValueChanged<int> choose;
  final VoidCallback pause;
  final ValueChanged<Set<int>>? onRevealChanged;
  final VoidCallback? onComplete;

  @override
  State<GuideRitualDialog> createState() => _GuideRitualDialogState();
}

class _GuideRitualDialogState extends State<GuideRitualDialog>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late int _settled;
  bool _active = true;
  bool _cardInFlight = false;
  int _flightIndex = 0;
  final _pile = GlobalKey(), _overlay = GlobalKey();
  final _revealTargets = List.generate(3, (_) => GlobalKey());
  Rect? _pileRect;
  List<Rect>? _docks, _ends;
  late final _handoff =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: _handoffMs),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted)
          setState(() {
            _docks = null;
            _ends = null;
          });
      });

  Rect? _globalTarget(int index) {
    final box = _revealTargets[index].currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return Rect.fromPoints(
      box.localToGlobal(Offset.zero),
      box.localToGlobal(box.size.bottomRight(Offset.zero)),
    );
  }

  void _measureHandoff({bool retry = true}) {
    if (!mounted || _docks == null || _ends != null) return;
    final targets = List.generate(
      _revealTargets.length,
      _globalTarget,
    ).whereType<Rect>().toList();
    if (targets.length != _revealTargets.length) {
      if (retry) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _measureHandoff(retry: false),
        );
        WidgetsBinding.instance.scheduleFrame();
      } else {
        // A replaced route or an interrupted layout must not lock the panel.
        setState(() => _docks = null);
      }
      return;
    }
    setState(() => _ends = targets);
    _handoff.forward(from: 0);
  }

  Widget _layer(Widget panel, {required bool handingOff}) {
    return Stack(
      key: _overlay,
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          ignoring: handingOff,
          child: ExcludeSemantics(
            excluding: handingOff,
            child: FadeTransition(
              opacity: handingOff
                  ? _handoff.drive(
                      CurveTween(
                        curve: const Interval(
                          0,
                          _dialogEnterMs / _handoffMs,
                          curve: Curves.easeOut,
                        ),
                      ),
                    )
                  : kAlwaysCompleteAnimation,
              child: panel,
            ),
          ),
        ),
        if (handingOff)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _handoff,
                  builder: (context, _) {
                    final root =
                        _overlay.currentContext!.findRenderObject()
                            as RenderBox;
                    final milliseconds = _handoff.value * _handoffMs;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (var i = 0; i < 3; i++)
                          _handoffCard(i, milliseconds, root),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _handoffCard(int i, double ms, RenderBox root) {
    final from = _docks![i];
    // Follow the real slot if the window changes size during the slide.
    final to = _ends == null ? from : _globalTarget(i) ?? _ends![i];
    final t = Curves.easeOutCubic.transform(
      ((ms - _dialogEnterMs - i * _staggerMs) / _slideMs).clamp(0.0, 1.0),
    );
    final width = from.width + (to.width - from.width) * t;
    final global = Offset.lerp(from.center, to.center, t)!;
    final center = root.hasSize ? root.globalToLocal(global) : global;
    return Positioned.fromRect(
      key: ValueKey('tarot-handoff-$i'),
      rect: Rect.fromCenter(
        center: center,
        width: width,
        height: width / tarotAspectRatio,
      ),
      child: RepaintBoundary(
        child: Material(
          shape: const TarotCardShape(),
          clipBehavior: Clip.antiAlias,
          elevation: 3 * (1 - t),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const TarotBackArt(),
              // Blend the two existing backs, keeping the card itself opaque.
              Opacity(
                opacity: t,
                child: const Image(
                  image: tarotFoilStillImage,
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
    _handoff.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _settle(int count) {
    if (!mounted || _settled == count) return;
    setState(() => _settled = count);
    final snapshot = widget.snapshot();
    if (snapshot != null &&
        snapshot.tarotFirst &&
        snapshot.stage == GuideStage.reading &&
        count == snapshot.tosses.length) {
      (widget.onComplete ?? widget.pause)();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.changes,
    builder: (context, _) => _dialog(context),
  );

  Widget _dialog(BuildContext context) {
    final theme = Theme.of(context);
    final motionOff = MediaQuery.disableAnimationsOf(context);
    final snapshot = widget.snapshot();
    final presentation = widget.presentation;
    final preparedTarot = widget.preparedTarot?.call();
    final serverTarotFirst = snapshot?.tarotFirst == true;
    final tarotFirst = preparedTarot != null || serverTarotFirst;
    final earlyTarot = widget.showingEarlyTarot?.call() == true;
    final cardInFlight = _cardInFlight && !motionOff;
    final pickingFirst =
        preparedTarot != null &&
        snapshot?.stage == GuideStage.cast &&
        (preparedTarot.length < TarotPosition.values.length || cardInFlight);
    final casting =
        snapshot != null &&
        !pickingFirst &&
        !earlyTarot &&
        (snapshot.stage == GuideStage.cast ||
            snapshot.tosses.length > _settled ||
            (serverTarotFirst && snapshot.stage == GuideStage.reading) ||
            (preparedTarot != null && snapshot.stage == GuideStage.draw));
    final picking =
        pickingFirst || (!casting && snapshot?.stage == GuideStage.draw);
    final selected = pickingFirst
        ? preparedTarot
        : snapshot?.selectedSlots ?? const <int>[];
    final slotCount = pickingFirst
        ? tarotDeck.length
        : snapshot?.slotCount ?? 0;
    if (motionOff && picking) presentation.preparation = 1;
    final preparing =
        !motionOff &&
        picking &&
        selected.isEmpty &&
        presentation.preparation < 1;
    final flippingEarly = earlyTarot && !cardInFlight;
    final flipping =
        flippingEarly ||
        (!casting &&
            !serverTarotFirst &&
            !cardInFlight &&
            snapshot?.stage == GuideStage.reading);
    final fullPage = snapshot != null && !casting && !flipping;
    final pick = (cardInFlight ? _flightIndex : selected.length).clamp(
      0,
      tarotPositionLabels.length - 1,
    );
    final title = casting
        ? '投掷铜钱'
        : flipping
        ? '翻开三张塔罗牌'
        : preparing
        ? '洗牌与切牌'
        : fullPage
        ? tarotPositionLabels[pick]
        : '选择三张塔罗牌';
    final step = casting || preparing
        ? null
        : fullPage
        ? const ['选取第一张牌', '选取第二张牌', '选取第三张牌'][pick]
        : flippingEarly
        ? '第 1 步 · 塔罗翻牌'
        : switch ((tarotFirst, flipping)) {
            (true, true) => '仪式完成',
            (false, true) => '第 2 步 · 塔罗翻牌',
            (true, false) => '第 1 步 · 塔罗选牌',
            (false, false) => '第 2 步 · 塔罗选牌',
          };
    final busy = widget.busy();
    final error = widget.error();
    final retry = widget.retry();
    final permission = widget.openAiPermissions?.call();
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final extraStageHeight = math.min(96.0, viewportHeight * 0.09);
    final tarot = snapshot == null || casting
        ? null
        : TarotRitualPanel(
            slotCount: slotCount,
            selectedSlots: selected,
            draw: flipping ? snapshot?.tarotDraw : null,
            revealed: presentation.revealed,
            busy: busy,
            selectionBlocked: retry != null && !flipping,
            active: _active,
            reducedMotion: motionOff,
            revealTargets: _revealTargets,
            captureDocks: (rects) => _docks = rects,
            hideFaces: flipping && _docks != null && !motionOff && _active,
            playEntrance: !presentation.fanOpened && selected.isEmpty,
            pile: _pileRect,
            choose: widget.choose,
            cardFlight: (flying) {
              if (_cardInFlight != flying) {
                setState(() {
                  _cardInFlight = flying;
                  if (flying) _flightIndex = selected.length;
                });
              }
            },
            preparation: preparing
                ? TarotDeckPreparation(
                    slotCount: slotCount,
                    cutIndex:
                        (pickingFirst ? null : snapshot?.tarotCutIndex) ??
                        _presentationCut(slotCount, presentation.seed),
                    pileKey: _pile,
                    initialProgress: presentation.preparation,
                    fanExtraHeight: extraStageHeight,
                    seed: presentation.seed,
                    active: _active,
                    reducedMotion: motionOff,
                    progress: (value) => presentation.preparation = value,
                    finish: () {
                      final b = _pile.currentContext?.findRenderObject();
                      if (b is RenderBox && b.hasSize)
                        _pileRect = b.localToGlobal(Offset.zero) & b.size;
                      setState(() => presentation.preparation = 1);
                    },
                  )
                : null,
            reveal: (slot) {
              setState(() {
                if (slot == null) {
                  presentation.revealed.addAll(
                    snapshot?.selectedSlots ?? const [],
                  );
                } else {
                  presentation.revealed.add(slot);
                }
              });
              widget.onRevealChanged?.call(
                Set.unmodifiable(presentation.revealed),
              );
            },
            finish: flippingEarly
                ? widget.finishTarot ?? widget.pause
                : widget.onComplete ?? widget.pause,
            finishLabel: flippingEarly ? '继续六爻起卦' : '查看解读',
          );
    if (picking && !preparing) presentation.fanOpened = true;
    if (motionOff || !_active) {
      _docks = null;
      _ends = null;
      _handoff.stop();
    }
    final handingOff = flipping && _docks != null;
    if (handingOff && _ends == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureHandoff());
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
    final pauseButton = IconButton(
      tooltip: context.uiLabel('暂停仪式'),
      icon: const Icon(Icons.close),
      onPressed: widget.pause,
    );
    final canContinue =
        flipping &&
        !handingOff &&
        !busy &&
        snapshot?.tarotDraw?.cards.every(
              (c) => presentation.revealed.contains(c.slot),
            ) ==
            true;
    final castPanel = casting
        ? CoinCastRitual(
            tosses: snapshot!.tosses,
            pending: busy,
            active: _active,
            reducedMotion: motionOff,
            showFirstTossHint: !presentation.tappedShell,
            stageHeightLimit: math.max(144, viewportHeight * .37),
            stageHeadroom: extraStageHeight,
            onToss: () {
              presentation.tappedShell = true;
              widget.toss();
            },
            onSettled: _settle,
          )
        : null;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...notices,
        if (snapshot == null)
          const UiText('这次算事的进度暂时无法读取。')
        else if (!fullPage && !casting)
          Material(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            color: theme.colorScheme.surface,
            child: Padding(padding: const EdgeInsets.all(12), child: tarot),
          ),
      ],
    );
    Widget fullHeader(String? number, String heading) => Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: Column(
        children: [
          Row(
            children: [
              pauseButton,
              Expanded(
                child: UiText(
                  number ?? heading,
                  textAlign: TextAlign.center,
                  style: number == null
                      ? theme.textTheme.titleLarge
                      : theme.textTheme.labelMedium,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          if (number != null)
            Semantics(
              header: true,
              liveRegion: true,
              child: UiText(
                heading,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
        ],
      ),
    );
    final surface = Column(
      key: const ValueKey('guide-ritual-surface'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fullPage)
          fullHeader(step, title)
        else
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              casting ? 10 : 18,
              casting ? 10 : 16,
              10,
              casting ? 8 : 12,
            ),
            child: Row(
              children: [
                if (casting) const SizedBox(width: 48),
                Expanded(
                  child: Column(
                    crossAxisAlignment: casting
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.start,
                    children: [
                      if (step != null) ...[
                        UiText(step, style: theme.textTheme.labelMedium),
                        const SizedBox(height: 4),
                      ],
                      Semantics(
                        container: true,
                        header: true,
                        child: UiText(
                          title,
                          style: theme.textTheme.headlineSmall,
                          textAlign: casting ? TextAlign.center : null,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: casting ? 48 : null, child: pauseButton),
              ],
            ),
          ),
        const Divider(height: 1),
        if (fullPage)
          Expanded(
            child: Column(
              children: [
                ...notices,
                Expanded(child: tarot!),
              ],
            ),
          )
        else ...[
          Expanded(
            child: castPanel != null
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...notices,
                        Expanded(child: castPanel),
                      ],
                    ),
                  )
                : flipping
                ? _RevealScroll(
                    ready: canContinue && _active,
                    finish: tarot!.finish,
                    finishLabel: tarot.finishLabel,
                    child: content,
                  )
                : SingleChildScrollView(
                    key: const ValueKey('cards'),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: content,
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: casting ? 8 : 16,
            ),
            child: OutlinedButton(
              onPressed: widget.pause,
              child: const UiText('暂停'),
            ),
          ),
        ],
      ],
    );
    const key = ValueKey('guide-ritual-dialog');
    final panel = fullPage
        ? Dialog.fullscreen(key: key, child: surface)
        : Dialog(
            key: key,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            constraints: const BoxConstraints(maxWidth: 460, maxHeight: 900),
            child: surface,
          );
    return _layer(panel, handingOff: handingOff);
  }
}

class _RevealScroll extends StatefulWidget {
  const _RevealScroll({
    required this.ready,
    required this.finish,
    required this.finishLabel,
    required this.child,
  });
  final bool ready;
  final VoidCallback finish;
  final String finishLabel;
  final Widget child;

  @override
  State<_RevealScroll> createState() => _RevealScrollState();
}

class _RevealScrollState extends State<_RevealScroll> {
  final _scroll = ScrollController();
  final _focus = FocusNode();
  int? _pointer;
  VelocityTracker? _velocity;
  double _overscroll = 0;
  bool _continuing = false;
  bool get _atBottom => _scroll.hasClients && _scroll.position.extentAfter < .5;

  void _finish() {
    if (!widget.ready || _continuing) return;
    _continuing = true;
    widget.finish();
  }

  void _clearDrag() {
    _pointer = null;
    _velocity = null;
    _overscroll = 0;
  }

  @override
  void didUpdateWidget(_RevealScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ready && !oldWidget.ready) {
      _continuing = false;
      _focus.requestFocus();
    }
    if (!widget.ready) {
      _clearDrag();
      _continuing = false;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _trackScroll(ScrollNotification event) {
    if (!widget.ready || event.depth != 0) return false;
    if (event is OverscrollNotification &&
        event.dragDetails != null &&
        event.overscroll > 0 &&
        _atBottom) {
      _overscroll += event.overscroll;
      if (_overscroll >= 72) _finish();
    } else if (event is ScrollUpdateNotification &&
        (event.scrollDelta ?? 0) < 0) {
      _overscroll = 0;
    } else if (event is ScrollEndNotification &&
        _overscroll > 0 &&
        _atBottom &&
        -(event.dragDetails?.primaryVelocity ?? 0) > 500) {
      _finish();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    autofocus: widget.ready,
    onKeyEvent: (_, event) {
      if (!widget.ready ||
          (event.logicalKey != LogicalKeyboardKey.enter &&
              event.logicalKey != LogicalKeyboardKey.space))
        return KeyEventResult.ignored;
      if (event is KeyDownEvent) _finish();
      return KeyEventResult.handled;
    },
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      hint: widget.ready ? context.uiLabel(widget.finishLabel) : null,
      customSemanticsActions: widget.ready
          ? {CustomSemanticsAction(label: context.uiLabel('继续')): _finish}
          : null,
      // Observe wheel events and release velocity without competing with
      // the Scrollable or the tap recognizers on the individual cards.
      child: Listener(
        onPointerDown: (event) {
          if (!widget.ready || _pointer != null) return;
          _overscroll = 0;
          _pointer = event.pointer;
          _velocity = VelocityTracker.withKind(event.kind)
            ..addPosition(event.timeStamp, event.position);
        },
        onPointerMove: (event) {
          if (event.pointer == _pointer)
            _velocity?.addPosition(event.timeStamp, event.position);
        },
        onPointerUp: (event) {
          if (event.pointer != _pointer) return;
          _velocity?.addPosition(event.timeStamp, event.position);
          final speed = -(_velocity?.getVelocity().pixelsPerSecond.dy ?? 0);
          if (_overscroll > 0 && _atBottom && speed > 500) _finish();
          _clearDrag();
        },
        onPointerCancel: (event) {
          if (event.pointer == _pointer) _clearDrag();
        },
        onPointerSignal: (event) {
          if (event is PointerScrollEvent &&
              event.scrollDelta.dy > 0 &&
              _atBottom)
            _finish();
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: _trackScroll,
          child: SingleChildScrollView(
            key: const ValueKey('cards'),
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

// For older snapshots the cut is visual only. Keep the same marker when resuming.
int? _presentationCut(int slotCount, int seed) {
  if (slotCount < 2) return null;
  final first = (slotCount * 0.45).ceil().clamp(1, slotCount - 1);
  final last = (slotCount * 0.55).floor().clamp(first, slotCount - 1);
  return first + (seed / (1 << 30) * (last - first + 1)).floor();
}
