import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' show XFile;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

/// The web XFile adapter starts a local download. Native previews use the
/// application's own document directory, without external storage permission.
Future<String> savePlayfulImage(Uint8List bytes, String title) async {
  final name = '$title.png';
  final image = XFile.fromData(bytes, mimeType: 'image/png', name: name);
  if (kIsWeb) {
    await image.saveTo(name);
    return '已开始下载 $name';
  }
  final dir = await getApplicationDocumentsDirectory();
  final path =
      dir.path +
      '/' +
      title +
      '-' +
      DateTime.now().millisecondsSinceEpoch.toString() +
      '.png';
  await image.saveTo(path);
  return '已保存到 $path';
}
