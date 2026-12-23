import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../account/profile/model/profile_details_storage_native.dart'
    if (dart.library.js_interop) '../../account/profile/model/profile_details_storage_web.dart';
import '../../account/profile/model/profile_device_scope.dart';
import 'local_art.dart';
import 'local_report.dart';
import 'playful_badge.dart';
import 'playful_rarity.dart';
import 'playful_image_native.dart'
    if (dart.library.js_interop) 'playful_image_web.dart';
import 'playful_sample.dart';
import 'synastry_object.dart';

class PlayfulEntry {
  PlayfulEntry._(
    this.id,
    this.created,
    this.person,
    this.name,
    this.title,
    this.score,
    this.quip,
    this.sample,
    this.seed,
    this.wide,
    this.segmented,
    this.meterSeed,
    this.rarity,
    this.hasStory,
  );

  final String id, person, name, title;
  final DateTime created;
  final int? score, sample, seed;
  final String? quip;
  final bool wide, segmented;
  final int? meterSeed;
  final PlayfulRarity? rarity;
  // In new reports the existing title also identifies the chosen story.
  final bool hasStory;
  String? _role;
  StaffDesign? _design;

  // Old records had a mint sleeve and a stamp determined by the selected job.
  StaffDesign get staffDesign {
    if (_design != null) return _design!;
    final label = staffRole?.stamp;
    return (
      palette: StaffPalette.mint,
      stamp: StaffStamp.values.firstWhere(
        (s) => s.label == label,
        orElse: () => StaffStamp.duty,
      ),
    );
  }

  StaffIssue? get issuedBadge =>
      _role == null ? null : (role: _role!, design: staffDesign);

  // Use the same short number on the issued card and its archive preview.
  String get staffNumber {
    final suffix = id.split('-').last.padLeft(4, '0');
    return suffix.substring(suffix.length - 4);
  }

  PlayfulReply? get staffRole => seed == null
      ? null
      : localStaffRole(
          name,
          seed!,
          _role,
          storyTitle: hasStory ? title : null,
          meterSeed: meterSeed,
        );

  factory PlayfulEntry.create(
    String person, {
    PlayfulSample? report,
    int? sample,
    SynastryTarget? manual,
    int? score,
  }) {
    final now = DateTime.now();
    final art = report?.drawing;
    return PlayfulEntry._(
      '${now.microsecondsSinceEpoch}-${Random().nextInt(1 << 30)}',
      now,
      person,
      report?.partner ?? manual!.name,
      report?.title ?? manual?.illustration?.title ?? '默契搭子',
      score,
      manual?.illustration?.quip,
      sample,
      art?.seed,
      art?.wide ?? false,
      art?.segmented ?? false,
      report?.meterSeed,
      art?.rarity,
      art != null,
    ).._design = drawStaffDesign();
  }

  PlayfulSample fullReport(Uint8List? png) => sample != null
      ? playfulSamples[sample!]
      : localReport(
          name,
          LocalDoodle(
            color: png!,
            suggestion: null,
            seed: seed!,
            wide: wide,
            segmented: segmented,
            rarity: rarity,
          ),
          meterSeed: meterSeed,
          storyTitle: hasStory ? title : null,
          legacyStory: !hasStory,
          legacyMeters: meterSeed == null,
        );

  Map<String, Object?> toJson() => {
    'id': id,
    'created': created.millisecondsSinceEpoch,
    'person': person,
    'name': name,
    'title': title,
    'score': score,
    'quip': quip,
    'sample': sample,
    'seed': seed,
    'wide': wide,
    'segmented': segmented,
    if (hasStory) 'story': true,
    if (meterSeed != null) 'meterSeed': meterSeed,
    if (rarity != null) 'rarity': rarity!.name,
    if (_role != null) 'role': _role,
    if (_design case final design?) ...{
      'badgePalette': design.palette.name,
      'badgeStamp': design.stamp.name,
    },
  };

  static PlayfulEntry? parse(dynamic data) {
    try {
      final entry = PlayfulEntry._(
        data['id'],
        DateTime.fromMillisecondsSinceEpoch(data['created']),
        data['person'],
        data['name'],
        data['title'],
        data['score'],
        data['quip'],
        data['sample'],
        data['seed'],
        data['wide'],
        data['segmented'],
        data['meterSeed'] as int?,
        PlayfulRarity.values
            .where((rank) => rank.name == data['rarity'])
            .firstOrNull,
        data['story'] == true,
      );
      if (data['role'] is String) entry._role = data['role'];
      final palette = StaffPalette.values
          .where((p) => p.name == data['badgePalette'])
          .firstOrNull;
      final stamp = StaffStamp.values
          .where((s) => s.name == data['badgeStamp'])
          .firstOrNull;
      if (palette != null && stamp != null) {
        entry._design = (palette: palette, stamp: stamp);
      }
      if (!RegExp(r'^[0-9]+-[0-9]+$').hasMatch(entry.id)) return null;
      if (entry.sample != null &&
          (entry.sample! < 0 || entry.sample! >= playfulSamples.length))
        return null;
      if (entry.score == null && entry.sample == null && entry.seed == null)
        return null;
      return entry;
    } catch (_) {
      return null;
    }
  }
}

String _key(String scope) => profileDeviceKey(scope, 'synastry-playful');

class PlayfulArchive {
  PlayfulArchive(this.scope);
  final String scope;
  String get _index => _key(scope);
  final _pending = <String, (PlayfulEntry, Uint8List?)>{};
  bool temporary(String id) => _pending.containsKey(id);

  Future<List<PlayfulEntry>> _stored() async {
    final raw = await readProfileDetailsDevice(_index);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map(PlayfulEntry.parse).nonNulls.toList();
  }

  Future<List<PlayfulEntry>> read() async {
    List<PlayfulEntry> saved;
    try {
      saved = await _stored();
    } catch (_) {
      if (_pending.isEmpty) rethrow;
      saved = [];
    }
    final byId = {
      for (final e in saved) e.id: e,
      for (final (e, _) in _pending.values) e.id: e,
    };
    return byId.values.toList()..sort((a, b) => b.created.compareTo(a.created));
  }

  Future<Uint8List> image(String id) async =>
      _pending[id]?.$2 ?? await loadDrawing(_index, id);

  Future<void> add(PlayfulEntry entry, Uint8List? png) async {
    _pending[entry.id] = (entry, png);
    try {
      await serializeProfileDeviceWrite(_index, (key) async {
        final before = await _stored();
        if (png != null) await storeDrawing(key, entry.id, png);
        try {
          await writeProfileDetailsDevice(key, jsonEncode([entry, ...before]));
        } catch (_) {
          if (png != null) await deleteDrawing(key, entry.id);
          rethrow;
        }
        _pending.remove(entry.id);
      });
    } catch (_) {
      // A full disk must not discard a report while the page is still open.
    }
  }

  Future<void> issueBadge(String id, StaffIssue issue) =>
      serializeProfileDeviceWrite(_index, (key) async {
        final pending = _pending[id];
        final entries = pending == null ? await _stored() : null;
        final entry =
            pending?.$1 ?? entries!.where((e) => e.id == id).firstOrNull;
        if (entry == null || entry.issuedBadge == issue) return;
        entry._role = issue.role;
        entry._design = issue.design;
        if (entries != null) {
          await writeProfileDetailsDevice(key, jsonEncode(entries));
        }
      });

  Future<void> remove(String id) =>
      serializeProfileDeviceWrite(_index, (key) async {
        if (_pending.remove(id) != null) return;
        final entries = await _stored();
        final hasDrawing = entries.any((e) => e.id == id && e.seed != null);
        entries.removeWhere((e) => e.id == id);
        await writeProfileDetailsDevice(key, jsonEncode(entries));
        if (hasDrawing) await deleteDrawing(key, id);
      });
}

Future<void> clearPlayfulArchive(String scope) =>
    serializeProfileDeviceWrite(_key(scope), (key) async {
      await writeProfileDetailsDevice(key, null);
      await clearDrawings(key);
    });
