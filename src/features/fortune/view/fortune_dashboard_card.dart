import 'package:material_ui/material_ui.dart';

import '../../../ui/theme.dart';

enum FortuneCardTone {
  butter(0xfff7e9b9, 0xff725319),
  aqua(0xffcaeae6, 0xff1f6764),
  coral(0xfff6d7d1, 0xff984a5d),
  lime(0xffddeac8, 0xff4c6335),
  periwinkle(0xffdce3f9, 0xff435c9b),
  apricot(0xfff7dfc5, 0xff815025),
  mint(0xffd5e9dc, 0xff35674c),
  lavender(0xffeadcf4, 0xff735393),
  orchid(0xffebdaef, 0xff7a4e80);

  const FortuneCardTone(this._paper, this._ink);

  final int _paper;
  final int _ink;

  Color get paper => Color(_paper);
  Color get ink => Color(_ink);
}

class FortuneDashboardCard extends StatelessWidget {
  const FortuneDashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.tone,
    this.paper,
    this.accent,
    this.featured = false,
    this.details,
  }) : _showHeader = true;

  const FortuneDashboardCard._reading({
    required this.title,
    required this.icon,
    required this.child,
    required this.tone,
    required this.paper,
    required this.accent,
  }) : _showHeader = false,
       featured = false,
       details = null;

  final Widget title;
  final IconData icon;
  final Widget child;
  final FortuneCardTone? tone;
  final Color? paper;
  final Color? accent;
  final bool featured;
  final Widget? details;
  final bool _showHeader;

  void _open(BuildContext context, Widget details) {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (context) {
          final theme = Theme.of(context);
          final scale = jovianPageScale(context);
          return Scaffold(
            appBar: AppBar(
              title: title,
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
                      FortuneDashboardCard._reading(
                        title: title,
                        icon: icon,
                        tone: tone,
                        paper: paper,
                        accent: accent,
                        child: details,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final tint = paper ?? tone?.paper;
    final accent = this.accent ?? tone?.ink ?? colors.onSurfaceVariant;
    final titleInk = dark ? Color.lerp(accent, colors.onSurface, .68)! : accent;
    final surface = tint == null
        ? dark
              ? colors.surfaceContainerLow
              : Colors.white
        : Color.alphaBlend(
            tint.withValues(alpha: dark ? .14 : .66),
            colors.surface,
          );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(featured ? 25 : 21),
      side: BorderSide(color: accent.withValues(alpha: dark ? .18 : .10)),
    );
    final detail = details;
    final header = Row(
      spacing: 8,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: accent.withValues(alpha: dark ? .18 : .11),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SizedBox.square(
            dimension: 28,
            child: Icon(icon, color: titleInk, size: 16),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.titleSmall?.copyWith(
                color: featured ? titleInk : colors.onSurface,
                fontSize: featured ? 13 : 14,
                fontWeight: FontWeight.w700,
              ),
              child: title,
            ),
          ),
        ),
        if (detail != null)
          Icon(Icons.arrow_outward_rounded, color: titleInk, size: 15),
      ],
    );
    final inset = featured ? 17.0 : 12.0;
    return Material(
      color: surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: featured
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    surface,
                    Color.alphaBlend(
                      accent.withValues(alpha: dark ? .16 : .11),
                      surface,
                    ),
                  ],
                ),
              )
            : null,
        child: InkWell(
          onTap: detail == null ? null : () => _open(context, detail),
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: featured ? 13 : 9,
              children: [
                if (_showHeader) header,
                DefaultTextStyle.merge(
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    height: 1.48,
                    color: colors.onSurface,
                  ),
                  child: child,
                ),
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
