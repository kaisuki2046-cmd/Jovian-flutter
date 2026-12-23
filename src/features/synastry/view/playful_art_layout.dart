part of 'playful_report.dart';

/// All positions are in journal units, relative to the white print. The
/// journal scales as one piece, including on the exported poster.
class _ArtLayout {
  const _ArtLayout(
    this.speech,
    this.onRight, {
    this.docked = false,
    this.subjectFit = 1,
  });
  final double subjectFit;
  final bool docked;
  double get extra => math.max(0, speech.bottom + 6 - _printSize.height);
  final Rect speech;
  final bool onRight;
}

const _printSize = Size(280, 295);
const _asideWidth = 114.0;
const _hintHeight = 25.0;

double _asideHeight(List<String> lines) {
  // Reserve the tallest line in this particular story so changing the
  // dialogue cannot move the picture or the tap target.
  final painter = TextPainter(textDirection: TextDirection.ltr);
  var height = 60.0;
  for (final line in lines) {
    painter.text = TextSpan(text: line, style: _type(14.5));
    painter.layout(maxWidth: _asideWidth - 24);
    height = math.max(height, painter.height.ceilToDouble() + 24);
  }
  painter.dispose();
  return height + _hintHeight;
}

double _zoom(PlayfulSample s) => s.drawing == null
    ? 1.07
    : s.drawing!.segmented
    ? 1.11
    : 1;

_ArtLayout _placeArt(PlayfulSample sample, DrawingAnalysis? analysis) {
  final zoom = _zoom(sample);
  final lines = sample.lines;
  final wide = sample.drawing?.wide ?? sample.chips;
  final paper = Offset.zero & _printSize;
  final height = _asideHeight(lines);
  Rect speech(bool right, double y, double scale) => Rect.fromLTWH(
    right ? paper.width - _asideWidth * scale - 10 : 10,
    y,
    _asideWidth * scale,
    height * scale,
  );
  if (analysis == null) {
    return _ArtLayout(speech(!wide, paper.bottom - height - 6, 1), !wide);
  }

  final fit = applyBoxFit(BoxFit.contain, analysis.size, paper.size);
  var image = Alignment.center.inscribe(fit.destination * zoom, paper);
  double covered(Rect region) {
    if (region.isEmpty) return 0;
    return analysis.coverage(
      Rect.fromLTRB(
        (region.left - image.left) / image.width,
        (region.top - image.top) / image.height,
        (region.right - image.left) / image.width,
        (region.bottom - image.top) / image.height,
      ),
    );
  }

  // Protect a cutout reaching into the corner (e.g. a bird's head). Fit it
  // once from the bottom edge so the size slider never shifts the drawing.
  final seal = _sealBounds(_maxSealSide).shift(-_printOrigin).inflate(4);
  var subjectFit = 1.0;
  if (sample.drawing?.segmented == true && covered(seal.intersect(paper)) > 0) {
    final firstMark = image.top + image.height * analysis.inkBounds.top;
    if (firstMark < seal.bottom) {
      subjectFit = (paper.height - seal.bottom) / (paper.height - firstMark);
      image = Rect.fromCenter(
        center:
            paper.bottomCenter +
            (image.center - paper.bottomCenter) * subjectFit,
        width: image.width * subjectFit,
        height: image.height * subjectFit,
      );
    }
  }
  final core = Alignment.center.inscribe(
    fit.destination * (.54 * subjectFit),
    image,
  );
  final features = analysis.expression;
  final focus = features == null
      ? Rect.zero
      : Rect.fromLTWH(
          image.left + features.left * image.width,
          image.top + features.top * image.height,
          features.width * image.width,
          features.height * image.height,
        ).inflate(features.width * image.width * .28);
  late _ArtLayout best;
  // Include the tail, stars and the full tap hint. A small second face
  // must be protected even if the eye-pair estimate only found the first.
  var hasClearSpot = false;
  var bestScore = double.infinity;
  void consider(bool right, double y, double scale) {
    final box = speech(right, y, scale);
    final hint = Rect.fromLTWH(
      box.center.dx - 49 * scale,
      box.bottom - _hintHeight * scale,
      98 * scale,
      _hintHeight * scale,
    );
    final body = Rect.fromLTRB(
      box.left - 3,
      box.top + 5,
      box.right + 3,
      hint.top,
    );
    // Keep edges available on dense photos. Strong contours and features in
    // the central region are substantially more expensive to cover.
    final clear =
        covered(box.inflate(7)) == 0 && !box.inflate(7).overlaps(focus);
    if (hasClearSpot && !clear) return;
    final score =
        (scale < 1 ? .009 : 0) +
        20 * (covered(body.intersect(focus)) + covered(hint.intersect(focus))) +
        covered(body) +
        covered(hint) +
        5 * (covered(body.intersect(core)) + covered(hint.intersect(core)));
    if ((clear && !hasClearSpot) || score < bestScore) {
      hasClearSpot = clear;
      bestScore = score;
      best = _ArtLayout(box, right, subjectFit: subjectFit);
    }
  }

  // Prefer the regular speech size whenever there is room.
  for (final scale in const [1.0, .86]) {
    final bottom = paper.bottom - height * scale - 6;
    for (final right in [!wide, wide]) {
      // Reserve the full adjustment range so dragging never moves the dialogue.
      final top = right ? seal.bottom : 29.0;
      if (right && bottom < top) continue;
      consider(right, bottom, scale);
      for (var y = top; y < bottom; y += 4) {
        consider(right, y, scale);
      }
    }
    if (hasClearSpot) break;
  }
  if (hasClearSpot || sample.drawing == null) return best;
  // Crowded prints: anchor both controls below the last mark. Grow only
  // the paper below the image. Reuse any bottom margin already available.
  final lastMark = image.top + image.height * analysis.inkBounds.bottom;
  const rowHeight = 60.0;
  final top = math.max(
    paper.bottom - rowHeight - 6,
    math.min(lastMark + 4, paper.bottom + 4),
  );
  return _ArtLayout(
    Rect.fromLTWH(14, top, 256, rowHeight),
    false,
    docked: true,
    subjectFit: subjectFit,
  );
}
