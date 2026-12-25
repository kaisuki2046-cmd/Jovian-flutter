import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../../ui/popup_close_button.dart';
import '../../../ui/interface_language.dart';
import '../../fortune/model/fortune_daily_note_archive.dart';
import '../../fortune/view/fortune_note_sheet.dart';
import '../model/fortune_status.dart';
import 'message_design.dart';

class MessageStatusAvatar extends StatelessWidget {
  const MessageStatusAvatar({
    super.key,
    required this.status,
    required this.child,
    required this.onOpen,
  });

  final FortuneStatus status;
  final MessageAvatar child;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => _UntilMidnight(
    status: status,
    expired: Center(child: child),
    child: Tooltip(
      message: context.uiLabel('查看状态'),
      child: InkResponse(
        onTap: onOpen,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(child: _StatusRing()),
            child,
          ],
        ),
      ),
    ),
  );
}

class _StatusRing extends StatefulWidget {
  const _StatusRing();

  @override
  State<_StatusRing> createState() => _StatusRingState();
}

class _StatusRingState extends State<_StatusRing>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _turn,
    child: const RepaintBoundary(
      child: CustomPaint(painter: _StoryRingPainter()),
    ),
  );
}

class _StoryRingPainter extends CustomPainter {
  const _StoryRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final radius = size.shortestSide / 2 - 2;
    final spectrum = const SweepGradient(
      colors: [
        Color(0xff36b79a),
        Color(0xff538de1),
        Color(0xff9269d9),
        Color(0xffdb80a2),
        Color(0xffdeaf62),
        Color(0xff36b79a),
      ],
    ).createShader(bounds);
    final gleam = const SweepGradient(
      colors: [
        Color(0x0030bff6),
        Color(0xb64dbfeb),
        Color(0xff82eaff),
        Color(0xfffffbed),
        Color(0xffbd94ff),
        Color(0x00bd94ff),
        Color(0x0030bff6),
      ],
      stops: [0, .09, .16, .195, .222, .26, 1],
    ).createShader(bounds);
    final line = Paint()..style = PaintingStyle.stroke;
    canvas.drawCircle(
      bounds.center,
      radius,
      line
        ..strokeWidth = 2.1
        ..shader = spectrum,
    );
    canvas.drawCircle(
      bounds.center,
      radius,
      line
        ..strokeWidth = 2.25
        ..shader = gleam,
    );
  }

  @override
  bool shouldRepaint(covariant _StoryRingPainter oldDelegate) => false;
}

class _UntilMidnight extends StatefulWidget {
  const _UntilMidnight({
    required this.status,
    required this.child,
    required this.expired,
  });
  final FortuneStatus status;
  final Widget child;
  final Widget expired;
  @override
  State<_UntilMidnight> createState() => _UntilMidnightState();
}

class _UntilMidnightState extends State<_UntilMidnight> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(_UntilMidnight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status.expiresAt != widget.status.expiresAt) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (widget.status.active) {
      _timer = Timer(
        widget.status.expiresAt.difference(DateTime.now()),
        () => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.status.active ? widget.child : widget.expired;
}

Future<void> openFortuneStory(
  BuildContext context,
  FortuneStatus status, {
  required String author,
  String? avatar,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  MaterialPageRoute(
    builder: (_) =>
        MessageStoryPage(status: status, author: author, avatar: avatar),
    fullscreenDialog: true,
  ),
);

class MessageStoryPage extends StatefulWidget {
  const MessageStoryPage({
    super.key,
    required this.status,
    required this.author,
    this.avatar,
  });

  final FortuneStatus status;
  final String author;
  final String? avatar;

  @override
  State<MessageStoryPage> createState() => _MessageStoryPageState();
}

class _MessageStoryPageState extends State<MessageStoryPage> {
  final _pages = PageController();
  late final _note = FortuneDailyNote.forDate(widget.status.date);
  int _current = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _show(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 14, 8, 4),
    child: Row(
      children: [
        MessageAvatar(name: widget.author, asset: widget.avatar, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const UiText(
                '今日运势',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        PopupCloseButton(
          color: Colors.white,
          tooltip: context.uiLabel('关闭'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  Widget _progress() {
    final topics = widget.status.topics;
    final color = topics[_current].tone.notePaper;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Row(
        children: [
          for (int i = 0; i < topics.length; i++)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: i == _current ? color : Colors.white24,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _notes(BuildContext context, BoxConstraints box) {
    final topics = widget.status.topics;
    final layout = FortuneNoteLayout.of(context, box.maxWidth - 12);
    final behavior = ScrollConfiguration.of(context);
    return PageView.builder(
      key: const ValueKey('status-pages'),
      scrollBehavior: behavior.copyWith(
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
      ),
      controller: _pages,
      itemCount: topics.length,
      onPageChanged: (index) => setState(() => _current = index),
      itemBuilder: (_, i) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox.fromSize(
          size: layout.previewSize,
          child: Center(
            child: SizedBox(
              width: layout.width,
              height: layout.height,
              child: FortuneNoteSheet(
                topic: topics[i],
                tone: topics[i].tone,
                date: _note.date,
                sample: _note.sample,
                luckyColors: _note.luckyColors,
                sideOverhang: layout.sideOverhang,
                assistantMaxHeight: layout.height * .5,
                footer: const SizedBox(height: 10),
                onOpen: null,
                mouseCursor: topics.length > 1
                    ? SystemMouseCursors.grab
                    : SystemMouseCursors.basic,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _deck() => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          Navigator.pop(context),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
        if (_current > 0) _show(_current - 1);
      },
      const SingleActivator(LogicalKeyboardKey.arrowRight): () {
        if (_current + 1 < widget.status.topics.length) _show(_current + 1);
      },
    },
    child: Focus(
      autofocus: true,
      child: Column(
        children: [
          _progress(),
          Expanded(child: LayoutBuilder(builder: _notes)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final topics = widget.status.topics;
    final color = topics[_current].tone.notePaper;
    return Scaffold(
      backgroundColor: messageInk,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: .86,
            colors: [
              Color.alphaBlend(color.withValues(alpha: .32), messageInk),
              const Color(0xff1e1a32),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                children: [
                  _header(),
                  Expanded(
                    child: _UntilMidnight(
                      status: widget.status,
                      expired: const Center(
                        child: UiText(
                          '状态已结束',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      child: _deck(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
