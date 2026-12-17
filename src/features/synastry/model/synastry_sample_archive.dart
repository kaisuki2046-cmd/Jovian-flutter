import 'dart:convert';

import 'playful_archive.dart';

import '../../account/history/model/report_history.dart';
import '../../account/profile/model/profile_details_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/profile_details_storage_web.dart';
import '../../account/profile/model/profile_device_scope.dart';

const synastrySamplePortraitA = 'src/features/synastry/assets/sample-a-sky.jpg';
const synastrySamplePortraitB = 'src/features/synastry/assets/sample-b-dog.jpg';

class SynastrySampleArchive {
  const SynastrySampleArchive(
    this.entry,
    this.comparison, {
    required this.firstSample,
    required this.secondSample,
  });

  final ReportEntry entry;
  final Map<String, Object?> comparison;
  final bool firstSample;
  final bool secondSample;

  Map<String, Object?> toJson() => {
    'id': entry.id,
    'title': entry.title,
    'savedAt': entry.savedAt.millisecondsSinceEpoch,
    'comparison': comparison,
    'firstSample': firstSample,
    'secondSample': secondSample,
  };

  static SynastrySampleArchive? _parse(Object? json) {
    if (json
        case {
          'id': final String id,
          'title': final String title,
          'savedAt': final int timestamp,
          'comparison': final Map<String, Object?> comparison,
          'firstSample': final bool first,
          'secondSample': final bool second,
        }
        when _sampleId.hasMatch(id) &&
            title.isNotEmpty &&
            timestamp >= 0 &&
            timestamp <= 8640000000000000 &&
            (first || second)) {
      final savedAt = DateTime.fromMillisecondsSinceEpoch(
        timestamp,
        isUtc: true,
      );
      return SynastrySampleArchive(
        ReportEntry(id, title, savedAt, savedAt),
        comparison,
        firstSample: first,
        secondSample: second,
      );
    }
    return null;
  }
}

final _sampleId = RegExp(r'^sample-[0-9]+-[0-9]+$');

class SynastrySampleArchiveStore {
  const SynastrySampleArchiveStore(this.scope);

  final String scope;

  Future<List<SynastrySampleArchive>> read() async {
    final raw = await readProfileDetailsDevice(_key(scope));
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.map(SynastrySampleArchive._parse).nonNulls.toList();
    } on FormatException {
      return const [];
    }
  }

  Future<void> add(SynastrySampleArchive report, bool Function() isCurrent) =>
      serializeProfileDeviceWrite(_key(scope), (key) async {
        if (!isCurrent()) return;
        final existing = await read();
        if (!isCurrent()) return;
        await writeProfileDetailsDevice(
          key,
          jsonEncode([
            report.toJson(),
            for (final entry in existing)
              if (entry.entry.id != report.entry.id) entry.toJson(),
          ]),
        );
      });

  Future<void> remove(String id, bool Function() isCurrent) =>
      serializeProfileDeviceWrite(_key(scope), (key) async {
        if (!isCurrent()) return;
        final existing = await read();
        if (!isCurrent()) return;
        await writeProfileDetailsDevice(
          key,
          jsonEncode([
            for (final entry in existing)
              if (entry.entry.id != id) entry.toJson(),
          ]),
        );
      });
}

String _key(String scope) => profileDeviceKey(scope, 'synastry-samples');

Future<void> clearMemberSynastrySamples(String owner) async {
  final scope = 'member:$owner';
  await Future.wait([
    clearPlayfulArchive(scope),
    for (final key in [
      _key(scope),
      // Erase metadata left by versions that stored favorites on this device.
      profileDeviceKey(scope, 'synastry-favorites'),
    ])
      serializeProfileDeviceWrite(
        key,
        (key) => writeProfileDetailsDevice(key, null),
      ),
  ]);
}
