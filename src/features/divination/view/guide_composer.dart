import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';

import 'composer_attachment.dart';
import 'composer_attachment_view.dart';
import 'guide_assistant.dart';

const _bubbleIconSize = 44.0;
final _composerGlassBlur = ImageFilter.blur(sigmaX: 8, sigmaY: 8);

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
    required this.addAttachment,
    required this.removeAttachment,
    required this.suggest,
    required this.startQuestion,
    this.focus,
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
  final ValueChanged<ComposerAttachmentKind> addAttachment;
  final ValueChanged<ComposerAttachment> removeAttachment;
  final String? attachmentError;
  final List<Widget> actions;

  bool _canSend(String value) =>
      !busy &&
      (value.trim().isEmpty ? attachments.isNotEmpty : textSendingAvailable);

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
        if (stop == null && draft.text.trim().isEmpty && attachments.isEmpty) {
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
    Widget buildBubbleInput(BuildContext context, Widget? _) => LayoutBuilder(
      builder: (context, constraints) {
        final label = context.uiLabel('输入你想测算的问题…');
        final measurement = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
          text: TextSpan(text: label, style: bubbleText),
        )..layout();
        const chromeWidth = _bubbleIconSize * 2 + 16;
        final width = math.min(
          constraints.maxWidth,
          measurement.width + chromeWidth,
        );
        measurement.dispose();
        return Align(
          child: SizedBox(
            width: width,
            child: Row(
              key: const ValueKey('guide-composer-row'),
              children: [
                SizedBox.square(dimension: _bubbleIconSize, child: menu),
                Expanded(child: buildInput(context)),
                SizedBox.square(dimension: _bubbleIconSize, child: sendButton),
              ],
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
                listenable: focus ?? text,
                builder: buildBubbleInput,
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
  final ValueChanged<ComposerAttachmentKind> addAttachment;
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
    final dark = theme.brightness == Brightness.dark;
    return MenuAnchor(
      onClose: () {
        if (_shortcuts) setState(() => _shortcuts = false);
      },
      menuChildren: _shortcuts
          ? [
              MenuItemButton(
                closeOnActivate: false,
                leadingIcon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _shortcuts = false),
                child: const UiText('返回'),
              ),
              MenuItemButton(
                onPressed: widget.startQuestion,
                child: const UiText('算一件事'),
              ),
              if (widget.openSynastry case final open?)
                MenuItemButton(onPressed: open, child: const UiText('看合盘')),
              MenuItemButton(
                onPressed: () => widget.suggest(context.uiLabel('帮我看看最近的整体运势')),
                child: const UiText('帮我看看最近的整体运势'),
              ),
            ]
          : [
              MenuItemButton(
                leadingIcon: const Icon(Icons.photo_outlined),
                onPressed: () =>
                    widget.addAttachment(ComposerAttachmentKind.image),
                child: const UiText('添加图片'),
              ),
              MenuItemButton(
                leadingIcon: const Icon(Icons.insert_drive_file_outlined),
                onPressed: () =>
                    widget.addAttachment(ComposerAttachmentKind.file),
                child: const UiText('添加文件'),
              ),
              MenuItemButton(
                closeOnActivate: false,
                leadingIcon: const Icon(Icons.bolt_outlined),
                onPressed: () => setState(() => _shortcuts = true),
                child: const UiText('快捷提问'),
              ),
            ],
      builder: (context, menu, _) {
        final button = IconButton(
          tooltip: context.uiLabel('添加附件或快捷提问'),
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
            foregroundColor: widget.bare
                ? dark
                      ? Colors.white
                      : colors.onSurfaceVariant
                : colors.onSurface,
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
        final radius = BorderRadius.circular(12);
        return Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: _composerGlassBlur,
                  child: DecoratedBox(
                    key: const ValueKey('guide-attachment-glass'),
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: dark ? .26 : .72),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: dark ? .20 : .48),
                          Colors.white.withValues(alpha: dark ? .07 : .14),
                        ],
                      ),
                    ),
                    child: const SizedBox.square(dimension: 34),
                  ),
                ),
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
