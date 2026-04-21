import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/instrument.dart';

final selectedInstrumentProvider = StateProvider<Instrument>(
  (ref) => Instrument.guitar,
);

final activeStringCountProvider = Provider<int>(
  (ref) => ref.watch(selectedInstrumentProvider).stringCount,
);
