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
  '天厨贵人': (
    english: 'Heavenly Kitchen',
    reading: (
      '天厨贵人取食神与禄同见之意，象征饮食、款待与日常生活中的丰足。',
      'This star represents nourishment, hospitality and everyday abundance.',
    ),
  ),
  '月德贵人': (
    english: 'Lunar Virtue',
    reading: (
      '月德贵人取月令之德，象征以温和、善意与调解缓和人际摩擦。',
      'This star represents goodwill and the ability to ease friction through mediation.',
    ),
  ),
  '天德贵人': (
    english: 'Heavenly Virtue',
    reading: (
      '天德贵人按月令取德，常被视为遇事得到宽待或援助的象征。',
      'This star symbolizes finding grace or assistance in a difficult situation.',
    ),
  ),
  '国印贵人': (
    english: 'Seal of Office',
    reading: (
      '国印贵人借印信取象，和受托担责、文书制度与公信力有关。',
      'The seal symbolizes entrusted responsibility, formal agreements and credibility.',
    ),
  ),
  '福星贵人': (
    english: 'Blessing Star',
    reading: (
      '福星贵人借食神的意象，指向从日常生活中获得滋养与满足的能力。',
      'This star symbolizes finding nourishment and contentment in ordinary life.',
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

// Frequencies from the previous deck, using the same 518,400-combination model.
const _shenFrequency = {
  '华盖': 38.6,
  '桃花': 38.5,
  '天厨贵人': 7.7,
  '文昌贵人': 50.3,
  '天乙贵人': 67.7,
  '月德贵人': 34.5,
  '天德贵人': 31.1,
  '国印贵人': 28.1,
  '福星贵人': 10.0,
  '禄神': 28.1,
  '驿马': 36.6,
};

const _shenArtDirectory = 'src/features/account/history/assets/shensha';

// Related stars share a scene. Names and pillar placements always come from the chart.
String _shenScene(String name) => switch (name) {
  '文昌' || '文昌贵人' || '学堂' || '词馆' || '国印贵人' => 'folio',
  '桃花' || '咸池' || '红鸾' || '天喜' || '福星贵人' => 'blossom',
  '驿马' || '将星' => 'voyage',
  '华盖' || '空亡' || '太极贵人' => 'canopy',
  _ => 'lantern',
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
    final cards = widget.hits.take(3).toList();
    if (cards.isEmpty) return const _ShenEmpty();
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
                      final at = cards.length == 3
                          ? _coverFlow.transform(_motion.value)
                          : (1 - math.cos(_motion.value * math.pi * 2)) / 2;
                      final positions =
                          [
                            for (final (index, cover) in cards.indexed)
                              (
                                index: index,
                                cover: cover,
                                distance: switch (cards.length) {
                                  1 => 0.0,
                                  2 => index - at,
                                  _ => (index - at + 1.5) % 3 - 1.5,
                                },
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

  final ReportShenSha cover;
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
        child: SizedBox(
          width: width,
          height: width * 1.5,
          child: _ShenCardFace(hit: cover, miniature: true),
        ),
      ),
    );
  }
}

class _ShenEmpty extends StatelessWidget {
  const _ShenEmpty();
  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      _reportWords(context, (
        '这份命盘暂无神煞记录',
        'No Shen Sha recorded for this chart.',
      )),
      textAlign: TextAlign.center,
    ),
  );
}

class _ShenCardFace extends StatelessWidget {
  const _ShenCardFace({required this.hit, this.miniature = false});
  final ReportShenSha hit;
  final bool miniature;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(miniature ? 7 : 18);
    final name = _shenName(context, hit.name);
    final pillars = hit.pillars.map((p) => _pillarName(context, p)).join(' · ');
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corners,
          boxShadow: [
            BoxShadow(
              color: const Color(0x38291e30),
              blurRadius: miniature ? 4 : 12,
              offset: Offset(0, miniature ? 2 : 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: corners,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                '$_shenArtDirectory/${_shenScene(hit.name)}.webp',
                fit: BoxFit.cover,
                cacheWidth: miniature ? 200 : 800,
                excludeFromSemantics: true,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [.60, .83, 1],
                    colors: [
                      Colors.transparent,
                      Color(0x4a15131f),
                      Color(0xe6221822),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: miniature ? 5 : 19,
                right: miniature ? 5 : 19,
                bottom: miniature ? 5 : 18,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: miniature
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: miniature ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: miniature ? 10 : 24,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        letterSpacing: miniature ? 0 : 1.2,
                      ),
                    ),
                    if (!miniature && pillars.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          pillars,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xfff9e6cc),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: corners,
                    border: Border.all(color: const Color(0x75f6dec2)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShenShaDeck extends StatefulWidget {
  const _ShenShaDeck({super.key, required this.hits, required this.onBack});
  final List<ReportShenSha> hits;
  final VoidCallback onBack;

  @override
  State<_ShenShaDeck> createState() => _ShenShaDeckState();
}

class _ShenShaDeckState extends State<_ShenShaDeck> {
  late final _pages = PageController(
    initialPage: widget.hits.length < 2 ? 0 : widget.hits.length * 1024,
    viewportFraction: .82,
  );
  final _favorites = <String>{};
  int _active = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _turn(int delta) {
    if (!_pages.hasClients || widget.hits.length < 2) return;
    final target = _pages.page!.round() + delta;
    if (target < 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: const Duration(milliseconds: 290),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _read(ReportShenSha hit) {
    final name = hit.name == '文昌' ? '文昌贵人' : hit.name;
    final notes = _shenNotes[name];
    final frequency = _shenFrequency[name];
    final pillars = hit.pillars.map((p) => _pillarName(context, p)).join(' · ');
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _shenName(context, hit.name),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (pillars.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(pillars),
              ),
            const SizedBox(height: 14),
            Text(
              _reportWords(
                context,
                notes?.reading ??
                    (
                      '这项神煞出现在上方所列的柱位，具体含义可以结合所在柱的干支一起看。',
                      'This star appears in the pillars listed above. Its interpretation depends on their stems and branches.',
                    ),
              ),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
            if (frequency != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  _reportWords(context, (
                    '按 518,400 种干支组合等权估算，出现率约为 ${frequency.toStringAsFixed(1)}%。',
                    'Estimated frequency: ${frequency.toStringAsFixed(1)}% across 518,400 equally weighted pillar combinations.',
                  )),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFavorites() async {
    final index = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            _reportWords(context, ('我的收藏', 'Saved cards')),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final (index, hit) in widget.hits.indexed)
            if (_favorites.contains(hit.name))
              ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Image.asset(
                    '$_shenArtDirectory/${_shenScene(hit.name)}.webp',
                    width: 34,
                    height: 46,
                    fit: BoxFit.cover,
                    cacheWidth: 100,
                  ),
                ),
                title: Text(_shenName(context, hit.name)),
                onTap: () => Navigator.pop(context, index),
              ),
        ],
      ),
    );
    if (!mounted || index == null || !_pages.hasClients) return;
    _turn(index - _active);
  }

  Widget _carousel(double cardWidth, String reading) {
    final hits = widget.hits;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        scrollbars: false,
      ),
      child: PageView.builder(
        controller: _pages,
        itemCount: hits.length == 1 ? 1 : null,
        onPageChanged: (page) => setState(() => _active = page % hits.length),
        itemBuilder: (context, page) {
          final item = hits[page % hits.length];
          return AnimatedBuilder(
            animation: _pages,
            child: Semantics(
              button: true,
              label: reading,
              child: GestureDetector(
                onTap: () => page % hits.length == _active
                    ? _read(item)
                    : _turn(page - _pages.page!.round()),
                child: _ShenCardFace(hit: item),
              ),
            ),
            builder: (context, child) {
              final position =
                  _pages.hasClients && _pages.position.hasContentDimensions
                  ? _pages.page!
                  : _pages.initialPage.toDouble();
              final distance = (page - position).clamp(-1.0, 1.0);
              return Center(
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, .001)
                    ..rotateY(-distance * .18)
                    ..scaleByDouble(
                      1 - distance.abs() * .13,
                      1 - distance.abs() * .13,
                      1,
                      1,
                    ),
                  child: SizedBox(
                    width: cardWidth,
                    height: cardWidth * 1.5,
                    child: child,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hits = widget.hits;
    if (hits.isEmpty) return const _ShenEmpty();
    final hit = hits[_active % hits.length];
    final saved = _favorites.contains(hit.name);
    final reading = _reportWords(context, ('查看详情', 'Read card'));
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
            event.logicalKey == LogicalKeyboardKey.arrowRight) {
          _turn(event.logicalKey == LogicalKeyboardKey.arrowLeft ? -1 : 1);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: LayoutBuilder(
        builder: (context, bounds) {
          final cardWidth = math
              .min(
                bounds.maxWidth * .82 - 14,
                math.max(110.0, (bounds.maxHeight - 126) / 1.5),
              )
              .clamp(64.0, 380.0);
          final deckWidth = math.min(bounds.maxWidth, (cardWidth + 14) / .82);
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            // The inner horizontal pager wins drags that start on the deck.
            onHorizontalDragEnd: (event) {
              if ((event.primaryVelocity ?? 0) > 220) widget.onBack();
            },
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: deckWidth,
                      height: cardWidth * 1.5 + 20,
                      child: _carousel(cardWidth, reading),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (hits.length > 1)
                          IconButton(
                            tooltip: _reportWords(context, (
                              '上一张神煞卡',
                              'Previous card',
                            )),
                            onPressed: () => _turn(-1),
                            icon: const JovianIcon(Icons.chevron_left_rounded),
                          ),
                        Text(
                          '${_active + 1} / ${hits.length}',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        if (hits.length > 1)
                          IconButton(
                            tooltip: _reportWords(context, (
                              '下一张神煞卡',
                              'Next card',
                            )),
                            onPressed: () => _turn(1),
                            icon: const JovianIcon(Icons.chevron_right_rounded),
                          ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        children: [
                          TextButton(
                            onPressed: () => _read(hit),
                            child: Text(reading),
                          ),
                          TextButton.icon(
                            onPressed: () => setState(() {
                              if (saved) {
                                _favorites.remove(hit.name);
                              } else {
                                _favorites.add(hit.name);
                              }
                            }),
                            icon: JovianIcon(
                              saved ? Icons.favorite : Icons.favorite_border,
                              size: 16,
                            ),
                            label: Text(
                              _reportWords(
                                context,
                                saved ? ('已收藏', 'Saved') : ('收藏', 'Save'),
                              ),
                            ),
                          ),
                          if (_favorites.isNotEmpty)
                            TextButton(
                              onPressed: _openFavorites,
                              child: Text(
                                _reportWords(context, ('我的收藏', 'Saved cards')),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
