enum Instrument {
  guitar,
  bass,
  ukulele;

  String get displayName {
    switch (this) {
      case Instrument.guitar:
        return 'Guitar';
      case Instrument.bass:
        return 'Bass';
      case Instrument.ukulele:
        return 'Ukulele';
    }
  }

  int get stringCount {
    switch (this) {
      case Instrument.guitar:
        return 6;
      case Instrument.bass:
        return 4;
      case Instrument.ukulele:
        return 4;
    }
  }

  List<String> get openStringNames {
    switch (this) {
      case Instrument.guitar:
        return ['E', 'A', 'D', 'G', 'B', 'e'];
      case Instrument.bass:
        return ['E', 'A', 'D', 'G'];
      case Instrument.ukulele:
        return ['G', 'C', 'E', 'A'];
    }
  }

  String get jsonKey => name;
}
