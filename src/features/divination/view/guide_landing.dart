import 'dart:math' as math;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/reading_glass.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/reading_theme.dart';
import '../../../ui/theme.dart'
    show jovianTabToolbarActionMetrics, jovianTabToolbarHeight;
import '../../../ui/tab_dock.dart'
    show tabDockBottomInsetOf, tabDockHeightWithSafeArea;
import 'guide_assistant_sprite.dart' show guideMotionEnabled;
import 'guide_assistant_speech.dart';
import 'guide_composer_glass.dart';
import 'guide_glass_lab.dart';
import 'guide_glow.dart';
import 'guide_weather.dart';
import 'jelly_wardrobe.dart';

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
    this.pausedQuestion,
    this.ambientMotion = true,
    this.active = true,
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
  final bool canSendText, hasAttachments;
  final String? pausedQuestion;
  final bool ambientMotion;
  final bool active;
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
    // Keep the assistant's speech above the page but below the history drawer
    // and its scrim, including while the drawer is sliding.
    Widget stage([LiquidGlassLabState? lab]) => GuideWeatherStage(
      active: active,
      ambientMotion: ambientMotion,
      glassLab: lab,
      compactButton: true,
      builder: (context, weather, button) =>
          _landing(context, weather, button, lab),
    );
    return Overlay.wrap(
      child: glassLabEnabled && pausedQuestion == null
          ? GuideGlassLab(builder: stage)
          : stage(),
    );
  }

  Widget _landing(
    BuildContext context,
    GuideWeather weather,
    Widget weatherButton,
    LiquidGlassLabState? lab,
  ) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffffedf6) : const Color(0xff302334);
    final sky = context
        .dependOnInheritedWidgetOfExactType<GuideSkySource>()!
        .sky;
    final deepSky = sky.usesLightInk || lab?.showGrid == true;
    final skyInk = deepSky ? Colors.white : ink;
    final buttonTheme = OutlinedButtonTheme.of(context);
    final detailsTheme = !dark && deepSky
        ? OutlinedButtonThemeData(
            style: (buttonTheme.style ?? const ButtonStyle()).copyWith(
              backgroundColor: const WidgetStatePropertyAll(Color(0xa6ffffff)),
            ),
          )
        : buttonTheme;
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
    final actions = jovianTabToolbarActionMetrics(context);
    final contentTop =
        safeTop +
        math.max(jovianToolbarHeight, jovianTabToolbarHeight(context));

    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, viewport) {
          final width = math.min(viewport.maxWidth, jovianPageWidth);
          final height = math.max(0.0, viewport.maxHeight - contentTop);
          final usable = math.max(1.0, height - keyboard);
          final contentHeight = math.max(1.0, height - dockSpace);
          final normalTop = (contentHeight * .115).clamp(0.0, 134.0);
          // Keep the field in place unless the keyboard would cover it.
          final top = keyboard == 0
              ? normalTop
              : math.min(normalTop, math.max(8.0, usable - 133));
          final glow = guideGlowSize(Size(width, height));
          final glowHeight = math.min(glow.height, height * .62);
          final assistantWidth = math.min(
            math.max(0.0, width - 10),
            (contentHeight * .56).clamp(230.0, 422.0),
          );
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
                child: Opacity(
                  opacity: lab?.showGrid == true
                      ? 0
                      : deepSky
                      ? .14
                      : .42,
                  child: _LandingGlow(
                    dark: dark,
                    ambientMotion: ambientMotion && active,
                  ),
                ),
              ),
              Positioned(
                top: contentTop,
                width: width,
                height: contentHeight,
                child: Column(
                  children: [
                    // Only overflow from long replies or the on-screen keyboard
                    // needs scrolling. The portrait never adds scroll extent.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: composerHeight),
                      child: SingleChildScrollView(
                        key: const ValueKey('guide-landing-scroll'),
                        primary: false,
                        physics: const ClampingScrollPhysics(),
                        hitTestBehavior: HitTestBehavior.deferToChild,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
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
                                        color: skyInk,
                                        shadows: deepSky
                                            ? const [
                                                Shadow(
                                                  color: Color(0x66788ca5),
                                                  blurRadius: 6,
                                                  offset: Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                        fontSize: width < 350 ? 30 : 35,
                                        fontWeight: FontWeight.w600,
                                        height: 1.19,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: jovianPageGutter),
                                  if (pausedQuestion case final question?)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Text(
                                        question,
                                        textAlign: TextAlign.center,
                                        style: _questionStyle(ink),
                                      ),
                                    )
                                  else ...[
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
                                          ink: skyInk,
                                          muted: deepSky ? Colors.white : muted,
                                          accent: deepSky
                                              ? Colors.white
                                              : accent,
                                          dark: dark || deepSky,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (details.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: OutlinedButtonTheme(
                                        data: detailsTheme,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: details,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (resumeAction case final action?) action,
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRect(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: assistantWidth,
                              ),
                              child: IgnorePointer(
                                ignoring: keyboard > 0,
                                child: GuideAssistantSpeech(
                                  weather: weather,
                                  period: sky.period,
                                  ambientMotion: ambientMotion && active,
                                  enabled:
                                      active && keyboard == 0 && !isSending,
                                  greetOnOpen:
                                      active &&
                                      pausedQuestion == null &&
                                      backButton == null,
                                  insets: EdgeInsets.fromLTRB(
                                    safeSides.left,
                                    contentTop,
                                    safeSides.right,
                                    dockSpace,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
                      padding: EdgeInsets.symmetric(horizontal: actions.edge),
                      child: SizedBox(
                        height: jovianTabToolbarHeight(context),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                if (backButton case final button?) button,
                                if (historyButton case final button?)
                                  SizedBox(
                                    width: actions.width,
                                    child: IconTheme.merge(
                                      data: IconThemeData(color: skyInk),
                                      child: button,
                                    ),
                                  ),
                              ],
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: weatherButton,
                              ),
                            ),
                            SizedBox(
                              width: actions.width,
                              child: IconButton(
                                key: const ValueKey('guide-wardrobe'),
                                style: bareIconStyle,
                                tooltip: context.uiLabel('衣橱'),
                                onPressed: () => JellyWardrobe.open(context),
                                color: skyInk,
                                iconSize: actions.iconSize,
                                icon: const JovianIcon(Icons.checkroom_rounded),
                              ),
                            ),
                            SizedBox(
                              width: actions.width,
                              child: IconButton(
                                style: bareIconStyle,
                                tooltip: context.uiLabel('新对话'),
                                onPressed: onNewQuestion,
                                color: skyInk,
                                iconSize: actions.iconSize,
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

TextStyle _questionStyle(Color ink) => TextStyle(
  color: ink,
  fontSize: 16,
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
  static const _actionWidth = 64.0;

  @override
  Widget build(BuildContext context) => GuideComposerGlass(
    focusNode: focusNode,
    dark: dark,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(999),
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
                    style: _questionStyle(ink),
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
                                style: _questionStyle(muted),
                              ),
                            ),
                      hintMaxLines: 1,
                      counterText: '',
                      errorMaxLines: 3,
                      hintStyle: _questionStyle(muted),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: _actionWidth, child: _trailingAction(context)),
          ],
        ),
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
      builder: (context, value, _) {
        final hasText = value.text.trim().isNotEmpty;
        if (!hasText && !hasAttachments) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 4),
          child: Tooltip(
            message: context.uiLabel('发送消息'),
            child: FilledButton(
              onPressed: !hasText || canSendText
                  ? () => send(value.text)
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff3264dc),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xff899ab9),
                disabledForegroundColor: Colors.white,
                overlayColor: Colors.white,
                minimumSize: const Size(60, 36),
                visualDensity: VisualDensity.standard,
                tapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontFamily: 'JovianSansSC',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ).copyWith(backgroundBuilder: (_, _, child) => child!),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: UiText('发送', maxLines: 1),
              ),
            ),
          ),
        );
      },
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
