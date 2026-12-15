part of 'tarot_sequence.dart';

enum _Move { idle, deal, mix, coast, gather, autoCut, exchange, depart, wheel }

double _window(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

/// All distances are fractions of the short side. Keeping individual poses
/// here lets a new stroke start exactly where the last stroke came to rest.
class _LooseCard {
  _LooseCard(this.slot, math.Random random)
    : bearing = random.nextDouble() * 2 * math.pi,
      radius = .31 * math.sqrt(random.nextDouble()),
      rotation = random.nextDouble() * 2 * math.pi,
      phase = random.nextDouble() * 2 * math.pi,
      speed = (.55 + random.nextDouble() * 1.15) * (slot % 5 == 0 ? -.62 : 1);

  final int slot;
  final double radius, speed;
  double bearing, rotation, phase;
  Offset drift = Offset.zero;
  late Offset position = Offset.fromDirection(bearing, radius);

  void stir(Offset finger, Offset drag, double impulse, double direction) {
    final reach = (1 - (position - finger).distance / .43).clamp(0.0, 1.0);
    final step = impulse * (.50 + 1.4 * reach);
    final turn = step * speed * direction;
    bearing += turn;
    phase += step * (1.25 + .46 * speed);
    rotation = _delta(
      rotation +
          turn * (.82 + .68 * math.cos(phase)) +
          step * math.sin(phase + slot) * .8,
    );
    // The fingertips carry the nearest cards. Cards below slip backwards
    // through the pile, crossing the returning cards on a different radius.
    drift =
        drift * math.exp(-impulse * 2.2) +
        drag * (reach * (speed > 0 ? .89 : -.38));
    position =
        Offset.fromDirection(bearing, radius + .065 * math.sin(phase)) + drift;
    final distance = position.distance;
    if (distance > .326) position *= .326 / distance;
  }
}

class _DeckMotion {
  _DeckMotion(int count, int seed) : random = math.Random(seed) {
    cards = List.generate(count, (i) => _LooseCard(i, random))..shuffle(random);
  }
  final math.Random random;
  late final List<_LooseCard> cards;
  Offset finger = Offset.zero;
  double direction = 1;
  double _crossing = 0;
  int _parity = 0;

  void drag(Offset from, Offset to) {
    final delta = to - from;
    final length = delta.distance;
    if (length < .0001) return;
    final cross = from.dx * delta.dy - from.dy * delta.dx;
    if (cross.abs() > length * .026) direction = cross.sign;
    // Integrate long pointer deltas as small strokes, including on slower devices.
    final steps = (length / .026).ceil();
    for (int i = 1; i <= steps; i++) {
      finger = from + delta * (i / steps);
      advance(length * 4.45 / steps, delta / steps.toDouble());
    }
  }

  void advance(double impulse, [Offset drag = Offset.zero]) {
    if (impulse <= 0) return;
    for (final card in cards) {
      card.stir(finger, drag, impulse, direction);
    }
    // Exchange layers as cards pass clear of one another. Reordering cards
    // while their centers overlap makes the artwork flicker under the finger.
    _crossing += impulse;
    if (_crossing < .11) return;
    _crossing %= .11;
    _parity ^= 1;
    for (int i = _parity; i + 1 < cards.length; i += 2) {
      final a = cards[i], b = cards[i + 1];
      if ((a.position - b.position).distanceSquared < .116) continue;
      cards[i] = b;
      cards[i + 1] = a;
    }
  }
}

/// The opening follows the touch with a short delay. A fast swipe widens
/// several adjacent seams. At rest the opening contracts onto the cut point.
class _CutWave {
  _CutWave(this.target) : _from = target;
  double target, _from;
  double _width = .65;
  double center(double t) =>
      ui.lerpDouble(_from, target, Curves.easeOutCubic.transform(t))!;
  double width(double t) =>
      ui.lerpDouble(_width, .65, Curves.easeOut.transform(t))!;
  void slide(double index, double t) {
    _from = center(t) + .45 * (index - target);
    _width = math.min(
      2.25,
      math.max(width(t), (index - _from).abs() * .15 + .6),
    );
    target = index;
  }

  // A smooth step distributed around the touched edge, measured in radians.
  static double shift(int i, double center, double width) =>
      .15 * (1 / (1 + math.exp((center - .5 - i) / width)) - .5);
}
