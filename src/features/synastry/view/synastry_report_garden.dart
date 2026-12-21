part of 'synastry_night_scene.dart';

/// A new reading looks through the glass at the actual pond. A full-page
/// archive has no pond beneath it, so supply the illustration only there.
class SynastryReportGarden extends StatelessWidget {
  const SynastryReportGarden({
    super.key,
    required this.fromHistory,
    required this.child,
  });

  final bool fromHistory;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glass = ClipRect(
      child: BackdropFilter(
        key: const ValueKey('playful-report-glass'),
        filter: frostedGlassBlur,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x8027204a),
                Color(0x38efedff),
                Color(0x46fff8ff),
                Color(0x38d0c8ff),
              ],
              stops: [0, .16, .65, 1],
            ),
          ),
          child: child,
        ),
      ),
    );
    // Lift the dimmed pond inside the dialog without tinting the report itself.
    if (!fromHistory) {
      return ColoredBox(color: const Color(0x20ffffff), child: glass);
    }
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xff333052),
        image: DecorationImage(
          image: AssetImage(SynastryPlayfulGarden.asset),
          fit: BoxFit.fill,
        ),
      ),
      child: glass,
    );
  }
}
