import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/choice_glass.dart';
import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';
import 'composer_attachment.dart';

class GuideComposerMenu extends StatefulWidget {
  const GuideComposerMenu({
    super.key,
    required this.busy,
    required this.startQuestion,
    required this.suggest,
    this.addAttachment,
    this.openSynastry,
  });

  final bool busy;
  final ValueChanged<ComposerAttachmentKind>? addAttachment;
  final VoidCallback startQuestion;
  final VoidCallback? openSynastry;
  final ValueChanged<String> suggest;

  @override
  State<GuideComposerMenu> createState() => _GuideComposerMenuState();
}

class _GuideComposerMenuState extends State<GuideComposerMenu> {
  bool _shortcuts = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = choiceLabelStyle(context);
    final itemStyle = MenuItemButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      foregroundColor: colors.onSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

    Widget item(
      String label,
      VoidCallback action, {
      IconData? icon,
      bool close = true,
    }) => MenuItemButton(
      style: itemStyle,
      closeOnActivate: close,
      leadingIcon: icon == null ? null : Icon(icon, size: 16),
      onPressed: action,
      child: UiText(label, style: labelStyle),
    );

    final items = _shortcuts
        ? [
            item(
              '返回',
              () => setState(() => _shortcuts = false),
              icon: Icons.arrow_back,
              close: false,
            ),
            item('算一件事', widget.startQuestion),
            if (widget.openSynastry case final open?) item('看合盘', open),
            item(
              '帮我看看最近的整体运势',
              () => widget.suggest(context.uiLabel('帮我看看最近的整体运势')),
            ),
          ]
        : [
            if (widget.addAttachment case final add?) ...[
              item(
                '添加图片',
                () => add(ComposerAttachmentKind.image),
                icon: Icons.photo_outlined,
              ),
              item(
                '添加文件',
                () => add(ComposerAttachmentKind.file),
                icon: Icons.insert_drive_file_outlined,
              ),
            ],
            item(
              '快捷提问',
              () => setState(() => _shortcuts = true),
              icon: Icons.bolt_outlined,
              close: false,
            ),
          ];
    return MenuAnchor(
      crossAxisUnconstrained: false,
      alignmentOffset: const Offset(5, 6),
      clipBehavior: Clip.none,
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(ChoiceGlass.panelRadius),
            ),
          ),
        ),
      ),
      onClose: () {
        if (_shortcuts) setState(() => _shortcuts = false);
      },
      menuChildren: [
        FrostedGlass(
          key: const ValueKey('guide-attachment-menu-glass'),
          borderRadius: const BorderRadius.all(
            Radius.circular(ChoiceGlass.panelRadius),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 146,
              maxWidth: math.max(
                146,
                math.min(252, MediaQuery.sizeOf(context).width - 32),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ],
      builder: (context, menu, _) => IconButton(
        tooltip: context.uiLabel(
          widget.addAttachment == null ? '快捷提问' : '添加附件或快捷提问',
        ),
        style: IconButton.styleFrom(
          side: BorderSide(
            color: (IconTheme.of(context).color ?? colors.onSurface).withValues(
              alpha: .14,
            ),
          ),
        ),
        onPressed: widget.busy
            ? null
            : () {
                if (menu.isOpen) {
                  menu.close();
                } else {
                  FocusScope.of(context).unfocus();
                  menu.open();
                }
              },
        icon: const Icon(Icons.add_rounded, size: 21),
      ),
    );
  }
}

class GuideAssistantMessage extends StatelessWidget {
  const GuideAssistantMessage({super.key, required this.content});

  final Widget content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: .96,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(18),
              topEnd: Radius.circular(18),
              bottomStart: Radius.circular(6),
              bottomEnd: Radius.circular(18),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(width: double.infinity, child: content),
          ),
        ),
      ),
    );
  }
}
