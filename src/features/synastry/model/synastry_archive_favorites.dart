import 'dart:convert';

import '../../account/history/model/report_history.dart';
import '../../account/profile/model/profile_details_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/profile_details_storage_web.dart';
import '../../account/profile/model/profile_device_scope.dart';

class SynastryArchiveFavorites {
  const SynastryArchiveFavorites(this.scope);

  final String scope;

  Future<Map<String, ReportEntry?>> read() async {
    final raw = await readProfileDetailsDevice(_key(scope));
    if (raw == null) return {};
    try {
      final value = jsonDecode(raw);
      if (value is! Map<String, Object?>) return {};
      return {
        for (final item in value.entries)
          item.key: item.value == null
              ? null
              : ReportEntry.fromJson(item.value, ReportKind.synastry),
      };
    } on FormatException {
      return {};
    }
  }

  Future<Map<String, ReportEntry?>?> update(
    ReportEntry entry, {
    required bool favorite,
    required bool sample,
    required bool Function() isCurrent,
  }) async {
    Map<String, ReportEntry?>? saved;
    await serializeProfileDeviceWrite(_key(scope), (key) async {
      if (!isCurrent()) return;
      final entries = await read();
      if (!isCurrent()) return;
      if (favorite) {
        entries[entry.id] = sample ? null : entry;
      } else {
        entries.remove(entry.id);
      }
      await writeProfileDetailsDevice(
        key,
        entries.isEmpty
            ? null
            : jsonEncode({
                for (final item in entries.entries)
                  item.key: switch (item.value) {
                    final record? => {
                      'id': record.id,
                      'kind': ReportKind.synastry.name,
                      'title': record.title,
                      'calculatedAt': record.calculatedAt.toIso8601String(),
                      'savedAt': record.savedAt.millisecondsSinceEpoch,
                    },
                    null => null,
                  },
              }),
      );
      saved = entries;
    });
    return saved;
  }
}

String _key(String scope) => profileDeviceKey(scope, 'synastry-favorites');

Future<void> clearMemberSynastryFavorites(String owner) =>
    serializeProfileDeviceWrite(
      _key('member:$owner'),
      (key) => writeProfileDetailsDevice(key, null),
    );
