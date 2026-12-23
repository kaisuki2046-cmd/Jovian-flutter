import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart' show sha256;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';

enum NotebookStyle {
  mistBlue.solid('雾蓝', Color(0xffc3d9ef), Color(0xff89a9ca), Color(0xff293f59)),
  sage.solid('鼠尾草绿', Color(0xffc7ddd1), Color(0xff8bab9a), Color(0xff29463c)),
  oat.solid('燕麦色', Color(0xfff1e3cd), Color(0xffc9ac87), Color(0xff594332)),
  rose.solid('藕粉', Color(0xffebccd0), Color(0xffc3929e), Color(0xff59353f)),
  lilac.solid('雾紫', Color(0xffd9d3ec), Color(0xffa499c5), Color(0xff413b60)),
  midnight.solid(
    '墨蓝色',
    Color(0xff334964),
    Color(0xff1c2d44),
    Color(0xfffff4dd),
  ),
  plaid('蓝白格纹', Color(0xff465675), Color(0xff293653)),
  stripe('海军条纹', Color(0xff24243a), Color(0xff191823)),
  dots('深海波点', Color(0xff183445), Color(0xff0b2432)),
  stars('水彩星空', Color(0xff3d568e), Color(0xff201e31)),
  tartan('复古红格', Color(0xffb42c33), Color(0xff304638));

  const NotebookStyle(this.label, this.color, this.spine)
    : ink = const Color(0xff252436),
      isSolid = false;

  const NotebookStyle.solid(this.label, this.color, this.spine, this.ink)
    : isSolid = true;

  // A permanent draw per record, independent of list order, device and theme.
  // Keep this palette stable even if the picker gains or reorders styles.
  static NotebookStyle defaultFor(String recordId) {
    const palette = [mistBlue, sage, oat, rose, lilac, midnight];
    final bytes = sha256.convert(utf8.encode(recordId)).bytes;
    return palette[(bytes[0] * 256 + bytes[1]) % palette.length];
  }

  final String label;
  final Color color;
  final Color spine;
  final Color ink;
  final bool isSolid;
}

Future<NotebookStyle?> selectNotebookStyle(
  BuildContext context,
  NotebookStyle? selected, {
  required NotebookStyle defaultStyle,
}) => showModalBottomSheet<NotebookStyle>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UiText(
                '封面样式',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final solid in [true, false]) ...[
                SizedBox(height: solid ? 12 : 20),
                UiText(
                  solid ? '纯色' : '花纹',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, bounds) => Wrap(
                    runSpacing: 12,
                    children: [
                      for (final style in NotebookStyle.values)
                        if (style.isSolid == solid)
                          SizedBox(
                            width: bounds.maxWidth / 3,
                            child: _CoverChoice(
                              style: style,
                              selected: selected == style,
                              isDefault: defaultStyle == style,
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  ),
);

class _CoverChoice extends StatelessWidget {
  const _CoverChoice({
    required this.style,
    required this.selected,
    required this.isDefault,
  });

  final NotebookStyle style;
  final bool selected;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.pop(context, style),
        child: Column(
          children: [
            SizedBox(
              width: 63,
              height: 84,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: NotebookBinding(style)),
                  if (!style.isSolid)
                    const Align(
                      alignment: Alignment(.08, .56),
                      child: SizedBox(
                        width: 38,
                        height: 20,
                        child: BookLabel(
                          child: Center(
                            child: JovianIcon(
                              Icons.stars_outlined,
                              color: Color(0xff38323a),
                              size: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (selected)
                    const Positioned(
                      right: 4,
                      top: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: Color(0xff395784),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                UiText(
                  style.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium,
                ),
                if (isDefault)
                  UiText(
                    '默认',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BookLabel extends StatelessWidget {
  const BookLabel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xfffffbef),
      borderRadius: BorderRadius.circular(5),
      boxShadow: const [
        BoxShadow(
          color: Color(0x38000000),
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ],
    ),
    padding: const EdgeInsets.all(2),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(width: 1, color: const Color(0xff393646)),
      ),
      child: child,
    ),
  );
}

class NotebookBinding extends CustomPainter {
  const NotebookBinding(this.style);
  final NotebookStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    const rounding = BorderRadius.horizontal(
      left: Radius.circular(4),
      right: Radius.circular(8),
    );
    final rect = (Offset.zero & size).deflate(.5);
    final shell = rounding.toRRect(rect);
    canvas.drawShadow(
      Path()..addRRect(shell),
      const Color(0x75221d28),
      4,
      true,
    );
    canvas.drawRRect(shell, Paint()..color = style.spine);
    canvas.drawRRect(
      rounding.toRRect(Rect.fromLTRB(3, 3, rect.right - 1, rect.bottom - 1)),
      Paint()..color = const Color(0xfff4ead6),
    );
    final face = rounding.toRRect(
      Rect.fromLTRB(.5, .5, rect.right, rect.bottom - 4),
    );
    canvas.save();
    canvas.clipRRect(face);
    canvas.scale(size.width / 160, size.height / 212);
    final paint = Paint();
    void band(double x, double width, Color color, {bool horizontal = false}) {
      canvas.drawRect(
        horizontal
            ? Rect.fromLTWH(0, x, 160, width)
            : Rect.fromLTWH(x, 0, width, 212),
        paint..color = color,
      );
    }

    band(0, 160, style.color);
    const cream = Color(0xfff6f0df);
    switch (style) {
      case NotebookStyle.plaid:
        for (final horizontal in [false, true]) {
          for (double i = horizontal ? 15 : 20; i < 212; i += 51) {
            for (final offset in [-5, -1, 4, 9, 14, 18]) {
              band(
                i + offset,
                offset == 4 || offset == 9 ? 3 : 1.5,
                const Color(0xa8fff4d9),
                horizontal: horizontal,
              );
            }
          }
        }
      case NotebookStyle.stripe:
        for (double i = 14; i < 160; i += 29) {
          band(i, 14, cream);
        }
      case NotebookStyle.dots:
        for (int row = 0; row < 26; row++) {
          for (double x = row.isEven ? 4 : 12; x < 160; x += 16) {
            canvas.drawCircle(
              Offset(x, 5 + row * 8),
              1.55,
              paint..color = const Color(0xffd5e7ee),
            );
          }
        }
      case NotebookStyle.stars:
        final random = math.Random(83);
        const washes = [
          Color(0x90324374),
          Color(0x908ab5da),
          Color(0xa019265a),
        ];
        for (int i = 0; i < 64; i++) {
          final center = Offset(
            random.nextDouble() * 160,
            random.nextDouble() * 212,
          );
          final circle = Rect.fromCircle(
            center: center,
            radius: 10 + random.nextDouble() * 32,
          );
          canvas.drawOval(
            circle,
            Paint()
              ..shader = RadialGradient(
                colors: [washes[i % 3], washes[i % 3].withAlpha(0)],
              ).createShader(circle),
          );
        }
        for (int row = 0; row < 6; row++) {
          for (double x = row.isEven ? 25 : 51; x < 178; x += 65) {
            final star = Path();
            final tilt = random.nextDouble() * 1.5;
            for (int i = 0; i < 10; i++) {
              final angle = tilt + i * math.pi / 5;
              final radius = i.isEven ? 16.0 : 7.7;
              final p =
                  Offset(x, 17 + row * 38) +
                  Offset.fromDirection(angle, radius);
              if (i == 0) {
                star.moveTo(p.dx, p.dy);
              } else {
                star.lineTo(p.dx, p.dy);
              }
            }
            canvas.drawPath(star..close(), paint..color = cream);
          }
        }
      case NotebookStyle.tartan:
        for (final horizontal in [false, true]) {
          for (double i = horizontal ? 8 : 31; i < 212; i += 57) {
            band(i, 39, const Color(0xbff8eed7), horizontal: horizontal);
            band(i + 15, 9, const Color(0xad25443b), horizontal: horizontal);
            band(i - 11, 3, const Color(0x93264036), horizontal: horizontal);
            for (final offset in [-3, 40]) {
              band(
                i + offset,
                1.5,
                const Color(0xc7fff8ed),
                horizontal: horizontal,
              );
            }
          }
        }
      default:
        // Keep the cover matte. Only the rounded spine and its fold catch light.
        const hinge = Rect.fromLTWH(0, 0, 16, 212);
        canvas.drawRect(
          hinge,
          Paint()
            ..shader = LinearGradient(
              colors: [
                style.spine,
                Color.lerp(style.color, Colors.white, .18)!,
                style.color,
                style.spine,
                Color.lerp(style.color, Colors.white, .28)!,
                style.color,
              ],
              stops: const [0, .24, .59, .74, .84, 1],
            ).createShader(hinge),
        );
        canvas.restore();
        return;
    }
    // Fine threads run through the fabric but stop at the cloth spine.
    if (style != NotebookStyle.stars) {
      for (double i = 0; i < 212; i += 2) {
        band(i, .7, const Color(0x22ffffff));
        band(i, .7, const Color(0x1f130e23), horizontal: true);
      }
    }
    band(0, 12, style.spine);
    band(11, 1, const Color(0x52ffffff));
    band(12, 2, const Color(0x25000000));
    canvas.restore();
  }

  @override
  bool shouldRepaint(NotebookBinding oldDelegate) => oldDelegate.style != style;
}
