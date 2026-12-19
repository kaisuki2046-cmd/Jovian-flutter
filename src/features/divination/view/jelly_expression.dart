part of 'jelly_assistant.dart';

enum JellyExpression {
  laugh('01_happy_laugh'),
  wink('02_wink'),
  surprise('03_surprised'),
  teary('04_teary'),
  angry('05_angry_pout'),
  sleepy('06_sleepy', shift: Offset.zero),
  puzzled('07_puzzled'),
  love('08_love', shift: Offset(0, 26)),
  excited('09_excited', shift: Offset(0, 30)),
  listening('10_listening', shift: Offset(0, 33)),
  uneven('11_asymmetric_eyes', shift: Offset(11, 40));

  const JellyExpression(this.file, {this.shift = const Offset(0, 11)});

  final String file;
  // Align the eyes, not the optional symbols above them, on the 640px body.
  final Offset shift;

  static const _happy = [laugh, wink, love, excited];
  static const _casual = [
    laugh,
    wink,
    surprise,
    love,
    excited,
    listening,
    sleepy,
    uneven,
  ];
  static const _overwhelmed = [puzzled, teary, angry];

  JellyExpression get nextHappy =>
      _happy[(_happy.indexOf(this) + 1) % _happy.length];

  JellyExpression afterTap(int count) => count >= 3
      ? _overwhelmed[(count - 3) % _overwhelmed.length]
      : _casual[(_casual.indexOf(this) + 1) % _casual.length];

  ImageProvider get asset => ResizeImage(
    AssetImage('src/features/divination/assets/assistant/$file.png'),
    width: 640,
  );

  // Build one texture per change. The original bounce, cheek deformation and
  // sunlight then act on the face and the body in the same pass.
  ui.Image compose(ui.Image body, ui.Image face) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImage(body, Offset.zero, Paint());
    canvas.scale(body.width / 640, body.height / 640);

    // Feather the skin colour over the two eyes and smile baked into the PNG.
    void cover(Offset center, double radius, Color skin) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [skin, skin, skin.withAlpha(0)],
            const [0, .72, 1],
          ),
      );
    }

    cover(const Offset(239.5, 390.5), 39, const Color(0xfff4eff9));
    cover(const Offset(400.5, 390.5), 39, const Color(0xfff0ecf7));
    cover(const Offset(320, 404), 30, const Color(0xfff3eef8));
    canvas.drawImageRect(
      face,
      Rect.fromLTWH(0, 0, face.width.toDouble(), face.height.toDouble()),
      shift & const Size.square(640),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    final result = picture.toImageSync(body.width, body.height);
    picture.dispose();
    return result;
  }
}
