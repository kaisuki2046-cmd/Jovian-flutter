part of 'playful_report.dart';

/// The whole row stays a fixed touch/keyboard target while the pill moves.
class _IssueAction extends StatefulWidget {
  const _IssueAction({
    super.key,
    required this.sample,
    required this.short,
    required this.issued,
    required this.onTap,
  });

  final PlayfulSample sample;
  final bool short, issued;
  final VoidCallback onTap;

  @override
  State<_IssueAction> createState() => _IssueActionState();
}

class _IssueActionState extends State<_IssueAction>
    with SingleTickerProviderStateMixin {
  late final _buzz = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  bool _opened = false;
  bool get _isBadge => widget.sample.souvenir == '工牌';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(_IssueAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issued != widget.issued ||
        oldWidget.sample.souvenir != widget.sample.souvenir) {
      _syncMotion();
    }
  }

  void _syncMotion() {
    final active =
        _isBadge &&
        !_opened &&
        !widget.issued &&
        !synastryReduceMotion(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (active && !_buzz.isAnimating) {
      _buzz.repeat();
    } else if (!active && _buzz.isAnimating) {
      _buzz.reset();
    }
  }

  void _open() {
    _opened = true;
    _buzz.reset();
    widget.onTap();
  }

  @override
  void dispose() {
    _buzz.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sample = widget.sample;
    final accent = sample.accent;
    final (fill, ink, shadow) = switch ((_isBadge, sample.chips)) {
      (true, true) => const (
        Color(0xffb7dcff),
        Color(0xff294e78),
        Color(0xff90bee7),
      ),
      (true, false) => const (
        Color(0xffbcead6),
        Color(0xff25594e),
        Color(0xff94cfb9),
      ),
      _ => (accent, _white, const Color(0x400c2334)),
    };
    return Material(
      color: sample.wash,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: .32)),
      ),
      child: InkWell(
        key: const ValueKey('playful-issue-action'),
        borderRadius: BorderRadius.circular(16),
        onTap: _open,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: widget.short ? 6 : 8,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: ColoredBox(
                  color: _white,
                  child: Image(image: sample.picture, width: 32, height: 34),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.issued ? '搭子工牌已签发' : sample.hook,
                  style: _type(14),
                ),
              ),
              const SizedBox(width: 6),
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _buzz,
                  builder: (context, child) {
                    final wobble = math.sin(_buzz.value * 2 * math.pi);
                    return Transform.translate(
                      key: const ValueKey('playful-issue-pulse'),
                      offset: Offset(4 * wobble, 0),
                      child: Transform.rotate(
                        angle: .075 * wobble,
                        child: child,
                      ),
                    );
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(color: shadow, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          JovianIcon(
                            widget.issued
                                ? Icons.badge_outlined
                                : Icons.touch_app_rounded,
                            color: ink,
                            outlineColor: ink,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.issued ? '查看' : sample.cta,
                            style: _type(
                              15,
                              color: ink,
                              weight: FontWeight.w800,
                            ),
                          ),
                          JovianIcon(
                            Icons.chevron_right_rounded,
                            color: ink,
                            outlineColor: ink,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
