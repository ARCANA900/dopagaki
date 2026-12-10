import 'dart:async';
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
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final MuseumController controller = MuseumController();

  late final AnimationController _shakeController;
  late final AnimationController _glitchController;
  int _lastSeenGlitchNonce = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    controller.addListener(_onControllerUpdated);
    controller.init();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      controller.stopAllPlayback();
      controller.stopPreviewPlayback();
    }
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
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    controller.removeListener(_onControllerUpdated);
    controller.dispose();
    _shakeController.dispose();
    _glitchController.dispose();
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
      case PlayMode.revival:
        return 'リバイバル';
    }
  }

  String _modeDescription(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return 'ボタンをタップすると、現在再生中の音を自動で停止し、新しくタップした音だけを単独で再生します。';
      case PlayMode.multi:
        return '最大5つまでの音声を同時に重ねて再生できます。複数のSEやボイスを組み合わせて鳴らしたい時に最適です。';
      case PlayMode.autoTimer:
        return '設定した間隔（3秒〜120秒）ごとに自動再生を行います。自動間隔バー右端のアイコンから5種類の再生パターンを切り替えられます。';
      case PlayMode.dj:
        return '押している間だけ鳴るホールド再生と、タッチ後に指定時間ぶん独立して重ね再生できるDJボタンで演奏できるモードです。';
      case PlayMode.revival:
        return 'アプリ内で録音（再生履歴・タイムライン記録）して切り抜いた音声を展示・再生する特別モードです。';
    }
  }

  String _modeAssetPath(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return 'assets/images/mode_single.png';
      case PlayMode.multi:
        return 'assets/images/mode_multi.png';
      case PlayMode.autoTimer:
        return 'assets/images/mode_auto_timer.png';
      case PlayMode.dj:
        return 'assets/images/mode_dj.png';
      case PlayMode.revival:
        return 'assets/images/mode_revival.png';
    }
  }

  IconData _autoPatternIcon(AutoTimerPattern pattern) {
    switch (pattern) {
      case AutoTimerPattern.singleRepeat:
        return Icons.repeat_one;
      case AutoTimerPattern.sequenceOnce:
        return Icons.playlist_play;
      case AutoTimerPattern.sequenceRepeat:
        return Icons.repeat;
      case AutoTimerPattern.randomOnce:
        return Icons.shuffle;
      case AutoTimerPattern.randomRepeat:
        return Icons.all_inclusive;
    }
  }

  String _autoPatternLabel(AutoTimerPattern pattern) {
    switch (pattern) {
      case AutoTimerPattern.singleRepeat:
        return '1ボタンリピート（タップで対象指定）';
      case AutoTimerPattern.sequenceOnce:
        return '順番に1度（押したボタンから1周）';
      case AutoTimerPattern.sequenceRepeat:
        return '順番にリピート（押したボタンから周回）';
      case AutoTimerPattern.randomOnce:
        return 'ランダムに1度（押したボタンから1周）';
      case AutoTimerPattern.randomRepeat:
        return 'ランダムリピート';
    }
  }

  void _showInstantSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 1400),
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF1E293B),
      ),
    );
  }

  Future<void> _showModeDescriptionDialog(PlayMode mode) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFFF2A85), width: 1.2),
        ),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFFF2A85), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${_modeLabel(mode)} モード',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          _modeDescription(mode),
          style: const TextStyle(fontSize: 13.5, height: 1.6, color: Colors.white70),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A85),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAppGuideDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF00F0FF), width: 1.2),
        ),
        title: const Row(
          children: [
            Icon(Icons.album, color: Color(0xFF00F0FF), size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ドパガキミュージアム ガイド',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGuideSection(
                '1. 音源の配置',
                '「ボタン配置」から手持ちの音声ファイルを選んで、ボタンを配置できます。最初はボタン0個からスタートします。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '2. ボタン名のダブルタップ設定',
                'ボタン下のボタン名をダブルタップすると設定画面を開けます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '3. 時間軸の切り抜き保存',
                '録音（最大60秒）中に鳴らした再生履歴をタイムライン上で最大15秒まで切り抜き、タイトルを入力してリバイバルに保存できます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '4. 選択削除',
                '停止ボタンの右隣にある「選択削除」から複数ボタンを選んで一括削除できます。',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              '閉じる',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideSection(String heading, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00F0FF),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          body,
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.5,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Future<void> _showAdOrPurchaseButtonsDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: const Text('手元のボタン枠が足りません'),
        content: const Text(
          '30秒広告を見るとボタン枠が2個追加されます。\n購入するとこのタブが上限20個まで拡張されます。',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('閉じる'),
          ),
          OutlinedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _runSimulated30SecAdDialog(
                onCompleted: () => controller.grantExtraButtonsForCurrentTab(
                  fullPurchase: false,
                ),
              );
            },
            child: const Text('30秒広告（+2個）'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await controller.grantExtraButtonsForCurrentTab(
                fullPurchase: true,
              );
            },
            child: const Text('購入（満20個）'),
          ),
        ],
      ),
    );
  }

  Future<void> _runSimulated30SecAdDialog({
    required Future<void> Function() onCompleted,
  }) async {
    int secLeft = 30;
    Timer? timer;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) {
          timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
            if (secLeft <= 1) {
              t.cancel();
              if (Navigator.of(ctx).canPop()) {
                Navigator.of(ctx).pop();
              }
            } else {
              setLocal(() => secLeft--);
            }
          });

          return AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text('広告再生中（モック）'),
            content: Text(
              '残り $secLeft 秒...\n（※広告SDK連携時に差し替え可能な処理です）',
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          );
        },
      ),
    );

    timer?.cancel();
    await onCompleted();
  }

  Future<void> _showAddTabDialog() async {
    final nameCtrl = TextEditingController();
    final isDj = controller.currentMode == PlayMode.dj;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(isDj ? 'DJ専用タブを追加' : '新しいタブを追加'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isDj ? '例: 鍵盤セットA' : '例: ボス戦、SE集',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          OutlinedButton(
            onPressed: () async {
              final text = nameCtrl.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(ctx);
              await _runSimulated30SecAdDialog(
                onCompleted: () => controller.addLabelWithOption(
                  name: text,
                  fullCapacityPurchase: false,
                ),
              );
            },
            child: const Text('広告で追加（4個所持）'),
          ),
          FilledButton(
            onPressed: () async {
              final text = nameCtrl.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(ctx);
              await controller.addLabelWithOption(
                name: text,
                fullCapacityPurchase: true,
              );
            },
            child: const Text('購入で追加（満20個）'),
          ),
        ],
      ),
    );
  }

  Future<void> _onPlaceButtonPressed() async {
    final lbl = controller.currentLabel;
    if (lbl.remainingButtons <= 0) {
      await _showAdOrPurchaseButtonsDialog();
      return;
    }

    final (candidate, err) = await controller.pickAudioFile();
    if (err != null && mounted) {
      _showInstantSnackBar(err, isError: true);
      return;
    }
    if (candidate == null || !mounted) return;

    final isDj = controller.currentMode == PlayMode.dj;
    final maxSec = candidate.durationMs != null
        ? max(1.0, candidate.durationMs! / 1000)
        : 60.0;

    await _showButtonConfigDialog(
      dialogTitle: 'ボタンを配置',
      filePath: candidate.filePath,
      isAsset: candidate.isAsset,
      isDjTab: isDj,
      initialTitle: candidate.title,
      initialDopagakiRandom: false,
      initialStartSec: 0.0,
      initialEndSec: maxSec,
      maxSec: maxSec,
      initialVolume: 1.0,
      initialDjPlayType: DjButtonPlayType.hold,
      initialDjTouchDurationMs: 1500,
      onSave: (
        title,
        dopagakiRandom,
        startMs,
        endMs,
        volume,
        djPlayType,
        djTouchDurationMs,
      ) async {
        await controller.placeButtonInCurrentLabel(
          candidate: candidate,
          title: title,
          dopagakiRandom: dopagakiRandom,
          rangeStartMs: startMs,
          rangeEndMs: endMs,
          volume: volume,
          djPlayType: djPlayType,
          djTouchDurationMs: djTouchDurationMs,
        );
        _showInstantSnackBar('保存しました。');
      },
    );
  }

  Future<void> _openButtonSettings(SoundButtonModel btn) async {
    final isDj = controller.currentMode == PlayMode.dj;
    final maxSec =
        btn.durationMs != null ? max(1.0, btn.durationMs! / 1000) : 60.0;

    await _showButtonConfigDialog(
      dialogTitle: '${btn.title} の設定',
      filePath: btn.filePath,
      isAsset: btn.isAsset,
      isDjTab: isDj,
      initialTitle: btn.title,
      initialDopagakiRandom: btn.dopagakiRandom,
      initialStartSec: (btn.rangeStartMs / 1000).clamp(0.0, maxSec),
      initialEndSec: btn.rangeEndMs != null
          ? (btn.rangeEndMs! / 1000).clamp(0.0, maxSec)
          : maxSec,
      maxSec: maxSec,
      initialVolume: btn.volume,
      initialDjPlayType: btn.djPlayType,
      initialDjTouchDurationMs: btn.djTouchDurationMs,
      onSave: (
        title,
        dopagakiRandom,
        startMs,
        endMs,
        volume,
        djPlayType,
        djTouchDurationMs,
      ) async {
        controller.updateButtonSettings(
          btn.id,
          title: title,
          dopagakiRandom: dopagakiRandom,
          rangeStartMs: startMs,
          rangeEndMs: endMs,
          volume: volume,
          djPlayType: djPlayType,
          djTouchDurationMs: djTouchDurationMs,
        );
        _showInstantSnackBar('保存しました。');
      },
      onDelete: () async {
        await controller.deleteButton(btn.id);
      },
    );
  }

  Future<void> _showButtonConfigDialog({
    required String dialogTitle,
    required String filePath,
    required bool isAsset,
    required bool isDjTab,
    required String initialTitle,
    required bool initialDopagakiRandom,
    required double initialStartSec,
    required double initialEndSec,
    required double maxSec,
    required double initialVolume,
    required DjButtonPlayType initialDjPlayType,
    required int initialDjTouchDurationMs,
    required Future<void> Function(
      String title,
      bool dopagakiRandom,
      int rangeStartMs,
      int? rangeEndMs,
      double volume,
      DjButtonPlayType djPlayType,
      int djTouchDurationMs,
    ) onSave,
    Future<void> Function()? onDelete,
  }) async {
    await controller.stopAllPlayback();

    final titleCtrl = TextEditingController(text: initialTitle);
    bool dopagakiRandom = isDjTab ? false : initialDopagakiRandom;
    final safeMaxSec = max(1.0, maxSec);
    double startSec = initialStartSec.clamp(0.0, max(0.0, safeMaxSec - 0.5));
    double endSec =
        initialEndSec.clamp(min(safeMaxSec, startSec + 0.5), safeMaxSec);
    double volume = initialVolume.clamp(0.0, 1.0);
    DjButtonPlayType djPlayType = initialDjPlayType;
    double djTouchSec =
        (initialDjTouchDurationMs / 1000.0).clamp(0.2, 15.0);
    double lastPreviewPosSec = startSec;
    int? lastPreviewDurationMs;
    Timer? debounce;

    void schedulePreview(
      double seekSec,
      double vol, {
      int? durationMs,
    }) {
      lastPreviewPosSec = seekSec;
      lastPreviewDurationMs = durationMs;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: filePath,
          isAsset: isAsset,
          seekMs: (seekSec * 1000).round(),
          volume: vol,
          durationMs: durationMs,
        );
      });
    }

    schedulePreview(startSec, volume);

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) {
          return AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: Text(dialogTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'ボタン名'),
                  ),
                  const SizedBox(height: 12),
                  if (isDjTab) ...[
                    const Text(
                      'DJボタン再生タイプ',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                    SegmentedButton<DjButtonPlayType>(
                      segments: const [
                        ButtonSegment<DjButtonPlayType>(
                          value: DjButtonPlayType.hold,
                          label: Text(
                            '押している間',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                        ButtonSegment<DjButtonPlayType>(
                          value: DjButtonPlayType.timed,
                          label: Text(
                            '指定時間再生',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ],
                      selected: {djPlayType},
                      onSelectionChanged: (set) {
                        if (set.isNotEmpty) {
                          setLocal(() => djPlayType = set.first);
                        }
                      },
                    ),
                    if (djPlayType == DjButtonPlayType.timed) ...[
                      const SizedBox(height: 10),
                      Text(
                        'タッチ後再生時間: ${djTouchSec.toStringAsFixed(1)}秒（重ね再生対応）',
                      ),
                      Slider(
                        min: 0.2,
                        max: 15.0,
                        divisions: 148,
                        value: djTouchSec.clamp(0.2, 15.0),
                        onChanged: (v) {
                          setLocal(() => djTouchSec = v);
                          schedulePreview(
                            startSec,
                            volume,
                            durationMs: (v * 1000).round(),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                  ],
                  _AlignedRangeBar(
                    labelText: '再生区間',
                    startValue: startSec,
                    endValue: endSec,
                    minBound: 0.0,
                    maxBound: safeMaxSec,
                    minGap: 0.5,
                    summaryBuilder: (s, e) =>
                        '開始: ${s.toStringAsFixed(1)}秒  〜  終了: ${e.toStringAsFixed(1)}秒',
                    onChanged: (s, e, thumb) {
                      setLocal(() {
                        startSec = s;
                        endSec = e;
                      });
                      if (thumb == 'start') {
                        final remainMs = max(200, ((e - s) * 1000).round());
                        schedulePreview(s, volume, durationMs: remainMs);
                      } else {
                        final seekSec = max(s, e - 2.0);
                        final spanMs = max(200, ((e - seekSec) * 1000).round());
                        schedulePreview(
                          seekSec,
                          volume,
                          durationMs: spanMs,
                        );
                      }
                    },
                  ),
                  if (!isDjTab) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('ドパガキ機能（ランダム再生）'),
                      subtitle: Text(
                        dopagakiRandom
                            ? 'ON: 開始位置〜終了位置の間で自動間隔までリピート'
                            : 'OFF: 開始位置から終了位置まで再生',
                      ),
                      value: dopagakiRandom,
                      onChanged: (v) {
                        setLocal(() {
                          dopagakiRandom = v;
                          if (dopagakiRandom && endSec < startSec + 0.5) {
                            endSec = min(safeMaxSec, startSec + 0.5);
                          }
                        });
                        final remainMs =
                            max(200, ((endSec - startSec) * 1000).round());
                        schedulePreview(startSec, volume, durationMs: remainMs);
                      },
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text('音量: ${(volume * 100).round()}%'),
                  Slider(
                    min: 0.0,
                    max: 1.0,
                    value: volume,
                    onChanged: (v) {
                      setLocal(() => volume = v);
                      schedulePreview(
                        lastPreviewPosSec,
                        volume,
                        durationMs: lastPreviewDurationMs,
                      );
                    },
                  ),
                  if (onDelete != null) ...[
                    const Divider(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: ctx,
                            builder: (cCtx) => AlertDialog(
                              backgroundColor: const Color(0xFF1B1B2B),
                              title: const Text('ボタンの削除'),
                              content: Text('「${titleCtrl.text}」を削除しますか？'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(cCtx, false),
                                  child: const Text('キャンセル'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  onPressed: () => Navigator.pop(cCtx, true),
                                  child: const Text('削除する'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true && ctx.mounted) {
                            Navigator.pop(ctx, 'delete');
                          }
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('このボタンを削除'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'cancel'),
                child: const Text('キャンセル'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'save'),
                child: const Text('保存'),
              ),
            ],
          );
        },
      ),
    );

    debounce?.cancel();
    await controller.stopPreviewPlayback();

    if (result == 'delete' && onDelete != null) {
      await onDelete();
    } else if (result == 'save') {
      await onSave(
        titleCtrl.text,
        isDjTab ? false : dopagakiRandom,
        (startSec * 1000).round(),
        (endSec * 1000).round(),
        volume,
        djPlayType,
        (djTouchSec * 1000).round(),
      );
    }
  }

  Future<void> _showColumnPickerDialog() async {
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF151522),
        title: const Text('列数を選択'),
        children: [2, 3, 4]
            .map(
              (c) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, c),
                child: Row(
                  children: [
                    Text('$c列', style: const TextStyle(fontSize: 15)),
                    const Spacer(),
                    if (controller.currentLabel.gridColumns == c)
                      const Icon(Icons.check, color: Color(0xFF00F0FF)),
                  ],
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

  Future<void> _promptTitleAndSaveClip({
    required BuildContext sheetContext,
    required double startRelSec,
    required double endRelSec,
    required double volume,
    required String defaultTitle,
    required VoidCallback onSavedSuccess,
  }) async {
    final startMs = (startRelSec * 1000).round();
    final endMs = max(startMs + 500, (endRelSec * 1000).round());

    if (controller.isClipRangeAlreadySaved(startMs: startMs, endMs: endMs)) {
      _showInstantSnackBar('保存済みです');
      return;
    }

    final titleInputCtrl = TextEditingController(text: defaultTitle);
    final confirmedTitle = await showDialog<String?>(
      context: sheetContext,
      builder: (dCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1B2B),
        title: const Text('タイトルを入力して保存'),
        content: TextField(
          controller: titleInputCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'タイトル',
            hintText: '例: 最高のドロップ区間',
          ),
          onSubmitted: (val) => Navigator.pop(dCtx, val),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, null),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dCtx, titleInputCtrl.text),
            child: const Text('保存する'),
          ),
        ],
      ),
    );

    if (confirmedTitle == null) return;

    _showInstantSnackBar('保存しました。');
    unawaited(
      controller.saveTimelineClip(
        title: confirmedTitle,
        startRelMs: startMs,
        endRelMs: endMs,
        volume: volume,
      ),
    );
    onSavedSuccess();
  }

  Future<void> _showRevivalClippingModal() async {
    await controller.stopAllPlayback();

    final events = controller.recordedEvents;
    if (events.isEmpty) {
      controller.clearRecordedBuffer();
      _showInstantSnackBar('録音中にアプリ内で音声が再生されなかったため、切り抜きデータがありません。');
      return;
    }

    final totalTimelineSec = max(
      1.0,
      controller.recordedTimelineDurationMs / 1000.0,
    );
    double startRelSec = 0.0;
    double endRelSec = min(
      MuseumController.maxClipDurationSec.toDouble(),
      totalTimelineSec,
    );
    double vol = 1.0;
    Timer? debounce;

    void scheduleTimelinePreview(double seekSec, double volumeVal, {int? durMs}) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewTimelineRange(
          startRelMs: (seekSec * 1000).round(),
          endRelMs: durMs != null
              ? ((seekSec * 1000).round() + durMs)
              : (endRelSec * 1000).round(),
          volume: volumeVal,
        );
      });
    }

    scheduleTimelinePreview(startRelSec, vol);

    Future<bool> confirmExitClipping(BuildContext dialogCtx) async {
      final shouldExit = await showDialog<bool>(
        context: dialogCtx,
        builder: (cCtx) => AlertDialog(
          backgroundColor: const Color(0xFF1B1B2B),
          title: const Text('切り抜きを終了しますか？'),
          content: const Text(
            '画面を閉じると今回の録音履歴は破棄され、あとから切り抜けなくなります。\n終了してもよろしいですか？',
            style: TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(cCtx, false),
              child: const Text('続ける'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pop(cCtx, true),
              child: const Text('終了する'),
            ),
          ],
        ),
      );
      return shouldExit == true;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFF151522),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (await confirmExitClipping(ctx) && ctx.mounted) {
            controller.clearRecordedBuffer();
            Navigator.pop(ctx);
          }
        },
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final maxEndForStart = min(
              totalTimelineSec,
              startRelSec + MuseumController.maxClipDurationSec,
            );
            if (endRelSec > maxEndForStart) {
              endRelSec = maxEndForStart;
            }
            if (endRelSec <= startRelSec) {
              endRelSec = min(totalTimelineSec, startRelSec + 0.5);
            }

            final activeInWindow = controller.eventsInTimelineWindow(
              startRelMs: (startRelSec * 1000).round(),
              endRelMs: (endRelSec * 1000).round(),
            );
            final alreadySaved = controller.isClipRangeAlreadySaved(
              startMs: (startRelSec * 1000).round(),
              endMs: max(
                (startRelSec * 1000).round() + 500,
                (endRelSec * 1000).round(),
              ),
            );

            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '時間軸切り抜き保存（最大15秒・同時再生まとめ）',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () async {
                          if (await confirmExitClipping(ctx) && ctx.mounted) {
                            controller.clearRecordedBuffer();
                            Navigator.pop(ctx);
                          }
                        },
                      ),
                    ],
                  ),
                  Text(
                    '録音タイムライン: ${totalTimelineSec.toStringAsFixed(1)}秒 / 該当区間の再生: ${activeInWindow.length}件',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  if (activeInWindow.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '鳴っていた音源: ${activeInWindow.map((e) => e.title).toSet().join(" + ")}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF00F0FF),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _AlignedRangeBar(
                    labelText: '切り抜き時間軸',
                    startValue: startRelSec,
                    endValue: endRelSec,
                    minBound: 0.0,
                    maxBound: totalTimelineSec,
                    minGap: 0.5,
                    summaryBuilder: (s, e) {
                      final clampedE = min(
                        e,
                        min(
                          totalTimelineSec,
                          s + MuseumController.maxClipDurationSec,
                        ),
                      );
                      return '開始: ${s.toStringAsFixed(1)}s  〜  終了: ${clampedE.toStringAsFixed(1)}s（${(clampedE - s).toStringAsFixed(1)}s / 最大15s）';
                    },
                    onChanged: (s, e, thumb) {
                      setLocal(() {
                        startRelSec = s;
                        endRelSec = min(
                          e,
                          min(
                            totalTimelineSec,
                            s + MuseumController.maxClipDurationSec,
                          ),
                        );
                        if (endRelSec - startRelSec < 0.5) {
                          endRelSec = min(totalTimelineSec, startRelSec + 0.5);
                        }
                      });
                      if (thumb == 'start') {
                        scheduleTimelinePreview(startRelSec, vol);
                      } else {
                        scheduleTimelinePreview(
                          max(startRelSec, endRelSec - 2.0),
                          vol,
                        );
                      }
                    },
                  ),
                  Text('音量: ${(vol * 100).round()}%'),
                  Slider(
                    min: 0.0,
                    max: 1.0,
                    value: vol,
                    onChanged: (v) {
                      setLocal(() => vol = v);
                      scheduleTimelinePreview(startRelSec, vol);
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: alreadySaved
                            ? Colors.white24
                            : const Color(0xFFFF2A85),
                      ),
                      onPressed: () {
                        final defaultTitle =
                            '切り抜き ${startRelSec.toStringAsFixed(1)}s-${endRelSec.toStringAsFixed(1)}s';
                        _promptTitleAndSaveClip(
                          sheetContext: sCtx,
                          startRelSec: startRelSec,
                          endRelSec: endRelSec,
                          volume: vol,
                          defaultTitle: defaultTitle,
                          onSavedSuccess: () {
                            if (sCtx.mounted) setLocal(() {});
                          },
                        );
                      },
                      icon: Icon(
                        alreadySaved ? Icons.check : Icons.content_cut,
                      ),
                      label: Text(
                        alreadySaved ? '保存済みです' : 'タイトルを入力して保存',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    debounce?.cancel();
    await controller.stopPreviewPlayback();
  }

  Future<void> _openRevivalClipSettings(RevivalClipModel clip) async {
    await controller.stopAllPlayback();

    final nameCtrl = TextEditingController(text: clip.title);
    double vol = clip.volume;
    Timer? debounce;

    void previewVol(double v) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewTimelineRange(
          startRelMs: clip.startRelMs,
          endRelMs: clip.endRelMs,
          volume: v,
          layers: clip.layers,
        );
      });
    }

    final action = await showDialog<String>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (_, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: const Text('リバイバルボタン設定'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: '名称'),
              ),
              const SizedBox(height: 12),
              Text('音量: ${(vol * 100).round()}%'),
              Slider(
                min: 0.0,
                max: 1.0,
                value: vol,
                onChanged: (v) {
                  setLocal(() => vol = v);
                  previewVol(vol);
                },
              ),
              const Divider(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: dCtx,
                      builder: (cCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1B1B2B),
                        title: const Text('削除の確認'),
                        content: Text('「${clip.title}」を削除しますか？'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(cCtx, false),
                            child: const Text('キャンセル'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                            ),
                            onPressed: () => Navigator.pop(cCtx, true),
                            child: const Text('削除する'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && dCtx.mounted) {
                      Navigator.pop(dCtx, 'delete');
                    }
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('削除する'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx, 'cancel'),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dCtx, 'save'),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    debounce?.cancel();
    await controller.stopPreviewPlayback();

    if (action == 'delete') {
      await controller.deleteRevivalClip(clip.id);
      _showInstantSnackBar('削除しました。');
    } else if (action == 'save') {
      controller.updateRevivalClip(
        clip.id,
        title: nameCtrl.text,
        volume: vol,
      );
      _showInstantSnackBar('保存しました。');
    }
  }

  Future<void> _onDeleteActionButtonPressed() async {
    final count = controller.selectedDeleteCount;
    if (count == 0) {
      controller.exitSelectionDeleteMode();
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1B2B),
        title: const Text('選択削除の確認'),
        content: Text('選択した $count 件を削除しますか？'),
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

    if (confirm == true && mounted) {
      await controller.confirmSelectionDelete();
      _showInstantSnackBar('$count 件を削除しました。');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topHeight = controller.isFullScreen
        ? 36.0
        : max(136.0, screenHeight * 0.16).toDouble();

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeController, _glitchController]),
      builder: (context, _) {
        final shakeDx = sin(_shakeController.value * pi * 6) *
            6.0 *
            (1.0 - _shakeController.value);
        final glitchOpacity = _glitchController.isAnimating
            ? (1.0 - _glitchController.value) * 0.18
            : 0.0;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/bg_main.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
              Container(
                color: const Color(0xFF0A0A10).withOpacity(0.55),
              ),
              Transform.translate(
                offset: Offset(shakeDx, 0),
                child: SafeArea(
                  child: Column(
                    children: [
                      SizedBox(
                        height: topHeight,
                        child: _buildTopHeader(),
                      ),
                      _buildSubControlBar(),
                      Expanded(
                        child: Column(
                          children: [
                            if (controller.currentMode == PlayMode.autoTimer)
                              _buildAutoTimerBar(),
                            Expanded(child: _buildMainContentWithDeleteOverlay()),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (glitchOpacity > 0.005)
                IgnorePointer(
                  child: Container(
                    color: const Color(0xFFFF2A85).withOpacity(glitchOpacity),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopHeader() {
    final lockNavigation = controller.isSelectionDeleteMode;

    if (controller.isFullScreen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        color: const Color(0xFF12121D).withOpacity(0.85),
        child: Row(
          children: [
            InkWell(
              onTap: _showAppGuideDialog,
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.only(right: 8, top: 4, bottom: 4),
                child: Icon(Icons.menu, size: 19, color: Colors.white),
              ),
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
                  Icon(
                    Icons.fullscreen_exit,
                    size: 18,
                    color: Color(0xFF00F0FF),
                  ),
                  SizedBox(width: 4),
                  Text(
                    '全画面解除',
                    style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final activeTabId = controller.currentLabel.id;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF12121D).withOpacity(0.85),
        border: const Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: 24,
            child: Row(
              children: [
                InkWell(
                  onTap: _showAppGuideDialog,
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.menu, size: 20, color: Colors.white),
                  ),
                ),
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
                      Text(
                        '全画面',
                        style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: Opacity(
              opacity: lockNavigation ? 0.45 : 1.0,
              child: IgnorePointer(
                ignoring: lockNavigation,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: PlayMode.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final mode = PlayMode.values[idx];
                    final selected = controller.currentMode == mode;
                    return GestureDetector(
                      onTap: () async {
                        final openClip = await controller.setPlayMode(mode);
                        if (openClip && mounted) {
                          await _showRevivalClippingModal();
                        }
                      },
                      onLongPress: () {
                        HapticFeedback.mediumImpact();
                        _showModeDescriptionDialog(mode);
                      },
                      child: Container(
                        width: 96,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E2E),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFFFF2A85)
                                : Colors.white24,
                            width: selected ? 2.0 : 1.0,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              _modeAssetPath(mode),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                            if (!selected)
                              Container(
                                color: Colors.black.withOpacity(0.28),
                              ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                color: selected
                                    ? const Color(0xFFFF2A85).withOpacity(0.88)
                                    : Colors.black.withOpacity(0.68),
                                child: Text(
                                  _modeLabel(mode),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(
            height: 20,
            child: Opacity(
              opacity: lockNavigation ? 0.45 : 1.0,
              child: IgnorePointer(
                ignoring: lockNavigation,
                child: Row(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.visibleTabs.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (_, idx) {
                          final tab = controller.visibleTabs[idx];
                          final isCurrent = tab.id == activeTabId;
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
                      onTap: _showAddTabDialog,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(Icons.add, size: 15, color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubControlBar() {
    final lbl = controller.currentLabel;
    final remaining = lbl.remainingButtons;
    final isRevival = controller.currentMode == PlayMode.revival;
    final inDeleteMode = controller.isSelectionDeleteMode;
    final deleteCount = controller.selectedDeleteCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: const Color(0xFF0E0E17).withOpacity(0.82),
      child: Row(
        children: [
          if (!isRevival && !inDeleteMode) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: controller.isRecordingBuffer
                    ? Colors.orangeAccent
                    : const Color(0xFF23233A),
                foregroundColor:
                    controller.isRecordingBuffer ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: () {
                final started = controller.toggleBufferRecording();
                if (!started && mounted) {
                  _showRevivalClippingModal();
                }
              },
              icon: Icon(
                controller.isRecordingBuffer
                    ? Icons.stop_circle
                    : Icons.fiber_manual_record,
                size: 14,
                color: controller.isRecordingBuffer
                    ? Colors.black
                    : Colors.redAccent,
              ),
              label: Text(
                controller.isRecordingBuffer
                    ? '停止(${controller.recordedBufferSec}s)'
                    : '録音',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (!inDeleteMode) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD62839),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: () => controller.stopAllPlayback(),
              icon: const Icon(Icons.stop, size: 14),
              label: const Text(
                '停止',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 6),
          ],
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: inDeleteMode
                  ? (deleteCount > 0
                      ? Colors.redAccent
                      : const Color(0xFF334155))
                  : const Color(0xFF2A2A40),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(0, 30),
            ),
            onPressed: inDeleteMode
                ? _onDeleteActionButtonPressed
                : () => controller.enterSelectionDeleteMode(),
            icon: Icon(
              inDeleteMode ? Icons.delete_sweep : Icons.check_box_outlined,
              size: 14,
            ),
            label: Text(
              inDeleteMode ? '$deleteCount件削除' : '選択削除',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Spacer(),
          if (!isRevival && !inDeleteMode) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A85),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: _onPlaceButtonPressed,
              icon: const Icon(Icons.add_box_outlined, size: 14),
              label: Text(
                'ボタン配置(残$remaining)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (!inDeleteMode)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: _showColumnPickerDialog,
              child: Text(
                '列(${lbl.gridColumns})',
                style: const TextStyle(fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAutoTimerBar() {
    final pattern = controller.autoTimerPattern;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      color: const Color(0xFF181828).withOpacity(0.88),
      child: Row(
        children: [
          Text(
            '自動間隔: ${controller.autoIntervalSec}秒',
            style: const TextStyle(fontSize: 12),
          ),
          Expanded(
            child: Slider(
              min: 3,
              max: 120,
              value: controller.autoIntervalSec.toDouble(),
              onChanged: (v) => controller.setAutoIntervalSec(v.round()),
            ),
          ),
          Tooltip(
            message: _autoPatternLabel(pattern),
            child: InkWell(
              onTap: () => controller.cycleAutoTimerPattern(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF24243A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF00F0FF).withOpacity(0.6),
                  ),
                ),
                child: Icon(
                  _autoPatternIcon(pattern),
                  size: 18,
                  color: const Color(0xFF00F0FF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContentWithDeleteOverlay() {
    return Stack(
      children: [
        _buildMainContent(),
        if (controller.isSelectionDeleteMode)
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1B2B).withOpacity(0.92),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFF2A85),
                      width: 1.2,
                    ),
                  ),
                  child: const Text(
                    '選択削除中です',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMainContent() {
    if (controller.currentMode == PlayMode.revival) {
      return _buildRevivalExhibitionGrid();
    }
    if (controller.currentMode == PlayMode.dj) {
      return _buildDjKeyboardGrid();
    }
    return _buildStandardButtonsGrid();
  }

  Widget _buildButtonPadGraphic({
    required bool isPlaying,
    required bool isHighlighted,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: const Color(0xFF00F0FF).withOpacity(0.55),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          isPlaying
              ? 'assets/images/button_red_active.gif'
              : 'assets/images/button_red_normal.png',
          fit: BoxFit.contain,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildDeleteCheckboxOverlay({required bool checked}) {
    return Positioned(
      top: 4,
      left: 4,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: checked
              ? const Color(0xFFFF2A85)
              : const Color(0xFF12121D).withOpacity(0.85),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: checked ? const Color(0xFFFF2A85) : Colors.white70,
            width: 1.8,
          ),
        ),
        child: checked
            ? const Icon(Icons.check, size: 15, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildSingleLineButtonTitle({
    required String title,
    required VoidCallback onDoubleTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: onDoubleTap,
      child: Container(
        height: 22,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _MarqueeSingleLineText(text: title),
      ),
    );
  }

  Widget _buildRevivalExhibitionGrid() {
    final clips = controller.revivalClips;
    if (clips.isEmpty) {
      return const Center(
        child: Text(
          '他のモードで録音・切り抜き保存した\n「15秒の奇跡」がここに展示されます',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
      );
    }

    final inDeleteMode = controller.isSelectionDeleteMode;
    final cols = controller.currentLabel.gridColumns;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: cols == 2 ? 1.15 : 0.98,
      ),
      itemCount: clips.length,
      itemBuilder: (_, idx) {
        final clip = clips[idx];
        final isPlaying = controller.playingRevivalClipId == clip.id;
        final checked = controller.isSelectedForDelete(clip.id);
        return Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (inDeleteMode) {
                    controller.toggleDeleteSelection(clip.id);
                  } else {
                    controller.playRevivalClip(clip);
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildButtonPadGraphic(
                      isPlaying: isPlaying,
                      isHighlighted: false,
                    ),
                    if (clip.isNew && !inDeleteMode)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00F0FF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'NEW',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    if (inDeleteMode)
                      _buildDeleteCheckboxOverlay(checked: checked),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            _buildSingleLineButtonTitle(
              title: clip.title,
              onDoubleTap: () {
                if (!inDeleteMode) _openRevivalClipSettings(clip);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDjKeyboardGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns;
    final inDeleteMode = controller.isSelectionDeleteMode;
    final keys = List.generate(buttons.length, (_) => GlobalKey());

    String? hitTestButtonId(Offset globalPos) {
      for (int i = 0; i < keys.length; i++) {
        final ctx = keys[i].currentContext;
        if (ctx == null) continue;
        final box = ctx.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) continue;
        final rect = box.localToGlobal(Offset.zero) & box.size;
        if (rect.contains(globalPos)) {
          return buttons[i].id;
        }
      }
      return null;
    }

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: inDeleteMode
          ? null
          : (e) => controller.handleDjPointerMove(
                e.pointer,
                hitTestButtonId(e.position),
              ),
      onPointerMove: inDeleteMode
          ? null
          : (e) => controller.handleDjPointerMove(
                e.pointer,
                hitTestButtonId(e.position),
              ),
      onPointerUp: inDeleteMode
          ? null
          : (e) => controller.handleDjPointerEnd(e.pointer),
      onPointerCancel: inDeleteMode
          ? null
          : (e) => controller.handleDjPointerEnd(e.pointer),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: cols == 2 ? 1.15 : 0.98,
        ),
        itemCount: buttons.length,
        itemBuilder: (_, idx) {
          final btn = buttons[idx];
          final isPlaying = controller.activeButtonIds.contains(btn.id);
          final checked = controller.isSelectedForDelete(btn.id);
          return Column(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: inDeleteMode
                      ? () => controller.toggleDeleteSelection(btn.id)
                      : null,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SizedBox.expand(
                        key: keys[idx],
                        child: _buildButtonPadGraphic(
                          isPlaying: isPlaying,
                          isHighlighted: false,
                        ),
                      ),
                      if (inDeleteMode)
                        _buildDeleteCheckboxOverlay(checked: checked),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _buildSingleLineButtonTitle(
                title: btn.title,
                onDoubleTap: () {
                  if (!inDeleteMode) _openButtonSettings(btn);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStandardButtonsGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns;
    final inDeleteMode = controller.isSelectionDeleteMode;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: cols == 2 ? 1.15 : 0.98,
      ),
      itemCount: buttons.length,
      itemBuilder: (_, idx) {
        final btn = buttons[idx];
        final isPlaying = controller.activeButtonIds.contains(btn.id);
        final checked = controller.isSelectedForDelete(btn.id);

        Widget buildTile({bool isHighlighted = false, bool dragging = false}) {
          return Column(
            children: [
              Expanded(
                child: Opacity(
                  opacity: dragging ? 0.85 : 1.0,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildButtonPadGraphic(
                        isPlaying: isPlaying,
                        isHighlighted: isHighlighted,
                      ),
                      if (inDeleteMode)
                        _buildDeleteCheckboxOverlay(checked: checked),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _buildSingleLineButtonTitle(
                title: btn.title,
                onDoubleTap: () {
                  if (!inDeleteMode) _openButtonSettings(btn);
                },
              ),
            ],
          );
        }

        if (inDeleteMode) {
          return GestureDetector(
            onTap: () => controller.toggleDeleteSelection(btn.id),
            child: buildTile(),
          );
        }

        return DragTarget<int>(
          onAcceptWithDetails: (details) =>
              controller.moveOrSwapButton(details.data, idx),
          builder: (_, candidateData, __) {
            return LongPressDraggable<int>(
              data: idx,
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: 112,
                  height: 112,
                  child: buildTile(isHighlighted: true, dragging: true),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: buildTile()),
              child: GestureDetector(
                onTap: () => controller.onButtonTapped(btn),
                child: buildTile(isHighlighted: candidateData.isNotEmpty),
              ),
            );
          },
        );
      },
    );
  }
}

class _MarqueeSingleLineText extends StatefulWidget {
  final String text;

  const _MarqueeSingleLineText({required this.text});

  @override
  State<_MarqueeSingleLineText> createState() => _MarqueeSingleLineTextState();
}

class _MarqueeSingleLineTextState extends State<_MarqueeSingleLineText> {
  final ScrollController _scrollController = ScrollController();
  Timer? _startTimer;
  Timer? _restartTimer;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _setupMarquee());
  }

  @override
  void didUpdateWidget(covariant _MarqueeSingleLineText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _resetAndSetup();
    }
  }

  void _resetAndSetup() {
    _startTimer?.cancel();
    _restartTimer?.cancel();
    _isAnimating = false;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _setupMarquee());
  }

  void _setupMarquee() {
    if (!mounted || !_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 1.0) return;

    _startTimer?.cancel();
    _startTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted || !_scrollController.hasClients) return;
      _runScrollLoop();
    });
  }

  Future<void> _runScrollLoop() async {
    if (!mounted || !_scrollController.hasClients || _isAnimating) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 1.0) return;

    _isAnimating = true;
    final durationMs = max(1200, (maxScroll * 35).round());
    try {
      await _scrollController.animateTo(
        maxScroll,
        duration: Duration(milliseconds: durationMs),
        curve: Curves.linear,
      );
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(0);
      _isAnimating = false;
      _restartTimer = Timer(const Duration(milliseconds: 700), () {
        if (mounted) _runScrollLoop();
      });
    } catch (_) {
      _isAnimating = false;
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _restartTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Text(
        widget.text,
        maxLines: 1,
        softWrap: false,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _AlignedRangeBar extends StatefulWidget {
  final String labelText;
  final double startValue;
  final double endValue;
  final double minBound;
  final double maxBound;
  final double minGap;
  final String Function(double startVal, double endVal) summaryBuilder;
  final void Function(double newStart, double newEnd, String activeThumb) onChanged;
  final void Function(double newStart, double newEnd, String activeThumb)? onChangeEnd;

  const _AlignedRangeBar({
    required this.labelText,
    required this.startValue,
    required this.endValue,
    required this.minBound,
    required this.maxBound,
    required this.summaryBuilder,
    required this.onChanged,
    this.minGap = 0.5,
    this.onChangeEnd,
  });

  @override
  State<_AlignedRangeBar> createState() => _AlignedRangeBarState();
}

class _AlignedRangeBarState extends State<_AlignedRangeBar> {
  String? _draggingThumb;

  double get _span => max(0.001, widget.maxBound - widget.minBound);
  double get _effectiveGap => min(widget.minGap, _span * 0.45);

  double _valueToRatio(double v) =>
      ((v - widget.minBound) / _span).clamp(0.0, 1.0);

  double _ratioToValue(double r) =>
      (widget.minBound + r.clamp(0.0, 1.0) * _span);

  void _updateFromLocalDx(double localDx, double trackWidth) {
    if (trackWidth <= 1 || _draggingThumb == null) return;
    final ratio = (localDx / trackWidth).clamp(0.0, 1.0);
    final rawVal = _ratioToValue(ratio);

    double nextStart = widget.startValue.clamp(widget.minBound, widget.maxBound);
    double nextEnd = widget.endValue.clamp(widget.minBound, widget.maxBound);

    if (_draggingThumb == 'start') {
      final maxStart = max(widget.minBound, nextEnd - _effectiveGap);
      nextStart = rawVal.clamp(widget.minBound, maxStart);
      if (nextEnd - nextStart < _effectiveGap) {
        nextEnd = min(widget.maxBound, nextStart + _effectiveGap);
      }
    } else {
      final minEnd = min(widget.maxBound, nextStart + _effectiveGap);
      nextEnd = rawVal.clamp(minEnd, widget.maxBound);
      if (nextEnd - nextStart < _effectiveGap) {
        nextStart = max(widget.minBound, nextEnd - _effectiveGap);
      }
    }

    widget.onChanged(nextStart, nextEnd, _draggingThumb!);
  }

  void _finishDrag() {
    final thumb = _draggingThumb;
    _draggingThumb = null;
    if (thumb != null && widget.onChangeEnd != null) {
      widget.onChangeEnd!(widget.startValue, widget.endValue, thumb);
    }
  }

  @override
  Widget build(BuildContext context) {
    final startRatio = _valueToRatio(widget.startValue);
    final endRatio = _valueToRatio(widget.endValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.summaryBuilder(widget.startValue, widget.endValue),
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            const thumbRadius = 12.0;
            final totalWidth = max(40.0, constraints.maxWidth);
            final trackWidth = max(20.0, totalWidth - thumbRadius * 2);

            final startCenterX = thumbRadius + startRatio * trackWidth;
            final endCenterX = thumbRadius + endRatio * trackWidth;

            double clampDxToTrack(double localX) =>
                (localX - thumbRadius).clamp(0.0, trackWidth);

            return SizedBox(
              height: 44,
              width: totalWidth,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) {
                  final dx = clampDxToTrack(event.localPosition.dx);
                  final distStart = (event.localPosition.dx - startCenterX).abs();
                  final distEnd = (event.localPosition.dx - endCenterX).abs();

                  if ((distStart - distEnd).abs() < 4.0) {
                    _draggingThumb =
                        event.localPosition.dx <= (startCenterX + endCenterX) * 0.5
                            ? 'start'
                            : 'end';
                  } else {
                    _draggingThumb = distStart <= distEnd ? 'start' : 'end';
                  }
                  _updateFromLocalDx(dx, trackWidth);
                },
                onPointerMove: (event) {
                  if (_draggingThumb == null) return;
                  final dx = clampDxToTrack(event.localPosition.dx);
                  _updateFromLocalDx(dx, trackWidth);
                },
                onPointerUp: (_) => _finishDrag(),
                onPointerCancel: (_) => _finishDrag(),
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Positioned(
                      left: thumbRadius,
                      right: thumbRadius,
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Positioned(
                      left: min(startCenterX, endCenterX),
                      width: max(4.0, (endCenterX - startCenterX).abs()),
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00F0FF),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Positioned(
                      left: startCenterX - thumbRadius,
                      child: Container(
                        width: thumbRadius * 2,
                        height: thumbRadius * 2,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _draggingThumb == 'start'
                              ? const Color(0xFF00F0FF)
                              : const Color(0xFF151522),
                          border: Border.all(
                            color: const Color(0xFF00F0FF),
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'S',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _draggingThumb == 'start'
                                  ? Colors.black
                                  : const Color(0xFF00F0FF),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: endCenterX - thumbRadius,
                      child: Container(
                        width: thumbRadius * 2,
                        height: thumbRadius * 2,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _draggingThumb == 'end'
                              ? const Color(0xFFFF2A85)
                              : const Color(0xFF151522),
                          border: Border.all(
                            color: const Color(0xFFFF2A85),
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'E',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _draggingThumb == 'end'
                                  ? Colors.black
                                  : const Color(0xFFFF2A85),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}