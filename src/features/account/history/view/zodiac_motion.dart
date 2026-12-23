part of 'zodiac_emblem.dart';

/// The controller is just a clock. Every ornament finishes its turn, rests,
/// then samples a new direction and timing. Repainting never rerolls a turn.
class _GardenMotion {
  final _random = math.Random();
  final _turns = <_Turn>[];
  double _last = 0;
  bool _early = false;

  // Slots follow the stable drawing order, including each floret in a cluster.
  double value(int slot) {
    if (slot == _turns.length) {
      // Split adjacent starts so even a fresh emblem has some still flowers.
      _early = slot.isEven ? _random.nextBool() : !_early;
      final delay = _early
          ? _random.nextDouble() * .48
          : .95 + _random.nextDouble() * 1.35;
      _turns.add(_Turn(_random, delay));
    }
    return _turns[slot].value;
  }

  void tick(double progress) {
    final dt = ((progress - _last) % 1) * period.inSeconds;
    _last = progress;
    for (final turn in _turns) {
      turn.advance(dt, _random);
    }
  }

  static const period = Duration(minutes: 1);
}

class _Turn {
  _Turn(math.Random random, double delay) : _age = -delay {
    _choose(random);
  }

  double _age;
  late double _duration;
  late double _peak;
  late double _amount;
  late double _recoil;

  void _choose(math.Random random) {
    _duration = 1.25 + random.nextDouble() * 1.35;
    _peak = .31 + random.nextDouble() * .22;
    _amount = (.67 + random.nextDouble() * .49) * (random.nextBool() ? 1 : -1);
    _recoil = random.nextDouble() * .18;
  }

  void advance(double dt, math.Random random) {
    _age += dt;
    while (_age >= _duration) {
      _age -= _duration + .55 + random.nextDouble() * 2.7;
      _choose(random);
    }
  }

  double get value {
    if (_age <= 0) return 0;
    final t = _age / _duration;
    if (t < _peak) return _amount * _smooth(t / _peak);
    if (t < .83) {
      return _amount *
          (1 - (1 + _recoil) * _smooth((t - _peak) / (.83 - _peak)));
    }
    return -_amount * _recoil * (1 - _smooth((t - .83) / .17));
  }

  static double _smooth(double t) => t * t * (3 - 2 * t);
}
