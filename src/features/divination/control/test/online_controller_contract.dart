import 'dart:convert';
import 'dart:io';

import '../lib/jovian_divination.dart';

const _question = '这次面试后续会怎样？';
final _token = 'a' * 43;

class _Recovery implements GuideRecoveryStore {
  String? _value;

  @override
  Future<GuideRecovery?> read() async => _value == null
      ? null
      : GuideRecovery.fromJson((jsonDecode(_value!) as Map).cast());

  @override
  Future<void> write(GuideRecovery? recovery) async =>
      _value = recovery == null ? null : jsonEncode(recovery.toJson());
}

class _MockGateway implements GuideGateway {
  GuideRitual? ritual;
  var failToss = false;
  var failReport = false;
  String? rejectReportWith;
  String? reportIssue;
  var rejectNextFollowUp = false;
  var starts = 0;
  var reports = 0;
  final actions = <String>[];
  ProReport? savedReport;
  final followUps = <ReadingFollowUp>[];
  final followUpSteps = <int>[];

  OnlineReading _snapshot() => OnlineReading(
    parseGuideSnapshot(
      (jsonDecode(jsonEncode(ritual!.snapshot.toChartSnapshotJson())) as Map)
          .cast(),
    ),
    report: savedReport,
    reportIssue: reportIssue,
    followUps: List.unmodifiable(followUps),
  );

  @override
  Future<ReadingConfirmation> understand(
    String question, {
    String? previousQuestion,
    Future<void>? cancel,
  }) async =>
      (focus: '面试后续', clarification: '', proof: 'verified', chatOnly: false);

  @override
  Future<OpenedReading> start(
    String question,
    String focus,
    String proof, {
    required bool automatic,
    bool tarotFirst = false,
    String? previousQuestion,
  }) async {
    starts++;
    ritual = GuideRitual(
      question: question,
      focus: focus,
      automatic: automatic,
      tarotFirst: tarotFirst,
      random: () => 0.3,
    );
    return (token: _token, reading: _snapshot());
  }

  @override
  Future<OnlineReading> get(String token) async => _snapshot();

  @override
  Future<OnlineReading> perform(String token, PendingGuideAction action) async {
    final body = action.body;
    final id = body['actionId'] as String;
    actions.add(id);
    final snapshot = ritual!.toss(
      GuideCoinEvent(actionId: id, step: body['step'] as int),
    );
    if (failToss) {
      failToss = false;
      throw const ReadingConnectionError('network');
    }
    return OnlineReading(snapshot);
  }

  @override
  Future<OnlineReading> report(String token) async {
    reports++;
    if (rejectReportWith case final issue?) {
      reportIssue = issue;
      rejectReportWith = null;
      throw ReadingConnectionError(
        issue,
        status: issue == 'report_blocked_by_policy' ? 422 : 503,
      );
    }
    if (failReport) {
      failReport = false;
      throw const ReadingConnectionError(
        'pro_model_invalid_output',
        status: 502,
      );
    }
    savedReport = parseSavedProReport({
      'tarot': '塔罗报告。',
      'meihua': '梅花易数报告。',
      'liuyao': '六爻报告。',
    });
    reportIssue = null;
    return _snapshot();
  }

  @override
  Future<OnlineReading> followUp(String token, int step, String question) async {
    followUpSteps.add(step);
    if (rejectNextFollowUp) {
      rejectNextFollowUp = false;
      throw const ReadingConnectionError('report_blocked_by_policy', status: 422);
    }
    followUps.add((
      question: question,
      answer: '先确认你手头已有的材料。',
      explanation: null,
      nextSteps: const [],
      evidenceIds: const [],
    ));
    return _snapshot();
  }
}

void check(bool value, String text) {
  if (!value) throw StateError(text);
}

Future<void> main() async {
  final storage = _Recovery();
  final gateway = _MockGateway()..failToss = true;
  final first = OnlineGuideController(gateway, storage);
  await first.start(_question, automatic: false);
  await first.toss();
  check(
    first.canRetry && first.reading!.snapshot.tosses.isEmpty,
    'Lost response was not recoverable.',
  );
  final pending = (await storage.read())?.pending;
  check(
    pending?.body['actionId'] == gateway.actions.single,
    'The pending action was not saved before sending.',
  );
  first.dispose();
  final restored = OnlineGuideController(gateway, storage);
  try {
    await restored.restore();
    check(
      gateway.actions.length == 2 &&
          gateway.actions.first == gateway.actions.last,
      'Restoration changed the action ID.',
    );
    check(
      restored.reading!.snapshot.tosses.length == 1 &&
          (await storage.read())?.pending == null,
      'Restoration repeated the toss or retained the completed action.',
    );
  } finally {
    restored.dispose();
  }

  final automatic = _MockGateway()..failReport = true;
  final online = OnlineGuideController(automatic, _Recovery());
  try {
    await online.start(_question, automatic: true);
    check(
      automatic.starts == 1 &&
          automatic.reports == 1 &&
          online.canRetry &&
          online.reading?.snapshot.stage == GuideStage.reading,
      'Model failure discarded the finished chart.',
    );
    final hash = online.reading!.snapshot.chart!.chartHash;
    await online.retry();
    check(
      automatic.starts == 1 &&
          automatic.reports == 2 &&
          online.reading?.report != null &&
          online.reading?.snapshot.chart?.chartHash == hash,
      'Report retry created another reading.',
    );
  } finally {
    online.dispose();
  }

  for (final (issue, message) in [
    ('report_blocked_by_policy', '这次解读未通过内容审核，无法显示。已完成的盘面仍可查看。'),
    ('moderation_unavailable', '内容审核暂不可用。已完成的盘面仍可查看，请稍后手动重试。'),
  ]) {
    final gateway = _MockGateway()..rejectReportWith = issue;
    final storage = _Recovery();
    final first = OnlineGuideController(gateway, storage);
    await first.start(_question, automatic: true);
    final chart = first.reading?.snapshot.chart?.chartHash;
    check(
      chart != null && first.message == message && first.canRetry &&
          first.reading?.report == null &&
          first.activeHistoryEntry?.reading.report == null,
      'A rejected report changed the chart or appeared in history.',
    );
    first.dispose();

    final reopened = OnlineGuideController(gateway, storage);
    try {
      await reopened.restore();
      check(
        gateway.reports == 1 && reopened.message == message && reopened.canRetry &&
            reopened.reading?.snapshot.chart?.chartHash == chart,
        'Restoration regenerated a rejected report or lost its message.',
      );
      await reopened.retry();
      check(
        gateway.reports == 2 && reopened.message == null &&
            reopened.reading?.report != null &&
            reopened.reading?.snapshot.chart?.chartHash == chart,
        'Manual retry did not finish on the retained chart.',
      );
      await reopened.followUp('怎么准备开场？');
      gateway.rejectNextFollowUp = true;
      await reopened.followUp('还有什么需要核对？');
      check(
        reopened.message?.contains('未通过内容审核') == true &&
            reopened.reading?.followUps.length == 1 &&
            reopened.activeHistoryEntry?.reading.followUps.length == 1,
        'A blocked follow-up changed displayed or archived content.',
      );
      await reopened.followUp('能优先核对哪件事？');
      check(
        reopened.reading?.followUps.length == 2 &&
            gateway.followUpSteps.join(',') == '0,1,1',
        'A blocked follow-up consumed its step.',
      );
    } finally {
      reopened.dispose();
    }
  }
  stdout.writeln(
    'Online controller passed recovery, report moderation and manual retry without recasting.',
  );
}
