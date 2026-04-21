import 'package:flutter/foundation.dart' show listEquals;

class ChordVoicing {
  final List<int> frets;
  final List<int> fingers;
  final int? barre;

  const ChordVoicing({required this.frets, required this.fingers, this.barre});

  factory ChordVoicing.fromJson(Map<String, dynamic> json) => ChordVoicing(
    frets: List<int>.from(json['frets'] as List),
    fingers: List<int>.from(json['fingers'] as List),
    barre: json['barre'] as int?,
  );

  @override
  bool operator ==(Object other) =>
      other is ChordVoicing &&
      listEquals(frets, other.frets) &&
      listEquals(fingers, other.fingers) &&
      barre == other.barre;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(frets), Object.hashAll(fingers), barre);
}
