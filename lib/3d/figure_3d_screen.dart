import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Imports textured GLB models created with external 3D tools and provides a
/// shared local viewer/library. Texture generation itself is performed by the
/// authoring tool; this screen does not pretend to generate a full-body UV map.
class Figure3DScreen extends StatefulWidget {
  const Figure3DScreen({super.key});

  @override
  State<Figure3DScreen> createState() => _Figure3DScreenState();
}

class _Figure3DScreenState extends State<Figure3DScreen> {
  static const _storageKey = 'dopagaki_3d_figure_library_v2';
  final _nameController = TextEditingController();
  List<Map<String, dynamic>> _projects = [];
  String? _activePath;
  String? _activeId;
  String? _status;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadProjects() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      final loaded = raw == null
          ? <Map<String, dynamic>>[]
          : (jsonDecode(raw) as List)
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .where((item) => item['path'] is String)
              .toList();
      final existing = <Map<String, dynamic>>[];
      for (final item in loaded) {
        if (await File(item['path'] as String).exists()) existing.add(item);
      }
      if (!mounted) return;
      setState(() {
        _projects = existing;
        _busy = false;
      });
      if (existing.length != loaded.length) await _persist();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = '保存済みモデルを読み込めませんでした: $e';
      });
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_projects));
  }

  Future<void> _importGlb() async {
    if (_busy) return;
    try {
      // Android providers do not consistently support FileType.custom filters.
      // Use the platform's unrestricted picker, then validate the selected name.
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: false,
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      final pickedName = result.files.single.name;
      if (!pickedName.toLowerCase().endsWith('.glb')) {
        setState(() => _status = 'GLB形式のファイルを選択してください。');
        return;
      }
      final sourcePath = result.files.single.path;
      if (sourcePath == null || sourcePath.isEmpty) {
        setState(() => _status = '選択したファイルを開けませんでした。');
        return;
      }

      setState(() {
        _busy = true;
        _status = '3Dモデルを取り込んでいます…';
      });
      final source = File(sourcePath);
      if (!await source.exists() || await source.length() < 20) {
        throw const FormatException('GLBファイルが空か、読み込めません。');
      }
      final header = await source.open(mode: FileMode.read);
      final magic = await header.read(4);
      await header.close();
      if (magic.length != 4 || magic[0] != 0x67 || magic[1] != 0x6C ||
          magic[2] != 0x54 || magic[3] != 0x46) {
        throw const FormatException('GLB形式のファイルではありません。');
      }
      final root = await getApplicationDocumentsDirectory();
      final folder = Directory('${root.path}/dopagaki_3d_figures');
      await folder.create(recursive: true);
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      final fileName = source.uri.pathSegments.isEmpty
          ? 'figure.glb'
          : source.uri.pathSegments.last;
      final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final destination = File('${folder.path}/${id}_$safeName');
      await source.copy(destination.path);

      final displayName = fileName.toLowerCase().endsWith('.glb')
          ? fileName.substring(0, fileName.length - 4)
          : fileName;
      _projects.insert(0, {
        'id': id,
        'name': displayName.isEmpty ? '3Dフィギュア' : displayName,
        'path': destination.path,
        'createdAt': DateTime.now().toIso8601String(),
      });
      await _persist();
      if (!mounted) return;
      setState(() {
        _activePath = destination.path;
        _activeId = id;
        _nameController.text = displayName;
        _status = '3Dモデルを取り込みました。ドラッグで回転できます。';
      });
    } catch (e) {
      if (mounted) setState(() => _status = '取り込みに失敗しました: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openProject(Map<String, dynamic> project) {
    final path = project['path'] as String;
    if (!File(path).existsSync()) {
      setState(() => _status = 'モデルファイルが見つかりません。');
      return;
    }
    setState(() {
      _activePath = path;
      _activeId = project['id'] as String?;
      _nameController.text = project['name'] as String? ?? '3Dフィギュア';
      _status = '保存済みの3Dモデルを開きました。';
    });
  }

  Future<void> _renameActive() async {
    final id = _activeId;
    if (id == null) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _status = '名前を入力してください。');
      return;
    }
    final index = _projects.indexWhere((item) => item['id'] == id);
    if (index < 0) return;
    _projects[index]['name'] = name;
    await _persist();
    if (mounted) setState(() => _status = '名前を保存しました。');
  }

  Future<void> _deleteProject(Map<String, dynamic> project) async {
    final name = project['name'] as String? ?? '3Dフィギュア';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('削除確認'),
        content: Text('「$name」を端末内の保存データから削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('削除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final path = project['path'] as String?;
    if (path != null) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
    _projects.removeWhere((item) => item['id'] == project['id']);
    await _persist();
    if (!mounted) return;
    setState(() {
      if (_activeId == project['id']) {
        _activeId = null;
        _activePath = null;
        _nameController.clear();
      }
      _status = '3Dモデルを削除しました。';
    });
  }

  Widget _workflowCard({
    required IconData icon,
    required String title,
    required String description,
    required String output,
  }) {
    return Card(
      color: const Color(0xFF1B1B2A),
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF00DDEB), size: 27),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(description, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
                  const SizedBox(height: 5),
                  Text(output, style: const TextStyle(color: Color(0xFF7DEBF1), fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasModel = _activePath != null;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D16),
      appBar: AppBar(
        title: const Text('3Dフィギュア'),
        backgroundColor: const Color(0xFF171725),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: _busy && _projects.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: hasModel
                        ? ModelViewer(
                            key: ValueKey(_activePath),
                            src: 'file://$_activePath',
                            alt: '読み込んだ3Dフィギュア',
                            ar: false,
                            autoRotate: true,
                            cameraControls: true,
                            disableZoom: false,
                            backgroundColor: const Color(0xFF0D0D16),
                          )
                        : ListView(
                            padding: const EdgeInsets.all(14),
                            children: [
                              const SizedBox(height: 10),
                              const Icon(Icons.view_in_ar, size: 76, color: Color(0xFF00E5FF)),
                              const SizedBox(height: 12),
                              const Text(
                                'キャラクター画像を全身テクスチャにした3Dモデルを読み込めます',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold, height: 1.4),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'ここでは完成したGLBモデルを立体表示・保存します。画像を自動で全身に貼り付ける処理は、まだ搭載していません。',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
                              ),
                              const SizedBox(height: 18),
                              _workflowCard(
                                icon: Icons.brush,
                                title: 'Blender方式',
                                description: '人体プリセットにUVマップを設定し、キャラクター画像から作ったテクスチャを貼り付けます。',
                                output: 'アプリへの取り込み形式：GLB',
                              ),
                              _workflowCard(
                                icon: Icons.face_retouching_natural,
                                title: 'VRoid方式',
                                description: '素体の顔・体などのテクスチャを編集できます。VRoidから出力したVRMは、そのままではなくGLBへ変換してから読み込みます。',
                                output: 'テクスチャ：PNG ／ モデル：VRM → GLB変換',
                              ),
                              _workflowCard(
                                icon: Icons.public,
                                title: 'Mixos方式',
                                description: 'ブラウザ上でモデルの生成・テクスチャ編集を行う別ルートです。AI生成回数や高解像度出力にはプラン制限があります。',
                                output: '出力したGLBをこの画面に取り込み',
                              ),
                            ],
                          ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    decoration: const BoxDecoration(color: Color(0xFF171725)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hasModel) ...[
                          TextField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'フィギュア名',
                              labelStyle: TextStyle(color: Colors.white70),
                              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          OutlinedButton.icon(
                            onPressed: _renameActive,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('名前を保存'),
                          ),
                        ],
                        if (_status != null) ...[
                          const SizedBox(height: 5),
                          Text(_status!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _busy ? null : _importGlb,
                          icon: _busy
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.file_open),
                          label: Text(_busy ? '取り込み中…' : '3Dモデル（GLB）を取り込む'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF00B8C8),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                        ),
                        if (_projects.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            collapsedIconColor: Colors.white70,
                            iconColor: const Color(0xFF00E5FF),
                            title: Text('保存済みフィギュア（${_projects.length}）', style: const TextStyle(color: Colors.white, fontSize: 13)),
                            children: _projects.map((project) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.view_in_ar, color: Color(0xFF00E5FF)),
                              title: Text(project['name'] as String? ?? '3Dフィギュア', style: const TextStyle(color: Colors.white)),
                              subtitle: const Text('端末内に保存', style: TextStyle(color: Colors.white54, fontSize: 10)),
                              onTap: () => _openProject(project),
                              trailing: IconButton(
                                tooltip: '削除',
                                onPressed: () => _deleteProject(project),
                                icon: const Icon(Icons.delete_outline, color: Colors.white70),
                              ),
                            )).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
