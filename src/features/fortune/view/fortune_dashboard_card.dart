import 'package:material_ui/material_ui.dart';

import '../../../ui/report_glass_surface.dart';
import '../../../ui/theme.dart';

class FortuneDashboardCard extends StatelessWidget {
  const FortuneDashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.iconColor,
    this.surfaceColor,
    this.featured = false,
    this.details,
    this.detailTitle,
  });

  final Widget title;
  final IconData icon;
  final Color? iconColor;
  final Color? surfaceColor;
  final Widget child;
  final bool featured;
  final Widget? details;
  final Widget? detailTitle;

  void _open(BuildContext context, Widget details) {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (context) {
          final theme = Theme.of(context);
          final scale = jovianPageScale(context);
          return Scaffold(
            appBar: AppBar(
              title: detailTitle ?? title,
              centerTitle: true,
              toolbarHeight: 64 * scale,
              titleTextStyle: theme.textTheme.titleLarge?.copyWith(
                fontSize: 26 * scale,
                fontWeight: FontWeight.w600,
              ),
            ),
            body: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: jovianPageWidth),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                    children: [
                      ReportGlassSurface(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: DefaultTextStyle.merge(
                            style: _bodyStyle(theme),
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
    final fill =
        surfaceColor ?? (dark ? colors.surfaceContainerLow : Colors.white);
    final iconInk = iconColor ?? colors.onSurfaceVariant;
    final detail = details;
    final header = Row(
      spacing: 7,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: tinted
                ? Colors.white.withValues(alpha: dark ? .10 : .62)
                : iconInk.withValues(alpha: dark ? .18 : .10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: SizedBox.square(
            dimension: 26,
            child: Icon(icon, color: iconInk, size: 16),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.titleSmall?.copyWith(
                color: featured ? iconInk : colors.onSurface,
                fontSize: featured ? 13 : 14,
                fontWeight: FontWeight.w700,
              ),
              child: title,
            ),
          ),
        ),
        if (detail != null)
          Icon(
            Icons.chevron_right_rounded,
            color: colors.onSurfaceVariant,
            size: 16,
          ),
      ],
    );
    final inset = featured ? 17.0 : 12.0;
    final corners = BorderRadius.circular(featured ? 23 : 20);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .20 : .055),
            blurRadius: featured ? 15 : 11,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(
            color: tinted
                ? Colors.white.withValues(alpha: dark ? .16 : .65)
                : colors.onSurface.withValues(alpha: dark ? .18 : .07),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: detail == null ? null : () => _open(context, detail),
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: featured ? 10 : 9,
              children: [
                header,
                DefaultTextStyle.merge(style: _bodyStyle(theme), child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FortuneDashboardPair extends StatelessWidget {
  const FortuneDashboardPair({
    super.key,
    required this.left,
    required this.right,
    this.staggered = false,
  });

  final Widget left;
  final Widget right;
  final bool staggered;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) =>
        bounds.maxWidth < MediaQuery.textScalerOf(context).scale(270)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [left, right],
          )
        : staggered
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: [
              Expanded(flex: 6, child: left),
              Expanded(flex: 5, child: right),
            ],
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
