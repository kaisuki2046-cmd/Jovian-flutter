part of 'playful_report.dart';

Future<Uint8List> _snapshot(GlobalKey key, {Color? background}) async {
  await WidgetsBinding.instance.endOfFrame;
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  var picture = await boundary.toImage(
    pixelRatio: math.min(3.5, 1080 / boundary.size.width),
  );
  try {
    // The scrolling poster sits above a fixed scene. Give the exported
    // image a solid backing without capturing the surrounding controls.
    if (background != null) {
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
        ..drawColor(background, BlendMode.src)
        ..drawImage(picture, Offset.zero, Paint());
      final composite = recorder.endRecording();
      try {
        final opaque = await composite.toImage(picture.width, picture.height);
        picture.dispose();
        picture = opaque;
      } finally {
        composite.dispose();
      }
    }
    final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  } finally {
    picture.dispose();
  }
}

void _notice(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: _ink,
        duration: const Duration(seconds: 2),
        content: Text(text, style: _type(14, color: _white)),
      ),
    );
}

Future<void> _save(BuildContext sheet, Uint8List bytes, String name) async {
  try {
    final message = await savePlayfulImage(bytes, name);
    if (!sheet.mounted) return;
    _notice(sheet, message);
    Navigator.pop(sheet);
  } catch (_) {
    if (sheet.mounted) _notice(sheet, '保存失败，请重试');
  }
}

Future<void> _openSheet(
  BuildContext context,
  WidgetBuilder content, {
  Color barrierColor = const Color(0xb318142b),
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  barrierColor: barrierColor,
  elevation: 0,
  showDragHandle: false,
  constraints: const BoxConstraints(maxWidth: 480),
  builder: (sheet) => Theme(
    data: _paperTheme,
    child: SingleChildScrollView(child: content(sheet)),
  ),
);

Future<void> _showSheet(
  BuildContext context,
  String title,
  WidgetBuilder content,
) => _openSheet(context, (sheet) => _sheetPaper(sheet, title, content(sheet)));

Widget _sheetPaper(BuildContext context, String? title, Widget child) =>
    Material(
      color: _white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 6, 4, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: _type(20, weight: FontWeight.w800),
                      ),
                    ),
                    PopupCloseButton(
                      color: _ink,
                      tooltip: '关闭',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Padding(padding: const EdgeInsets.only(right: 18), child: child),
            ],
          ),
        ),
      ),
    );

class _Souvenir extends StatefulWidget {
  const _Souvenir(
    this.sample,
    this.analysis,
    this.staffNumber,
    this.issue,
    this.onIssue,
  );
  final Future<DrawingAnalysis> analysis;
  final PlayfulSample sample;
  final String? staffNumber;
  final StaffIssue? issue;
  final Future<void> Function(StaffIssue) onIssue;
  @override
  State<_Souvenir> createState() => _SouvenirState();
}

class _SouvenirState extends State<_Souvenir>
    with SingleTickerProviderStateMixin {
  final _art = GlobalKey();
  final _sound = BadgeSound();
  late final _flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _issueMs),
    value: 1,
  )..addListener(_onFrame);
  bool _stamped = true;

  void _onFrame() {
    final ms = (_flight.value * _issueMs).round();
    if (_stamped || ms < _contactMs) return;
    setState(() => _stamped = true);
    // A dismissed or backgrounded sheet must not sound on the way out.
    if (ModalRoute.isCurrentOf(context) == true &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
        ms - _contactMs < 120) {
      _sound.strike();
    }
  }

  @override
  void dispose() {
    _flight.dispose();
    _sound.dispose();
    super.dispose();
  }

  late StaffDesign? _design = widget.issue?.design;
  late List<PlayfulReply> _choices = widget.sample.replies;
  late String _question = widget.sample.question;
  late PlayfulReply? _answer = _savedAnswer();

  PlayfulReply? _savedAnswer() {
    final role = widget.issue?.role;
    if (role == null) return null;
    final s = widget.sample;
    final offered = s.replies.where((r) => r.label == role).firstOrNull;
    if (offered != null || s.drawing == null) return offered;
    // A previously issued job might have come from a later set of choices.
    return localStaffRole(
      s.partner,
      s.drawing!.seed,
      role,
      storyTitle: s.title,
      meterSeed: s.meterSeed,
    );
  }

  void _chooseAgain() {
    final s = widget.sample;
    setState(() {
      if (s.souvenir == '工牌' && s.drawing != null) {
        _choices = otherStaffRoles(s, _choices, _answer?.label);
        _question = '这次给我换个岗吧！「${_choices.first.label}」怎么样？';
      }
      _answer = null;
    });
  }

  Future<void> _select(PlayfulReply option) async {
    if (widget.sample.souvenir != '工牌') {
      setState(() => _answer = option);
      return;
    }
    final design = drawStaffDesign(previous: _design);
    final reduced = synastryReduceMotion(context);
    setState(() {
      _answer = option;
      _design = design;
      _stamped = reduced;
    });
    if (reduced) {
      _flight.value = 1;
      _sound.strike();
    } else {
      _sound.prepare();
      _flight.forward(from: 0);
    }
    try {
      await widget.onIssue((role: option.label, design: design));
    } catch (_) {
      if (mounted) _notice(context, '工牌未能同步到合盘记录，请重试');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sample, answer = _answer;
    if (answer == null) {
      return _sheetPaper(
        context,
        s.sheetTitle,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Image(image: s.picture, width: 34, height: 40),
                const SizedBox(width: 8),
                Expanded(child: Text(s.partner, style: _type(16))),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                color: s.wash,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _question,
                style: _type(
                  16,
                  weight: FontWeight.w500,
                ).copyWith(height: 1.55),
              ),
            ),
            for (final option in _choices)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: OutlinedButton(
                  onPressed: () => _select(option),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    side: BorderSide(color: s.accent.withValues(alpha: .35)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          key: const ValueKey('staff-option'),
                          style: _type(15),
                        ),
                      ),
                      JovianIcon(
                        Icons.send_outlined,
                        color: s.accent,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    }
    final badge = s.souvenir == '工牌';
    // Only this subtree goes into the PNG. No modal, archive paper or controls.
    final artwork = Center(
      child: RepaintBoundary(
        key: _art,
        child: SizedBox(
          width: badge
              ? 360
              : math.min(248, MediaQuery.sizeOf(context).height * .32),
          child: FittedBox(
            child: MediaQuery.withNoTextScaling(
              child: badge
                  ? PlayfulStaffBadge(
                      partner: s.partner,
                      office: s.cardTitle,
                      portrait: PlayfulBadgePortrait(
                        image: Image(image: s.picture, fit: BoxFit.contain),
                        analysis: s.drawing?.segmented == false
                            ? null
                            : widget.analysis,
                        initial: s.drawing?.segmented == false
                            ? null
                            : s.drawing?.analysis,
                      ),
                      role: answer.label.split('，').last,
                      design: _design!,
                      showSeal: _stamped,
                      footer: answer.footer,
                      number: widget.staffNumber == null
                          ? (s.chips ? '编号   0001' : '工号   0500')
                          : '工号   ${widget.staffNumber}',
                    )
                  : _CardArt(s, answer),
            ),
          ),
        ),
      ),
    );
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!badge) ...[artwork, const SizedBox(height: 14)],
        Text('「${answer.reply}」', style: _type(15).copyWith(height: 1.6)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _chooseAgain,
            child: Text(s.again, style: _type(14, color: s.accent)),
          ),
        ),
        _YellowButton(
          '存下这张${s.souvenir}',
          Icons.file_download_outlined,
          () async {
            try {
              final bytes = await _snapshot(_art);
              if (context.mounted) {
                await _save(context, bytes, '${s.title}-${answer.label}');
              }
            } catch (_) {
              if (context.mounted) _notice(context, '图片还没准备好，请重试');
            }
          },
        ),
      ],
    );
    if (!badge) return _sheetPaper(context, s.sheetTitle, controls);
    // Use the free space on tall phones to float the badge above the actions.
    // On compact screens the whole sheet remains scrollable.
    final gap = (MediaQuery.sizeOf(context).height - 554) * .42;
    return BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Column(
        children: [
          Stack(
            children: [
              _BadgeEntrance(flight: _flight, design: _design!, child: artwork),
              Positioned(
                right: 4,
                top: 4,
                child: IconButton.filled(
                  tooltip: '关闭',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0x8c211f30),
                  ),
                  icon: const JovianIcon(
                    Icons.close_rounded,
                    color: _white,
                    size: 18,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
          SizedBox(height: gap.clamp(10.0, 160.0)),
          _BadgeActions(
            flight: _flight,
            child: _sheetPaper(context, null, controls),
          ),
        ],
      ),
    );
  }
}

class _CardArt extends StatelessWidget {
  const _CardArt(this.sample, this.answer);
  final PlayfulSample sample;
  final PlayfulReply answer;

  @override
  Widget build(BuildContext context) {
    final slot = answer.label.split('，').last;
    return Semantics(
      label: sample.partner + '的' + sample.souvenir + '，' + answer.label,
      excludeSemantics: true,
      child: Container(
        width: 260,
        height: 320,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xfffffdf5),
          borderRadius: BorderRadius.circular(20),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _ink, width: 2.5),
        ),
        child: Stack(
          children: [
            Container(
              height: 72,
              decoration: BoxDecoration(
                color: sample.tint,
                border: const Border(bottom: BorderSide(color: _ink, width: 2)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 52,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _white,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: _ink, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    sample.cardTitle,
                    style: _type(22, pen: true, weight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              top: 92,
              child: Container(
                width: 92,
                height: 136,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: _white,
                  border: Border.all(color: _ink, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image(image: sample.picture, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              left: 122,
              top: 102,
              width: 126,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      sample.partner,
                      style: _type(19, weight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(slot, style: _type(16, color: sample.accent)),
                  const SizedBox(height: 10),
                  Text(
                    sample.chips ? '编号   0001' : '工号   0500',
                    style: _type(14, weight: FontWeight.normal),
                  ),
                ],
              ),
            ),
            const Positioned(
              left: 20,
              right: 20,
              top: 246,
              child: Divider(height: 1, color: Color(0xff93968b)),
            ),
            Positioned(top: 192, left: 179, child: _souvenirSeal(answer.stamp)),
            Positioned(
              top: 266,
              left: 6,
              right: 6,
              child: Text(
                answer.footer,
                style: _type(18, pen: true),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _souvenirSeal(String stamp) {
  const red = Color(0xffce4a34);
  return Transform.rotate(
    angle: -.21,
    child: Container(
      width: 58,
      height: 58,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: red, width: 2),
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: red),
        ),
        child: Text(stamp, style: _type(18, pen: true, color: red)),
      ),
    ),
  );
}
