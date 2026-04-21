import 'chord_voicing.dart';
import 'instrument.dart';
import 'note.dart';

class Chord {
  final String name;
  final String symbol;
  final List<Note> notes;
  final String difficulty;
  final Instrument instrument;
  final List<ChordVoicing> voicings;

  const Chord({
    required this.name,
    required this.symbol,
    required this.notes,
    required this.difficulty,
    required this.instrument,
    required this.voicings,
  });

  ChordVoicing get primaryVoicing => voicings.first;
  bool containsNote(Note note) => notes.contains(note);

  factory Chord.fromJson(Map<String, dynamic> json, Instrument instrument) =>
      Chord(
        name: json['name'] as String,
        symbol: json['symbol'] as String,
        notes: (json['notes'] as List)
            .map((n) => Note.fromString(n as String)!)
            .toList(),
        difficulty: json['difficulty'] as String,
        instrument: instrument,
        voicings: (json['voicings'] as List)
            .map((v) => ChordVoicing.fromJson(v as Map<String, dynamic>))
            .toList(),
      );

  @override
  bool operator ==(Object other) =>
      other is Chord && name == other.name && instrument == other.instrument;

  @override
  int get hashCode => Object.hash(name, instrument);
}
