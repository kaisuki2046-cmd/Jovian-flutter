import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'tarot_daylight.dart';

const tarotAspectRatio = 1 / 2;
const _tarotAssets = 'src/features/divination/assets/tarot';
const tarotBack = '$_tarotAssets/nocturne-back.jpg';
const tarotBackImage = AssetImage(tarotBack);
final tarotRingImage = ResizeImage(tarotBackImage, width: 176);

const tarotBackBounds = Rect.fromLTWH(18, 41, 436, 876);
const tarotBackSource = Size(464, 917);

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
  const TarotBackArt({super.key, this.cool = false});
  final bool cool;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const rect = tarotBackBounds;
    final image = Image(
      image: tarotBackImage,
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
                width: tarotBackSource.width,
                height: tarotBackSource.height,
                child: dark ? image : TarotDaylight.print(image, cool: cool),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The blue prints include the engraving. The caller rotates the complete card.
class TarotFaceArt extends StatelessWidget {
  const TarotFaceArt({super.key, required this.cardId});

  final String cardId;

  static AssetImage imageFor(String cardId) =>
      AssetImage('$_tarotAssets/blue/$cardId.webp');

  @override
  Widget build(BuildContext context) => Image(
    image: imageFor(cardId),
    fit: BoxFit.fill,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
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
