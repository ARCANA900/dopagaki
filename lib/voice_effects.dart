import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Offline PCM16 WAV voice processing. Keeps the original recording untouched.
class VoiceEffects {
  static Future<void> process({
    required String inputPath,
    required String outputPath,
    required Map<String, double> settings,
  }) async {
    final bytes = await File(inputPath).readAsBytes();
    if (bytes.length < 44 ||
        String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF' ||
        String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') {
      throw const FormatException('WAV形式ではありません');
    }
    final bd = ByteData.sublistView(bytes);
    var channels = 0;
    var sampleRate = 0;
    var bits = 0;
    var dataOffset = -1;
    var dataLength = 0;
    var format = 0;
    var offset = 12;
    while (offset + 8 <= bytes.length) {
      final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final size = bd.getUint32(offset + 4, Endian.little);
      final start = offset + 8;
      if (start + size > bytes.length) break;
      if (id == 'fmt ' && size >= 16) {
        format = bd.getUint16(start, Endian.little);
        channels = bd.getUint16(start + 2, Endian.little);
        sampleRate = bd.getUint32(start + 4, Endian.little);
        bits = bd.getUint16(start + 14, Endian.little);
      } else if (id == 'data') {
        dataOffset = start;
        dataLength = size;
        break;
      }
      offset = start + size + (size.isOdd ? 1 : 0);
    }
    if (format != 1 || bits != 16 || channels < 1 || sampleRate < 8000 || dataOffset < 0) {
      throw const FormatException('16bit PCM WAVのみ対応しています');
    }
    final count = dataLength ~/ 2;
    final samples = List<double>.generate(count,
        (i) => bd.getInt16(dataOffset + i * 2, Endian.little) / 32768.0,
        growable: false);
    final frameCount = count ~/ channels;
    double clamp(double v) => v.clamp(-1.0, 1.0).toDouble();
    double tanh(double v) {
      final e = math.exp(2 * v);
      return (e - 1) / (e + 1);
    }

    // Pitch shift with two cross-faded delay taps. Duration remains unchanged.
    final semitones = (settings['pitch'] ?? 0).clamp(-12.0, 12.0).toDouble();
    if (semitones.abs() > 0.05 && frameCount > 2) {
      final ratio = math.pow(2.0, semitones / 12.0).toDouble();
      final maxDelay = math.max(64, (sampleRate * 0.12).round()).toInt();
      final ring = List<List<double>>.generate(channels, (_) => List<double>.filled(maxDelay + 2, 0));
      final phaseStep = (ratio - 1).abs() / maxDelay;
      var phase = 0.0;
      for (var frame = 0; frame < frameCount; frame++) {
        final p1 = phase;
        final p2 = (phase + 0.5) % 1.0;
        final w1 = 0.5 - 0.5 * math.cos(2 * math.pi * phase);
        final w2 = 1.0 - w1;
        for (var ch = 0; ch < channels; ch++) {
          final i = frame * channels + ch;
          final input = samples[i];
          final buf = ring[ch];
          final write = frame % buf.length;
          buf[write] = input;
          double readTap(double p) {
            final delay = ratio >= 1
                ? 1.0 + (1.0 - p) * maxDelay
                : 1.0 + p * maxDelay;
            var pos = write - delay;
            while (pos < 0) pos += buf.length;
            final lo = pos.floor() % buf.length;
            final hi = (lo + 1) % buf.length;
            final frac = pos - pos.floor();
            return buf[lo] * (1 - frac) + buf[hi] * frac;
          }
          samples[i] = clamp(readTap(p1) * w1 + readTap(p2) * w2);
        }
        phase += phaseStep;
        if (phase >= 1) phase -= phase.floorToDouble();
      }
    }

    // Formant/timbre approximation: spectral tilt. This is not LPC formant
    // relocation, but it makes high-pitch presets brighter and low presets warmer.
    final formant = (settings['formant'] ?? 0).clamp(-1.0, 1.0).toDouble();
    final bass = (settings['bass'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (formant.abs() > 0.001 || bass > 0.001) {
      final lowState = List<double>.filled(channels, 0);
      final alpha = 2 * math.pi * 900 / (sampleRate + 2 * math.pi * 900);
      for (var frame = 0; frame < frameCount; frame++) {
        for (var ch = 0; ch < channels; ch++) {
          final i = frame * channels + ch;
          final x = samples[i];
          lowState[ch] += alpha * (x - lowState[ch]);
          final high = x - lowState[ch];
          samples[i] = clamp(x + high * formant * 1.6 + lowState[ch] * bass * 0.8);
        }
      }
    }

    final echo = (settings['echo'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (echo > 0) {
      final delay = math.max(1, (sampleRate * 0.22).round() * channels).toInt();
      final feedback = 0.18 + echo * 0.48;
      for (var i = delay; i < count; i++) {
        samples[i] = clamp(samples[i] + samples[i - delay] * feedback);
      }
    }
    final robot = (settings['robot'] ?? 0).clamp(0.0, 1.0).toDouble();
    final distortion = (settings['distortion'] ?? 0).clamp(0.0, 1.0).toDouble();
    final vibrato = (settings['vibrato'] ?? 0).clamp(0.0, 1.0).toDouble();
    final radio = (settings['radio'] ?? 0).clamp(0.0, 1.0).toDouble();
    final radioLowState = List<double>.filled(channels, 0);
    final radioHighState = List<double>.filled(channels, 0);
    final radioLowAlpha = 2 * math.pi * 3400 / (sampleRate + 2 * math.pi * 3400);
    final radioHighAlpha = 2 * math.pi * 300 / (sampleRate + 2 * math.pi * 300);
    for (var frame = 0; frame < frameCount; frame++) {
      final robotWave = math.sin(2 * math.pi * 42 * frame / sampleRate);
      final mod = robot > 0 ? (1 - robot) + robot * robotWave : 1.0;
      final vib = vibrato > 0 ? 1.0 + vibrato * 0.22 * math.sin(2 * math.pi * 5 * frame / sampleRate) : 1.0;
      for (var ch = 0; ch < channels; ch++) {
        final i = frame * channels + ch;
        var v = samples[i] * mod * vib;
        if (radio > 0) {
          radioLowState[ch] += radioLowAlpha * (v - radioLowState[ch]);
          radioHighState[ch] += radioHighAlpha * (v - radioHighState[ch]);
          final bandLimited = radioLowState[ch] - radioHighState[ch];
          v = v * (1 - radio) + bandLimited * radio;
        }
        if (distortion > 0) {
          final drive = 1 + distortion * 18;
          v = tanh(v * drive) / tanh(drive);
        }
        if (radio > 0) {
          final q = (v * 18).round() / 18.0;
          v = v * (1 - radio) + q * radio;
        }
        samples[i] = clamp(v);
      }
    }

    final outDataLength = count * 2;
    final out = Uint8List(44 + outDataLength);
    final o = ByteData.sublistView(out);
    void putText(int at, String text) {
      for (var i = 0; i < text.length; i++) { out[at + i] = text.codeUnitAt(i); }
    }
    putText(0, 'RIFF'); o.setUint32(4, 36 + outDataLength, Endian.little);
    putText(8, 'WAVE'); putText(12, 'fmt ');
    o.setUint32(16, 16, Endian.little); o.setUint16(20, 1, Endian.little);
    o.setUint16(22, channels, Endian.little); o.setUint32(24, sampleRate, Endian.little);
    o.setUint32(28, sampleRate * channels * 2, Endian.little);
    o.setUint16(32, channels * 2, Endian.little); o.setUint16(34, 16, Endian.little);
    putText(36, 'data'); o.setUint32(40, outDataLength, Endian.little);
    for (var i = 0; i < count; i++) {
      o.setInt16(44 + i * 2, (clamp(samples[i]) * 32767).round(), Endian.little);
    }
    await File(outputPath).writeAsBytes(out, flush: true);
  }
}
