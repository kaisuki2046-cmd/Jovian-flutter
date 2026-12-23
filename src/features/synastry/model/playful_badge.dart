import 'dart:math';
import 'dart:ui' show Color;

// Stable names are stored in the archive; the order is only for drawing lots.
enum StaffPalette {
  mint('薄荷葡萄', 0xffa5decb, 0xff447874, 0xffc7afe9, 0xffffadba),
  peach('蜜桃乌龙', 0xffffb4b2, 0xffa85462, 0xffffe2a0, 0xff86d1be),
  soda('海盐汽水', 0xff99cefa, 0xff3f719f, 0xffa0ecdc, 0xffffb490),
  lemon('柠檬奶冻', 0xffffdf82, 0xffa06a35, 0xffacd6fa, 0xffff91a6),
  taro('香芋草莓', 0xffc6b4f4, 0xff72529d, 0xffffbad4, 0xff9bdccc),
  melon('青提白桃', 0xffcbe69b, 0xff587947, 0xffffc5a6, 0xffb09ce5),
  rose('樱花奶霜', 0xffffbfde, 0xffa65483, 0xffbce9e4, 0xffffbd66),
  apricot('杏子雪酪', 0xffffbf84, 0xffa85939, 0xffe0c9fa, 0xff82c6ed),
  berry('蓝莓芝士', 0xffaebff9, 0xff505c9b, 0xffffdfa0, 0xffff9fbc),
  cream('香草抹茶', 0xffffefbc, 0xff98704b, 0xffb8dfa4, 0xffed9893);

  const StaffPalette(
    this.label,
    this._frame,
    this._edge,
    this._banner,
    this._ribbon,
  );

  final String label;
  final int _frame, _edge, _banner, _ribbon;
  Color get frame => Color(_frame);
  Color get edge => Color(_edge);
  Color get banner => Color(_banner);
  Color get ribbon => Color(_ribbon);
}

enum StaffStamp {
  intern('实习'),
  permanent('转正'),
  attendance('全勤'),
  slacking('摸鱼'),
  special('特聘'),
  duty('在岗'),
  early('早退'),
  vacation('休假'),
  promotion('升职'),
  paid('带薪');

  const StaffStamp(this.label);
  final String label;
}

typedef StaffDesign = ({StaffPalette palette, StaffStamp stamp});
typedef StaffIssue = ({String role, StaffDesign design});

// Each deliberate reissue changes both draws. Rebuilding a widget never rolls.
StaffDesign drawStaffDesign({StaffDesign? previous}) {
  final random = Random();
  T pick<T>(List<T> all, T? last) {
    final pool = last == null ? all : all.where((v) => v != last).toList();
    return pool[random.nextInt(pool.length)];
  }

  return (
    palette: pick(StaffPalette.values, previous?.palette),
    stamp: pick(StaffStamp.values, previous?.stamp),
  );
}
