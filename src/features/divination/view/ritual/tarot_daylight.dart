import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Daylight stock for the two photographic plates. Never apply to the
/// illustration inside the window. Night uses the original print directly.
abstract final class TarotDaylight {
  static const paper = Color(0xfffffaf0);

  // Separate the dark ground, the light ribbon and the warm gold engraving.
  // Each channel is clamped before mixing so highlights become light again,
  // preserving the lettering on the ribbon as well as the fine star trails.
  static const _bands = ColorFilter.matrix([
    .22 * 255 / 171,
    .67 * 255 / 171,
    .11 * 255 / 171,
    0,
    -14 * 255 / 171,
    .22 * 255 / 55,
    .67 * 255 / 55,
    .11 * 255 / 55,
    0,
    -185 * 255 / 55,
    3.66,
    0,
    -3.66,
    0,
    -14,
    0,
    0,
    0,
    1,
    0,
  ]);

  static final _ink = _palette(
    ground: paper,
    shadow: const Color(0xff8b6671),
    metal: const Color(0xffbd8a58),
    ribbon: const Color(0xffead6bd),
  );

  static ColorFilter _palette({
    required Color ground,
    required Color shadow,
    required Color metal,
    required Color ribbon,
  }) {
    List<double> channel(
      double base,
      double contour,
      double gold,
      double light,
    ) => [contour - base, light - contour, gold - contour, 0, base * 255];
    return ColorFilter.matrix([
      ...channel(ground.r, shadow.r, metal.r, ribbon.r),
      ...channel(ground.g, shadow.g, metal.g, ribbon.g),
      ...channel(ground.b, shadow.b, metal.b, ribbon.b),
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  static Widget print(Widget image) => ColorFiltered(
    colorFilter: _ink,
    child: ColorFiltered(colorFilter: _bands, child: image),
  );

  // Resolve once per texture, not 78 times per frame while the rings move.
  // The owner of the returned image must dispose it.
  static ui.Image ringTexture(ui.Image source) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final area = Rect.fromLTWH(
      0,
      0,
      source.width.toDouble(),
      source.height.toDouble(),
    );
    canvas.saveLayer(area, Paint()..colorFilter = _ink);
    canvas.drawImage(source, Offset.zero, Paint()..colorFilter = _bands);
    canvas.restore();
    final picture = recorder.endRecording();
    try {
      return picture.toImageSync(source.width, source.height);
    } finally {
      picture.dispose();
    }
  }
}

class TarotBackTexture {
  TarotBackTexture(this.onLoaded);
  final VoidCallback onLoaded;
  ImageStream? _stream;
  bool _daylight = false;
  ui.Image? _image;
  ui.Image? get image => _image;
  late final _listener = ImageStreamListener((info, synchronous) {
    _image?.dispose();
    try {
      _image = _daylight
          ? TarotDaylight.ringTexture(info.image)
          : info.image.clone();
    } finally {
      info.dispose();
    }
    if (!synchronous) onLoaded();
  });

  void load(
    ImageProvider source,
    ImageConfiguration configuration, {
    required bool daylight,
  }) {
    dispose();
    _daylight = daylight;
    _stream = source.resolve(configuration)..addListener(_listener);
  }

  void dispose() {
    _stream?.removeListener(_listener);
    _stream = null;
    _image?.dispose();
    _image = null;
  }
}
