import 'package:material_ui/material_ui.dart';

import 'synastry_orb_field.dart' show synastryReduceMotion;

/// Both pages stay mounted to preserve selections and entered information.
class SynastryModes extends StatelessWidget {
  const SynastryModes({
    super.key,
    required this.progress,
    required this.people,
    required this.objects,
  });

  final AnimationController progress;
  final Widget people;
  final Widget objects;

  @override
  Widget build(BuildContext context) {
    final position = progress;
    final reduced = synastryReduceMotion(context);
    return AnimatedBuilder(
      animation: position,
      builder: (context, _) {
        final t = position.value;
        Widget page(Widget child, double presence, int direction) {
          final hidden = presence == 0;
          final transitioning = presence < 1;
          final opacity = reduced
              ? presence
              : Curves.easeInOutSine.transform(
                  ((presence - .18) / .64).clamp(0.0, 1.0),
                );
          return Offstage(
            offstage: hidden,
            child: TickerMode(
              // Freeze ambient motion until the active scene settles.
              enabled: !transitioning,
              child: IgnorePointer(
                ignoring: transitioning,
                child: ExcludeFocus(
                  excluding: transitioning,
                  child: ExcludeSemantics(
                    excluding: transitioning,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.translate(
                        offset: Offset(
                          reduced ? 0 : direction * (1 - presence) * 32,
                          0,
                        ),
                        child: RepaintBoundary(child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [page(people, 1 - t, -1), page(objects, t, 1)],
        );
      },
    );
  }
}
