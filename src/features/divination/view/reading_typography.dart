import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

// Prose sits inside the journal's themed paragraphs. Clear the decorative
// fallback and figure features as well as overriding the primary face.
const readingProseFace = TextStyle(
  fontFamily: 'JovianSansSC',
  fontFamilyFallback: [],
  fontFeatures: [],
);

// Separate family so the medium face cannot change weights elsewhere.
const _mediumProseFace = TextStyle(
  fontFamily: 'JovianReadingSC',
  fontFamilyFallback: ['JovianSansSC'],
  fontFeatures: [],
);

enum ReadingInk {
  black('墨色', 0xff14161b, 0xfffafafa),
  graphite('石墨', 0xff292c33, 0xffe2e4e9),
  grey('烟灰', 0xff585e6a, 0xffb4b8c3),
  umber('棕褐', 0xff775438, 0xffe4c5a5),
  berry('莓红', 0xff903f5a, 0xfff5b5c8),
  violet('藤紫', 0xff684986, 0xffd3bdf5),
  blue('靛蓝', 0xff3c537e, 0xffb0caff),
  teal('松青', 0xff28605c, 0xff99d7ce);

  const ReadingInk(this.label, this.light, this.dark);

  final String label;
  final int light;
  final int dark;

  Color color(Brightness mode) => Color(mode == Brightness.dark ? dark : light);
}

@immutable
class ReadingLettering {
  const ReadingLettering({
    required this.size,
    required this.weight,
    required this.ink,
    this.hue,
    this.saturation,
    this.lightness,
    this.transparency = 0,
  });

  final int size;
  final int weight;
  final ReadingInk ink;
  final int? hue;
  final int? saturation;
  final int? lightness;
  final int transparency;
  static const minSize = 12;
  static const maxSize = 24;
  static const weights = ['纤细', '偏细', '常规', '稍粗', '中粗', '加粗'];

  ReadingLettering copyWith({
    int? size,
    int? weight,
    ReadingInk? ink,
    int? hue,
    int? saturation,
    int? lightness,
    int? transparency,
  }) => ReadingLettering(
    size: size ?? this.size,
    weight: weight ?? this.weight,
    ink: ink ?? this.ink,
    // A new base colour starts a fresh mix without changing the opacity.
    hue: hue ?? (ink == null ? this.hue : null),
    saturation: saturation ?? (ink == null ? this.saturation : null),
    lightness: lightness ?? (ink == null ? this.lightness : null),
    transparency: transparency ?? this.transparency,
  );

  bool get hasCustomTone =>
      hue != null || saturation != null || lightness != null;

  HSLColor tone(Brightness mode) {
    final base = HSLColor.fromColor(ink.color(mode));
    return HSLColor.fromAHSL(
      1,
      hue?.toDouble() ?? base.hue,
      saturation == null ? base.saturation : saturation! / 100,
      lightness == null
          ? base.lightness
          : mirrorLightness(mode, lightness!) / 100,
    );
  }

  // Store lightness relative to light paper. A dark ink should turn light
  // when the reader switches to dark paper, and vice versa.
  static int mirrorLightness(Brightness mode, int percent) =>
      mode == Brightness.dark ? 100 - percent : percent;

  TextStyle style(BuildContext context, {double? fontSize}) {
    final mode = Theme.of(context).brightness;
    final solid = hasCustomTone ? tone(mode).toColor() : ink.color(mode);
    final color = solid.withValues(alpha: (100 - transparency) / 100);
    final fontWeight = switch (weight) {
      4 => const FontWeight(550),
      5 => FontWeight.w600,
      _ => FontWeight.values[weight + 1],
    };
    final thin = weight < 3;
    final sigma = switch (weight) {
      0 => .55,
      1 => .38,
      _ => (.35 / MediaQuery.devicePixelRatioOf(context)).clamp(.22, .35),
    };
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: thin ? null : color,
      foreground: thin
          ? (Paint()
              ..color = color
              ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.inner, sigma))
          : null,
      shadows: weight == 5
          ? [
              for (final dx in [-.14, .14])
                Shadow(
                  offset: Offset(dx, 0),
                  color: color.withValues(alpha: .24 * color.a),
                ),
            ]
          : null,
    );
  }
}

enum ReadingTextPart { basis, prose, labels }

const readingLabelSize = 17;

typedef ReadingTextSettings = ({
  ReadingLettering basis,
  ReadingLettering prose,
  ReadingLettering labels,
});

extension ReadingTextStyles on ReadingTextSettings {
  ReadingLettering forPart(ReadingTextPart part) => switch (part) {
    ReadingTextPart.basis => basis,
    ReadingTextPart.prose => prose,
    ReadingTextPart.labels => labels,
  };

  TextStyle proseStyle(BuildContext context, {double? fontSize}) {
    final face = prose.weight == 4 ? _mediumProseFace : readingProseFace;
    return face.merge(prose.style(context, fontSize: fontSize));
  }

  // The slider shows the card name size. Preserve the hierarchy of headings,
  // names and orientations even when the two paragraph styles change.
  TextStyle labelStyle(BuildContext context, double originalSize) {
    final delta = labels.size - readingLabelSize;
    return labels.style(
      context,
      fontSize: (originalSize + delta).clamp(12.0, 26.0),
    );
  }
}

const defaultReadingText = (
  basis: ReadingLettering(
    size: 13,
    weight: 1,
    ink: ReadingInk.black,
    transparency: 33,
  ),
  // Lightness is stored for light paper and mirrored to 100% in dark mode.
  prose: ReadingLettering(
    size: 15,
    weight: 4,
    ink: ReadingInk.graphite,
    hue: 223,
    saturation: 0,
    lightness: 0,
  ),
  labels: ReadingLettering(
    size: readingLabelSize,
    weight: 2,
    ink: ReadingInk.black,
  ),
);

/// One controller per open report. Edits stay in this reading session.
class ReadingTextController extends ValueNotifier<ReadingTextSettings> {
  ReadingTextController() : super(defaultReadingText);

  void preview(ReadingTextPart part, ReadingLettering choice) {
    value = (
      basis: part == ReadingTextPart.basis ? choice : value.basis,
      prose: part == ReadingTextPart.prose ? choice : value.prose,
      labels: part == ReadingTextPart.labels ? choice : value.labels,
    );
  }
}

class ReadingTextScope extends InheritedNotifier<ReadingTextController> {
  const ReadingTextScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static ReadingTextSettings? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ReadingTextScope>()
      ?.notifier
      ?.value;

  static ReadingTextSettings of(BuildContext context) =>
      maybeOf(context) ?? defaultReadingText;
}
