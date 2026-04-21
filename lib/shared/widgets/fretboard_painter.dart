import 'package:flutter/material.dart';
import '../../shared/models/chord.dart';
import '../../shared/models/chord_voicing.dart';

const _kGreen = Color(0xFF34C759);
const _kRed = Color(0xFFFF3B30);
const _kAmber = Color(0xFFFF9500);
const _kDot = Color(0xFFD4821A);

class FretboardPainter extends CustomPainter {
  final Chord chord;
  final ChordVoicing voicing;
  final Map<int, String>? accuracyStates;

  static const int _fretCount = 5;
  static const double _dotRadius = 10.0;
  static const double _nutWidth = 4.0;

  FretboardPainter({
    required this.chord,
    ChordVoicing? voicing,
    this.accuracyStates,
  }) : voicing = voicing ?? chord.primaryVoicing;

  @override
  void paint(Canvas canvas, Size size) {
    final strings = voicing.frets.length;
    final colGap = size.width / (strings - 1);
    final rowGap = size.height / (_fretCount + 1);
    final topY = rowGap;
    final bottomY = topY + rowGap * _fretCount;

    final playedFrets = voicing.frets.where((f) => f > 0);
    final minFret =
        playedFrets.isEmpty ? 1 : playedFrets.reduce((a, b) => a < b ? a : b);
    final fretOffset = (minFret > 1) ? minFret - 1 : 0;

    // Horizontal fret lines
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.5)
      ..strokeWidth = 1.0;
    for (int f = 0; f <= _fretCount; f++) {
      canvas.drawLine(
        Offset(0, topY + f * rowGap),
        Offset(size.width, topY + f * rowGap),
        gridPaint,
      );
    }

    // Vertical string lines
    final stringPaint = Paint()
      ..color = Colors.grey.withOpacity(0.7)
      ..strokeWidth = 1.5;
    for (int s = 0; s < strings; s++) {
      canvas.drawLine(
        Offset(s * colGap, topY),
        Offset(s * colGap, bottomY),
        stringPaint,
      );
    }

    // Nut or position number
    if (fretOffset == 0) {
      canvas.drawLine(
        Offset(0, topY),
        Offset(size.width, topY),
        Paint()
          ..color = Colors.grey.shade800
          ..strokeWidth = _nutWidth,
      );
    } else {
      final tp = TextPainter(
        text: TextSpan(
          text: '${fretOffset + 1}fr',
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width + 4, topY + rowGap * 0.3));
    }

    // Barre line
    if (voicing.barre != null) {
      final barreY = topY + (voicing.barre! - fretOffset - 0.5) * rowGap;
      canvas.drawLine(
        Offset(0, barreY),
        Offset(size.width, barreY),
        Paint()
          ..color = _dotColor(null).withOpacity(0.85)
          ..strokeWidth = _dotRadius * 1.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // Per-string markers
    for (int s = 0; s < strings; s++) {
      final fret = voicing.frets[s];
      final x = s * colGap;
      final state = accuracyStates?[s];

      if (fret == -1) {
        _drawX(canvas, Offset(x, topY - rowGap * 0.5));
      } else if (fret == 0) {
        _drawOpen(canvas, Offset(x, topY - rowGap * 0.5), state);
      } else {
        final y = topY + (fret - fretOffset - 0.5) * rowGap;
        _drawDot(canvas, Offset(x, y), state);
      }
    }
  }

  void _drawDot(Canvas canvas, Offset c, String? state) =>
      canvas.drawCircle(c, _dotRadius, Paint()..color = _dotColor(state));

  void _drawOpen(Canvas canvas, Offset c, String? state) => canvas.drawCircle(
        c,
        _dotRadius * 0.7,
        Paint()
          ..color = _dotColor(state)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );

  void _drawX(Canvas canvas, Offset c) {
    final p = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    const r = _dotRadius * 0.6;
    canvas.drawLine(c.translate(-r, -r), c.translate(r, r), p);
    canvas.drawLine(c.translate(r, -r), c.translate(-r, r), p);
  }

  Color _dotColor(String? state) {
    switch (state) {
      case 'matched':
        return _kGreen;
      case 'missing':
        return _kRed;
      case 'extra':
        return _kAmber;
      default:
        return _kDot;
    }
  }

  @override
  bool shouldRepaint(FretboardPainter old) =>
      old.voicing != voicing || old.accuracyStates != accuracyStates;
}
