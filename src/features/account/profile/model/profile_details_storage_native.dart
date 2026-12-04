import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'legacy_android_profile.dart';

const _storage = FlutterSecureStorage();

bool _hasLegacyDetails(String key) =>
    key.startsWith('jovian.profile-details.v1.');

Future<String?> readProfileDetailsDevice(String key) async =>
    await _storage.read(key: key) ??
    (_hasLegacyDetails(key) ? await readLegacyAndroidProfile(key) : null);

Future<void> writeProfileDetailsDevice(String key, String? value) async {
  if (value == null) {
    if (_hasLegacyDetails(key)) await clearLegacyAndroidProfile(key);
    await _storage.delete(key: key);
  } else {
    await _storage.write(key: key, value: value);
  }
}
