import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

import 'coin_cast_scene.dart';
import 'coin_cast_guide.dart';
import 'coin_feedback.dart'
    if (dart.library.js_interop) 'coin_feedback_web.dart';
import 'coin_motion.dart' if (dart.library.js_interop) 'coin_motion_web.dart';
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
    this.claimCoinGuide,
    this.motionSeed,
    this.motionSamples,
    this.stageHeightLimit = double.infinity,
    this.stageHeadroom = 0,
  });

  final List<List<int>> tosses;
  final VoidCallback onToss;
  final ValueChanged<int>? onSettled;
  final bool pending;
  final bool active;
  final bool? reducedMotion;
  final Future<bool> Function()? claimCoinGuide;
  final int? motionSeed;
  final Stream<CoinMotionSample>? motionSamples;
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
  late final _writing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );
  late final AnimationController _shake =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
        value: 1,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) setState(() {});
      });
  bool _guideRequested = false;
  bool _showGuide = false;
  StreamSubscription<CoinMotionSample>? _motionSubscription;
  var _routeCurrent = true;
  late final CoinFeedback _feedback;
  late final _tossStyles = CoinTossStyle.values.toList()
    ..shuffle(math.Random(widget.motionSeed));
  CoinTossStyle _shellStyle = CoinTossStyle.classic;
  late List<List<int>> _recorded;
  late List<List<int>> _visibleTosses;
  var _foreground = true;
  var _tickerEnabled = true;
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
  bool get _reduced => widget.reducedMotion ?? _systemReduced;
  bool get _canAnimate => _available && !_reduced;
  bool get _canGuide =>
      _available &&
      _routeCurrent &&
      !widget.pending &&
      !_tappedShell &&
      _recorded.isEmpty;

  void _checkGuide() {
    if (!_canGuide) {
      _showGuide = false;
      return;
    }
    final claim = widget.claimCoinGuide;
    if (claim == null || _guideRequested) return;
    _guideRequested = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_canGuide || widget.claimCoinGuide != claim) return;
      final show = await claim();
      if (mounted && show && _canGuide && widget.claimCoinGuide == claim) {
        setState(() => _showGuide = true);
      }
    });
  }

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
    _routeCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _applyAvailability();
  }

  @override
  void didUpdateWidget(covariant CoinCastRitual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.claimCoinGuide != widget.claimCoinGuide) {
      _guideRequested = false;
      _showGuide = false;
    }
    if (oldWidget.motionSamples != widget.motionSamples) _stopMotion();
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

  void _stopMotion() {
    unawaited(_motionSubscription?.cancel());
    _motionSubscription = null;
  }

  void _applyAvailability() {
    if (!_available ||
        !_routeCurrent ||
        _recorded.length >= coinCastLineNames.length) {
      _stopMotion();
    } else if (_motionSubscription == null) {
      // Keep detecting the end of a shake during flight. _startToss rejects
      // all input until the coins have landed, including taps and shakes.
      final detector = CoinShakeDetector();
      _motionSubscription = (widget.motionSamples ?? coinMotionSamples).listen(
        (sample) {
          if (detector.add(sample)) _startToss();
        },
        // A missing or blocked accelerometer must never disable the shell.
        onError: (Object _) {},
      );
    }
    if (!_canAnimate && _moving) _revealRecorded(notify: true);
    if (!_canAnimate && _writing.isAnimating) _writing.value = 1;
    if (!_canAnimate && _shake.isAnimating) {
      _shake.stop();
      _shake.value = 1;
    }
    _checkGuide();
    if (!_available) _feedback.stop();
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
      setState(() => _revealRecorded(notify: true, landed: true));
    }
  }

  void _revealRecorded({required bool notify, bool landed = false}) {
    _moving = false;
    _flight.stop();
    _flight.value = 1;
    _visibleTosses = _recorded;
    _feedback.stop();
    if (_writing.isAnimating) _writing.value = 1;
    if (!notify) return;
    final settled = _recorded;
    void finish() {
      if (mounted && identical(_visibleTosses, settled) && !_moving) {
        widget.onSettled?.call(settled.length);
      }
    }

    if (landed && _canAnimate && isMovingCoinLine(_lineValue(settled.last))) {
      final stroke = _writing.forward(from: 0);
      // Only the sixth notification can take the user off the casting page.
      if (settled.length == coinCastLineNames.length) {
        stroke.whenCompleteOrCancel(finish);
        return;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => finish());
  }

  void _startToss() {
    if (!_available ||
        _requestLatch ||
        _moving ||
        _shake.isAnimating ||
        widget.pending ||
        _recorded.length >= coinCastLineNames.length)
      return;
    setState(() {
      _requestLatch = true;
      _tappedShell = true;
      _shellStyle = _tossStyles[_recorded.length];
      _showGuide = false;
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
    _writing.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final complete = _visibleTosses.length == coinCastLineNames.length;
    final tossing = _moving || (widget.pending && !complete);
    final ready =
        _available &&
        !_requestLatch &&
        !tossing &&
        !_shake.isAnimating &&
        _recorded.length < coinCastLineNames.length;
    final last = _visibleTosses.lastOrNull;
    final values = _visibleTosses.map(_lineValue).toList(growable: false);
    final buttonText = tossing
        ? context.uiLabel('正在投掷…')
        : complete
        ? context.uiLabel('六爻已成')
        : _showGuide
        ? context.uiLabel('一掷一爻，六次成卦')
        : '${context.uiLabel('投掷第 ')}${values.length + 1}${context.uiLabel(' 次')}';
    final scene = CoinCastScene(
      progress: _flight,
      writing: _writing,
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
    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fixedHeight = constraints.hasBoundedHeight;
          final compact = fixedHeight && constraints.maxHeight < 420;
          final shellHeight = fixedHeight
              ? (constraints.maxHeight * .19).clamp(44.0, 106.0)
              : 106.0;
          final guideHeight = fixedHeight
              ? (constraints.maxHeight - shellHeight - 130).clamp(110.0, 332.0)
              : math.min(280.0, constraints.maxWidth * .85);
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
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    CoinTossButton(
                      label: buttonText,
                      onPressed: ready ? _startToss : null,
                      shake: _shake,
                      shakeDirection: _shellStyle.shake,
                      tossing: tossing,
                      shellHeight: shellHeight,
                      faceAspect: _shellFaceAspect,
                    ),
                    if (_showGuide && ready)
                      Positioned(
                        top: -guideHeight,
                        width: constraints.maxWidth,
                        height: guideHeight + shellHeight + 4,
                        child: CoinCastGuide(
                          reducedMotion: _reduced,
                          shellHeight: shellHeight,
                          onEnd: () => setState(() => _showGuide = false),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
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
