import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

// Prose sits inside the journal's themed paragraphs. Clear the decorative
// fallback and figure features as well as overriding the primary face.
const readingProseFace = TextStyle(
  fontFamily: 'JovianSansSC',
  fontFamilyFallback: [],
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
    this.size,
    required this.weight,
    required this.ink,
    this.hue,
    this.saturation,
    this.lightness,
    this.transparency = 0,
  });

  // A null size retains each method's original typesetting until adjusted.
  final int? size;
  final int weight;
  final ReadingInk ink;
  final int? hue;
  final int? saturation;
  final int? lightness;
  final int transparency;
  static const minSize = 12;
  static const maxSize = 24;
  static const weights = ['纤细', '偏细', '常规', '稍粗', '加粗'];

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
    // Both Chinese faces ship in one cut. Trim the inside of the stroke for
    // light weights, and reinforce its edges only for the heavier settings.
    final thin = weight < 3;
    final sigma = switch (weight) {
      0 => .55,
      1 => .38,
      _ => (.35 / MediaQuery.devicePixelRatioOf(context)).clamp(.22, .35),
    };
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.values[weight + 1],
      color: thin ? null : color,
      foreground: thin
          ? (Paint()
              ..color = color
              ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.inner, sigma))
          : null,
      shadows: weight == 4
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

  Map<String, Object?> toJson() => {
    'size': size,
    'weight': weight,
    'ink': ink.name,
    'hue': hue,
    'saturation': saturation,
    'lightness': lightness,
    'transparency': transparency,
  };

  static ReadingLettering? parse(Object? data) {
    if (data
        case {
          'size': final size,
          'weight': final int weight,
          'ink': final String name,
        }
        when weight >= 0 &&
            weight < weights.length &&
            (size == null ||
                size is int && size >= minSize && size <= maxSize)) {
      final ink = ReadingInk.values.where((v) => v.name == name).firstOrNull;
      if (ink != null) {
        // Older v1 records contain only size, weight and ink.
        int? channel(String key, [int max = 100]) {
          final value = data[key];
          return value is int && value >= 0 && value <= max ? value : null;
        }

        return ReadingLettering(
          size: size as int?,
          weight: weight,
          ink: ink,
          hue: channel('hue', 359),
          saturation: channel('saturation'),
          lightness: channel('lightness'),
          transparency: channel('transparency') ?? 0,
        );
      }
    }
    return null;
  }
}

typedef ReadingTextSettings = ({
  ReadingLettering basis,
  ReadingLettering prose,
});

extension ReadingProseStyle on ReadingTextSettings {
  TextStyle proseStyle(BuildContext context, {double? fontSize}) =>
      readingProseFace.merge(prose.style(context, fontSize: fontSize));
}

const defaultReadingText = (
  basis: ReadingLettering(weight: 1, ink: ReadingInk.grey),
  prose: ReadingLettering(weight: 2, ink: ReadingInk.graphite),
);

class ReadingTextController extends ValueNotifier<ReadingTextSettings> {
  ReadingTextController() : super(defaultReadingText);

  static const _key = 'jovian.ui.reading-text.v1';
  static const _storage = FlutterSecureStorage();
  bool _changed = false;

  Future<void> restore() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null || _changed) return;
      if (jsonDecode(saved) case {'basis': final basis, 'prose': final prose}) {
        value = (
          basis: ReadingLettering.parse(basis) ?? defaultReadingText.basis,
          prose: ReadingLettering.parse(prose) ?? defaultReadingText.prose,
        );
      }
    } catch (_) {
      // Reports also work without device storage.
    }
  }

  void preview(ReadingTextSettings settings) {
    _changed = true;
    value = settings;
  }

  Future<void> save() async {
    if (!_changed) return;
    try {
      await _storage.write(
        key: _key,
        value: jsonEncode({
          'basis': value.basis.toJson(),
          'prose': value.prose.toJson(),
        }),
      );
    } catch (_) {
      // Keep the adjustment in the current report.
    }
  }

  @override
  void dispose() {
    _changed = true;
    super.dispose();
  }
}

class ReadingTextScope extends InheritedNotifier<ReadingTextController> {
  const ReadingTextScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static ReadingTextSettings of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ReadingTextScope>()
          ?.notifier
          ?.value ??
      defaultReadingText;
}
