import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

import 'coin_cast_scene.dart';
import 'coin_feedback.dart'
    if (dart.library.js_interop) 'coin_feedback_web.dart';
import 'coin_shake.dart';
import 'coin_toss_button.dart';
import 'coin_toss_motion.dart';
import 'coin_verse_flow.dart';

/// Presents coin tosses produced by the caller's existing casting flow.
class CoinCastRitual extends StatefulWidget {
  const CoinCastRitual({
    super.key,
    required this.tosses,
    required this.onToss,
    this.onSettled,
    this.pending = false,
    this.active = true,
    this.reducedMotion,
    this.showFirstTossHint = true,
    this.motionSeed,
    this.motionSource = coinMotionEvents,
    this.stageHeightLimit = double.infinity,
    this.stageHeadroom = 0,
  });

  final List<List<int>> tosses;
  final VoidCallback onToss;
  final ValueChanged<int>? onSettled;
  final bool pending;
  final bool active;
  final bool? reducedMotion;
  final bool showFirstTossHint;
  final int? motionSeed;
  final CoinMotionSource motionSource;
  final double stageHeightLimit;
  final double stageHeadroom;

  @override
  State<CoinCastRitual> createState() => _CoinCastRitualState();
}

class _CoinCastRitualState extends State<CoinCastRitual>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _flight =
      AnimationController(vsync: this, duration: coinTossDuration, value: 1)
        ..addStatusListener(_flightStatus)
        ..addListener(_landingFeedback);
  late final AnimationController _shake =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
        value: 1,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) setState(() {});
      });
  late final AnimationController _shellHint = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1240),
  );
  late final CoinFeedback _feedback;
  late final _tossStyles = CoinTossStyle.values.toList()
    ..shuffle(math.Random(widget.motionSeed));
  CoinTossStyle _shellStyle = CoinTossStyle.classic;
  late List<List<int>> _recorded;
  late List<List<int>> _visibleTosses;
  var _foreground = true;
  var _tickerEnabled = true;
  var _routeCurrent = true;
  StreamSubscription<AccelerometerEvent>? _motion;
  var _hasMotion = false;
  var _motionFailed = false;
  final _detector = CoinShakeDetector();
  Timer? _shakeCooldown;
  var _systemReduced = false;
  var _moving = false;
  var _landingPulses = 0;
  var _requestLatch = false;
  var _tappedShell = false;
  double _shellFaceAspect = CoinGround.maxFaceAspect;

  // The stage's final height also depends on wrapping text and safe areas.
  void _matchShellToGround(CoinGround ground) {
    final aspect = math.cos(ground.tilt);
    if ((_shellFaceAspect - aspect).abs() < .0001) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shellFaceAspect = aspect);
    });
  }

  bool get _available => widget.active && _foreground && _tickerEnabled;
  bool get _ready =>
      _available &&
      _routeCurrent &&
      !_requestLatch &&
      !_moving &&
      !_shake.isAnimating &&
      !widget.pending &&
      _recorded.length < coinCastLineNames.length;
  bool get _reduced => widget.reducedMotion ?? _systemReduced;
  bool get _canAnimate => _available && !_reduced;
  bool get _showHint =>
      widget.showFirstTossHint && !_tappedShell && _recorded.isEmpty;

  @override
  void initState() {
    super.initState();
    _feedback = CoinFeedback();
    _recorded = _snapshot(widget.tosses);
    _visibleTosses = _recorded;
    final binding = WidgetsBinding.instance;
    _foreground =
        binding.lifecycleState == null ||
        binding.lifecycleState == AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _systemReduced = MediaQuery.disableAnimationsOf(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _routeCurrent = ModalRoute.isCurrentOf(context) != false;
    _applyAvailability();
  }

  @override
  void didUpdateWidget(covariant CoinCastRitual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motionSource != oldWidget.motionSource) {
      _stopMotion();
      _motionFailed = false;
    }
    _receiveTosses();
    _applyAvailability();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (_foreground == foreground) return;
    setState(() {
      _foreground = foreground;
      _applyAvailability();
    });
  }

  void _applyAvailability() {
    if (!_canAnimate && _moving) _revealRecorded(notify: true);
    if (!_canAnimate && _shake.isAnimating) {
      _shake.stop();
      _shake.value = 1;
    }
    if (_canAnimate && _showHint && !widget.pending) {
      if (_shellHint.isDismissed && !_shellHint.isAnimating) {
        _shellHint.forward();
      }
    } else if (_shellHint.isAnimating) {
      _shellHint.value = 1;
    }
    if (!_available) _feedback.stop();
    if (!_available ||
        !_routeCurrent ||
        _recorded.length >= coinCastLineNames.length) {
      _stopMotion();
    } else if (_motion == null && !_motionFailed) {
      _listenForShake();
    }
  }

  void _listenForShake() {
    final events = widget.motionSource();
    if (events == null) return;
    _detector.reset();
    _motion = events.listen(
      (sample) {
        if (!_hasMotion) setState(() => _hasMotion = true);
        final ready = _ready && _shakeCooldown == null;
        if (_detector.add(sample, ready: ready)) _startToss();
      },
      onError: (Object _) => _motionUnavailable(),
      onDone: _motionUnavailable,
      cancelOnError: true,
    );
  }

  void _motionUnavailable() {
    setState(() {
      _motionFailed = true;
      _motion = null;
      _hasMotion = false;
    });
  }

  void _stopMotion() {
    _shakeCooldown?.cancel();
    _shakeCooldown = null;
    _motion?.cancel();
    _motion = null;
    _hasMotion = false;
  }

  void _pauseShake() {
    if (_motion == null) return;
    _shakeCooldown?.cancel();
    _shakeCooldown = Timer(const Duration(milliseconds: 300), () {
      _shakeCooldown = null;
    });
  }

  void _receiveTosses() {
    final incoming = widget.tosses;
    final previousCount = _recorded.length;
    if (_sameTosses(incoming, _recorded)) return;
    final wasMoving = _moving;
    _recorded = _snapshot(incoming);
    final newCount = _recorded.length;
    if (newCount == previousCount + 1 && !wasMoving && _canAnimate) {
      _moving = true;
      _landingPulses = 0;
      _flight.forward(from: 0);
      _feedback.play(reducedMotion: false);
    } else {
      final advanced =
          newCount > previousCount || (wasMoving && newCount == previousCount);
      _revealRecorded(notify: advanced);
      if (advanced && _available && _reduced)
        _feedback.play(reducedMotion: true);
    }
  }

  void _landingFeedback() {
    if (!_moving || !_canAnimate) return;
    final landed =
        coinLandingTimes.lastIndexWhere((time) => time <= _flight.value) + 1;
    if (landed <= _landingPulses) return;
    final first = _landingPulses == 0;
    _landingPulses = landed;
    _feedback.land(first: first);
  }

  void _flightStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _moving && mounted) {
      setState(() => _revealRecorded(notify: true));
    }
  }

  void _revealRecorded({required bool notify}) {
    _moving = false;
    _flight.stop();
    _flight.value = 1;
    _visibleTosses = _recorded;
    _feedback.stop();
    if (!notify) return;
    _pauseShake();
    final settled = _recorded;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_visibleTosses, settled) && !_moving) {
        widget.onSettled?.call(settled.length);
      }
    });
  }

  void _startToss() {
    if (!_ready) return;
    _pauseShake();
    setState(() {
      _requestLatch = true;
      _tappedShell = true;
      _shellStyle = _tossStyles[_recorded.length];
      _shellHint.value = 1;
    });
    _feedback.unlock();
    _feedback.pulse();
    if (_canAnimate) _shake.forward(from: 0);
    widget.onToss();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted)
        setState(() {
          _requestLatch = false;
        });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopMotion();
    _feedback.dispose();
    _flight.dispose();
    _shake.dispose();
    _shellHint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final complete = _visibleTosses.length == coinCastLineNames.length;
    final tossing = _moving || (widget.pending && !complete);
    final last = _visibleTosses.lastOrNull;
    final values = _visibleTosses.map(_lineValue).toList(growable: false);
    final buttonText = tossing
        ? context.uiLabel('正在投掷…')
        : complete
        ? context.uiLabel('六爻已成')
        : _showHint
        ? context.uiLabel(_hasMotion ? '轻摇手机或点击龟壳' : '点击龟壳开始投掷')
        : '${context.uiLabel('投掷第 ')}${values.length + 1}${context.uiLabel(' 次')}';
    final resultText = tossing
        ? context.uiLabel('静候落定…')
        : last == null
        ? ''
        : '${context.uiLabel(coinCastLineNames[values.length - 1])} · '
              '${last.map((face) => context.uiLabel(face == 2 ? '字' : '背')).join(' / ')} · ${values.last}';
    final countText = context
        .uiLabel('已完成 {count} / 6 次')
        .replaceFirst('{count}', values.length.toString());
    final scene = CoinCastScene(
      progress: _flight,
      style: _recorded.isEmpty
          ? CoinTossStyle.classic
          : _tossStyles[_recorded.length - 1],
      previousStyle: _recorded.length < 2
          ? CoinTossStyle.classic
          : _tossStyles[_recorded.length - 2],
      faces: _moving ? _recorded.lastOrNull : last,
      previous: last,
      values: values,
      moving: _moving,
      tossing: tossing,
      flowing: _canAnimate,
      stageHeightLimit: widget.stageHeightLimit,
      stageHeadroom: widget.stageHeadroom,
      onGroundLayout: _matchShellToGround,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fixedHeight = constraints.hasBoundedHeight;
            final compact = fixedHeight && constraints.maxHeight < 420;
            final shellHeight = fixedHeight
                ? (constraints.maxHeight * .19).clamp(44.0, 106.0)
                : 106.0;
            final inkStage = Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  left: -8,
                  right: -8,
                  child: CoinVerseFlow(flowing: _canAnimate),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      container: true,
                      header: true,
                      child: UiText(
                        '静心凝神，每次投掷时想着问题。',
                        style: compact
                            ? theme.textTheme.bodyMedium
                            : theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: compact ? 3 : 6),
                    UiText(
                      '六爻起卦',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: compact ? 6 : 10),
                    if (fixedHeight) Expanded(child: scene) else scene,
                    SizedBox(height: compact ? 6 : 12),
                  ],
                ),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (fixedHeight) Expanded(child: inkStage) else inkStage,
                Center(
                  child: CoinTossButton(
                    label: buttonText,
                    onPressed: _ready ? _startToss : null,
                    shake: _shake,
                    shakeDirection: _shellStyle.shake,
                    hint: _shellHint,
                    emphasizeLabel: _showHint && !tossing,
                    tossing: tossing,
                    shellHeight: shellHeight,
                    faceAspect: _shellFaceAspect,
                  ),
                ),
                const SizedBox(height: 6),
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.textScalerOf(context).scale(18),
                    ),
                    child: Text(
                      resultText,
                      textAlign: TextAlign.center,
                      style: tossing
                          ? theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            )
                          : theme.textTheme.bodySmall,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    countText,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

bool _sameTosses(List<List<int>> incoming, List<List<int>> previous) {
  if (incoming.length != previous.length) return false;
  for (var index = 0; index < incoming.length; index++) {
    if (!listEquals(incoming[index], previous[index])) return false;
  }
  return true;
}

List<List<int>> _snapshot(List<List<int>> tosses) {
  assert(
    tosses.length <= coinCastLineNames.length &&
        tosses.every(
          (toss) =>
              toss.length == 3 && toss.every((face) => face == 2 || face == 3),
        ),
  );
  return List.unmodifiable(tosses.map((toss) => List<int>.unmodifiable(toss)));
}

int _lineValue(List<int> toss) => toss.fold(0, (sum, face) => sum + face);
