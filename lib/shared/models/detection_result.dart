import 'chord.dart';
import 'note.dart';

class DetectionResult {
  final Chord chord;
  final double accuracy; // 0.0 – 100.0
  final Set<Note> detectedNotes;
  final Set<Note> matchedNotes; // green on fretboard
  final Set<Note> missingNotes; // red on fretboard
  final Set<Note> extraNotes; // amber on fretboard

  const DetectionResult({
    required this.chord,
    required this.accuracy,
    required this.detectedNotes,
    required this.matchedNotes,
    required this.missingNotes,
    required this.extraNotes,
  });

  bool get isPerfect => accuracy >= 95.0;
  bool get isGood => accuracy >= 75.0;
  bool get isPartial => accuracy >= 50.0;

  String get accuracyLabel {
    if (isPerfect) return 'Perfect!';
    if (isGood) return 'Good';
    if (isPartial) return 'Getting there';
    return 'Keep trying';
  }

  String get accuracyPercent => '${accuracy.round()}%';
}
