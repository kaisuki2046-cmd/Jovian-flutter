part of 'tarot_sequence.dart';

double _delta(double angle) => (angle + math.pi) % (2 * math.pi) - math.pi;

typedef _Pose = ({Offset center, double angle, double width});
const _ratio = 1.78;
const _startAngle = 1.5 * math.pi + .09;

// Offsets are fractions of a regular slot. Neighbours share some drift,
// and the cyclic differences sum to zero, including the last-to-first gap.
List<double> _wheelSpacing(int seed, int count) {
  final random = math.Random(seed);
  final noise = List.generate(count, (_) => random.nextDouble() * 2 - 1);
  return List.generate(
    count,
    (i) =>
        .5 *
        (noise[i] +
            .36 * noise[(i - 1) % count] +
            .18 * noise[(i - 2) % count]),
  );
}

/// One set of coordinates for drawing, touch tests and accessibility targets.
class _Layout {
  _Layout(
    this.size,
    this.count,
    this.angle,
    this.zoom,
    this.order,
    this.spacing,
    this.night,
    this.entryCenter,
  );
  final bool night;
  final Offset Function()? entryCenter;
  Color get ink => night ? _guideCream : _ink;
  Color get accent => night ? const Color(0xffdfddff) : const Color(0xff4a476b);
  double get hintHeight => (h * .038).clamp(23, 29);
  double get hintTop => (h * .025).clamp(8, 18);
  double get headingBottom => hintTop + hintHeight;
  final List<int>? order;
  final List<double> spacing;
  final Size size;
  final int count;
  final double angle, zoom;
  double get w => size.width;
  double get h => size.height;
  double get side => math.min(w, h * .485);
  // Leave the bottom quarter free for the controls on short phones.
  double get shuffleSize => math.min(w, h * .50);
  Offset get pile => Offset(w / 2, h * .455);
  Offset toDeck(Offset p) {
    final local = (p - pile) / shuffleSize;
    return Offset(local.dx / .86, local.dy / 1.16);
  }

  Offset fromDeck(Offset p) =>
      pile + Offset(p.dx * .86, p.dy * 1.16) * shuffleSize;

  // Fit the outer arc between the heading and just beyond the bottom edge.
  // Zoom into the deck from the top, reserving room for the card numbers.
  double get wheelTop => headingBottom + math.min(h * .03, 24.0);
  double get _baseRadius => math.max(0, h - wheelTop) / 2 + side * .06;
  double get radius => _baseRadius * zoom;
  double get length => side * .41 * zoom;
  double get orbit => radius - length / 2;
  double _hubX(double r) => math.max(w / 2 + side * .46, r + side * .07);
  Offset get hub => Offset(
    _hubX(radius) + side * .5 * (zoom - 1),
    wheelTop + radius + side * .35 * (zoom - 1),
  );
  Offset get wheelFocus => hub - Offset(orbit, 0);
  late final slots = order != null && order!.length == count
      ? order!
      : List.generate(count, (i) => i);
  late final number = {
    for (final (index, slot) in slots.indexed) slot: index + 1,
  };
  late final _step = math.pi * 2 / count;
  // Taper only at the original screen edge. Never change the pattern
  // while dragging or zooming, even as cards cross the wraparound seam.
  late final _offsets = _buildOffsets();
  List<double> _buildOffsets() {
    final r = _baseRadius;
    final x = _hubX(r);
    final track = r - side * .205;
    final strength = r <= 0
        ? 0.0
        : (.987 * side * .41 / (_ratio * _step * r) - 1).clamp(0.0, .34);
    return List.generate(count, (i) {
      final start = x + track * math.cos(_startAngle - i * _step);
      final fade = track <= 0
          ? 0.0
          : ((start - w).abs() / (_step * track)).clamp(0.0, 1.0);
      return spacing[i] * strength * fade;
    });
  }

  double direction(int i) {
    final k = number[i]! - 1;
    return (angle - (k + _offsets[k]) * _step) % (2 * math.pi);
  }

  double _halfGap(int i) {
    final k = number[i]! - 1;
    return .5 * _step * (1 + _offsets[k] - _offsets[(k - 1) % count]);
  }

  _Pose card(int i) {
    final a = direction(i);
    return (
      center: hub + Offset.fromDirection(a, orbit),
      angle: a + math.pi / 2,
      width: length / _ratio,
    );
  }

  // Order back to front, keeping the closing seam beyond the right edge.
  late final visible = [
    for (int i = 0; i < count; i++)
      if ((Offset.zero & size).inflate(length * .58).contains(card(i).center))
        i,
  ]..sort((i, j) => direction(i).compareTo(direction(j)));
  Offset exposed(int i) {
    final c = card(i);
    return c.center -
        Offset.fromDirection(c.angle, c.width * .5 - orbit * _halfGap(i));
  }

  // Labels follow the exposed edge, not the center under the next card.
  double labelAngle(int i) =>
      direction(i) + _halfGap(i) - math.atan(length / (_ratio * 2 * radius));
  Offset labelPoint(int i) =>
      hub + Offset.fromDirection(labelAngle(i), radius + side * .059);
  int? hit(Offset p, Set<int> held) {
    if (zoom > 1.04 &&
        (p - hub).distance > radius &&
        (p - hub).distance < radius + side * .1) {
      final a = (p - hub).direction;
      int? closest;
      var nearest = double.infinity;
      for (final i in slots) {
        final distance = _delta(a - labelAngle(i)).abs();
        if (distance < nearest) {
          nearest = distance;
          closest = i;
        }
      }
      return held.contains(closest) ? null : closest;
    }
    for (final i in visible.reversed) {
      if (held.contains(i)) continue;
      final c = card(i);
      final v = p - c.center;
      final d = Offset.fromDirection(v.direction - c.angle, v.distance);
      if (d.dx.abs() <= c.width * .5 && d.dy.abs() <= length * .5) return i;
    }
    return null;
  }
}

class _TableArt extends CustomPainter {
  _TableArt(
    this.l,
    this.step,
    this.image,
    this.held,
    this.deck,
    this.move,
    this.progress,
  );
  final _Layout l;
  final _Step step;
  final ui.Image? image;
  final Set<int> held;
  final _DeckMotion deck;
  final _Move move;
  final double progress;
  final _surface = Paint()..filterQuality = FilterQuality.low;
  final _edge = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xffb89b6f);
  final _paperPaint = Paint()..color = const Color(0xffeef1ff);
  final _shade = Paint()..color = const Color(0x45322d57);

  void _back(
    Canvas c,
    Offset center,
    double a,
    double width, {
    bool shadow = false,
    bool dense = false,
  }) {
    final texture = image;
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: width,
      height: width * _ratio,
    );
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(width * .046));
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(a);
    if (shadow) c.drawRRect(shape.shift(Offset(0, width * .023)), _shade);
    if (texture == null) {
      c.drawRRect(shape, _paperPaint);
    } else {
      c.save();
      c.clipRRect(shape, doAntiAlias: false);
      c.drawImageRect(texture, tarotBackCrop(texture), rect, _surface);
      c.restore();
    }
    c.drawRRect(
      shape,
      _edge
        ..color = l.night ? const Color(0xffb59b70) : const Color(0xff9699bf)
        ..strokeWidth = dense
            ? (width * .0046).clamp(.48, .85)
            : (width * .015).clamp(.75, 3.2),
    );
    if (dense) {
      c.drawLine(
        Offset(rect.left + width * .013, rect.top + width * .05),
        Offset(rect.left + width * .013, rect.bottom - width * .05),
        _edge
          ..color = const Color(0x8ffff5d1)
          ..strokeWidth = width * .007,
      );
    }
    c.restore();
  }

  void _shuffle(Canvas c) {
    final side = l.shuffleSize;
    final gather = move == _Move.gather;
    // Lift the small stack out of the actual entry button, then deal it.
    final entry = move == _Move.deal ? l.entryCenter?.call() : null;
    final opening = entry != null;
    final lift = opening
        ? Curves.easeInOutCubic.transform(_window(progress, 0, .36))
        : 1.0;
    final deal = opening ? _window(progress, .19, 1) : progress;
    for (final (i, card) in deck.cards.indexed) {
      final t = i / deck.cards.length;
      final depth = 1 - t;
      final double spread;
      if (move == _Move.deal) {
        spread = Curves.easeInOutCubic.transform(
          _window(
            deal,
            .05 + .18 * t + .08 * card.stagger,
            .78 + .12 * t + .1 * card.stagger,
          ),
        );
      } else if (gather) {
        spread =
            1 -
            Curves.easeInOutCubic.transform(
              _window(progress, .125 * t, .88 + .12 * t),
            );
      } else {
        spread = 1;
      }
      final stackCenter = Offset(l.w * .5, l.h * .54 + side * .10 * depth);
      final base = opening
          ? Offset.lerp(entry, stackCenter, lift)!
          : stackCenter;
      final path = card.position;
      final swirl = (1 - spread) * (gather ? -1.6 : 1.85) * card.speed;
      final scattered = l.fromDeck(
        Offset.fromDirection(path.direction + swirl, path.distance),
      );
      final center = Offset.lerp(base, scattered, spread)!;
      final width = side * (.35 - .14 * spread) * (.18 + .82 * lift);
      if (spread == 0 && i < deck.cards.length - 1) {
        final stack = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: width, height: width * _ratio),
          Radius.circular(width * .046),
        );
        c.drawRRect(
          stack,
          _paperPaint
            ..color = Color.lerp(
              const Color(0xfff3f4ff),
              const Color(0xffa6a5c7),
              depth * .65 + (i % 4 == 0 ? .18 : 0),
            )!,
        );
      } else {
        _back(c, center, (card.rotation + swirl) * spread, width, shadow: true);
      }
    }
  }

  void _wheel(Canvas c) {
    final open = move == _Move.wheel
        ? Curves.easeInOutCubic.transform(progress)
        : 1.0;
    // Sweep the stack up the left arc. The final pose uses exactly the
    // same angles and radii as touch, keyboard and accessibility selection.
    final below = math.max(0.0, l.h + l.length * .55 - (l.hub.dy + l.orbit));
    for (final i in l.visible) {
      if (held.contains(i)) continue;
      final pose = l.card(i);
      final theta = ui.lerpDouble(math.pi / 2, l.direction(i), open)!;
      final center =
          l.hub +
          Offset.fromDirection(theta, l.orbit) +
          Offset(0, below * (1 - open) * (1 - open));
      final tilt = theta - 1.5 * math.pi;
      _back(c, center, tilt, pose.width, shadow: true);
      if (l.zoom > 1.04) {
        final label = TextPainter(
          text: TextSpan(
            text: '${l.number[i]}',
            style: TextStyle(
              color: l.accent,
              fontSize: l.side * .030,
              fontFamily: 'JovianSansSC',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final p = l.labelPoint(i);
        c.save();
        c.translate(p.dx, p.dy);
        c.rotate(l.labelAngle(i) + math.pi / 2);
        label.paint(c, Offset(-label.width / 2, -label.height / 2));
        c.restore();
        label.dispose();
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    switch (step) {
      case _Step.shuffle:
        _shuffle(canvas);
      case _Step.cut:
        break;
      case _Step.draw:
        _wheel(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TableArt old) => true;
}

const _liftToCenter = Interval(.35, .74, curve: Curves.easeInOutCubic);

Widget _flight(
  _Layout l,
  _Pose origin,
  double value,
  bool confirmed,
  ValueChanged<bool> decide,
) {
  // Pull the card radially free of its neighbours before straightening it.
  final out = Curves.easeOutCubic.transform(_window(value, 0, .315));
  final face = confirmed ? 1.0 : _liftToCenter.transform(value);
  final actions = confirmed
      ? 0.0
      : Curves.easeOutCubic.transform(_window(value, .76, 1));
  final opacity = confirmed ? Curves.easeIn.transform(value) : 1.0;
  final w = ui.lerpDouble(origin.width, l.side * .66, face)!;
  final pulled =
      origin.center +
      Offset.fromDirection(origin.angle - math.pi / 2, l.side * .33 * out);
  final center = Offset.lerp(pulled, Offset(l.w / 2, l.h * .441), face)!;
  final angle = _delta(origin.angle) * (1 - face);
  return Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fromRect(
        rect: Rect.fromCenter(center: center, width: w, height: w * _ratio),
        child: Opacity(
          opacity: opacity,
          child: Transform.rotate(
            angle: angle,
            child: const Material(
              key: ValueKey('tarot-selected-back'),
              elevation: 4,
              shadowColor: Color(0x503d3023),
              shape: TarotCardShape(),
              clipBehavior: Clip.antiAlias,
              child: TarotBackArt(cool: true),
            ),
          ),
        ),
      ),
      if (actions > 0)
        IgnorePointer(
          ignoring: value < 1,
          child: Opacity(
            opacity: actions,
            child: Transform.translate(
              offset: Offset(0, l.h * .08 * (1 - actions)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _primary(l, .797, '确定', () => decide(true)),
                  _centered(
                    l,
                    .902,
                    .10,
                    InkResponse(
                      key: const ValueKey('tarot-replace'),
                      onTap: () => decide(false),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 22,
                        ),
                        child: UiText(
                          '换一张',
                          style: TextStyle(
                            fontSize: (l.side * .048).clamp(14, 18),
                            color: l.ink,
                          ),
                        ),
                      ),
                    ),
                    interactive: true,
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
