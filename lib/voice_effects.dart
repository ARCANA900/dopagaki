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

    // Independent tone controls. Legacy formant remains accepted for old presets.
    final brightness = (settings['brightness'] ?? settings['formant'] ?? 0).clamp(-1.0, 1.0).toDouble();
    final resonance = (settings['resonance'] ?? ((settings['formant'] ?? 0) * 0.5)).clamp(-1.0, 1.0).toDouble();
    final bass = (settings['bass'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (brightness.abs() > .001 || resonance.abs() > .001 || bass > .001) {
      final lowState = List<double>.filled(channels, 0);
      final midState = List<double>.filled(channels, 0);
      final lowAlpha = 2 * math.pi * 260 / (sampleRate + 2 * math.pi * 260);
      final midAlpha = 2 * math.pi * 1500 / (sampleRate + 2 * math.pi * 1500);
      for (var frame = 0; frame < frameCount; frame++) {
        for (var ch = 0; ch < channels; ch++) {
          final i = frame * channels + ch;
          final x = samples[i];
          lowState[ch] += lowAlpha * (x - lowState[ch]);
          midState[ch] += midAlpha * (x - midState[ch]);
          final low = lowState[ch];
          final mid = midState[ch] - low;
          final high = x - midState[ch];
          samples[i] = clamp(x + high * brightness * 1.25 + mid * resonance * .85 + low * bass * .9);
        }
      }
    }

    // Echo: distinct discrete repeats.
    final echo = (settings['echo'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (echo > 0) {
      final delayFrames = math.max(1, (sampleRate * .22).round());
      final delay = delayFrames * channels;
      final feedback = .12 + echo * .42;
      for (var i = delay; i < count; i++) {
        samples[i] = clamp(samples[i] + samples[i - delay] * feedback);
      }
    }

    final robot = (settings['robot'] ?? 0).clamp(0.0, 1.0).toDouble();
    final robotMix = (settings['robotMix'] ?? (robot > 0 ? 1.0 : 0.0)).clamp(0.0, 1.0).toDouble();
    final distortion = (settings['distortion'] ?? 0).clamp(0.0, 1.0).toDouble();
    final tremolo = (settings['tremolo'] ?? settings['vibrato'] ?? 0).clamp(0.0, 1.0).toDouble();
    final radio = (settings['radio'] ?? 0).clamp(0.0, 1.0).toDouble();
    final chorus = (settings['chorus'] ?? 0).clamp(0.0, 1.0).toDouble();
    final reverb = (settings['reverb'] ?? 0).clamp(0.0, 1.0).toDouble();
    final megaphone = (settings['megaphone'] ?? 0).clamp(0.0, 1.0).toDouble();
    final bitcrush = (settings['bitcrush'] ?? settings['radio'] ?? 0).clamp(0.0, 1.0).toDouble();

    final radioLowState = List<double>.filled(channels, 0);
    final radioHighState = List<double>.filled(channels, 0);
    final phoneLowState = List<double>.filled(channels, 0);
    final phoneHighState = List<double>.filled(channels, 0);
    final radioLowAlpha = 2 * math.pi * 3400 / (sampleRate + 2 * math.pi * 3400);
    final radioHighAlpha = 2 * math.pi * 300 / (sampleRate + 2 * math.pi * 300);
    final phoneLowAlpha = 2 * math.pi * 2600 / (sampleRate + 2 * math.pi * 2600);
    final phoneHighAlpha = 2 * math.pi * 650 / (sampleRate + 2 * math.pi * 650);
    final chorusDelay = math.max(1, (sampleRate * .018).round()) * channels;
    final reverbDelay = math.max(1, (sampleRate * .075).round()) * channels;
    final chorusBuffer = List<double>.filled(chorusDelay + 1, 0);
    final reverbBuffer = List<double>.filled(reverbDelay + 1, 0);

    for (var frame = 0; frame < frameCount; frame++) {
      final robotWave = math.sin(2 * math.pi * 42 * frame / sampleRate);
      final tremoloWave = 1.0 - tremolo * .45 * (0.5 + .5 * math.sin(2 * math.pi * 5 * frame / sampleRate));
      for (var ch = 0; ch < channels; ch++) {
        final i = frame * channels + ch;
        final dry = samples[i];
        final robotSignal = dry * ((1 - robot) + robot * robotWave);
        var v = dry * (1 - robotMix) + robotSignal * robotMix;
        v *= tremoloWave;

        if (chorus > 0) {
          final read = (i - chorusDelay + chorusBuffer.length) % chorusBuffer.length;
          final delayed = chorusBuffer[read];
          chorusBuffer[i % chorusBuffer.length] = v;
          v = v * (1 - chorus * .35) + delayed * chorus * .35;
        }
        if (reverb > 0) {
          final read = (i - reverbDelay + reverbBuffer.length) % reverbBuffer.length;
          final delayed = reverbBuffer[read];
          reverbBuffer[i % reverbBuffer.length] = v + delayed * .55;
          v += delayed * reverb * .55;
        }
        if (radio > 0) {
          radioLowState[ch] += radioLowAlpha * (v - radioLowState[ch]);
          radioHighState[ch] += radioHighAlpha * (v - radioHighState[ch]);
          final bandLimited = radioLowState[ch] - radioHighState[ch];
          v = v * (1 - radio) + bandLimited * radio;
        }
        if (megaphone > 0) {
          phoneLowState[ch] += phoneLowAlpha * (v - phoneLowState[ch]);
          phoneHighState[ch] += phoneHighAlpha * (v - phoneHighState[ch]);
          final bandLimited = phoneLowState[ch] - phoneHighState[ch];
          v = v * (1 - megaphone) + bandLimited * megaphone;
        }
        if (distortion > 0) {
          final drive = 1 + distortion * 18;
          v = v * (1 - distortion * .55) + tanh(v * drive) / tanh(drive) * distortion * .55;
        }
        if (bitcrush > 0) {
          final levels = 256 - bitcrush * 248;
          final crushed = (v * levels).round() / levels;
          v = v * (1 - bitcrush) + crushed * bitcrush;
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
