part of 'tarot_sequence.dart';

double _delta(double angle) => (angle + math.pi) % (2 * math.pi) - math.pi;

typedef _Pose = ({Offset center, double angle, double width});
const _ratio = 1.78;

/// One set of coordinates for drawing, touch tests and accessibility targets.
class _Layout {
  _Layout(this.size, this.count, this.angle, this.zoom, this.order);
  final List<int>? order;
  final Size size;
  final int count;
  final double angle, zoom;
  double get w => size.width;
  double get h => size.height;
  double get side => math.min(w, h * .485);
  Offset get pile => Offset(w / 2, h * .526);
  // Each card rotates about the middle of its long axis. The exposed left
  // edge sits half a width away from that axis even on the innermost rim.
  // Fit both outside corners, not just the centres of the first and last
  // card. The top rim is highest at the hypotenuse of a card's outer corner.
  static const _halfArc = .29;
  double get fanHeight => math.min(w * .65, h * .33);
  double get fanRadius => fanHeight * 1.52;
  double get halfCard => fanHeight / (2 * _ratio);
  double get fanTop => math.sqrt(fanRadius * fanRadius + halfCard * halfCard);
  double get fanBottom =>
      (fanRadius - fanHeight) * math.cos(_halfArc) -
      halfCard * math.sin(_halfArc);
  Offset get pivot => Offset(w / 2, h * .50 + (fanTop + fanBottom) / 2);
  double get firstEdge => -_halfArc;
  double get spacing => 2 * _halfArc / math.max(1, count - 1);
  bool inFan(Offset p) {
    final v = p - pivot;
    if (v.distance > fanTop + 2 || -v.dy < fanBottom - 2) return false;
    final a = math.atan2(v.dx, -v.dy).clamp(-_halfArc, _halfArc);
    final local = Offset.fromDirection(v.direction - a, v.distance);
    return local.dx.abs() <= halfCard + 14 &&
        -local.dy >= fanRadius - fanHeight - 2;
  }

  double cutAt(Offset p) {
    final v = p - pivot;
    // Use the full sweep under the finger. The top card covers much of the
    // right side, so treating its left edge as the end would stick there.
    final extent =
        _halfArc + math.asin((halfCard / v.distance).clamp(0.0, 1.0));
    final fraction = .5 + math.atan2(v.dx, -v.dy) / (2 * extent);
    return (fraction * count).clamp(1.0, math.max(1.0, count - 1.0));
  }

  double get radius => side * .88 * zoom;
  double get length => side * .41 * zoom;
  double get orbit => radius - length / 2;
  Offset get hub => Offset(
    w / 2 + side * (.48 + (zoom - 1) * 1.81),
    h * .66 + side * .27 * (zoom - 1),
  );
  late final slots = order != null && order!.length == count
      ? order!
      : List.generate(count, (i) => i);
  late final number = {
    for (final (index, slot) in slots.indexed) slot: index + 1,
  };
  double direction(int i) =>
      (angle - (number[i]! - 1) * math.pi * 2 / count) % (2 * math.pi);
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
        Offset.fromDirection(c.angle, c.width * .5 - orbit * math.pi / count);
  }

  // Labels follow the exposed edge, not the center under the next card.
  double get labelShift =>
      math.pi / count - math.atan(length / (_ratio * 2 * radius));
  Offset labelPoint(int i) =>
      hub +
      Offset.fromDirection(direction(i) + labelShift, radius + side * .059);
  int? hit(Offset p, Set<int> held) {
    if (zoom > 1.04 &&
        (p - hub).distance > radius &&
        (p - hub).distance < radius + side * .1) {
      final slot =
          ((angle + labelShift - (p - hub).direction) * count / (2 * math.pi))
              .round() %
          count;
      return held.contains(slots[slot]) ? null : slots[slot];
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
    this.wave,
    this.waveTime,
    this.split,
  );
  final _Layout l;
  final _Step step;
  final ui.Image? image;
  final Set<int> held;
  final _DeckMotion deck;
  final _Move move;
  final double progress, waveTime;
  final _CutWave? wave;
  final int split;
  final _surface = Paint()..filterQuality = FilterQuality.low;
  final _edge = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xffb89b6f);
  final _paperPaint = Paint()..color = const Color(0xffeadabc);
  final _shade = Paint()..color = const Color(0x352e1c0e);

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
      final src = Rect.fromLTRB(
        tarotBackBounds.left * texture.width / tarotBackSource.width,
        tarotBackBounds.top * texture.height / tarotBackSource.height,
        tarotBackBounds.right * texture.width / tarotBackSource.width,
        tarotBackBounds.bottom * texture.height / tarotBackSource.height,
      );
      c.drawImageRect(texture, src, rect, _surface);
      c.restore();
    }
    c.drawRRect(
      shape,
      _edge
        ..color = dense ? const Color(0xffad956e) : const Color(0xffb59b70)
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
    final side = l.side;
    final gather = move == _Move.gather;
    for (final (i, card) in deck.cards.indexed) {
      final t = i / deck.cards.length;
      final depth = 1 - t;
      final double spread;
      if (move == _Move.deal) {
        spread = Curves.easeInOutCubic.transform(
          _window(progress, .14 + .14 * t, .82 + .15 * t),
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
      final base = Offset(l.w * .5, l.h * .54 + side * .10 * depth);
      final path = card.position;
      final swirl = (1 - spread) * (gather ? -1.6 : 1.85) * card.speed;
      final scattered =
          l.pile +
          Offset.fromDirection(path.direction + swirl, side * path.distance);
      final center = Offset.lerp(base, scattered, spread)!;
      final width = side * (.35 - .181 * spread);
      if (spread == 0 && i < deck.cards.length - 1) {
        final stack = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: width, height: width * _ratio),
          Radius.circular(width * .046),
        );
        c.drawRRect(
          stack,
          _paperPaint
            ..color = Color.lerp(
              const Color(0xffefe3cd),
              const Color(0xffbca989),
              depth * .65 + (i % 4 == 0 ? .18 : 0),
            )!,
        );
      } else {
        _back(c, center, (card.rotation + swirl) * spread, width, shadow: true);
      }
    }
  }

  void _fan(Canvas c) {
    final auto = move == _Move.autoCut;
    final leaving = move == _Move.depart;
    final open = auto
        ? Curves.easeOutCubic.transform(_window(progress, 0, .16))
        : 1.0;
    final release = auto
        ? _window(progress, .31, .96)
        : move == _Move.exchange
        ? progress
        : 0.0;
    final cut = wave;
    final chase = cut?.center(waveTime) ?? 0;
    final width = cut?.width(waveTime) ?? 1;
    final gap =
        (auto ? _window(progress, .19, .32) : 1.0) *
        (1 - Curves.easeInOut.transform(_window(release, .04, .62)));
    final exchange = Curves.easeInOutCubic.transform(
      _window(release, .01, .93),
    );
    final height = math.sin(
      math.pi * Curves.easeInOut.transform(_window(release, 0, 1)),
    );
    final out = leaving
        ? Curves.easeInCubic.transform(_window(progress, .78, 1))
        : 0.0;
    final w = l.fanHeight / _ratio;
    c.save();
    c.translate(l.w * 1.24 * out, l.side * .14 * out);
    void packet(int start, int end, double travel, bool below) {
      for (int i = start; i < end; i++) {
        final fraction = i / math.max(1, l.count - 1);
        final extra = cut == null
            ? 0.0
            : (1.32 * _CutWave.shift(i, chase, width) - .16 * (fraction - .5)) *
                  gap;
        final a =
            (l.firstEdge + (i + travel * exchange) * l.spacing + extra) * open;
        final normal = Offset.fromDirection(a - math.pi / 2);
        final spread =
            l.pivot +
            normal * (l.fanRadius - l.fanHeight / 2) +
            Offset(0, (below ? .114 : -.018) * l.side * height);
        final stack = Offset(
          l.w / 2,
          l.h * .54 + l.side * .10 * (1 - i / l.count),
        );
        final p = Offset.lerp(stack, spread, open)!;
        final size = ui.lerpDouble(l.side * .35, w, open)!;
        if (i == start || i == end - 1) {
          c.save();
          c.translate(p.dx, p.dy);
          c.rotate(a);
          final body = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: size,
              height: size * _ratio,
            ),
            Radius.circular(size * .045),
          );
          c.drawRRect(body.inflate(l.side * .009 * open), _shade);
          c.restore();
        }
        _back(c, p, a, size, shadow: i == start || i == end - 1, dense: true);
      }
    }

    if (release > 0 && release < 1) {
      // Bring the entire left packet forward, pass the right packet below
      // it, then land both packages at their new positions without a jump.
      packet(split, l.count, -split.toDouble(), true);
      packet(0, split, (l.count - split).toDouble(), false);
    } else {
      packet(0, l.count, 0, false);
    }
    c.restore();
    if (leaving && progress < .8) {
      final fade = _window(progress, 0, .2) * (1 - _window(progress, .56, .79));
      final paint = Paint()
        ..color = Color.fromRGBO(255, 255, 242, fade)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = l.side * .007;
      for (var i = 0; i < 8; i++) {
        final angle = math.pi * i / 4 + progress * .25;
        final pos =
            l.pile +
            Offset.fromDirection(
              angle,
              l.side * (.18 + .12 * _window(progress, 0, .45)),
            );
        final r = l.side * .021;
        c.save();
        c.translate(pos.dx, pos.dy);
        c.rotate(angle);
        final line = Path()
          ..moveTo(0, -r)
          ..lineTo(0, r)
          ..moveTo(-r * .58, -r * .65)
          ..lineTo(0, 0)
          ..lineTo(r * .56, -r * .65);
        c.drawPath(
          line,
          paint..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
        c.drawPath(line, paint..maskFilter = null);
        c.restore();
      }
    }
  }

  void _wheel(Canvas c) {
    final open = move == _Move.wheel
        ? Curves.easeInOutCubic.transform(progress)
        : 1.0;
    final start = Offset(l.w * .445, l.h * .58);
    for (final (index, i) in l.visible.indexed) {
      if (held.contains(i)) continue;
      final pose = l.card(i);
      final t = index / math.max(1, l.visible.length - 1);
      final theta = ui.lerpDouble(math.pi, l.direction(i), open)!;
      final center = Offset.lerp(
        start + Offset(0, .10 * l.side * (1 - t)),
        l.hub + Offset.fromDirection(theta, l.orbit),
        open,
      )!;
      final tilt = ui.lerpDouble(-math.pi * .63, theta - 1.5 * math.pi, open)!;
      _back(
        c,
        center,
        tilt,
        ui.lerpDouble(.355 * l.side, pose.width, open)!,
        shadow: true,
      );
      if (l.zoom > 1.04) {
        final label = TextPainter(
          text: TextSpan(
            text: '${l.number[i]}',
            style: TextStyle(
              fontSize: l.side * .030,
              color: const Color(0xff776955),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final p = l.labelPoint(i);
        c.save();
        c.translate(p.dx, p.dy);
        c.rotate(theta + l.labelShift + math.pi / 2);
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
        _fan(canvas);
      case _Step.help:
      case _Step.draw:
        _wheel(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TableArt old) => true;
}

Widget _flight(
  _Layout l,
  _Pose origin,
  double value,
  bool confirmed,
  ValueChanged<bool> decide,
) {
  // Pull the card radially free of its neighbours before straightening it.
  final out = Curves.easeOutCubic.transform(_window(value, 0, .315));
  final face = confirmed
      ? 1.0
      : Curves.easeInOutCubic.transform(_window(value, .35, .74));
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
      ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12 * face, sigmaY: 12 * face),
          child: ColoredBox(color: Color.fromRGBO(244, 233, 206, .22 * face)),
        ),
      ),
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
              child: TarotBackArt(),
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
                    .882,
                    .08,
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
                            fontSize: l.side * .048,
                            color: _ink,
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
