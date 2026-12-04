import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:jovian_destiny/jovian_destiny.dart';

import '../../../shared/http/json_client.dart';
import '../../account/account.dart';
import '../model/synastry_archive_favorites.dart';
import '../model/synastry_birth_time.dart';
import '../model/synastry_book_art.dart';
import '../model/synastry_relationship.dart';
import '../model/synastry_sample_archive.dart';
import 'synastry_book_photo.dart';

typedef SynastryChartReader =
    Future<Map<String, Object?>> Function(
      BirthProfile profile,
      Future<void> cancel,
    );
typedef SynastryComparisonReader =
    Future<Map<String, Object?>> Function(
      Map<String, Object?> a,
      Map<String, Object?> b,
      Future<void> cancel,
    );
typedef SynastrySummaryReader =
    Future<Map<String, String>> Function(
      Map<String, Object?> request,
      bool Function() isCurrent,
      Future<void> cancel,
    );

final _snapshotId = RegExp(r'^[a-f0-9]{64}$');

enum SynastrySide { a, b }

enum OwnSynastryChartStatus {
  idle,
  loading,
  available,
  noArchive,
  missingSnapshot,
  unknownTime,
  failed,
}

class SynastryPageController extends ChangeNotifier {
  SynastryPageController({
    this.account,
    this.calculate,
    this.compare,
    this.summarize,
    this.sampleHistoryEnabled = false,
  });

  final AccountController? account;
  final SynastryChartReader? calculate;
  final SynastryComparisonReader? compare;
  final SynastrySummaryReader? summarize;
  final bool sampleHistoryEnabled;
  var _work = Completer<void>();
  Completer<void>? _latestRestore;
  var _disposed = false;

  bool allowed = false;
  bool busy = false;
  bool latestRestoreFailed = false;
  bool get restoringLatest => _latestRestore != null;
  String? message;
  Map<String, Object?>? a;
  Map<String, Object?>? b;
  bool aIsOwner = true;
  BirthProfile? _ownerProfile;
  Map<String, Object?>? _ownerChart;
  String _ownerAlias = '';
  int? _ownerUnnamedNumber;
  int _nextUnnamedNumber = 1;
  final _manualProfiles = <SynastrySide, BirthProfile>{};
  final _sampleProfiles = <SynastrySide, BirthProfile>{};
  final _people = {
    for (final side in SynastrySide.values)
      side:
          <
            BirthProfile,
            ({Map<String, Object?> chart, String name, int? unnamedNumber})
          >{},
  };

  BirthProfile? manualProfile(SynastrySide side) => _manualProfiles[side];
  bool isSampleProfile(BirthProfile profile) =>
      _sampleProfiles.containsValue(profile);
  bool get usesSampleProfiles => _manualProfiles.values.any(isSampleProfile);
  bool get usesApproximateBirthTime => _manualProfiles.values.any(
    (profile) => profile.time is SynastryApproximateTime,
  );
  Iterable<BirthProfile> people(SynastrySide side) => _people[side]!.keys;
  String personName(SynastrySide side, BirthProfile profile) =>
      side == SynastrySide.a && identical(profile, _ownerProfile)
      ? _ownerAlias
      : _people[side]![profile]?.name ?? '';

  int? get ownerUnnamedNumber => _ownerUnnamedNumber;
  int? unnamedPersonNumber(SynastrySide side, BirthProfile profile) =>
      _people[side]![profile]?.unnamedNumber;

  String get _accountName =>
      member ? account?.authorizedSession?.displayName.trim() ?? '' : '';
  String get ownerName => _ownerAlias.isNotEmpty ? _ownerAlias : _accountName;

  String _recordName(SynastrySide side) {
    if (side == SynastrySide.a && aIsOwner) return ownerName;
    final profile = manualProfile(side);
    return profile == null ? '' : personName(side, profile);
  }

  OwnSynastryChartStatus ownChartStatus = OwnSynastryChartStatus.idle;
  bool aFromArchive = false;
  Map<String, Object?>? result;
  String? report;
  String? reportPair;
  bool get sharePreviewAvailable =>
      report?.trim().isNotEmpty == true ||
      (result != null && usesSampleProfiles);

  String? get sharePreviewPair =>
      reportPair ??
      (result != null && usesSampleProfiles
          ? SynastryEdition.archivePairForNames(
              _recordName(SynastrySide.a),
              _recordName(SynastrySide.b),
            )
          : null);

  SynastryEdition? reportEdition;
  DateTime? savedAt;
  bool reportFromArchive = false;
  ReportHistoryController? _history;
  String? _historyScope;
  final _sampleArchives = <String, Map<String, SynastrySampleArchive>>{};
  final _removedSamples = <String, Set<String>>{};
  final _favorites = <String, Map<String, ReportEntry?>>{};
  final _recentlySaved = <String, ArchivedReport>{};
  final _archiveRandom = Random();
  String? _recentScope;

  ReportHistoryController? get history {
    final scope = _historyScope;
    return scope != null && _scope(scope) ? _history : null;
  }

  String? get archiveScope {
    if (account?.sessionChanging == true) return null;
    return account?.authorizedSession?.scope ??
        (sampleHistoryEnabled ? 'device:synastry-samples' : null);
  }

  Iterable<SynastrySampleArchive> get sampleArchives =>
      _sampleArchives[archiveScope]?.values ?? const [];

  Iterable<ArchivedReport> get recentArchives =>
      _recentScope == archiveScope ? _recentlySaved.values : const [];

  bool isFavorite(String id) =>
      _favorites[archiveScope]?.containsKey(id) ?? false;

  Iterable<ReportEntry> get favoriteArchives =>
      _favorites[archiveScope]?.values.nonNulls ?? const [];

  Map<String, Object?>? _draft;
  bool get needsSave => _draft != null;

  bool get canCompare {
    final partner = manualProfile(SynastrySide.b);
    return (allowed || (partner != null && isSampleProfile(partner))) &&
        a != null &&
        b != null &&
        compare != null &&
        !busy;
  }

  bool get member => account?.socialMemberId != null;
  bool get hasSession => account?.authorizedSession != null;
  bool get canCalculate => calculate != null && compare != null;
  bool get summaryConfigured => summarize != null;
  bool get canGenerateSummary =>
      summaryConfigured &&
      hasSession &&
      _canShare &&
      allowed &&
      !usesSampleProfiles &&
      !busy;
  bool get needsPermission => hasSession && !_canShare;
  bool get _canShare =>
      account?.agreementState?.permissions['synastry.cloud_interpretation'] ==
      true;

  void _invalidate() {
    _work.complete();
    _work = Completer<void>();
    busy = false;
    _clearResult();
    if (ownChartStatus == OwnSynastryChartStatus.loading) {
      ownChartStatus = aFromArchive
          ? OwnSynastryChartStatus.available
          : OwnSynastryChartStatus.idle;
    }
    message = null;
  }

  void _clearResult() {
    _cancelLatestRestore();
    result = null;
    report = null;
    reportPair = null;
    reportEdition = null;
    savedAt = null;
    reportFromArchive = false;
    _draft = null;
  }

  void confirmConsent(bool confirmed) {
    allowed = confirmed;
    if (!confirmed) {
      _invalidate();
      final people = _people[SynastrySide.b]!;
      final sample = _sampleProfiles[SynastrySide.b];
      final demo = people[sample];
      people.clear();
      if (sample != null && demo != null) {
        people[sample] = demo;
        _manualProfiles[SynastrySide.b] = sample;
      } else {
        _manualProfiles.remove(SynastrySide.b);
      }
      b = demo?.chart;
    }
    notifyListeners();
  }

  void selectPerson(SynastrySide side, BirthProfile profile) {
    final person = _people[side]![profile];
    if ((side == SynastrySide.b && !allowed && !isSampleProfile(profile)) ||
        busy ||
        person == null ||
        identical(profile, _manualProfiles[side])) {
      return;
    }
    _invalidate();
    _manualProfiles[side] = profile;
    _setChart(side, person.chart, isOwner: false);
    notifyListeners();
  }

  void selectOwner() {
    if (aIsOwner || busy) return;
    _invalidate();
    if (_ownerProfile case final profile?) {
      _manualProfiles[SynastrySide.a] = profile;
    } else {
      _manualProfiles.remove(SynastrySide.a);
    }
    _setChart(SynastrySide.a, _ownerChart, isOwner: true);
    aFromArchive = _ownerChart != null && _ownerProfile == null;
    if (aFromArchive) ownChartStatus = OwnSynastryChartStatus.available;
    notifyListeners();
  }

  void _setChart(
    SynastrySide side,
    Map<String, Object?>? chart, {
    required bool isOwner,
  }) {
    if (side == SynastrySide.a) {
      a = chart;
      aIsOwner = isOwner;
      aFromArchive = false;
    } else {
      b = chart;
    }
  }

  @override
  void dispose() {
    _cancelLatestRestore();
    _history?.dispose();
    _work.complete();
    _disposed = true;
    super.dispose();
  }

  bool _current(Completer<void> job) => !_disposed && identical(job, _work);
  bool _scope(String scope) =>
      account?.sessionChanging == false &&
      account?.authorizedSession?.scope == scope;

  Future<void> loadSampleProfiles(
    Future<List<BirthPlace>> Function() loadPlaces,
  ) async {
    final read = calculate;
    if (read == null || busy || _sampleProfiles.isNotEmpty) return;
    final job = _start();
    try {
      final places = await loadPlaces();
      if (!_current(job)) return;
      final profiles = {
        SynastrySide.a: BirthProfile(
          date: const BirthDate(1994, 4, 18),
          time: const BirthTime(hour: 9, minute: 20),
          place: places.firstWhere((place) => place.id == 'CN-330100'),
          gender: BirthGender.female,
        ),
        SynastrySide.b: BirthProfile(
          date: const BirthDate(1992, 9, 12),
          time: const BirthTime(hour: 16, minute: 35),
          place: places.firstWhere((place) => place.id == 'CN-320500'),
          gender: BirthGender.male,
        ),
      };
      final charts = await Future.wait(
        profiles.values.map((profile) => read(profile, job.future)),
      );
      if (!_current(job)) return;
      if (charts.any(_unknownTime))
        throw const FormatException('Incomplete sample chart.');
      _sampleProfiles.addAll(profiles);
      for (final side in SynastrySide.values) {
        final profile = profiles[side]!;
        final chart = charts[side.index];
        _people[side]![profile] = (
          chart: chart,
          name: side == SynastrySide.a ? 'xw211' : 'Ljoslundr',
          unnamedNumber: null,
        );
        _manualProfiles[side] = profile;
        _setChart(side, chart, isOwner: false);
      }
    } catch (_) {
      if (_current(job)) message = '测试资料加载失败，请刷新重试。';
    } finally {
      _finish(job);
    }
  }

  Future<bool> setManual(
    SynastrySide side,
    BirthProfile profile, {
    bool addPerson = false,
    bool? asOwner,
    String name = '',
  }) async {
    final read = calculate;
    if (read == null || busy || (side == SynastrySide.b && !allowed))
      return false;
    final job = _start();
    try {
      final chart = await read(profile, job.future);
      if (!_current(job)) return false;
      if (_unknownTime(chart)) {
        message = '本期合盘需要双方的出生时间，请核对后重新排盘。';
        return false;
      }
      _clearResult();
      final previous = _manualProfiles[side];
      final isOwner =
          side == SynastrySide.a && (asOwner ?? (aIsOwner && !addPerson));
      final alias = name.trim();
      if (isOwner) {
        _ownerProfile = profile;
        _ownerChart = chart;
        _ownerAlias = alias;
        if (alias.isEmpty && _accountName.isEmpty) {
          _ownerUnnamedNumber ??= _nextUnnamedNumber++;
        }
        ownChartStatus = OwnSynastryChartStatus.idle;
      } else {
        final choices = _people[side]!;
        final previousNumber = addPerson
            ? null
            : choices[previous]?.unnamedNumber;
        if (!addPerson && previous != null && !isSampleProfile(previous)) {
          choices.remove(previous);
        }
        choices[profile] = (
          chart: chart,
          name: alias,
          unnamedNumber:
              previousNumber ?? (alias.isEmpty ? _nextUnnamedNumber++ : null),
        );
      }
      _manualProfiles[side] = profile;
      _setChart(side, chart, isOwner: isOwner);
      return true;
    } catch (_) {
      if (_current(job)) message = '排盘失败，请核对出生资料后重试。';
      return false;
    } finally {
      _finish(job);
    }
  }

  void cancelManualCalculation() {
    if (_disposed || !busy) return;
    _work.complete();
    _work = Completer<void>();
    busy = false;
    notifyListeners();
  }

  Future<void> readOwnChart() async {
    final session = account?.authorizedSession;
    if (session == null || !member || busy) return;
    _cancelLatestRestore();
    final previousStatus = aFromArchive
        ? OwnSynastryChartStatus.idle
        : ownChartStatus;
    _unavailableOwnChart(OwnSynastryChartStatus.loading);
    final job = _start();
    try {
      final value = await account!.reports.latestSynastrySnapshot(session.id);
      if (!_current(job) || !_scope(session.scope)) return;
      switch (value) {
        case {
              'status': 'available',
              'snapshot': final Map<String, Object?> chart,
            }
            when _isOwnedChartSnapshot(chart):
          if (_unknownTime(chart)) {
            _unavailableOwnChart(OwnSynastryChartStatus.unknownTime);
          } else {
            _clearResult();
            a = chart;
            aIsOwner = true;
            aFromArchive = true;
            _ownerChart = chart;
            _ownerProfile = null;
            _manualProfiles.remove(SynastrySide.a);
            ownChartStatus = OwnSynastryChartStatus.available;
          }
        case {'status': 'missing_snapshot'}:
          _unavailableOwnChart(OwnSynastryChartStatus.missingSnapshot);
        case {'status': 'no_archive'}:
          _unavailableOwnChart(OwnSynastryChartStatus.noArchive);
        default:
          throw const FormatException('Invalid chart snapshot.');
      }
    } catch (_) {
      if (_current(job) && _scope(session.scope)) {
        _unavailableOwnChart(OwnSynastryChartStatus.failed);
      }
    } finally {
      if (_current(job) && ownChartStatus == OwnSynastryChartStatus.loading) {
        ownChartStatus = previousStatus;
      }
      _finish(job);
    }
  }

  void _unavailableOwnChart(OwnSynastryChartStatus status) {
    ownChartStatus = status;
    if (status != OwnSynastryChartStatus.loading && _ownerProfile == null) {
      _ownerChart = null;
    }
    if (aFromArchive) {
      a = null;
      aFromArchive = false;
      _clearResult();
    }
  }

  Future<void> restoreLatest() async {
    final client = account;
    final session = client?.authorizedSession;
    if (client == null ||
        session == null ||
        _disposed ||
        !_scope(session.scope) ||
        restoringLatest ||
        busy) {
      return;
    }
    latestRestoreFailed = false;
    final restore = _latestRestore = Completer<void>();
    bool isCurrent() =>
        identical(_latestRestore, restore) && _scope(session.scope);

    notifyListeners();
    try {
      final archive = await client.reports.latest(
        session.id,
        ReportKind.synastry,
        cancel: restore.future,
      );
      if (isCurrent() && archive != null) _showSaved(archive);
    } catch (_) {
      if (isCurrent()) latestRestoreFailed = true;
    } finally {
      if (identical(_latestRestore, restore)) {
        _latestRestore = null;
        notifyListeners();
      }
    }
  }

  void _cancelLatestRestore() {
    _latestRestore?.complete();
    _latestRestore = null;
    latestRestoreFailed = false;
  }

  void openHistory() {
    final scope = archiveScope;
    if (!_disposed && scope != null) {
      unawaited(_restoreFavorites(scope));
    }
    if (!_disposed && sampleHistoryEnabled && scope != null) {
      unawaited(_restoreSamples(scope));
    }
    final client = account;
    final session = client?.authorizedSession;
    if (_disposed ||
        client == null ||
        session == null ||
        !_scope(session.scope) ||
        history != null) {
      return;
    }
    _history?.dispose();
    _history = ReportHistoryController(
      client.reports,
      session.id,
      ReportKind.synastry,
      client.initialize,
    );
    _historyScope = session.scope;
    notifyListeners();
  }

  Future<void> _restoreSamples(String scope) async {
    try {
      final samples = await SynastrySampleArchiveStore(scope).read();
      if (_disposed || archiveScope != scope || samples.isEmpty) return;
      final inMemory = _sampleArchives.putIfAbsent(scope, () => {});
      for (final archive in samples) {
        if (_removedSamples[scope]?.contains(archive.entry.id) != true) {
          inMemory.putIfAbsent(archive.entry.id, () => archive);
        }
      }
      notifyListeners();
    } catch (_) {
      // The current session remains available if device storage is unavailable.
    }
  }

  Future<void> _restoreFavorites(String scope) async {
    if (_favorites.containsKey(scope)) return;
    try {
      final entries = await SynastryArchiveFavorites(scope).read();
      if (!_archiveCurrent(scope) || _favorites.containsKey(scope)) return;
      _favorites[scope] = entries;
      notifyListeners();
    } catch (_) {
      // The reports remain available if device storage is unavailable.
    }
  }

  bool _archiveCurrent(String scope) => !_disposed && archiveScope == scope;

  Future<void> setArchiveFavorite(
    String scope,
    ReportEntry entry,
    bool favorite,
  ) async {
    if (!_archiveCurrent(scope)) return;
    final saved = await SynastryArchiveFavorites(scope).update(
      entry,
      favorite: favorite,
      sample: _sampleArchives[scope]?.containsKey(entry.id) == true,
      isCurrent: () => _archiveCurrent(scope),
    );
    if (saved == null || !_archiveCurrent(scope)) return;
    _favorites[scope] = saved;
    notifyListeners();
  }

  Future<void> deleteArchive(String scope, ReportEntry entry) async {
    if (!_archiveCurrent(scope)) return;
    final id = entry.id;
    final samples = _sampleArchives[scope];
    if (samples?.containsKey(id) == true) {
      await SynastrySampleArchiveStore(
        scope,
      ).remove(id, () => _archiveCurrent(scope));
      if (!_archiveCurrent(scope)) return;
      samples!.remove(id);
      _removedSamples.putIfAbsent(scope, () => {}).add(id);
    } else {
      final remote = history;
      if (remote == null || remote.locked) {
        throw StateError('History unavailable.');
      }
      await remote.deleteSynastry(id);
      if (!_archiveCurrent(scope)) return;
      if (_recentScope == scope) _recentlySaved.remove(id);
    }
    _favorites[scope]?.remove(id);
    notifyListeners();
    unawaited(
      setArchiveFavorite(scope, entry, false).catchError((Object _) {}),
    );
    final artwork = SynastryBookArtStore(scope);
    for (final part in SynastryBookArt.values) {
      unawaited(
        artwork
            .save(id, part, null, isCurrent: () => _archiveCurrent(scope))
            .onError((_, _) => false),
      );
    }
  }

  Future<void> compareCharts({SynastryEdition? edition}) async {
    if (!canCompare) return;
    final scope = archiveScope;
    _invalidate();
    final job = _start();
    try {
      final calculated = await compare!(
        {'mode': aFromArchive ? 'account_owner' : 'manual_subject', 'chart': a},
        {'mode': 'manual_subject', 'chart': b},
        job.future,
      );
      if (_current(job)) {
        result = calculated;
        if (sampleHistoryEnabled &&
            scope != null &&
            archiveScope == scope &&
            usesSampleProfiles) {
          _archiveSample(scope, calculated, edition ?? SynastryEdition.family);
        }
      }
    } catch (_) {
      if (_current(job)) message = '盘面比较失败，请核对双方资料。';
    } finally {
      _finish(job);
    }
  }

  void _archiveSample(
    String scope,
    Map<String, Object?> calculated,
    SynastryEdition edition,
  ) {
    final comparison = calculated['comparison'];
    final sections = comparison is Map ? comparison['sections'] : null;
    if (sections is! List) return;
    bool isSample(SynastrySide side) {
      final profile = manualProfile(side);
      return profile != null && isSampleProfile(profile);
    }

    final now = DateTime.now().toUtc();
    final id =
        'sample-${now.microsecondsSinceEpoch}-${_archiveRandom.nextInt(1 << 30)}';
    final archive = SynastrySampleArchive(
      ReportEntry(
        id,
        edition.archiveTitleForPair(
          _recordName(SynastrySide.a),
          _recordName(SynastrySide.b),
        ),
        now,
        now,
      ),
      {
        'comparison': {
          'sections': [
            for (final section in sections)
              if (section case {
                'system': final String system,
                'coverage': final String coverage,
                'evidence': final List evidence,
              })
                {
                  'system': system,
                  'coverage': coverage,
                  if (section['limitation'] case final String detail)
                    'limitation': detail,
                  'evidence': [
                    for (final fact in evidence)
                      if (fact case {'observation': final String text})
                        {'observation': text},
                  ],
                },
          ],
        },
      },
      firstSample: isSample(SynastrySide.a),
      secondSample: isSample(SynastrySide.b),
    );
    _sampleArchives.putIfAbsent(scope, () => {})[id] = archive;
    if (!archive.firstSample && aIsOwner && _scope(scope)) {
      unawaited(
        _rememberArchiveOwner(scope, id, () => !_disposed && _scope(scope)),
      );
    }
    unawaited(
      SynastrySampleArchiveStore(scope)
          .add(archive, () => !_disposed && archiveScope == scope)
          .catchError((Object _) {}),
    );
  }

  String? get _comparisonContext {
    final from = a?['calculatedAt'];
    final to = b?['calculatedAt'];
    if (from is! String ||
        to is! String ||
        DateTime.tryParse(from) == null ||
        DateTime.tryParse(to) == null) {
      return null;
    }
    return jsonEncode([from, to]);
  }

  Future<void> restoreComparedReport() async {
    final client = account;
    final session = client?.authorizedSession;
    final context = _comparisonContext;
    if (client == null ||
        session == null ||
        !_scope(session.scope) ||
        busy ||
        !allowed ||
        usesSampleProfiles ||
        result == null) {
      return;
    }
    if (context == null) {
      message = '暂时无法确认双方盘面版本，请重新排盘。';
      notifyListeners();
      return;
    }
    final job = _start();
    bool isCurrent() => _current(job) && _scope(session.scope);
    try {
      final saved = await client.reports.latest(
        session.id,
        ReportKind.synastry,
        contextKey: context,
      );
      if (!isCurrent()) return;
      if (saved == null) {
        message = '这组盘面还没有已存解读。';
        return;
      }
      _showSaved(saved);
    } catch (_) {
      if (isCurrent()) message = '暂时无法读取已存合盘，请重试。';
    } finally {
      _finish(job);
    }
  }

  Future<void> generateSummary({SynastryEdition? edition}) async {
    final client = account;
    final scope = client?.authorizedSession;
    final request = result?['summaryRequest'];
    if (busy ||
        !allowed ||
        usesSampleProfiles ||
        request is! Map<String, Object?> ||
        summarize == null)
      return;
    if (client == null || scope == null || !_scope(scope.scope)) {
      message = '请先登录或进入游客体验，再生成在线解读。';
      notifyListeners();
      return;
    }
    if (!_canShare) {
      message = '请在个人中心开启合盘在线解读授权。';
      notifyListeners();
      return;
    }
    final context = _comparisonContext;
    if (context == null) {
      message = '暂时无法确认双方盘面版本，请重新排盘。';
      notifyListeners();
      return;
    }
    final job = _start();
    final stopped = Completer<void>();
    bool isCurrent() =>
        !stopped.isCompleted &&
        _current(job) &&
        _scope(scope.scope) &&
        allowed &&
        _canShare;
    void stopIfStale() {
      if (!isCurrent() && !stopped.isCompleted) stopped.complete();
    }

    client.addListener(stopIfStale);
    try {
      final saved = await client.reports.latest(
        scope.id,
        ReportKind.synastry,
        contextKey: context,
      );
      if (!isCurrent()) return;
      if (saved != null) {
        _showSaved(saved);
        return;
      }
      final values = await summarize!(
        request,
        isCurrent,
        Future.any([job.future, stopped.future]),
      );
      if (!isCurrent()) return;
      final sections = [
        for (final relationship in SynastryRelationship.values)
          if (values[relationship.name] case final body? when body.isNotEmpty)
            {
              'id': relationship.name,
              'title': relationship.label,
              'body': body,
            },
      ];
      if (sections.isEmpty) throw const FormatException('Missing report.');
      report = sections
          .map((row) => "## ${row['title']}\n\n${row['body']}")
          .join('\n\n');
      final aName = _recordName(SynastrySide.a);
      final bName = _recordName(SynastrySide.b);
      reportPair = SynastryEdition.archivePairForNames(aName, bName);
      reportEdition = edition;
      reportFromArchive = false;
      if (sections.length != SynastryRelationship.values.length) {
        message = '在线解读尚未包含全部四种关系，暂时无法存档。';
        return;
      }
      _draft = {
        'version': 1,
        'kind': 'synastry',
        'title': edition?.archiveTitleForPair(aName, bName) ?? '双人合盘 · 四种关系',
        'contextKey': context,
        'calculatedAt': DateTime.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch,
          isUtc: true,
        ).toIso8601String(),
        'context': <String, Object?>{},
        'sections': sections,
      };
      await _save(scope.id, isCurrent);
    } on JsonRequestError catch (error) {
      if (isCurrent()) {
        message = switch (error.status) {
          401 => '当前会话已失效，请重新登录或进入游客体验。',
          428 => '请在个人中心开启合盘在线解读授权。',
          _ => '合盘解读请求失败，请重试。',
        };
      }
    } catch (_) {
      if (isCurrent()) message = '合盘解读请求失败，请重试。';
    } finally {
      client.removeListener(stopIfStale);
      _finish(job);
    }
  }

  Future<void> retrySave() async {
    final scope = account?.authorizedSession;
    if (_draft == null ||
        scope == null ||
        !_scope(scope.scope) ||
        busy ||
        !allowed)
      return;
    final job = _start();
    try {
      await _save(
        scope.id,
        () => _current(job) && _scope(scope.scope) && allowed,
      );
    } finally {
      _finish(job);
    }
  }

  Future<void> _save(String owner, bool Function() current) async {
    final draft = _draft!;
    try {
      final receipt = await account!.reports.save(
        owner,
        ReportKind.synastry,
        draft,
      );
      if (current()) {
        _draft = null;
        savedAt = receipt.savedAt;
        final scope = account?.authorizedSession?.scope;
        if (report case final body? when scope != null) {
          if (_recentScope != scope) _recentlySaved.clear();
          _recentScope = scope;
          _recentlySaved[receipt.id] = ArchivedReport(receipt, body);
        }
        if (aIsOwner && scope != null) {
          unawaited(_rememberArchiveOwner(scope, receipt.id, current));
        }
        if (history case final currentHistory? when current()) {
          unawaited(currentHistory.refresh());
        }
      }
    } catch (_) {
      if (current()) message = '解读已生成，暂时无法存档。';
    }
  }

  Future<void> _rememberArchiveOwner(
    String scope,
    String reportId,
    bool Function() current,
  ) async {
    try {
      final photo = await const ProfileAvatarStore().read(scope);
      if (photo == null || !current()) return;
      await SynastryBookArtStore(scope).save(
        reportId,
        SynastryBookArt.first,
        await thumbnailSynastryBookPhoto(photo),
        isCurrent: current,
        useExisting: true,
      );
    } catch (_) {
      // Device photos are optional even after the report has been saved.
    }
  }

  void _showSaved(ArchivedReport archive) {
    report = archive.body;
    reportEdition = SynastryEdition.fromArchiveTitle(archive.entry.title);
    reportPair = reportEdition?.pairFromArchiveTitle(archive.entry.title);
    savedAt = archive.entry.savedAt;
    reportFromArchive = true;
    _draft = null;
  }

  Completer<void> _start() {
    busy = true;
    message = null;
    notifyListeners();
    return _work;
  }

  void _finish(Completer<void> job) {
    if (!_current(job)) return;
    busy = false;
    notifyListeners();
  }

  bool _isOwnedChartSnapshot(Map<String, Object?> chart) => switch (chart) {
    {
      'schemaVersion': 1,
      'archiveId': final String archiveId,
      'snapshotId': final String snapshotId,
      'calculatedAt': final String calculatedAt,
      'timeKnown': bool _,
      'bazi': Map _,
      'ziwei': Map _,
      'western': Map _,
    } =>
      archiveId == snapshotId &&
          _snapshotId.hasMatch(snapshotId) &&
          DateTime.tryParse(calculatedAt) != null,
    _ => false,
  };

  bool _unknownTime(Map<String, Object?> chart) =>
      chart['timeKnown'] == false ||
      [
        chart['bazi'],
        chart['western'],
      ].whereType<Map>().any((method) => method['status'] == 'partial') ||
      [chart['bazi'], chart['ziwei'], chart['western']].whereType<Map>().any(
        (method) =>
            method['status'] == 'unavailable' &&
            method['reason'] == 'ambiguous_time',
      );
}
