import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline multi-angle image turntable and local CP image-set storage.
/// This screen does not claim to reconstruct a polygon mesh from photos.
class Character3DScreen extends StatefulWidget {
  const Character3DScreen({super.key});
  @override
  State<Character3DScreen> createState() => _Character3DScreenState();
}

class _Character3DScreenState extends State<Character3DScreen> {
  static const _key = 'dopagaki_local_3d_projects_v1';
  final _name = TextEditingController(text: '新しいCP');
  List<File> _views = [];
  List<Map<String, dynamic>> _projects = [];
  int _index = 0;
  bool _busy = false;
  String? _status;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _name.dispose(); super.dispose(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      if (mounted) setState(() => _projects = list);
    } catch (_) { if (mounted) setState(() => _status = '保存データを読み込めませんでした'); }
  }

  Future<void> _pick() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: true);
      if (result == null) return;
      final files = result.files.where((f) => f.path != null).map((f) => File(f.path!)).toList();
      if (files.isEmpty) { setState(() => _status = '画像ファイルを読み込めませんでした'); return; }
      setState(() { _views = files; _index = 0; _status = '${files.length}枚の画像を読み込みました'; });
    } catch (e) { setState(() => _status = '画像読み込み失敗: $e'); }
  }

  Future<void> _save() async {
    if (_views.length < 2) { setState(() => _status = '2枚以上の角度画像を選択してください'); return; }
    if (_name.text.trim().isEmpty) { setState(() => _status = 'CP名を入力してください'); return; }
    setState(() => _busy = true);
    try {
      final root = await getApplicationDocumentsDirectory();
      final folder = Directory('${root.path}/dopagaki_3d_cp/${DateTime.now().millisecondsSinceEpoch}');
      await folder.create(recursive: true);
      final paths = <String>[];
      for (var i = 0; i < _views.length; i++) {
        final ext = _views[i].path.split('.').last;
        final out = File('${folder.path}/view_${i + 1}.$ext');
        await _views[i].copy(out.path);
        paths.add(out.path);
      }
      _projects.insert(0, {'id': DateTime.now().millisecondsSinceEpoch.toString(), 'name': _name.text.trim(), 'images': paths});
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(_projects));
      setState(() => _status = 'CP画像セットを端末内に保存しました');
    } catch (e) { setState(() => _status = '保存失敗: $e'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  void _open(Map<String, dynamic> p) {
    final paths = (p['images'] as List).cast<String>();
    setState(() { _name.text = p['name'] as String? ?? 'CP'; _views = paths.map((x) => File(x)).where((x) => x.existsSync()).toList(); _index = 0; _status = '保存済み画像セットを開きました'; });
  }

  Future<void> _delete(Map<String, dynamic> p) async {
    for (final path in (p['images'] as List?)?.cast<String>() ?? <String>[]) {
      try { final f = File(path); if (await f.exists()) await f.delete(); } catch (_) {}
    }
    _projects.removeWhere((x) => x['id'] == p['id']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_projects));
    if (mounted) setState(() => _status = 'CP画像セットを削除しました');
  }

  @override
  Widget build(BuildContext context) {
    final shown = _views.isEmpty ? null : _views[_index.clamp(0, _views.length - 1)];
    return Scaffold(
      backgroundColor: const Color(0xFF101018),
      appBar: AppBar(title: const Text('CP追加・3Dビュー'), backgroundColor: const Color(0xFF1E1E2E)),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(height: 330, decoration: BoxDecoration(color: const Color(0xFF20202C), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF00F0FF).withOpacity(.4))),
          child: shown == null ? const Center(child: Text('複数角度の画像を読み込んでください', style: TextStyle(color: Colors.white70))) :
            GestureDetector(onHorizontalDragUpdate: (d) { if (_views.length > 1) setState(() => _index = (_index + (d.delta.dx > 0 ? -1 : 1) + _views.length) % _views.length); },
              child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(shown, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Center(child: Text('画像を表示できません'))))),
        if (_views.isNotEmpty) Padding(padding: const EdgeInsets.all(8), child: Text('画像 ${_index + 1}/${_views.length}　左右スワイプで角度切替', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70))),
        FilledButton.icon(onPressed: _busy ? null : _pick, icon: const Icon(Icons.add_photo_alternate), label: const Text('複数角度の画像を選択')),
        const SizedBox(height: 8),
        TextField(controller: _name, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'CP名', labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF00F0FF))))),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: _busy ? null : _save, icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save), label: const Text('CP画像セットを端末内に保存')),
        if (_status != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_status!, style: const TextStyle(color: Color(0xFF00F0FF)))),
        const SizedBox(height: 18), const Text('端末内に保存したCP', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        if (_projects.isEmpty) const Text('保存したCPはありません', style: TextStyle(color: Colors.white54)),
        ..._projects.map((p) => Card(color: const Color(0xFF20202C), child: ListTile(leading: const Icon(Icons.view_in_ar, color: Color(0xFF00F0FF)), title: Text(p['name'] as String? ?? 'CP', style: const TextStyle(color: Colors.white)), subtitle: Text('${(p['images'] as List).length}枚の画像', style: const TextStyle(color: Colors.white60)), onTap: () => _open(p), trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.white70), onPressed: () => _delete(p))))),
        const SizedBox(height: 12), const Text('※これは複数角度画像を切り替えて見るローカルビューアーです。写真からポリゴン3Dモデルを自動生成するAI処理は未搭載です。', style: TextStyle(color: Colors.orangeAccent, fontSize: 12)),
      ])),
    );
  }
}
