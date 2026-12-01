import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

const wechatSignInGreen = Color(0xff00864a);

enum SignInMark { wechat, qq, phone }

class WelcomeBrand extends StatelessWidget {
  const WelcomeBrand({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        top: compact ? 16 : 40,
        bottom: compact ? 16 : 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 7,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              size: const Size(104, 76),
              painter: _WelcomeOrbitPainter(
                accent: colors.primary,
                muted: colors.onSurfaceVariant,
                tint: colors.primaryContainer,
              ),
            ),
          ),
          Semantics(
            header: true,
            child: UiText(
              '木星环',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          UiText(
            '在这里，慢慢认识自己',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class SignInMarkIcon extends StatelessWidget {
  const SignInMarkIcon(this.mark, {super.key, this.size = 23, this.color});

  final SignInMark mark;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SignInMarkPainter(
        mark,
        color ??
            IconTheme.of(context).color ??
            Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class SignInMethodTile extends StatelessWidget {
  const SignInMethodTile({
    super.key,
    required this.mark,
    required this.label,
    this.onTap,
  });

  final SignInMark mark;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListTile(
      enabled: onTap != null,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Column(
        spacing: 7,
        children: [
          Opacity(
            opacity: onTap == null ? .58 : 1,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainerLow,
                border: Border.all(color: colors.outlineVariant),
              ),
              alignment: Alignment.center,
              child: SignInMarkIcon(
                mark,
                size: 29,
                color: mark == SignInMark.wechat
                    ? theme.brightness == Brightness.dark
                          ? const Color(0xff60d496)
                          : wechatSignInGreen
                    : colors.onSurface,
              ),
            ),
          ),
          UiText(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: onTap == null ? theme.disabledColor : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeOrbitPainter extends CustomPainter {
  const _WelcomeOrbitPainter({
    required this.accent,
    required this.muted,
    required this.tint,
  });

  final Color accent;
  final Color muted;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 104, size.height / 76);
    final line = Paint()
      ..color = muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    // Draw the rear ellipse first, then the planet and the visible front arc.
    canvas.save();
    canvas.translate(52, 40);
    canvas.rotate(-22 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 90, height: 34),
      line,
    );
    canvas.restore();
    canvas.drawCircle(const Offset(52, 39), 24, Paint()..color = tint);
    canvas.drawCircle(const Offset(52, 39), 24, line..color = accent);

    final bands = Path()
      ..moveTo(30, 32)
      ..relativeCubicTo(9, 2, 19, 3, 32, -3)
      ..relativeLineTo(8, -5)
      ..moveTo(29, 41)
      ..relativeCubicTo(12, 3, 28, 1, 45, -9)
      ..moveTo(32, 50)
      ..relativeCubicTo(14, 2, 30, -2, 43, -10)
      ..moveTo(40, 59)
      ..relativeCubicTo(9, 1, 18, -2, 27, -7);
    canvas.drawPath(bands, line..color = muted);
    final front = Path()
      ..moveTo(11, 52)
      ..relativeCubicTo(1.8, 9.2, 21.5, 11.5, 46.4, 1.7)
      ..cubicTo(78, 45.5, 90.2, 32.6, 92.2, 24);
    canvas.drawPath(
      front,
      line
        ..color = accent
        ..strokeWidth = 1.7,
    );
    line.strokeWidth = 1.4;
    canvas.drawLine(const Offset(83, 10), const Offset(83, 20), line);
    canvas.drawLine(const Offset(78, 15), const Offset(88, 15), line);
    canvas.drawCircle(const Offset(21, 21), 1.5, Paint()..color = muted);
  }

  @override
  bool shouldRepaint(_WelcomeOrbitPainter old) =>
      old.accent != accent || old.muted != muted || old.tint != tint;
}

class _SignInMarkPainter extends CustomPainter {
  const _SignInMarkPainter(this.mark, this.color);

  final SignInMark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // These paths follow the original marks in the RN login's 24-point icon grid.
    canvas.scale(size.width / 24, size.height / 24);
    switch (mark) {
      case SignInMark.wechat:
        _paintWeChat(canvas);
      case SignInMark.qq:
        _paintQQ(canvas);
      case SignInMark.phone:
        _paintPhone(canvas);
    }
  }

  void _paintWeChat(Canvas canvas) {
    final back = Path()
      ..moveTo(10, 3)
      ..cubicTo(5.55, 3, 2, 5.72, 2, 9.08)
      ..cubicTo(2, 10.82, 2.94, 12.38, 4.45, 13.5)
      ..relativeLineTo(-.65, 2.12)
      ..relativeLineTo(2.74, -1.26)
      ..cubicTo(7.65, 14.8, 8.82, 15.02, 10, 15.02)
      ..cubicTo(14.46, 15.02, 18, 12.31, 18, 9.08)
      ..cubicTo(18, 5.72, 14.46, 3, 10, 3)
      ..close();
    final front = Path()
      ..moveTo(16.4, 9.76)
      ..relativeCubicTo(-3.62, 0, -6.56, 2.3, -6.56, 5.14)
      ..relativeCubicTo(0, 2.83, 2.94, 5.14, 6.56, 5.14)
      ..relativeCubicTo(.9, 0, 1.77, -.14, 2.56, -.41)
      ..relativeLineTo(2.23, 1.06)
      ..relativeLineTo(-.5, -1.78)
      ..relativeCubicTo(1.4, -.95, 2.27, -2.4, 2.27, -4.01)
      ..relativeCubicTo(0, -2.84, -2.94, -5.14, -6.56, -5.14)
      ..close();

    // Clear the eyes and the gap between bubbles without baking in a background.
    final fill = Paint()..color = color;
    final cut = Paint()..blendMode = BlendMode.clear;
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
    canvas.drawPath(back, fill);
    canvas.drawCircle(const Offset(7.25, 8), 1, cut);
    canvas.drawCircle(const Offset(12.75, 8), 1, cut);
    canvas.drawPath(
      front,
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(front, fill);
    canvas.drawCircle(const Offset(14.3, 14.27), .85, cut);
    canvas.drawCircle(const Offset(18.65, 14.27), .85, cut);
    canvas.restore();
  }

  void _paintQQ(Canvas canvas) {
    const dark = Color(0xff181717);
    const white = Color(0xffffffff);
    const gold = Color(0xfff2a727);
    final fill = Paint();
    void oval(double x, double y, double rx, double ry, Color color) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
        fill..color = color,
      );
    }

    oval(7.9, 21.45, 3.35, 1.23, gold);
    oval(16.1, 21.45, 3.35, 1.23, gold);
    final silhouette = Path()
      ..moveTo(12, 1.2)
      ..relativeCubicTo(-3.95, 0, -6.55, 3.15, -6.55, 7.01)
      ..relativeCubicTo(0, 1.2, -.54, 2.4, -1.41, 3.96)
      ..relativeCubicTo(-1.26, 2.2, -1.9, 4.7, -1.26, 5.02)
      ..relativeCubicTo(.58, .29, 1.6, -.72, 2.4, -1.7)
      ..relativeCubicTo(.77, 3.42, 3.3, 6.39, 6.82, 6.39)
      ..relativeCubicTo(3.53, 0, 6.06, -2.97, 6.83, -6.39)
      ..relativeCubicTo(.8, .98, 1.83, 2, 2.4, 1.7)
      ..relativeCubicTo(.65, -.32, .01, -2.82, -1.25, -5.02)
      ..relativeCubicTo(-.88, -1.56, -1.42, -2.75, -1.42, -3.96)
      ..relativeCubicTo(0, -3.86, -2.61, -7, -6.56, -7)
      ..close();
    canvas.drawPath(silhouette, fill..color = dark);
    oval(12, 15.48, 5.27, 5.9, white);
    oval(9.7, 6.38, 1.65, 2.06, white);
    oval(14.3, 6.38, 1.65, 2.06, white);
    oval(10.14, 6.58, .62, .93, dark);
    final wink = Path()
      ..moveTo(13.58, 6.79)
      ..relativeQuadraticBezierTo(.67, -1.03, 1.35, -.13);
    canvas.drawPath(
      wink,
      Paint()
        ..color = dark
        ..style = PaintingStyle.stroke
        ..strokeWidth = .68
        ..strokeCap = StrokeCap.round,
    );
    final beak = Path()
      ..moveTo(8.5, 9.07)
      ..relativeCubicTo(1.01, -1.17, 6.06, -1.17, 7.02, 0)
      ..relativeCubicTo(-1.36, .98, -2.22, 1.4, -3.51, 1.4)
      ..relativeCubicTo(-1.3, 0, -2.29, -.42, -3.51, -1.4)
      ..close();
    canvas.drawPath(beak, fill..color = const Color(0xfff5ad27));
    final scarf = Path()
      ..moveTo(5.02, 10.26)
      ..relativeCubicTo(3.41, 1.3, 10.46, 1.48, 13.98, 0)
      ..relativeLineTo(.22, 2.8)
      ..relativeCubicTo(-2.4, 1.02, -4.38, 1.19, -7.68, 1.19)
      ..relativeLineTo(-.5, 3.5)
      ..relativeLineTo(-3.43, -.57)
      ..relativeLineTo(.69, -3.43)
      ..relativeCubicTo(-1.31, -.24, -2.35, -.49, -3.64, -.94)
      ..close();
    canvas.drawPath(scarf, fill..color = const Color(0xffdd263c));
  }

  void _paintPhone(Canvas canvas) {
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.15;
    final frame = RRect.fromLTRBR(
      6.1,
      2.5,
      17.9,
      21.5,
      const Radius.circular(2.6),
    );
    canvas.drawRRect(frame, outline);
    canvas.drawLine(
      const Offset(7, 17.7),
      const Offset(17, 17.7),
      outline..strokeWidth = 1.9,
    );
    canvas.drawCircle(const Offset(12, 19.77), .63, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SignInMarkPainter old) =>
      old.mark != mark || old.color != color;
}
