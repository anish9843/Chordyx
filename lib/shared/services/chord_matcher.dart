import '../models/chord.dart';
import '../models/detection_result.dart';
import '../models/note.dart';

class ChordMatcher {
  final List<Chord> chords;
  final double extraNotePenalty;

  const ChordMatcher({required this.chords, this.extraNotePenalty = 10.0});

  DetectionResult? match(Set<Note> detectedNotes) {
    if (detectedNotes.isEmpty || chords.isEmpty) return null;

    DetectionResult? best;

    for (final chord in chords) {
      final expected = chord.notes.toSet();
      final matched = detectedNotes.intersection(expected);
      final missing = expected.difference(detectedNotes);
      final extra = detectedNotes.difference(expected);

      double score =
          (matched.length / expected.length) * 100.0 -
          (extra.length * extraNotePenalty);
      score = score.clamp(0.0, 100.0);

      final result = DetectionResult(
        chord: chord,
        accuracy: score,
        detectedNotes: detectedNotes,
        matchedNotes: matched,
        missingNotes: missing,
        extraNotes: extra,
      );

      if (best == null || result.accuracy > best.accuracy) best = result;
    }

    return best;
  }
}
