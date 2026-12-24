part of 'personal_report_page.dart';

const _shenArt = 'src/features/account/history/assets/shensha-cards';
const _shenInk = Color(0xff331b2b);
const _shenGold = Color(0xffffd67d);

class _ShenCard {
  const _ShenCard(
    this.name,
    this.number,
    this.grade,
    this.seal,
    this.scene,
    this.headline,
    this.first,
    this.second,
  );

  final String name, grade, seal, headline, first, second;
  final int number, scene;
  bool get rare => grade == 'UR';
}

// The artwork is shared. Only actual chart hits belong in the album.
const _shenEditions = [
  _ShenCard(
    '华盖',
    1,
    'SR',
    '静',
    -1,
    '只想一个人静静。',
    '华盖一开，四周的喧闹都消失了。',
    '除了雨声，和两只鸟的悄悄话。',
  ),
  _ShenCard(
    '桃花',
    2,
    'SR',
    '缘',
    0,
    '今天的花，开得有点脸红。',
    '小鸟叼来一封没署名的信。',
    '拆开一看，里面约我明天赏花。',
  ),
  _ShenCard(
    '驿马',
    3,
    'R',
    '行',
    1,
    '本来只想出门买个早饭。',
    '小马问我，要不要抄个近道？',
    '现在我们已经翻过第三座山了。',
  ),
  _ShenCard('文昌贵人', 4, 'SSR', '才', 2, '灵感终于肯落笔了。', '小鸟帮我磨好了墨，', '顺便在我脸上签了个名。'),
  _ShenCard(
    '天乙贵人',
    5,
    'UR',
    '佑',
    3,
    '有人为你留了一盏灯。',
    '我说夜路有点黑，想借个火。',
    '一抬头，整条龙都来接我了。',
  ),
  _ShenCard('禄神', 6, 'SR', '丰', 0, '今天有收成。', '春天埋下的一点点耐心，', '连本带利，开了一树的花。'),
  _ShenCard(
    '将星',
    7,
    'SSR',
    '勇',
    1,
    '今天我来带队！',
    '地图在手，队伍也到齐了。',
    '先等一下，我的小鸟还没上马。',
  ),
  _ShenCard('学堂', 8, 'R', '学', 2, '再读一页就睡。', '月亮从窗户这头走到那头，', '我和小鸟还在争论第一题。'),
  _ShenCard('词馆', 9, 'SR', '文', 2, '我把月亮写进了诗里。', '读给窗边的小鸟听，', '它说明早就唱给全城听。'),
  _ShenCard('空亡', 10, 'R', '闲', 0, '今天的计划是留白。', '特地空出了一整个下午，', '好让一朵花慢慢落下来。'),
];

List<_ShenCard> _chartCards(List<String> rankedNames) {
  final names = rankedNames.toSet();
  final cards = [
    for (final card in _shenEditions)
      if (names.remove(card.name)) card,
    for (final (i, name) in names.indexed)
      _ShenCard(
        name,
        _shenEditions.length + i + 1,
        'R',
        '遇',
        i % 3,
        '今天，与你相遇。',
        '星星在命盘上悄悄做了个记号。',
        '翻开解读，看看它留下的话。',
      ),
  ];
  final byName = {for (final card in cards) card.name: card};
  return [for (final name in rankedNames) byName[name]!];
}

class _ShenCollection extends StatelessWidget {
  const _ShenCollection({
    super.key,
    required this.cards,
    required this.hits,
    required this.reading,
    required this.onCollect,
  });
  final List<_ShenCard> cards;
  final List<ReportShenSha> hits;
  final Widget reading;
  final VoidCallback? onCollect;

  @override
  Widget build(BuildContext context) {
    final opening = onCollect != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          ignoring: opening,
          child: ExcludeFocus(
            excluding: opening,
            child: ExcludeSemantics(
              excluding: opening,
              child: Column(
                children: [
                  Expanded(child: reading),
                  if (!opening)
                    SafeArea(
                      top: false,
                      minimum: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const ValueKey('shen-album-open'),
                          onPressed: () => showDialog<void>(
                            context: context,
                            useSafeArea: false,
                            builder: (_) =>
                                _ShenGallery(cards: cards, hits: hits),
                          ),
                          icon: const Icon(Icons.style_outlined, size: 20),
                          label: Text(
                            _reportWords(context, ('查看我的卡牌', 'View my cards')),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (opening) _ShenPack(cards: cards, onCollect: onCollect!),
      ],
    );
  }
}

class _ShenAlbum extends StatefulWidget {
  const _ShenAlbum({required this.cards, required this.initial});
  final List<_ShenCard> cards;
  final int initial;
  @override
  State<_ShenAlbum> createState() => _ShenAlbumState();
}

class _ShenAlbumState extends State<_ShenAlbum> {
  late int _page = widget.initial;
  late final _controller = PageController(initialPage: _page);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _arrow(int delta) {
    final index = _page + delta;
    return IconButton(
      tooltip: delta < 0
          ? _reportWords(context, ('上一张', 'Previous card'))
          : _reportWords(context, ('下一张', 'Next card')),
      color: Colors.white,
      disabledColor: Colors.white24,
      onPressed: index < 0 || index >= widget.cards.length
          ? null
          : () {
              if (MediaQuery.disableAnimationsOf(context)) {
                _controller.jumpToPage(index);
              } else {
                _controller.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                );
              }
            },
      icon: Icon(
        delta < 0 ? Icons.chevron_left : Icons.chevron_right,
        size: 30,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.cards.length;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 510, maxHeight: 900),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 10, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _reportWords(context, ('我的卡牌', 'My cards')),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      key: const ValueKey('shen-album-close'),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  key: const ValueKey('shen-album'),
                  controller: _controller,
                  itemCount: count,
                  onPageChanged: (page) => setState(() => _page = page),
                  itemBuilder: (_, index) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 5 / 7,
                        child: _ShenPrint(widget.cards[index]),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12, top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (count > 1) _arrow(-1),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _shenName(context, widget.cards[_page].name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${_page + 1}  /  $count',
                            style: const TextStyle(
                              color: Color(0xffcfdaef),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (count > 1) _arrow(1),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Fit a source rectangle from the local print sheet. The small inset keeps
// neighboring illustrations out of the bilinear filter at fractional scales.
Widget _shenScene(int scene) {
  final cover = scene < 0;
  return ClipRect(
    child: FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: cover ? 922 : 679,
        height: cover ? 744 : 564,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: cover ? -69 : -4 - 687.0 * (scene % 2),
              top: cover ? -281 : -4 - 573.0 * (scene ~/ 2),
              width: cover ? 1060 : 1374,
              height: cover ? 1484 : 1145,
              child: Image.asset(
                '$_shenArt/${cover ? "huagai" : "scenes"}.png',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
                filterQuality: FilterQuality.medium,
                frameBuilder: (_, image, frame, _) => frame == null
                    ? const CustomPaint(painter: _ShenReverse())
                    : image,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ShenPrint extends StatelessWidget {
  const _ShenPrint(this.card);
  final _ShenCard card;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: ValueKey(('shen-card', card.name)),
      image: true,
      label:
          '${card.grade} · ${_shenName(context, card.name)}。 ${card.headline} ${card.first} ${card.second}',
      child: RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(
                color: Color(0x42241635),
                blurRadius: 22,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: card.scene < 0
              ? Image.asset(
                  '$_shenArt/huagai.png',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                )
              : FittedBox(
                  child: SizedBox(
                    width: 530,
                    height: 742,
                    child: CustomPaint(
                      foregroundPainter: _PrintFrame(card),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(30, 121, 30, 224),
                        child: _shenScene(card.scene),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

void _printType(
  Canvas canvas,
  String text,
  double x,
  double y,
  double size,
  double width, {
  Color color = _shenInk,
  double weight = 0,
  double tracking = 1,
  Color? stroke,
}) {
  void draw(Paint paint) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'JovianSansSC',
          fontSize: size,
          height: 1,
          letterSpacing: tracking,
          foreground: paint,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(math.min(1.0, width / painter.width));
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }

  if (weight > 0) {
    draw(
      Paint()
        ..color = stroke ?? color
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight * (stroke == null ? 1 : 2)
        ..strokeJoin = StrokeJoin.round,
    );
  }
  draw(Paint()..color = color);
}

Path _printStar(Offset center, double radius, {int points = 5}) {
  final star = Path();
  for (int i = 0; i < points * 2; i++) {
    final p =
        center +
        Offset.fromDirection(
          math.pi * (i / points - .5),
          radius * (i.isEven ? 1 : (points == 4 ? .24 : .48)),
        );
    if (i == 0) {
      star.moveTo(p.dx, p.dy);
    } else {
      star.lineTo(p.dx, p.dy);
    }
  }
  return star..close();
}

class _PrintFrame extends CustomPainter {
  const _PrintFrame(this.card);
  final _ShenCard card;

  @override
  void paint(Canvas canvas, Size size) {
    const cream = Color(0xfffff5e6);
    final (rim, accent) = switch (card.scene) {
      0 => (const Color(0xfff27383), const Color(0xff93d1b4)),
      1 => (const Color(0xff47a6ba), const Color(0xffffb24c)),
      2 => (const Color(0xff787ab7), const Color(0xffffc966)),
      _ => (const Color(0xff254575), _shenGold),
    };
    final ink = Paint()
      ..color = _shenInk
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;
    final fill = Paint();
    const window = Rect.fromLTRB(31, 122, 499, 516);
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(19),
    );
    final paper = RRect.fromLTRBR(23, 25, 507, 724, const Radius.circular(7));
    canvas.drawDRRect(outer, paper, fill..color = rim);
    if (card.rare) {
      canvas.drawDRRect(
        outer.deflate(4),
        paper.inflate(5),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xffffb541),
              Color(0xfffff9bb),
              Color(0xffd48b37),
              Color(0xffffef96),
              Color(0xffffbe58),
            ],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawDRRect(
      paper,
      RRect.fromRectAndRadius(window, Radius.zero),
      fill..color = cream,
    );
    canvas.drawDRRect(
      RRect.fromLTRBR(23, 110, 507, 525, Radius.zero),
      RRect.fromRectAndRadius(window, Radius.zero),
      fill..color = accent,
    );
    canvas.drawRRect(paper, ink..strokeWidth = 3.2);
    canvas.drawRect(window, ink..strokeWidth = 2.4);
    for (final y in [110.0, 525.0, 573.0]) {
      canvas.drawLine(Offset(24, y), Offset(506, y), ink);
    }
    // Round seals, star strip and matching corner vignettes.
    void emblem(Offset p, double r, Color c) {
      canvas.drawCircle(p, r, fill..color = c);
      canvas.drawCircle(p, r, ink);
    }

    emblem(const Offset(78, 74), 64, accent);
    emblem(const Offset(78, 74), 51, cream);
    _printType(
      canvas,
      card.grade,
      78,
      72,
      55,
      87,
      color: cream,
      weight: 2.6,
      stroke: _shenInk,
    );
    _printType(canvas, card.name, 264, 65, 46, 215, weight: 2.1, tracking: 4);
    emblem(const Offset(460, 71), 30, const Color(0xffff9382));
    _printType(canvas, card.seal, 460, 69, 34, 45, weight: 1.3);
    for (final x in [111.0, 124.0, 406.0, 419.0]) {
      canvas.drawLine(
        Offset(x, 525),
        Offset(x + (x < 265 ? 26 : -26), 573),
        ink,
      );
    }
    _printType(
      canvas,
      'NO.${card.number.toString().padLeft(2, "0")}',
      75,
      548,
      22,
      78,
      weight: .8,
    );
    _printType(canvas, 'LV.05', 457, 548, 22, 78, weight: .8);
    for (int i = 0; i < 5; i++) {
      final star = _printStar(Offset(181 + 42.0 * i, 548), 19);
      canvas.drawPath(star, fill..color = accent);
      canvas.drawPath(star, ink);
    }
    _printType(canvas, card.headline, 265, 600, 26, 442, weight: 1.3);
    _printType(canvas, card.first, 265, 634, 21, 415, weight: .45);
    _printType(canvas, card.second, 265, 666, 21, 368, weight: .45);
    _printType(
      canvas,
      'AI COMPANION',
      265,
      701,
      14,
      185,
      tracking: 2,
      weight: .4,
    );
    ink.strokeWidth = 2;
    for (final x in [23.0, 507.0]) {
      final left = x < 265;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(x, 724), radius: 83),
        left ? -math.pi / 2 : math.pi,
        math.pi / 2,
        false,
        ink,
      );
      final point = Offset(left ? 55 : 475, 691);
      final star = _printStar(point, 23, points: 4);
      canvas.drawPath(star, fill..color = left ? rim : accent);
      canvas.drawPath(star, ink);
      for (final d in [-1.0, 1.0]) {
        emblem(point + Offset(d * 15, -d * 14), 3.5, left ? accent : rim);
      }
    }
  }

  @override
  bool shouldRepaint(_PrintFrame oldDelegate) => card != oldDelegate.card;
}
