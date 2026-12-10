import 'dart:math' as math;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/choice_glass.dart';
import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';

import 'composer_attachment.dart';
import 'composer_attachment_view.dart';
import 'guide_assistant.dart';

const _bubbleIconSize = 44.0;
const _bubbleGlassSize = 34.0;
const _bubbleGlassInset = (_bubbleIconSize - _bubbleGlassSize) / 2;

class GuideComposer extends StatelessWidget {
  const GuideComposer({
    super.key,
    required this.form,
    required this.text,
    required this.hint,
    required this.sendLabel,
    required this.send,
    required this.busy,
    required this.attachments,
    required this.removeAttachment,
    required this.suggest,
    required this.startQuestion,
    this.focus,
    this.addAttachment,
    this.stop,
    this.openSynastry,
    this.attachmentError,
    this.actions = const [],
    this.showAssistant = false,
    this.textSendingAvailable = true,
    this.questionBubble = false,
  });

  final GlobalKey<FormState> form;
  final TextEditingController text;
  final FocusNode? focus;
  final String hint;
  final String sendLabel;
  final VoidCallback send;
  final bool textSendingAvailable;
  final VoidCallback? stop;
  final bool busy;
  final bool showAssistant;
  final bool questionBubble;
  final ValueChanged<String> suggest;
  final VoidCallback startQuestion;
  final VoidCallback? openSynastry;
  final List<ComposerAttachment> attachments;
  final ValueChanged<ComposerAttachmentKind>? addAttachment;
  final ValueChanged<ComposerAttachment> removeAttachment;
  final String? attachmentError;
  final List<Widget> actions;

  bool _canSend(String value) =>
      !busy &&
      (value.trim().isEmpty ? attachments.isNotEmpty : textSendingAvailable);

  bool _showsSend(String value) =>
      stop != null || value.trim().isNotEmpty || attachments.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final inputText = theme.textTheme.bodyLarge;
    final bubbleSize = (theme.textTheme.labelMedium?.fontSize ?? 24) * .88;
    final overDarkGlow = questionBubble && theme.brightness == Brightness.dark;
    const glowInk = Color(0xfffff8fc);
    const glowShadows = [Shadow(color: Color(0xb31b1621), blurRadius: 6)];
    final standardHint = questionBubble && hint == '输入你想测算的问题…';
    final bubbleText = (inputText ?? const TextStyle()).copyWith(
      height: 1.12,
      fontSize: bubbleSize,
      color: overDarkGlow ? glowInk : null,
      shadows: overDarkGlow ? glowShadows : null,
    );
    final hintInk = overDarkGlow
        ? const Color(0xfff1e9f0)
        : colors.onSurfaceVariant;
    final menu = _GuideComposerMenu(
      busy: busy,
      showAssistant: showAssistant,
      bare: questionBubble,
      text: text,
      inputFocus: focus,
      addAttachment: addAttachment,
      startQuestion: startQuestion,
      openSynastry: openSynastry,
      suggest: suggest,
    );
    final sendButton = ValueListenableBuilder<TextEditingValue>(
      valueListenable: text,
      builder: (context, draft, _) {
        if (!_showsSend(draft.text)) {
          return const SizedBox(width: 8);
        }
        final tooltip = context.uiLabel(stop == null ? sendLabel : '停止');
        final action = stop ?? (_canSend(draft.text) ? send : null);
        final icon = Icon(
          stop == null ? Icons.arrow_upward_rounded : Icons.stop_rounded,
          size: questionBubble ? 20 : null,
        );
        return questionBubble
            ? IconButton(
                tooltip: tooltip,
                onPressed: action,
                color: colors.onSurfaceVariant,
                icon: icon,
              )
            : IconButton.filled(
                tooltip: tooltip,
                onPressed: action,
                style: IconButton.styleFrom(
                  backgroundColor: colors.onSurface,
                  foregroundColor: colors.surface,
                ),
                icon: icon,
              );
      },
    );

    Widget buildInput(BuildContext context) => TextFormField(
      controller: text,
      focusNode: focus,
      enabled: questionBubble || !busy,
      readOnly: busy,
      canRequestFocus: !busy,
      style: questionBubble ? bubbleText : inputText,
      textAlign: TextAlign.start,
      decoration: InputDecoration(
        hint: standardHint && focus?.hasFocus != true
            ? FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  context.uiLabel(hint),
                  softWrap: false,
                  style: bubbleText.copyWith(color: hintInk),
                ),
              )
            : null,
        hintText: standardHint || (questionBubble && focus?.hasFocus == true)
            ? null
            : context.uiLabel(hint),
        hintStyle: TextStyle(
          color: hintInk,
          shadows: overDarkGlow ? glowShadows : null,
        ),
        hintMaxLines: standardHint ? 1 : null,
        isCollapsed: questionBubble,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        errorMaxLines: 3,
        counterText: '',
        contentPadding: EdgeInsets.symmetric(vertical: questionBubble ? 0 : 12),
      ),
      minLines: 1,
      maxLines: 4,
      maxLength: guideQuestionMaxLength,
      textInputAction: TextInputAction.send,
      validator: (input) => validateGuideQuestion(input ?? ''),
      onFieldSubmitted: (value) {
        if (_canSend(value)) send();
      },
    );
    Widget buildBubbleInput(
      BuildContext context,
      TextEditingValue draft,
    ) => LayoutBuilder(
      builder: (context, constraints) {
        final label = context.uiLabel(hint);
        final showSend = _showsSend(draft.text);
        final measurement = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
          text: TextSpan(text: label, style: bubbleText),
        )..layout();
        final trailingWidth = showSend ? _bubbleIconSize : _bubbleGlassInset;
        final width = math.min(
          constraints.maxWidth,
          measurement.width.ceilToDouble() + _bubbleIconSize + trailingWidth,
        );
        measurement.dispose();
        return Align(
          child: SizedBox(
            width: width,
            child: FrostedGlass(
              key: const ValueKey('guide-composer-glass'),
              borderRadius: BorderRadius.circular(25),
              tintOpacity: overDarkGlow ? subtleDarkGlassOpacity : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  key: const ValueKey('guide-composer-row'),
                  children: [
                    SizedBox.square(dimension: _bubbleIconSize, child: menu),
                    Expanded(child: buildInput(context)),
                    if (showSend)
                      SizedBox.square(
                        dimension: _bubbleIconSize,
                        child: sendButton,
                      )
                    else
                      const SizedBox(width: _bubbleGlassInset),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    final field = Form(
      key: form,
      child: Semantics(
        label: context.uiLabel('你的问题'),
        child: questionBubble
            ? ListenableBuilder(
                listenable: Listenable.merge([focus, text]),
                builder: (context, _) => buildBubbleInput(context, text.value),
              )
            : buildInput(context),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        questionBubble ? 4 : 14,
        5,
        questionBubble ? 4 : 14,
        10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (actions.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(spacing: 6, runSpacing: 4, children: actions),
            ),
          if (attachmentError case final message?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Semantics(
                liveRegion: true,
                child: Text(message, style: TextStyle(color: colors.error)),
              ),
            ),
          if (attachments.isNotEmpty)
            ComposerAttachmentTray(
              attachments: attachments,
              remove: busy ? null : removeAttachment,
            ),
          if (questionBubble)
            field
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                menu,
                const SizedBox(width: 6),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        14,
                        2,
                        5,
                        2,
                      ),
                      child: Row(
                        children: [
                          Expanded(child: field),
                          sendButton,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _GuideComposerMenu extends StatefulWidget {
  const _GuideComposerMenu({
    required this.busy,
    required this.showAssistant,
    required this.bare,
    required this.text,
    required this.inputFocus,
    required this.addAttachment,
    required this.startQuestion,
    required this.openSynastry,
    required this.suggest,
  });

  final bool busy;
  final bool showAssistant;
  final bool bare;
  final TextEditingController text;
  final FocusNode? inputFocus;
  final ValueChanged<ComposerAttachmentKind>? addAttachment;
  final VoidCallback startQuestion;
  final VoidCallback? openSynastry;
  final ValueChanged<String> suggest;

  @override
  State<_GuideComposerMenu> createState() => _GuideComposerMenuState();
}

class _GuideComposerMenuState extends State<_GuideComposerMenu> {
  bool _shortcuts = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final glass = widget.bare;
    final labelStyle = glass ? choiceLabelStyle(context) : null;
    final itemStyle = glass
        ? MenuItemButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            foregroundColor: colors.onSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          )
        : null;

    Widget item(
      String label,
      VoidCallback action, {
      IconData? icon,
      bool close = true,
    }) => MenuItemButton(
      style: itemStyle,
      closeOnActivate: close,
      leadingIcon: icon == null ? null : Icon(icon, size: glass ? 16 : null),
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
      crossAxisUnconstrained: !glass,
      alignmentOffset: glass ? const Offset(5, 6) : Offset.zero,
      clipBehavior: glass ? Clip.none : Clip.hardEdge,
      style: glass
          ? const MenuStyle(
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
            )
          : null,
      onClose: () {
        if (_shortcuts) setState(() => _shortcuts = false);
      },
      menuChildren: glass
          ? [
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
            ]
          : items,
      builder: (context, menu, _) {
        final button = IconButton(
          tooltip: context.uiLabel(
            widget.addAttachment == null ? '快捷提问' : '添加附件或快捷提问',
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
          style: IconButton.styleFrom(
            minimumSize: const Size.square(_bubbleIconSize),
            backgroundColor: widget.showAssistant || widget.bare
                ? null
                : colors.surfaceContainerLow,
            foregroundColor: colors.onSurface,
          ),
          icon: widget.showAssistant
              ? ListenableBuilder(
                  listenable: Listenable.merge([
                    widget.text,
                    widget.inputFocus,
                  ]),
                  builder: (context, _) => GuideAssistantComposerPortrait(
                    listening:
                        !widget.busy &&
                        widget.inputFocus?.hasFocus == true &&
                        widget.text.text.isNotEmpty,
                    dimmed: widget.busy,
                  ),
                )
              : Icon(Icons.add_rounded, size: widget.bare ? 20 : null),
        );
        if (!widget.bare) return button;
        const corners = BorderRadius.all(Radius.circular(_bubbleGlassSize / 2));
        return Stack(
          alignment: Alignment.center,
          children: [
            const IgnorePointer(
              child: FrostedGlass(
                key: ValueKey('guide-attachment-glass'),
                borderRadius: corners,
                child: SizedBox.square(dimension: _bubbleGlassSize),
              ),
            ),
            button,
          ],
        );
      },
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
