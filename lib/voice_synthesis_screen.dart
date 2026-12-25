import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voicevox_flutter/voicevox_flutter.dart';

class VoiceSynthesisResult {
  final String filePath;
  final String title;
  final int durationMs;
  final String creditText;

  const VoiceSynthesisResult({
    required this.filePath,
    required this.title,
    required this.durationMs,
    required this.creditText,
  });
}

class VoiceSynthesisScreen extends StatefulWidget {
  const VoiceSynthesisScreen({super.key});

  @override
  State<VoiceSynthesisScreen> createState() => _VoiceSynthesisScreenState();
}

class _VoiceSynthesisScreenState extends State<VoiceSynthesisScreen> {
  final TextEditingController _textController = TextEditingController();
  final AudioPlayer _player = AudioPlayer();
  Voicevox? _voicevox;
  List<dynamic> _models = [];
  String? _selectedModelId;
  int? _selectedStyleId;
  String _status = '音声合成エンジンを準備しています…';
  bool _busy = false;
  String? _outputPath;
  int _durationMs = 0;
  String _outputTitle = '';
  String _creditText = '';

  dynamic get _selectedModel {
    for (final model in _models) {
      if (model.id == _selectedModelId) return model;
    }
    return null;
  }

  List<({String label, int id, String creditText})> get _availableStyles {
    final model = _selectedModel;
    if (model == null) return [];
    final result = <({String label, int id, String creditText})>[];
    for (final character in model.characters) {
      for (final style in character.talkStyles) {
        result.add((
          label: '${character.name}・${style.name}',
          id: style.id as int,
          creditText: character.creditText as String,
        ));
      }
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final engine = await Voicevox.create(
        onDictionaryProgress: (progress) {
          if (!mounted) return;
          setState(() {
            _status = progress == null
                ? '音声辞書をダウンロードしています…'
                : '音声辞書を準備中 ${(progress * 100).toStringAsFixed(0)}%';
          });
        },
      );
      if (!mounted) {
        await engine.dispose();
        return;
      }
      final models = engine.listModels();
      setState(() {
        _voicevox = engine;
        _models = models;
        _status = models.isEmpty ? '利用できる音声モデルがありません。' : 'キャラクターを選択してください。';
        if (models.isNotEmpty) {
          _selectedModelId = models.first.id as String;
          _selectFirstStyle();
        }
      });
    } catch (e) {
      if (mounted) setState(() => _status = '音声合成エンジンの初期化に失敗しました: $e');
    }
  }

  void _selectFirstStyle() {
    final styles = _availableStyles;
    _selectedStyleId = styles.isEmpty ? null : styles.first.id;
  }

  Future<bool> _confirmModelTerms(dynamic model) async {
    final characters = model.characters.map((c) => c.name as String).join('、');
    final credits = model.characters
        .map((c) => c.creditText as String)
        .where((s) => s.isNotEmpty)
        .toSet()
        .join('\n');
    final characterTerms = model.characters
        .map((c) => '${c.name}: ${c.termsURL}')
        .join('\n');
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('音声モデルの利用規約'),
        content: SingleChildScrollView(
          child: Text(
            'このモデルに含まれるキャラクター: $characters\n\n'
            '音声モデルおよび各キャラクターの利用規約を確認してください。'
            '利用する場合は同意が必要です。\n\n'
            'VOICEVOX音声モデル規約: ${_voicevox!.termsURL}\n'
            '$characterTerms\n\n'
            '生成音声のクレジット表記:\n$credits',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('同意しない'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('確認して同意する'),
          ),
        ],
      ),
    );
    return accepted == true;
  }

  Future<bool> _ensureModelDownloaded(dynamic model) async {
    final engine = _voicevox;
    if (engine == null) return false;
    if (!engine.isLicenseAccepted(model.id as String)) {
      final accepted = await _confirmModelTerms(model);
      if (!accepted) return false;
      await engine.acceptLicense(model.id as String);
    }
    if (!(model.isDownloaded as bool)) {
      if (mounted) setState(() => _status = '音声モデルをダウンロードしています…');
      await engine.downloadModel(model.id as String);
      _models = engine.listModels();
    }
    return true;
  }

  Future<void> _synthesize() async {
    final text = _textController.text.trim();
    final model = _selectedModel;
    final matchingStyles = _availableStyles.where((s) => s.id == _selectedStyleId).toList();
    final style = matchingStyles.isEmpty ? null : matchingStyles.first;
    if (text.isEmpty || model == null || style == null || _busy) return;
    if (text.length > 500) {
      setState(() => _status = '文章は500文字以内にしてください。');
      return;
    }
    setState(() {
      _busy = true;
      _status = '音声を合成しています…';
    });
    try {
      final ready = await _ensureModelDownloaded(model);
      if (!ready) {
        if (mounted) setState(() => _status = '利用規約への同意が必要です。');
        return;
      }
      final wav = await _voicevox!.synthesis(
        text,
        modelId: model.id as String,
        styleId: style.id,
      );
      final dir = await getApplicationDocumentsDirectory();
      final voiceDir = Directory('${dir.path}/my_voice');
      if (!await voiceDir.exists()) await voiceDir.create(recursive: true);
      final nextPath = '${voiceDir.path}/synth_${DateTime.now().millisecondsSinceEpoch}.wav';
      await File(nextPath).writeAsBytes(wav, flush: true);
      await _player.stop();
      await _player.setFilePath(nextPath);
      final duration = _player.duration?.inMilliseconds ?? 0;
      final oldPath = _outputPath;
      _outputPath = nextPath;
      _durationMs = duration;
      _outputTitle = style.label;
      _creditText = style.creditText;
      if (oldPath != null && oldPath != nextPath) {
        try { await File(oldPath).delete(); } catch (_) {}
      }
      if (mounted) {
        setState(() => _status = '合成できました。音声を確認してください。');
        unawaited(_player.play());
      }
    } on VoicevoxException catch (e) {
      if (mounted) setState(() => _status = '音声合成に失敗しました: ${e.message}');
    } catch (e) {
      if (mounted) setState(() => _status = '音声合成に失敗しました: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _useVoice() async {
    final path = _outputPath;
    if (path == null || !await File(path).exists()) return;
    await _player.stop();
    if (!mounted) return;
    Navigator.pop(
      context,
      VoiceSynthesisResult(
        filePath: path,
        title: _outputTitle,
        durationMs: _durationMs,
        creditText: _creditText,
      ),
    );
    _outputPath = null;
  }

  @override
  void dispose() {
    _textController.dispose();
    _player.dispose();
    final engine = _voicevox;
    if (engine != null) unawaited(engine.dispose());
    final path = _outputPath;
    if (path != null) {
      // The caller takes ownership only when _useVoice closes this screen.
      // Otherwise remove the uncommitted preview file.
      unawaited(File(path).delete());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = _selectedModel;
    final styles = _availableStyles;
    final matchingStyles = styles.where((s) => s.id == _selectedStyleId).toList();
    final selectedStyle = matchingStyles.isEmpty ? null : matchingStyles.first;
    return Scaffold(
      backgroundColor: const Color(0xFF101018),
      appBar: AppBar(
        title: const Text('音声合成'),
        backgroundColor: const Color(0xFF151522),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('セリフを入力', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              minLines: 3,
              maxLines: 6,
              maxLength: 500,
              decoration: const InputDecoration(
                hintText: 'ここに喋らせたい文章を入力',
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            const Text('音声モデル', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedModelId,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: _models.map<DropdownMenuItem<String>>((m) => DropdownMenuItem<String>(
                value: m.id as String,
                child: Text((m.characters.map((c) => c.name as String).join('・')), overflow: TextOverflow.ellipsis),
              )).toList(),
              onChanged: _busy ? null : (value) async {
                final oldPath = _outputPath;
                setState(() {
                  _selectedModelId = value;
                  _selectFirstStyle();
                  _outputPath = null;
                  _durationMs = 0;
                });
                if (oldPath != null) {
                  try { await File(oldPath).delete(); } catch (_) {}
                }
              },
            ),
            const SizedBox(height: 14),
            const Text('キャラクター・声質', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<int>(
              value: styles.any((s) => s.id == _selectedStyleId) ? _selectedStyleId : null,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: styles.map((s) => DropdownMenuItem<int>(value: s.id, child: Text(s.label))).toList(),
              onChanged: _busy ? null : (value) => setState(() => _selectedStyleId = value),
            ),
            if (selectedStyle != null) ...[
              const SizedBox(height: 8),
              Text('クレジット表記：${selectedStyle.creditText}', style: const TextStyle(color: Colors.cyanAccent, fontSize: 12)),
            ],
            const SizedBox(height: 16),
            Text(_status, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _busy || styles.isEmpty ? null : _synthesize,
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome),
              label: Text(_busy ? '処理中…' : '合成して視聴'),
            ),
            if (_outputPath != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _busy ? null : () async {
                  await _player.stop();
                  await _player.seek(Duration.zero);
                  unawaited(_player.play());
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('もう一度視聴'),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _busy ? null : _useVoice,
                child: const Text('この音声を使う'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
