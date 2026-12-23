import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../ui/reading_glass.dart';
import '../../../ui/interface_language.dart';
import '../model/local_report.dart';
import '../model/playful_archive.dart';
import '../control/local_capture.dart';
import '../control/synastry_object_vision.dart';
import '../model/synastry_object.dart';
import 'playful_result.dart';
import 'synastry_night_scene.dart';
import 'synastry_object_editor.dart';
import 'synastry_object_stage.dart';

class SynastryObjectPage extends StatefulWidget {
  const SynastryObjectPage({
    super.key,
    required this.progress,
    required this.active,
    required this.person,
    this.personAvatar,
    this.historyTarget,
    this.archive,
    this.pick = pickObjectPhoto,
    this.capture,
    required this.profileKey,
    required this.onPersonPressed,
    required this.width,
    required this.available,
  });

  final Animation<double> progress;
  final bool active;
  final String person;
  final ImageProvider? personAvatar;
  final ValueGetter<Offset?>? historyTarget;
  final PlayfulArchive? archive;
  final PhotoReader pick;
  final Future<LocalCapture> Function(Uint8List)? capture;
  final String? profileKey;
  final VoidCallback? onPersonPressed;
  final double width;
  final double available;

  @override
  State<SynastryObjectPage> createState() => _SynastryObjectPageState();
}

class _SynastryObjectPageState extends State<SynastryObjectPage> {
  SynastryTarget? _object;
  final _startKey = GlobalKey();
  bool _showingReport = false;
  bool _editing = false;

  Future<SynastryTarget?> _edit(SynastryTarget? initial) async {
    if (_editing || _showingReport) return null;
    _editing = true;
    try {
      return await editSynastryTarget(
        context,
        initial: initial,
        pick: widget.pick,
        capture: widget.capture,
      );
    } finally {
      _editing = false;
    }
  }

  Future<void> _choose({bool replace = false}) async {
    final pending =
        _object is SynastryObject &&
        (_object as SynastryObject).awaitingRecognition;
    final value = await _edit(replace || pending ? null : _object);
    if (mounted && value != null) setState(() => _object = value);
  }

  Future<void> _measure() async {
    if (_showingReport || _editing) return;
    var object = _object;
    if (object == null) return _choose();
    if (object is SynastryObject && object.awaitingRecognition) {
      final confirmed = await _edit(object);
      if (!mounted || confirmed == null) return;
      setState(() => _object = confirmed);
      if (confirmed is SynastryObject && confirmed.awaitingRecognition) return;
      object = confirmed;
    }
    final artwork = object is SynastryObject ? object.drawing : null;
    if (artwork == null && widget.profileKey == null) {
      widget.onPersonPressed?.call();
      return;
    }
    final report = artwork == null
        ? null
        : localReport(
            object.name,
            artwork,
            recognized: (object as SynastryObject).recognizedName,
          );
    final entry = PlayfulEntry.create(
      widget.person,
      report: report,
      manual: report == null ? object : null,
      score: report == null
          ? playfulAffinity(
              '${widget.person}|${widget.profileKey}',
              object.signature,
            )
          : null,
    );
    _showingReport = true;
    try {
      final button = _startKey.currentContext!.findRenderObject() as RenderBox;
      final overlay =
          Navigator.of(context).overlay!.context.findRenderObject()
              as RenderBox;
      final archive = widget.archive;
      final route = playfulResultRoute(
        context,
        entry,
        origin:
            button.localToGlobal(Offset.zero, ancestor: overlay) & button.size,
        report: report,
        onIssue: archive == null
            ? null
            : (issue) => archive.issueBadge(entry.id, issue),
        historyTarget: widget.historyTarget,
      );
      final closed = Navigator.of(context).push<void>(route);
      unawaited(archive?.add(entry, artwork?.color));
      await closed;
    } finally {
      _showingReport = false;
      if (mounted) setState(() => _object = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final object = _object;
    final pending = object is SynastryObject && object.awaitingRecognition;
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
                  child: DecoratedBox(
                    decoration: const ShapeDecoration(
                      shape: StadiumBorder(),
                      color: Color(0xd636294e),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 3,
                      ),
                      child: Text(
                        object.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: const Color(0xfffff3de)),
                      ),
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
                child: object == null || pending
                    ? null
                    : FrostedGlass.control(
                        child: IconButton(
                          tooltip: context.uiLabel('编辑信息'),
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
                          tooltip: context.uiLabel('重新添加'),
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
    key: _startKey,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(60),
      border: Border.all(color: const Color(0xb9ffdf9b)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x674a275e),
          blurRadius: 16,
          offset: Offset(0, 5),
        ),
      ],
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
