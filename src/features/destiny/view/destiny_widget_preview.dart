part of 'destiny_widget_setup.dart';

class _DesktopPreview extends StatefulWidget {
  const _DesktopPreview({required this.note});
  final FortuneDailyNote note;
  static const screenWidth = 300.0;
  static const screenHeight = 630.0;
  static const aspect = screenHeight / screenWidth;

  @override
  State<_DesktopPreview> createState() => _DesktopPreviewState();
}

class _DesktopPreviewState extends State<_DesktopPreview> {
  var _index = 0;
  double _drag = 0;

  void _turn(int delta) => setState(() {
    _index = (_index + delta) % FortuneNoteTopic.values.length;
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : const Color(0xff23395a);
    final topic = FortuneNoteTopic.values[_index];
    final time = TimeOfDay.now();
    const noteHeight = _DesktopPreview.screenHeight / 3;
    final noteWidth = noteHeight * FortuneWidgetDeck.size.aspectRatio;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return DecoratedBox(
      key: const ValueKey('note-preview-phone'),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff626d7d) : const Color(0xff303a48),
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x27243557),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AspectRatio(
          aspectRatio: 1 / _DesktopPreview.aspect,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: FittedBox(
              child: SizedBox(
                key: const ValueKey('note-preview-screen'),
                width: _DesktopPreview.screenWidth,
                height: _DesktopPreview.screenHeight,
                child: MediaQuery.withNoTextScaling(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _DawnWallpaper(dark)),
                      ),
                      Positioned(
                        top: 12,
                        left: 24,
                        right: 22,
                        child: ExcludeSemantics(
                          child: Row(
                            spacing: 5,
                            children: [
                              Text(
                                '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.signal_cellular_alt_rounded,
                                size: 15,
                                color: ink,
                              ),
                              Icon(Icons.wifi_rounded, size: 14, color: ink),
                              RotatedBox(
                                quarterTurns: 1,
                                child: Icon(
                                  Icons.battery_full_rounded,
                                  size: 16,
                                  color: ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 80,
                        left: (_DesktopPreview.screenWidth - noteWidth) / 2,
                        width: noteWidth,
                        height: noteHeight,
                        child: Semantics(
                          label:
                              '${context.uiLabel(topic.label)}  ${_index + 1}/4',
                          hint: context.uiLabel('轻点换一张'),
                          button: true,
                          onTap: () => _turn(1),
                          child: CallbackShortcuts(
                            bindings: {
                              const SingleActivator(
                                LogicalKeyboardKey.arrowRight,
                              ): () =>
                                  _turn(1),
                              const SingleActivator(
                                LogicalKeyboardKey.arrowLeft,
                              ): () =>
                                  _turn(-1),
                            },
                            child: GestureDetector(
                              onHorizontalDragStart: (_) => _drag = 0,
                              onHorizontalDragUpdate: (details) =>
                                  _drag += details.delta.dx,
                              onHorizontalDragEnd: (details) {
                                final distance =
                                    _drag +
                                    (details.primaryVelocity ?? 0) * .075;
                                if (distance.abs() > 26)
                                  _turn(distance < 0 ? 1 : -1);
                              },
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  key: const ValueKey('desktop-note-preview'),
                                  onTap: () => _turn(1),
                                  overlayColor: glassFocusOverlay,
                                  customBorder: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: reduceMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 285),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: (child, animation) =>
                                        FadeTransition(
                                          opacity: animation,
                                          child: RotationTransition(
                                            turns: Tween(
                                              begin: -.018,
                                              end: 0.0,
                                            ).animate(animation),
                                            child: ScaleTransition(
                                              scale: Tween(
                                                begin: .9,
                                                end: 1.0,
                                              ).animate(animation),
                                              child: child,
                                            ),
                                          ),
                                        ),
                                    child: FortuneWidgetDeck(
                                      key: ValueKey(topic),
                                      note: widget.note,
                                      topic: topic,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 15,
                        right: 15,
                        bottom: 22,
                        height: 58,
                        child: ExcludeSemantics(
                          child: FrostedGlass(
                            borderRadius: BorderRadius.circular(20),
                            tintOpacity: dark ? .4 : .34,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                for (final (glyph, top, base) in const [
                                  (Icons.call_rounded, 0xff7bdcaf, 0xff28af77),
                                  (
                                    Icons.chat_bubble_rounded,
                                    0xff74c8ff,
                                    0xff3d75e4,
                                  ),
                                  (
                                    Icons.wb_sunny_rounded,
                                    0xffffda7b,
                                    0xffef8846,
                                  ),
                                  (
                                    Icons.camera_alt_rounded,
                                    0xff7f8cab,
                                    0xff435071,
                                  ),
                                ])
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [Color(top), Color(base)],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      glyph,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 108,
                        right: 108,
                        height: 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: Colors.white70,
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
      ),
    );
  }
}

class _DawnWallpaper extends CustomPainter {
  const _DawnWallpaper(this.dark);
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final colors = dark
        ? const [Color(0xff24385d), Color(0xff756897), Color(0xffe8a5a3)]
        : const [Color(0xffa9cbed), Color(0xfff5ddd8), Color(0xffffe2c1)];
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(bounds),
    );
    final paint = Paint()..color = Colors.white70;
    for (final point in const [
      Offset(70, 45),
      Offset(77, 36),
      Offset(238, 42),
      Offset(170, 26),
    ]) {
      canvas.drawCircle(point, 1, paint);
    }
    for (final (top, amplitude, color) in [
      (size.height * .54, 90.0, dark ? 0xff68658b : 0xff98b3cf),
      (size.height * .67, -82.0, dark ? 0xff3e5275 : 0xff738fae),
      (size.height * .78, 56.0, dark ? 0xff1f3356 : 0xff516e95),
    ]) {
      final wave = Path()
        ..moveTo(0, top)
        ..cubicTo(
          90,
          top + amplitude,
          165,
          top - amplitude / 2,
          size.width,
          top + 20,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(wave, paint..color = Color(color));
    }
  }

  @override
  bool shouldRepaint(_DawnWallpaper old) => old.dark != dark;
}
