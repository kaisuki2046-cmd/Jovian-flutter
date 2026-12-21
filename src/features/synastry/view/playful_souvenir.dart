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

Future<void> _showSheet(
  BuildContext context,
  String title,
  WidgetBuilder content,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: _white,
  constraints: const BoxConstraints(maxWidth: 480),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
  ),
  builder: (sheet) => Theme(
    data: _paperTheme,
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: _type(20, weight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: '关闭',
                  icon: const JovianIcon(Icons.close_rounded, color: _ink),
                  onPressed: () => Navigator.pop(sheet),
                ),
              ],
            ),
            const SizedBox(height: 8),
            content(sheet),
          ],
        ),
      ),
    ),
  ),
);

class _Souvenir extends StatefulWidget {
  const _Souvenir(this.sample, this.staffNumber, this.onRoleSelected);
  final PlayfulSample sample;
  final String? staffNumber;
  final Future<void> Function(String)? onRoleSelected;
  @override
  State<_Souvenir> createState() => _SouvenirState();
}

class _SouvenirState extends State<_Souvenir> {
  final _art = GlobalKey();
  PlayfulReply? _answer;

  @override
  Widget build(BuildContext context) {
    final s = widget.sample, answer = _answer;
    if (answer == null) {
      return Column(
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
              s.question,
              style: _type(16, weight: FontWeight.w500).copyWith(height: 1.55),
            ),
          ),
          for (final option in s.replies)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: OutlinedButton(
                onPressed: () async {
                  setState(() => _answer = option);
                  if (s.souvenir != '工牌') return;
                  try {
                    await widget.onRoleSelected?.call(option.label);
                  } catch (_) {
                    if (context.mounted) _notice(context, '职位未能同步到合盘记录，请重试');
                  }
                },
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
                    Expanded(child: Text(option.label, style: _type(15))),
                    JovianIcon(Icons.send_outlined, color: s.accent, size: 18),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: RepaintBoundary(
            key: _art,
            child: SizedBox(
              width: s.souvenir == '工牌'
                  ? 360
                  : math.min(248, MediaQuery.sizeOf(context).height * .32),
              child: FittedBox(
                child: MediaQuery.withNoTextScaling(
                  child: s.souvenir == '工牌'
                      ? PlayfulStaffBadge(
                          partner: s.partner,
                          office: s.cardTitle,
                          portrait: Image(
                            image: s.picture,
                            fit: BoxFit.contain,
                          ),
                          role: answer.label.split('，').last,
                          stamp: answer.stamp,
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
        ),
        const SizedBox(height: 14),
        Text('「' + answer.reply + '」', style: _type(15).copyWith(height: 1.6)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _answer = null),
            child: Text(s.again, style: _type(14, color: s.accent)),
          ),
        ),
        _YellowButton(
          '存下这张' + s.souvenir,
          Icons.file_download_outlined,
          () async {
            try {
              final bytes = await _snapshot(_art);
              if (context.mounted)
                await _save(context, bytes, s.title + '-' + answer.label);
            } catch (_) {
              if (context.mounted) _notice(context, '图片还没准备好，请重试');
            }
          },
        ),
      ],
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
