import 'dart:math' as math;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/theme.dart';
import '../../../ui/tab_dock.dart'
    show tabDockBottomInsetOf, tabDockHeightWithSafeArea;
import 'guide_assistant_sprite.dart' show guideMotionEnabled;
import 'guide_assistant_speech.dart';
import 'guide_glow.dart';
import 'jelly_assistant.dart';

/// The landing screen from the supplied design, hosted by the guide scaffold.
class GuideLanding extends StatelessWidget {
  const GuideLanding({
    super.key,
    required this.controller,
    this.focusNode,
    this.onSubmit,
    this.formKey,
    this.historyButton,
    this.backButton,
    this.onNewQuestion,
    this.actionButton,
    this.onStop,
    this.details = const [],
    this.draftDetails = const [],
    this.resumeAction,
    this.isSending = false,
    this.canSendText = true,
    this.hasAttachments = false,
    this.showComposer = true,
    this.ambientMotion = true,
    this.title = '想问什么？',
    this.hintText = '输入你想测算的问题…',
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmit;
  final GlobalKey<FormState>? formKey;
  final Widget? historyButton, backButton;
  final VoidCallback? onNewQuestion;
  final Widget? actionButton;
  final VoidCallback? onStop;
  final List<Widget> details, draftDetails;
  final Widget? resumeAction;
  final bool isSending;
  final bool canSendText, hasAttachments, showComposer;
  final bool ambientMotion;
  final String title;
  final String hintText;

  void _send(String value) {
    final question = value.trim();
    if (!isSending && (question.isEmpty ? hasAttachments : canSendText)) {
      onSubmit?.call(question);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffffedf6) : const Color(0xff302334);
    final muted = dark ? const Color(0xffd0baca) : const Color(0xff6a5268);
    final accent = dark ? const Color(0xffedb2d0) : const Color(0xff733f62);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final safeSides = MediaQuery.viewPaddingOf(context);
    final dockSpace = math.max(
      bottomPadding,
      tabDockHeightWithSafeArea(tabDockBottomInsetOf(context)),
    );

    final safeTop = MediaQuery.paddingOf(context).top;
    final contentTop = safeTop + jovianToolbarHeight;

    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, viewport) {
          final width = math.min(viewport.maxWidth, jovianPageWidth);
          final height = math.max(0.0, viewport.maxHeight - contentTop);
          final usable = math.max(1.0, height - keyboard);
          final normalTop = (height * .19).clamp(22.0, 134.0);
          // Keep the resting position if the keyboard fits below the
          // composer, with room to scroll on short screens.
          final top = keyboard == 0
              ? normalTop
              : math.min(normalTop, math.max(8.0, usable - 133));
          final glow = guideGlowSize(Size(width, height));
          final glowHeight = math.min(glow.height, height * .62);
          final contentHeight = math.max(1.0, height - dockSpace);
          // Return the assistant to the flow beneath the composer. Short
          // screens use less space before the portrait to keep it in view.
          final spaceBelowComposer = contentHeight - normalTop - 108;
          final gap = math.min(
            (contentHeight * .105).clamp(33.0, 99.0),
            math.max(15.0, spaceBelowComposer - 180),
          );
          final assistantWidth = [
            math.max(0.0, width - 10),
            (contentHeight * .56).clamp(230.0, 422.0),
            math.max(
              130.0,
              (spaceBelowComposer - gap) * JellyAssistant.stageAspectRatio,
            ),
          ].reduce(math.min);
          final composerHeight = math.min(usable, contentHeight);
          return Stack(
            alignment: Alignment.topCenter,
            children: [
              // Keep the composer glow within the content and clear of the
              // shared background at the screen edges.
              Positioned(
                top: math.max(
                  safeTop,
                  contentTop + normalTop + 58 - glowHeight / 2,
                ),
                width: math.max(
                  0,
                  math.min(glow.width, width - 2 * jovianPageGutter),
                ),
                height: glowHeight,
                child: _LandingGlow(dark: dark, ambientMotion: ambientMotion),
              ),
              Positioned(
                top: contentTop,
                left: 0,
                right: 0,
                height: composerHeight,
                child: SingleChildScrollView(
                  key: const ValueKey('guide-landing-scroll'),
                  hitTestBehavior: HitTestBehavior.deferToChild,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: Column(
                        children: [
                          SizedBox(height: top),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: jovianPageGutter,
                            ),
                            child: Column(
                              key: const ValueKey('guide-question-bubble'),
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    context.uiLabel(title),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'JovianSerif',
                                      fontFamilyFallback: const [
                                        'JovianSansSC',
                                      ],
                                      color: ink,
                                      fontSize: width < 350 ? 30 : 35,
                                      fontWeight: FontWeight.w600,
                                      height: 1.19,
                                    ),
                                  ),
                                ),
                                if (showComposer) ...[
                                  const SizedBox(height: jovianPageGutter),
                                  ...draftDetails,
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth:
                                          jovianPageWidth -
                                          2 * jovianPageGutter,
                                    ),
                                    child: Form(
                                      key: formKey,
                                      child: _Composer(
                                        controller: controller,
                                        focusNode: focusNode,
                                        busy: isSending,
                                        send: _send,
                                        canSendText: canSendText,
                                        hasAttachments: hasAttachments,
                                        stop: onStop,
                                        actionButton: actionButton,
                                        hint: hintText,
                                        ink: ink,
                                        muted: muted,
                                        accent: accent,
                                        dark: dark,
                                      ),
                                    ),
                                  ),
                                ],
                                if (details.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: details,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (resumeAction case final action?) action,
                          SizedBox(height: gap),
                          SizedBox(
                            width: assistantWidth,
                            child: IgnorePointer(
                              ignoring: keyboard > 0,
                              child: GuideAssistantSpeech(
                                ambientMotion: ambientMotion,
                                enabled: keyboard == 0 && !isSending,
                                insets: EdgeInsets.fromLTRB(
                                  safeSides.left,
                                  contentTop,
                                  safeSides.right,
                                  dockSpace,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: safeTop,
                left: 0,
                right: 0,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: jovianPageWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: jovianToolbarAction.edge,
                      ),
                      child: SizedBox(
                        height: jovianToolbarHeight,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                if (backButton case final button?) button,
                                if (historyButton case final button?)
                                  SizedBox(
                                    width: jovianToolbarAction.width,
                                    child: IconTheme.merge(
                                      data: IconThemeData(color: ink),
                                      child: button,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(
                              width: jovianToolbarAction.width,
                              child: IconButton(
                                style: bareIconStyle,
                                tooltip: context.uiLabel('新对话'),
                                onPressed: onNewQuestion,
                                color: ink,
                                iconSize: jovianToolbarAction.iconSize,
                                icon: const JovianIcon(
                                  Icons.add_comment_outlined,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

TextStyle _textStyle(Color ink, double size) => TextStyle(
  color: ink,
  fontSize: size,
  height: 1.35,
  fontFamily: 'JovianSansSC',
);

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.send,
    required this.actionButton,
    required this.hasAttachments,
    required this.canSendText,
    required this.stop,
    required this.hint,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.dark,
    required this.busy,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String> send;
  final Widget? actionButton;
  final VoidCallback? stop;
  final bool hasAttachments, canSendText;
  final String hint;
  final Color ink;
  final Color muted;
  final Color accent;
  final bool dark;
  final bool busy;

  // Match the space on both sides so the hint and draft stay on the centerline.
  static const _actionWidth = 48.0;

  @override
  Widget build(BuildContext context) => FrostedGlass.control(
    key: const ValueKey('guide-composer-glass'),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      child: Row(
        key: const ValueKey('guide-composer-row'),
        children: [
          SizedBox(
            width: _actionWidth,
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: actionButton ?? const SizedBox.shrink(),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([focusNode]),
              builder: (context, _) => Semantics(
                label: context.uiLabel('你的问题'),
                child: TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  readOnly: busy,
                  canRequestFocus: !busy,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: guideQuestionMaxLength,
                  validator: (value) => validateGuideQuestion(value ?? ''),
                  textInputAction: TextInputAction.send,
                  keyboardType: TextInputType.text,
                  onFieldSubmitted: send,
                  cursorColor: accent,
                  textAlign: TextAlign.center,
                  style: _textStyle(ink, 16),
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 13,
                    ),
                    hint: focusNode?.hasFocus == true
                        ? null
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: Text(
                              context.uiLabel(hint),
                              textAlign: TextAlign.center,
                              softWrap: false,
                              style: _textStyle(muted, 16),
                            ),
                          ),
                    hintMaxLines: 1,
                    counterText: '',
                    errorMaxLines: 3,
                    hintStyle: _textStyle(muted, 16),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: _actionWidth, child: _trailingAction(context)),
        ],
      ),
    ),
  );

  Widget _trailingAction(BuildContext context) {
    if (stop case final cancel?) {
      return IconButton(
        style: bareIconStyle,
        tooltip: context.uiLabel('停止'),
        color: accent,
        icon: const JovianIcon(Icons.stop_rounded),
        onPressed: cancel,
      );
    }
    if (busy) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Center(
          child: SizedBox.square(
            dimension: 17,
            child: CircularProgressIndicator(
              color: accent,
              strokeWidth: 2,
              semanticsLabel: context.uiLabel('正在发送'),
            ),
          ),
        ),
      );
    }
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) =>
          value.text.trim().isEmpty && !hasAttachments
          ? const SizedBox.shrink()
          : IconButton(
              style: bareIconStyle,
              tooltip: context.uiLabel('发送消息'),
              color: accent,
              icon: const JovianIcon(Icons.arrow_upward_rounded),
              onPressed: value.text.trim().isEmpty || canSendText
                  ? () => send(value.text)
                  : null,
            ),
    );
  }
}

class _LandingGlow extends StatefulWidget {
  const _LandingGlow({required this.dark, required this.ambientMotion});

  final bool dark, ambientMotion;

  @override
  State<_LandingGlow> createState() => _LandingGlowState();
}

class _LandingGlowState extends State<_LandingGlow>
    with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: guideGlowPeriod,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _syncMotion());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant _LandingGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ambientMotion != widget.ambientMotion) _syncMotion();
  }

  void _syncMotion() {
    if (widget.ambientMotion &&
        guideMotionEnabled(context) &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      if (!_drift.isAnimating) _drift.repeat();
    } else {
      _drift.stop();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        key: const ValueKey('guide-question-glow'),
        painter: GuideGlow(dark: widget.dark, drift: _drift),
      ),
    ),
  );
}
