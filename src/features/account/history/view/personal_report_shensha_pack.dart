part of 'personal_report_page.dart';

double _phase(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);

enum _PackStep { sealed, extracting, back, turning, face, advancing }

class _ShenPack extends StatefulWidget {
  const _ShenPack({required this.cards, required this.onCollect});
  final List<_ShenCard> cards;
  final VoidCallback onCollect;
  @override
  State<_ShenPack> createState() => _ShenPackState();
}

class _ShenPackState extends State<_ShenPack> with TickerProviderStateMixin {
  late final _guide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5400),
  );
  late final _lean = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 1,
    value: 0,
  );
  late final _motion = AnimationController(vsync: this)..addListener(_cues);
  final _sound = ShenPackSound();
  final _seam = _TearTrack();
  _PackStep _step = _PackStep.sealed;
  int _index = 0;
  double _previous = 0, _startTear = 0, _dx = 0;
  double _turnSide = 1, _exitSide = -1;
  bool get _rare => widget.cards[_index].rare;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _guide.value = 1;
    } else if (_step == _PackStep.sealed &&
        _guide.isDismissed &&
        !_guide.isAnimating) {
      _guide.forward();
    }
    if (widget.cards.any((c) => c.scene >= 0)) {
      unawaited(
        precacheImage(const AssetImage('$_shenArt/scenes.png'), context),
      );
    }
  }

  void _cues() {
    if (_step != _PackStep.turning) return;
    final t = _motion.value;
    bool crosses(double pos) => _previous < pos && t >= pos;
    if (crosses(_rare ? .41 : .24)) _sound.play('flip');
    if (_rare && crosses(.686)) _sound.play('burst');
    _previous = t;
  }

  // Each user gesture runs just one transition. No timer ever turns a back.
  void _play(_PackStep step, int ms) {
    final target = step == _PackStep.turning ? _PackStep.face : _PackStep.back;
    final skip = MediaQuery.disableAnimationsOf(context);
    void finish() {
      _lean.value = 0;
      setState(() {
        if (step == _PackStep.advancing) _index++;
        _step = target;
      });
    }

    if (skip) {
      if (step == _PackStep.turning) _sound.play('flip');
      finish();
      return;
    }
    setState(() {
      _step = step;
      _previous = 0;
    });
    _motion.duration = Duration(milliseconds: ms);
    _motion.forward(from: 0).then((_) {
      if (mounted) finish();
    });
  }

  void _open() {
    if (_step != _PackStep.sealed) return;
    _guide.stop();
    _startTear = _motion.value;
    if (_startTear == 0) _sound.play('tear');
    _play(_PackStep.extracting, 1260 - (350 * _startTear).round());
  }

  void _drag(Offset p, double width) {
    if (_step != _PackStep.sealed) return;
    final progress = _seam.extend(p, width);
    if (progress <= _motion.value) return;
    if (_motion.value == 0) {
      _guide.stop();
      _sound.play('tear');
    }
    _motion.value = progress;
    if (progress == 1) _open();
  }

  void _release(DragEndDetails d) {
    if (_step != _PackStep.sealed) return;
    if (_motion.value >= .8 || _seam.flicked(d.primaryVelocity ?? 0)) {
      _open();
    }
  }

  void _turn([double side = 1]) {
    if (_step != _PackStep.back) return;
    _lean.stop();
    _turnSide = side;
    if (_rare && !MediaQuery.disableAnimationsOf(context)) _sound.play('glow');
    _play(_PackStep.turning, _rare ? 2800 : 690);
  }

  void _advance([double side = -1]) {
    if (_step != _PackStep.face || _index + 1 == widget.cards.length) return;
    _lean.stop();
    _exitSide = side;
    _play(_PackStep.advancing, (310 - 140 * _lean.value.abs()).round());
  }

  void _resetLean() {
    if (_step == _PackStep.back || _step == _PackStep.face) {
      _lean.animateTo(
        0,
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeOut,
      );
    }
  }

  void _swipe(DragEndDetails d, double width) {
    final speed = d.primaryVelocity ?? 0;
    if (_dx.abs() < width * .12 && speed.abs() < 360) {
      _resetLean();
      return;
    }
    final side = (_dx.abs() > 8 ? _dx : speed).sign;
    if (_step == _PackStep.back) {
      _turn(side);
    } else {
      _advance(side);
    }
  }

  @override
  void dispose() {
    _guide.dispose();
    _lean.dispose();
    _motion.dispose();
    _sound.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final darkSurface = isDark ? theme.colorScheme.surface : null;
    final count = widget.cards.length;
    final card = widget.cards[_index];
    final last = _index == count - 1;
    final sealed = _step == _PackStep.sealed;
    final extracting = _step == _PackStep.extracting;
    final waiting = _step == _PackStep.back;
    final turning = _step == _PackStep.turning;
    final done = _step == _PackStep.face;
    final transit = _step == _PackStep.advancing;
    final intro = sealed || extracting;
    final rare = (turning || done) && card.rare;
    final action = _reportWords(context, ('全部收下', 'Collect all'));
    final top = _reportWords(context, ('命盘限定', 'BIRTH CHART EDITION'));
    final result = rare
        ? _reportWords(context, ('UR  ·  超稀有', 'UR  ·  ULTRA RARE'))
        : '${card.grade}  ·  ${_shenName(context, card.name)}';

    return LayoutBuilder(
      builder: (context, box) {
        // Keep the sky full-bleed. Only the interactive layout avoids the bars.
        final insets = MediaQuery.paddingOf(context);
        final w = box.maxWidth;
        final h = math.max(1.0, box.maxHeight - insets.vertical);
        final compact = h < 445;
        final footer = compact ? 58.0 : math.min(108.0, h * .16);
        final header = compact ? 8.0 : math.min(94.0, h * .15);
        final zone = h - header - footer;
        final packWidth = math.max(
          1.0,
          math.min(math.min(335.0, w * .74), zone * .584),
        );
        final packHeight = packWidth * 1.64;
        final cardWidth = math.max(
          1.0,
          math.min(math.min(390.0, w * .835), zone * 5 / 7),
        );
        final mid = insets.top + header + zone / 2;
        final packLeft = (w - packWidth) / 2;
        final seal = mid - packHeight * .398;
        final paper = RepaintBoundary(
          child: FittedBox(
            child: SizedBox(
              width: 400,
              height: 656,
              child: CustomPaint(
                foregroundPainter: _FoilPrint(count),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 191, 13, 133),
                  child: _shenScene(-1),
                ),
              ),
            ),
          ),
        );

        // Reserve the margins for navigation, even in a standalone report.
        return SwipeBack(
          onBack: () => Navigator.of(context).maybePop(),
          child: ClipRect(
            child: AnimatedBuilder(
              animation: Listenable.merge([_motion, _lean]),
              child: turning || done || transit ? _ShenPrint(card) : null,
              builder: (context, front) {
                final t = _motion.value;
                final cutEnd = .28 * (1 - _startTear);
                final exit = extracting ? _phase(t, cutEnd, 1) : 0.0;
                final tear = sealed
                    ? t
                    : cutEnd == 0
                    ? 1.0
                    : _startTear + (1 - _startTear) * _phase(t, 0, cutEnd);
                final lift = Curves.easeIn.transform(_phase(exit, 0, .42));
                final drop = Curves.easeIn.transform(_phase(exit, .12, .87));
                final deal = Curves.easeInOut.transform(_phase(exit, .12, 1));
                final flip = done || transit
                    ? 1.0
                    : turning
                    ? t
                    : 0.0;
                final sweep = Curves.easeInOut.transform(
                  rare ? _phase(flip, .508, .864) : _phase(flip, 0, .84),
                );
                // Only the back tilts during a drag. UR settles before glowing.
                final grip = waiting
                    ? _lean.value
                    : turning
                    ? _lean.value *
                          (rare
                              ? 1 - Curves.easeOut.transform(_phase(t, 0, .13))
                              : 1 - sweep)
                    : 0.0;
                // While held, the face tracks the finger 1:1. Continue from
                // that exact displacement on release instead of replaying from zero.
                final slide = transit
                    ? _lean.value +
                          (_exitSide * 1.16 - _lean.value) *
                              Curves.easeOutQuad.transform(t)
                    : done
                    ? _lean.value
                    : 0.0;
                final exposed = Curves.easeOut.transform(
                  _phase(slide.abs(), 0, .76),
                );
                final turn = sweep + grip.abs() * .31;
                final shine = _phase(flip, rare ? .78 : .59, 1);
                final showing = turn >= .5;
                final titleOpacity = intro
                    ? 1 - _phase(exit, 0, .3)
                    : showing
                    ? _phase(flip, rare ? .75 : .48, .98) * (1 - exposed)
                    : turning
                    ? 1 - _phase(flip, 0, .17)
                    : 1.0;
                final gilded = rare && flip > .21;
                final starInk = gilded
                    ? (isDark ? _shenGold : const Color(0xffb66b18))
                    : isDark
                    ? const Color(0xff9eb7ea)
                    : const Color(0xff7d8fbc);
                final skyT = rare
                    ? flip
                    : intro
                    ? exit
                    : 1.0;
                final rest = count - _index - 1;
                final scatter = rare && rest > 0 && flip > .18 && flip < .86;
                final fan = !scatter
                    ? 0.0
                    : Curves.easeInOut.transform(_phase(flip, .18, .44)) *
                          (1 -
                              Curves.easeInOut.transform(
                                _phase(flip, .59, .86),
                              ));
                final rush = rare
                    ? Curves.easeInOut.transform(_phase(flip, .19, .48)) *
                          (1 -
                              Curves.easeInOut.transform(
                                _phase(flip, .51, .76),
                              ))
                    : 0.0;
                final flight = math.sin(math.pi * (intro ? deal : turn));
                final scale = intro
                    ? .78 + .22 * deal
                    : 1 -
                          .40 * rush +
                          (rare ? .095 : .04) *
                              math.sin(
                                math.pi *
                                    _phase(
                                      flip,
                                      rare ? .62 : .16,
                                      rare ? .91 : .9,
                                    ),
                              );
                final lower = mid - cardWidth * .7;
                const back = RepaintBoundary(
                  child: CustomPaint(painter: _ShenReverse()),
                );

                final cut = intro ? _TornLip(tear, _seam) : null;
                Widget wrapper() {
                  return Positioned(
                    left: packLeft,
                    top: mid - packHeight * .5 + drop * (h + packHeight * .5),
                    width: packWidth,
                    height: packHeight,
                    child: Transform.rotate(
                      angle: -drop * .12,
                      child: CustomPaint(
                        foregroundPainter: _LipInk(cut!),
                        child: ClipPath(clipper: cut, child: paper),
                      ),
                    ),
                  );
                }

                Widget companion(int distance) {
                  // A stack opens into an orbit, then nests behind the featured card.
                  final slot = distance - 1;
                  final angle =
                      -2.34 +
                      slot * 2 * math.pi / math.max(1, rest) +
                      (flip - .52) * 2.4;
                  final depth = (1 + math.sin(angle)) * .5;
                  final layer = math.min(distance - exposed, 3.0);
                  final base = intro ? .78 + .22 * deal : 1.0;
                  final mini =
                      (1 - .026 * layer) * base * (1 - fan) +
                      (.31 + .17 * depth) * fan;
                  final x =
                      layer * 4.0 * (1 - fan) +
                      math.cos(angle) * fan * w * .445;
                  final y =
                      -layer * 4.0 * (1 - fan) +
                      math.sin(angle) * fan * zone * .38;
                  final spin = math.pi * .38 * fan * math.sin(9 * flip + slot);
                  return Positioned(
                    key: ValueKey(('shen-companion', distance)),
                    width: cardWidth,
                    height: cardWidth * 1.4,
                    top: lower + y,
                    left: (w - cardWidth) / 2 + x,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, .001)
                        ..rotateZ(layer * .024 + fan * (math.cos(angle) * .44))
                        ..scaleByDouble(mini, mini, 1, 1)
                        ..rotateY(spin),
                      child: back,
                    ),
                  );
                }

                return Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.hardEdge,
                  children: [
                    CustomPaint(
                      key: const ValueKey('shen-sky'),
                      painter: _ShenSky(
                        skyT,
                        mid,
                        rare,
                        darkSurface: darkSurface,
                      ),
                    ),
                    if (transit && card.rare)
                      Opacity(
                        opacity: 1 - Curves.easeOut.transform(t),
                        child: CustomPaint(
                          painter: _ShenSky(
                            1,
                            mid,
                            true,
                            darkSurface: darkSurface,
                          ),
                        ),
                      ),
                    if (intro && drop < 1)
                      Positioned(
                        top: seal + drop * h,
                        left: packLeft,
                        width: packWidth,
                        height: packHeight * .898,
                        child: Opacity(
                          opacity: (1 - drop) * (1 - lift),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? const Color(0x75030917)
                                      : const Color(0x41213667),
                                  blurRadius: 28,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (!compact && titleOpacity > 0)
                      Positioned(
                        top: insets.top,
                        height: header,
                        left: 12,
                        right: 12,
                        child: Center(
                          child: Opacity(
                            opacity: titleOpacity,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome,
                                    size: 17,
                                    color: starInk,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    child: Text(
                                      showing ? result : top,
                                      style: TextStyle(
                                        fontSize: gilded ? 22 : 18,
                                        letterSpacing: 2,
                                        fontWeight: FontWeight.w800,
                                        color: gilded
                                            ? (isDark
                                                  ? const Color(0xffffdfa2)
                                                  : const Color(0xff804309))
                                            : isDark
                                            ? const Color(0xffe3ebff)
                                            : const Color(0xff283960),
                                        shadows: gilded && isDark
                                            ? const [
                                                Shadow(
                                                  blurRadius: 16,
                                                  color: Color(0xbaffaa4a),
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.auto_awesome,
                                    size: 17,
                                    color: starInk,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (!intro || exit > .10) ...[
                      if (rare && flip > 0 && flip < .6)
                        Positioned(
                          key: const ValueKey('shen-gold-leak'),
                          left: (w - cardWidth) / 2,
                          width: cardWidth,
                          top: mid - cardWidth * .7 * scale + 2,
                          height: cardWidth * .2,
                          child: CustomPaint(
                            painter: _MouthLight(
                              _phase(flip, .015, .25) *
                                  (1 - _phase(flip, .41, .60)),
                              flip,
                            ),
                          ),
                        ),
                      for (int d = math.min(rest, scatter ? 8 : 3); d > 0; d--)
                        companion(d),
                      Positioned(
                        key: const ValueKey('shen-reveal'),
                        top: lower - (intro ? flight * zone * .052 : 0),
                        left: (w - cardWidth) / 2,
                        width: cardWidth,
                        height: cardWidth * 1.4,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, -.0011)
                            ..translateByDouble(
                              grip * cardWidth * .105 + slide * w,
                              14 * slide.abs(),
                              0,
                              1,
                            )
                            ..rotateZ(
                              intro
                                  ? -.08 * flight
                                  : -.14 * rush + grip * .038 + slide * .18,
                            )
                            ..scaleByDouble(scale, scale, 1, 1)
                            ..rotateY(
                              (turn < .5 ? turn : turn - 1) *
                                  math.pi *
                                  (waiting ? grip.sign : _turnSide),
                            ),
                          child: !showing
                              ? KeyedSubtree(
                                  key: const ValueKey('shen-card-back'),
                                  child: back,
                                )
                              : Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    front!,
                                    if (shine > 0 && shine < 1)
                                      CustomPaint(
                                        painter: _FoilShine(shine, rare),
                                      ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                    if (intro && drop < 1) ...[
                      wrapper(),
                      if (tear > 0 && lift < 1)
                        Positioned(
                          key: const ValueKey('shen-torn-seam'),
                          left:
                              packLeft +
                              (_seam.reverse ? packWidth * (1 - tear) : 0),
                          top: mid - packHeight * .5,
                          width: packWidth * tear,
                          height: packHeight * .102,
                          child: Transform.flip(
                            flipX: _seam.reverse,
                            child: CustomPaint(painter: _FoilCurl(cut!, lift)),
                          ),
                        ),
                      if (sealed && tear == 0)
                        Positioned(
                          left: packLeft,
                          top: mid - packHeight * .5,
                          width: packWidth,
                          height: packHeight,
                          child: IgnorePointer(
                            child: RepaintBoundary(
                              child: CustomPaint(
                                key: const ValueKey('shen-gesture'),
                                painter: _TearGuide(
                                  _guide,
                                  MediaQuery.disableAnimationsOf(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                    if (rare && turning && t > .61 && t < .762)
                      IgnorePointer(
                        child: CustomPaint(
                          painter: _RareFlash(_phase(t, .61, .762), mid),
                        ),
                      ),
                    // A horizontal recognizer inside the package wins over the
                    // app's horizontal back recognizer. Pan would wait twice as long.
                    if (sealed)
                      Positioned(
                        key: const ValueKey('shen-pack'),
                        top: mid - packHeight / 2 - 6,
                        height: packHeight + 12,
                        left: packLeft,
                        width: packWidth,
                        child: _PackTarget(
                          label: _reportWords(context, ('拆开卡包', 'Open pack')),
                          activate: _open,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            dragStartBehavior: DragStartBehavior.down,
                            onTapDown: (_) => _sound.prepare(),
                            onTap: _open,
                            onHorizontalDragStart: (d) {
                              _sound.prepare();
                              _seam.start(
                                d.localPosition,
                                packWidth,
                                packHeight / 2 + 14,
                              );
                            },
                            onHorizontalDragUpdate: (d) =>
                                _drag(d.localPosition, packWidth),
                            onHorizontalDragEnd: _release,
                          ),
                        ),
                      ),
                    // Never let a swipe on a moving card or the last face pop the route.
                    if (extracting || turning || transit || (last && done))
                      Positioned(
                        left: (w - cardWidth) / 2,
                        width: cardWidth,
                        top: extracting
                            ? math.min(lower, mid - packHeight / 2)
                            : lower,
                        height: extracting
                            ? math.max(packHeight, cardWidth * 1.4)
                            : cardWidth * 1.4,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onHorizontalDragStart: (_) {},
                        ),
                      ),
                    if (waiting || (done && !last))
                      Positioned(
                        left: (w - cardWidth) / 2,
                        width: cardWidth,
                        top: lower,
                        height: cardWidth * 1.4,
                        child: _PackTarget(
                          key: ValueKey(waiting ? 'shen-flip' : 'shen-slide'),
                          label: waiting
                              ? _reportWords(context, ('翻开卡牌', 'Turn card'))
                              : _reportWords(context, (
                                  '滑出当前卡牌',
                                  'Slide card away',
                                )),
                          activate: waiting ? _turn : _advance,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onTap: waiting ? _turn : null,
                            dragStartBehavior: DragStartBehavior.down,
                            onHorizontalDragStart: (_) {
                              _lean.stop();
                              _dx =
                                  _lean.value * (waiting ? cardWidth * .56 : w);
                            },
                            onHorizontalDragUpdate: (d) {
                              _dx += d.delta.dx;
                              if (done ||
                                  !MediaQuery.disableAnimationsOf(context)) {
                                _lean.value =
                                    (_dx / (waiting ? cardWidth * .56 : w))
                                        .clamp(-1.0, 1.0);
                              }
                            },
                            onHorizontalDragCancel: _resetLean,
                            onHorizontalDragEnd: (d) => _swipe(d, cardWidth),
                          ),
                        ),
                      ),
                    if (!intro && !(done && last))
                      Positioned(
                        left: 0,
                        right: 0,
                        height: footer,
                        bottom: insets.bottom,
                        child: Center(
                          child: Text(
                            '${_index + 1} / $count',
                            key: const ValueKey('shen-progress'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xffdae6ff)
                                  : const Color(0xff34466a),
                            ),
                          ),
                        ),
                      ),
                    if (done && last)
                      Positioned(
                        left: 10,
                        right: 10,
                        height: footer,
                        bottom: insets.bottom,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: FilledButton(
                              key: const ValueKey('shen-collect'),
                              style: FilledButton.styleFrom(
                                backgroundColor: gilded
                                    ? const Color(0xffffdf99)
                                    : isDark
                                    ? const Color(0xffc8daff)
                                    : const Color(0xff223861),
                                foregroundColor: gilded
                                    ? const Color(0xff2e2137)
                                    : isDark
                                    ? const Color(0xff142139)
                                    : Colors.white,
                                minimumSize: const Size(207, 49),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: widget.onCollect,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${_index + 1} / $count',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    action,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  const Icon(Icons.check_rounded, size: 22),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// Keep button semantics and keyboard activation without painting a second CTA.
class _PackTarget extends StatelessWidget {
  const _PackTarget({
    super.key,
    required this.label,
    required this.activate,
    required this.child,
  });
  final String label;
  final VoidCallback activate;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    onTap: activate,
    child: CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): activate,
        const SingleActivator(LogicalKeyboardKey.space): activate,
      },
      child: Focus(
        child: MouseRegion(cursor: SystemMouseCursors.click, child: child),
      ),
    ),
  );
}

// All foil geometry, including the artwork, uses the same 400 x 656 space.
// Keep only the furthest cut. Re-gripping the packet can't heal the foil.
class _TearTrack {
  final _heights = Float64List(401);
  final double _grain = math.Random().nextDouble() * math.pi * 2;
  double _originY = 0, _end = 0, _height = 0, _startX = 0, _startCut = 0;
  bool _active = false;
  bool reverse = false;

  void start(Offset p, double width, double bottom) {
    _active = p.dy <= bottom;
    _originY = p.dy * 400 / width - _height / .62;
    _startX = p.dx / width;
    _startCut = _end / 400;
  }

  bool flicked(double velocity) =>
      _active &&
      (reverse ? -velocity : velocity) > 520 &&
      _end / 400 - _startCut > .25;

  double extend(Offset p, double width) {
    if (!_active) return _end / 400;
    if (_end == 0) reverse = p.dx / width < _startX;
    final from = reverse ? 1 - _startX : _startX;
    final to = reverse ? 1 - p.dx / width : p.dx / width;
    final travel = to - from;
    if (travel <= 0) return _end / 400;
    // Close to the split, track the fingertip. A grip elsewhere uses the
    // available space towards the edge, so a thumb needn't leave the screen.
    final direct = (from - _startCut).abs() <= .16;
    final reach = (1 - from).clamp(.17, .48);
    final x =
        400 *
        (direct ? to : _startCut + travel / reach * (1 - _startCut)).clamp(
          0.0,
          1.0,
        );
    if (x <= _end) return _end / 400;
    // Smooth touch jitter, but retain the user's slow vertical movements.
    final target = ((p.dy * 400 / width - _originY) * .62).clamp(-14.0, 14.0);
    final y = _height + (target - _height) * (1 - math.exp(-.105 * (x - _end)));
    for (int i = _end.floor() + 1; i <= x; i++) {
      _heights[i] = _height + (y - _height) * (i - _end) / (x - _end);
    }
    _height = y;
    _end = x;
    return x / 400;
  }

  double edge(double x) {
    final y = x >= _end ? _height : _heights[x.floor()];
    final grain =
        4.8 * math.sin(x * .047 + _grain) +
        2.6 * math.sin(x * .113 + .3) +
        1.8 * math.sin(x * .37 + _grain) +
        1.45 * math.sin(x * 1.97) +
        .96 * math.sin(x * 2.79 + _grain);
    return (56 + grain + y).clamp(35.0, 73.0);
  }
}

class _TornLip extends CustomClipper<Path> {
  final _TearTrack track;
  _TornLip(this.progress, this.track) {
    tip = progress == 0
        ? const Offset(17, 57)
        : Offset(400 * progress, track.edge(400 * progress));
    if (progress == 0) {
      edge
        ..moveTo(0, 64)
        ..lineTo(6, 62)
        ..lineTo(9, 59)
        ..lineTo(17, 57);
    } else {
      edge.moveTo(0, track.edge(0));
      for (double i = 1.5; i < tip.dx; i += 1.5) {
        edge.lineTo(i, track.edge(i));
      }
      edge.lineTo(tip.dx, tip.dy);
    }
  }
  final double progress;
  final Path edge = Path();
  late final Offset tip;
  double get crease => progress == 0
      ? 0
      : tip.dx - math.min(tip.dx * .48, 19 + 5 * math.sin(progress * 11));
  @override
  Path getClip(Size size) {
    final shape = Path.from(edge);
    if (progress == 0) {
      shape
        ..lineTo(7, 52)
        ..lineTo(0, 48)
        ..lineTo(0, 0);
    } else if (progress < 1) {
      shape.lineTo(crease, 0);
    }
    if (progress < 1) shape.lineTo(400, 0);
    shape
      ..lineTo(400, 656)
      ..lineTo(0, 656)
      ..close();
    final matrix = Matrix4.identity();
    if (track.reverse) matrix.translateByDouble(size.width, 0, 0, 1);
    matrix.scaleByDouble(
      (track.reverse ? -size.width : size.width) / 400,
      size.height / 656,
      1,
      1,
    );
    return shape.transform(matrix.storage);
  }

  @override
  bool shouldReclip(_TornLip old) => old.progress != progress;
}

// A short silver lining shows the depth of the mouth without a laser-straight guide.
class _LipInk extends CustomPainter {
  const _LipInk(this.cut);
  final _TornLip cut;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    if (cut.track.reverse) c.translate(size.width, 0);
    c.scale(
      (cut.track.reverse ? -size.width : size.width) / 400,
      size.width / 400,
    );
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(
      cut.edge,
      ink
        ..color = const Color(0xff22405e)
        ..strokeWidth = 4,
    );
    c.drawPath(
      cut.edge,
      ink
        ..color = const Color(0xffdef6ff)
        ..strokeWidth = 2,
    );
    if (cut.progress == 0) {
      c.drawPath(
        Path()
          ..moveTo(0, 48)
          ..lineTo(17, 57)
          ..lineTo(2, 55)
          ..close(),
        Paint()..color = const Color(0xff9ddddd),
      );
    } else if (cut.progress < 1) {
      // Tension creases converge at the point where the two layers separate.
      c.clipRect(const Rect.fromLTWH(0, 0, 400, 86));
      c.translate(cut.tip.dx, cut.tip.dy);
      for (final (x, y, dy) in const [
        (52.0, 14.0, 5.0),
        (73.0, -18.0, 4.0),
        (32.0, 23.0, 3.0),
      ]) {
        final ridge = Path()
          ..moveTo(0, 0)
          ..lineTo(x, y)
          ..lineTo(x * .4, y * .4 + dy)
          ..close();
        c.drawPath(ridge, Paint()..color = Colors.white24);
        c.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(x, y)
            ..lineTo(x * .4, y * .4 - dy)
            ..close(),
          Paint()..color = Colors.black12,
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_LipInk old) => cut.progress != old.cut.progress;
}

void _sparkAt(Canvas c, Offset p, double radius) {
  c.drawCircle(
    p,
    radius,
    Paint()
      ..shader = ui.Gradient.radial(
        p,
        radius,
        const [Color(0xfffffee1), Color(0xb854eaff), Color(0x0068dfff)],
        const [0, .31, 1],
      ),
  );
  c.drawPath(
    _printStar(p, radius * .5, points: 4),
    Paint()..color = Colors.white,
  );
}

// The welded strip turns inside out at the moving diagonal crease.
// Its free end curls away from the tip as more foil becomes available.
class _FoilCurl extends CustomPainter {
  const _FoilCurl(this.cut, this.fly);
  final _TornLip cut;
  final double fly;
  @override
  void paint(Canvas c, Size size) {
    final tip = cut.tip;
    final len = tip.dx;
    final fold = len - cut.crease;
    final slope = .67 + .1 * math.sin(len * .014) + (56 - tip.dy) * .004;
    final curl = math.min(1.0, len / 92);
    c.save();
    c.scale(size.height / (656 * .102));
    c.translate(tip.dx + fly * 232, tip.dy - fly * 173);
    c.rotate(-fly * 1.3);
    Offset ribbon(double s, double v) {
      // s measures the length of released material, v runs from torn lip to crimp.
      final bend = 1 - math.exp(-s / 65);
      final travel = s * (.72 + bend * .17);
      // The grip straightens the ribbon near the tear. Gravity bends its loose end.
      final y = -slope * (s * .24 + 47 * bend) + .00074 * s * s;
      final twist = 1 - bend * (.49 + .23 * math.sin(s * .029));
      final otherEdge = cut.track.edge(math.max(0.0, len - s));
      final thickness = tip.dy + (otherEdge - tip.dy) * bend;
      return Offset(
        travel - fold * v * twist,
        y - tip.dy * twist + (1 - v) * thickness * twist,
      );
    }

    final band = Path()..moveTo(0, 0);
    void edge(double s, double v) {
      final p = ribbon(s, v);
      band.lineTo(p.dx, p.dy);
    }

    for (double s = 1.5; s < len; s += 1.5) {
      edge(s, 0);
    }
    edge(len, 0);
    edge(len, 1);
    for (double s = len - 2; s > 0; s -= 2) {
      edge(s, 1);
    }
    edge(0, 1);
    band.close();
    final paint = Paint();
    c.drawShadow(band, const Color(0xff10284b), 5 * curl, false);
    c.save();
    c.clipPath(band);
    c.drawPaint(
      paint
        ..shader = ui.Gradient.linear(
          Offset(-fold * .85, -tip.dy * .55),
          Offset(82, -tip.dy),
          const [
            Color(0xff174261),
            Color(0xff579eb5),
            Color(0xffc7e5ed),
            Color(0xfff9f9ec),
            Color(0xff8cacbd),
            Color(0xff304e70),
            Color(0xff71acc2),
            Color(0xffd6edee),
          ],
          const [0, .075, .19, .235, .38, .55, .82, 1],
          TileMode.mirror,
        ),
    );
    paint
      ..shader = null
      ..strokeWidth = 1.5;
    for (double s = len; s > 0; s -= 4.4) {
      c.drawLine(
        ribbon(s, .38),
        ribbon(s, 1),
        paint..color = const Color(0x76203653),
      );
      c.drawLine(
        ribbon(s - 1.6, .38),
        ribbon(s - 1.6, 1),
        paint..color = Colors.white54,
      );
    }
    c.restore();
    c.drawPath(
      band,
      paint
        ..color = const Color(0xaae7fcff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    if (fly == 0) _sparkAt(c, Offset.zero, 20);
    c.restore();
  }

  @override
  bool shouldRepaint(_FoilCurl old) =>
      old.cut.progress != cut.progress || old.fly != fly;
}

class _TearGuide extends CustomPainter {
  _TearGuide(this.guide, this.still) : super(repaint: guide);
  final AnimationController guide;
  final bool still;
  @override
  void paint(Canvas c, Size size) {
    final t = still || guide.isCompleted ? .16 : (guide.value * 2) % 1;
    c.save();
    c.scale(size.width / 400);
    _sparkAt(c, const Offset(14, 57), 26 + 6 * math.sin(t * math.pi * 6));
    final a = _phase(t, .03, .13) * (1 - _phase(t, .66, .81));
    if (a > 0) {
      final u = Curves.easeInOut.transform(_phase(t, .18, .74));
      final x = 14 + 298 * u;
      double height(double x) =>
          55 - 6 * math.sin((x - 14) * .023) + 2 * math.sin(x * .052);
      final ink = Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (double i = x; i > math.max(14, x - 68); i -= 5) {
        c.drawCircle(
          Offset(i, height(i)),
          2.8,
          ink..color = Colors.white.withValues(alpha: a * (1 - (x - i) / 68)),
        );
      }
      c.translate(x, height(x));
      c.scale(.86);
      c.rotate(-.34 + .45 * u);
      final finger = Path()
        ..moveTo(-6, 34)
        ..lineTo(-6, 6)
        ..cubicTo(-6, -4, 6, -4, 6, 6)
        ..lineTo(6, 22)
        ..quadraticBezierTo(12, 15, 18, 22)
        ..quadraticBezierTo(24, 18, 29, 25)
        ..quadraticBezierTo(40, 21, 40, 34)
        ..lineTo(40, 43)
        ..cubicTo(39, 62, 30, 66, 21, 66)
        ..lineTo(12, 66)
        ..quadraticBezierTo(4, 66, -3, 59)
        ..lineTo(-21, 39)
        ..cubicTo(-26, 33, -19, 26, -13, 30)
        ..lineTo(-6, 36)
        ..close();
      c.drawPath(
        finger,
        ink..color = const Color(0xfffffbef).withValues(alpha: a),
      );
      c.drawPath(
        finger,
        ink
          ..color = const Color(0xff28385b).withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_TearGuide old) =>
      guide != old.guide || still != old.still;
}

class _MouthLight extends CustomPainter {
  const _MouthLight(this.strength, this.t);
  final double strength, t;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final center = Offset(w * .5, 0);
    const gold = Color(0xffffba37);
    const pale = Color(0xfffff3bd);
    final rnd = math.Random(733);
    // The first glint escapes around the upper edge of the selected card.
    canvas.save();
    canvas.translate(w * .5, 0);
    canvas.scale(1, .41);
    final radius = w * .69;
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          radius,
          [
            pale.withValues(alpha: strength),
            gold.withValues(alpha: .72 * strength),
            gold.withValues(alpha: 0),
          ],
          const [0, .48, 1],
        ),
    );
    canvas.restore();
    for (int i = 0; i < 27; i++) {
      final x = rnd.nextDouble() * w;
      final height = w * (.13 + .65 * rnd.nextDouble()) * strength;
      final base = Offset(x, 1);
      final spread = (x - w * .5) * .75 + math.sin(17 * t + i) * 18;
      final end = Offset(x + spread, -height);
      final halfWidth = w * (.015 + rnd.nextDouble() * .065);
      canvas.drawPath(
        Path()
          ..moveTo(x - 4, 1)
          ..lineTo(x + 5, 1)
          ..lineTo(end.dx + halfWidth, -height)
          ..lineTo(end.dx - halfWidth, -height)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(base, end, [
            pale.withValues(alpha: (.18 + .58 * rnd.nextDouble()) * strength),
            gold.withValues(alpha: 0),
          ]),
      );
      final progress = (rnd.nextDouble() + t * 3) % 1;
      final pos = Offset.lerp(base, end, progress)!;
      canvas.drawPath(
        _printStar(pos, (2 + 4 * rnd.nextDouble()) * strength, points: 4),
        Paint()..color = pale.withValues(alpha: (1 - progress) * strength),
      );
    }
    final span = w * .5 * math.sqrt(strength);
    canvas.drawLine(
      center - Offset(span, 0),
      center + Offset(span, 0),
      Paint()
        ..strokeWidth = 6 * strength
        ..color = pale
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawLine(
      center - Offset(span, 0),
      center + Offset(span, 0),
      Paint()
        ..strokeWidth = 2.5 * strength
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_MouthLight oldDelegate) => t != oldDelegate.t;
}

class _RareFlash extends CustomPainter {
  const _RareFlash(this.t, this.mid);
  final double t, mid;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, mid);
    final strength = math.pow(math.sin(t * math.pi), 3).toDouble();
    final radius = size.longestSide * (.18 + .66 * t);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            Colors.white.withValues(alpha: strength),
            const Color(0xfffff6c6).withValues(alpha: strength * .82),
            _shenGold.withValues(alpha: 0),
          ],
          const [0, .35, 1],
        ),
    );
    canvas.drawLine(
      Offset(0, mid),
      Offset(size.width, mid),
      Paint()
        ..strokeWidth = 5 * strength
        ..color = Colors.white.withValues(alpha: strength)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    final rng = math.Random(153);
    for (int i = 0; i < 80; i++) {
      final dist = size.longestSide * (.14 + rng.nextDouble() * .53) * t;
      final position =
          center + Offset.fromDirection(rng.nextDouble() * math.pi * 2, dist);
      canvas.drawPath(
        _printStar(
          position,
          math.sin(math.pi * t) * (1 + rng.nextDouble() * 6),
          points: 4,
        ),
        Paint()
          ..color = (i.isEven ? _shenGold : Colors.white).withValues(
            alpha: math.sin(t * math.pi),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_RareFlash oldDelegate) =>
      t != oldDelegate.t || mid != oldDelegate.mid;
}

class _FoilPrint extends CustomPainter {
  const _FoilPrint(this.count);
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    const midnight = Color(0xff132f58);
    const pearl = Color(0xfffff3ce);
    const aqua = Color(0xff65d6ce);
    final bounds = Offset.zero & size;
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _shenGold;
    // Ink surrounds the illustration, leaving the mascot visible at the seal.
    final panel = Path()
      ..addRect(bounds)
      ..addRRect(RRect.fromLTRBR(17, 195, 383, 519, const Radius.circular(15)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      panel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [midnight, Color(0xff165574), midnight, Color(0xff242345)],
        ).createShader(bounds),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(16, 194, 384, 520, const Radius.circular(15)),
      stroke..strokeWidth = 4,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(10, 76, 390, 609, const Radius.circular(10)),
      stroke..strokeWidth = 1.5,
    );
    for (int i = 0; i < 18; i++) {
      final dx = i * 20.0 + 25;
      canvas.drawPath(
        _printStar(Offset(dx, 595), i % 2 == 0 ? 6 : 3, points: 4),
        fill..color = i % 2 == 0 ? aqua : _shenGold,
      );
    }
    for (final x in [37.0, 363.0]) {
      canvas.drawPath(
        _printStar(Offset(x, 145), 18, points: 4),
        fill..color = _shenGold,
      );
      canvas.drawPath(
        _printStar(Offset(x + 9, 124), 5, points: 4),
        fill..color = pearl,
      );
    }
    _printType(
      canvas,
      '木 星 环   /   J O V I A N',
      200,
      96,
      14,
      250,
      color: aqua,
      weight: .45,
    );
    _printType(
      canvas,
      '神煞奇遇',
      200,
      138,
      58,
      273,
      tracking: 6,
      color: pearl,
      weight: 2.8,
      stroke: midnight,
    );
    _printType(
      canvas,
      '神煞奇遇',
      200,
      138,
      58,
      273,
      tracking: 6,
      color: pearl,
      weight: 1.45,
    );
    final label = RRect.fromLTRBR(60, 537, 340, 579, const Radius.circular(22));
    canvas.drawRRect(label, fill..color = const Color(0xffba3940));
    canvas.drawRRect(label, stroke..strokeWidth = 2);
    _printType(
      canvas,
      '珍藏系列   ·   内含 $count 张',
      200,
      556,
      20,
      246,
      color: pearl,
      weight: .55,
    );
    // Metallic welded ends and folds.
    for (final y in [0.0, 618.0]) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, 400, 38),
        fill..color = const Color(0xff84abc3),
      );
      for (int x = 0; x < 400; x += 5) {
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), y, 2, 38),
          fill..color = const Color(0x80303b61),
        );
        canvas.drawRect(
          Rect.fromLTWH(x + 2.0, y, 1, 38),
          fill..color = Colors.white60,
        );
      }
    }
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Colors.black38,
            Colors.white54,
            Colors.transparent,
            Color(0x28ffffff),
            Colors.transparent,
            Color(0x2731475d),
            Colors.white30,
            Colors.transparent,
            Colors.white38,
            Colors.black38,
          ],
          stops: [0, .012, .04, .12, .2, .77, .91, .96, .99, 1],
        ).createShader(bounds),
    );
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1, -.4),
          end: Alignment(1, .4),
          colors: [
            Colors.transparent,
            Color(0x06ddf8ff),
            Colors.white24,
            Colors.transparent,
            Colors.transparent,
            Color(0x1afff1d2),
            Colors.transparent,
          ],
          stops: [0, .18, .25, .29, .73, .78, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_FoilPrint oldDelegate) => count != oldDelegate.count;
}

// A single, rarity-neutral ink print shared by every card in the stack.
class _ShenReverse extends CustomPainter {
  const _ShenReverse();
  static final Float32List _paperGrain = () {
    final rng = math.Random(17);
    final dots = Float32List(5200);
    for (int i = 0; i < dots.length; i += 2) {
      dots[i] = rng.nextDouble() * 346 - 173;
      dots[i + 1] = rng.nextDouble() * 488 - 244;
    }
    return dots;
  }();

  @override
  void paint(Canvas c, Size size) {
    const paper = Color(0xfffff4e3);
    const coral = Color(0xfff57360);
    const jade = Color(0xff76cbb1);
    const sky = Color(0xff175773);
    const custard = Color(0xffffda75);
    const milk = Color(0xfffffaf1);
    final ink = Paint()
      ..color = _shenInk
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final flat = Paint();
    void printShape(Path path, Color color, [double weight = 2.8]) {
      c.drawPath(path, flat..color = color);
      if (weight > 0) c.drawPath(path, ink..strokeWidth = weight);
    }

    void disk(Offset at, double r, Color color, [double weight = 2.8]) {
      c.drawCircle(at, r, flat..color = color);
      if (weight > 0) c.drawCircle(at, r, ink..strokeWidth = weight);
    }

    void star(double x, double y, double r, Color color, [double width = 0]) =>
        printShape(_printStar(Offset(x, y), r, points: 4), color, width);
    void frame(double inset, Color color, double weight) {
      printShape(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-180, -252, 360, 504).deflate(inset),
            Radius.circular(inset == 0 ? 17 : 10),
          ),
        ),
        color,
        weight,
      );
    }

    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.width / 360, size.height / 504);
    frame(0, coral, 0);
    c.drawRRect(
      RRect.fromLTRBR(-179, -251, 179, 251, const Radius.circular(16)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = const Color(0x88421d32),
    );
    frame(14, paper, 2.6);
    frame(22, jade, 1.7);
    frame(27, paper, 1.7);
    for (final sign in [-1.0, 1.0]) {
      for (final side in [-1.0, 1.0]) {
        final at = Offset(side * 137, sign * 209);
        disk(at, 17, coral, 2);
        star(at.dx, at.dy, 11, custard, 1.4);
      }
      c.save();
      c.scale(sign, sign);
      star(0, -184, 24, custard, 2.3);
      for (final side in [-1.0, 1.0]) {
        c.drawLine(
          Offset(34 * side, -184),
          Offset(78 * side, -184),
          ink..strokeWidth = 2,
        );
        disk(Offset(87 * side, -184), 3.3, _shenInk, 0);
      }
      c.restore();
    }
    disk(Offset.zero, 121, jade, 3.5);
    disk(Offset.zero, 112, sky, 2);
    star(-64, -68, 11, custard);
    star(40, -85, 7, paper);
    star(76, -55, 12, custard);
    star(-14, -92, 5, paper);
    star(-47, 82, 6, paper);
    star(56, 74, 8, custard);
    // A tilted planetary ring tucks behind the little headphone mascot.
    c.save();
    c.rotate(-.31);
    printShape(
      Path()
        ..addOval(const Rect.fromLTWH(-151, -32, 302, 64))
        ..addOval(const Rect.fromLTWH(-137, -21, 274, 42))
        ..fillType = PathFillType.evenOdd,
      custard,
      2,
    );
    c.restore();
    printShape(
      Path()
        ..moveTo(-73, 0)
        ..cubicTo(-73, -99, 73, -99, 73, 0)
        ..lineTo(61, 0)
        ..cubicTo(61, -82, -61, -82, -61, 0)
        ..close(),
      milk,
      3.3,
    );
    c.drawArc(
      const Rect.fromLTWH(-66, -67, 132, 134),
      -2.06,
      .98,
      false,
      Paint()
        ..color = const Color(0xff5fcbdf)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    printShape(
      Path()
        ..moveTo(-70, 18)
        ..cubicTo(-69, -30, -44, -56, 0, -56)
        ..cubicTo(44, -56, 69, -30, 70, 18)
        ..quadraticBezierTo(71, 45, 43, 48)
        ..cubicTo(52, 67, 25, 67, 21, 54)
        ..cubicTo(19, 72, 2, 70, 0, 56)
        ..cubicTo(-3, 70, -20, 70, -21, 54)
        ..cubicTo(-29, 69, -52, 64, -43, 48)
        ..quadraticBezierTo(-71, 45, -70, 18)
        ..close(),
      milk,
      3.5,
    );
    for (final s in [-1.0, 1.0]) {
      c.save();
      c.scale(s, 1);
      c.save();
      c.translate(66, -9);
      c.rotate(-.17);
      printShape(
        Path()..addOval(const Rect.fromLTWH(-13, -25, 30, 50)),
        milk,
        3.3,
      );
      printShape(
        Path()..addOval(const Rect.fromLTWH(-4, -18, 20, 36)),
        const Color(0xff69c4e1),
        1.6,
      );
      star(6, 0, 8, milk);
      c.restore();
      printShape(
        Path()..addOval(const Rect.fromLTWH(17, 0, 15, 18)),
        _shenInk,
        0,
      );
      disk(const Offset(23, 5), 3.3, Colors.white, 0);
      disk(const Offset(27, 13), 1.6, Colors.white, 0);
      printShape(
        Path()..addOval(const Rect.fromLTWH(32, 19, 13, 6)),
        const Color(0xfff7b9a8),
        0,
      );
      c.restore();
    }
    c.drawPath(
      Path()
        ..moveTo(-5, 12)
        ..quadraticBezierTo(0, 18, 5, 12),
      ink..strokeWidth = 3.3,
    );
    // Specks of paper grain are fixed in print space, including during a turn.
    c.drawRawPoints(
      ui.PointMode.points,
      _paperGrain,
      flat
        ..color = const Color(0x190e152a)
        ..strokeWidth = 1.05,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_ShenReverse oldDelegate) => false;
}

class _ShenSky extends CustomPainter {
  const _ShenSky(this.t, this.mid, this.rare, {required this.darkSurface});
  final double t, mid;
  final bool rare;
  final Color? darkSurface;

  static const _day = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xffcad8fd), Color(0xffe4faf8), Color(0xffffe6d7)],
  );
  static const _rareDay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xffffedcb), Color(0xfffff9eb), Color(0xfff8ded3)],
  );
  static const _rareNight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xff111636), Color(0xff302967), Color(0xff181d43)],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = Offset(size.width / 2, mid);
    final r = size.longestSide;
    final surface = darkSurface;
    final dark = surface != null;
    final sky = dark ? LinearGradient(colors: [surface, surface]) : _day;
    final halo = dark ? const Color(0x13ffffff) : Colors.white70;
    final reveal = rare ? _phase(t, .09, .34) : 0.0;
    final blast = _phase(t, .46, .81);
    final pulse = math.sin(blast * math.pi);
    final p = Paint();
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient.lerp(
          sky,
          dark ? _rareNight : _rareDay,
          reveal,
        )!.createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(center, r * .68, [
          Color.lerp(
            halo,
            _shenGold.withValues(alpha: .33 + .5 * pulse),
            reveal,
          )!,
          Color.lerp(halo, _shenGold, reveal)!.withValues(alpha: 0),
        ]),
    );
    final rng = math.Random(89);
    if (rare && t > .36) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(t * .42);
      for (int i = 0; i < 53; i++) {
        final radius = (.52 + .48 * rng.nextDouble()) * r;
        final width = radius * (.008 + rng.nextDouble() * .06);
        canvas.rotate(math.pi * 2 / 53);
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(-width, -radius)
            ..lineTo(width, -radius)
            ..close(),
          p
            ..color = _shenGold.withValues(
              alpha:
                  (.045 + pulse * .30) * rng.nextDouble() * _phase(t, .36, .51),
            ),
        );
      }
      canvas.restore();
      if (blast > 0 && blast < 1) {
        for (final scale in [.78, 1.0]) {
          canvas.drawCircle(
            center,
            r * blast * .8 * scale,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..color = _shenGold.withValues(alpha: pulse * .92),
          );
        }
      }
    }
    final starScale = dark ? .74 + .26 * reveal : 1.0;
    final gold = dark ? _shenGold : const Color(0xffd28c2b);
    final starlight = dark ? .52 + .48 * reveal : 1.0;
    for (int i = 0; i < 105; i++) {
      final point = Offset(
        rng.nextDouble() * size.width,
        (rng.nextDouble() * size.height + size.height * (1 - t * .13)) %
            size.height,
      );
      final radius =
          (i % 7 == 0 ? 4.5 : 1.2) * (.55 + rng.nextDouble()) * starScale;
      p.color = (i.isOdd && reveal >= .5 ? gold : Colors.white).withValues(
        alpha: starlight * (.65 + .32 * math.sin(i + t * 18)),
      );
      if (i % 7 == 0) {
        canvas.drawPath(_printStar(point, radius, points: 4), p);
      } else {
        canvas.drawCircle(point, radius, p);
      }
    }
    if (blast > 0 && blast < 1) {
      canvas.drawRect(
        rect,
        p
          ..color = Colors.white.withValues(
            alpha: pulse * (rare ? .47 : .18) * (dark ? .3 : 1),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_ShenSky oldDelegate) =>
      t != oldDelegate.t ||
      mid != oldDelegate.mid ||
      rare != oldDelegate.rare ||
      darkSurface != oldDelegate.darkSurface;
}

class _FoilShine extends CustomPainter {
  const _FoilShine(this.t, this.rare);
  final double t;
  final bool rare;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final start = Offset(size.width * (t * 2.1 - .55), size.height * .5);
    final d = Offset(size.width * .23, size.height * .08);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(area, const Radius.circular(12)));
    canvas.drawRect(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          start - d,
          start + d,
          [
            Colors.transparent,
            rare ? const Color(0x53a4fff0) : Colors.white12,
            Colors.white60,
            rare ? const Color(0x64ffdf9f) : Colors.white24,
            const Color(0x00ffffff),
          ],
          const [0, .32, .5, .68, 1],
        ),
    );
    canvas.restore();
    if (!rare) return;
    final rng = math.Random(41);
    for (int i = 0; i < 38; i++) {
      final k = _phase(t, rng.nextDouble() * .36, .64 + rng.nextDouble() * .36);
      final point = Offset(
        (i.isEven ? .05 : .95) * size.width +
            (i.isEven ? -1 : 1) * size.width * .21 * k,
        size.height * (rng.nextDouble() - .09 * k),
      );
      canvas.drawPath(
        _printStar(
          point,
          (3 + rng.nextDouble() * 9) * math.sin(math.pi * k),
          points: 4,
        ),
        Paint()..color = i % 3 == 0 ? Colors.white : _shenGold,
      );
    }
  }

  @override
  bool shouldRepaint(_FoilShine oldDelegate) =>
      t != oldDelegate.t || rare != oldDelegate.rare;
}
