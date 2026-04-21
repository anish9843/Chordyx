// ignore_for_file: constant_identifier_names

import 'dart:math' show log, pow;

enum Note {
  C,
  Cs,
  D,
  Ds,
  E,
  F,
  Fs,
  G,
  Gs,
  A,
  As,
  B;

  String get displayName {
    const names = [
      'C',
      'C#',
      'D',
      'D#',
      'E',
      'F',
      'F#',
      'G',
      'G#',
      'A',
      'A#',
      'B',
    ];
    return names[index];
  }

  double frequencyInOctave(int octave) {
    final int midi = index + (octave + 1) * 12;
    return 440.0 * pow(2, (midi - 69) / 12.0);
  }

  static Note? fromFrequency(double frequency) {
    if (frequency <= 0) return null;
    final double midiFloat = 12.0 * (log(frequency / 440.0) / log(2)) + 69;
    final int midi = midiFloat.round();
    if (midi < 0) return null;
    return Note.values[midi % 12];
  }

  static Note? fromString(String s) {
    switch (s.trim().toUpperCase()) {
      case 'C':
        return Note.C;
      case 'C#':
      case 'DB':
        return Note.Cs;
      case 'D':
        return Note.D;
      case 'D#':
      case 'EB':
        return Note.Ds;
      case 'E':
        return Note.E;
      case 'F':
        return Note.F;
      case 'F#':
      case 'GB':
        return Note.Fs;
      case 'G':
        return Note.G;
      case 'G#':
      case 'AB':
        return Note.Gs;
      case 'A':
        return Note.A;
      case 'A#':
      case 'BB':
        return Note.As;
      case 'B':
        return Note.B;
      default:
        return null;
    }
  }
}
