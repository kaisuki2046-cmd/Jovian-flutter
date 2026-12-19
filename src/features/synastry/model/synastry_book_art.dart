import 'dart:convert';
import 'dart:typed_data';

import '../../account/profile/model/avatar_storage_stub.dart'
    if (dart.library.io) '../../account/profile/model/avatar_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/avatar_storage_web.dart';
import '../../account/profile/model/profile_device_scope.dart';
import '../../account/profile/model/profile_details_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/profile_details_storage_web.dart';

enum SynastryBookArt { cover, first, second }

class SynastryBookArtStore {
  const SynastryBookArtStore(this.scope);

  final String scope;

  String get _stylesKey => profileDeviceKey(scope, 'synastry-styles');

  Future<Map<String, dynamic>> _styles() async {
    final raw = await readProfileDetailsDevice(_stylesKey);
    if (raw == null) return {};
    try {
      final data = jsonDecode(raw);
      if (data is Map<String, dynamic>) return data;
    } on FormatException {
      // Ignore a damaged local preference.
    }
    return {};
  }

  Future<String?> style(String id) async => (await _styles())[id] as String?;

  Future<void> setStyle(String id, String? value, bool Function() current) =>
      serializeProfileDeviceWrite(_stylesKey, (key) async {
        final styles = await _styles();
        if (!current() || styles[id] == value) return;
        if (value == null) {
          styles.remove(id);
        } else {
          styles[id] = value;
        }
        await writeProfileDetailsDevice(
          key,
          styles.isEmpty ? null : jsonEncode(styles),
        );
      });

  String _key(String id, SynastryBookArt part) =>
      '${_prefix(scope)}$id.${part.name}';

  Future<Uint8List?> read(String id, SynastryBookArt part) =>
      readAvatarDevice(_key(id, part));

  Future<bool> save(
    String id,
    SynastryBookArt part,
    Uint8List? photo, {
    required bool Function() isCurrent,
    bool useExisting = false,
  }) async {
    var saved = false;
    await serializeProfileDeviceWrite(_key(id, part), (key) async {
      if (useExisting && await readAvatarDevice(key) != null) return;
      if (!isCurrent()) return;
      await writeAvatarDevice(key, photo, mimeType: 'image/jpeg');
      saved = isCurrent();
    });
    return saved;
  }
}

String _prefix(String scope) => '${profileDeviceKey(scope, 'synastry-book')}.';

Future<void> clearMemberSynastryBookArt(String owner) async {
  final scope = 'member:$owner';
  await Future.wait([
    clearAvatarDevicePrefix(_prefix(scope)),
    serializeProfileDeviceWrite(
      SynastryBookArtStore(scope)._stylesKey,
      (key) => writeProfileDetailsDevice(key, null),
    ),
  ]);
}
