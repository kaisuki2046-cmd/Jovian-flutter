import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'tarot_daylight.dart';

// The two supplied photographs stay intact. Only the printed rectangle is
// visible, so no photo background shows through on either side of a flip.
const tarotAspectRatio = 1 / 2;
const _backAssets = 'src/features/divination/assets/tarot';
const tarotBack = '$_backAssets/nocturne-back.jpg';
const tarotFace = '$_backAssets/nocturne-front.jpg';
const tarotBackImage = AssetImage(tarotBack);
const tarotFaceImage = AssetImage(tarotFace);
final tarotRingImage = ResizeImage(tarotBackImage, width: 176);

const tarotBackBounds = Rect.fromLTWH(18, 41, 436, 876);
const _faceBounds = Rect.fromLTWH(28, 20, 436, 876);
const tarotBackSource = Size(464, 917);
const _faceSource = Size(482, 922);

Rect tarotBackCrop(ui.Image image) => Rect.fromLTRB(
  tarotBackBounds.left * image.width / tarotBackSource.width,
  tarotBackBounds.top * image.height / tarotBackSource.height,
  tarotBackBounds.right * image.width / tarotBackSource.width,
  tarotBackBounds.bottom * image.height / tarotBackSource.height,
);

class TarotCardShape extends ShapeBorder {
  const TarotCardShape();

  static Radius corner(double width) => Radius.circular(width * .032);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(RRect.fromRectAndRadius(rect, corner(rect.width)));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

class TarotBackArt extends StatelessWidget {
  const TarotBackArt({super.key});

  @override
  Widget build(BuildContext context) => const _Print.back();
}

// The blank front is a print template, never the reverse of a card.
// Only the face may receive an illustration.
class TarotFaceFrame extends StatelessWidget {
  const TarotFaceFrame({super.key}) : _art = null;
  const TarotFaceFrame._illustrated(this._art);

  final Widget? _art;

  @override
  Widget build(BuildContext context) => _Print.front(_art);
}

// Use the illustration from the actual draw. Both sides of the card share the
// same coordinate system, and the entire print turns for a reversed draw.
class TarotFaceArt extends StatelessWidget {
  const TarotFaceArt({super.key, required this.cardId});
  final String cardId;

  static AssetImage imageFor(String cardId) =>
      AssetImage('$_backAssets/$cardId.jpg');

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Only the numbered suit cards have artwork down to the lower border.
    // The other scans carry an English caption below the drawing.
    final fullBleed =
        !cardId.startsWith('major-') &&
        int.tryParse(cardId.split('-').last) != null;
    // The suit number sits just below the top ink line in these scans.
    final top = switch (cardId) {
      'cups-2' ||
      'cups-6' ||
      'cups-10' ||
      'pentacles-5' ||
      'swords-3' ||
      'swords-4' ||
      'swords-knight' ||
      'wands-3' ||
      'wands-7' ||
      'major-1' ||
      'major-8' ||
      'major-9' ||
      'major-12' ||
      'major-21' => 117.0,
      'major-2' ||
      'major-3' ||
      'major-19' ||
      'pentacles-8' ||
      'wands-2' ||
      'wands-10' ||
      'swords-2' ||
      'swords-6' => 99.0,
      'cups-4' ||
      'cups-7' ||
      'cups-8' ||
      'pentacles-4' ||
      'major-7' ||
      'major-10' ||
      'major-14' ||
      'major-15' ||
      'swords-9' ||
      'wands-6' => 104.0,
      _ => 110.0,
    };
    // The High Priestess's black pillar and the outer coins are close to
    // the original trim. Keep those symbols inside the new frame.
    final shift = cardId == 'major-2' ? 6.0 : 0.0;
    final inset = switch (cardId) {
      'cups-9' || 'pentacles-6' || 'pentacles-8' || 'pentacles-10' => 6.0,
      _ => 0.0,
    };
    return TarotFaceFrame._illustrated(
      ClipPath(
        clipper: const _Window(),
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            Positioned.fromRect(
              rect: Rect.fromLTRB(
                79 + shift + inset,
                top,
                413 + shift - inset,
                fullBleed ? 732 : 785,
              ).shift(-_faceBounds.topLeft),
              child: Image(
                image: imageFor(cardId),
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                color: dark ? const Color(0x38212438) : const Color(0x0d563422),
                colorBlendMode: BlendMode.srcATop,
                excludeFromSemantics: true,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: .51,
                  transform: const _WindowLight(),
                  colors: [
                    Color(0x00231b25),
                    Color(0x09231b25),
                    dark ? const Color(0x82231b25) : const Color(0x25806a51),
                  ],
                  stops: [0, .63, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowLight extends GradientTransform {
  const _WindowLight();
  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.identity()
        ..translateByDouble(bounds.center.dx, bounds.height * .445, 0, 1)
        ..scaleByDouble(.88, 1.59, 1, 1)
        ..translateByDouble(-bounds.center.dx, -bounds.center.dy, 0, 1);
}

// Trace just inside the scrolls and ribbon in the front print. The two curls
// at each end stay in front of the illustration, even during the flip.
class _Window extends CustomClipper<Path> {
  const _Window();
  static final _outline =
      (Path()
            ..moveTo(246, 129)
            ..cubicTo(205, 126, 171, 126, 137, 134)
            ..cubicTo(101, 142, 93, 171, 101, 196)
            ..cubicTo(115, 182, 140, 192, 140, 215)
            ..cubicTo(140, 230, 129, 244, 106, 245)
            ..cubicTo(125, 303, 88, 340, 108, 382)
            ..cubicTo(112, 420, 105, 446, 95, 457)
            ..cubicTo(105, 468, 112, 496, 108, 532)
            ..cubicTo(88, 584, 124, 606, 106, 661)
            ..quadraticBezierTo(106, 677, 137, 677)
            ..quadraticBezierTo(246, 685, 355, 677)
            ..quadraticBezierTo(386, 677, 386, 661)
            ..cubicTo(368, 606, 404, 584, 384, 532)
            ..cubicTo(380, 496, 387, 468, 397, 457)
            ..cubicTo(387, 446, 380, 420, 384, 382)
            ..cubicTo(404, 340, 367, 303, 386, 245)
            ..cubicTo(363, 244, 352, 230, 352, 215)
            ..cubicTo(352, 192, 377, 182, 391, 196)
            ..cubicTo(399, 171, 391, 142, 355, 134)
            ..cubicTo(321, 126, 287, 126, 246, 129)
            ..close())
          .shift(-_faceBounds.topLeft);
  @override
  Path getClip(Size size) => _outline;
  @override
  bool shouldReclip(_Window oldClipper) => false;
}

class _Print extends StatelessWidget {
  const _Print.back()
    : plate = tarotBackImage,
      rect = tarotBackBounds,
      source = tarotBackSource,
      inset = null;

  const _Print.front(this.inset)
    : plate = tarotFaceImage,
      rect = _faceBounds,
      source = _faceSource;

  final AssetImage plate;
  final Rect rect;
  final Size source;
  final Widget? inset;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final image = Image(
      image: plate,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    return RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: rect.width,
          height: rect.height,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -rect.left,
                top: -rect.top,
                width: source.width,
                height: source.height,
                child: dark ? image : TarotDaylight.print(image),
              ),
              if (inset != null) Positioned.fill(child: inset!),
            ],
          ),
        ),
      ),
    );
  }
}

typedef TarotCardOrigin = ({
  Rect frame,
  Rect homeFrame,
  Offset velocity,
  double homeAngle,
  double angle,
  double opacity,
  double? pullFlash,
});

const tarotPullFlashSeconds = .34;

class TarotPullFlash extends StatelessWidget {
  const TarotPullFlash({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    if (progress >= 1) return const SizedBox.shrink();
    final glow = Curves.easeOutQuad.transform(1 - progress);
    final sweep = .12 + .76 * progress;
    const gold = Color(0xffdab883);
    const highlight = Color(0xffffedcb);
    return IgnorePointer(
      key: const ValueKey('tarot-pull-flash'),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: highlight.withValues(alpha: .65 * glow),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: gold.withValues(alpha: .36 * glow),
              blurRadius: 13,
              spreadRadius: 1.5,
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              gold.withValues(alpha: .06 * glow),
              gold.withValues(alpha: .40 * glow),
              highlight.withValues(alpha: .46 * glow),
              gold.withValues(alpha: .51 * glow),
              gold.withValues(alpha: .06 * glow),
            ],
            stops: [
              (sweep - .34).clamp(0.0, 1.0),
              (sweep - .13).clamp(0.0, 1.0),
              sweep,
              (sweep + .13).clamp(0.0, 1.0),
              (sweep + .34).clamp(0.0, 1.0),
            ],
          ),
        ),
      ),
    );
  }
}

class TarotPileArt extends StatelessWidget {
  const TarotPileArt({super.key, required this.count, required this.cardWidth});

  final int count;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    final layers = math.min(count - 1, 5);
    final depth = (count - 1) * .10;
    final colors = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        for (var layer = layers; layer > 0; layer--)
          Transform.translate(
            offset: Offset(.35, .94) * (depth * layer / layers),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  TarotCardShape.corner(cardWidth),
                ),
                border: Border.all(color: colors.outline.withValues(alpha: .7)),
                color: colors.surfaceContainerHighest,
              ),
            ),
          ),
        Material(
          elevation: 2,
          shape: const TarotCardShape(),
          clipBehavior: Clip.antiAlias,
          child: const TarotBackArt(),
        ),
      ],
    );
  }
}
