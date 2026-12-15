import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tarot_fan_v2_layout.dart';

typedef _Offset = ({double arc, double rise});
const _rest = (arc: 0.0, rise: 0.0);

/// A local change in spacing, expressed in the rotating ring's coordinates.
/// Retargeting starts from the displayed geometry, even during a quick sweep.
class TarotFanSpread {
  final outer = ValueNotifier(0);
  final inner = ValueNotifier(0);
  int? focus;
  double _amount = 0;
  Map<int, _Offset> _from = {}, _to = {};
  final _now = <int, _Offset>{};
  double _elapsed = 0, _duration = 0;

  bool get animating => _elapsed < _duration;
  bool get isEmpty => _now.isEmpty;
  Iterable<int> get raised => _now.keys.where((slot) => lift(slot) > 0);
  double lift(int slot) => _now[slot]?.rise ?? 0;
  bool _outerChanged = false, _innerChanged = false;

  FanCardPose apply(TarotFanV2Layout layout, int slot, FanCardPose base) {
    final offset = _now[slot];
    if (offset == null) return base;
    final outer = layout.isOuter(slot);
    final radius = outer ? layout.outerRadius : layout.innerRadius;
    final angle = base.angle + offset.arc;
    final rise = offset.rise;
    final inset = layout.width * (outer ? .18 : .085) * rise;
    return (
      angle: angle,
      center:
          layout.center +
          Offset(math.sin(angle), -math.cos(angle)) * (radius - inset),
      width: base.width * (1 + .19 * rise),
      lift: rise,
    );
  }

  void aim(
    TarotFanV2Layout layout,
    Set<int> held,
    int? slot, {
    required bool reduced,
    double amount = 1,
  }) {
    if (slot == focus && (slot == null || _amount == amount)) return;
    final last = focus;
    focus = slot;
    _amount = amount;
    _from = Map.of(_now);
    _to = {};
    if (slot != null) {
      final outside = layout.isOuter(slot);
      final start = outside ? 0 : layout.innerStart;
      final count = outside ? layout.outerCount : layout.innerCount;
      final radius = outside ? layout.outerRadius : layout.innerRadius;
      final spread = radius > 0
          ? layout.width * .645 * math.sqrt(amount) / radius
          : 0.0;
      // Nearest neighbours part first. The rest absorb the displaced arc
      // across six cards, including across the last/first card boundary.
      final reach = math.min(6, (count - 1) ~/ 2);
      for (final sign in [-1, 1]) {
        int n = 0;
        for (int distance = 1; distance < count && n < reach; distance++) {
          final i = start + (slot - start + sign * distance) % count;
          if (held.contains(i)) continue;
          final weight = .5 + .5 * math.cos(math.pi * n / reach);
          _to[i] = (arc: sign * spread * weight, rise: 0.0);
          n++;
        }
      }
      _to[slot] = (arc: 0.0, rise: amount);
    }
    final changed = [..._from.keys, ..._to.keys];
    _outerChanged = changed.any(layout.isOuter);
    _innerChanged = changed.any((s) => !layout.isOuter(s));
    _elapsed = 0;
    _duration = slot == null
        ? .23
        : last == null
        ? .18
        : .145;
    if (reduced) advance(_duration);
  }

  void advance(double dt) {
    if (!animating) return;
    _elapsed = math.min(_duration, _elapsed + dt);
    final t = _elapsed / _duration;
    // Fast pickup, slower settling on release. Every angular shift is a
    // convex blend so neighbours never cross while changing the focus.
    final u = 1 - (1 - t) * (1 - t) * (1 - t) * (1 + t);
    _now.clear();
    if (t >= 1) {
      _now.addAll(_to);
      _from.clear();
    } else {
      for (final entry in _from.entries) {
        final a = entry.value, b = _to[entry.key] ?? _rest;
        _now[entry.key] = (
          arc: a.arc + (b.arc - a.arc) * u,
          rise: a.rise + (b.rise - a.rise) * u,
        );
      }
      for (final entry in _to.entries) {
        if (!_from.containsKey(entry.key)) {
          _now[entry.key] = (
            arc: entry.value.arc * u,
            rise: entry.value.rise * u,
          );
        }
      }
    }
    if (_outerChanged) outer.value++;
    if (_innerChanged) inner.value++;
  }

  void clear() {
    focus = null;
    _elapsed = _duration = 0;
    _from.clear();
    _to.clear();
    _now.clear();
    if (_outerChanged) outer.value++;
    if (_innerChanged) inner.value++;
    _outerChanged = _innerChanged = false;
  }

  void dispose() {
    outer.dispose();
    inner.dispose();
  }
}
