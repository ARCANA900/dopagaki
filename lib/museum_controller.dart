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
      duration: const Duration(milliseconds: 240),
    );
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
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
        return '【単発切替】タップした曲を設定に従って再生し、別の曲を押すと切り替えます。';
      case PlayMode.multi:
        return '【同時再生（最大5曲）】曲をタップするたびに重ねて再生します。再生中の曲を再タップすると個別に停止します。';
      case PlayMode.autoTimer:
        return '【自動タイマー】設定した秒数ごとに登録曲からランダムに自動再生します。手動タップ時はその曲からタイマーが再スタートします。';
      case PlayMode.dj:
        return '【DJモード】曲を頭（0:00）から再生できます。スクラブパッドを指でなぞって任意位置へ再生でき、下部の2ターンテーブル（DECK A / B）で固定曲の巻き戻し・再生操作ができます。';
      case PlayMode.soloAndBg:
        return '【ソロ＆BG】最大4曲までバックトラック（BG）を設定でき、ソロ曲をタップするとBGを鳴らしたままソロ曲を切り替えます。';
      case PlayMode.revival:
        return '【リバイバル】保存した「リバイバルスポット（曲＋再生開始位置）」をリストから呼び出したり、該当曲のスポットから再生したりできます。';
    }
  }

  void _showModeInfoDialog(PlayMode mode) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(_modeLabel(mode)),
        content: Text(
          _modeDescription(mode),
          style: const TextStyle(height: 1.5),
        ),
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
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          maxChildSize: 0.92,
          minChildSize: 0.45,
          builder: (_, scrollController) {
            return ListView(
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
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24),
                _guideSection(
                  title: '1. アプリ説明',
                  body:
                      '端末内の音声ファイルを使って、自分だけのサウンド展示室を作るアプリです。'
                      '全モードでダブルタップによるデッキ固定、長押しドラッグによるボタン位置入れ替えに対応しています。',
                ),
                _guideSection(
                  title: '2. 音楽ファイルの登録と設定方法',
                  body:
                      '・右下の「＋ 音源を追加」から音声ファイルを選ぶと、登録設定画面が開きます。\n'
                      '・配置時に「ボタン名」「ランダム開始位置（ON/OFF）」「終了位置（秒）」「最大再生秒数」を指定して配置できます。\n'
                      '・ボタンを「長押し」したまま動かすと位置を入れ替え、「ダブルタップ」でDECK A / Bに固定できます。',
                ),
                _guideSection(
                  title: '3. モード説明（チップ長押しでも表示可能）',
                  body: PlayMode.values
                      .map((m) => '・${_modeDescription(m)}')
                      .join('\n\n'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _guideSection({required String title, required String body}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF2A85),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(fontSize: 13.5, height: 1.55),
          ),
        ],
      ),
    );
  }

  /// 音楽ファイル選択後の「ボタン配置＆再生設定」ダイアログ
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
                  decoration: const InputDecoration(
                    labelText: 'ボタン名',
                  ),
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
                    hintText: '例: 12.5',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: playSecCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '最大再生秒数（任意・空欄で無制限）',
                    hintText: '例: 5',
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
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: const Text('新しいタブ（ラベル）を追加'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: '例: ボス戦、ネタ、SE集'),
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
                    : '${controller.pinnedDeckLabel(btn.id)} の固定を解除',
              ),
              onTap: () {
                Navigator.pop(ctx);
                controller.togglePinButtonToDeck(btn.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('開始・終了位置・再生秒数を編集'),
              onTap: () async {
                Navigator.pop(ctx);
                bool randStart = btn.randomStart;
                final endCtrl = TextEditingController(
                  text: btn.endPositionMs != null
                      ? (btn.endPositionMs! / 1000).toStringAsFixed(1)
                      : '',
                );
                final playCtrl = TextEditingController(
                  text: btn.playDurationSec?.toString() ?? '',
                );
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dCtx) => StatefulBuilder(
                    builder: (_, setLocal) => AlertDialog(
                      backgroundColor: const Color(0xFF151522),
                      title: Text('${btn.title} の再生設定'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('ランダム開始位置'),
                            value: randStart,
                            onChanged: (v) => setLocal(() => randStart = v),
                          ),
                          TextField(
                            controller: endCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: '終了位置（秒・空欄で最後まで）',
                            ),
                          ),
                          TextField(
                            controller: playCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '最大再生秒数（空欄で無制限）',
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx, false),
                          child: const Text('キャンセル'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dCtx, true),
                          child: const Text('保存'),
                        ),
                      ],
                    ),
                  ),
                );
                if (ok == true) {
                  final endSec = double.tryParse(endCtrl.text.trim());
                  final endMs = (endSec != null && endSec > 0)
                      ? (endSec * 1000).round()
                      : null;
                  final playSec = int.tryParse(playCtrl.text.trim());
                  controller.updateButtonPlaybackConfig(
                    btn.id,
                    randomStart: randStart,
                    endPositionMs: endMs,
                    playDurationSec:
                        (playSec != null && playSec > 0) ? playSec : null,
                  );
                }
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
    final topBarHeight = max(112.0, screenHeight * 0.15);

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeController, _glitchController]),
      builder: (context, _) {
        final shakeDx = sin(_shakeController.value * pi * 6) *
            8.0 *
            (1.0 - _shakeController.value);
        final glitchOpacity = (1.0 - _glitchController.value) * 0.25;

        return Scaffold(
          body: Stack(
            children: [
              Transform.translate(
                offset: Offset(shakeDx, 0),
                child: SafeArea(
                  child: Column(
                    children: [
                      SizedBox(
                        height: topBarHeight,
                        child: _buildTopCompactHeader(topBarHeight),
                      ),
                      _buildActionControlStrip(),
                      Expanded(
                        child: Column(
                          children: [
                            if (controller.currentMode == PlayMode.autoTimer)
                              _buildAutoTimerBar(),
                            if (controller.currentMode == PlayMode.dj)
                              _buildDjScrubPad(),
                            if (controller.currentMode == PlayMode.revival)
                              _buildRevivalQuickBar(),
                            Expanded(child: _buildButtonsGrid()),
                            if (controller.currentMode == PlayMode.dj)
                              _buildDualTurntables(),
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
            icon: const Icon(Icons.add),
            label: const Text('音源を追加'),
          ),
        );
      },
    );
  }

  Widget _buildTopCompactHeader(double height) {
    final lbl = controller.currentLabel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: const BoxDecoration(
        color: Color(0xFF12121D),
        border: Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1段目：左上ハンバーガーメニュー + アプリ名 + 全画面ボタン
          SizedBox(
            height: 28,
            child: Row(
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 28),
                  icon: const Icon(Icons.menu, size: 20),
                  tooltip: 'メニュー・ガイド',
                  onPressed: _openGuideSheet,
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'ドパガキミュージアム',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    controller.toggleFullScreen();
                    _applySystemUi(controller.isFullScreen);
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          controller.isFullScreen
                              ? Icons.fullscreen_exit
                              : Icons.fullscreen,
                          size: 18,
                          color: const Color(0xFF00F0FF),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          controller.isFullScreen ? '解除' : '全画面',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF00F0FF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2段目：モードチップ（長押しでモード説明を表示）
          SizedBox(
            height: 28,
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
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFFF2A85)
                          : const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFFFF2A85)
                            : Colors.white24,
                      ),
                    ),
                    child: Text(
                      _modeLabel(mode),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 3段目：ラベルタブ
          SizedBox(
            height: max(26.0, height - 68.0),
            child: Row(
              children: [
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.labels.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, index) {
                      final tab = controller.labels[index];
                      final isCurrent = tab.id == lbl.id;
                      return GestureDetector(
                        onTap: () => controller.selectLabel(tab.id),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFF00F0FF).withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border(
                              bottom: BorderSide(
                                width: 2.5,
                                color: isCurrent
                                    ? const Color(0xFF00F0FF)
                                    : Colors.transparent,
                              ),
                            ),
                          ),
                          child: Text(
                            tab.name,
                            style: TextStyle(
                              fontSize: 12,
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
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(Icons.create_new_folder_outlined, size: 18),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: const Color(0xFF0E0E17),
      child: Row(
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD62839),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: const Size(0, 34),
            ),
            onPressed: () => controller.stopAllPlayback(),
            icon: const Icon(Icons.stop, size: 18),
            label: const Text('停止', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Text(
            '${lbl.buttons.length}/${lbl.unlockedSlotCount}枠',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          const Spacer(),
          for (final cols in [2, 3, 4])
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: InkWell(
                onTap: () => controller.setGridColumns(cols),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: lbl.gridColumns == cols
                        ? Colors.white24
                        : Colors.white10,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${cols}列',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          if (controller.canUnlockMoreSlots())
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: InkWell(
                onTap: () => controller.unlockButtonSlots(),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00F0FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '+枠',
                    style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAutoTimerBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: const Color(0xFF181828),
      child: Row(
        children: [
          Text('自動間隔: ${controller.autoIntervalSec}秒'),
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

  Widget _buildDjScrubPad() {
    final activeBtn = controller.activeDjButtonId != null
        ? controller.findButtonById(controller.activeDjButtonId!)
        : (controller.deckAButton ?? controller.deckBButton);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF171729),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.touch_app, size: 16, color: Color(0xFF00F0FF)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  activeBtn != null
                      ? 'なぞって再生: ${activeBtn.title}'
                      : '曲をタップ（頭出し）または指でなぞって再生',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (ctx, constraints) {
              void updateScrub(double localX) {
                final ratio = (localX / max(1.0, constraints.maxWidth))
                    .clamp(0.0, 1.0);
                controller.scrubDjTrack(ratio, target: activeBtn);
              }

              return GestureDetector(
                onHorizontalDragStart: (d) => updateScrub(d.localPosition.dx),
                onHorizontalDragUpdate: (d) => updateScrub(d.localPosition.dx),
                onTapDown: (d) => updateScrub(d.localPosition.dx),
                child: Container(
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      FractionallySizedBox(
                        widthFactor: controller.djScrubProgress.clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF2A85), Color(0xFF00F0FF)],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      const Center(
                        child: Text(
                          '◀◀  指でなぞってスクラブ再生  ▶▶',
                          style: TextStyle(fontSize: 11, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRevivalQuickBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: const Color(0xFF181828),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'リバイバルスポット',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  final ok = await controller.saveCurrentMomentAsRevival();
                  if (!ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('保存できる再生中の曲がありません'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.bookmark_add, size: 16),
                label: const Text('現在位置を保存', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (controller.revivalSpots.isNotEmpty)
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: controller.revivalSpots.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, idx) {
                  final spot = controller.revivalSpots[idx];
                  return ActionChip(
                    label: Text(spot.title, style: const TextStyle(fontSize: 11)),
                    onPressed: () => controller.playRevivalSpot(spot),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildButtonsGrid() {
    final lbl = controller.currentLabel;
    final cols = lbl.gridColumns;
    final itemCount =
        min(lbl.unlockedSlotCount, MuseumController.maxButtonsPerLabel);

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 84),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: cols == 2 ? 1.35 : 1.15,
      ),
      itemCount: itemCount,
      itemBuilder: (_, index) {
        if (index >= lbl.buttons.length) {
          return DragTarget<int>(
            onAcceptWithDetails: (details) =>
                controller.moveOrSwapButton(details.data, index),
            builder: (context, candidateData, rejectedData) {
              final highlighted = candidateData.isNotEmpty;
              return InkWell(
                onTap: _pickAndConfigureAudioButton,
                child: Container(
                  decoration: BoxDecoration(
                    color: highlighted
                        ? const Color(0xFF00F0FF).withOpacity(0.15)
                        : Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: highlighted
                          ? const Color(0xFF00F0FF)
                          : Colors.white12,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.add, color: Colors.white38),
                  ),
                ),
              );
            },
          );
        }

        final btn = lbl.buttons[index];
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
                            : Colors.white14)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (deckTag.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(right: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00F0FF),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          deckTag,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    if (isBg)
                      Container(
                        margin: const EdgeInsets.only(right: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'BG',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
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
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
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

  Widget _buildDualTurntables() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF11111C),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSingleTurntable(
              deckIndex: 0,
              deckTitle: 'DECK A',
              button: controller.deckAButton,
              spinController: _turntableAController,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSingleTurntable(
              deckIndex: 1,
              deckTitle: 'DECK B',
              button: controller.deckBButton,
              spinController: _turntableBController,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleTurntable({
    required int deckIndex,
    required String deckTitle,
    required SoundButtonModel? button,
    required AnimationController spinController,
  }) {
    final isActive = button != null && controller.activeDjButtonId == button.id;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF19192B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFFFF2A85) : Colors.white12,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                deckTitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00F0FF),
                ),
              ),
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
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                onTap: () => controller.playOrToggleDeck(deckIndex),
                onHorizontalDragUpdate: (d) {
                  final deltaMs = (d.delta.dx * 120).round();
                  controller.rewindDeck(deckIndex, deltaMs: deltaMs);
                },
                child: RotationTransition(
                  turns: spinController,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const SweepGradient(
                        colors: [
                          Color(0xFF28283E),
                          Color(0xFF111119),
                          Color(0xFFFF2A85),
                          Color(0xFF111119),
                        ],
                      ),
                      border: Border.all(color: Colors.white30, width: 2),
                    ),
                    child: Center(
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF00F0FF),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: button == null
                    ? null
                    : () => controller.rewindDeck(deckIndex, deltaMs: -2000),
                icon: const Icon(Icons.fast_rewind),
                tooltip: '2秒巻き戻し',
              ),
              IconButton(
                onPressed: button == null
                    ? null
                    : () => controller.playOrToggleDeck(deckIndex),
                icon: Icon(isActive ? Icons.pause_circle : Icons.play_circle),
                color: const Color(0xFFFF2A85),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
