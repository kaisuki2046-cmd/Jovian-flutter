import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';
import '../model/synastry_object.dart';
import '../model/local_report.dart';
import 'playful_report.dart';
import 'synastry_night_scene.dart';
import 'synastry_object_editor.dart';
import 'synastry_object_stage.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;

class SynastryObjectPage extends StatefulWidget {
  const SynastryObjectPage({
    super.key,
    required this.progress,
    required this.active,
    required this.person,
    this.personAvatar,
    this.showSampleReports = false,
    required this.profileKey,
    required this.onPersonPressed,
    required this.width,
    required this.available,
  });

  final Animation<double> progress;
  final bool active;
  final String person;
  final ImageProvider? personAvatar;
  final bool showSampleReports;
  final String? profileKey;
  final VoidCallback? onPersonPressed;
  final double width;
  final double available;

  @override
  State<SynastryObjectPage> createState() => _SynastryObjectPageState();
}

class _SynastryObjectPageState extends State<SynastryObjectPage> {
  SynastryTarget? _object;
  int _nextSample = 0;
  bool _showingSample = false;

  Future<void> _choose({bool replace = false}) async {
    final value = await editSynastryTarget(
      context,
      initial: replace ? null : _object,
    );
    if (!mounted || value == null) return;
    setState(() => _object = value);
    if (value is SynastryObject && value.drawing != null) await _measure();
  }

  Future<void> _measure() async {
    final object = _object;
    final artwork = object is SynastryObject ? object.drawing : null;
    if (artwork != null || (object == null && widget.showSampleReports)) {
      if (_showingSample) return;
      _showingSample = true;
      final report = artwork != null
          ? localReport(object!.name, artwork)
          : playfulSamples[_nextSample];
      if (artwork == null)
        _nextSample = (_nextSample + 1) % playfulSamples.length;
      try {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => PlayfulReport(report: report),
          ),
        );
      } finally {
        _showingSample = false;
      }
      return;
    }
    if (object == null) return _choose();
    if (widget.profileKey == null) {
      widget.onPersonPressed?.call();
      return;
    }
    final person = widget.person;
    final item = object.illustration;
    final pair = '$person  ×  ${object.name}';
    final score = playfulAffinity(
      '$person|' + widget.profileKey!,
      object.signature,
    );
    final reduce = synastryReduceMotion(context);
    final change = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) {
        final theme = Theme.of(sheet);
        final tone = theme.brightness == Brightness.dark
            ? const Color(0xffffd58c)
            : const Color(0xff5e4565);
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pair,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheet),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: sheet.uiLabel('关闭'),
                    ),
                  ],
                ),
                UiText('默契度', style: theme.textTheme.labelLarge),
                TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: reduce ? score.toDouble() : 0,
                    end: score.toDouble(),
                  ),
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 820),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, _) => Text(
                    '${value.round()}%',
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: tone,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                UiText(
                  item?.title ?? (score >= 82 ? '默契搭子' : '反差搭子'),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                UiText(
                  item?.quip ??
                      (score >= 82
                          ? '你刚说「要不……」，对方已经发来了同一家店的定位。'
                          : '一个人负责说走就走，另一个人出门前已经查好了末班车。'),
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                UiText(
                  '趣味合盘 · 仅供娱乐',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.pop(sheet, true),
                  child: const UiText('换个搭子'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (mounted && change == true) await _choose(replace: true);
  }

  @override
  Widget build(BuildContext context) {
    final object = _object;
    const tone = Color(0xffffdc99);
    // Reserve a line for the name so neither the orbit nor the start button
    // shifts when the second portrait is filled in.
    final labelHeight = MediaQuery.textScalerOf(context).scale(16) * 1.5 + 8;
    final room = widget.available - labelHeight - 60;
    final scene = SynastryNightOrbit.fit(widget.width, room);
    final gap = ((room - scene.height) / 3).clamp(4.0, 46.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: gap),
        SynastryObjectStage(
          sceneSize: scene,
          active: widget.active,
          progress: widget.progress,
          person: widget.person,
          personAvatar: widget.personAvatar,
          onPersonPressed: widget.onPersonPressed,
          object: object,
          onPressed: _choose,
        ),
        SizedBox(
          width: widget.width * .9,
          height: labelHeight + gap * .5,
          child: object == null
              ? null
              : Center(
                  child: Text(
                    object.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xffffefcb),
                    ),
                  ),
                ),
        ),
        SizedBox(
          width: math.min(326, widget.width),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: object == null
                    ? null
                    : FrostedGlass.control(
                        child: IconButton(
                          tooltip: context.uiLabel('编辑搭子'),
                          style: bareIconStyle,
                          onPressed: _choose,
                          icon: Icon(
                            Icons.edit_outlined,
                            color: tone,
                            size: 20,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _startButton()),
              const SizedBox(width: 12),
              SizedBox(
                width: 48,
                child: object == null
                    ? null
                    : FrostedGlass.control(
                        child: IconButton(
                          tooltip: context.uiLabel('换个搭子'),
                          style: bareIconStyle,
                          onPressed: () => _choose(replace: true),
                          icon: Icon(Icons.swap_horiz_rounded, color: tone),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _startButton() => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(60),
      border: Border.all(color: const Color(0xb9ffdf9b)),
      boxShadow: const [BoxShadow(color: Color(0x29ffc172), blurRadius: 22)],
    ),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: FilledButton(
        key: const ValueKey('synastry-item-start'),
        style:
            FilledButton.styleFrom(
              backgroundColor: const Color(0xffffdc99),
              overlayColor: Colors.transparent,
              foregroundColor: const Color(0xff15223c),
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              shape: const StadiumBorder(),
            ).copyWith(
              backgroundBuilder: (context, states, child) =>
                  states.contains(WidgetState.disabled)
                  ? child!
                  : Ink(
                      decoration: const ShapeDecoration(
                        shape: StadiumBorder(
                          side: BorderSide(color: Color(0xffffefc9)),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xffffe3af),
                            Color(0xffffeec8),
                            Color(0xfff4c881),
                          ],
                          stops: [0, .38, 1],
                        ),
                      ),
                      child: child,
                    ),
            ),
        onPressed: widget.onPersonPressed == null ? null : _measure,
        child: const UiText(
          '开始合盘',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 1,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
