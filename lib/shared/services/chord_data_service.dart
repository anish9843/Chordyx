import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/chord.dart';
import '../models/instrument.dart';

class ChordDataService {
  static Map<Instrument, List<Chord>>? _cache;

  static Future<Map<Instrument, List<Chord>>> loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/chords.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    _cache = {};
    for (final instrument in Instrument.values) {
      final list = json[instrument.jsonKey] as List? ?? [];
      _cache![instrument] = list
          .map((e) => Chord.fromJson(e as Map<String, dynamic>, instrument))
          .toList();
    }
    return _cache!;
  }

  static Future<List<Chord>> forInstrument(Instrument instrument) async {
    final all = await loadAll();
    return all[instrument] ?? [];
  }

  static Future<List<Chord>> byDifficulty(
    Instrument instrument,
    String difficulty,
  ) async {
    final chords = await forInstrument(instrument);
    return chords.where((c) => c.difficulty == difficulty).toList();
  }

  static Future<Chord?> findBySymbol(
    String symbol,
    Instrument instrument,
  ) async {
    final chords = await forInstrument(instrument);
    try {
      return chords.firstWhere(
        (c) => c.symbol.toLowerCase() == symbol.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<List<Chord>> randomChords(
    Instrument instrument, {
    int count = 5,
    String? difficulty,
  }) async {
    var chords = difficulty != null
        ? await byDifficulty(instrument, difficulty)
        : await forInstrument(instrument);
    chords = List.from(chords)..shuffle();
    return chords.take(count).toList();
  }

  static void clearCache() => _cache = null;
}
