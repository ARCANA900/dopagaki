import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 複数角度の写真を連続して切り替え、回転するフィギュアのように鑑賞する疑似3Dビュー。
/// 写真から実際のポリゴンメッシュを復元する機能ではありません。
class Figure3DScreen extends StatefulWidget {
  const Figure3DScreen({super.key});

  @override
  State<Figure3DScreen> createState() => _Figure3DScreenState();
}

class _Figure3DScreenState extends State<Figure3DScreen> {
  static const _storageKey = 'dopagaki_figure_multiview_images_v2';
  static const _maxImages = 36;

  List<String> _images = [];
  int _viewIndex = 0;
  bool _loading = true;
  bool _working = false;
  double _dragRemainder = 0;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadSavedImages();
  }

  Future<void> _loadSavedImages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_storageKey) ?? <String>[];
      final existing = saved.where((path) => File(path).existsSync()).toList();
      if (!mounted) return;
      setState(() {
        _images = existing;
        _loading = false;
        if (saved.length != existing.length) {
          _message = '一部の画像が見つからなかったため、表示対象から除外しました。';
        }
      });
      if (saved.length != existing.length) await prefs.setStringList(_storageKey, existing);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _message = '保存画像を読み込めませんでした：$e';
      });
    }
  }

  Future<void> _pickImages() async {
    if (_working) return;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return;

    setState(() {
      _working = true;
      _message = '選択した写真を取り込んでいます…';
    });
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imageDir = Directory('${appDir.path}/figure_multiview');
      if (!await imageDir.exists()) await imageDir.create(recursive: true);

      final copied = <String>[];
      for (var i = 0; i < result.files.length && copied.length < _maxImages; i++) {
        final path = result.files[i].path;
        if (path == null || path.isEmpty) continue;
        final source = File(path);
        if (!await source.exists()) continue;
        final extension = _extensionOf(result.files[i].name);
        final destination = File(
          '${imageDir.path}/view_${DateTime.now().microsecondsSinceEpoch}_$i$extension',
        );
        await source.copy(destination.path);
        copied.add(destination.path);
      }

      if (copied.isEmpty) throw Exception('写真を端末内に取り込めませんでした。');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey, copied);
      if (!mounted) return;
      setState(() {
        _images = copied;
        _viewIndex = 0;
        _message = copied.length < 2
            ? '写真を1枚取り込みました。複数角度の写真を選ぶと、回転表示できます。'
            : '${copied.length}枚の写真を取り込みました。左右にドラッグしてフィギュアを回転できます。';
      });
    } catch (e) {
      if (mounted) setState(() => _message = '写真を取り込めませんでした：$e');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  String _extensionOf(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return '.jpg';
    final ext = name.substring(dot).toLowerCase();
    return RegExp(r'^\.(jpg|jpeg|png|webp|gif|bmp|heic)$').hasMatch(ext)
        ? ext
        : '.jpg';
  }

  Future<void> _clearImages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (!mounted) return;
    setState(() {
      _images = [];
      _viewIndex = 0;
      _message = '写真をクリアしました。';
    });
  }

  void _moveView(int steps) {
    if (_images.length < 2 || steps == 0) return;
    setState(() => _viewIndex = (_viewIndex + steps) % _images.length);
    if (_viewIndex < 0) _viewIndex += _images.length;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_images.length < 2) return;
    _dragRemainder += details.delta.dx;
    final steps = (_dragRemainder / 22).truncate();
    if (steps != 0) {
      _dragRemainder -= steps * 22;
      _moveView(-steps);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImages = _images.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFF10101A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF191927),
        title: const Text('3Dフィギュア化'),
        actions: [
          if (hasImages)
            IconButton(
              tooltip: '写真をクリア',
              onPressed: _working ? null : _clearImages,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: _onDragUpdate,
                      child: Center(
                        child: hasImages
                            ? Padding(
                                padding: const EdgeInsets.all(12),
                                child: Image.file(
                                  File(_images[_viewIndex]),
                                  key: ValueKey(_images[_viewIndex]),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text(
                                    'この写真を表示できません。別の写真を選択してください。',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ),
                              )
                            : const Padding(
                                padding: EdgeInsets.all(28),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.view_in_ar, size: 76, color: Color(0xFF00D8E8)),
                                    SizedBox(height: 20),
                                    Text(
                                      '複数角度の写真から\n回転して鑑賞できるフィギュアを作成',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, height: 1.5),
                                    ),
                                    SizedBox(height: 14),
                                    Text(
                                      '正面・斜め・側面・背面など、同じ対象を角度を変えて撮影した写真を選択してください。',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white70, height: 1.5),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
                  if (hasImages) ...[
                    Text(
                      '角度 ${_viewIndex + 1} / ${_images.length}  ・ 左右にドラッグして回転',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    SizedBox(
                      height: 88,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        itemCount: _images.length,
                        itemBuilder: (context, index) => GestureDetector(
                          onTap: () => setState(() => _viewIndex = index),
                          child: Container(
                            width: 64,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: index == _viewIndex ? const Color(0xFF00D8E8) : Colors.white24,
                                width: index == _viewIndex ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.file(File(_images[index]), fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                      child: Text(_message!, textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF9FEAF0), fontSize: 12)),
                    ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    color: const Color(0xFF191927),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _working ? null : _pickImages,
                            icon: _working
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.add_photo_alternate_outlined),
                            label: Text(_working ? '写真を取り込み中…' : hasImages ? '角度写真を選び直す' : '複数の写真を選択してフィギュア化'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF00B8C8),
                              foregroundColor: const Color(0xFF07151A),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'これは複数写真を角度順に切り替える疑似3D表示です。実際の立体メッシュや360度形状を復元するものではありません。',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
