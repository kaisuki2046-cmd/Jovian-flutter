import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const tarotAspectRatio = 2 / 3;
const tarotDeckControlHeight = 48.0;
const _backAssets = 'src/features/divination/assets/tarot';
const tarotBack = '$_backAssets/star-orbit-rice-gold.png';

class TarotTableLayout {
  TarotTableLayout(
    this.width,
    this.slotCount, {
    this.extraHeight = 0,
    this.stageHeight,
  }) : cardWidth = math.min(
         (width / 3).clamp(0.0, stageHeight == null ? 132.0 : 192.0),
         (stageHeight ?? double.infinity) * .36,
       );

  final double width;
  final int slotCount;
  final double cardWidth;
  final double extraHeight;
  final double? stageHeight;

  double get cardHeight => cardWidth / tarotAspectRatio;
  double get step => math.max(22.0, cardWidth * 0.30);
  double get span => math.max(0, slotCount - 1) * step;
  double get reach =>
      (cardWidth * math.cos(math.pi / 5) + cardHeight * math.sin(math.pi / 5)) /
      2;
  double get arcDepth => cardHeight * 0.29 + extraHeight * 0.5;
  double get cardTop => (height - cardHeight - arcDepth) / 2;
  double get trackWidth => math.max(width, span + 2 * reach.ceil());
  double get maxScroll => trackWidth - width;
  double get height =>
      stageHeight ?? (cardHeight + arcDepth + 24 + extraHeight * 0.5);
  Size get cardSize => Size(cardWidth, cardHeight);

  // Store card centers in this range so a paused spread can resize with the table.
  Rect get centerBounds {
    // Include the furthest rotated corner and the visible depth of the packet.
    const maxAngle = .42;
    final depth = math.max(0, slotCount - 1) * .10 + 2;
    final insetX = math.min(
      width / 2,
      (cardWidth * math.cos(maxAngle) + cardHeight * math.sin(maxAngle)) / 2 +
          depth,
    );
    final insetY = math.min(
      height / 2,
      (cardHeight * math.cos(maxAngle) + cardWidth * math.sin(maxAngle)) / 2 +
          depth,
    );
    return Rect.fromLTRB(insetX, insetY, width - insetX, height - insetY);
  }

  Offset cardCenter(Offset normalized) {
    final bounds = centerBounds;
    return bounds.topLeft +
        Offset(bounds.width * normalized.dx, bounds.height * normalized.dy);
  }

  Offset normalizeCenter(Offset point) {
    final bounds = centerBounds;
    return Offset(
      ((point.dx - bounds.left) / math.max(bounds.width, 1)).clamp(0, 1),
      ((point.dy - bounds.top) / math.max(bounds.height, 1)).clamp(0, 1),
    );
  }

  static const initialPile = Offset(.19, .62);
  static const initialAngle = -.09;

  double center(int slot) => (trackWidth - span) / 2 + slot * step;

  ({double angle, double depth, double opacity})? pose(
    int slot,
    double scroll,
  ) {
    final distance = center(slot) - scroll - width / 2;
    final visible = width / 2 + reach - distance.abs();
    if (visible <= 0) return null;
    final ratio = (2 * distance / width).clamp(-1.0, 1.0);
    return (
      angle: ratio * math.pi / 5,
      depth: arcDepth * (1 - math.cos(ratio * math.pi / 2)),
      opacity: (visible / math.min(24.0, cardWidth * 0.22)).clamp(0.0, 1.0),
    );
  }
}

class TarotCardShape extends ShapeBorder {
  const TarotCardShape();

  static Radius corner(double width) => Radius.circular(width * .041);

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
  const TarotBackArt({super.key, this.cacheWidth, this.hoverProgress = 0});

  final int? cacheWidth;
  final double hoverProgress;

  @override
  Widget build(BuildContext context) {
    final back = Image.asset(
      tarotBack,
      fit: BoxFit.fill,
      cacheWidth: cacheWidth,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (hoverProgress <= 0) return back;
    return Stack(
      fit: StackFit.expand,
      children: [
        back,
        Opacity(
          opacity: hoverProgress * .48,
          child: Image.asset(
            '$_backAssets/star-trail-hover.webp',
            cacheWidth: cacheWidth,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}

typedef TarotCardOrigin = ({
  Rect frame,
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
    const gold = Color(0xffffcf72);
    const highlight = Color(0xfffff4d2);
    return IgnorePointer(
      key: const ValueKey('tarot-pull-flash'),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: highlight.withValues(alpha: .98 * glow),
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
              highlight.withValues(alpha: .95 * glow),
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
