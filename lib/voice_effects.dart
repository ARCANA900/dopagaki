import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Offline PCM16 WAV voice processing. Every parameter is independent.
class VoiceEffects {
  static Future<void> process({
    required String inputPath,
    required String outputPath,
    required Map<String, double> settings,
  }) async {
    final bytes = await File(inputPath).readAsBytes();
    if (bytes.length < 44 || String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF' || String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') {
      throw const FormatException('WAV形式ではありません');
    }
    final bd = ByteData.sublistView(bytes);
    var channels = 0, sampleRate = 0, bits = 0, dataOffset = -1, dataLength = 0, format = 0;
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
      } else if (id == 'data') { dataOffset = start; dataLength = size; break; }
      offset = start + size + (size.isOdd ? 1 : 0);
    }
    if (format != 1 || bits != 16 || channels < 1 || sampleRate < 8000 || dataOffset < 0) {
      throw const FormatException('16bit PCM WAVのみ対応しています');
    }
    final count = dataLength ~/ 2;
    final samples = List<double>.generate(count, (i) => bd.getInt16(dataOffset + i * 2, Endian.little) / 32768.0);
    final frames = count ~/ channels;
    double clamp(double x) => x.clamp(-1.0, 1.0).toDouble();
    double val(String key, [double fallback = 0]) => (settings[key] ?? fallback).toDouble();
    double tanh(double x) { final e = math.exp(2 * x); return (e - 1) / (e + 1); }

    // Pitch shift: cross-faded variable delay taps, preserving clip duration.
    final pitch = val('pitch');
    if (pitch.abs() > .05 && frames > 2) {
      final ratio = math.pow(2.0, pitch / 12).toDouble();
      final maxDelay = math.max(64, (sampleRate * .12).round()).toInt();
      final rings = List.generate(channels, (_) => List<double>.filled(maxDelay + 2, 0));
      final step = (ratio - 1).abs() / maxDelay;
      var phase = 0.0;
      for (var f = 0; f < frames; f++) {
        final p1 = phase, p2 = (phase + .5) % 1;
        final w1 = .5 - .5 * math.cos(2 * math.pi * phase);
        for (var ch = 0; ch < channels; ch++) {
          final i = f * channels + ch;
          final ring = rings[ch];
          final write = f % ring.length;
          final input = samples[i]; ring[write] = input;
          double tap(double p) {
            final delay = ratio >= 1 ? 1 + (1 - p) * maxDelay : 1 + p * maxDelay;
            var pos = write - delay;
            while (pos < 0) { pos += ring.length; }
            final lo = pos.floor() % ring.length, hi = (lo + 1) % ring.length, frac = pos - pos.floor();
            return ring[lo] * (1 - frac) + ring[hi] * frac;
          }
          samples[i] = clamp(tap(p1) * w1 + tap(p2) * (1 - w1));
        }
        phase += step;
        if (phase >= 1) phase -= phase.floorToDouble();
      }
    }

    // Brightness and vocal-tract resonance are separate spectral-shaping controls.
    final brightness = val('brightness').clamp(-1.0, 1.0).toDouble();
    final tract = val('vocal_tract').clamp(-1.0, 1.0).toDouble();
    final bass = val('bass').clamp(0.0, 1.0).toDouble();
    if (brightness != 0 || tract != 0 || bass > 0) {
      final low = List<double>.filled(channels, 0), body = List<double>.filled(channels, 0);
      final a1 = 2 * math.pi * 1800 / (sampleRate + 2 * math.pi * 1800);
      final a2 = 2 * math.pi * 520 / (sampleRate + 2 * math.pi * 520);
      for (var f = 0; f < frames; f++) { for (var ch = 0; ch < channels; ch++) {
        final i = f * channels + ch;
        final x = samples[i];
        low[ch] += a1 * (x - low[ch]); body[ch] += a2 * (x - body[ch]);
        final high = x - low[ch];
        final resonance = low[ch] - body[ch];
        samples[i] = clamp(x + high * brightness * 1.25 + resonance * tract * 1.35 + body[ch] * bass * .9);
      }}
    }

    // Echo uses a separate delayed feedback path.
    final echo = val('echo').clamp(0.0, 1.0).toDouble();
    if (echo > 0) {
      final delay = math.max(1, (sampleRate * .22).round()) * channels;
      final dry = List<double>.from(samples);
      for (var i = 0; i < count; i++) {
        var wet = 0.0;
        if (i >= delay) wet += samples[i - delay] * (.22 + echo * .42);
        if (i >= delay * 2) wet += samples[i - delay * 2] * echo * .16;
        samples[i] = clamp(dry[i] + wet);
      }
    }

    // Robot modulation and its wet/dry balance are independent parameters.
    final robotDepth = val('robot_depth').clamp(0.0, 1.0).toDouble();
    final robotMix = val('robot_mix').clamp(0.0, 1.0).toDouble();
    final distortion = val('distortion').clamp(0.0, 1.0).toDouble();
    final tremolo = val('tremolo').clamp(0.0, 1.0).toDouble();
    final radio = val('radio').clamp(0.0, 1.0).toDouble();
    final megaphone = val('megaphone').clamp(0.0, 1.0).toDouble();
    final bitcrush = val('bitcrush').clamp(0.0, 1.0).toDouble();
    final lowState = List<double>.filled(channels, 0), highState = List<double>.filled(channels, 0);
    final radioLowA = 2 * math.pi * 3400 / (sampleRate + 2 * math.pi * 3400);
    final radioHighA = 2 * math.pi * 300 / (sampleRate + 2 * math.pi * 300);
    final megaLowA = 2 * math.pi * 2800 / (sampleRate + 2 * math.pi * 2800);
    final megaHighA = 2 * math.pi * 500 / (sampleRate + 2 * math.pi * 500);
    final megaLow = List<double>.filled(channels, 0), megaHigh = List<double>.filled(channels, 0);
    for (var f = 0; f < frames; f++) { for (var ch = 0; ch < channels; ch++) {
      final i = f * channels + ch;
      final dry = samples[i];
      final carrier = math.sin(2 * math.pi * (28 + robotDepth * 85) * f / sampleRate);
      final robotWet = dry * ((1 - robotDepth) + robotDepth * carrier);
      var v = dry * (1 - robotMix) + robotWet * robotMix;
      if (tremolo > 0) v *= 1 - tremolo * .65 * (.5 + .5 * math.sin(2 * math.pi * 5.2 * f / sampleRate));
      if (radio > 0) {
        lowState[ch] += radioLowA * (v - lowState[ch]); highState[ch] += radioHighA * (v - highState[ch]);
        final band = lowState[ch] - highState[ch]; v = v * (1 - radio) + band * radio;
      }
      if (megaphone > 0) {
        megaLow[ch] += megaLowA * (v - megaLow[ch]); megaHigh[ch] += megaHighA * (v - megaHigh[ch]);
        final band = megaLow[ch] - megaHigh[ch]; v = v * (1 - megaphone) + band * megaphone;
      }
      if (distortion > 0) { final drive = 1 + distortion * 18; final shaped = tanh(v * drive) / tanh(drive); v = v * (1 - distortion) + shaped * distortion; }
      if (bitcrush > 0) { final bits = (16 - bitcrush * 11).round().clamp(3, 16); final levels = math.pow(2, bits).toDouble(); final crushed = (v * levels).round() / levels; v = v * (1 - bitcrush) + crushed * bitcrush; }
      samples[i] = clamp(v);
    }}

    // Chorus: modulated short delay blended with dry signal.
    final chorus = val('chorus').clamp(0.0, 1.0).toDouble();
    if (chorus > 0) {
      final dry = List<double>.from(samples);
      final maxDelay = (sampleRate * .028).round();
      for (var f = 0; f < frames; f++) {
        final delay = (sampleRate * (.012 + .008 * math.sin(2 * math.pi * .7 * f / sampleRate))).round().clamp(1, maxDelay).toInt();
        for (var ch = 0; ch < channels; ch++) {
          final i = f * channels + ch;
          final wet = f >= delay ? dry[(f - delay) * channels + ch] : 0.0;
          samples[i] = clamp(dry[i] * (1 - chorus * .35) + wet * chorus * .35);
        }
      }
    }

    // Reverb: independent multi-tap room/hall tail.
    final reverb = val('reverb').clamp(0.0, 1.0).toDouble();
    if (reverb > 0) {
      final dry = List<double>.from(samples);
      final taps = [(.031, .34), (.047, .25), (.071, .18), (.109, .12)];
      for (var f = 0; f < frames; f++) { for (var ch = 0; ch < channels; ch++) {
        var wet = 0.0;
        for (final tap in taps) { final d = (sampleRate * tap.$1).round(); if (f >= d) wet += dry[(f - d) * channels + ch] * tap.$2; }
        final i = f * channels + ch; samples[i] = clamp(dry[i] + wet * reverb);
      }}
    }

    final outDataLength = count * 2;
    final out = Uint8List(44 + outDataLength);
    final o = ByteData.sublistView(out);
    void putText(int at, String text) { for (var i = 0; i < text.length; i++) { out[at + i] = text.codeUnitAt(i); } }
    putText(0, 'RIFF'); o.setUint32(4, 36 + outDataLength, Endian.little);
    putText(8, 'WAVE'); putText(12, 'fmt '); o.setUint32(16, 16, Endian.little);
    o.setUint16(20, 1, Endian.little); o.setUint16(22, channels, Endian.little);
    o.setUint32(24, sampleRate, Endian.little); o.setUint32(28, sampleRate * channels * 2, Endian.little);
    o.setUint16(32, channels * 2, Endian.little); o.setUint16(34, 16, Endian.little);
    putText(36, 'data'); o.setUint32(40, outDataLength, Endian.little);
    for (var i = 0; i < count; i++) { o.setInt16(44 + i * 2, (clamp(samples[i]) * 32767).round(), Endian.little); }
    await File(outputPath).writeAsBytes(out, flush: true);
  }
}
