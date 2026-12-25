import 'package:flutter/services.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interpretation_notice.dart';
import '../../../ui/interface_language.dart';

import '../../../ui/report_body.dart';
import 'guide_composer.dart';
import 'reading_reference.dart'
    if (dart.library.js_interop) 'reading_reference_web.dart';
import 'reading_typography.dart';

part 'reading_basis.dart';

enum ReadingReportMethod {
  tarot('塔罗'),
  liuyao('六爻'),
  meihua('梅花易数');

  const ReadingReportMethod(this.label);
  final String label;
}

final _actionHeading = RegExp(r'(?:^|[。！？!?；;.,，\s])行动建议(?=\s*[·•・:：])');
final _basisHeading = RegExp(
  r'^\s*(?:(?:现状|关键影响|趋势)\s*[·•・:：]|[本互变体用之]卦|体用|世应|[世应动初二三四五上]爻)',
);
final _sentenceEnd = RegExp(r'(?:[。！？!?]+|\.(?=\s|$)|\r?\n)[」』”’）)]*');
final _overviewHeading = RegExp(r'^(综述|小结)\s*[·•・:：]\s*');
final _clause = RegExp(r'[^，,。！？!?；;：:、\r\n]+');

typedef _ReadingStyles = ({
  TextStyle basis,
  TextStyle overview,
  TextStyle emphasis,
});

TextStyle readingBodyStyle(BuildContext context) {
  final body = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
  final prose = ReadingTextScope.of(context).prose;
  return body.copyWith(fontSize: prose.size.toDouble(), height: 1.72);
}

class ReadingReportSection extends StatelessWidget {
  const ReadingReportSection({
    super.key,
    required this.report,
    required this.method,
    this.paragraphIndex,
  });

  final ProReport report;
  final ReadingReportMethod method;
  final int? paragraphIndex;

  @override
  Widget build(BuildContext context) {
    final settings = ReadingTextScope.of(context);
    final bodyStyle = readingBodyStyle(context);
    final emphasis = method == ReadingReportMethod.meihua
        ? settings.prose.style(context)
        : settings.proseStyle(context);
    final typography = (
      basis: settings.basis.style(
        context,
        fontSize: settings.basis.size.toDouble(),
      ),
      overview: emphasis.copyWith(fontSize: bodyStyle.fontSize! + 2),
      emphasis: emphasis,
    );
    final current = report;
    return DefaultTextStyle.merge(
      style: bodyStyle,
      textAlign: TextAlign.start,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (current is LegacyProReport && method == ReadingReportMethod.tarot)
            Text(_plainReadingText(current.opening), style: emphasis),
          ...switch (current) {
            ProParagraphReport(:final sections) => [
              for (final (index, paragraph) in sections[method.name]!.indexed)
                if (paragraphIndex == null || paragraphIndex == index)
                  ..._readingParagraph(
                    _plainReadingText(paragraph.text),
                    method: method,
                    typography: typography,
                    hasBasis: paragraph.detail != null,
                  ),
            ],
            ProTextReport(:final sections) => [
              for (final line in sections[method.name]!.split('\n'))
                if (line.trim().isNotEmpty)
                  ..._readingParagraph(
                    _plainReadingText(line.trim()),
                    method: method,
                    typography: typography,
                  ),
            ],
            LegacyProReport(:final sections) => _readingParagraph(
              _plainReadingText(sections[method.name]!.text),
              method: method,
              typography: typography,
            ),
          },
          if (current is LegacyProReport &&
              method == ReadingReportMethod.liuyao)
            Text(_plainReadingText(current.closing), style: emphasis),
        ],
      ),
    );
  }
}

class ReadingReportDetails extends StatelessWidget {
  const ReadingReportDetails({super.key, required this.facts});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final style = body
        .copyWith(height: 1.55)
        .merge(
          ReadingTextScope.of(context).labelStyle(context, body.fontSize ?? 14),
        );
    return Table(
      columnWidths: const {0: IntrinsicColumnWidth()},
      children: [
        for (final (label, value) in facts)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 6),
                child: Text(label, style: style),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(value, style: style),
              ),
            ],
          ),
      ],
    );
  }
}

class GuideFollowUpReply extends StatefulWidget {
  const GuideFollowUpReply({
    super.key,
    required this.followUp,
    required this.evidence,
    this.label,
    this.flat = false,
  });

  final ReadingFollowUp followUp;
  final List<ReadingEvidence> evidence;
  final String? label;
  final bool flat;

  @override
  State<GuideFollowUpReply> createState() => _GuideFollowUpReplyState();
}

class _GuideFollowUpReplyState extends State<GuideFollowUpReply> {
  bool _showSources = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final turn = widget.followUp;
    final sources = [
      for (final item in widget.evidence)
        if (turn.evidenceIds.contains(item.id)) item,
    ];
    final content = SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          const InterpretationNotice(),
          if (widget.label case final label?)
            UiText(label, style: theme.textTheme.labelMedium),
          Semantics(
            header: true,
            child: Text(turn.answer, style: theme.textTheme.titleMedium),
          ),
          if (turn.explanation case final explanation?)
            ReportBody(explanation, chat: true),
          if (turn.nextSteps.isNotEmpty) ...[
            const Divider(height: 1),
            Semantics(
              header: true,
              child: UiText('下一步', style: theme.textTheme.titleSmall),
            ),
            for (final step in turn.nextSteps) Text('• $step'),
          ],
          if (sources.isNotEmpty) ...[
            Semantics(
              expanded: _showSources,
              child: TextButton(
                onPressed: () => setState(() => _showSources = !_showSources),
                child: Text(_showSources ? '收起解读依据' : '查看解读依据'),
              ),
            ),
            if (_showSources) ...[
              const Divider(height: 1),
              for (final source in sources) _EvidenceSource(source: source),
              UiText(
                '说明为 Jovian 整理，参考链接指向原文。',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
    return widget.flat ? content : GuideAssistantMessage(content: content);
  }
}

class _EvidenceSource extends StatelessWidget {
  const _EvidenceSource({required this.source});

  final ReadingEvidence source;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(source.source);
    final hasLink =
        uri != null &&
        uri.scheme == 'https' &&
        uri.port == 443 &&
        !uri.authority.contains('@') &&
        const {'zh.wikisource.org', 'en.wikisource.org'}.contains(uri.host) &&
        uri.path.startsWith('/wiki/');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(source.label, style: Theme.of(context).textTheme.titleSmall),
        Text(source.plain),
        if (hasLink) ...[
          Text(source.source, style: Theme.of(context).textTheme.bodySmall),
          Wrap(
            spacing: 6,
            children: [
              TextButton(
                onPressed: () async {
                  final opened = await openReadingReference(uri);
                  if (!opened && context.mounted) {
                    _linkFeedback(context, '暂时无法打开参考链接。');
                  }
                },
                child: const UiText('打开参考原文'),
              ),
              TextButton(
                onPressed: () async {
                  try {
                    await Clipboard.setData(ClipboardData(text: source.source));
                    if (context.mounted) _linkFeedback(context, '已复制参考链接');
                  } on PlatformException {
                    if (context.mounted) {
                      _linkFeedback(context, '无法复制链接，可以长按网址手动复制。');
                    }
                  }
                },
                child: const Text('复制参考链接'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _linkFeedback(BuildContext context, String message) =>
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
}

String _plainReadingText(String text) =>
    splitProText(text).map((part) => part.text).join();

class _ReportTip extends StatelessWidget {
  const _ReportTip({
    required this.heading,
    required this.tint,
    required this.marker,
    required this.child,
  });

  final String heading;
  final Color tint;
  final Color marker;
  final Text child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final style = DefaultTextStyle.of(context).style.merge(child.style);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: dark ? .18 : .10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: CustomPaint(
          painter: _HeadingMarker(
            TextSpan(text: heading, style: style),
            MediaQuery.textScalerOf(context),
            marker.withValues(alpha: dark ? .38 : .72),
          ),
          child: child,
        ),
      ),
    );
  }
}

// Keep the paragraph selectable as one run. Measure just the title, excluding
// the space and separator, with the same face and scaling as the body.
class _HeadingMarker extends CustomPainter {
  const _HeadingMarker(this.heading, this.scaler, this.color);

  final TextSpan heading;
  final TextScaler scaler;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final text = TextPainter(
      text: heading,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: size.width);
    final paint = Paint()..color = color;
    for (final line in text.computeLineMetrics()) {
      final w = line.width;
      final h = line.height;
      final top = line.baseline - line.ascent;
      final stroke = Path()
        ..moveTo(0, top + h * .55)
        ..quadraticBezierTo(w * .45, top + h * .51, w, top + h * .49)
        ..lineTo(w - 1.5, top + h * .79)
        ..quadraticBezierTo(w * .55, top + h * .77, -1, top + h * .84)
        ..close();
      canvas.drawPath(stroke, paint);
    }
    text.dispose();
  }

  @override
  bool shouldRepaint(_HeadingMarker old) =>
      heading != old.heading || scaler != old.scaler || color != old.color;
}

List<Widget> _readingParagraph(
  String plain, {
  required ReadingReportMethod method,
  required _ReadingStyles typography,
  bool hasBasis = false,
}) {
  final action = _actionHeading.firstMatch(plain);
  final actionStart = action == null
      ? plain.length
      : action.end - '行动建议'.length;
  final summary = plain.substring(0, actionStart).trimRight();
  final overview = _overviewHeading.firstMatch(summary);
  final firstStop = _sentenceEnd.firstMatch(summary);
  final opening = summary.substring(0, firstStop?.start);
  final hasOpening =
      _basisHeading.hasMatch(summary) ||
      (hasBasis && firstStop != null && firstStop.end < summary.length);
  final inlineTerm =
      method == ReadingReportMethod.meihua &&
      !opening.contains('·') &&
      _inlineMeihuaTerm(opening);
  final basisEnd = hasOpening && !inlineTerm
      ? firstStop?.end ?? summary.length
      : 0;
  return [
    if (overview != null)
      _ReportTip(
        heading: overview[1]!,
        tint: const Color(0xff8a80d8),
        marker: const Color(0xffffdf63),
        child: Text(
          overview[0]! +
              _plainOverview(summary.substring(overview.end), method),
          style: typography.overview,
        ),
      )
    else if (summary.isNotEmpty)
      Text.rich(
        TextSpan(
          children: [
            if (basisEnd > 0)
              TextSpan(
                text: summary.substring(0, basisEnd),
                style: typography.basis,
              ),
            ..._emphasizedSpans(summary, basisEnd, method, typography),
          ],
        ),
      ),
    if (action != null)
      _ReportTip(
        heading: '行动建议',
        tint: const Color(0xff439f92),
        marker: const Color(0xffffa590),
        child: Text(plain.substring(actionStart), style: typography.overview),
      ),
  ];
}

List<TextSpan> _emphasizedSpans(
  String text,
  int start,
  ReadingReportMethod method,
  _ReadingStyles typography,
) {
  if (start == text.length) return const [];
  final styles = List<TextStyle>.filled(text.length, typography.emphasis);
  final references = switch (method) {
    ReadingReportMethod.liuyao => _liuyaoBasis(text, start),
    ReadingReportMethod.meihua => _meihuaBasis(text, start),
    ReadingReportMethod.tarot => const <TextRange>[],
  };
  for (final range in references) {
    styles.fillRange(range.start, range.end, typography.basis);
  }

  final spans = <TextSpan>[];
  var cursor = start;
  for (var i = start + 1; i <= text.length; i++) {
    if (i < text.length && styles[i] == styles[cursor]) continue;
    spans.add(TextSpan(text: text.substring(cursor, i), style: styles[cursor]));
    cursor = i;
  }
  return spans;
}
