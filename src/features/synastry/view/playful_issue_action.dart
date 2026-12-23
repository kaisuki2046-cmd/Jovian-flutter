part of 'playful_report.dart';

/// The whole row is a single touch/keyboard target. Only the seal action
/// moves, in short bursts with no frame work between them.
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
    duration: const Duration(milliseconds: 420),
  );
  Timer? _pause;
  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  @override
  void didUpdateWidget(_IssueAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issued != widget.issued) _schedule();
  }

  void _schedule() {
    _pause?.cancel();
    _buzz.reset();
    if (_opened ||
        widget.issued ||
        widget.sample.souvenir != '工牌' ||
        synastryReduceMotion(context) ||
        !TickerMode.valuesOf(context).enabled ||
        ModalRoute.isCurrentOf(context) == false)
      return;
    _pause = Timer(const Duration(milliseconds: 850), _pulse);
  }

  void _pulse() {
    _buzz.forward(from: 0);
    _pause = Timer(const Duration(milliseconds: 2600), _pulse);
  }

  void _open() {
    _opened = true;
    _pause?.cancel();
    _buzz.reset();
    widget.onTap();
  }

  @override
  void dispose() {
    _pause?.cancel();
    _buzz.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sample = widget.sample;
    final accent = sample.accent;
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
              AnimatedBuilder(
                animation: _buzz,
                builder: (context, child) {
                  final t = _buzz.value;
                  final wobble =
                      math.sin(t * math.pi * 6) * math.sin(t * math.pi);
                  return Transform.translate(
                    key: const ValueKey('playful-issue-pulse'),
                    offset: Offset(2.6 * wobble, 0),
                    child: Transform.rotate(angle: .058 * wobble, child: child),
                  );
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(color: Color(0x400c2334), offset: Offset(0, 2)),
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
                          color: _white,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.issued ? '查看' : sample.cta,
                          style: _type(
                            15,
                            color: _white,
                            weight: FontWeight.w800,
                          ),
                        ),
                        const JovianIcon(
                          Icons.chevron_right_rounded,
                          color: _white,
                          size: 16,
                        ),
                      ],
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
