import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Multi-angle local 3D feasibility trial.
/// This first test builds an angle-switching turntable preview from user photos;
/// it does not infer a true mesh or run an image-to-3D AI model.
class Character3DTrialScreen extends StatefulWidget {
  const Character3DTrialScreen({super.key});

  @override
  State<Character3DTrialScreen> createState() => _Character3DTrialScreenState();
}

class _Character3DTrialScreenState extends State<Character3DTrialScreen> {
  static const _storageKey = 'dopagaki_3d_trial_images_v1';
  List<String> _images = [];
  int _viewIndex = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _images = prefs.getStringList(_storageKey) ?? [];
      _loading = false;
    });
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: false,
    );
    if (result == null) return;
    final paths = result.files
        .map((f) => f.path)
        .whereType<String>()
        .where((p) => p.isNotEmpty)
        .toList();
    if (paths.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, paths);
    if (!mounted) return;
    setState(() {
      _images = paths;
      _viewIndex = 0;
    });
  }

  Future<void> _clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (!mounted) return;
    setState(() {
      _images = [];
      _viewIndex = 0;
    });
  }

  void _dragUpdate(DragUpdateDetails details) {
    if (_images.length < 2) return;
    final delta = details.delta.dx;
    final steps = (delta / 18).round();
    if (steps == 0) return;
    setState(() {
      _viewIndex = (_viewIndex + steps) % _images.length;
      if (_viewIndex < 0) _viewIndex += _images.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasImages = _images.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFF10101A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF191927),
        title: const Text('複数角度 3D生成テスト'),
        actions: [
          IconButton(
            tooltip: '画像を追加',
            onPressed: _pickImages,
            icon: const Icon(Icons.add_photo_alternate),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '角度画像 ${_images.length}枚',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.photo_library, size: 16),
                          label: const Text('画像選択'),
                        ),
                        if (hasImages)
                          IconButton(
                            onPressed: _clear,
                            tooltip: '画像をクリア',
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.white70),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onHorizontalDragUpdate: _dragUpdate,
                      child: Center(
                        child: hasImages
                            ? _imageAt(_viewIndex)
                            : const Padding(
                                padding: EdgeInsets.all(24),
                                child: Text(
                                  '正面・左右・背面などの画像を複数選択してください。\n\n画像を左右にスワイプして角度を切り替える試作ビューです。',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.white70, height: 1.6),
                                ),
                              ),
                      ),
                    ),
                  ),
                  if (hasImages) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '表示 ${_viewIndex + 1} / ${_images.length}　・　左右スワイプで切替',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                    SizedBox(
                      height: 96,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.all(8),
                        itemCount: _images.length,
                        itemBuilder: (context, index) => GestureDetector(
                          onTap: () => setState(() => _viewIndex = index),
                          child: Container(
                            width: 70,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: index == _viewIndex
                                    ? const Color(0xFF00F0FF)
                                    : Colors.white24,
                                width: index == _viewIndex ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.file(
                              File(_images[index]),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.broken_image,
                                color: Colors.white54,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: const Color(0xFF252536),
                    child: const Text(
                      '試作段階：現在は複数画像の読み込み・保存・角度切替を確認します。'
                      '立体メッシュを自動生成するAI処理はまだ含まれていません。',
                      style: TextStyle(color: Colors.amberAccent, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _imageAt(int index) {
    if (index < 0 || index >= _images.length) {
      return const Icon(Icons.image_not_supported, color: Colors.white54);
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Image.file(
        File(_images[index]),
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Text(
          '画像ファイルを読み込めません。\nもう一度画像を選択してください。',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
