import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../../ui/popup_close_button.dart';
import '../../../ui/jovian_icon.dart';
import '../../account/profile/model/profile_details_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/profile_details_storage_web.dart';
import '../control/playful_download.dart';
import '../control/badge_sound.dart'
    if (dart.library.js_interop) '../control/badge_sound_web.dart';
import '../model/local_report.dart';
import '../model/playful_badge.dart';
import '../model/playful_sample.dart';
import '../model/playful_rarity.dart';
import 'synastry_night_scene.dart' show SynastryReportGarden;
import 'synastry_orb_field.dart' show synastryReduceMotion;
export '../model/playful_sample.dart' show playfulSamples;

part 'playful_illustration.dart';
part 'playful_art_layout.dart';
part 'playful_issue_action.dart';
part 'playful_journal.dart';
part 'playful_stamp.dart';
part 'playful_souvenir.dart';
part 'playful_staff_badge.dart';
part 'playful_badge_motion.dart';

const _ink = Color(0xff1d2026);
const _readingPaper = BoxDecoration(
  color: Color(0xd1fffcff),
  borderRadius: BorderRadius.all(Radius.circular(18)),
  border: Border.fromBorderSide(BorderSide(color: Color(0xcaffffff))),
);
const _sun = Color(0xffffe777);
const _white = Color(0xffffffff);
final _paperTheme = ThemeData(
  fontFamily: 'JovianSansSC',
  scaffoldBackgroundColor: _white,
);

extension _Style on PlayfulSample {
  ImageProvider get picture =>
      drawing == null ? AssetImage(asset) : MemoryImage(drawing!.png);
  Future<Uint8List> pictureBytes() async {
    if (drawing != null) return drawing!.png;
    final data = await rootBundle.load(asset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  Color get accent => chips ? const Color(0xff195f87) : const Color(0xff496428);
  Color get wash => chips ? const Color(0xffe9f7ff) : const Color(0xfff2f7e9);
  Color get tint => chips ? const Color(0xffb8e5fb) : const Color(0xffd9ee9c);
  List<Color> get fills => chips
      ? const [Color(0xff9edbfa), Color(0xffffda70), Color(0xffb9df7b)]
      : const [Color(0xffb7d38d), Color(0xffffdb75), Color(0xffb2d9f0)];
}

TextStyle _type(
  double size, {
  Color color = _ink,
  FontWeight weight = FontWeight.w600,
  bool pen = false,
}) => TextStyle(
  fontFamily: pen ? 'PlayfulPen' : 'JovianSansSC',
  fontFamilyFallback: const ['JovianSansSC'],
  fontSize: size,
  height: 1.36,
  fontWeight: weight,
  color: color,
  letterSpacing: 0,
);

/// One local reading, presented in a dialog or in the archive.
class PlayfulReport extends StatefulWidget {
  const PlayfulReport({
    super.key,
    required this.report,
    this.fromHistory = false,
    this.staffNumber,
    this.initialIssue,
    this.onIssue,
  });
  final bool fromHistory;
  final String? staffNumber;
  final StaffIssue? initialIssue;
  final Future<void> Function(StaffIssue)? onIssue;
  final PlayfulSample report;

  @override
  State<PlayfulReport> createState() => _PlayfulReportState();
}

class _PlayfulReportState extends State<PlayfulReport> {
  final _poster = GlobalKey();
  final _reading = GlobalKey();
  final _sealPercent = ValueNotifier<int>(100);
  late final Future<void> _sealReady;
  int _outcome = 0;
  bool _expanded = false, _sharing = false;
  PlayfulSample get sample => widget.report;
  late StaffIssue? _issue = widget.initialIssue;
  late Future<DrawingAnalysis> _analysis = _readArt();

  @override
  void initState() {
    super.initState();
    _sealReady = _readSealPercent().then((percent) {
      if (mounted) _sealPercent.value = percent;
    });
  }

  @override
  void dispose() {
    _sealPercent.dispose();
    super.dispose();
  }

  Future<void> _adjustSeal() async {
    await _sealReady;
    if (!mounted) return;
    final before = _sealPercent.value;
    await Scrollable.ensureVisible(_poster.currentContext!);
    if (!mounted) return;
    await _openSheet(
      context,
      (sheet) => _sheetPaper(sheet, null, _SealControls(_sealPercent)),
      barrierColor: Colors.transparent,
    );
    if (!mounted || before == _sealPercent.value) return;
    try {
      await writeProfileDetailsDevice(
        _sealSizeKey,
        _sealPercent.value.toString(),
      );
    } catch (_) {
      if (mounted) _notice(context, '印章大小已调整，但未能保存到本机');
    }
  }

  Future<DrawingAnalysis> _readArt() async =>
      sample.drawing?.analysis ??
      await analyzeDrawing(await sample.pictureBytes());

  @override
  void didUpdateWidget(PlayfulReport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report != sample) {
      _analysis = _readArt();
      _issue = widget.initialIssue;
    }
  }

  void _openSouvenir() => _openSheet(
    context,
    (_) =>
        _Souvenir(sample, _analysis, widget.staffNumber, _issue, (issue) async {
          if (mounted) setState(() => _issue = issue);
          await widget.onIssue?.call(issue);
        }),
  );

  void _toggleReading() {
    setState(() => _expanded = !_expanded);
    if (_expanded)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _reading.currentContext;
        if (target != null)
          Scrollable.ensureVisible(
            target,
            alignment: .04,
            duration: MediaQuery.disableAnimationsOf(target)
                ? Duration.zero
                : const Duration(milliseconds: 240),
          );
      });
  }

  Future<void> _share() async {
    if (_sharing) return;
    _sharing = true;
    try {
      await precacheImage(sample.picture, context);
      await _sealReady;
      final analysis = await _analysis;
      final rank = sample.drawing?.rarity ?? analysis.rarity;
      if (!mounted) return;
      await precacheImage(rank.seal, context);
      if (!mounted) return;
      final bytes = await _snapshot(
        _poster,
        background: const Color(0xfff0effc),
      );
      if (!mounted) return;
      await _showSheet(
        context,
        '分享这份合盘',
        (sheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.memory(
              bytes,
              height: MediaQuery.sizeOf(sheet).height * .45,
              cacheHeight:
                  (MediaQuery.sizeOf(sheet).height *
                          .45 *
                          MediaQuery.devicePixelRatioOf(sheet))
                      .round(),
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 14),
            _YellowButton(
              '保存分享海报',
              Icons.file_download_outlined,
              () => _save(sheet, bytes, sample.title + '-分享海报'),
            ),
            TextButton(
              onPressed: () async {
                final data = await sample.pictureBytes();
                if (sheet.mounted)
                  await _save(sheet, data, sample.title + '-手绘');
              },
              child: Text('单独保存手绘', style: _type(14, color: sample.accent)),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) _notice(context, '生成海报失败，请重试');
    } finally {
      _sharing = false;
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: _paperTheme,
    child: Builder(builder: _page),
  );

  Widget _page(BuildContext context) {
    final outcome = sample.outcomes[_outcome];
    // Keep the issue action reachable when a photo needs the dialogue row.
    final viewport = MediaQuery.sizeOf(context);
    final short =
        viewport.height - MediaQuery.paddingOf(context).vertical <
        (sample.drawing == null ? 840 : 910);
    final gap = short ? 7.0 : 16.0;
    // Keep all ten title and action characters visible before adding icons.
    final showToolIcons =
        viewport.width >= 180 + MediaQuery.textScalerOf(context).scale(14) * 10;
    final toolStyle = OutlinedButton.styleFrom(
      backgroundColor: const Color(0x82191436),
      foregroundColor: _white,
      side: const BorderSide(color: _white),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      minimumSize: const Size(68, 34),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SynastryReportGarden(
        fromHistory: widget.fromHistory,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        if (widget.fromHistory)
                          IconButton(
                            tooltip: '返回合盘记录',
                            onPressed: () => Navigator.pop(context),
                            icon: const JovianIcon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 19,
                              color: _white,
                            ),
                          ),
                        Expanded(
                          child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '趣味合盘',
                              style: _type(14, color: _white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton.icon(
                          onPressed: _adjustSeal,
                          style: toolStyle,
                          icon: showToolIcons
                              ? const JovianIcon(Icons.tune_rounded, size: 17)
                              : null,
                          label: Text('印章大小', style: _type(14, color: _white)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: _share,
                          style: toolStyle,
                          icon: showToolIcons
                              ? const JovianIcon(
                                  Icons.ios_share_rounded,
                                  size: 17,
                                )
                              : null,
                          label: Text('分享', style: _type(14, color: _white)),
                        ),
                        if (!widget.fromHistory)
                          PopupCloseButton(
                            tooltip: '关闭',
                            color: _white,
                            onPressed: () => Navigator.pop(context),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          RepaintBoundary(
                            key: _poster,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FutureBuilder<DrawingAnalysis>(
                                  key: ObjectKey(_analysis),
                                  future: _analysis,
                                  initialData: sample.drawing?.analysis,
                                  builder: (context, result) => _Journal(
                                    sample,
                                    outcome,
                                    result.data,
                                    _sealPercent,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                  ),
                                  decoration: _readingPaper,
                                  padding: EdgeInsets.fromLTRB(11, 0, 11, gap),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          const JovianIcon(
                                            Icons.pie_chart_outline_rounded,
                                            size: 22,
                                            color: _ink,
                                          ),
                                          const SizedBox(width: 7),
                                          Expanded(
                                            child: Text(
                                              '关系成分表',
                                              style: _type(
                                                17,
                                                weight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: _toggleReading,
                                            style: TextButton.styleFrom(
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              minimumSize: const Size(0, 40),
                                              padding: EdgeInsets.zero,
                                              foregroundColor: sample.accent,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  _expanded ? '收起解读' : '合盘解读',
                                                  style: _type(
                                                    13,
                                                    color: sample.accent,
                                                  ),
                                                ),
                                                JovianIcon(
                                                  _expanded
                                                      ? Icons
                                                            .expand_less_rounded
                                                      : Icons
                                                            .expand_more_rounded,
                                                  size: 18,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      for (
                                        int i = 0;
                                        i < sample.meters.length;
                                        i++
                                      )
                                        _Meter(
                                          sample.meters[i],
                                          outcome.values[i],
                                          sample.fills[i],
                                          i,
                                          short,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 5, 22, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_expanded)
                                  Container(
                                    decoration: _readingPaper,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: _Details(
                                      key: _reading,
                                      sample: sample,
                                      selected: _outcome,
                                      select: (i) =>
                                          setState(() => _outcome = i),
                                      close: _toggleReading,
                                    ),
                                  ),
                                _IssueAction(
                                  key: ObjectKey(_analysis),
                                  sample: sample,
                                  short: short,
                                  issued: _issue != null,
                                  onTap: _openSouvenir,
                                ),
                                if (!short) SizedBox(height: gap),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      22,
                      short ? 5 : 7,
                      22,
                      short ? 8 : 12,
                    ),
                    child: _YellowButton(
                      widget.fromHistory ? '返回合盘记录' : '返回趣味合盘',
                      widget.fromHistory
                          ? Icons.history_rounded
                          : Icons.replay_rounded,
                      () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    super.key,
    required this.sample,
    required this.selected,
    required this.select,
    required this.close,
  });
  final PlayfulSample sample;
  final int selected;
  final ValueChanged<int> select;
  final VoidCallback close;

  @override
  Widget build(BuildContext context) {
    final outcome = sample.outcomes[selected];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final section in [
          (outcome.sign, outcome.explain),
          (sample.other, sample.insight),
          ('相处建议', sample.advice),
        ]) ...[
          const SizedBox(height: 12),
          _Highlight(section.$1, 16, sample.tint),
          const SizedBox(height: 6),
          Text(
            section.$2,
            style: _type(15, weight: FontWeight.normal).copyWith(height: 1.65),
          ),
        ],
        const SizedBox(height: 18),
        Text('哪一幕最像你俩？', style: _type(16)),
        const SizedBox(height: 6),
        for (final (index, option) in sample.outcomes.indexed)
          Semantics(
            selected: index == selected,
            child: TextButton(
              onPressed: () => select(index),
              style: TextButton.styleFrom(
                foregroundColor: sample.accent,
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.centerLeft,
              ),
              child: Row(
                children: [
                  JovianIcon(
                    index == selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 18,
                  ),
                  const SizedBox(width: 7),
                  Expanded(child: Text(option.answer, style: _type(14))),
                ],
              ),
            ),
          ),
        Text(
          '星盘与分数为趣味示例，仅供娱乐',
          style: _type(12, color: const Color(0xff626675)),
        ),
        TextButton(
          onPressed: close,
          child: Text('收起解读', style: _type(14, color: sample.accent)),
        ),
      ],
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter(this.name, this.value, this.fill, this.index, this.short);
  final String name;
  final int value, index;
  final Color fill;
  final bool short;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: short ? 2 : 4),
    child: Row(
      children: [
        JovianIcon(
          [
            Icons.favorite_border_rounded,
            Icons.bolt_rounded,
            Icons.star_outline_rounded,
          ][index],
          color: _ink,
          size: 19,
        ),
        const SizedBox(width: 7),
        Flexible(
          flex: 4,
          fit: FlexFit.tight,
          child: Text(name, style: _type(14)),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 9,
          child: Container(
            height: 14,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xfff2f1f6),
              borderRadius: BorderRadius.circular(9),
            ),
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: _ink),
              borderRadius: BorderRadius.circular(9),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value / 100,
              child: ColoredBox(color: fill),
            ),
          ),
        ),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(59),
          child: Text(
            '$value%',
            textAlign: TextAlign.right,
            style: _type(19).copyWith(
              fontFamily: 'JovianCalendar',
              height: short ? 1.05 : 1.36,
            ),
          ),
        ),
      ],
    ),
  );
}

class _YellowButton extends StatelessWidget {
  const _YellowButton(this.label, this.icon, this.onPressed);
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      boxShadow: const [BoxShadow(color: _ink, offset: Offset(1, 2))],
    ),
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: _sun,
        foregroundColor: _ink,
        side: const BorderSide(color: _ink, width: 1.5),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: const Size(double.infinity, 46),
      ),
      onPressed: onPressed,
      icon: JovianIcon(icon, size: 21),
      label: Text(label, style: _type(17, weight: FontWeight.w800)),
    ),
  );
}
