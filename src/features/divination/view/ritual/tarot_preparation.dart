import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

import 'tarot_deck.dart';

class TarotDeckPreparation extends StatefulWidget {
  const TarotDeckPreparation({
    super.key,
    required this.slotCount,
    required this.cutIndex,
    required this.seed,
    required this.initialProgress,
    required this.active,
    required this.reducedMotion,
    required this.progress,
    required this.finish,
    this.pileKey,
  });

  final int slotCount;
  final int? cutIndex;
  final int seed;
  final double initialProgress;
  final bool active;
  final bool reducedMotion;
  final ValueChanged<double> progress;
  final VoidCallback finish;
  final GlobalKey? pileKey;

  @override
  State<TarotDeckPreparation> createState() => _TarotDeckPreparationState();
}

class _TarotDeckPreparationState extends State<TarotDeckPreparation>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    value: widget.initialProgress,
    duration: Duration(milliseconds: _duration),
  );
  bool _finished = false;
  int get _duration => widget.cutIndex == null ? 920 : 1380;

  @override
  void initState() {
    super.initState();
    _animation.addListener(() {
      if (!_finished) widget.progress(_animation.value);
    });
    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
    _updatePlayback();
  }

  @override
  void didUpdateWidget(TarotDeckPreparation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active ||
        oldWidget.reducedMotion != widget.reducedMotion)
      _updatePlayback();
  }

  void _updatePlayback() {
    if (!widget.active) {
      _animation.stop();
    } else if (widget.reducedMotion || _animation.isCompleted) {
      _animation.stop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finish();
      });
    } else {
      _animation.forward();
    }
  }

  void _finish() {
    if (_finished || !widget.active) return;
    _finished = true;
    _animation.stop();
    widget.progress(1);
    widget.finish();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.min(constraints.maxWidth, constraints.maxHeight);
      final cardWidth = math.min(side * .285, 120.0);
      final cut = widget.cutIndex;
      final topCount = (cut ?? widget.slotCount ~/ 2)
          .clamp(1, math.max(1, widget.slotCount - 1))
          .toInt();
      final direction = widget.seed.isEven ? 1.0 : -1.0;
      // Only the visible edges of each packet move. The order and cut point
      // come from the ritual, never from a second shuffle in the renderer.
      Widget packet(int count, [Key? key]) => RepaintBoundary(
        key: key,
        child: SizedBox(
          width: cardWidth,
          height: cardWidth / tarotAspectRatio,
          child: TarotPileArt(count: count, cardWidth: cardWidth),
        ),
      );
      final top = packet(topCount, widget.pileKey);
      final bottom = packet(widget.slotCount - topCount);
      return SizedBox(
        height: constraints.hasBoundedHeight ? constraints.maxHeight : side,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _finish,
          excludeFromSemantics: true,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              final t = _animation.value;
              final cutting = cut != null && t >= .56 && t < .76;
              final status = t < .32
                  ? '正在洗牌…'
                  : cut != null && t < .56
                  ? '正在铺牌…'
                  : cutting
                  ? '正在切牌…'
                  : t < .94
                  ? '正在整理牌堆…'
                  : '牌堆已就绪';
              double stroke(double start, double end) {
                final u = ((t - start) / (end - start)).clamp(0.0, 1.0);
                final sine = math.sin(u * math.pi);
                return sine * sine;
              }

              final riffle = stroke(.0, cut == null ? .86 : .50);
              final split = cut == null ? 0.0 : stroke(.46, .96);
              final lift = riffle + split;
              final angle = direction * (riffle * .22 - split * .14);
              final offset = Offset(
                direction * cardWidth * (riffle * .65 - split * .57),
                -cardWidth * (riffle * .19 + split * .32),
              );
              final scale =
                  1.0 -
                  .40 *
                      Curves.easeInOut.transform(
                        ((t - .80) / .2).clamp(0.0, 1.0),
                      );
              Widget move(Widget child, double sign) => Transform.translate(
                offset: offset * sign,
                child: Transform.rotate(
                  angle: angle * sign,
                  child: Transform.scale(
                    scale: scale * (1 + sign * lift * .035),
                    child: child,
                  ),
                ),
              );
              final swap = (t > .25 && t < .71) || (cut == null && t > .43);
              final first = move(top, 1);
              final second = move(bottom, -1);
              return Semantics(
                key: const ValueKey('tarot-preparation-status'),
                button: true,
                onTap: _finish,
                label: context.uiLabel(status),
                hint: context.uiLabel('跳过洗牌'),
                liveRegion: true,
                excludeSemantics: true,
                child: Stack(
                  key: const ValueKey('tarot-preparation-stage'),
                  alignment: Alignment.center,
                  fit: StackFit.loose,
                  children: [
                    const SizedBox.expand(),
                    swap ? first : second,
                    swap ? second : first,
                    if (cutting)
                      move(
                        SizedBox(
                          key: const ValueKey('tarot-cut-marker'),
                          width: cardWidth,
                          height: cardWidth / tarotAspectRatio,
                          child: TarotPullFlash(
                            progress: ((t - .56) / .2).clamp(0.0, 1.0),
                          ),
                        ),
                        1,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    },
  );
}
