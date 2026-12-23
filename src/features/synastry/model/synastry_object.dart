import 'dart:typed_data';
import 'local_art.dart';

/// The playful mode keeps both kinds of partner local to this page.
sealed class SynastryTarget {
  const SynastryTarget({required this.name, this.photo});

  final String name;
  final Uint8List? photo;
  String get signature;
  Companion? get illustration => null;
}

final class SynastryFriend extends SynastryTarget {
  const SynastryFriend({required super.name, super.photo});

  @override
  String get signature => 'friend\u0001$name';
}

class SynastryObject extends SynastryTarget {
  const SynastryObject({
    required super.name,
    this.acquired,
    this.color = '',
    this.material = '',
    this.brand = '',
    this.drawing,
    this.recognizedName,
    super.photo,
  });

  const SynastryObject.pending(Uint8List bytes) : this(name: '', photo: bytes);

  bool get awaitingRecognition => photo != null && drawing == null;

  final String color, material, brand;
  final LocalDoodle? drawing;
  // A nickname can change without losing the original photo category.
  final String? recognizedName;
  final DateTime? acquired;

  @override
  Companion get illustration {
    final value = name.toLowerCase();
    if (value.contains('鼠标') || value.contains('mouse')) return Companion.mouse;
    if (value.contains('耳机') ||
        value.contains('headphone') ||
        value.contains('airpod'))
      return Companion.headphones;
    if (value.contains('咖啡') || value.contains('coffee'))
      return Companion.coffee;
    if (value.contains('相机') || value.contains('camera'))
      return Companion.camera;
    return Companion.custom;
  }

  @override
  String get signature => [
    name,
    if (acquired != null) acquired!.toIso8601String(),
    color,
    material,
    brand,
  ].where((v) => v.isNotEmpty).join('\u0001');
}

/// An offline game. Its results never enter the two-person chart archive.
enum Companion {
  mouse('鼠标', '指哪打哪', '你一个眼神，它已经点开了购物车。'),
  headphones('耳机', '同频搭子', '你还没说想静静，它就把全世界调成了静音。'),
  coffee('咖啡', '早八盟友', '你负责起床，它负责让你的灵魂也准时到场。'),
  camera('相机', '记忆合伙人', '你说今天的光真好，它默默留了三百张证据。'),
  custom('自定义物品', '命中注定的搭子', '你本来只想看一眼，结果已经给它留好了位置。');

  const Companion(this.label, this.title, this.quip);
  final String label;
  final String title;
  final String quip;
}

/// Stable across sessions and platforms, independent of the UI language.
int playfulAffinity(String person, String name) {
  var hash = 17;
  final pair = [person.trim(), name.trim()].join('\u0000').toLowerCase();
  for (final rune in pair.runes) {
    hash = (hash * 31 + rune) % 1000003;
  }
  return 60 + hash % 41;
}
