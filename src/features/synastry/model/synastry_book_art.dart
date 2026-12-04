import 'dart:typed_data';

import '../../account/profile/model/avatar_storage_stub.dart'
    if (dart.library.io) '../../account/profile/model/avatar_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/avatar_storage_web.dart';
import '../../account/profile/model/profile_device_scope.dart';

enum SynastryBookArt { cover, first, second }

class SynastryBookArtStore {
  const SynastryBookArtStore(this.scope);

  final String scope;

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

Future<void> clearMemberSynastryBookArt(String owner) =>
    clearAvatarDevicePrefix(_prefix('member:$owner'));
