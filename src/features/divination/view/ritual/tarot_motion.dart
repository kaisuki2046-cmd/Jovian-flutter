part of 'tarot_sequence.dart';

enum _Move { idle, deal, mix, coast, gather, depart, wheel }

double _window(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

/// All distances are fractions of the short side. Keeping individual poses
/// here lets a new stroke start exactly where the last stroke came to rest.
class _LooseCard {
  _LooseCard(this.slot, math.Random random)
    : bearing = random.nextDouble() * 2 * math.pi,
      radius = .324 * math.pow(random.nextDouble(), .43),
      rotation = random.nextDouble() * 2 * math.pi,
      phase = random.nextDouble() * 2 * math.pi,
      speed = (.55 + random.nextDouble() * 1.15) * (slot % 5 == 0 ? -.62 : 1);

  final int slot;
  final double radius, speed;
  double get stagger => phase / (2 * math.pi);
  double bearing, rotation, phase;
  Offset drift = Offset.zero;
  late Offset position = Offset.fromDirection(
    bearing + .18 * math.sin(phase),
    radius * (.9 + .1 * math.cos(bearing * 3 + slot)),
  );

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
  _DeckMotion(int count, int seed) {
    final random = math.Random(seed);
    cards = List.generate(count, (i) => _LooseCard(i, random))..shuffle(random);
  }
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
