import 'dart:async';
import 'dart:math';

import 'package:jovian_divination_model/iching.dart' show Hexagram;
import 'package:jovian_divination_model/pro_report.dart';

import 'guide_ritual.dart';
import 'guide_transcript.dart';
import 'meihua.dart';
import 'tarot.dart';

typedef ReadingConfirmation = ({
  String focus,
  String clarification,
  String? proof,
  bool chatOnly,
});
typedef OpenedReading = ({String token, OnlineReading reading});
typedef ReadingFollowUp = ({
  String question,
  String answer,
  String? explanation,
  List<String> nextSteps,
  List<String> evidenceIds,
});
typedef ReadingEvidence = ({
  String id,
  String label,
  String plain,
  String source,
  int? catalogVersion,
});

enum LegacyGuideMethod { combined, tarot, liuyao, meihua }

typedef LegacyLiuYaoChart = ({
  Hexagram primary,
  Hexagram changed,
  List<int> moving,
  String? interpretation,
});

typedef LegacyGuideArchive = ({
  String id,
  DateTime updatedAt,
  String question,
  String focus,
  LegacyGuideMethod method,
  ReadingFollowUp? report,
  String? reportSource,
  List<ReadingFollowUp> followUps,
  List<ReadingEvidence> evidence,
  TarotDraw? tarot,
  LegacyLiuYaoChart? liuyao,
  MeihuaReading? meihua,
});

enum LegacyGuideMessageKind { user, assistant, preview, question, reading }

typedef LegacyGuideMessage = ({
  int id,
  LegacyGuideMessageKind kind,
  DateTime? sentAt,
  String text,
  String? focus,
  String? error,
  List<String> attachmentNames,
  GuideHistoryEntry? reading,
  LegacyGuideArchive? archive,
});

typedef LegacyGuideConversation = ({
  String id,
  String title,
  DateTime updatedAt,
  List<LegacyGuideMessage> messages,
});

abstract interface class LegacyGuideArchiveStore {
  Future<List<LegacyGuideConversation>> readLegacyConversations();
}

abstract interface class LegacyGuideRecoveryStore
    implements GuideRecoveryStore {
  Future<GuideRecovery?> readLegacyRecovery(String chatId, int messageId);
}

class OnlineReading {
  const OnlineReading(
    this.snapshot, {
    this.report,
    this.followUps = const [],
    this.evidence = const [],
  });
  final GuideRitualSnapshot snapshot;
  final ProReport? report;
  final List<ReadingFollowUp> followUps;
  final List<ReadingEvidence> evidence;

  factory OnlineReading.fromJson(Map<String, Object?> value) {
    final snapshot = parseGuideSnapshot(value);
    final rawReport = value['proReport'];
    final rawFollowUps = value['followUps'] as List;
    final rawEvidence = value['evidence'];
    if (snapshot.stage != GuideStage.reading &&
        (rawReport != null || rawFollowUps.isNotEmpty)) {
      throw const FormatException('Report before reading stage.');
    }
    return OnlineReading(
      snapshot,
      report: rawReport == null ? null : parseSavedProReport(rawReport),
      followUps: List.unmodifiable(
        rawFollowUps.map((item) {
          final entry = item as Map;
          final report = entry['report'] as Map;
          return (
            question: entry['question'] as String,
            answer: report['answer'] as String,
            explanation: switch (report['explanation']) {
              final String text when text.trim().isNotEmpty => text,
              _ => null,
            },
            nextSteps: List<String>.unmodifiable(
              (report['nextSteps'] as List).cast<String>(),
            ),
            evidenceIds: switch (report['evidenceIds']) {
              final List ids => List<String>.unmodifiable(
                ids.whereType<String>(),
              ),
              _ => const <String>[],
            },
          );
        }),
      ),
      evidence: rawEvidence is List
          ? List.unmodifiable([
              for (final item in rawEvidence)
                if (item case {
                  'id': final String id,
                  'label': final String label,
                  'plain': final String plain,
                  'source': final String source,
                })
                  (
                    id: id,
                    label: label,
                    plain: plain,
                    source: source,
                    catalogVersion: switch (item['catalogVersion']) {
                      final int version => version,
                      _ => null,
                    },
                  ),
            ])
          : const [],
    );
  }

  Map<String, Object?> toJson() => {
    ...snapshot.toChartSnapshotJson(),
    if (report case final report?) 'proReport': report.toJson(),
    'followUps': [
      for (final item in followUps)
        {
          'question': item.question,
          'report': {
            'answer': item.answer,
            if (item.explanation case final explanation?)
              'explanation': explanation,
            'nextSteps': item.nextSteps,
            if (item.evidenceIds.isNotEmpty) 'evidenceIds': item.evidenceIds,
          },
        },
    ],
    if (evidence.isNotEmpty)
      'evidence': [
        for (final item in evidence)
          {
            'id': item.id,
            'label': item.label,
            'plain': item.plain,
            'source': item.source,
            if (item.catalogVersion case final version?)
              'catalogVersion': version,
          },
      ],
  };
}

class ReadingConnectionError implements Exception {
  const ReadingConnectionError(this.code, {this.status});
  final String code;
  final int? status;
}

enum GuideAction { toss, pick }

class PendingGuideAction {
  PendingGuideAction(this.action, Map<String, Object?> body)
    : body = Map.unmodifiable(body);
  final GuideAction action;
  final Map<String, Object?> body;
}

class GuideRecovery {
  const GuideRecovery(
    this.token, [
    this.pending,
    this.threadId,
    this.tarotPicks,
    this.tarotRevealFinished = false,
  ]);

  factory GuideRecovery.fromJson(Map<String, Object?> value) {
    final token = value['token'];
    if (token is! String || !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(token)) {
      throw const FormatException('Invalid reading recovery token.');
    }
    final id = value['threadId'];
    final threadId = id is String && isGuideThreadId(id) ? id : null;
    final picks = switch (value['tarotPicks']) {
      null => null,
      final List cards => _recoverTarotPicks(cards),
      _ => throw const FormatException('Invalid saved Tarot picks.'),
    };
    final pending = value['pending'];
    final revealFinished = value['tarotRevealFinished'] == true;
    if (pending == null) {
      return GuideRecovery(token, null, threadId, picks, revealFinished);
    }
    if (pending is! Map || pending['body'] is! Map)
      throw const FormatException('Invalid pending reading action.');
    final action = switch (pending['action']) {
      'toss' => GuideAction.toss,
      'pick' => GuideAction.pick,
      _ => throw const FormatException('Invalid reading action.'),
    };
    return GuideRecovery(
      token,
      PendingGuideAction(action, (pending['body'] as Map).cast()),
      threadId,
      picks,
      revealFinished,
    );
  }

  final String token;
  final PendingGuideAction? pending;
  final String? threadId;
  final List<GuideCardEvent>? tarotPicks;
  final bool tarotRevealFinished;

  Map<String, Object?> toJson() => {
    'token': token,
    if (threadId != null) 'threadId': threadId,
    if (pending case final pending?)
      'pending': {'action': pending.action.name, 'body': pending.body},
    if (tarotPicks case final cards?)
      'tarotPicks': cards.map((card) => card.toJson()).toList(),
    if (tarotRevealFinished) 'tarotRevealFinished': true,
  };

  static List<GuideCardEvent> _recoverTarotPicks(List cards) {
    if (cards.length > TarotPosition.values.length) {
      throw const FormatException('Too many saved Tarot picks.');
    }
    final slots = <int>{};
    return List.unmodifiable([
      for (final (index, item) in cards.indexed)
        _recoverTarotPick(item as Map, index, slots),
    ]);
  }

  static GuideCardEvent _recoverTarotPick(Map item, int index, Set<int> slots) {
    final card = GuideCardEvent(
      actionId: item['actionId'] as String,
      step: item['step'] as int,
      slot: item['slot'] as int,
      epochMs: item['epochMs'] as String,
      monotonicMs: item['monotonicMs'] as num,
      clockSessionId: item['clockSessionId'] as String,
    );
    try {
      card.validate();
    } on GuideRitualError {
      throw const FormatException('Invalid saved Tarot pick.');
    }
    if (card.step != index ||
        card.slot < 0 ||
        card.slot >= tarotDeck.length ||
        !slots.add(card.slot)) {
      throw const FormatException('Invalid saved Tarot position.');
    }
    return card;
  }
}

abstract interface class GuideRecoveryStore {
  Future<GuideRecovery?> read();
  Future<void> write(GuideRecovery? recovery);
}

/// Stored separately from individual questions, including daily casts.
enum CoinGuideReceipt { local, synced }

abstract interface class CoinGuideStore implements GuideRecoveryStore {
  String? get ownerScope;
  Future<CoinGuideReceipt?> readCoinGuide();
  Future<void> saveCoinGuide(CoinGuideReceipt receipt);
}

abstract interface class CoinGuideGateway implements GuideGateway {
  Future<bool> claimCoinGuide(String scope);
}

bool isGuideThreadId(String id) => RegExp(r'^[a-z0-9-]{1,100}$').hasMatch(id);

class GuideHistoryEntry {
  const GuideHistoryEntry({
    required this.id,
    required this.updatedAt,
    required this.reading,
    this.tarotOnly = false,
    this.revealedTarotSlots,
    this.followUpAttachmentNames = const {},
    this.localAttachments = const [],
  });

  final String id;
  final DateTime updatedAt;
  final OnlineReading reading;
  final bool tarotOnly;
  final Set<int>? revealedTarotSlots;
  final Map<int, List<String>> followUpAttachmentNames;
  final List<GuideReadingAttachment> localAttachments;

  String get title {
    final chart = reading.snapshot.chart;
    if (!tarotOnly || chart == null) return reading.snapshot.question;
    final date = chart.castStartedAt.toLocal();
    final names = chart.tarot.cards
        .map((card) => card.face.card.name)
        .join('、');
    return '${date.month}.${date.day}塔罗 · $names';
  }
}

abstract interface class GuideHistoryStore implements GuideRecoveryStore {
  Future<List<GuideHistoryEntry>> readHistory();
  Future<void> writeHistory(GuideHistoryEntry entry);
  Future<GuideRecovery?> readThread(String id);
  Future<void> writeThread(String id, GuideRecovery? recovery);
}

abstract interface class GuideGateway {
  Future<ReadingConfirmation> understand(
    String question, {
    String? previousQuestion,
    Future<void>? cancel,
  });
  Future<OpenedReading> start(
    String question,
    String focus,
    String proof, {
    required bool automatic,
    bool tarotFirst = false,
    String? previousQuestion,
  });
  Future<OnlineReading> get(String token);
  Future<OnlineReading> perform(String token, PendingGuideAction action);
  Future<OnlineReading> report(String token);
  Future<OnlineReading> followUp(String token, int step, String question);
}

class OnlineGuideController {
  OnlineGuideController(
    this._gateway,
    this._recovery, {
    void Function()? onDispose,
  }) : _onDispose = onDispose;

  final GuideGateway _gateway;
  final GuideRecoveryStore _recovery;
  final void Function()? _onDispose;
  final _changes = StreamController<void>.broadcast(sync: true);
  final _clock = Stopwatch()..start();
  final _history = <String, GuideHistoryEntry>{};
  final _transcriptTurns = <String, GuideTranscriptTurn>{};
  String? _conversationId;
  List<LegacyGuideConversation> _legacyConversations = const [];
  Set<String> _legacyReadingIds = const {};
  final _clockSession = guideEventId();
  String? _token;
  String? _threadId;
  PendingGuideAction? _pending;
  List<GuideCardEvent>? _tarotPicks;
  bool _tarotRevealFinished = false;
  String? _clarificationQuestion;
  String? _previousQuestion;
  Completer<void>? _understanding;
  Future<void> Function()? _retry;
  String? _confirmedFocus;
  OnlineReading? _reading;
  bool _busy = false;
  bool _questionStopped = false;
  bool _needsAiPermission = false;
  String? _message;

  Stream<void> get changes => _changes.stream;
  OnlineReading? get reading => _reading;
  String? get activeHistoryId => _threadId;
  String? get previousQuestion => _previousQuestion;
  String? get activeConversationId => _conversationId;
  List<GuideTranscriptTurn> get activeTranscript =>
      _conversationId == null ? const [] : _conversationTurns(_conversationId!);
  List<GuideTranscript> get transcripts {
    final groups = <String, List<GuideTranscriptTurn>>{};
    for (final turn in _transcriptTurns.values) {
      groups.putIfAbsent(turn.conversationId, () => []).add(turn);
    }
    return [
      for (final group in groups.entries)
        (id: group.key, turns: group.value..sort(_compareTurns)),
    ];
  }

  GuideHistoryEntry? get activeHistoryEntry => _history[_threadId];
  GuideHistoryEntry? archivedHistoryEntry(String id) => _history[id];
  bool get canContinue => _token != null;
  List<int>? get preparedTarotSlots =>
      _tarotPicks?.map((card) => card.slot).toList(growable: false);
  Set<int>? get revealedTarotSlots => _revealsFor(_reading?.snapshot);

  bool get needsTarotReveal {
    final snapshot = _reading?.snapshot;
    final revealed = _revealsFor(snapshot);
    return canContinue &&
        snapshot != null &&
        !snapshot.tarotFirst &&
        revealed != null &&
        !snapshot.selectedSlots.every(revealed.contains);
  }

  Set<int>? _revealsFor(GuideRitualSnapshot? snapshot) {
    final entry = _history[_threadId];
    if (snapshot == null || snapshot.automatic) return null;
    if (snapshot.tarotFirst) {
      final draw = snapshot.tarotDraw;
      if (draw == null) return null;
      if (snapshot.tosses.isNotEmpty || _tarotRevealFinished) {
        return Set.unmodifiable(snapshot.selectedSlots);
      }
      final saved = entry?.reading.snapshot.tarotDraw;
      return saved?.drawnAt == draw.drawnAt
          ? entry?.revealedTarotSlots ?? const <int>{}
          : const <int>{};
    }
    final chart = snapshot.chart;
    if (chart == null ||
        entry?.reading.snapshot.chart?.chartHash != chart.chartHash)
      return null;
    return entry?.revealedTarotSlots;
  }

  Future<void> revealTarotSlots(Set<int> slots) async {
    final current = revealedTarotSlots;
    final snapshot = _reading?.snapshot;
    if (_changes.isClosed ||
        !canContinue ||
        current == null ||
        snapshot == null)
      return;
    final next = {...current, ...snapshot.selectedSlots.where(slots.contains)};
    if (next.length == current.length) return;
    final saved = _writeReadingHistory(
      revisiting: true,
      revealed: Set.unmodifiable(next),
    );
    _emit();
    await saved;
  }

  List<LegacyGuideConversation> get legacyConversations => _legacyConversations;
  bool get supportsLegacyRecovery => _recovery is LegacyGuideRecoveryStore;
  List<GuideHistoryEntry> get history =>
      _history.values
          .where((entry) => !_legacyReadingIds.contains(entry.id))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  bool get busy => _busy;
  String? get message => _message;
  bool get canRetry => _retry != null;
  bool get needsAiPermission => _needsAiPermission;
  String? get failedStartFocus =>
      !_busy && _retry != null && _reading == null ? _confirmedFocus : null;
  bool get canStopUnderstanding => _understanding != null;
  bool get questionStopped => _questionStopped;

  bool _checkedCoinGuide = false;

  /// Called only when an empty, interactive coin stage is on screen. Never
  /// takes the reading lock or creates a reading for a daily cast.
  Future<bool> claimCoinGuide() async {
    final store = _recovery;
    if (_changes.isClosed || _checkedCoinGuide || store is! CoinGuideStore) {
      return false;
    }
    final scope = store.ownerScope;
    if (scope == null || !scope.startsWith('member:')) return false;
    _checkedCoinGuide = true;
    final receipt = await store.readCoinGuide();
    if (_changes.isClosed || receipt == CoinGuideReceipt.synced) return false;
    final gateway = _gateway;
    var synced = false;
    var first = receipt == null;
    if (gateway is CoinGuideGateway) {
      try {
        final claimed = await gateway
            .claimCoinGuide(scope)
            .timeout(const Duration(milliseconds: 800));
        first = first && claimed;
        synced = true;
      } on ReadingConnectionError catch (error) {
        if (error.status == 401 || error.status == 403) return false;
        // An offline daily cast can still use the account's device receipt.
      } on TimeoutException {
        // Try syncing on the next sign-in without replaying the guide.
      }
    }
    if (_changes.isClosed) return false;
    await store.saveCoinGuide(
      synced ? CoinGuideReceipt.synced : CoinGuideReceipt.local,
    );
    // Existing manual readings predate the receipt. A tarot-only or
    // automatically generated chart does not teach the shell interaction.
    return first &&
        !_changes.isClosed &&
        !_history.values.any(
          (entry) =>
              !entry.tarotOnly &&
              !entry.reading.snapshot.automatic &&
              entry.reading.snapshot.tosses.isNotEmpty,
        ) &&
        !_legacyConversations.any(
          (chat) =>
              chat.messages.any((message) => message.archive?.liuyao != null),
        );
  }

  GuideHistoryStore? get _historyStore => switch (_recovery) {
    final GuideHistoryStore store => store,
    _ => null,
  };

  GuideTranscriptStore? get _transcriptStore => switch (_recovery) {
    final GuideTranscriptStore store => store,
    _ => null,
  };

  Future<void> restore() => _run(() async {
    final history = await _historyStore?.readHistory();
    if (history != null)
      _history.addEntries(history.map((entry) => MapEntry(entry.id, entry)));
    if (_recovery case final LegacyGuideArchiveStore store) {
      _legacyConversations = List.unmodifiable(
        await store.readLegacyConversations(),
      );
      _legacyReadingIds = {
        for (final conversation in _legacyConversations)
          for (final message in conversation.messages)
            if (message.reading case final reading?) reading.id,
      };
    }
    final composing = await _restoreTranscript();
    final recovered = await _recovery.read();
    if (recovered == null) {
      if (activeTranscript.lastOrNull?.readingId case final id?
          when !composing) {
        _threadId = id;
        _reading = _history[id]?.reading;
      }
      return;
    }
    if (recovered.threadId?.startsWith('rn-') == true) return;
    _threadId = recovered.threadId ?? guideEventId();
    _conversationId = _conversationForReading(_threadId!) ?? _conversationId;
    _reading = _history[_threadId]?.reading;
    await _resume(recovered);
  }, revisiting: true);

  Future<bool> _restoreTranscript() async {
    final store = _transcriptStore;
    if (store == null) return false;
    for (final turn in await store.readTranscriptTurns()) {
      _transcriptTurns.putIfAbsent(turn.id, () => turn);
    }
    final position = await store.readTranscriptPosition();
    _conversationId = position?.id;
    _previousQuestion = position?.previousQuestion;
    _clarificationQuestion = activeTranscript.lastOrNull?.clarificationQuestion;
    return position?.composing ?? false;
  }

  Future<void> openConversation(String id) => _run(() async {
    final turns = _conversationTurns(id);
    if (id == _conversationId || turns.isEmpty) return;
    _conversationId = id;
    final last = turns.last;
    final readingId = last.readingId;
    if (readingId != null && _history.containsKey(readingId)) {
      _previousQuestion = null;
      await _openSavedReading(readingId);
      return;
    }
    _threadId = null;
    _token = null;
    _pending = null;
    _tarotPicks = null;
    _tarotRevealFinished = false;
    _reading = null;
    _clarificationQuestion = last.clarificationQuestion;
    _previousQuestion = last.previousQuestion;
    await _save();
    await _saveTranscriptPosition();
  }, revisiting: true);

  Future<String?> resumeLegacyReading(
    LegacyGuideConversation conversation,
    LegacyGuideMessage message,
  ) async {
    const unavailable = '这次旧版算事的恢复记录已失效。';
    final store = _recovery;
    final entry = message.reading;
    if (_busy ||
        _changes.isClosed ||
        store is! LegacyGuideRecoveryStore ||
        entry == null ||
        !_legacyConversations.contains(conversation) ||
        !conversation.messages.contains(message)) {
      return unavailable;
    }

    final id = 'import-${entry.id}';
    if (!isGuideThreadId(id)) return unavailable;
    if (_history.containsKey(id)) {
      await openHistory(id);
      return null;
    }

    // Verify the original task without clearing feedback in the current chat.
    final GuideRecovery recovered;
    final OnlineReading verified;
    _busy = true;
    _emit();
    try {
      final saved = await store.readLegacyRecovery(
        conversation.id.substring(3),
        message.id,
      );
      if (saved == null || _changes.isClosed) return unavailable;
      recovered = saved;
      verified = await _gateway.get(saved.token);
    } on ReadingConnectionError catch (error) {
      return switch (error.status) {
        401 || 403 || 404 => unavailable,
        _ => _errorMessage(error),
      };
    } finally {
      _busy = false;
      _emit();
    }
    if (_changes.isClosed) return unavailable;
    final original = entry.reading.snapshot;
    final current = verified.snapshot;
    if (current.question != original.question ||
        current.focus != original.focus ||
        current.automatic != original.automatic ||
        (original.chart != null &&
            current.chart?.chartHash != original.chart?.chartHash)) {
      return unavailable;
    }

    await _run(() async {
      _conversationId = null;
      _previousQuestion = null;
      _clarificationQuestion = null;
      _threadId = id;
      _token = recovered.token;
      _pending = recovered.pending;
      _reading = verified;
      _history[id] = GuideHistoryEntry(
        id: id,
        updatedAt: entry.updatedAt,
        reading: entry.reading,
        revealedTarotSlots: entry.revealedTarotSlots,
      );
      await _saveTranscriptPosition();
      await _save();
      if (original.stage != GuideStage.reading) {
        await _beginManualReveal(revisiting: true);
      }
      if (_pending != null) {
        _retry = () => _sendPending(refresh: true);
        await _sendPending(refresh: true);
      }
    }, revisiting: true);
    return null;
  }

  // A standalone draw has no server session. Keep the current question and
  // its recovery token intact when adding a finished draw to history.
  Future<void> saveLocalTarot(GuideHistoryEntry entry) async {
    if (_changes.isClosed || !entry.tarotOnly || _history.containsKey(entry.id))
      return;
    _history[entry.id] = entry;
    _emit();
    await _historyStore?.writeHistory(entry);
  }

  Future<void> openHistory(String id) => _run(() async {
    final entry = _history[id];
    if (entry == null || entry.tarotOnly || id == _threadId) return;
    _conversationId = null;
    _previousQuestion = null;
    await _openSavedReading(id);
  }, revisiting: true);

  Future<void> _openSavedReading(String id) async {
    _threadId = id;
    _reading = _history[id]!.reading;
    _token = null;
    _pending = null;
    _tarotPicks = null;
    _tarotRevealFinished = false;
    _previousQuestion = null;
    _clarificationQuestion = null;
    _emit();
    await _saveTranscriptPosition();
    final cache = _historyStore;
    final recovered = id.startsWith('rn-')
        ? null
        : cache == null
        ? _memoryRecovery[id]
        : await cache.readThread(id);
    if (recovered == null) {
      _message = '此历史记录可回看，继续算事请开启新对话。';
      await _save();
    } else {
      await _resume(recovered);
    }
  }

  final _memoryRecovery = <String, GuideRecovery>{};

  Future<void> _resume(GuideRecovery recovered) async {
    _token = recovered.token;
    _pending = recovered.pending;
    _tarotPicks = recovered.tarotPicks;
    _tarotRevealFinished = recovered.tarotRevealFinished;
    if (_pending != null) {
      _retry = () => _sendPending(refresh: true);
      await _sendPending(refresh: true);
    } else {
      final previous = _reading?.snapshot.stage;
      _reading = await _gateway.get(recovered.token);
      if (_tarotPicks != null && _reading?.snapshot.stage == GuideStage.draw) {
        await _finishRitual(revisiting: true);
        return;
      }
      if (previous != null && previous != GuideStage.reading) {
        await _beginManualReveal(revisiting: true);
      }
      await _save();
    }
  }

  Future<void> start(
    String text, {
    required bool automatic,
    bool tarotFirst = false,
    List<String> attachmentNames = const [],
  }) {
    final combined = _clarificationQuestion == null
        ? text
        : '$_clarificationQuestion；补充：$text';
    final question = combined.length <= guideQuestionMaxLength
        ? combined
        : text;
    final previous = _previousQuestion;
    GuideTranscriptTurn? pendingTurn;

    Future<void> understandAndStart() async {
      final turn = pendingTurn ??= await _recordTurn(
        text,
        attachmentNames: attachmentNames,
      );
      if (_changes.isClosed) return;
      final understood = await _understand(question, previous);
      if (understood == null) {
        _questionStopped = true;
        _message = '已停止，问题已恢复到输入框。';
        return;
      }
      if (understood.clarification.isNotEmpty) {
        _clarificationQuestion = understood.chatOnly ? null : question;
        _message = understood.clarification;
        await _finishTurn(turn, reply: understood.clarification);
        return;
      }
      final proof = understood.proof;
      if (proof == null) throw const ReadingConnectionError('invalid_response');

      Future<void> openConfirmed() async {
        _confirmedFocus = understood.focus;
        _retry = openConfirmed;
        final OpenedReading started;
        try {
          started = await _gateway.start(
            question,
            understood.focus,
            proof,
            automatic: automatic,
            tarotFirst: tarotFirst,
            previousQuestion: previous,
          );
        } on ReadingConnectionError catch (error) {
          if (error.status == 400 &&
              error.code == 'question_needs_model_confirmation') {
            _retry = understandAndStart;
          }
          rethrow;
        }
        if (_changes.isClosed) return;
        _token = started.token;
        _threadId = guideEventId();
        _pending = null;
        _tarotRevealFinished = false;
        _reading = started.reading;
        _tarotPicks =
            tarotFirst &&
                !automatic &&
                _reading?.snapshot.stage == GuideStage.cast
            ? const []
            : null;
        _clarificationQuestion = null;
        _previousQuestion = null;
        await _beginManualReveal();
        await _save();
        await _finishTurn(turn, readingId: _threadId);
        _emit();
        await _reportIfReady();
      }

      await openConfirmed();
    }

    return _run(understandAndStart);
  }

  void editFailedStart() {
    if (failedStartFocus == null) return;
    _confirmedFocus = null;
    _retry = null;
    _message = null;
    _needsAiPermission = false;
    _emit();
  }

  Future<ReadingConfirmation?> _understand(
    String question,
    String? previous,
  ) async {
    final stopped = Completer<void>();
    _understanding = stopped;
    _emit();
    try {
      final result = await Future.any<ReadingConfirmation?>([
        _gateway.understand(
          question,
          previousQuestion: previous,
          cancel: stopped.future,
        ),
        stopped.future.then((_) => null),
      ]);
      return stopped.isCompleted ? null : result;
    } on ReadingConnectionError {
      if (!stopped.isCompleted) rethrow;
      return null;
    } finally {
      _understanding = null;
      _emit();
    }
  }

  void stopUnderstanding() {
    if (_understanding case final stopped? when !stopped.isCompleted) {
      stopped.complete();
    }
  }

  Future<void> toss() {
    final state = _reading?.snapshot;
    final cards = _tarotPicks;
    if (_busy ||
        _token == null ||
        state?.stage != GuideStage.cast ||
        (cards != null && cards.length != TarotPosition.values.length)) {
      return Future.value();
    }
    return _act(
      PendingGuideAction(
        GuideAction.toss,
        GuideCoinEvent(
          actionId: guideEventId(),
          step: state!.tosses.length,
        ).toJson(),
      ),
    );
  }

  Future<void> pick(int slot) {
    final state = _reading?.snapshot;
    if (_busy || _token == null || state == null) return Future.value();
    final prepared = _tarotPicks;
    final selectingEarly = prepared != null && state.stage == GuideStage.cast;
    if (!selectingEarly &&
        (prepared != null || state.stage != GuideStage.draw)) {
      return Future.value();
    }
    final selected = selectingEarly ? preparedTarotSlots! : state.selectedSlots;
    final slotCount = selectingEarly ? tarotDeck.length : state.slotCount;
    if (selected.contains(slot) ||
        selected.length >= TarotPosition.values.length ||
        slot < 0 ||
        slot >= slotCount) {
      return Future.value();
    }
    final card = GuideCardEvent(
      actionId: guideEventId(),
      step: selected.length,
      slot: slot,
      epochMs: DateTime.now().millisecondsSinceEpoch.toString(),
      monotonicMs: _clock.elapsedMicroseconds / 1000,
      clockSessionId: _clockSession,
    );
    if (selectingEarly) {
      return _run(() async {
        _tarotPicks = List.unmodifiable([...prepared, card]);
        await _save();
      });
    }
    return _act(PendingGuideAction(GuideAction.pick, card.toJson()));
  }

  Future<void> requestReport() => _run(_reportIfReady);

  Future<void> followUp(
    String question, {
    List<String> attachmentNames = const [],
  }) {
    final step = _reading?.followUps.length;
    final token = _token;
    if (token == null || step == null || _reading?.report == null)
      return Future.value();
    return _run(() async {
      final updated = await _gateway.followUp(token, step, question);
      if (_changes.isClosed) return;
      _reading = updated;
      if (attachmentNames.isNotEmpty &&
          updated.followUps.length > step &&
          updated.followUps[step].question == question) {
        await _writeReadingHistory(
          revisiting: false,
          followUpAttachmentNames: Map<int, List<String>>.unmodifiable({
            ...?activeHistoryEntry?.followUpAttachmentNames,
            step: List<String>.unmodifiable(attachmentNames),
          }),
        );
      }
    });
  }

  Future<String?> addAttachments(List<String> names) async {
    if (_busy || _changes.isClosed || names.isEmpty) return null;
    final reading = _reading;
    final String id;
    if (reading == null) {
      final turn = await _recordTurn('', attachmentNames: names);
      id = turn.id;
    } else {
      id = guideEventId();
      await _writeReadingHistory(
        revisiting: false,
        localAttachments: List<GuideReadingAttachment>.unmodifiable([
          ...?activeHistoryEntry?.localAttachments,
          (
            id: id,
            after: reading.followUps.length,
            names: List<String>.unmodifiable(names),
          ),
        ]),
      );
    }
    _emit();
    return id;
  }

  Future<void> nextQuestion({
    bool carryContext = true,
    bool newConversation = false,
  }) => _run(() async {
    final priorQuestion = _reading?.snapshot.question;
    if (newConversation) {
      _conversationId = null;
    } else if (priorQuestion != null && _threadId != null) {
      _conversationId ??= _conversationForReading(_threadId!);
      if (_conversationId == null) {
        await _recordTurn(priorQuestion, readingId: _threadId);
      }
    }
    _previousQuestion = carryContext && !newConversation ? priorQuestion : null;
    _token = null;
    _threadId = null;
    _pending = null;
    _tarotPicks = null;
    _tarotRevealFinished = false;
    _reading = null;
    _clarificationQuestion = null;
    await _save();
    await _saveTranscriptPosition();
  });

  List<GuideTranscriptTurn> _conversationTurns(String id) =>
      _transcriptTurns.values
          .where((turn) => turn.conversationId == id)
          .toList()
        ..sort(_compareTurns);

  String? _conversationForReading(String id) => _transcriptTurns.values
      .where((turn) => turn.readingId == id)
      .firstOrNull
      ?.conversationId;

  Future<GuideTranscriptTurn> _recordTurn(
    String question, {
    String? readingId,
    List<String> attachmentNames = const [],
  }) async {
    final prior = activeTranscript.lastOrNull;
    final retrying =
        question.isNotEmpty &&
        readingId == null &&
        prior != null &&
        prior.reply == null &&
        prior.readingId == null &&
        prior.question == question;
    final id = _conversationId ??= guideEventId();
    final previousTime = prior?.sentAt;
    final now = DateTime.now();
    final sentAt = previousTime != null && !now.isAfter(previousTime)
        ? previousTime.add(const Duration(microseconds: 1))
        : now;
    final turn = (
      id: retrying ? prior.id : guideEventId(),
      conversationId: id,
      sentAt: retrying ? prior.sentAt : sentAt,
      question: question,
      attachmentNames: List<String>.unmodifiable(attachmentNames),
      reply: null,
      clarificationQuestion: readingId == null ? _clarificationQuestion : null,
      previousQuestion: _previousQuestion,
      readingId: readingId,
    );
    await _saveTranscriptTurn(turn);
    return turn;
  }

  Future<void> _finishTurn(
    GuideTranscriptTurn turn, {
    String? reply,
    String? readingId,
  }) => _saveTranscriptTurn((
    id: turn.id,
    conversationId: turn.conversationId,
    sentAt: turn.sentAt,
    question: turn.question,
    attachmentNames: turn.attachmentNames,
    reply: reply,
    clarificationQuestion: readingId == null ? _clarificationQuestion : null,
    previousQuestion: turn.previousQuestion,
    readingId: readingId,
  ));

  Future<void> _saveTranscriptTurn(GuideTranscriptTurn turn) async {
    if (_changes.isClosed) return;
    _transcriptTurns[turn.id] = turn;
    await _transcriptStore?.writeTranscriptTurn(turn);
    await _saveTranscriptPosition();
  }

  Future<void> _saveTranscriptPosition() async {
    if (_changes.isClosed) return;
    final id = _conversationId;
    await _transcriptStore?.writeTranscriptPosition(
      id == null
          ? null
          : (
              id: id,
              previousQuestion: _previousQuestion,
              composing: _threadId == null,
            ),
    );
  }

  Future<void> retry() => _retry == null ? Future.value() : _run(_retry!);

  Future<void> _act(PendingGuideAction event) {
    final replay = _pending != null;
    _pending ??= event;
    return _run(() async {
      _retry = () => _sendPending(refresh: true);
      await _sendPending(refresh: replay);
    });
  }

  Future<void> _sendPending({required bool refresh}) async {
    final wasDrawing = _reading?.snapshot.stage != GuideStage.reading;
    await _performPending(refresh: refresh);
    await _finishRitual(revisiting: refresh, beginReveal: wasDrawing);
  }

  Future<void> _performPending({required bool refresh}) async {
    final token = _token!;
    final event = _pending!;
    await _save();
    try {
      final next = await _gateway.perform(token, event);
      _reading = refresh ? await _gateway.get(token) : next;
    } on ReadingConnectionError catch (error) {
      if (error.status != 409) rethrow;
      _reading = await _gateway.get(token);
    }
    _pending = null;
  }

  Future<void> _finishRitual({
    required bool revisiting,
    bool beginReveal = true,
  }) async {
    final cards = _tarotPicks;
    if (cards != null && _reading?.snapshot.stage == GuideStage.draw) {
      _emit();
      // The server accepts picks after the cast. Replay the original click
      // events so their timestamps still drive the Mei Hua calculation.
      while (_reading?.snapshot.stage == GuideStage.draw &&
          !_changes.isClosed) {
        _retry = () => _finishRitual(revisiting: true);
        final selected = _reading!.snapshot.selectedSlots;
        final next = selected.length;
        if (next >= cards.length ||
            selected.indexed.any((item) => cards[item.$1].slot != item.$2)) {
          throw const ReadingConnectionError(
            'tarot_selection_conflict',
            status: 409,
          );
        }
        _pending = PendingGuideAction(GuideAction.pick, cards[next].toJson());
        _retry = () => _sendPending(refresh: true);
        await _performPending(refresh: false);
        final accepted = _reading!.snapshot.selectedSlots;
        if (accepted.length <= next || accepted[next] != cards[next].slot) {
          _retry = () => _finishRitual(revisiting: true);
          throw const ReadingConnectionError(
            'tarot_selection_conflict',
            status: 409,
          );
        }
      }
    }
    if (_changes.isClosed) return;
    if (beginReveal) await _beginManualReveal(revisiting: revisiting);
    await _save();
    _emit();
    await _reportIfReady();
  }

  Future<void> _beginManualReveal({bool revisiting = false}) async {
    final snapshot = _reading?.snapshot;
    if (snapshot?.chart == null ||
        snapshot?.automatic != false ||
        revealedTarotSlots != null)
      return;
    await _writeReadingHistory(revisiting: revisiting, revealed: const <int>{});
  }

  Future<void> _reportIfReady() async {
    if (_token == null ||
        _reading?.snapshot.stage != GuideStage.reading ||
        _reading?.report != null)
      return;
    _retry = _reportIfReady;
    _reading = await _gateway.report(_token!);
  }

  Future<void> _save() async {
    if (_changes.isClosed) return;
    final id = _threadId;
    final record = _token == null
        ? null
        : GuideRecovery(
            _token!,
            _pending,
            id,
            _tarotPicks,
            _tarotRevealFinished,
          );
    await _recovery.write(record);
    if (id == null || _changes.isClosed) return;
    if (_historyStore case final store?) {
      await store.writeThread(id, record);
    } else if (record != null) {
      _memoryRecovery[id] = record;
    } else {
      _memoryRecovery.remove(id);
    }
  }

  Future<void> _writeReadingHistory({
    required bool revisiting,
    Set<int>? revealed,
    Map<int, List<String>>? followUpAttachmentNames,
    List<GuideReadingAttachment>? localAttachments,
  }) async {
    final id = _threadId;
    final reading = _reading;
    if (id == null || reading == null || _changes.isClosed) return;
    final previous = _history[id];
    final slots = revealed ?? _revealsFor(reading.snapshot);
    if (identical(previous?.reading, reading) &&
        identical(previous?.revealedTarotSlots, slots) &&
        followUpAttachmentNames == null &&
        localAttachments == null)
      return;
    final record = GuideHistoryEntry(
      id: id,
      updatedAt: revisiting
          ? previous?.updatedAt ?? DateTime.now()
          : DateTime.now(),
      reading: reading,
      revealedTarotSlots: slots,
      followUpAttachmentNames:
          followUpAttachmentNames ??
          previous?.followUpAttachmentNames ??
          const {},
      localAttachments:
          localAttachments ?? previous?.localAttachments ?? const [],
    );
    _history[id] = record;
    await _historyStore?.writeHistory(record);
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool revisiting = false,
  }) async {
    if (_busy || _changes.isClosed) return;
    final previous = _reading;
    _busy = true;
    _questionStopped = false;
    _needsAiPermission = false;
    _message = null;
    _confirmedFocus = null;
    _retry = action;
    _emit();
    try {
      await action();
      _retry = null;
    } on ReadingConnectionError catch (error) {
      _needsAiPermission = error.status == 428;
      if (error.status == 404 && _token != null) {
        _token = null;
        _pending = null;
        _tarotPicks = null;
        _tarotRevealFinished = false;
        _retry = null;
        await _save();
      }
      _message =
          _confirmedFocus != null && _reading == null && error.status == 503
          ? '暂时无法开始算事，请稍后重试。'
          : _errorMessage(error);
    } finally {
      if (!identical(previous, _reading)) {
        await _writeReadingHistory(revisiting: revisiting);
      }
      _busy = false;
      _emit();
    }
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    if (_changes.isClosed) return;
    stopUnderstanding();
    unawaited(_changes.close());
    _onDispose?.call();
  }
}

int _compareTurns(GuideTranscriptTurn a, GuideTranscriptTurn b) {
  final order = a.sentAt.compareTo(b.sentAt);
  return order == 0 ? a.id.compareTo(b.id) : order;
}

String _errorMessage(ReadingConnectionError error) => switch (error.status) {
  400 when error.code == 'question_needs_model_confirmation' =>
    '问题确认已过期，请重试确认。',
  400 => '服务器未接受这次输入，请核对后重试。',
  409 when error.code == 'tarot_selection_conflict' => '选牌记录与服务器进度不一致，请重试同步。',
  401 => '当前账号会话无法验证，请重新登录后重试。',
  404 => '这次算事已过期，可以发起新问题。',
  428 => '请在隐私设置中开启 AI 数据共享授权后重试。',
  429 => '操作太频繁，请稍后再试。',
  502 => '解读格式不完整，盘面已保存，可以重试。',
  503 when error.code == 'question_model_unavailable' => '暂时无法理解这条问题，请恢复连接后重试。',
  503 => '解读暂不可用，可以稍后重试。',
  504 => '算事服务响应超时，请重试。',
  _ => error.code == 'timeout' ? '算事服务响应超时，请重试。' : '暂时未能连接算事服务，请重试。',
};

final _secureRandom = Random.secure();

String guideEventId() {
  final bytes = List.generate(16, (_) => _secureRandom.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
