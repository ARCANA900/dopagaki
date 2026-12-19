import 'dart:io';
import 'package:flutter_audio_fx/flutter_audio_fx.dart';

/// Offline WAV processing using the Rust DSP engine.
/// The source recording is never modified; the processed result is a separate WAV.
class VoiceEffects {
  static Future<void> process({
    required String inputPath,
    required String outputPath,
    required Map<String, double> settings,
  }) async {
    if (!await File(inputPath).exists()) {
      throw FileSystemException('録音ファイルが見つかりません', inputPath);
    }

    final chain = <AudioEffect>[];
    final pitch = (settings['pitch'] ?? 0).clamp(-12.0, 12.0).toDouble();
    if (pitch.abs() >= 0.01) {
      chain.add(PitchShift(
        semitones: pitch,
        formantPreserve: (settings['formantPreserve'] ?? 1) >= 0.5,
      ));
    }

    final autoTune = (settings['autoTune'] ?? 0).clamp(0.0, 1.0).toDouble();
    final robot = (settings['robot'] ?? 0).clamp(0.0, 1.0).toDouble();
    final tuneAmount = autoTune > robot ? autoTune : robot;
    if (tuneAmount > 0.001) {
      chain.add(AutoTune(
        key: MusicalKey.C,
        scale: MusicalScale.chromatic,
        correctionSpeed: robot > 0.001 ? 0.0 : (1.0 - tuneAmount).clamp(0.0, 1.0).toDouble(),
        humanize: robot > 0.001 ? 0.0 : 0.04 * (1.0 - tuneAmount),
      ));
    }

    final bass = (settings['bass'] ?? 0).clamp(0.0, 1.0).toDouble();
    final radio = (settings['radio'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (bass > 0.001 || radio > 0.001) {
      chain.add(Equalizer(bands: [
        EqBand(freq: 120, gainDb: bass * 9 - radio * 8, q: 0.8),
        EqBand(freq: 320, gainDb: -radio * 5, q: 1.0),
        EqBand(freq: 1800, gainDb: radio * 2, q: 1.0),
        EqBand(freq: 4200, gainDb: -radio * 8, q: 0.9),
        EqBand(freq: 7500, gainDb: -radio * 12, q: 0.8),
      ]));
    }

    final noise = (settings['noiseSuppress'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (noise > 0.001) chain.add(NoiseSuppress(strength: noise));

    final deEsser = (settings['deEsser'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (deEsser > 0.001) {
      chain.add(DeEsser(amount: deEsser, frequencyHz: 5800, thresholdDb: -32));
    }

    final compressor = (settings['compressor'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (compressor > 0.001) {
      chain.add(Compressor(
        thresholdDb: -24 - compressor * 12,
        ratio: 1 + compressor * 5,
        attackMs: 12,
        releaseMs: 120,
        makeupGainDb: compressor * 3,
      ));
    }

    final echo = (settings['echo'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (echo > 0.001) {
      chain.add(DelayEffect(
        timeMs: 230,
        feedback: 0.12 + echo * 0.55,
        mix: echo * 0.55,
      ));
    }

    final reverb = (settings['reverb'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (reverb > 0.001) {
      chain.add(Reverb(
        roomSize: 0.25 + reverb * 0.7,
        damping: 0.45,
        mix: reverb * 0.55,
        preDelayMs: 12 + reverb * 35,
      ));
    }

    final doubler = (settings['doubler'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (doubler > 0.001) chain.add(Doubler(mix: doubler * 0.6, spread: 0.2 + doubler * 0.8));

    final chorus = (settings['vibrato'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (chorus > 0.001) chain.add(Chorus(rateHz: 1.2, depth: chorus, mix: chorus * 0.55));

    if (robot > 0.001) {
      chain.add(Chorus(rateHz: 5.5, depth: robot, mix: robot * 0.7));
    }

    final distortion = (settings['distortion'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (distortion > 0.001 || robot > 0.001) {
      chain.add(Distortion(
        drive: (distortion * 0.7 + robot * 0.35).clamp(0.0, 1.0).toDouble(),
        tone: 0.65,
        mix: (distortion * 0.6 + robot * 0.25).clamp(0.0, 0.85).toDouble(),
        distType: DistortionType.softClip,
      ));
    }

    final exciter = (settings['exciter'] ?? 0).clamp(0.0, 1.0).toDouble();
    if (exciter > 0.001) chain.add(Exciter(frequencyHz: 3200, drive: exciter, mix: exciter * 0.5));

    // Prevent peaks from clipping after several effects are combined.
    chain.add(Limiter(ceilingDb: -1.0));

    final engine = AudioFxEngine();
    var initialized = false;
    try {
      await engine.init();
      initialized = true;
      engine.setChain(chain);
      await engine.processFile(inputPath: inputPath, outputPath: outputPath);
      final output = File(outputPath);
      if (!await output.exists() || await output.length() <= 44) {
        throw const FormatException('加工後のWAVを作成できませんでした');
      }
    } finally {
      if (initialized) {
        try { await engine.stop(); } catch (_) {}
      }
    }
  }
}
