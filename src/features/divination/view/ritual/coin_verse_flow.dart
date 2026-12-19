import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Wang Wei couplets. Regenerate LiuJianMaoCao-Verses.ttf from Liu Jian Mao Cao
// with Flutter's font-subset when introducing characters outside this set.
const _columns = [
  (
    text: '空山不见人但闻人语响 返景入深林复照青苔上',
    scale: 0.111,
    opacity: 0.215,
    offset: 0.21,
    turns: 2,
  ),
  (
    text: '木末芙蓉花山中发红萼 涧户寂无人纷纷开且落',
    scale: 0.089,
    opacity: 0.145,
    offset: 0.73,
    turns: 2,
  ),
  (
    text: '人闲桂花落夜静春山空 月出惊山鸟时鸣春涧中',
    scale: 0.101,
    opacity: 0.17,
    offset: 0.46,
    turns: 3,
  ),
  (
    text: '江流天地外山色有无中 白云回望合青霭入看无',
    scale: 0.091,
    opacity: 0.142,
    offset: 0.14,
    turns: 2,
  ),
  (
    text: '空山新雨后天气晚来秋 明月松间照清泉石上流',
    scale: 0.11,
    opacity: 0.21,
    offset: 0.62,
    turns: 2,
  ),
  (
    text: '行到水穷处坐看云起时 深林人不知明月来相照',
    scale: 0.094,
    opacity: 0.172,
    offset: 0.87,
    turns: 3,
  ),
];

/// A decorative layer bounded by the top of the panel and the shell button.
class CoinVerseFlow extends StatefulWidget {
  const CoinVerseFlow({super.key, required this.flowing});

  final bool flowing;

  @override
  State<CoinVerseFlow> createState() => _CoinVerseFlowState();
}

class _CoinVerseFlowState extends State<CoinVerseFlow>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 96),
  );

  // Lay out the upright glyphs just once. Only their vertical position
  // changes as they pass through the stationary ink gradient.
  static const _em = 36.0;
  final _verses = [
    for (final column in _columns)
      TextPainter(
        text: TextSpan(
          text: column.text.split('').join('\n'),
          style: TextStyle(
            fontFamily: 'JovianRitualCursive',
            fontSize: _em,
            height: .96,
            color: Colors.white.withValues(alpha: column.opacity),
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.flowing) _clock.repeat();
  }

  @override
  void didUpdateWidget(CoinVerseFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flowing == widget.flowing) return;
    if (widget.flowing) {
      _clock.repeat();
    } else {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    for (final verse in _verses) {
      verse.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final wash = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        for (final weight in [0.0, .22, 1.0, .90, .43, .58, 0.0])
          ink.withValues(alpha: weight),
      ],
      stops: const [0, .10, .26, .43, .65, .80, 1],
    );
    return IgnorePointer(
      child: RepaintBoundary(
        child: ShaderMask(
          shaderCallback: wash.createShader,
          blendMode: BlendMode.srcIn,
          child: ClipRect(
            child: CustomPaint(
              key: const ValueKey('coin-ritual-verses'),
              painter: _FallingVerses(_clock, _verses),
            ),
          ),
        ),
      ),
    );
  }
}

class _FallingVerses extends CustomPainter {
  _FallingVerses(this.clock, this.verses) : super(repaint: clock);

  final Animation<double> clock;
  final List<TextPainter> verses;

  @override
  void paint(Canvas canvas, Size size) {
    // Keep a clear channel around the 64-pixel hexagram even on small phones.
    final gap = (size.width * .24).clamp(80.0, 120.0);
    final lane = (size.width - gap) / _columns.length;
    if (size.isEmpty || lane < 14) return;
    for (final (index, column) in _columns.indexed) {
      final verse = verses[index];
      final em = math.min(size.width * column.scale, math.min(lane, 42.0));
      final scale = em / _CoinVerseFlowState._em;
      final pitch = verse.height + _CoinVerseFlowState._em * 1.6;
      // Tile the verse in both directions so the loop never jumps or empties.
      final phase = (clock.value * column.turns + column.offset) % 1;
      canvas.save();
      final x = lane * (index + .5) + (index >= _columns.length ~/ 2 ? gap : 0);
      canvas.translate(x, 0);
      canvas.scale(scale);
      for (var y = (phase - 1) * pitch; y < size.height / scale; y += pitch) {
        verse.paint(canvas, Offset(-verse.width / 2, y));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FallingVerses old) =>
      old.clock != clock || old.verses != verses;
}
