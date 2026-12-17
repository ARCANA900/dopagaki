import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Offline PCM16 WAV effects. API 24 compatible; no native DSP dependency.
class VoiceEffects {
  static Future<void> process({
    required String inputPath,
    required String outputPath,
    required Map<String, double> settings,
  }) async {
    final bytes = await File(inputPath).readAsBytes();
    if (bytes.length < 44 || String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF' ||
        String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') {
      throw const FormatException('WAV形式ではありません');
    }
    final bd = ByteData.sublistView(bytes);
    int channels = 0, sampleRate = 0, bits = 0, dataOffset = -1, dataLength = 0;
    var offset = 12;
    while (offset + 8 <= bytes.length) {
      final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final size = bd.getUint32(offset + 4, Endian.little);
      final start = offset + 8;
      if (id == 'fmt ' && size >= 16) {
        final format = bd.getUint16(start, Endian.little);
        channels = bd.getUint16(start + 2, Endian.little);
        sampleRate = bd.getUint32(start + 4, Endian.little);
        bits = bd.getUint16(start + 14, Endian.little);
        if (format != 1 || bits != 16) throw const FormatException('16bit PCM WAVのみ対応');
      } else if (id == 'data') {
        dataOffset = start;
        dataLength = math.min(size, bytes.length - start);
        break;
      }
      offset = start + size + (size.isOdd ? 1 : 0);
    }
    if (channels < 1 || sampleRate < 8000 || dataOffset < 0) {
      throw const FormatException('WAVヘッダーを読み取れません');
    }
    final count = dataLength ~/ 2;
    final samples = List<double>.generate(count, (i) => bd.getInt16(dataOffset + i * 2, Endian.little).toDouble() / 32768.0);
    final frameCount = count ~/ channels;
    double clamp(double v) => v.clamp(-1.0, 1.0).toDouble();
    double tanh(double v) { final e = math.exp(2 * v); return (e - 1) / (e + 1); }

    final echo = settings['echo'] ?? 0;
    if (echo > 0) {
      final delay = math.max(1, (sampleRate * 0.22).round() * channels);
      final feedback = 0.18 + echo * 0.48;
      for (var i = delay; i < count; i++) {
        samples[i] = clamp(samples[i] + samples[i - delay] * feedback);
      }
    }
    final robot = settings['robot'] ?? 0;
    final distortion = settings['distortion'] ?? 0;
    final vibrato = settings['vibrato'] ?? 0;
    final radio = settings['radio'] ?? 0;
    for (var frame = 0; frame < frameCount; frame++) {
      final mod = robot > 0 ? math.sin(2 * math.pi * 42 * frame / sampleRate) : 1.0;
      final vib = vibrato > 0 ? 1.0 + vibrato * 0.22 * math.sin(2 * math.pi * 5 * frame / sampleRate) : 1.0;
      for (var ch = 0; ch < channels; ch++) {
        final i = frame * channels + ch;
        var v = samples[i] * mod * vib;
        if (distortion > 0) {
          final drive = 1 + distortion * 18;
          v = tanh(v * drive) / tanh(drive);
        }
        if (radio > 0) {
          // Narrow-band/telephone character with a gentle quantized edge.
          final strength = radio.clamp(0.0, 1.0).toDouble();
          final q = (v * 18).round() / 18.0;
          v = v * (1 - strength) + q * strength;
        }
        samples[i] = clamp(v);
      }
    }

    final outDataLength = count * 2;
    final out = Uint8List(44 + outDataLength);
    final o = ByteData.sublistView(out);
    void putText(int at, String text) { for (var i = 0; i < text.length; i++) out[at + i] = text.codeUnitAt(i); }
    putText(0, 'RIFF'); o.setUint32(4, 36 + outDataLength, Endian.little); putText(8, 'WAVE');
    putText(12, 'fmt '); o.setUint32(16, 16, Endian.little); o.setUint16(20, 1, Endian.little);
    o.setUint16(22, channels, Endian.little); o.setUint32(24, sampleRate, Endian.little);
    o.setUint32(28, sampleRate * channels * 2, Endian.little); o.setUint16(32, channels * 2, Endian.little);
    o.setUint16(34, 16, Endian.little); putText(36, 'data'); o.setUint32(40, outDataLength, Endian.little);
    for (var i = 0; i < count; i++) {
      o.setInt16(44 + i * 2, (clamp(samples[i]) * 32767).round(), Endian.little);
    }
    await File(outputPath).writeAsBytes(out, flush: true);
  }
}
