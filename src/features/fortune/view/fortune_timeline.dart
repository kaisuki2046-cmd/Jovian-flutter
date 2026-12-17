import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';

enum FortuneTimelineTone {
  butter(0xfff9e9a9, 0xff6e5520),
  aqua(0xffc3eae9, 0xff23656a),
  coral(0xfff6cbbf, 0xff8c4237),
  lime(0xffdfeab8, 0xff4b612b),
  periwinkle(0xffcdd8f7, 0xff40558d),
  apricot(0xfff5d8a8, 0xff785020),
  mint(0xffccebd4, 0xff2e6648),
  lavender(0xffdfcef6, 0xff634785),
  orchid(0xffedcce5, 0xff79405e);

  const FortuneTimelineTone(this._paper, this._ink);

  final int _paper;
  final int _ink;

  Color get paper => Color(_paper);
  Color get ink => Color(_ink);
}

class FortuneTimelineItem {
  const FortuneTimelineItem({
    required this.icon,
    required this.title,
    required this.child,
    this.tone,
    this.featured = false,
    this.minimumMarkerHeight = 46,
    this.markerCoverage = .60,
    this.gapAfter = 22,
  });

  final IconData icon;
  final Widget title;
  final Widget child;
  final FortuneTimelineTone? tone;
  final bool featured;
  final double minimumMarkerHeight;
  final double markerCoverage;
  final double gapAfter;
}

class FortuneTimeline extends StatelessWidget {
  const FortuneTimeline({
    super.key,
    required this.accent,
    required this.paper,
    required this.items,
  });

  final Color accent;
  final Color paper;
  final List<FortuneTimelineItem> items;

  static const _railWidth = 46.0;
  static const _maximumMarkerHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? Color.lerp(accent, Colors.white, .55)! : accent;
    final featuredPaper = Color.lerp(paper, accent, .22)!;
    final defaultMarkerInk = Color.lerp(accent, Colors.black, .25)!;

    Color connectorTint(FortuneTimelineItem item) {
      final itemInk = item.tone?.ink ?? accent;
      final tint = dark ? Color.lerp(itemInk, Colors.white, .55)! : itemInk;
      return tint.withValues(alpha: dark ? .58 : .44);
    }

    Widget row(int index, FortuneTimelineItem item) {
      final last = index == items.length - 1;
      final gap = last ? 0.0 : item.gapAfter;
      final markerPaper =
          item.tone?.paper ?? (item.featured ? featuredPaper : paper);
      final markerInk = item.tone?.ink ?? defaultMarkerInk;
      return Stack(
        children: [
          if (!last)
            PositionedDirectional(
              start: (_railWidth - 1.5) / 2,
              width: 1.5,
              top: _railWidth / 2,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      connectorTint(item),
                      connectorTint(items[index + 1]),
                    ],
                  ),
                ),
              ),
            ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: gap,
            width: _railWidth,
            child: LayoutBuilder(
              builder: (context, bounds) {
                final height = (bounds.maxHeight * item.markerCoverage)
                    .clamp(item.minimumMarkerHeight, _maximumMarkerHeight)
                    .toDouble();
                return Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    key: ValueKey(('fortune-timeline-marker', index)),
                    width: _railWidth,
                    height: height,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: markerPaper,
                        borderRadius: BorderRadius.circular(_railWidth / 2),
                      ),
                      child: Center(
                        child: JovianIcon(
                          item.icon,
                          color: markerInk,
                          size: item.featured ? 23 : 21,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: _railWidth + 14,
              bottom: gap,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: item.minimumMarkerHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: item.featured ? 4 : 6,
                  children: [
                    Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: item.featured
                            ? theme.textTheme.labelLarge?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w700,
                              )
                            : theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        child: item.title,
                      ),
                    ),
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.65,
                        color: colors.onSurface,
                      ),
                      child: item.child,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final (index, item) in items.indexed) row(index, item)],
    );
  }
}
