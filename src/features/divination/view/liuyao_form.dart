import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/swipe_back.dart';
import 'cast_content.dart';
import 'hexagram_card.dart';
import 'reading_journal.dart';
import 'reading_typography.dart';
import 'ritual/coin_cast_dialog.dart';
import 'ritual/coin_cast_ritual.dart';

const _lineNames = ['初爻', '二爻', '三爻', '四爻', '五爻', '上爻'];

class LiuYaoForm extends StatefulWidget {
  const LiuYaoForm({super.key, this.active = true, this.claimCoinGuide})
    : _daily = false;

  const LiuYaoForm.daily({super.key, this.claimCoinGuide})
    : active = true,
      _daily = true;

  final bool active;
  final Future<bool> Function()? claimCoinGuide;
  final bool _daily;

  @override
  State<LiuYaoForm> createState() => _LiuYaoFormState();
}

class _LiuYaoFormState extends State<LiuYaoForm>
    with AutomaticKeepAliveClientMixin {
  final _tosses = <List<int>>[];
  DateTime? _castStartedAt;
  JingfangReading? _reading;

  @override
  bool get wantKeepAlive => true;

  void _toss() {
    if (_tosses.length == _lineNames.length) return;
    setState(() {
      _castStartedAt ??= DateTime.now();
      _tosses.add(rollLiuYaoLine());
    });
  }

  void _settle(int count) {
    if (count != _lineNames.length ||
        _tosses.length != count ||
        _reading != null)
      return;
    setState(
      () => _reading = readJingfang(_tosses, castCalendar(_castStartedAt!)),
    );
  }

  void _restart() {
    setState(() {
      _tosses.clear();
      _castStartedAt = null;
      _reading = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget._daily) {
      final reading = _reading;
      return BlockSwipeBack(
        child: reading == null
            ? CoinCastDialog(
                tosses: _tosses,
                claimCoinGuide: widget.claimCoinGuide,
                onToss: _toss,
                onSettled: _settle,
                onClose: () => Navigator.of(context).pop(),
              )
            : _DailyLiuYaoReport(reading: reading.base),
      );
    }
    final text = Theme.of(context).textTheme;
    return CastContent(
      children: [
        Text('六爻起卦', style: text.headlineMedium),
        const SizedBox(height: 8),
        const Text('每次投三枚铜钱，字面记 2，背面记 3。初爻在最下方，按投掷顺序向上排。'),
        const SizedBox(height: 16),
        if (_reading case final reading?) ...[
          CoinCastProgress(tosses: _tosses),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _restart, child: const Text('重新起卦')),
          const SizedBox(height: 16),
          JingfangResult(reading: reading),
        ] else
          Card(
            margin: EdgeInsets.zero,
            child: CoinCastRitual(
              tosses: _tosses,
              claimCoinGuide: widget.claimCoinGuide,
              onToss: _toss,
              onSettled: _settle,
              active: widget.active,
            ),
          ),
      ],
    );
  }
}

List<HexagramFigure> _figures(LiuYaoReading base) => [
  (label: '本卦', hexagram: base.primary, moving: base.moving),
  if (base.moving.isNotEmpty)
    (label: '变卦', hexagram: base.changed, moving: const []),
];

class _DailyLiuYaoReport extends StatelessWidget {
  const _DailyLiuYaoReport({required this.reading});

  final LiuYaoReading reading;

  @override
  Widget build(BuildContext context) {
    const font = JournalTypeface.liuyao;
    final theme = Theme.of(context);
    final heading = font.heading(context);
    return SafeArea(
      child: Dialog(
        key: const ValueKey('daily-liuyao-report'),
        insetPadding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 460),
        backgroundColor: JournalPaper.background(theme.brightness),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: JournalPaper.page(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: UiText(
                        '每日六爻',
                        style: heading.copyWith(fontSize: 22),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.uiLabel('关闭报告'),
                    icon: const JovianIcon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HexagramGroup(
                      typeface: font,
                      figures: _figures(reading),
                      style: HexagramStyle.liuyao,
                      compact: true,
                    ),
                    const Divider(height: 36),
                    UiText('卦象解读', style: heading.copyWith(fontSize: 18)),
                    const SizedBox(height: 8),
                    Text(
                      reading.interpretation,
                      style: theme.textTheme.bodyLarge
                          ?.merge(readingProseFace)
                          .copyWith(
                            color: JournalPaper.ink(theme.brightness),
                            fontSize: 17,
                            height: 1.72,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CoinCastProgress extends StatelessWidget {
  const CoinCastProgress({super.key, required this.tosses});

  final List<List<int>> tosses;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        liveRegion: true,
        child: Text('已投 ${tosses.length} / ${_lineNames.length} 次'),
      ),
      if (tosses.isNotEmpty) ...[
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (var index = 0; index < tosses.length; index++)
              Text('${_lineNames[index]} ${coinTossValue(tosses[index])}'),
          ],
        ),
        Text('最近一次：${tosses.last.join(' + ')}'),
      ],
    ],
  );
}

class JingfangResult extends StatelessWidget {
  const JingfangResult({
    super.key,
    required this.reading,
    this.compact = false,
    this.typeface = JournalTypeface.hand,
  });

  final JingfangReading reading;
  final bool compact;
  final JournalTypeface typeface;

  @override
  Widget build(BuildContext context) {
    final base = reading.base;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final caption = compact
        ? small
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant)
              .merge(
                ReadingTextScope.maybeOf(
                  context,
                )?.labelStyle(context, small.fontSize ?? 14),
              )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact)
          Semantics(
            header: true,
            child: UiText('六爻结果', style: theme.textTheme.titleLarge),
          ),
        Text(
          '${base.palace.name}宫 · 世在${_lineNames[base.shi - 1]} · 应在${_lineNames[base.ying - 1]}',
          style: caption,
          textAlign: compact ? TextAlign.center : TextAlign.start,
        ),
        SizedBox(height: compact ? 14 : 8),
        HexagramGroup(
          typeface: typeface,
          figures: _figures(base),
          style: HexagramStyle.liuyao,
          compact: compact,
        ),
        if (!compact) ...[
          ExpansionTile(
            trailing: const JovianExpansionIcon(),
            title: const UiText('查看京房排盘'),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [JingfangChart(reading: reading)],
          ),
          const SizedBox(height: 6),
          Text(base.interpretation),
        ],
      ],
    );
  }
}

class JingfangChart extends StatelessWidget {
  const JingfangChart({
    super.key,
    required this.reading,
    this.showCoins = true,
  });
  final JingfangReading reading;
  final bool showCoins;

  @override
  Widget build(BuildContext context) {
    final base = reading.base;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '月柱 ${reading.calendar.month} · 日辰 ${reading.calendar.day}'
          ' · 旬空 ${reading.voidBranches.join('、')}',
        ),
        for (final line in base.lines.reversed)
          _JingfangLineView(
            line: line,
            original: reading.originalLines[line.position - 1],
            changed: reading.changedLines[line.position - 1],
            coins: showCoins ? base.tosses[line.position - 1] : null,
          ),
        for (final hidden in reading.hiddenSpirits)
          Text(
            '${_lineNames[hidden.position - 1]}伏神 ${hidden.stem}${hidden.branch}'
            ' ${hidden.relative} · 飞神 '
            '${reading.originalLines[hidden.position - 1].stem}'
            '${reading.originalLines[hidden.position - 1].branch}',
          ),
      ],
    );
  }
}

class _JingfangLineView extends StatelessWidget {
  const _JingfangLineView({
    required this.line,
    required this.original,
    required this.changed,
    required this.coins,
  });

  final LiuYaoLine line;
  final JingfangLine original;
  final JingfangLine changed;
  final List<int>? coins;

  @override
  Widget build(BuildContext context) {
    final facts = [
      '${original.stem}${line.branch}${line.element}',
      line.relative,
      original.spirit,
      if (original.isVoid) '旬空',
      if (original.monthOpposed) '月冲',
      if (coins case final values?) '投掷 ${values.join(' + ')}',
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              _lineNames[line.position - 1],
              '${line.kind} ${line.value}',
              if (line.moving) '动',
              if (line.role case final role?) role,
            ].join(' · '),
          ),
          Text(facts.join(' · ')),
          if (line.moving)
            Text('化 ${changed.stem}${changed.branch} · ${changed.relative}'),
        ],
      ),
    );
  }
}
