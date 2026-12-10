part of 'personal_report_page.dart';

typedef _ShenNotes = ({String english, _ReportWords reading});

const _shenNotes = <String, _ShenNotes>{
  '天乙贵人': (
    english: 'Heavenly Helper',
    reading: (
      '遇到转折时，可以先找有经验、愿意给具体意见的人。准备好问题和上下文，比泛泛求助更容易接住支持。',
      'At a turning point, look for experienced people who offer specific advice. A clear question and context make support easier to use.',
    ),
  ),
  '文昌贵人': (
    english: 'Literary Star',
    reading: (
      '整理、写作与系统学习是值得培养的方向。把读过的材料写成自己的提纲，再向别人解释一遍。',
      'Writing, organizing ideas and systematic study are worth cultivating. Outline what you read in your own words and explain it to someone.',
    ),
  ),
  '学堂': (
    english: 'Academic Hall',
    reading: (
      '有清楚的课程脉络时，更容易把零散知识连到一起。先搭一个章节框架，再从习题或案例检验掌握程度。',
      'A coherent course helps connect scattered knowledge. Outline the main sections, then check your understanding through problems or cases.',
    ),
  ),
  '词馆': (
    english: 'Literary Hall',
    reading: (
      '阅读、写作和复述相互配合时，比较容易吸收新知识。把术语改写成自己的说法，再听一次具体反馈。',
      'Reading, writing and retelling can help new ideas stick. Explain a term in your own words and get one piece of concrete feedback.',
    ),
  ),
  '桃花': (
    english: 'Peach Blossom',
    reading: (
      '在人群里比较容易被留意，风格与表达能打开相识的机会。判断一段关系时，多观察彼此是否愿意持续投入。',
      'Style and expression can make it easier to be noticed and meet people. Notice whether both sides keep showing up over time.',
    ),
  ),
  '驿马': (
    english: 'Traveling Horse',
    reading: (
      '换环境、接触陌生领域时，容易看到新选项。迁动前弄清目标、适应成本，以及哪些事值得带到下一站。',
      'Changing environments can reveal options. Identify your goal, the cost of adapting, and what you want to carry into the next setting.',
    ),
  ),
  '将星': (
    english: 'General Star',
    reading: (
      '需要定方向或有人站出来承担时，你可以先试着主持一次小范围的协调，把共同目标和分工说清楚。',
      'When a direction or owner is needed, try coordinating a small effort and making the shared goal and roles clear.',
    ),
  ),
  '华盖': (
    english: 'Canopy Star',
    reading: (
      '独处有助于沉进去思考，也可能让他人猜不出你的状态。给深入研究留时间，同时约一个回到交流中的时点。',
      'Solitude can support deep thought and leave others unsure how you are doing. Set aside focused time and a point to reconnect.',
    ),
  ),
  '禄神': (
    english: 'Prosperity Star',
    reading: (
      '稳定的技能和可重复的流程有利于积累。看看哪些成果可以通过长期练习和清晰的交付持续变好。',
      'Stable skills and repeatable processes support steady accumulation. Look at what improves with deliberate practice and clear delivery.',
    ),
  ),
  '空亡': (
    english: 'Void',
    reading: (
      '遇到暂时悬而未定的事，先分清缺少的条件，再决定要等、核实还是换一种做法。',
      'When something is still unsettled, identify what is missing before deciding to wait, check a fact or change approach.',
    ),
  ),
};

String _shenName(BuildContext context, String name) =>
    _reportWords(context, (name, _shenNotes[name]?.english ?? name));

String _pillarName(BuildContext context, Pillar pillar) =>
    context.uiLabel(switch (pillar) {
      Pillar.year => '年柱',
      Pillar.month => '月柱',
      Pillar.day => '日柱',
      Pillar.hour => '时柱',
    });

const _shenLetterDirectory =
    'src/features/account/history/assets/assistant-letter';

typedef _ShenLetterCover = ({String file, Color paper, String seal});

const _shenLetterCovers = <String, _ShenLetterCover>{
  '华盖': (file: 'huagai', paper: Color(0xffbdafd2), seal: '盖'),
  '桃花': (file: 'peach', paper: Color(0xffe1b5bd), seal: '桃'),
  '天厨贵人': (file: 'tianchu', paper: Color(0xffdec08b), seal: '厨'),
  '文昌贵人': (file: 'wenchang', paper: Color(0xffb1c8ae), seal: '昌'),
  '天乙贵人': (file: 'tianyi', paper: Color(0xffaac2c9), seal: '乙'),
  '月德贵人': (file: 'yuede', paper: Color(0xffbfc6dc), seal: '月'),
  '天德贵人': (file: 'tiande', paper: Color(0xffb3cccb), seal: '德'),
  '国印贵人': (file: 'guoyin', paper: Color(0xffd4b29c), seal: '印'),
  '福星贵人': (file: 'fuxing', paper: Color(0xffe2afa4), seal: '福'),
  '禄神': (file: 'lu', paper: Color(0xffc4ca9d), seal: '禄'),
  '驿马': (file: 'yima', paper: Color(0xffabbed8), seal: '驿'),
};

final _coverFlow = TweenSequence<double>([
  TweenSequenceItem(tween: ConstantTween<double>(1), weight: 17),
  TweenSequenceItem(
    tween: Tween(
      begin: 1.0,
      end: 2.0,
    ).chain(CurveTween(curve: Curves.easeInOutCubic)),
    weight: 14,
  ),
  TweenSequenceItem(tween: ConstantTween<double>(2), weight: 10),
  TweenSequenceItem(
    tween: Tween(
      begin: 2.0,
      end: 0.0,
    ).chain(CurveTween(curve: Curves.easeInOutCubic)),
    weight: 24,
  ),
  TweenSequenceItem(tween: ConstantTween<double>(0), weight: 12),
  TweenSequenceItem(
    tween: Tween(
      begin: 0.0,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeInOutCubic)),
    weight: 13,
  ),
  TweenSequenceItem(tween: ConstantTween<double>(1), weight: 10),
]);

class _ShenShaCoverDeck extends StatefulWidget {
  const _ShenShaCoverDeck({required this.hits});

  final List<ReportShenSha> hits;

  @override
  State<_ShenShaCoverDeck> createState() => _ShenShaCoverDeckState();
}

class _ShenShaCoverDeckState extends State<_ShenShaCoverDeck>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 7600),
  );

  void _syncMotion() {
    final play =
        widget.hits.length >= 2 &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (play && !_motion.isAnimating) {
      _motion.repeat();
    } else if (!play) {
      _motion.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant _ShenShaCoverDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hits.length != oldWidget.hits.length) _syncMotion();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final names = {
      for (final hit in widget.hits)
        if (hit.name == '文昌') '文昌贵人' else hit.name,
      ..._shenLetterCovers.keys,
    };
    final cards = names
        .map((name) => _shenLetterCovers[name])
        .whereType<_ShenLetterCover>()
        .take(3)
        .toList();
    return RepaintBoundary(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final width = math.min(95.0, bounds.maxWidth * .62);
              return SizedBox.expand(
                child: ClipRect(
                  child: AnimatedBuilder(
                    animation: _motion,
                    builder: (context, _) {
                      final at = _coverFlow.transform(_motion.value);
                      final positions =
                          [
                            for (final (index, cover) in cards.indexed)
                              (
                                index: index,
                                cover: cover,
                                distance: (index - at + 1.5) % 3 - 1.5,
                              ),
                          ]..sort(
                            (a, b) =>
                                b.distance.abs().compareTo(a.distance.abs()),
                          );
                      return Stack(
                        key: const ValueKey('personal-report-shensha-cover'),
                        alignment: Alignment.center,
                        children: [
                          for (final card in positions)
                            _ShenFlowCard(
                              key: ValueKey(card.index),
                              cover: card.cover,
                              distance: card.distance,
                              width: width,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ShenFlowCard extends StatelessWidget {
  const _ShenFlowCard({
    super.key,
    required this.cover,
    required this.distance,
    required this.width,
  });

  final _ShenLetterCover cover;
  final double distance;
  final double width;

  @override
  Widget build(BuildContext context) {
    final depth = distance.abs();
    final travel =
        (math.min(depth, 1) + math.max(0, depth - 1) * .4) *
        width *
        .69 *
        distance.sign;
    final scale = (1 - depth * .10).clamp(.76, 1.0);
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, -1 / 660)
        ..translateByDouble(travel, depth * 3, -18 * depth, 1)
        ..rotateY(-distance.sign * math.min(depth, 1) * .92)
        ..scaleByDouble(scale, scale, 1, 1),
      child: Opacity(
        opacity: (1 - depth * .23).clamp(.33, 1.0),
        child: _ShenLetterPreview(cover: cover, width: width),
      ),
    );
  }
}

const _shenEnvelopeHeight = .86;

class _ShenLetterPreview extends StatelessWidget {
  const _ShenLetterPreview({required this.cover, required this.width});

  final _ShenLetterCover cover;
  final double width;

  @override
  Widget build(BuildContext context) {
    final artHeight = width * 1.31;
    final artWidth = artHeight * (cover.file == 'yima' ? 1055 / 1491 : 2 / 3);
    return SizedBox(
      width: width,
      height: artHeight,
      child: Center(
        child: CustomPaint(
          foregroundPainter: _ShenEnvelopePocket(cover),
          child: SizedBox(
            width: artWidth,
            height: artHeight * _shenEnvelopeHeight,
            child: Align(
              alignment: Alignment.topCenter,
              child: Image.asset(
                '$_shenLetterDirectory/assets/card-${cover.file}-framed.png',
                width: artWidth,
                height: artHeight * .76,
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
                cacheWidth: (artWidth * MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShenEnvelopePocket extends CustomPainter {
  const _ShenEnvelopePocket(this.cover);

  final _ShenLetterCover cover;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final artHeight = size.height / _shenEnvelopeHeight;
    final left = width * .02;
    final right = width - left;
    final bottom = size.height * .996;
    final shoulder = artHeight * (cover.file == 'yima' ? .525 : .55);
    final valley = artHeight * (cover.file == 'yima' ? .595 : .615);
    final corner = width * .07;
    final pocket = Path()
      ..moveTo(left, shoulder)
      ..lineTo(width / 2, valley)
      ..lineTo(right, shoulder)
      ..lineTo(right, bottom - corner)
      ..quadraticBezierTo(right, bottom, right - corner, bottom)
      ..lineTo(left + corner, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - corner)
      ..close();

    const cream = Color(0xfffbf4e8);
    final lightPaper = Color.lerp(cover.paper, cream, .58)!;
    final ink = Color.lerp(cover.paper, const Color(0xff26212b), .58)!;
    final paperBounds = Rect.fromLTRB(left, shoulder, right, bottom);
    final surface = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [lightPaper, cover.paper],
    ).createShader(paperBounds);
    canvas.drawPath(pocket, Paint()..shader = surface);
    _paintPaperFibers(canvas, pocket, paperBounds);
    final foil = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xffa8783e),
        Color(0xffebcc87),
        Color(0xfffff1c4),
        Color(0xffb98846),
        Color(0xffeccf8e),
        Color(0xfffff2c5),
        Color(0xffae7e42),
      ],
      stops: [0, .26, .38, .56, .73, .82, 1],
    ).createShader(paperBounds);
    canvas.drawPath(
      pocket,
      Paint()
        ..shader = foil
        ..strokeWidth = (width * .018).clamp(1.15, 1.75)
        ..style = PaintingStyle.stroke,
    );

    final center = Offset(width / 2, size.height * .8466);
    final radius = width * .072;
    canvas.drawCircle(
      center + const Offset(0, .7),
      radius,
      Paint()..color = const Color(0x254b3326),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = Color.lerp(cover.paper, cream, .65)!,
    );
    canvas.drawCircle(
      center,
      radius * .84,
      Paint()
        ..color = const Color(0xa3a8783e)
        ..strokeWidth = .6
        ..style = PaintingStyle.stroke,
    );
    final seal = TextPainter(
      text: TextSpan(
        text: cover.seal,
        style: TextStyle(color: ink, fontSize: width * .077, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    seal.paint(canvas, center - Offset(seal.width / 2, seal.height / 2));
    seal.dispose();
  }

  void _paintPaperFibers(Canvas canvas, Path pocket, Rect bounds) {
    final random = math.Random(747318);
    final fiber = Paint()..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.clipPath(pocket);
    for (var index = 0; index < 245; index++) {
      final start = Offset(
        bounds.left + random.nextDouble() * bounds.width,
        bounds.top + random.nextDouble() * bounds.height,
      );
      final length = .35 + random.nextDouble() * 1.1;
      final end = start + Offset(length, (random.nextDouble() - .5) * length);
      fiber
        ..color = random.nextBool()
            ? const Color(0x2cfff8e8)
            : const Color(0x195b4938)
        ..strokeWidth = .24 + random.nextDouble() * .22;
      canvas.drawLine(start, end, fiber);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShenEnvelopePocket oldDelegate) =>
      oldDelegate.cover != cover;
}
