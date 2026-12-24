import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../ui/reading_glass.dart';
import '../../../ui/liquid_glass_lens.dart';
import 'guide_glass_lab.dart';
import 'guide_weather.dart';
import 'guide_weather_painter.dart';

class GuideComposerGlass extends StatefulWidget {
  const GuideComposerGlass({
    super.key,
    required this.focusNode,
    required this.dark,
    required this.child,
  });

  final FocusNode? focusNode;
  final bool dark;
  final Widget child;

  @override
  State<GuideComposerGlass> createState() => _GuideComposerGlassState();
}

class _GuideComposerGlassState extends State<GuideComposerGlass> {
  final _lens = _LensCache();

  @override
  void dispose() {
    _lens.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tuning = GlassTuning.maybeOf(context) ?? compactGuideGlass;
    final source = context
        .dependOnInheritedWidgetOfExactType<GuideSkySource>()!;
    final stage = context
        .getElementForInheritedWidgetOfExactType<GuideSkySource>()!;
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return Stack(
      children: [
        if (source.sky.frostComposer)
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: StadiumBorder(),
                  color: Colors.transparent,
                  shadows: [
                    BoxShadow(
                      color: Color(0x20394668),
                      blurRadius: 9,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        // Skip the frosted underlay completely at full transmission.
        Positioned.fill(
          child: Opacity(
            opacity: tuning[GlassDial.transmission] == 100 ? 0 : 1,
            child: FrostedGlass.control(
              key: const ValueKey('guide-composer-glass'),
              softBackdrop: true,
              child: ColoredBox(
                color: widget.dark ? Colors.transparent : Colors.white54,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.focusNode]),
              builder: (_, _) => TweenAnimationBuilder<double>(
                tween: Tween(end: widget.focusNode?.hasFocus == true ? 1 : 0),
                curve: Curves.easeOutCubic,
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                builder: (_, focus, _) => CustomPaint(
                  painter: _GlassPainter(
                    source.sky,
                    stage,
                    context,
                    _lens,
                    tuning,
                    focus,
                    Scrollable.maybeOf(context)?.position,
                  ),
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

// Reuse geometry until the draft changes height. Only the sky in the field's
// bounds is rasterized, at one sample per logical pixel, never the whole page.
class _LensCache {
  LiquidGlassLens? _mesh;
  GlassTuning? _tuning;
  ui.ImageShader? _texture;
  Size? _size, _viewport;
  Offset? _origin;
  GuideWeatherPainter? _sky;
  double _time = 0;

  void draw(
    Canvas canvas,
    Size size,
    GuideWeatherPainter sky,
    Size viewport,
    Offset origin,
    GlassTuning tuning,
    double focus,
  ) {
    final time = (sky.clock?.value ?? 0) * 3600;
    final resized = _size != size;
    final blur = tuning[GlassDial.blur];
    final blurChanged = _tuning?[GlassDial.blur] != blur;
    if (resized || _tuning != tuning) {
      _mesh?.dispose();
      _mesh = LiquidGlassLens(size, tuning.optics);
      _tuning = tuning;
      _size = size;
    }
    if (resized ||
        blurChanged ||
        _sky == null ||
        sky.shouldRepaint(_sky!) ||
        _origin != origin ||
        _viewport != viewport ||
        (time - _time).abs() >= 1 / 24) {
      // Frost the sky sample behind the optics, never the text or lens rim.
      final frost = sky.frostComposer;
      final image = liquidGlassTexture(size, frost ? blur + 3 : blur, (local) {
        local.translate(-origin.dx, -origin.dy);
        sky.paint(local, viewport);
        if (frost) {
          local.drawColor(
            sky.dark || sky.showGrid
                ? const Color(0x48202c46)
                : const Color(0x5cffffff),
            BlendMode.srcOver,
          );
        }
      });
      _texture?.dispose();
      _texture = ui.ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.low,
      );
      image.dispose();
      _time = time;
      _sky = sky;
      _origin = origin;
      _viewport = viewport;
    }
    _mesh!.paint(canvas, _texture!, focus: focus);
  }

  void dispose() {
    _mesh?.dispose();
    _texture?.dispose();
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter(
    this.sky,
    this.stage,
    this.field,
    this.cache,
    this.tuning,
    this.focus,
    ScrollPosition? scroll,
  ) : super(repaint: Listenable.merge([sky, scroll]));

  final GuideWeatherPainter sky;
  final BuildContext stage, field;
  final _LensCache cache;
  final GlassTuning tuning;
  final double focus;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final root = stage.findRenderObject()! as RenderBox;
    final box = field.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero, ancestor: root);
    cache.draw(canvas, size, sky, root.size, origin, tuning, focus);
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      sky.shouldRepaint(old.sky) ||
      old.tuning != tuning ||
      old.focus != focus ||
      old.stage != stage;
}
