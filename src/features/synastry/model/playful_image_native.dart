import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<Directory> _folder(String key) async {
  final root = await getApplicationSupportDirectory();
  return Directory('${root.path}/playful/$key');
}

Future<File> _file(String key, String id) async =>
    File('${(await _folder(key)).path}/$id.png');

Future<void> storeDrawing(String key, String id, Uint8List png) async {
  final file = await _file(key, id);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(png, flush: true);
}

Future<Uint8List> loadDrawing(String key, String id) async =>
    (await _file(key, id)).readAsBytes();

Future<void> deleteDrawing(String key, String id) async {
  final file = await _file(key, id);
  if (await file.exists()) await file.delete();
}

Future<void> clearDrawings(String key) async {
  final folder = await _folder(key);
  if (await folder.exists()) await folder.delete(recursive: true);
}
