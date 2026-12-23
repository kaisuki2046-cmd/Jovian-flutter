import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../../../../ui/jovian_icon.dart';

/// A fixed header and a bounded work area, shared by both ritual stages.
class RitualDialog extends StatelessWidget {
  const RitualDialog({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.onClose,
    required this.child,
    required this.background,
    this.titleOpacity = kAlwaysCompleteAnimation,
  });

  final String title, closeLabel;
  final VoidCallback onClose;
  final Widget background, child;
  final Animation<double> titleOpacity;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      key: const ValueKey('guide-ritual-surface'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          child: Row(
            children: [
              const SizedBox(width: 48),
              Expanded(
                child: Semantics(
                  container: true,
                  header: true,
                  child: FadeTransition(
                    opacity: titleOpacity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: UiText(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 48,
                child: IconButton(
                  tooltip: context.uiLabel(closeLabel),
                  style: IconButton.styleFrom(overlayColor: Colors.transparent),
                  icon: const JovianIcon(Icons.close),
                  onPressed: onClose,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
    return SafeArea(
      child: Dialog(
        key: const ValueKey('guide-ritual-dialog'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 900),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [background, content]),
      ),
    );
  }
}
