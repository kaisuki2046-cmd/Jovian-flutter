import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'legacy_android_profile.dart';

bool _hasLegacyAvatar(String key) => key.startsWith('jovian.avatar.v1.');

Future<File> _avatarFile(String key) async {
  final support = await getApplicationSupportDirectory();
  final slash = Platform.pathSeparator;
  return File('${support.path}${slash}jovian-profile$slash$key.png');
}

Future<Uint8List?> readAvatarDevice(String key) async {
  final file = await _avatarFile(key);
  try {
    if (await file.length() > 512 * 1024) return null;
    return await file.readAsBytes();
  } on PathNotFoundException {
    if (!_hasLegacyAvatar(key)) return null;
    final name = await readLegacyAndroidProfile(key);
    if (name == null) return null;
    final directory = file.parent.parent;
    final slash = Platform.pathSeparator;
    final legacy = File('${directory.path}${slash}jovian-avatars$slash$name');
    try {
      if (await legacy.length() > 12 * 1024 * 1024) return null;
      return await legacy.readAsBytes();
    } on PathNotFoundException {
      return null;
    }
  }
}

Future<void> writeAvatarDevice(
  String key,
  Uint8List? bytes, {
  String mimeType = 'image/png',
}) async {
  final file = await _avatarFile(key);
  final temporary = File('${file.path}.new');
  if (bytes == null) {
    if (_hasLegacyAvatar(key)) await clearLegacyAndroidProfile(key);
    await _delete(file);
    await _delete(temporary);
    return;
  }
  await file.parent.create(recursive: true);
  try {
    await temporary.writeAsBytes(bytes, flush: true);
    await temporary.rename(file.path);
  } finally {
    await _delete(temporary);
  }
}

Future<void> clearAvatarDevicePrefix(String prefix) async {
  final directory = (await _avatarFile(prefix)).parent;
  if (!await directory.exists()) return;
  await for (final file in directory.list(followLinks: false)) {
    if (file is File && file.uri.pathSegments.last.startsWith(prefix)) {
      await _delete(file);
    }
  }
}

Future<void> _delete(File file) async {
  try {
    await file.delete();
  } on PathNotFoundException {
    // Repeated cleanup is safe even when the avatar directory is absent.
  }
}
