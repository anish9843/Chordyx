import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/chord.dart';
import '../../../shared/providers/instrument_provider.dart';
import '../../../shared/services/chord_data_service.dart';

final chordListProvider = FutureProvider<List<Chord>>((ref) async {
  final instrument = ref.watch(selectedInstrumentProvider);
  return ChordDataService.forInstrument(instrument);
});

final difficultyFilterProvider = StateProvider<String?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredChordsProvider = Provider<AsyncValue<List<Chord>>>((ref) {
  final chordsAsync = ref.watch(chordListProvider);
  final difficulty = ref.watch(difficultyFilterProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();

  return chordsAsync.whenData((chords) {
    var list = chords;
    if (difficulty != null) {
      list = list.where((c) => c.difficulty == difficulty).toList();
    }
    if (query.isNotEmpty) {
      list = list
          .where(
            (c) =>
                c.symbol.toLowerCase().contains(query) ||
                c.name.toLowerCase().contains(query),
          )
          .toList();
    }
    return list;
  });
});
