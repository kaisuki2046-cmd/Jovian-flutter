import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_light.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;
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
  // Both bands are painted at the artwork's width scale. Use the side
  // arches as the visual bounds, ignoring the taller central finial.
  static Rect pairArea(Rect frame) {
    final unit = frame.width / artwork.width;
    return EdgeInsets.only(
      top: 103 * unit,
      bottom: 84 * unit,
    ).deflateRect(frame);
  }

  @override
  State<SynastryOrnamentFrame> createState() => _SynastryOrnamentFrameState();
}

class _SynastryOrnamentFrameState extends State<SynastryOrnamentFrame>
    with SingleTickerProviderStateMixin {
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

  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
    value: 1,
  );
  late var _wash = _FrameWash(widget.relationship);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (synastryReduceMotion(context)) _reveal.value = 1;
  }

  @override
  void didUpdateWidget(SynastryOrnamentFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.relationship == widget.relationship) return;
    // Retain the partially coloured frame when a drag crosses another option.
    _wash = _FrameWash(widget.relationship, _wash.at(_reveal.value));
    if (synastryReduceMotion(context)) {
      _reveal.value = 1;
    } else {
      _reveal.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    _stream.removeListener(_listener);
    _frame?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      key: const ValueKey('synastry-ornament-frame'),
      painter: _OrnamentPainter(
        _frame?.image,
        Theme.of(context),
        widget.merge,
        widget.light,
        _reveal,
        _wash,
      ),
    ),
  );
}

// Sample one half of the frame from the centre out. A mirrored gradient
// interpolates between samples, so there are no hard edges or moving seams.
class _FrameWash {
  _FrameWash(this.target, [this.start = const {}]);

  final SynastryRelationship? target;
  final Map<SynastryRelationship?, List<double>> start;
  static const _steps = 24;
  static final stops = List.generate(_steps + 1, (i) => i / _steps);
  static final _full = List.filled(_steps + 1, 1.0);

  Map<SynastryRelationship?, List<double>> at(double t) {
    if (t >= 1 || start.isEmpty) return {target: _full};
    final advance = List.generate(_steps + 1, (i) {
      final delay = .68 * i / _steps;
      return Curves.easeInOut.transform(((t - delay) / .32).clamp(0.0, 1.0));
    });
    return {
      for (final hue in {...start.keys, target})
        hue: List.generate(_steps + 1, (i) {
          final before = start[hue]?[i] ?? 0;
          final after = hue == target ? 1.0 : 0.0;
          return before + (after - before) * advance[i];
        }),
    };
  }
}

class _OrnamentPainter extends CustomPainter {
  _OrnamentPainter(
    this.image,
    this.theme,
    this.merge,
    this.light,
    this.reveal,
    this.wash,
  ) : super(repaint: Listenable.merge([light, merge, reveal]));

  final ui.Image? image;
  final ThemeData theme;
  final Animation<double> merge;
  final Animation<double> light;
  final Animation<double> reveal;
  final _FrameWash wash;

  // Ink bounds in the 887 x 1774 PNG, including the crown tip.
  static const _ink = Rect.fromLTRB(25, 16, 862, 1742);

  @override
  void paint(Canvas canvas, Size size) {
    final art = image;
    if (art == null || size.isEmpty) return;
    final profile = _FrameProfile(size);
    if (reveal.value >= 1) {
      _paintLook(canvas, profile, art, wash.target);
      return;
    }

    // Blend only the decoration. Adding its weighted layers keeps the
    // translucent blue-grey and the opaque stamped colour at their true alpha.
    final bounds = (Offset.zero & size).inflate(size.width * .06);
    canvas.saveLayer(bounds, Paint());
    for (final entry in wash.at(reveal.value).entries) {
      if (entry.value.every((weight) => weight == 0)) continue;
      canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.plus);
      _paintLook(canvas, profile, art, entry.key);
      canvas.drawRect(
        bounds,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            size.center(Offset.zero),
            Offset(size.width, size.height / 2),
            [
              for (final weight in entry.value)
                Colors.white.withValues(alpha: weight),
            ],
            _FrameWash.stops,
            TileMode.mirror,
          ),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  void _paintLook(
    Canvas canvas,
    _FrameProfile profile,
    ui.Image art,
    SynastryRelationship? relationship,
  ) {
    final size = profile.size;
    final bounds = Offset.zero & size;
    final selected = relationship != null;
    final brightness = theme.brightness;
    final (ink, glow) = selected
        ? synastryConnectionColors(theme, relationship)
        : switch (brightness) {
            Brightness.light => const (Color(0xff4b709c), Color(0xff86a4c4)),
            Brightness.dark => const (Color(0xff8ba8c9), Color(0xffb6cbe3)),
          };
    final progress = merge.value;
    final strength = selected ? 1.0 : .30;
    final opacity = strength + (1 - strength) * progress;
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
    paintOrnamentTint(canvas, bounds, ink, glow, selected: selected);
    canvas.restore();
    if (progress > 0 && selected) {
      // Keep the moving spectrum inside the growing stems and leaves.
      // The stationary frame has its own matte tint.
      canvas.saveLayer(bounds, Paint());
      paintSynastryVines(canvas, size, progress, brightness);
      paintSynastryLight(
        canvas,
        bounds,
        ink,
        glow,
        selected: true,
        time: light.value,
        merge: progress,
      );
      canvas.restore();
    }
    if (selected) {
      final radius = size.width * .105;
      paintSynastrySun(
        canvas,
        Offset(size.width / 2, size.height - radius),
        radius * .84,
        glow,
        light.value + .14,
      );
    }
  }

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
      ..color = Colors.white.withValues(alpha: color.a);
    // Balance the heavier upper leaves and finer lower scrollwork by
    // adjusting only their antialiased edges. Keep the side stems uniform.
    ColorFilter mask(double bias) => ColorFilter.matrix([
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
      bias,
    ]);
    // Keep the canopy, crest, fine side stems and crown tip. The old straight
    // rails are baked into the same image and must be masked out completely.
    canvas.save();
    canvas.clipPath(profile.cutout);
    final edge = 250 * profile.sy;
    final bottom = profile.height - edge;
    void drawBand(double top, double end, double offset, double bias) {
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(0, top, size.width, end),
        doAntiAlias: false,
      );
      paint.colorFilter = mask(bias);
      canvas.drawImageRect(art, _ink, frame.translate(0, offset), paint);
      canvas.restore();
    }

    final shift = profile.height - profile.artHeight;
    drawBand(0, edge, 0, -95);
    drawBand(edge, profile.height / 2, 0, -60);
    drawBand(profile.height / 2, bottom, shift, -60);
    drawBand(bottom, profile.height, shift, -25);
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
      old.merge != merge ||
      old.reveal != reveal ||
      old.wash != wash ||
      old.theme.brightness != theme.brightness;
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
