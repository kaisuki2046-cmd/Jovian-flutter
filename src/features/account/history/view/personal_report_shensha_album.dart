part of 'personal_report_page.dart';

/// These views share the same card list and full-size inspector. The selector
/// lives in the album only while comparing the collection designs.
class _ShenGallery extends StatefulWidget {
  const _ShenGallery({required this.cards, required this.hits});
  final List<_ShenCard> cards;
  final List<ReportShenSha> hits;

  @override
  State<_ShenGallery> createState() => _ShenGalleryState();
}

class _ShenGalleryState extends State<_ShenGallery> {
  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _ink => _dark ? const Color(0xffe3ebff) : const Color(0xff263555);
  Color get _sleeveEdge => _dark ? Colors.white24 : Colors.white;
  static const _paper = Color(0xfffcfaff);
  static const _night = Color(0xff151937);
  static const _modes = [
    ('A 活页', 'A Book'),
    ('B 图鉴', 'B Grid'),
    ('C 展台', 'C Star'),
    ('D 档案', 'D List'),
    ('E 展架', 'E Shelf'),
  ];

  int _style = 0;
  int _sort = 0;
  late _ShenCard _focus = widget.cards.firstWhere(
    (c) => c.rare,
    orElse: () => widget.cards.first,
  );
  List<_ShenCard> get _cards => widget.cards;

  void _inspect(_ShenCard card) {
    showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierColor: const Color(0xf3192139),
      builder: (_) => SafeArea(
        child: _ShenAlbum(cards: _cards, initial: _cards.indexOf(card)),
      ),
    );
  }

  Widget _tile(_ShenCard card, {VoidCallback? onTap}) {
    return AspectRatio(
      aspectRatio: 5 / 7,
      child: InkWell(
        key: ValueKey(('shen-thumb', card.name)),
        borderRadius: BorderRadius.circular(9),
        onTap: onTap ?? () => _inspect(card),
        child: FittedBox(
          child: SizedBox(width: 330, height: 462, child: _ShenPrint(card)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final night = _style == 2 || _dark;
    final fg = _style == 2 ? _shenGold : _ink;
    final bg = _dark
        ? const [
            Color(0xff151b2d),
            Color(0xff141c2b),
            _night,
            Color(0xff191a23),
            Color(0xff211b21),
          ][_style]
        : const [
            Color(0xffedf0ff),
            Color(0xfff6fbff),
            _night,
            _paper,
            Color(0xfffff3df),
          ][_style];
    return Material(
      color: bg,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 8, 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.collections_bookmark_outlined,
                        color: fg,
                        size: 22,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                _reportWords(context, ('我的卡牌', 'My cards')),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: fg,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _reportWords(context, (
                                '共 ${_cards.length} 张',
                                '${_cards.length} cards',
                              )),
                              style: TextStyle(
                                color: fg.withValues(alpha: .72),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('shen-gallery-close'),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        icon: Icon(Icons.close_rounded, color: fg),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: KeyedSubtree(
                    key: ValueKey(('shen-gallery', _style)),
                    child: switch (_style) {
                      0 => _binder(),
                      1 => _grid(),
                      2 => _stage(),
                      3 => _index(),
                      _ => _shelves(),
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 10, 9, 12),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: night
                          ? Colors.white10
                          : Colors.white.withValues(alpha: .86),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: fg.withValues(alpha: .12)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          for (final (n, name) in _modes.indexed)
                            Expanded(
                              child: Semantics(
                                selected: n == _style,
                                child: InkWell(
                                  key: ValueKey(('shen-style', n)),
                                  onTap: () => setState(() => _style = n),
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    height: 40,
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: n == _style
                                          ? fg
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _reportWords(context, name),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: n == _style
                                              ? night
                                                    ? _night
                                                    : Colors.white
                                              : fg,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _binder() => LayoutBuilder(
    builder: (context, box) {
      final rows = (_cards.length + 1) ~/ 2;
      final breadth = math.max(
        math.min(240.0, box.maxWidth - 18),
        math.min(
          box.maxWidth - 18,
          (box.maxHeight - 36) / (math.min(rows, 3) * .69) + 45,
        ),
      );
      return Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            width: breadth,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: _dark
                    ? const [
                        Color(0xff262e51),
                        Color(0xff525d91),
                        Color(0xff393d67),
                      ]
                    : const [
                        Color(0xff7a82bf),
                        Color(0xffc7caff),
                        Color(0xff9596d5),
                      ],
                stops: const [0, .14, 1],
              ),
              border: Border.all(color: const Color(0xff8489c3), width: 1.6),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40626296),
                  blurRadius: 10,
                  offset: Offset(1, 5),
                ),
              ],
            ),
            child: Stack(
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(21, 9, 9, 9),
                  padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                  decoration: BoxDecoration(
                    color: _dark
                        ? const Color(0xff222b47)
                        : const Color(0xffd9def7),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: _sleeveEdge, width: 1.6),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int row = 0; row < rows; row++)
                        Row(
                          children: [
                            for (int col = 0; col < 2; col++)
                              Expanded(child: _sleeve(row * 2 + col)),
                          ],
                        ),
                    ],
                  ),
                ),
                for (final fraction in const [.09, .18, .42, .51, .78, .87])
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment(-1, 2 * fraction - 1),
                        child: Container(
                          width: 32,
                          height: 11,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xff6a7197)),
                            borderRadius: BorderRadius.circular(8),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xff8387a6),
                                Colors.white,
                                Color(0xffe5edfc),
                                Color(0xff61638b),
                              ],
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 2,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _sleeve(int index) => AspectRatio(
    aspectRatio: .728,
    child: Container(
      margin: const EdgeInsets.all(2),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _dark ? Colors.white10 : const Color(0x91f5f7ff),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _sleeveEdge, width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3c596da0),
            offset: Offset(.6, 1.8),
            blurRadius: 1,
          ),
        ],
      ),
      child: index < _cards.length
          ? Stack(
              fit: StackFit.expand,
              children: [
                Center(child: _tile(_cards[index])),
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.transparent,
                          Colors.white24,
                          Colors.transparent,
                          Colors.transparent,
                          Colors.white12,
                          Colors.transparent,
                        ],
                        stops: [.05, .18, .20, .73, .8, .85],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 32,
                    color: Color(0xff858bc1),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    _reportWords(context, ('本命珍藏', 'MY CHART')),
                    style: TextStyle(
                      letterSpacing: 2,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _dark
                          ? const Color(0xffc8d1ff)
                          : const Color(0xff646ba4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'J O V I A N',
                    style: TextStyle(color: Color(0xff868aba), fontSize: 10),
                  ),
                ],
              ),
            ),
    ),
  );

  Widget _grid() {
    const order = ['UR', 'SSR', 'SR', 'R', 'N'];
    final cards = [..._cards];
    if (_sort == 1) {
      cards.sort((a, b) {
        final rank = order.indexOf(a.grade).compareTo(order.indexOf(b.grade));
        return rank != 0 ? rank : a.number.compareTo(b.number);
      });
    }
    if (_sort == 2) cards.sort((a, b) => a.number.compareTo(b.number));
    const sortLabels = [('命盘顺序', 'Chart'), ('稀有度', 'Rarity'), ('编号', 'Number')];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 143,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  right: 0,
                  top: -25,
                  bottom: -24,
                  width: 225,
                  child: _shenScene(_cards.first.scene),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xff143a58),
                        Color(0xff1c496c),
                        Color(0x001c496c),
                      ],
                      stops: [0, .32, .78],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'JOVIAN   /   01',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xff96e2df),
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _reportWords(context, ('神煞图鉴', 'Card index')),
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _reportWords(context, (
                          '已收录  ${_cards.length} / ${_cards.length}',
                          '${_cards.length} / ${_cards.length} collected',
                        )),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final (i, label) in sortLabels.indexed)
              Expanded(
                child: TextButton(
                  onPressed: () => setState(() => _sort = i),
                  style: TextButton.styleFrom(
                    backgroundColor: _sort == i
                        ? _dark
                              ? const Color(0xff344b72)
                              : const Color(0xffdbe9fc)
                        : Colors.transparent,
                    foregroundColor: _sort == i
                        ? _dark
                              ? Colors.white
                              : const Color(0xff204ca1)
                        : _ink,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _reportWords(context, label),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final size = (box.maxWidth - 24) / 3;
            return Wrap(
              spacing: 12,
              runSpacing: 20,
              children: [
                for (final card in cards)
                  SizedBox(
                    width: size - .01,
                    child: Column(
                      children: [
                        _tile(card),
                        const SizedBox(height: 7),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _shenName(context, card.name),
                            style: TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          'NO.${card.number.toString().padLeft(2, '0')}  ·  ${card.grade}',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: 11,
                            color: _dark
                                ? const Color(0xffa6bddd)
                                : const Color(0xff527290),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _stage() => ClipRect(
    child: LayoutBuilder(
      builder: (context, box) {
        final rest = _cards.where((c) => c != _focus).toList();
        final rail = rest.isEmpty ? 0.0 : math.min(130.0, box.maxHeight * .22);
        final top = box.maxHeight - rail;
        final width = math.max(
          1.0,
          math.min(box.maxWidth * .71, (top - 60) * .65),
        );
        final item = math.max(1.0, (rail - 10) / 1.4);
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _CabinetLight(width, top)),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: top,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (top > 110) ...[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: _shenGold,
                          ),
                          const SizedBox(width: 14),
                          Text(
                            '${_focus.grade}    ·    ${_shenName(context, _focus.name)}',
                            textScaler: TextScaler.noScaling,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              color: _shenGold,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: _shenGold,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  SizedBox(width: width, child: _tile(_focus)),
                  if (top > 110) const SizedBox(height: 16),
                ],
              ),
            ),
            if (rest.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: rail,
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final card in rest)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: SizedBox(
                              width: math.min(
                                item,
                                (box.maxWidth - 50) / math.min(rest.length, 4),
                              ),
                              child: _tile(
                                card,
                                onTap: () => setState(() => _focus = card),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _index() => ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
    itemCount: _cards.length,
    separatorBuilder: (_, _) => Divider(
      color: _dark ? Colors.white12 : const Color(0xffe6e5ef),
      height: 1,
    ),
    itemBuilder: (context, i) {
      final card = _cards[i];
      final pillars = {
        for (final hit in widget.hits)
          if (hit.name == card.name) ...hit.pillars,
      };
      final color = switch (card.grade) {
        'UR' => _dark ? const Color(0xffffd67d) : const Color(0xff9b5508),
        'SSR' => _dark ? const Color(0xffcfb2ff) : const Color(0xff674899),
        'SR' => _dark ? const Color(0xffffa3b9) : const Color(0xffa63a55),
        _ => _dark ? const Color(0xff83e2e4) : const Color(0xff196273),
      };
      return InkWell(
        onTap: () => _inspect(card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              SizedBox(
                width: MediaQuery.sizeOf(context).width < 360 ? 62 : 78,
                child: _tile(card),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _shenName(context, card.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              color: _ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: .1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            card.grade,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      card.headline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: _dark
                            ? const Color(0xffc4c9dc)
                            : const Color(0xff52566e),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      pillars
                          .map((p) => _pillarName(context, p))
                          .join('   ·   '),
                      style: TextStyle(
                        fontSize: 12,
                        color: _dark
                            ? const Color(0xffa1abc3)
                            : const Color(0xff75798c),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xff8c8fa1),
                size: 19,
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _shelves() {
    // Keep two or three cards per ledge, avoiding an orphan on the last one.
    final rows = <List<_ShenCard>>[];
    for (int i = 0; i < _cards.length;) {
      final left = _cards.length - i;
      final n = left == 4 || left == 5 ? 2 : math.min(3, left);
      rows.add(_cards.sublist(i, i + n));
      i += n;
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(11, 2, 11, 4),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffb7774d), width: 3),
        color: _dark ? const Color(0xff38252a) : const Color(0xfff2d5ad),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40693b1f),
            offset: Offset(0, 4),
            blurRadius: 6,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, box) {
          final split =
              rows.length == 2 && rows.first.length < rows.last.length;
          final rowH = math.max(
            split ? 260.0 : 225.0,
            box.maxHeight / math.min(rows.length, 2),
          );
          return SingleChildScrollView(
            child: Column(
              children: [
                for (final row in rows)
                  SizedBox(
                    height: split
                        ? rowH * (row == rows.first ? 1.12 : .88)
                        : rowH,
                    child: CustomPaint(
                      painter: _ShelfWood(row.length, dark: _dark),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 23, 6, 24),
                        child: Row(
                          children: [
                            for (final card in row)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Flexible(
                                        child: Align(
                                          alignment: Alignment.bottomCenter,
                                          child: _tile(card),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xffffe5a7),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xffc7905a),
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x804d291c),
                                              offset: Offset(0, 1.6),
                                            ),
                                          ],
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            _shenName(context, card.name),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xff6e3b1c),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CabinetLight extends CustomPainter {
  const _CabinetLight(this.width, this.top);
  final double width, top;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, top * .5);
    final brush = Paint();
    canvas.drawCircle(
      origin,
      top,
      brush
        ..shader = ui.Gradient.radial(
          origin,
          top * .66,
          const [Color(0xffa1766a), Color(0xff3c416d), Color(0x001b1c48)],
          const [0, .54, 1],
        ),
    );
    brush
      ..shader = null
      ..style = PaintingStyle.stroke
      ..color = const Color(0x65ffdb9d)
      ..strokeWidth = .8;
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    for (int i = 0; i < 3; i++) {
      canvas.rotate(math.pi / 3);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: width * 1.76,
          height: width * 1.04,
        ),
        brush,
      );
    }
    canvas.restore();
    final r = math.Random(226);
    brush.style = PaintingStyle.fill;
    for (int i = 0; i < 90; i++) {
      final pt = Offset(r.nextDouble() * size.width, r.nextDouble() * top);
      brush.color = _shenGold.withValues(alpha: .2 + r.nextDouble() * .7);
      if (i % 6 == 0) {
        canvas.drawPath(
          _printStar(pt, 3 + r.nextDouble() * 4, points: 4),
          brush,
        );
      } else {
        canvas.drawCircle(pt, r.nextDouble() * 1.4, brush);
      }
    }
    final platform = Rect.fromCenter(
      center: Offset(origin.dx, origin.dy + width * .7 + 22),
      width: width * 1.14,
      height: width * .11,
    );
    canvas.drawOval(platform, brush..color = const Color(0x887a615a));
    canvas.drawOval(
      platform,
      brush
        ..style = PaintingStyle.stroke
        ..color = _shenGold
        ..strokeWidth = 1,
    );
    canvas.drawOval(platform.deflate(4), brush..strokeWidth = .6);
  }

  @override
  bool shouldRepaint(_CabinetLight old) => width != old.width || top != old.top;
}

class _ShelfWood extends CustomPainter {
  const _ShelfWood(this.count, {required this.dark});
  final int count;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final paint = Paint();
    canvas.drawRect(
      Offset.zero & size,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [
                  Color(0xff261a20),
                  Color(0xff54362e),
                  Color(0xff5a4039),
                  Color(0xff38252a),
                ]
              : const [
                  Color(0xffb36b40),
                  Color(0xffeebf89),
                  Color(0xfffae1b3),
                  Color(0xffeaba83),
                ],
          stops: const [0, .12, .6, 1],
        ).createShader(Offset.zero & size),
    );
    paint
      ..shader = null
      ..color = const Color(0x2289572c);
    for (double x = 12; x < w; x += 18) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), paint);
    }
    for (int i = 0; i < count; i++) {
      final center = Offset((i + .5) * w / count, 15);
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 33, height: 6),
        paint..color = const Color(0xff8c5430),
      );
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 25, height: 4),
        paint..color = const Color(0xfffff7cb),
      );
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - 12, 16)
          ..lineTo(center.dx + 12, 16)
          ..lineTo(center.dx + w * .26, h * .76)
          ..lineTo(center.dx - w * .26, h * .76)
          ..close(),
        paint
          ..shader = ui.Gradient.linear(
            center,
            Offset(center.dx, h * .76),
            dark
                ? const [Color(0x78ffdf98), Color(0x00ffdf98)]
                : const [Color(0xafffffdc), Color(0x00ffdf98)],
          ),
      );
      paint.shader = null;
    }
    final lip = Rect.fromLTWH(0, h - 47, w, 47);
    canvas.drawRect(
      lip,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [
                  Color(0xffa26a48),
                  Color(0xff845139),
                  Color(0xff653b30),
                  Color(0xff482c29),
                  Color(0xff2b1d21),
                ]
              : const [
                  Color(0xffffdfaa),
                  Color(0xffffe4bb),
                  Color(0xffd49057),
                  Color(0xff965335),
                  Color(0xff723b28),
                ],
          stops: [0, .19, .23, .9, 1],
        ).createShader(lip),
    );
    paint
      ..shader = null
      ..color = const Color(0xff8f522e)
      ..strokeWidth = 1;
    canvas.drawLine(lip.topLeft, lip.topRight, paint);
  }

  @override
  bool shouldRepaint(_ShelfWood old) => count != old.count || dark != old.dark;
}
