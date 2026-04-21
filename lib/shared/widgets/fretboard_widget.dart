import 'package:flutter/material.dart';
import '../../shared/models/chord.dart';
import '../../shared/models/detection_result.dart';
import 'fretboard_painter.dart';

class FretboardWidget extends StatelessWidget {
  final Chord chord;
  final DetectionResult? result;
  final double width;
  final double height;

  const FretboardWidget({
    super.key,
    required this.chord,
    this.result,
    this.width = 180,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size(width, height),
            painter: FretboardPainter(
              chord: chord,
              accuracyStates: result == null ? null : _buildStates(),
            ),
          ),
          if (result != null)
            Positioned(
              top: 0,
              right: 0,
              child: _AccuracyBadge(result: result!),
            ),
        ],
      ),
    );
  }

  Map<int, String> _buildStates() {
    final voicing = chord.primaryVoicing;
    final states = <int, String>{};
    for (int i = 0; i < voicing.frets.length; i++) {
      if (voicing.frets[i] < 0) continue;
      final note = chord.notes[i % chord.notes.length];
      if (result!.matchedNotes.contains(note)) {
        states[i] = 'matched';
      } else if (result!.missingNotes.contains(note)) {
        states[i] = 'missing';
      } else if (result!.extraNotes.isNotEmpty) {
        states[i] = 'extra';
      }
    }
    return states;
  }
}

class _AccuracyBadge extends StatelessWidget {
  final DetectionResult result;
  const _AccuracyBadge({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result.isPerfect
        ? const Color(0xFF34C759)
        : result.isGood
            ? const Color(0xFFFF9500)
            : const Color(0xFFFF3B30);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 6)],
      ),
      child: Text(
        result.accuracyPercent,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
