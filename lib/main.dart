import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'museum_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DopagakiMuseumApp());
}

class DopagakiMuseumApp extends StatelessWidget {
  const DopagakiMuseumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ドパガキミュージアム',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF2A85),
          secondary: Color(0xFF00F0FF),
        ),
      ),
      home: const MuseumHomePage(),
    );
  }
}

class MuseumHomePage extends StatefulWidget {
  const MuseumHomePage({super.key});

  @override
  State<MuseumHomePage> createState() => _MuseumHomePageState();
}

class _MuseumHomePageState extends State<MuseumHomePage>
    with TickerProviderStateMixin {
  final MuseumController controller = MuseumController();

  late final AnimationController _shakeController;
  late final AnimationController _glitchController;
  late final AnimationController _turntableAController;
  late final AnimationController _turntableBController;
  int _lastSeenGlitchNonce = 0;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _turntableAController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _turntableBController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    controller.addListener(_onControllerUpdated);
    controller.init();
  }

  void _onControllerUpdated() {
    if (controller.glitchNonce != _lastSeenGlitchNonce) {
      _lastSeenGlitchNonce = controller.glitchNonce;
      _shakeController.forward(from: 0);
      _glitchController.forward(from: 0);
    }
    if (mounted) setState(() {});
  }

  void _applySystemUi(bool fullScreen) {
    SystemChrome.setEnabledSystemUIMode(
      fullScreen ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    controller.removeListener(_onControllerUpdated);
    controller.dispose();
    _shakeController.dispose();
    _glitchController.dispose();
    _turntableAController.dispose();
    _turntableBController.dispose();
    super.dispose();
  }

  String _modeLabel(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return '単発切替';
      case PlayMode.multi:
        return '同時(5)';
      case PlayMode.autoTimer:
        return '自動タイマー';
      case PlayMode.dj:
        return 'DJモード';
      case PlayMode.soloAndBg:
        return 'ソロ＆BG';
      case PlayMode.revival:
        return 'リバイバル';
    }
  }

  String _modeDescription(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return '【単発切替】タップした曲を設定に従って再生します。';
      case PlayMode.multi:
        return '【同時再生（最大5曲）】重ねて再生でき、再タップで個別に停止します。';
      case PlayMode.autoTimer:
        return '【自動タイマー】指定秒数ごとにランダム再生します。';
      case PlayMode.dj:
        return '【DJモード】独立タブを使用。ボタン上を指でなぞると順再生され、押している間だけ鳴ります。下部の大型ターンテーブル（A/B）でスクラブ再生・巻き戻し・早送りが可能です。';
      case PlayMode.soloAndBg:
        return '【ソロ＆BG】最大4曲のBGを鳴らしたままソロ曲を切り替えます。';
      case PlayMode.revival:
        return '【リバイバル】録音ボタンで最大60秒更新録音し、停止時に最大15秒切り抜き保存して展示します。';
    }
  }

  void _showModeInfoDialog(PlayMode mode) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(_modeLabel(mode)),
        content: Text(_modeDescription(mode), style: const TextStyle(height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }

  void _openGuideSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141420),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        minChildSize: 0.45,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book, color: Color(0xFF00F0FF)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'ドパガキミュージアム ガイド',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const Divider(color: Colors.white24),
            const Text(
              '・音源登録：「ボタンを配置」から音声ファイルを選び、名前・ランダム開始・終了位置を設定して配置します。\n'
              '・全モード共通ダブルタップ：ボタンをダブルタップするとデッキA / Bへ固定・解除できます。\n'
              '・ボタン移動（DJ以外）：長押しドラッグで位置を入れ替えられます。\n'
              '・DJモード：専用タブで指なぞりスライド再生・押下中再生に対応。ターンテーブルは左回転で巻き戻し、右回転で早送り、ダブルタップで再生位置と感度を調整できます。\n'
              '・リバイバル：停止ボタン左の「録音」で最大60秒更新録音し、停止時に最大15秒切り抜き保存して展示できます。',
              style: TextStyle(fontSize: 13.5, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  /// 「列」ボタン押下時：2列・3列・4列を選択
  Future<void> _showColumnSelectorDialog() async {
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF151522),
        title: const Text('グリッド列数を選択'),
        children: [2, 3, 4]
            .map(
              (cols) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, cols),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Text('$cols列', style: const TextStyle(fontSize: 15)),
                      const Spacer(),
                      if (controller.currentLabel.gridColumns == cols)
                        const Icon(Icons.check, color: Color(0xFF00F0FF)),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected != null) {
      controller.setGridColumns(selected);
    }
  }

  /// リバイバル録音停止後：最大15秒切り抜き保存ダイアログ
  Future<void> _showRevivalClipDialog() async {
    final bufferSec = max(1, controller.recordingElapsedSec);
    final titleCtrl = TextEditingController(
      text: '切り抜き ${controller.revivalClips.length + 1}',
    );
    int startSec = 0;
    int clipDurSec = min(MuseumController.maxClipDurationSec, bufferSec);

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) {
          final maxAllowedDur =
              min(MuseumController.maxClipDurationSec, max(1, bufferSec - startSec));
          if (clipDurSec > maxAllowedDur) {
            clipDurSec = maxAllowedDur;
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text('最大15秒 切り抜き保存'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '録音保持データ: ${bufferSec}秒（最大60秒）',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: '展示タイトル'),
                  ),
                  const SizedBox(height: 12),
                  Text('切り抜き開始位置: ${startSec}秒目'),
                  Slider(
                    min: 0,
                    max: max(0, bufferSec - 1).toDouble(),
                    divisions: max(1, bufferSec - 1),
                    value: startSec.toDouble(),
                    onChanged: (v) => setLocal(() => startSec = v.round()),
                  ),
                  Text('切り抜き長さ: ${clipDurSec}秒（最大15秒）'),
                  Slider(
                    min: 1,
                    max: max(1, maxAllowedDur).toDouble(),
                    divisions: max(1, maxAllowedDur - 1),
                    value: clipDurSec.toDouble(),
                    onChanged: (v) => setLocal(() => clipDurSec = v.round()),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('破棄'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('切り抜き保存'),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true) {
      await controller.saveRevivalClip(
        title: titleCtrl.text,
        clipStartSec: startSec,
        clipDurationSec: clipDurSec,
      );
    }
  }

  /// リバイバル展示アイテムの削除確認ダイアログ
  Future<void> _confirmDeleteRevivalClip(RevivalClipModel clip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: const Text('削除の確認'),
        content: Text('「${clip.title}」をリバイバル展示から削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('削除する'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.deleteRevivalClip(clip.id);
    }
  }

  /// ターンテーブルダブルタップ：再生位置と操作感度の設定
  Future<void> _showTurntableSettingsDialog(int deckIndex) async {
    final title = deckIndex == 0 ? 'DECK A 設定' : 'DECK B 設定';
    double prog =
        deckIndex == 0 ? controller.deckAProgress : controller.deckBProgress;
    double sens = deckIndex == 0
        ? controller.deckASensitivity
        : controller.deckBSensitivity;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('再生位置: ${(prog * 100).round()}%'),
              Slider(
                min: 0.0,
                max: 1.0,
                value: prog,
                onChanged: (v) => setLocal(() => prog = v),
              ),
              Text('操作感度: ${sens.toStringAsFixed(1)}x'),
              Slider(
                min: 0.5,
                max: 3.0,
                divisions: 25,
                value: sens,
                onChanged: (v) => setLocal(() => sens = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('適用'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await controller.configureDeck(
        deckIndex,
        progress: prog,
        sensitivity: sens,
      );
    }
  }

  Future<void> _pickAndConfigureAudioButton() async {
    final (candidate, err) = await controller.pickAudioCandidate();
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    if (candidate == null || !mounted) return;

    final titleCtrl = TextEditingController(text: candidate.title);
    final endSecCtrl = TextEditingController(
      text: candidate.durationMs != null
          ? (candidate.durationMs! / 1000).toStringAsFixed(1)
          : '',
    );
    final playSecCtrl = TextEditingController(text: '');
    bool randomStart = true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocalState) => AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: const Text('ボタン配置・再生設定'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'ボタン名'),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('ランダム開始位置'),
                  subtitle: const Text('OFFにすると頭（0秒）から再生'),
                  value: randomStart,
                  onChanged: (v) => setLocalState(() => randomStart = v),
                ),
                TextField(
                  controller: endSecCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: '終了位置（秒・空欄で曲の最後まで）',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: playSecCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '最大再生秒数（任意・空欄で無制限）',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('配置する'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final parsedEndSec = double.tryParse(endSecCtrl.text.trim());
      final endMs = (parsedEndSec != null && parsedEndSec > 0)
          ? (parsedEndSec * 1000).round()
          : null;
      final parsedPlaySec = int.tryParse(playSecCtrl.text.trim());
      final playSec =
          (parsedPlaySec != null && parsedPlaySec > 0) ? parsedPlaySec : null;

      await controller.registerAudioWithConfig(
        candidate: candidate,
        title: titleCtrl.text,
        randomStart: randomStart,
        endPositionMs: endMs,
        playDurationSec: playSec,
      );
    }
  }

  Future<void> _showAddLabelDialog() async {
    final textController = TextEditingController();
    final isDj = controller.currentMode == PlayMode.dj;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(isDj ? 'DJ専用タブを追加' : '新しいタブを追加'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isDj ? '例: ドロップ集、スクラッチ用' : '例: ボス戦、ネタ、SE集',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, textController.text),
            child: const Text('追加'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      controller.addLabel(result);
    }
  }

  Future<void> _showButtonOptions(SoundButtonModel btn) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF151522),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.album),
              title: Text(
                controller.pinnedDeckLabel(btn.id).isEmpty
                    ? 'デッキ（A/B）に固定する（ダブルタップでも可）'
                    : 'DECK ${controller.pinnedDeckLabel(btn.id)} の固定を解除',
              ),
              onTap: () {
                Navigator.pop(ctx);
                controller.togglePinButtonToDeck(btn.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('ボタン名を変更'),
              onTap: () async {
                Navigator.pop(ctx);
                final c = TextEditingController(text: btn.title);
                final name = await showDialog<String>(
                  context: context,
                  builder: (dCtx) => AlertDialog(
                    backgroundColor: const Color(0xFF151522),
                    title: const Text('ボタン名を変更'),
                    content: TextField(controller: c, autofocus: true),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dCtx),
                        child: const Text('キャンセル'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dCtx, c.text),
                        child: const Text('保存'),
                      ),
                    ],
                  ),
                );
                if (name != null && name.trim().isNotEmpty) {
                  controller.renameButton(btn.id, name);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.queue_music),
              title: Text(
                controller.isBackgroundTrack(btn.id)
                    ? 'バックトラック（BG）から外す'
                    : 'バックトラック（BG）に設定',
              ),
              onTap: () {
                Navigator.pop(ctx);
                controller.toggleBackgroundTrack(btn.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.redAccent),
              title: const Text('削除', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pop(ctx);
                controller.deleteButton(btn.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topHeight = controller.isFullScreen
        ? 40.0
        : max(126.0, screenHeight * 0.15).toDouble();
    final remainingCount = controller.remainingUnplacedAudioCount;

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeController, _glitchController]),
      builder: (context, _) {
        final shakeDx = sin(_shakeController.value * pi * 6) *
            7.0 *
            (1.0 - _shakeController.value);
        final glitchOpacity = (1.0 - _glitchController.value) * 0.22;

        return Scaffold(
          body: Stack(
            children: [
              Transform.translate(
                offset: Offset(shakeDx, 0),
                child: SafeArea(
                  child: Column(
                    children: [
                      SizedBox(
                        height: topHeight,
                        child: _buildTopArea(topHeight),
                      ),
                      _buildActionControlStrip(),
                      Expanded(
                        child: Column(
                          children: [
                            if (controller.currentMode == PlayMode.autoTimer)
                              _buildAutoTimerBar(),
                            if (controller.currentMode == PlayMode.revival)
                              _buildRevivalShowcaseBar(),
                            Expanded(child: _buildButtonsGrid()),
                            if (controller.currentMode == PlayMode.dj)
                              SizedBox(
                                height: max(170.0, screenHeight * 0.30).toDouble(),
                                child: _buildDualTurntables(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (glitchOpacity > 0.01)
                IgnorePointer(
                  child: Container(
                    color: const Color(0xFFFF2A85).withOpacity(glitchOpacity),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _pickAndConfigureAudioButton,
            icon: const Icon(Icons.add_box_outlined),
            label: Text('ボタンを配置 (残$remainingCount)'),
          ),
        );
      },
    );
  }

  Widget _buildTopArea(double height) {
    // 全画面表示時はモードとタブを表示しない
    if (controller.isFullScreen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        color: const Color(0xFF12121D),
        child: Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: const Icon(Icons.menu, size: 18),
              onPressed: _openGuideSheet,
            ),
            const Expanded(
              child: Text(
                'ドパガキミュージアム',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            InkWell(
              onTap: () {
                controller.toggleFullScreen();
                _applySystemUi(controller.isFullScreen);
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fullscreen_exit, size: 18, color: Color(0xFF00F0FF)),
                  SizedBox(width: 2),
                  Text('全画面解除', style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF))),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final lbl = controller.currentLabel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: const BoxDecoration(
        color: Color(0xFF12121D),
        border: Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1段目：左上メニュー・アプリ名・全画面切替
          SizedBox(
            height: 26,
            child: Row(
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 30, minHeight: 26),
                  icon: const Icon(Icons.menu, size: 19),
                  onPressed: _openGuideSheet,
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'ドパガキミュージアム',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                ),
                InkWell(
                  onTap: () {
                    controller.toggleFullScreen();
                    _applySystemUi(controller.isFullScreen);
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.fullscreen, size: 17, color: Color(0xFF00F0FF)),
                      SizedBox(width: 2),
                      Text('全画面', style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF))),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2段目：モードボタン（縦に大きく、将来画像化しやすい設計）
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: PlayMode.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, index) {
                final mode = PlayMode.values[index];
                final selected = controller.currentMode == mode;
                return GestureDetector(
                  onTap: () => controller.setPlayMode(mode),
                  onLongPress: () => _showModeInfoDialog(mode),
                  child: Container(
                    width: 84,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFFF2A85)
                          : const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFFFF2A85)
                            : Colors.white24,
                      ),
                    ),
                    child: Text(
                      _modeLabel(mode),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 3段目：タブ（縦に小さくコンパクト）
          SizedBox(
            height: 22,
            child: Row(
              children: [
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.visibleTabs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, index) {
                      final tab = controller.visibleTabs[index];
                      final isCurrent = tab.id == lbl.id;
                      return GestureDetector(
                        onTap: () => controller.selectLabel(tab.id),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFF00F0FF).withOpacity(0.18)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            tab.name,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isCurrent
                                  ? const Color(0xFF00F0FF)
                                  : Colors.white70,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                InkWell(
                  onTap: _showAddLabelDialog,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(Icons.add, size: 16, color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionControlStrip() {
    final lbl = controller.currentLabel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      color: const Color(0xFF0E0E17),
      child: Row(
        children: [
          // リバイバルモード時：停止ボタンの左側に録音／録音停止ボタン
          if (controller.currentMode == PlayMode.revival) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: controller.isRecordingRevival
                    ? Colors.orangeAccent
                    : const Color(0xFF232338),
                foregroundColor:
                    controller.isRecordingRevival ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                minimumSize: const Size(0, 32),
              ),
              onPressed: () {
                final started = controller.toggleRevivalRecording();
                if (!started && mounted) {
                  _showRevivalClipDialog();
                }
              },
              icon: Icon(
                controller.isRecordingRevival
                    ? Icons.stop_circle
                    : Icons.fiber_manual_record,
                size: 16,
                color: controller.isRecordingRevival
                    ? Colors.black
                    : Colors.redAccent,
              ),
              label: Text(
                controller.isRecordingRevival
                    ? '録音停止 (${controller.recordingElapsedSec}s)'
                    : '録音',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 6),
          ],

          // 全モード共通の停止ボタン
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD62839),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: const Size(0, 32),
            ),
            onPressed: () => controller.stopAllPlayback(),
            icon: const Icon(Icons.stop, size: 16),
            label: const Text('停止', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
          ),

          const SizedBox(width: 8),

          // まとめられた「列」ボタン
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              minimumSize: const Size(0, 30),
            ),
            onPressed: _showColumnSelectorDialog,
            child: Text(
              '${lbl.gridColumns}列',
              style: const TextStyle(fontSize: 11.5),
            ),
          ),

          if (controller.canUnlockMoreSlots()) ...[
            const SizedBox(width: 6),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
                side: const BorderSide(color: Color(0xFF00F0FF)),
              ),
              onPressed: controller.unlockTwoButtonSlots,
              child: const Text(
                'ボタン2個追加',
                style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAutoTimerBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: const Color(0xFF181828),
      child: Row(
        children: [
          Text('自動間隔: ${controller.autoIntervalSec}秒',
              style: const TextStyle(fontSize: 12)),
          Expanded(
            child: Slider(
              min: 3,
              max: 120,
              value: controller.autoIntervalSec.toDouble(),
              onChanged: (v) => controller.setAutoIntervalSec(v.round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevivalShowcaseBar() {
    if (controller.revivalClips.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: const Color(0xFF161626),
        child: const Text(
          'リバイバル展示枠：左の「録音」で最大60秒更新録音し、停止時に最大15秒切り抜き保存するとここに並びます。',
          style: TextStyle(fontSize: 11.5, color: Colors.white70),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: const Color(0xFF161626),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'リバイバル展示（タップで再生・長押しで確認削除）',
            style: TextStyle(fontSize: 11, color: Colors.white70),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.revivalClips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final clip = controller.revivalClips[idx];
                final active = controller.playingRevivalClipId == clip.id;
                return GestureDetector(
                  onTap: () => controller.playRevivalClip(clip),
                  onLongPress: () => _confirmDeleteRevivalClip(clip),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFFFF2A85).withOpacity(0.35)
                          : const Color(0xFF222238),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active
                            ? const Color(0xFFFF2A85)
                            : const Color(0xFF00F0FF).withOpacity(0.5),
                      ),
                    ),
                    child: Text(
                      '${clip.title} (${clip.clipDurationSec}s)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// DJモード：ボタン上をなぞるとスライドした順に再生し、押している間だけ再生
  Widget _buildDjSlideGrid(List<SoundButtonModel> buttons, int cols) {
    final globalKeys = List.generate(buttons.length, (_) => GlobalKey());

    void handlePointerAt(Offset globalPos) {
      for (int i = 0; i < globalKeys.length; i++) {
        final ctx = globalKeys[i].currentContext;
        if (ctx == null) continue;
        final box = ctx.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) continue;
        final topLeft = box.localToGlobal(Offset.zero);
        final rect = topLeft & box.size;
        if (rect.contains(globalPos)) {
          if (controller.activeDjButtonId != buttons[i].id) {
            controller.playDjHoldStart(buttons[i]);
          }
          return;
        }
      }
    }

    return Listener(
      onPointerDown: (e) => handlePointerAt(e.position),
      onPointerMove: (e) => handlePointerAt(e.position),
      onPointerUp: (_) => controller.stopDjHoldPlayback(),
      onPointerCancel: (_) => controller.stopDjHoldPlayback(),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: cols == 2 ? 1.45 : 1.2,
        ),
        itemCount: buttons.length,
        itemBuilder: (_, index) {
          final btn = buttons[index];
          final isPlaying = controller.activeButtonIds.contains(btn.id);
          final deckTag = controller.pinnedDeckLabel(btn.id);
          return Container(
            key: globalKeys[index],
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.32)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                width: deckTag.isNotEmpty ? 2 : 1,
                color: deckTag.isNotEmpty
                    ? const Color(0xFF00F0FF)
                    : (isPlaying ? const Color(0xFFFF2A85) : Colors.white12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (deckTag.isNotEmpty)
                      _badge(deckTag, const Color(0xFF00F0FF), Colors.black),
                    const Spacer(),
                    InkWell(
                      onTap: () => _showButtonOptions(btn),
                      child: const Icon(Icons.more_vert, size: 16),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  btn.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildButtonsGrid() {
    final lbl = controller.currentLabel;
    final cols = lbl.gridColumns;
    final buttons = lbl.buttons;

    // DJモードでは指なぞりスライド＆押下中再生（長押し移動なし）
    if (controller.currentMode == PlayMode.dj) {
      return _buildDjSlideGrid(buttons, cols);
    }

    // 配置済みボタンのみを表示（空きスロットの+枠表示は不要）
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 84),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: cols == 2 ? 1.35 : 1.15,
      ),
      itemCount: buttons.length,
      itemBuilder: (_, index) {
        final btn = buttons[index];
        final isPlaying = controller.activeButtonIds.contains(btn.id);
        final deckTag = controller.pinnedDeckLabel(btn.id);
        final isBg = controller.isBackgroundTrack(btn.id);

        Widget cardBody({bool isDragging = false}) {
          return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.28)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                width: deckTag.isNotEmpty ? 2 : 1,
                color: isDragging
                    ? Colors.amber
                    : (deckTag.isNotEmpty
                        ? const Color(0xFF00F0FF)
                        : (isPlaying
                            ? const Color(0xFFFF2A85)
                            : Colors.white12)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (deckTag.isNotEmpty)
                      _badge(deckTag, const Color(0xFF00F0FF), Colors.black),
                    if (isBg) ...[
                      const SizedBox(width: 4),
                      _badge('BG', Colors.amber, Colors.black),
                    ],
                    const Spacer(),
                    InkWell(
                      onTap: () => _showButtonOptions(btn),
                      child: const Icon(Icons.more_vert, size: 16),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  btn.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Text(
                  btn.randomStart ? 'ランダム開始' : '頭出し開始',
                  style: const TextStyle(fontSize: 10, color: Colors.white54),
                ),
              ],
            ),
          );
        }

        return DragTarget<int>(
          onAcceptWithDetails: (details) =>
              controller.moveOrSwapButton(details.data, index),
          builder: (context, candidateData, rejectedData) {
            final isTargetHovered = candidateData.isNotEmpty;
            return LongPressDraggable<int>(
              data: index,
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: 120,
                  height: 92,
                  child: cardBody(isDragging: true),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.35,
                child: cardBody(),
              ),
              child: GestureDetector(
                onTap: () => controller.onButtonTapped(btn),
                onDoubleTap: () => controller.togglePinButtonToDeck(btn.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isTargetHovered
                        ? [
                            BoxShadow(
                              color: const Color(0xFF00F0FF).withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: cardBody(),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _badge(String text, Color bgColor, Color fgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: fgColor,
        ),
      ),
    );
  }

  /// 画面下30%程度の大型2ターンテーブル（左: A、右: B）
  Widget _buildDualTurntables() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      decoration: const BoxDecoration(
        color: Color(0xFF11111C),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSingleTurntable(
              deckIndex: 0,
              deckLetter: 'A',
              button: controller.deckAButton,
              progress: controller.deckAProgress,
              spinController: _turntableAController,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSingleTurntable(
              deckIndex: 1,
              deckLetter: 'B',
              button: controller.deckBButton,
              progress: controller.deckBProgress,
              spinController: _turntableBController,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleTurntable({
    required int deckIndex,
    required String deckLetter,
    required SoundButtonModel? button,
    required double progress,
    required AnimationController spinController,
  }) {
    final isPlaying = button != null && controller.activeDjButtonId == button.id;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF19192B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPlaying ? const Color(0xFFFF2A85) : Colors.white12,
          width: isPlaying ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          // 固定ボタン名の表示
          Row(
            children: [
              _badge(deckLetter, const Color(0xFF00F0FF), Colors.black),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  button?.title ?? '未固定（ダブルタップで固定）',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: button != null ? Colors.white : Colors.white38,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),

          // ターンテーブル上の再生箇所ゲージ
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.black45,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF2A85)),
            ),
          ),

          const SizedBox(height: 6),

          // ターンテーブル本体（左右回転＝巻き戻し/早送り、中央＝再生/停止、ダブルタップ＝設定）
          Expanded(
            child: Center(
              child: GestureDetector(
                onDoubleTap: () => _showTurntableSettingsDialog(deckIndex),
                onHorizontalDragUpdate: (d) =>
                    controller.scratchTurntable(deckIndex, d.delta.dx),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RotationTransition(
                        turns: spinController,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const SweepGradient(
                              colors: [
                                Color(0xFF2B2B44),
                                Color(0xFF101018),
                                Color(0xFF00F0FF),
                                Color(0xFF101018),
                                Color(0xFFFF2A85),
                                Color(0xFF101018),
                              ],
                            ),
                            border: Border.all(color: Colors.white38, width: 2),
                          ),
                        ),
                      ),
                      // ターンテーブル中央の再生／停止切り替えボタン
                      GestureDetector(
                        onTap: () => controller.toggleDeckPlayPause(deckIndex),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF0E0E18).withOpacity(0.92),
                            border: Border.all(
                              color: isPlaying
                                  ? const Color(0xFFFF2A85)
                                  : const Color(0xFF00F0FF),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
