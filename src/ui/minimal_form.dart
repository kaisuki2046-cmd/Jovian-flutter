import 'package:material_ui/material_ui.dart';

Color formBackground(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? Theme.of(context).scaffoldBackgroundColor
    : Colors.white;

Color _line(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? Colors.white12
    : const Color(0xffe6e9ef);

TextStyle formNoteStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 13,
      height: 1.45,
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xffb5bbc6)
          : const Color(0xff687184),
    );

// The reading theme paints a glass layer behind buttons. Keep these rows flat.
Widget _plainLayer(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) => child ?? const SizedBox.shrink();

ButtonStyle formActionStyle(BuildContext context) => FilledButton.styleFrom(
  backgroundColor: const Color(0xff426bc5),
  foregroundColor: Colors.white,
  disabledBackgroundColor: Theme.of(
    context,
  ).colorScheme.onSurface.withValues(alpha: .10),
  disabledForegroundColor: Theme.of(
    context,
  ).colorScheme.onSurface.withValues(alpha: .45),
  elevation: 0,
  minimumSize: const Size(48, 54),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: Theme.of(
    context,
  ).textTheme.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
).copyWith(backgroundBuilder: _plainLayer);

InputDecoration formInput(BuildContext context, String label) {
  final border = UnderlineInputBorder(
    borderSide: BorderSide(color: _line(context)),
  );
  return InputDecoration(
    labelText: label,
    filled: false,
    border: border,
    enabledBorder: border,
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: Color(0xff426bc5), width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 14),
  );
}

class FormRule extends StatelessWidget {
  const FormRule({super.key});
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: _line(context));
}

/// Long addresses and large accessibility text wrap within the value column.
class FormChoiceRow extends StatelessWidget {
  const FormChoiceRow({
    super.key,
    this.buttonKey,
    required this.label,
    required this.value,
    required this.hint,
    required this.onPressed,
  });
  final Key? buttonKey;
  final String label, hint;
  final String? value;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.brightness == Brightness.dark
        ? theme.colorScheme.onSurface
        : const Color(0xff23293a);
    final style = theme.textTheme.bodyLarge!.copyWith(
      fontSize: 15,
      height: 1.42,
      fontWeight: FontWeight.w400,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton(
          key: buttonKey,
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            backgroundColor: Colors.transparent,
            textStyle: style,
            side: BorderSide.none,
            shape: const RoundedRectangleBorder(),
            padding: const EdgeInsets.symmetric(vertical: 13),
            minimumSize: const Size(48, 68),
          ).copyWith(backgroundBuilder: _plainLayer),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * .4),
                  child: Text(label),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    value ?? hint,
                    textAlign: TextAlign.end,
                    style: value == null
                        ? formNoteStyle(context).copyWith(fontSize: 15)
                        : null,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xff929baa),
                ),
              ],
            ),
          ),
        ),
        const FormRule(),
      ],
    );
  }
}

/// Two choices fit alongside the label. The account form also allows
/// leaving gender blank or selecting "other", so it uses the full line.
class FormSegments extends StatelessWidget {
  const FormSegments({super.key, required this.label, required this.children});
  final String label;
  final List<({String label, bool selected, VoidCallback? onTap})> children;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final title = Text(
      label,
      style: theme.textTheme.bodyLarge!.copyWith(fontSize: 15),
    );
    final track = dark ? const Color(0xff292a2f) : const Color(0xffe9ecf2);
    final group = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: track,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          for (final item in children)
            Expanded(
              child: ChoiceChip(
                label: Center(
                  child: Text(item.label, textAlign: TextAlign.center),
                ),
                selected: item.selected,
                onSelected: item.onTap == null ? null : (_) => item.onTap!(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                color: WidgetStatePropertyAll(
                  item.selected
                      ? (dark ? const Color(0xff50535b) : Colors.white)
                      : track,
                ),
                labelStyle: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: item.selected ? FontWeight.w600 : FontWeight.w400,
                  color: item.selected
                      ? theme.colorScheme.onSurface
                      : formNoteStyle(context).color,
                ),
                showCheckmark: false,
                side: BorderSide.none,
                padding: EdgeInsets.zero,
                labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
                pressElevation: 0,
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final stacked =
            children.length > 2 ||
            box.maxWidth < 250 ||
            MediaQuery.textScalerOf(context).scale(14) > 17;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [title, group],
                    )
                  : Row(
                      children: [
                        Expanded(child: title),
                        const SizedBox(width: 10),
                        SizedBox(width: 150, child: group),
                      ],
                    ),
            ),
            const FormRule(),
          ],
        );
      },
    );
  }
}
