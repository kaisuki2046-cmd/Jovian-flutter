import 'package:jovian_destiny/jovian_destiny.dart' show BirthTime;

class SynastryTimeRange {
  const SynastryTimeRange(this.start, this.end);

  static const wholeDay = SynastryTimeRange(0, 1439);

  final int start;
  final int end;

  bool get isValid => start >= 0 && end <= 1439 && start < end;
  int get midpoint => (start + end) ~/ 2;
  int get length => end - start + 1;
}

// The existing chart engine receives the chosen minute through BirthTime.
class SynastryApproximateTime extends BirthTime {
  SynastryApproximateTime.midpoint(SynastryTimeRange range)
    : this._(range, range.midpoint, estimated: false);

  SynastryApproximateTime.estimate(SynastryTimeRange range, int minute)
    : this._(range, minute, estimated: true);

  SynastryApproximateTime._(this.range, int minute, {required this.estimated})
    : super(hour: minute ~/ 60, minute: minute % 60);

  final SynastryTimeRange range;
  final bool estimated;
}

enum BirthTimeAnswer { yes, no, unsure }

class BirthTimeEstimate {
  const BirthTimeEstimate({
    required this.minute,
    required this.firstCandidate,
    required this.lastCandidate,
    required this.clueCount,
    required this.confidence,
  });

  final int minute;
  final int firstCandidate;
  final int lastCandidate;
  final int clueCount;
  final int confidence;
}

const birthTimeRoundSize = 10;

BirthTimeEstimate estimateBirthTime(
  SynastryTimeRange range,
  Map<int, BirthTimeAnswer> answers,
) {
  final clues = answers.entries
      .where((answer) => answer.value != BirthTimeAnswer.unsure)
      .toList();
  var best = -1;
  final candidates = <int>[];
  for (var minute = range.start; minute <= range.end; minute++) {
    final agreements = clues.where((clue) {
      return (minute < clue.key) == (clue.value == BirthTimeAnswer.yes);
    }).length;
    if (agreements > best) {
      best = agreements;
      candidates.clear();
    }
    if (agreements == best) candidates.add(minute);
  }
  // This score describes the available clues, rather than the odds that a
  // particular minute is the true time of birth.
  final informative = clues
      .where((clue) => clue.key > range.start && clue.key <= range.end)
      .length;
  final confidence = informative == 0
      ? 0
      : (100 *
                best /
                clues.length *
                (1 - candidates.length / range.length) *
                informative /
                (informative + 2))
            .round()
            .clamp(0, 99);
  return BirthTimeEstimate(
    minute: candidates[(candidates.length - 1) ~/ 2],
    firstCandidate: candidates.first,
    lastCandidate: candidates.last,
    clueCount: clues.length,
    confidence: confidence,
  );
}

List<int> birthTimeQuestions(
  SynastryTimeRange range,
  Map<int, BirthTimeAnswer> answers,
) {
  final estimate = estimateBirthTime(range, answers);
  final questions = <int>{};

  void addFrom(int first, int last) {
    final available = [
      for (var minute = first; minute <= last; minute++)
        if (!answers.containsKey(minute) && !questions.contains(minute)) minute,
    ];
    final count = (birthTimeRoundSize - questions.length).clamp(
      0,
      available.length,
    );
    for (var index = 0; index < count; index++) {
      questions.add(available[((index + .5) * available.length ~/ count)]);
    }
  }

  addFrom(estimate.firstCandidate + 1, estimate.lastCandidate);
  if (questions.length < birthTimeRoundSize)
    addFrom(range.start + 1, range.end);
  if (questions.length < birthTimeRoundSize) addFrom(1, 1439);
  return questions.toList();
}

int birthTimeMinute(BirthTime time) => time.hour! * 60 + time.minute!;

String clockMinuteLabel(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
