import 'dart:math';
import 'dart:typed_data';
import '../models/note.dart';

class DspService {
  final int sampleRate;
  final double silenceThreshold;
  final int maxPeaks;

  const DspService({
    this.sampleRate = 44100,
    this.silenceThreshold = 0.01,
    this.maxPeaks = 4,
  });

  Set<Note> detect(Uint8List bytes) {
    final samples = _decodePcm16(bytes);
    if (samples.length < 64) return {};
    if (_rms(samples) < silenceThreshold) return {};
    _applyHannWindow(samples);
    final spectrum = _fft(samples);
    final peaks = _pickPeaks(spectrum);
    return peaks.map((f) => Note.fromFrequency(f)).whereType<Note>().toSet();
  }

  List<double> _decodePcm16(Uint8List bytes) {
    final samples = <double>[];
    for (int i = 0; i + 1 < bytes.length; i += 2) {
      int raw = bytes[i] | (bytes[i + 1] << 8);
      if (raw >= 0x8000) raw -= 0x10000;
      samples.add(raw / 32768.0);
    }
    return samples;
  }

  double _rms(List<double> s) {
    if (s.isEmpty) return 0.0;
    return sqrt(s.fold(0.0, (a, v) => a + v * v) / s.length);
  }

  void _applyHannWindow(List<double> s) {
    final n = s.length;
    for (int i = 0; i < n; i++) {
      s[i] *= 0.5 * (1.0 - cos(2 * pi * i / (n - 1)));
    }
  }

  List<double> _fft(List<double> samples) {
    int n = 1;
    while (n < samples.length) {
      n <<= 1;
    }
    final real = List<double>.filled(n, 0.0);
    final imag = List<double>.filled(n, 0.0);
    for (int i = 0; i < samples.length; i++) {
      real[i] = samples[i];
    }

    // Bit-reversal
    int j = 0;
    for (int i = 1; i < n; i++) {
      int bit = n >> 1;
      while (j & bit != 0) {
        j ^= bit;
        bit >>= 1;
      }
      j ^= bit;
      if (i < j) {
        final tr = real[i];
        real[i] = real[j];
        real[j] = tr;
        final ti = imag[i];
        imag[i] = imag[j];
        imag[j] = ti;
      }
    }

    // Butterfly
    for (int len = 2; len <= n; len <<= 1) {
      final ang = 2 * pi / len;
      final wRe = cos(ang);
      final wIm = -sin(ang);
      for (int i = 0; i < n; i += len) {
        double cRe = 1.0, cIm = 0.0;
        for (int k = 0; k < len ~/ 2; k++) {
          final uRe = real[i + k], uIm = imag[i + k];
          final vRe =
              real[i + k + len ~/ 2] * cRe - imag[i + k + len ~/ 2] * cIm;
          final vIm =
              real[i + k + len ~/ 2] * cIm + imag[i + k + len ~/ 2] * cRe;
          real[i + k] = uRe + vRe;
          imag[i + k] = uIm + vIm;
          real[i + k + len ~/ 2] = uRe - vRe;
          imag[i + k + len ~/ 2] = uIm - vIm;
          final nRe = cRe * wRe - cIm * wIm;
          cIm = cRe * wIm + cIm * wRe;
          cRe = nRe;
        }
      }
    }

    final half = n ~/ 2;
    return List.generate(
      half,
      (i) => sqrt(real[i] * real[i] + imag[i] * imag[i]),
    );
  }

  List<double> _pickPeaks(List<double> spectrum) {
    final n = spectrum.length * 2;
    final freqRes = sampleRate / n;
    final int minBin = (60.0 / freqRes).round().clamp(1, spectrum.length - 2);
    final int maxBin = (1200.0 / freqRes).round().clamp(1, spectrum.length - 2);

    final candidates = <MapEntry<int, double>>[];
    for (int i = minBin; i <= maxBin; i++) {
      if (spectrum[i] > spectrum[i - 1] && spectrum[i] > spectrum[i + 1]) {
        candidates.add(MapEntry(i, spectrum[i]));
      }
    }
    candidates.sort((a, b) => b.value.compareTo(a.value));
    return candidates.take(maxPeaks).map((e) => e.key * freqRes).toList();
  }
}
