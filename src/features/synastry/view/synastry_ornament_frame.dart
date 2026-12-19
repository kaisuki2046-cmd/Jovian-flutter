import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_light.dart';
import 'synastry_vines.dart';

/// Decorative layer between the animated background and the pair controls.
class SynastryOrnamentFrame extends StatefulWidget {
  const SynastryOrnamentFrame({
    super.key,
    required this.merge,
    this.relationship,
    this.light = const AlwaysStoppedAnimation(0.0),
  });

  final Animation<double> merge;
  final Animation<double> light;
  final SynastryRelationship? relationship;

  static const asset = 'src/features/synastry/assets/synastry-ornament-v3.png';
  // Keep layout and control insets independent of the texture resolution.
  static const artwork = Rect.fromLTWH(0, 0, 425, 862);
  // Clear the inner edge of the leaf canopy, including on short phones.
  static double topInset(Size frame) => (frame.height * 103 / artwork.height)
      .clamp(frame.width * 87 / artwork.width, double.infinity);
  // Leave space for the three tips above the bottom crest.
  static double bottomInset(Size frame) =>
      frame.width * 117 / artwork.width + 5;

  @override
  State<SynastryOrnamentFrame> createState() => _SynastryOrnamentFrameState();
}

class _SynastryOrnamentFrameState extends State<SynastryOrnamentFrame> {
  final _stream = const ExactAssetImage(
    SynastryOrnamentFrame.asset,
  ).resolve(ImageConfiguration.empty);
  late final _listener = ImageStreamListener((info, _) {
    _frame?.dispose();
    setState(() => _frame = info);
  });
  ImageInfo? _frame;

  @override
  void initState() {
    super.initState();
    _stream.addListener(_listener);
  }

  @override
  void dispose() {
    _stream.removeListener(_listener);
    _frame?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (ink, glow) = synastryConnectionColors(theme, widget.relationship);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: widget.merge,
        builder: (context, _) {
          final progress = widget.merge.value;
          final ornament = CustomPaint(
            key: const ValueKey('synastry-ornament-frame'),
            painter: _OrnamentPainter(
              _frame?.image,
              theme.brightness,
              progress,
              ink,
              glow,
              widget.relationship != null,
              widget.light,
            ),
          );
          if (progress == 0) return ornament;
          // Opposing washes meet as the vines reach the middle, then return
          // to the crests. A narrow warm core lights the etched edges.
          final phase = math.sin(progress * math.pi);
          final reach = .57 - .31 * phase;
          final warm = Color.lerp(glow, const Color(0xffffe29b), .65)!;
          final clear = warm.withValues(alpha: 0);
          final wash = warm.withValues(alpha: .45 * phase);
          final hot = const Color(0xfffffadf).withValues(alpha: .65 * phase);
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => RadialGradient(
              radius: bounds.longestSide / bounds.shortestSide,
              colors: [clear, wash, hot, wash, clear],
              stops: [
                reach - .13,
                reach - .04,
                reach,
                reach + .04,
                reach + .13,
              ],
            ).createShader(bounds),
            child: ornament,
          );
        },
      ),
    );
  }
}

class _OrnamentPainter extends CustomPainter {
  _OrnamentPainter(
    this.image,
    this.brightness,
    this.progress,
    this.ink,
    this.glow,
    this.selected,
    this.light,
  ) : super(repaint: light);

  final Animation<double> light;

  final ui.Image? image;
  final Brightness brightness;
  final double progress;
  final Color ink;
  final Color glow;
  final bool selected;

  // Ink bounds in the 887 x 1774 PNG, including the crown tip.
  static const _ink = Rect.fromLTRB(25, 16, 862, 1742);

  // Keep the antialiased edges of the artwork and discard its black backing.
  // dart format off
  static const _silhouette = ColorFilter.matrix(<double>[
    0, 0, 0, 0, 255,
    0, 0, 0, 0, 255,
    0, 0, 0, 0, 255,
    1.4, 0, 0, 0, -60,
  ]);
  // dart format on

  @override
  void paint(Canvas canvas, Size size) {
    final art = image;
    if (art == null || size.isEmpty) return;
    final bounds = Offset.zero & size;
    final strength = selected ? 1.0 : .36;
    final opacity = strength + (1 - strength) * progress;
    final tips = <(Offset, double)>[];
    final time = light.value;
    final profile = _FrameProfile(size);
    // A hairline of compressed colour peeks out below the foil stamp.
    if (selected) {
      canvas.save();
      canvas.translate(.46, .76);
      _paintFrame(
        canvas,
        profile,
        art,
        emboss: Color.lerp(
          ink,
          const Color(0xffaa713b),
          .58,
        )!.withValues(alpha: .37),
      );
      canvas.restore();
    }
    canvas.saveLayer(
      bounds,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
    _paintFrame(canvas, profile, art);
    if (progress > 0) {
      paintSynastryVines(
        canvas,
        size,
        progress,
        brightness,
        onTip: (point, strength) => tips.add((point, strength)),
      );
    }
    paintSynastryLight(
      canvas,
      bounds,
      ink,
      glow,
      selected: selected,
      time: time,
      merge: progress,
    );
    if (selected) {
      // Narrow, continuous bevels around the foil lip, including all four arcs.
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..blendMode = BlendMode.srcATop
        ..strokeWidth = profile.width * .26;
      canvas.drawPath(
        profile.outline(-profile.width * .34),
        edge..color = const Color(0xdffff9d9),
      );
      canvas.drawPath(
        profile.outline(profile.width * .34),
        edge..color = const Color(0x62c58840),
      );
    }
    canvas.restore();
    if (selected) {
      final radius = size.width * .105;
      paintSynastrySun(
        canvas,
        Offset(size.width / 2, size.height - radius * _crestScale),
        radius * .84 * _crestScale,
        glow,
        time + .14,
      );
      paintSynastrySun(
        canvas,
        Offset(size.width / 2, radius * .91),
        radius * .52,
        glow,
        time + .32,
        rays: false,
      );
    }
    if (progress == 0) return;
    for (final (point, strength) in tips) {
      _paintGlint(canvas, point, strength);
    }
  }

  void _paintGlint(Canvas canvas, Offset point, double strength) {
    if (strength <= .01) return;
    final warm = Color.lerp(glow, const Color(0xffffcb60), .48)!;
    final reach = 23 * strength;
    final area = Rect.fromCircle(center: point, radius: reach);
    canvas.drawCircle(
      point,
      reach,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xfffff5b8),
            warm.withValues(alpha: .88 * strength),
            glow.withValues(alpha: .32 * strength),
            glow.withValues(alpha: 0),
          ],
          stops: const [0, .19, .52, 1],
        ).createShader(area),
    );
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.rotate(progress * math.pi);
    paintSynastryStar(canvas, Offset.zero, 13 * strength, warm);
    paintSynastryStar(
      canvas,
      Offset.zero,
      10.8 * strength,
      const Color(0xfffff2b0),
    );
    canvas.rotate(math.pi / 4);
    paintSynastryStar(canvas, Offset.zero, 7.6 * strength, Colors.white);
    canvas.drawCircle(
      Offset.zero,
      2.4 * strength,
      Paint()..color = Colors.white,
    );
    canvas.restore();
  }

  static const _crestScale = .79;

  void _paintFrame(
    Canvas canvas,
    _FrameProfile profile,
    ui.Image art, {
    Color? emboss,
  }) {
    final color = emboss ?? Colors.white;
    final size = profile.size;
    final frame = Rect.fromLTWH(0, 0, size.width, profile.artHeight);
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Colors.white.withValues(alpha: color.a)
      ..colorFilter = emboss == null
          ? _silhouette
          : ColorFilter.matrix([
              0,
              0,
              0,
              0,
              color.r * 255,
              0,
              0,
              0,
              0,
              color.g * 255,
              0,
              0,
              0,
              0,
              color.b * 255,
              1.4,
              0,
              0,
              0,
              -60,
            ]);
    // Keep the canopy, crest, fine side stems and crown tip. The old straight
    // rails are baked into the same image and must be masked out completely.
    canvas.save();
    canvas.clipPath(profile.cutout);
    final middle = profile.height / 2;
    void drawHalf(double y, double offset) {
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(0, y, size.width, middle),
        doAntiAlias: false,
      );
      // Keep the lower ornament clear of the invitation and the dock.
      if (y == middle) {
        canvas.translate(0, profile.height * (1 - _crestScale));
        canvas.scale(1, _crestScale);
      }
      canvas.drawImageRect(art, _ink, frame.translate(0, offset), paint);
      canvas.restore();
    }

    drawHalf(0, 0);
    drawHalf(middle, profile.height - profile.artHeight);
    canvas.restore();
    canvas.drawPath(
      profile.outline(0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = profile.width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_OrnamentPainter old) =>
      old.image != image ||
      old.light != light ||
      old.ink != ink ||
      old.glow != glow ||
      old.selected != selected ||
      old.brightness != brightness ||
      old.progress != progress;
}

/// Layout in source-mask units. Preserve the break in the top rail for the
/// centre finial. A single stroked contour keeps its thickness at each bend.
class _FrameProfile {
  _FrameProfile(this.size);

  final Size size;
  late final artHeight =
      size.width / SynastryOrnamentFrame.artwork.size.aspectRatio;
  double get height => size.height;
  late final sx = size.width / _OrnamentPainter._ink.width;
  late final sy = artHeight / _OrnamentPainter._ink.height;
  late final width = 8 * sx;
  late final radius = size.width * .066;
  late final cutout = Path()
    ..fillType = PathFillType.nonZero
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(10 * sx, 24 * sy, size.width - 10 * sx, height - 9 * sy),
        Radius.circular(radius - width),
      ),
    )
    ..addRect(
      Rect.fromLTRB(
        size.width / 2 - 16 * sx,
        0,
        size.width / 2 + 16 * sx,
        26 * sy,
      ),
    );

  Path outline(double inset) {
    final left = width / 2 + inset;
    final right = size.width - left;
    final top = 17.5 * sy + inset;
    final bottom = height - left;
    final mid = size.width / 2;
    final r = radius - inset;
    final arc = Radius.circular(r);
    return Path()
      ..moveTo(mid + 22 * sx, top)
      ..lineTo(right - r, top)
      ..arcToPoint(Offset(right, top + r), radius: arc)
      ..lineTo(right, bottom - r)
      ..arcToPoint(Offset(right - r, bottom), radius: arc)
      ..lineTo(left + r, bottom)
      ..arcToPoint(Offset(left, bottom - r), radius: arc)
      ..lineTo(left, top + r)
      ..arcToPoint(Offset(left + r, top), radius: arc)
      ..lineTo(mid - 22 * sx, top);
  }
}
