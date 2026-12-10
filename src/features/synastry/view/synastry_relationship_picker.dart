import 'package:material_ui/material_ui.dart';

import '../../../ui/choice_glass.dart';
import '../../../ui/interface_language.dart';
import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';

class SynastryRelationshipPicker extends StatelessWidget {
  const SynastryRelationshipPicker({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final Set<SynastryRelationship> selected;
  final ValueChanged<SynastryRelationship>? onToggle;

  static const _icons = {
    SynastryRelationship.family: Icons.people_outline_rounded,
    SynastryRelationship.friendship: Icons.handshake_outlined,
    SynastryRelationship.romance: Icons.favorite_border_rounded,
    SynastryRelationship.collaboration: Icons.work_outline_rounded,
  };

  @override
  Widget build(BuildContext context) => ChoiceGlass.frosted(
    key: const ValueKey('synastry-relationship-glass'),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Semantics(
        label: context.uiLabel('选择关系'),
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            for (final edition in SynastryEdition.choices)
              Expanded(child: _option(context, edition.relationship)),
          ],
        ),
      ),
    ),
  );

  Widget _option(BuildContext context, SynastryRelationship relationship) {
    final theme = Theme.of(context);
    final isSelected = selected.contains(relationship);
    final (ink, glow) = synastryConnectionColors(theme, relationship);
    final foreground = isSelected ? ink : theme.colorScheme.onSurfaceVariant;
    final fill = isSelected ? glow.withValues(alpha: .27) : Colors.transparent;
    return Semantics(
      toggled: isSelected,
      child: TextButton(
        key: ValueKey(('synastry-relationship-option', relationship)),
        onPressed: onToggle == null ? null : () => onToggle!(relationship),
        style: TextButton.styleFrom(
          foregroundColor: foreground,
          backgroundColor: fill,
          disabledBackgroundColor: fill,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          animationDuration: Duration.zero,
          splashFactory: NoSplash.splashFactory,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(_icons[relationship], size: 20),
                    Flexible(
                      child: UiText(
                        relationship.label,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isSelected)
              const PositionedDirectional(
                end: 0,
                child: Icon(Icons.check_rounded, size: 17),
              ),
          ],
        ),
      ),
    );
  }
}
