import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:image_picker/image_picker.dart';
import 'local_doodle.dart';
import 'photo_input_native.dart'
    if (dart.library.js_interop) 'photo_input_web.dart';

const _modelPath = 'src/features/synastry/assets/mobilenet_v1_075_192.tflite';
const _edge = 192;
typedef ObjectGuess = ({String? name, String color});
typedef PhotoReader = Future<Uint8List?> Function(ImageSource source);

Future<Uint8List?> pickObjectPhoto(ImageSource source) {
  // Keep the user gesture synchronous so browsers can open the picker.
  unawaited(prepareLocalDoodle());
  return pickPhoto(source);
}

/// Fit the entire photograph into the classifier thumbnail. A small neutral
/// margin keeps off-centre objects and their corners visible.
Future<ObjectGuess> identifyObject(Uint8List photo) async {
  final codec = await ui.instantiateImageCodec(photo);
  final ui.Image image;
  try {
    image = (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
  try {
    final network = _MobileNet(await rootBundle.load(_modelPath));
    final scene = await _thumbnail(
      image,
      (_edge - 8) / math.max(image.width, image.height),
    );
    final whole = await network.predict(scene.rgb);
    // A tight view is evidence, not a replacement for the original frame.
    // Skip the extra pass when an ordinary object is unambiguous.
    final zoom = _needsDetail(whole)
        ? await network.predict(
            (await _thumbnail(
              image,
              _edge / math.min(image.width, image.height),
            )).rgb,
          )
        : null;
    return (name: _classify(whole, zoom, scene.multicolor), color: scene.color);
  } finally {
    image.dispose();
  }
}

Future<({Uint8List rgb, String color, bool multicolor})> _thumbnail(
  ui.Image image,
  double scale,
) async {
  final target = ui.Rect.fromCenter(
    center: const ui.Offset(_edge / 2, _edge / 2),
    width: image.width * scale,
    height: image.height * scale,
  );
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xffe5e5e5), ui.BlendMode.src)
    ..drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      target,
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
  final picture = recorder.endRecording();
  final thumb = await picture.toImage(_edge, _edge);
  picture.dispose();
  final data = await thumb.toByteData();
  thumb.dispose();
  if (data == null) throw const FormatException('Unreadable image');
  final rgba = Uint8List.sublistView(data);
  final input = Uint8List(_edge * _edge * 3);
  final colors = <String, int>{};
  for (int i = 0; i < _edge * _edge; i++) {
    final r = rgba[i * 4], g = rgba[i * 4 + 1], b = rgba[i * 4 + 2];
    input[i * 3] = r;
    input[i * 3 + 1] = g;
    input[i * 3 + 2] = b;
    final x = i % _edge - 96, y = i ~/ _edge - 96;
    if (x * x + y * y < 50 * 50 &&
        x.abs() < target.width / 2 &&
        y.abs() < target.height / 2 &&
        rgba[i * 4 + 3] > 127) {
      final name = _color(r, g, b);
      colors[name] = (colors[name] ?? 0) + 1;
    }
  }
  final color = colors.isEmpty
      ? ''
      : colors.keys.reduce((a, b) => colors[a]! > colors[b]! ? a : b);
  final vivid = colors.entries.where(
    (e) => !const {'黑色', '灰色', '白色'}.contains(e.key) && e.value > 280,
  );
  return (rgb: input, color: color, multicolor: vivid.length >= 4);
}

class _Scores {
  _Scores(this.logits, this.step);
  final Uint8List logits;
  final double step;
  late final peak = logits.reduce(math.max);
  late final index = logits.indexOf(peak);
  late final confidence =
      1 / logits.fold<double>(0, (s, v) => s + math.exp((v - peak) * step));
  double operator [](int i) => confidence * math.exp((logits[i] - peak) * step);
}

bool _needsDetail(_Scores s) =>
    s.confidence < .45 ||
    s[866] + s[851] > .03 ||
    const {
      418,
      454,
      482,
      519,
      550,
      611,
      612,
      614,
      693,
      710,
      720,
      723,
      894,
      917,
      918,
      922,
    }.contains(s.index);

String? _classify(_Scores scene, _Scores? crop, bool multicolor) {
  double support(int id) => math.max(scene[id], crop?[id] ?? 0);
  // Related classes often split the evidence. A toy shop by itself is a
  // setting, a comic is not necessarily a physical book, etc.
  final toys = support(851), display = support(866);
  if (support(918) > .14 &&
      (scene[918] + scene[917] > .03 || support(918) > .45)) {
    return '漫画书';
  }
  if (display > .15 && toys > .015) return '玩偶陈列';
  if (display > .06 && support(454) > .4) return '周边货架';
  // Jersey and sweatshirt are competing guesses for the same garment.
  if (support(611) > .35 && support(842) > .15) return '上衣';
  if (toys > .12 || (toys > .035 && display > .05)) {
    if (support(389) > .20 && support(389) > toys) return '熊猫玩偶';
    return '玩偶';
  }
  if (support(482) > .025 &&
      (support(614) > .02 || support(869) > .04 || support(693) > .04)) {
    return '卡带';
  }
  if (multicolor &&
      scene.confidence < .4 &&
      support(710) + support(894) + support(612) > .35)
    return '彩色印花';
  if (support(720) > .25 && display > .015) return '卡通摆件';
  final i = scene.index;
  if (scene.confidence < .20 &&
      (crop == null || crop.index != i || crop.confidence < .16))
    return null;
  if (i >= 282 && i <= 286) return '猫';
  if (i >= 152 && i <= 269) return '狗';
  return _objects[i];
}

String _color(int r, int g, int b) {
  final hi = math.max(r, math.max(g, b)),
      lo = math.min(r, math.min(g, b)),
      d = hi - lo;
  if (hi < 53) return '黑色';
  if (d < hi * .15) return hi > 208 ? '白色' : '灰色';
  final h =
      (60 *
          (hi == r
              ? (g - b) / d
              : hi == g
              ? 2 + (b - r) / d
              : 4 + (r - g) / d)) %
      360;
  if (h < 15 || h >= 337) return g > 102 && hi > 194 ? '粉色' : '红色';
  if (h < 48)
    return hi < 180
        ? '棕色'
        : lo > 146
        ? '米色'
        : '橙色';
  if (h < 67) return '黄色';
  if (h < 166) return '绿色';
  if (h < 188) return '青色';
  if (h < 254) return '蓝色';
  if (h < 308) return '紫色';
  return '粉色';
}

/// Only the fixed, bundled UINT8 MobileNet V1 graph is supported. All model
/// offsets are local to the TFLite FlatBuffer. Never parse user data as a model.
class _MobileNet {
  _MobileNet(this.bytes);
  final ByteData bytes;
  int _word(int at) => bytes.getInt32(at, Endian.little);
  int _short(int at) => bytes.getUint16(at, Endian.little);
  int _field(int table, int slot) {
    final directory = table - _word(table);
    final key = 4 + slot * 2;
    final delta = key < _short(directory) ? _short(directory + key) : 0;
    return delta == 0 ? 0 : table + delta;
  }

  int _ptr(int at) => at + _word(at);
  int _vector(int table, int slot) => _ptr(_field(table, slot)) + 4;
  int _tensor(int index) => _ptr(_tensors + index * 4);
  int _buffer(int tensor) {
    final id = _word(_field(tensor, 2));
    return _vector(_ptr(_buffers + id * 4), 0);
  }

  int _zero(int t) => _word(_vector(_ptr(_field(t, 4)), 3));
  double _scale(int t) =>
      bytes.getFloat32(_vector(_ptr(_field(t, 4)), 2), Endian.little);
  late final int _model = _word(0);
  late final int _graph = _ptr(_vector(_model, 2));
  late final int _tensors = _vector(_graph, 0);
  late final int _buffers = _vector(_model, 4);
  late final int _ops = _vector(_graph, 3);

  // Keep the 1x1 products out of the async state machine. All terms are
  // integers. Use the same bias and quantize once after the entire dot.
  @pragma('dart2js:noInline')
  static void _pointwise(
    Uint8List src,
    Int16List weights,
    Uint8List dst,
    List<int> bias,
    int channels,
    int start,
    int cells,
    double multiplier,
    int zero,
  ) {
    final count = bias.length;
    for (int cell = start; cell < start + cells; cell++) {
      final x = cell * channels;
      for (int c = 0; c < count; c++) {
        int sum = bias[c];
        final k = c * channels;
        int q = 0;
        for (; q + 3 < channels; q += 4) {
          sum +=
              src[x + q] * weights[k + q] +
              src[x + q + 1] * weights[k + q + 1] +
              src[x + q + 2] * weights[k + q + 2] +
              src[x + q + 3] * weights[k + q + 3];
        }
        for (; q < channels; q++) {
          sum += src[x + q] * weights[k + q];
        }
        dst[cell * count + c] = ((sum * multiplier).round() + zero).clamp(
          0,
          255,
        );
      }
    }
  }

  Future<_Scores> predict(Uint8List input) async {
    final clock = Stopwatch()..start();
    // Initial 3x3 convolution, then 13 pairs of depthwise and pointwise
    // convolutions, global average pooling, and the ImageNet classifier.
    for (int layer = 0; layer <= 28; layer++) {
      final op = _ptr(_ops + 4 * layer);
      final args = _vector(op, 1);
      final from = _tensor(_word(args));
      final to = _tensor(_word(_vector(op, 2)));
      final shape = _vector(from, 0);
      final dim = _word(shape + 4);
      final channels = _word(shape + 12);
      if (layer == 27) {
        final pooled = Uint8List(channels);
        for (int c = 0; c < channels; c++) {
          int sum = 0;
          for (int j = c; j < input.length; j += channels) {
            sum += input[j];
          }
          pooled[c] = (sum / (dim * dim)).round();
        }
        input = pooled;
        continue;
      }
      final filter = _tensor(_word(args + 4));
      final weights = _buffer(filter);
      final biases = _buffer(_tensor(_word(args + 8)));
      final kernel = _word(_vector(filter, 0) + 4);
      final outputShape = _vector(to, 0);
      final size = _word(outputShape + 4), count = _word(outputShape + 12);
      final stride = dim ~/ size;
      final output = Uint8List(size * size * count);
      final offset = _zero(filter);
      final xZero = _zero(from), yZero = _zero(to);
      final multiplier = _scale(from) * _scale(filter) / _scale(to);
      final filterSize =
          kernel * kernel * (layer.isOdd ? channels : count * channels);
      final w = Int16List(filterSize);
      for (int i = 0; i < w.length; i++) {
        w[i] = bytes.getUint8(weights + i) - offset;
      }
      final bias = List.generate(count, (j) => _word(biases + 4 * j));

      for (int row = 0; row < size; row++) {
        // Cooperate with Flutter on Web, where isolates are unavailable.
        if (clock.elapsedMilliseconds >= 10) {
          await Future<void>.delayed(Duration.zero);
          clock.reset();
        }
        if (kernel == 1) {
          _pointwise(
            input,
            w,
            output,
            bias,
            channels,
            row * size,
            size,
            multiplier,
            yZero,
          );
          continue;
        }
        for (int col = 0; col < size; col++) {
          final cell = row * size + col;
          for (int c = 0; c < count; c++) {
            int sum = bias[c];
            // SAME padding for a 3x3 kernel on these even-sized maps.
            for (int dy = 0; dy < 3; dy++) {
              final y = row * stride + dy - (2 - stride);
              if (y < 0 || y >= dim) continue;
              for (int dx = 0; dx < 3; dx++) {
                final x = col * stride + dx - (2 - stride);
                if (x < 0 || x >= dim) continue;
                final start = (y * dim + x) * channels;
                final tap = (dy * 3 + dx) * channels;
                if (layer == 0) {
                  for (int q = 0; q < channels; q++) {
                    sum += (input[start + q] - xZero) * w[c * 27 + tap + q];
                  }
                } else {
                  sum += input[start + c] * w[tap + c];
                }
              }
            }
            output[cell * count + c] = ((sum * multiplier).round() + yZero)
                .clamp(0, 255);
          }
        }
      }
      input = output;
    }
    return _Scores(input, _scale(_tensor(86)));
  }
}

// Offer a name only for a known everyday category. The editor always
// accepts a different name, including things outside the network's labels.
const _objects = <int, String>{
  331: '兔子',
  332: '兔子',
  333: '兔子',
  334: '仓鼠',
  389: '熊猫',
  399: '算盘',
  402: '手风琴',
  403: '吉他',
  410: '时钟',
  412: '围裙',
  413: '垃圾桶',
  415: '背包',
  418: '气球',
  419: '圆珠笔',
  430: '棒球',
  431: '篮球',
  435: '浴巾',
  442: '玻璃杯',
  447: '文件夹',
  448: '望远镜',
  454: '书架',
  458: '领结',
  464: '水桶',
  471: '蜡烛',
  479: '纸箱',
  482: '磁带',
  487: '大提琴',
  488: '手机',
  495: '风铃',
  505: '咖啡杯',
  506: '咖啡壶',
  508: '密码锁',
  509: '键盘',
  513: '开瓶器',
  519: '头盔',
  527: '书桌',
  528: '台式电脑',
  529: '电话',
  531: '电子钟',
  532: '电子表',
  533: '餐桌',
  542: '鼓',
  544: '哑铃',
  546: '风扇',
  547: '电吉他',
  550: '信封',
  551: '咖啡机',
  552: '粉饼',
  560: '折叠椅',
  564: '钢笔',
  568: '平底锅',
  573: '高脚杯',
  575: '高尔夫球',
  580: '钢琴',
  585: '发夹',
  590: '吹风机',
  591: '平板电脑',
  593: '硬盘',
  594: '口琴',
  605: '沙漏',
  606: '音乐播放器',
  609: '牛仔裤',
  611: '球衣',
  612: '拼图',
  614: '游戏手柄',
  621: '笔记本电脑',
  623: '镜头盖',
  628: '汽车',
  657: '汽车',
  630: '口红',
  632: '乳液',
  633: '音箱',
  636: '指南针',
  648: '量杯',
  651: '麦克风',
  652: '微波炉',
  659: '手套',
  660: '碗',
  665: '显示器',
  672: '自行车',
  674: '鼠标',
  680: '项链',
  682: '笔记本电脑',
  697: '画笔',
  710: '笔盒',
  712: '香水',
  720: '存钱罐',
  722: '枕头',
  723: '乒乓球',
  726: '水壶',
  733: '相机',
  739: '花盆',
  743: '打印机',
  746: '投影仪',
  749: '手提包',
  752: '汽车',
  753: '球拍',
  755: '收音机',
  760: '相机',
  761: '冰箱',
  762: '遥控器',
  768: '橡皮',
  771: '运动鞋',
  775: '凉鞋',
  777: '萨克斯',
  783: '屏幕',
  791: '购物篮',
  806: '足球',
  807: '袜子',
  810: '碗',
  818: '汽车',
  811: '键盘',
  827: '秒表',
  832: '沙发',
  837: '太阳镜',
  838: '太阳镜',
  839: '防晒霜',
  842: '卫衣',
  847: '台灯',
  850: '茶壶',
  851: '玩偶',
  852: '电视',
  853: '网球',
  860: '面包机',
  873: '三脚架',
  879: '键盘',
  880: '雨伞',
  882: '钢琴',
  883: '吸尘器',
  884: '花瓶',
  890: '小提琴',
  891: '排球',
  893: '挂钟',
  894: '钱包',
  899: '水瓶',
  900: '水壶',
  907: '领带',
  910: '炒锅',
  911: '木勺',
  918: '漫画书',
  922: '书',
  924: '盘子',
  929: '冰淇淋',
  934: '汉堡',
  949: '苹果',
  950: '草莓',
  951: '橙子',
  952: '柠檬',
  954: '菠萝',
  955: '香蕉',
  964: '披萨',
  968: '咖啡',
  969: '杯子',
  986: '雏菊',
};
