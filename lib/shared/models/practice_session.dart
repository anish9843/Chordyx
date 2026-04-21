import 'chord.dart';
import 'detection_result.dart';
import 'instrument.dart';

class PracticeAttempt {
  final Chord targetChord;
  final DetectionResult result;
  final DateTime attemptedAt;

  const PracticeAttempt({
    required this.targetChord,
    required this.result,
    required this.attemptedAt,
  });

  bool get isPassed => result.accuracy >= 75.0;
}

class PracticeSession {
  final String id;
  final Instrument instrument;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<PracticeAttempt> attempts;

  const PracticeSession({
    required this.id,
    required this.instrument,
    required this.startedAt,
    this.endedAt,
    this.attempts = const [],
  });

  int get totalAttempts => attempts.length;
  int get passedAttempts => attempts.where((a) => a.isPassed).length;
  bool get isActive => endedAt == null;

  double get averageAccuracy {
    if (attempts.isEmpty) return 0.0;
    return attempts.map((a) => a.result.accuracy).reduce((a, b) => a + b) /
        attempts.length;
  }

  int get currentStreak {
    var streak = 0;
    for (final a in attempts.reversed) {
      if (a.isPassed) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  PracticeSession addAttempt(PracticeAttempt attempt) =>
      copyWith(attempts: [...attempts, attempt]);

  PracticeSession end() => copyWith(endedAt: DateTime.now());

  PracticeSession copyWith({
    List<PracticeAttempt>? attempts,
    DateTime? endedAt,
  }) =>
      PracticeSession(
        id: id,
        instrument: instrument,
        startedAt: startedAt,
        endedAt: endedAt ?? this.endedAt,
        attempts: attempts ?? this.attempts,
      );
}
