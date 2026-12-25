part of 'jelly_wardrobe.dart';

extension _Earpiece on JellyOutfit {
  JellyOutfit withEars(JellyEars piece) =>
      (clothes: clothes, hat: hat, ears: piece, tone: tone);
}

class _ZodiacEntry extends StatelessWidget {
  const _ZodiacEntry({required this.gift, required this.onTap});
  final JellyEars? gift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final clip = gift ?? JellyEars.aries;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        foregroundColor: dark
            ? const Color(0xfff1eeff)
            : const Color(0xff484271),
        backgroundColor: Colors.white.withValues(alpha: dark ? .12 : .68),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRect(
            child: CustomPaint(
              size: const Size(25, 30),
              painter: JellyOutfitPainter(
                plainJelly.withEars(clip),
                crop: switch (clip) {
                  JellyEars.libra => const Rect.fromLTRB(0, 190, 152, 470),
                  JellyEars.capricorn => const Rect.fromLTRB(0, 100, 152, 375),
                  JellyEars.taurus ||
                  JellyEars.virgo => const Rect.fromLTRB(0, 134, 152, 360),
                  JellyEars.pisces ||
                  JellyEars.aquarius => const Rect.fromLTRB(0, 149, 152, 399),
                  _ => const Rect.fromLTRB(0, 155, 152, 365),
                },
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            context.uiLabel('星座耳机装饰'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
    );
  }
}

class _ZodiacGallery extends StatefulWidget {
  const _ZodiacGallery({
    required this.draft,
    required this.gift,
    required this.onBack,
  });
  final JellyOutfit draft;
  final JellyEars? gift;
  final VoidCallback onBack;

  @override
  State<_ZodiacGallery> createState() => _ZodiacGalleryState();
}

class _ZodiacGalleryState extends State<_ZodiacGallery> {
  // Trying on a different sign never changes the saved look or the grant.
  JellyEars? trial;

  @override
  Widget build(BuildContext context) {
    final gift = widget.gift;
    final shown = trial ?? gift ?? JellyEars.aries;
    final owned = gift == shown;
    final outfit = widget.draft.withEars(shown);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? const Color(0xffc9c1ff) : const Color(0xff6657a6);
    final background = dark ? const Color(0xff222236) : const Color(0xfffcfbff);
    final wash = Color.lerp(background, shown.tint!, dark ? .28 : .22)!;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 850),
        child: LayoutBuilder(
          builder: (context, space) {
            final compact = space.maxHeight < 680;
            final columns = compact ? 4 : 3;
            final gap = compact ? 6.0 : 8.0;
            final width = (space.maxWidth - 32 - (columns - 1) * gap) / columns;
            final height = (space.maxHeight * .235).clamp(82.0, 195.0);
            final tileHeight =
                ((space.maxHeight - height - 166) / (12 ~/ columns) - gap)
                    .clamp(83.0, 130.0);
            return ColoredBox(
              color: background,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [wash, background],
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: context.uiLabel('返回衣橱'),
                              icon: const Icon(Icons.arrow_back_rounded),
                              onPressed: widget.onBack,
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  context.uiLabel('星座耳机装饰'),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            CloseButton(style: PopupCloseButton.style),
                          ],
                        ),
                        SizedBox(
                          height: height,
                          child: JellyAssistant(
                            outfit: outfit,
                            ambientMotion: false,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              context.uiLabel(shown.sign!),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: owned
                                    ? accent.withValues(alpha: .15)
                                    : wash,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                child: Text(
                                  context.uiLabel(owned ? '已获得' : '试戴'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: owned ? accent : null,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(
                        context,
                      ).copyWith(scrollbars: false),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final clip in JellyEars.zodiac)
                              SizedBox(
                                width: width - .1,
                                height: tileHeight,
                                child: _SignTile(
                                  clip: clip,
                                  selected: shown == clip,
                                  owned: clip == gift,
                                  onTap: () => setState(() => trial = clip),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: gift == null
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                context.uiLabel('确认太阳星座后，自动获得对应耳机装饰'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 46),
                                backgroundColor: accent,
                                foregroundColor: dark
                                    ? background
                                    : Colors.white,
                              ),
                              onPressed: owned
                                  ? () => Navigator.pop(context, outfit)
                                  : () => setState(() => trial = null),
                              child: Text(
                                context.uiLabel(owned ? '戴上并保存' : '试戴我的星座'),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// A static portrait shares the original asset texture across twelve tiles.
// Only the large preview needs the interactive face and motion controllers.
class _SignTile extends StatelessWidget {
  const _SignTile({
    required this.clip,
    required this.owned,
    required this.selected,
    required this.onTap,
  });
  final JellyEars clip;
  final bool owned;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = clip.tint!;
    final accent = dark ? const Color(0xffcec5ff) : const Color(0xff7161b3);
    final base = dark ? const Color(0xff2e2e42) : Colors.white;
    final radius = BorderRadius.circular(18);
    return Semantics(
      selected: selected,
      button: true,
      value: context.uiLabel(owned ? '已获得' : '试戴'),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('jelly-sign-${clip.name}'),
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? accent : Colors.transparent,
                width: 1.8,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(base, tint, selected ? .33 : .22)!,
                  Color.lerp(base, tint, .08)!,
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 5, 4, 6),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  foregroundPainter: JellyOutfitPainter(
                                    plainJelly.withEars(clip),
                                  ),
                                  child: const Image(
                                    image: JellyAssistant.portrait,
                                    excludeFromSemantics: true,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            context.uiLabel(clip.sign!),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (owned)
                  Positioned(
                    right: 5,
                    top: 5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(Icons.check_rounded, size: 12, color: base),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
