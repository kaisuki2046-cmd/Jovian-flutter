import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/report_glass_surface.dart';
import '../../../ui/reading_theme.dart';

const _cardInset = 12.0;
const _headerIconSize = 26.0;
const _headerGap = 7.0;
const _chevronSlot = 16.0;
const _titleSize = 14.0;

class FortuneDashboardCard extends StatelessWidget {
  const FortuneDashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.iconColor,
    this.useMaterialIcon = false,
    this.surfaceColor,
    this.featured = false,
    this.dailyTopic = false,
    this.details,
    this.detailTitle,
  });

  final Widget title;
  final IconData icon;
  final Color? iconColor;
  final bool useMaterialIcon;
  final Color? surfaceColor;
  final Widget child;
  final bool featured;
  final bool dailyTopic;
  final Widget? details;
  final Widget? detailTitle;

  void _open(BuildContext context, Widget details) {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (context) {
          final theme = Theme.of(context);
          final background = reportBackground(theme.colorScheme);
          return Scaffold(
            backgroundColor: background,
            appBar: AppBar(
              title: detailTitle ?? title,
              surfaceTintColor: Colors.transparent,
            ),
            body: SafeArea(
              top: false,
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: jovianPageWidth),
                  child: ListView(
                    padding: jovianScrollPadding(context, jovianPagePadding),
                    children: [
                      ReportGlassSurface(
                        translucent: true,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: DefaultTextStyle.merge(
                            style: _bodyStyle(theme),
                            textAlign: TextAlign.start,
                            child: details,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static TextStyle? _bodyStyle(ThemeData theme) =>
      theme.textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.48,
        color: theme.colorScheme.onSurface,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final tinted = surfaceColor != null;
    final iconInk = iconColor ?? colors.onSurfaceVariant;
    final topicInk = dark ? const Color(0xfff2eef3) : Colors.black;
    final detail = details;
    final header = Row(
      spacing: _headerGap,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: tinted
                ? (dark ? Colors.white.withValues(alpha: .10) : surfaceColor)
                : iconInk.withValues(alpha: dark ? .18 : .10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: SizedBox.square(
            dimension: _headerIconSize,
            child: useMaterialIcon
                ? Icon(icon, color: iconInk, size: 16)
                : JovianIcon(icon, color: iconInk, size: 16),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.start,
              style: theme.textTheme.titleSmall?.copyWith(
                color: dailyTopic
                    ? topicInk
                    : (featured ? iconInk : colors.onSurface),
                fontSize: _titleSize,
                fontWeight: FontWeight.w700,
                height: 20 / _titleSize,
              ),
              child: title,
            ),
          ),
        ),
        if (detail != null)
          Align(
            // Let the arrow use the surrounding gap on narrow two-column cards.
            widthFactor: _chevronSlot / reportDetailChevronSize,
            heightFactor: 1,
            child: JovianIcon(
              Icons.chevron_right_rounded,
              color: tinted ? iconInk : colors.onSurfaceVariant,
              size: reportDetailChevronSize,
            ),
          ),
      ],
    );
    final inset = featured ? 17.0 : _cardInset;
    final content = InkWell(
      onTap: detail == null ? null : () => _open(context, detail),
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: featured ? 10 : 9,
          children: [
            header,
            DefaultTextStyle.merge(
              textAlign: TextAlign.start,
              style: dailyTopic
                  ? theme.textTheme.bodySmall?.copyWith(
                      color: topicInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    )
                  : _bodyStyle(theme),
              child: child,
            ),
          ],
        ),
      ),
    );
    if (!dark) {
      return ReportGlassSurface(translucent: true, child: content);
    }
    final corners = BorderRadius.circular(featured ? 23 : 20);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .20),
            blurRadius: featured ? 15 : 11,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: surfaceColor ?? colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(
            color: tinted
                ? Colors.white.withValues(alpha: .16)
                : colors.onSurface.withValues(alpha: .18),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }
}

class FortuneDashboardPair extends StatelessWidget {
  const FortuneDashboardPair({
    super.key,
    required this.left,
    required this.right,
    this.verticalGap = jovianCardGap,
  });

  final Widget left;
  final Widget right;
  final double verticalGap;
  static const _gap = jovianCardGap;

  // Allow room for the leading icon, four characters and a trailing chevron.
  static bool shouldStack(BuildContext context, double width) {
    const minCardWidth =
        2 * (_cardInset + _headerGap) +
        _headerIconSize +
        _chevronSlot +
        4 * _titleSize;
    const minPairWidth = 2 * minCardWidth + _gap;
    return width < MediaQuery.textScalerOf(context).scale(minPairWidth);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => shouldStack(context, bounds.maxWidth)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: verticalGap,
            children: [left, right],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                Expanded(child: left),
                Expanded(child: right),
              ],
            ),
          ),
  );
}
