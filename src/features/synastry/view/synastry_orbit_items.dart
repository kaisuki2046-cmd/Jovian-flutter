part of 'synastry_night_scene.dart';

// Cycle the pond reflections and the drifting specks through four hues.
class _Ink {
  const _Ink(this.edge, this.rim);
  final Color edge, rim;
  static const keys = [
    _Ink(Color(0xff8586cc), Color(0xffffb4bc)),
    _Ink(Color(0xff7574b6), Color(0xffffd479)),
    _Ink(Color(0xffbf6d91), Color(0xffc4edb2)),
    _Ink(Color(0xffbe5d93), Color(0xffffdda1)),
  ];

  static _Ink at(double orbit) {
    final t = orbit * keys.length / _tau;
    final i = t.floor();
    final a = keys[i % keys.length], b = keys[(i + 1) % keys.length];
    final mix = Curves.easeInOut.transform(
      ((t - i - .69) / .31).clamp(0.0, 1.0),
    );
    if (mix == 0) return a;
    return _Ink(
      Color.lerp(a.edge, b.edge, mix)!,
      Color.lerp(a.rim, b.rim, mix)!,
    );
  }
}
