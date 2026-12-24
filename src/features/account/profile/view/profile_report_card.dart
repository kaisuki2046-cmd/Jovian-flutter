import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../ui/glyph_style.dart';
import '../../../../ui/interface_language.dart';
import '../../../../ui/jovian_icon.dart';
import '../../auth/control/account_controller.dart';
import '../../auth/model/session.dart';
import '../../history/control/personal_report_loader.dart';
import '../../history/model/personal_report_data.dart';
import '../../history/view/personal_report_page.dart';

class ProfileReportCard extends StatefulWidget {
  const ProfileReportCard({
    super.key,
    required this.account,
    required this.owner,
    required this.onTap,
  });

  final AccountController account;
  final AccountSession owner;
  final VoidCallback onTap;

  @override
  State<ProfileReportCard> createState() => _ProfileReportCardState();
}

class _ProfileReportCardState extends State<ProfileReportCard> {
  final _closed = Completer<void>();
  late final _reading = loadPersonalReport(
    widget.account,
    widget.owner,
    _closed.future,
  );

  @override
  void dispose() {
    _closed.complete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final titleInk = dark
        ? theme.colorScheme.onSurface
        : const Color(0xff263d55);
    final muted = dark ? const Color(0xffbfccdb) : const Color(0xff456079);
    final chinese = context.uiLanguage == InterfaceLanguage.chinese;
    final visible =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = MediaQuery.sizeOf(context).height;
        final small = constraints.maxWidth < 318 || height < 780;
        final artSize = (constraints.maxWidth * .35).clamp(
          72.0,
          height < 680 ? 89.0 : (small ? 99.0 : 121.0),
        );
        return CustomPaint(
          painter: _NotebookPaper(dark, artSize),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(13),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  small ? 17 : 24,
                  small ? 10 : 8,
                  small ? 7 : 14,
                  small ? 10 : 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Stack(
                                  children: [
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Transform.rotate(
                                        angle: -.032,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: const Color(0x87ffcd6d),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const SizedBox(height: 6),
                                        ),
                                      ),
                                    ),
                                    UiText(
                                      '我的报告',
                                      style: TextStyle(
                                        color: titleInk,
                                        fontFamily: chinese
                                            ? 'JovianJournal'
                                            : null,
                                        fontWeight: chinese
                                            ? FontWeight.normal
                                            : FontWeight.w600,
                                        fontSize: chinese
                                            ? (small ? 25 : 28)
                                            : 22,
                                        height: 1.32,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 4),
                                JovianIcon(
                                  Icons.chevron_right,
                                  size: 20,
                                  color: muted,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          FutureBuilder<PersonalReportData?>(
                            future: visible ? _reading : null,
                            builder: (context, snapshot) {
                              final report = snapshot.data;
                              final headline = report == null
                                  ? ''
                                  : personalReportHeadline(context, report);
                              return Text(
                                headline.isEmpty
                                    ? context.uiLabel('点击查看详细')
                                    : headline,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: small ? 12.5 : 13.5,
                                  height: 1.32,
                                  color: muted,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Transform.rotate(
                      angle: .09,
                      child: Image.asset(
                        'src/ui/assets/login-assistant-four-feet.png',
                        width: artSize,
                        height: artSize,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NotebookPaper extends CustomPainter {
  const _NotebookPaper(this.dark, this.artSize);
  final bool dark;
  final double artSize;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    const corner = Radius.circular(13);
    final sheet = RRect.fromRectAndRadius(bounds, corner);
    canvas.drawShadow(
      Path()..addRRect(sheet),
      const Color(0x5555668b),
      4,
      true,
    );
    for (final side in [-1, 1]) {
      canvas.save();
      canvas.translate(bounds.center.dx, bounds.center.dy);
      canvas.rotate(side * .04);
      canvas.translate(-bounds.center.dx, -bounds.center.dy);
      final backing = side == 1
          ? (dark ? const Color(0xff4d446e) : const Color(0xffdbcefb))
          : (dark ? const Color(0xff693f58) : const Color(0xfff9d3e1));
      canvas.drawRRect(sheet.deflate(3), Paint()..color = backing);
      canvas.restore();
    }
    canvas.save();
    canvas.clipRRect(sheet);
    canvas.drawColor(
      dark ? const Color(0xff2c3d48) : const Color(0xffe3f3ff),
      BlendMode.srcOver,
    );
    final grid = Paint()
      ..color = dark ? const Color(0x11ffffff) : const Color(0x246296bb)
      ..strokeWidth = .6;
    for (double x = 9; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 7; y < size.height; y += 16) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (final star in [
      jovianGlyphSpark(size.width - artSize - 8, size.height * .32, 7),
      jovianGlyphSpark(size.width - 18, size.height * .68, 5),
    ]) {
      canvas.drawPath(star, Paint()..color = const Color(0xfffdcf68));
      canvas.drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xff55453c),
      );
    }
    canvas.restore();
    canvas.save();
    canvas.translate(54, 1);
    canvas.rotate(-.064);
    canvas.drawRect(
      const Rect.fromLTWH(-30, -7.5, 60, 15),
      Paint()..color = dark ? const Color(0xaa997a4a) : const Color(0xd1ffe2a7),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NotebookPaper oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.artSize != artSize;
}
