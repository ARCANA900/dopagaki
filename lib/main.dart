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
        return '設定した間隔（3秒〜120秒）ごとに、現在のタブ内にあるボタンからランダムで自動再生を行います。';
      case PlayMode.dj:
        return '押している間だけ鳴るホールド再生と、タッチ後に指定時間ぶん独立して重ね再生できるDJボタンで演奏できるモードです。';
      case PlayMode.revival:
        return 'アプリ内で録音（再生履歴・区間記録）して切り抜いた音声を展示・再生する特別モードです。';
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
                '1. 音源の配置とボタン設定',
                '「ボタン配置」から手持ちの音声ファイルを追加できます。ボタン下のボタン名をダブルタップすると、再生区間や音量などの設定を開けます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '2. ドパガキ機能（ランダム区間再生）',
                'ボタン名をダブルタップして設定を開き、ドパガキ機能をONにすると、指定した開始〜終了位置の間でランダムな位置から再生されます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '3. DJモードの操作',
                'ボタンの大きな枠を押す・なぞることで演奏できます。設定はボタン下のボタン名をダブルタップすると開けます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '4. アプリ内音声の録音とリバイバル切り抜き',
                '「録音」を押してからアプリ内でボタンを鳴らし、「停止」すると鳴らした区間を切り抜いてリバイバルモードに保存できます。',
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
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
      initialEndSec:
          btn.rangeEndMs != null ? (btn.rangeEndMs! / 1000).clamp(0.0, maxSec) : maxSec,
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

    final safeMax = max(1.0, maxSec);
    final titleCtrl = TextEditingController(text: initialTitle);
    bool dopagakiRandom = isDjTab ? false : initialDopagakiRandom;

    double startSec = initialStartSec.clamp(0.0, safeMax);
    double endSec = initialEndSec.clamp(0.0, safeMax);
    if (endSec <= startSec) {
      endSec = safeMax;
    }

    double volume = initialVolume.clamp(0.0, 1.0);
    DjButtonPlayType djPlayType = initialDjPlayType;
    double djTouchSec =
        (initialDjTouchDurationMs / 1000.0).clamp(0.2, 15.0);
    double lastPreviewPosSec = startSec;
    Timer? debounce;

    int remainingToEndMs(double seekSec, double targetEndSec) {
      final spanMs = ((targetEndSec - seekSec) * 1000).round();
      return max(300, spanMs);
    }

    void schedulePreview(
      double seekSec,
      double vol, {
      int? durationMs,
      double? targetEndSec,
    }) {
      lastPreviewPosSec = seekSec;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        final computedDur = durationMs ??
            remainingToEndMs(seekSec, targetEndSec ?? safeMax);
        controller.previewAudio(
          filePath: filePath,
          isAsset: isAsset,
          seekMs: (seekSec * 1000).round(),
          volume: vol,
          durationMs: computedDur,
        );
      });
    }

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
                    maxBound: safeMax,
                    minGap: 0.2,
                    summaryBuilder: (s, e) =>
                        '開始: ${s.toStringAsFixed(1)}秒  〜  終了: ${e.toStringAsFixed(1)}秒',
                    onChanged: (s, e, thumb) {
                      setLocal(() {
                        startSec = s;
                        endSec = e;
                      });
                      if (thumb == 'start') {
                        schedulePreview(s, volume, targetEndSec: e);
                      } else {
                        final seekFrom = max(s, e - 2.0);
                        schedulePreview(
                          seekFrom,
                          volume,
                          durationMs: remainingToEndMs(seekFrom, e),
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
                            ? 'ON: 開始位置〜終了位置の間でランダム再生'
                            : 'OFF: 開始位置〜終了位置の区間で再生',
                      ),
                      value: dopagakiRandom,
                      onChanged: (v) {
                        setLocal(() {
                          dopagakiRandom = v;
                          if (dopagakiRandom && endSec < startSec + 0.5) {
                            endSec = min(safeMax, startSec + 0.5);
                          }
                        });
                        schedulePreview(startSec, volume, targetEndSec: endSec);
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
                        targetEndSec: endSec,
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

  Future<void> _showRevivalClippingModal() async {
    await controller.stopAllPlayback();

    final events = controller.recordedEvents;
    if (events.isEmpty) {
      controller.clearRecordedBuffer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('録音中にアプリ内で音声が再生されなかったため、切り抜きデータがありません。'),
          ),
        );
      }
      return;
    }

    int selectedEventIndex = events.length - 1;
    double vol = 1.0;
    Timer? debounce;

    RecordedAudioEvent currentEvent() => events[selectedEventIndex];

    double eventSpanSec(RecordedAudioEvent ev) {
      final span = (ev.endMs - ev.startMs) / 1000.0;
      return max(1.0, span);
    }

    double startRelSec = 0.0;
    double endRelSec = min(
      MuseumController.maxClipDurationSec.toDouble(),
      eventSpanSec(currentEvent()),
    );
    double lastPreviewRelSec = startRelSec;

    final titleCtrl = TextEditingController(
      text: '${currentEvent().title}（切り抜き #${controller.revivalClips.length + 1}）',
    );

    void scheduleClipPreview(
      RecordedAudioEvent ev,
      double relSeekSec,
      double volumeVal, {
      int? durMs,
    }) {
      lastPreviewRelSec = relSeekSec;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        final actualSeekMs = ev.startMs + (relSeekSec * 1000).round();
        final computedDur = durMs ??
            max(300, ((endRelSec - relSeekSec) * 1000).round());
        controller.previewAudio(
          filePath: ev.filePath,
          isAsset: ev.isAsset,
          seekMs: actualSeekMs,
          volume: volumeVal,
          durationMs: computedDur,
        );
      });
    }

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
            final ev = currentEvent();
            final spanSec = eventSpanSec(ev);
            final maxEndForStart = min(
              spanSec,
              startRelSec + MuseumController.maxClipDurationSec,
            );
            if (endRelSec > maxEndForStart) {
              endRelSec = maxEndForStart;
            }
            if (endRelSec <= startRelSec) {
              endRelSec = min(spanSec, startRelSec + 0.5);
            }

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
                          'リバイバル切り抜き保存（最大15秒・複数保存可）',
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
                    '録音中に鳴らした音源: ${events.length}件（バーを動かすと該当箇所を試聴できます）',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  if (events.length > 1) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: events.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (_, idx) {
                          final item = events[idx];
                          final selected = idx == selectedEventIndex;
                          return ChoiceChip(
                            label: Text(
                              '${idx + 1}. ${item.title}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            selected: selected,
                            onSelected: (_) {
                              setLocal(() {
                                selectedEventIndex = idx;
                                startRelSec = 0.0;
                                endRelSec = min(
                                  MuseumController.maxClipDurationSec.toDouble(),
                                  eventSpanSec(currentEvent()),
                                );
                                titleCtrl.text =
                                    '${currentEvent().title}（切り抜き #${controller.revivalClips.length + 1}）';
                              });
                              scheduleClipPreview(
                                currentEvent(),
                                startRelSec,
                                vol,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: '保存名'),
                  ),
                  const SizedBox(height: 10),
                  _AlignedRangeBar(
                    labelText: '切り抜き範囲',
                    startValue: startRelSec,
                    endValue: endRelSec,
                    minBound: 0.0,
                    maxBound: spanSec,
                    minGap: 0.5,
                    summaryBuilder: (s, e) {
                      final clampedE = min(
                        e,
                        min(
                          spanSec,
                          s + MuseumController.maxClipDurationSec,
                        ),
                      );
                      return '開始: ${s.toStringAsFixed(1)}s  終了: ${clampedE.toStringAsFixed(1)}s（${(clampedE - s).toStringAsFixed(1)}s / 最大15s）';
                    },
                    onChanged: (s, e, thumb) {
                      setLocal(() {
                        startRelSec = s;
                        endRelSec = min(
                          e,
                          min(
                            spanSec,
                            s + MuseumController.maxClipDurationSec,
                          ),
                        );
                        if (endRelSec - startRelSec < 0.5) {
                          endRelSec = min(spanSec, startRelSec + 0.5);
                        }
                      });
                      if (thumb == 'start') {
                        scheduleClipPreview(ev, startRelSec, vol);
                      } else {
                        final seekFrom = max(startRelSec, endRelSec - 2.0);
                        scheduleClipPreview(
                          ev,
                          seekFrom,
                          vol,
                          durMs: max(300, ((endRelSec - seekFrom) * 1000).round()),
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
                      scheduleClipPreview(ev, lastPreviewRelSec, vol);
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final absStartMs =
                            ev.startMs + (startRelSec * 1000).round();
                        final absEndMs = max(
                          absStartMs + 500,
                          ev.startMs + (endRelSec * 1000).round(),
                        );
                        await controller.saveRevivalClipFromEvent(
                          event: ev,
                          title: titleCtrl.text,
                          startMs: absStartMs,
                          endMs: absEndMs,
                          volume: vol,
                        );
                        titleCtrl.text =
                            '${ev.title}（切り抜き #${controller.revivalClips.length + 1}）';
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'リバイバルモードに保存しました。続けて別の範囲も保存できます',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.content_cut),
                      label: const Text('この範囲を切り抜き保存'),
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
        controller.previewAudio(
          filePath: clip.sourceFilePath,
          isAsset: clip.isAsset,
          seekMs: clip.startMs,
          volume: v,
          durationMs: clip.durationMs,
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
    } else if (action == 'save') {
      controller.updateRevivalClip(
        clip.id,
        title: nameCtrl.text,
        volume: vol,
      );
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
            children: [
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
                            Expanded(child: _buildMainContent()),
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
    if (controller.isFullScreen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        color: const Color(0xFF12121D),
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
      decoration: const BoxDecoration(
        color: Color(0xFF12121D),
        border: Border(bottom: BorderSide(color: Colors.white12)),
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
                    width: 88,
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
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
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
          SizedBox(
            height: 20,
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
        ],
      ),
    );
  }

  Widget _buildSubControlBar() {
    final lbl = controller.currentLabel;
    final remaining = lbl.remainingButtons;
    final isRevival = controller.currentMode == PlayMode.revival;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: const Color(0xFF0E0E17),
      child: Row(
        children: [
          if (!isRevival) ...[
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
          const Spacer(),
          if (!isRevival) ...[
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: const Color(0xFF181828),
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
        ],
      ),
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

  double _gridAspectRatioForColumns(int cols) {
    switch (cols) {
      case 2:
        return 1.05;
      case 3:
        return 0.92;
      case 4:
      default:
        return 0.82;
    }
  }

  Widget _buildButtonWithBottomTitle({
    required Widget padWidget,
    required String title,
    required VoidCallback onDoubleTapTitle,
    bool isPlaying = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: padWidget),
        const SizedBox(height: 4),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTap: onDoubleTapTitle,
          child: Container(
            height: 22,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF12121C),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isPlaying
                    ? const Color(0xFF00F0FF).withOpacity(0.75)
                    : Colors.white12,
              ),
            ),
            child: _AutoScrollingSingleLineTitle(
              text: title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isPlaying ? const Color(0xFF00F0FF) : Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRevivalExhibitionGrid() {
    final clips = controller.revivalClips;
    if (clips.isEmpty) {
      return const Center(
        child: Text(
          '他のモードで録音・切り抜き保存した\n「15秒の奇跡」がここに展示されます',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, height: 1.5),
        ),
      );
    }

    final cols = controller.currentLabel.gridColumns.clamp(2, 4);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
        childAspectRatio: _gridAspectRatioForColumns(cols),
      ),
      itemCount: clips.length,
      itemBuilder: (_, idx) {
        final clip = clips[idx];
        final isPlaying = controller.playingRevivalClipId == clip.id;

        final pad = GestureDetector(
          onTap: () => controller.playRevivalClip(clip),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.32)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPlaying ? const Color(0xFFFF2A85) : Colors.white12,
                width: isPlaying ? 2.0 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (clip.isNew)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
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
                const Spacer(),
                Center(
                  child: Icon(
                    isPlaying ? Icons.graphic_eq : Icons.play_arrow_rounded,
                    size: cols >= 4 ? 26 : 34,
                    color: isPlaying ? const Color(0xFF00F0FF) : Colors.white70,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(clip.durationMs / 1000.0).toStringAsFixed(1)}s / ${(clip.volume * 100).round()}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: Colors.white54),
                ),
              ],
            ),
          ),
        );

        return _buildButtonWithBottomTitle(
          padWidget: pad,
          title: clip.title,
          isPlaying: isPlaying,
          onDoubleTapTitle: () => _openRevivalClipSettings(clip),
        );
      },
    );
  }

  Widget _buildDjKeyboardGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns.clamp(2, 4);
    final padKeys = List.generate(buttons.length, (_) => GlobalKey());

    String? hitTestButtonId(Offset globalPos) {
      for (int i = 0; i < padKeys.length; i++) {
        final ctx = padKeys[i].currentContext;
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
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => controller.handleDjPointerMove(
        e.pointer,
        hitTestButtonId(e.position),
      ),
      onPointerMove: (e) => controller.handleDjPointerMove(
        e.pointer,
        hitTestButtonId(e.position),
      ),
      onPointerUp: (e) => controller.handleDjPointerEnd(e.pointer),
      onPointerCancel: (e) => controller.handleDjPointerEnd(e.pointer),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 8,
          mainAxisSpacing: 10,
          childAspectRatio: _gridAspectRatioForColumns(cols),
        ),
        itemCount: buttons.length,
        itemBuilder: (_, idx) {
          final btn = buttons[idx];
          final isPlaying = controller.activeButtonIds.contains(btn.id);
          final isTimed = btn.djPlayType == DjButtonPlayType.timed;

          final pad = Container(
            key: padKeys[idx],
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.36)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPlaying ? const Color(0xFFFF2A85) : Colors.white12,
                width: isPlaying ? 2.0 : 1.0,
              ),
              boxShadow: isPlaying
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF2A85).withOpacity(0.35),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: isTimed
                        ? const Color(0xFF00F0FF).withOpacity(0.2)
                        : Colors.white12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isTimed
                        ? '${(btn.djTouchDurationMs / 1000).toStringAsFixed(1)}s重ね'
                        : '押下中',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: isTimed
                          ? const Color(0xFF00F0FF)
                          : Colors.white70,
                    ),
                  ),
                ),
                const Spacer(),
                Center(
                  child: Icon(
                    isPlaying ? Icons.graphic_eq : Icons.piano,
                    size: cols >= 4 ? 26 : 34,
                    color: isPlaying ? Colors.white : Colors.white54,
                  ),
                ),
                const Spacer(),
              ],
            ),
          );

          return _buildButtonWithBottomTitle(
            padWidget: pad,
            title: btn.title,
            isPlaying: isPlaying,
            onDoubleTapTitle: () => _openButtonSettings(btn),
          );
        },
      ),
    );
  }

  Widget _buildStandardButtonsGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns.clamp(2, 4);

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
        childAspectRatio: _gridAspectRatioForColumns(cols),
      ),
      itemCount: buttons.length,
      itemBuilder: (_, idx) {
        final btn = buttons[idx];
        final isPlaying = controller.activeButtonIds.contains(btn.id);

        Widget pad({bool dragging = false}) {
          return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.32)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: dragging
                    ? Colors.amber
                    : (isPlaying ? const Color(0xFFFF2A85) : Colors.white12),
                width: isPlaying ? 2.0 : 1.0,
              ),
              boxShadow: isPlaying
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF2A85).withOpacity(0.35),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (btn.isAsset)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'SAMPLE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      btn.dopagakiRandom ? 'RANDOM' : 'RANGE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: btn.dopagakiRandom
                            ? const Color(0xFF00F0FF)
                            : Colors.white38,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: Icon(
                    isPlaying ? Icons.graphic_eq : Icons.volume_up_rounded,
                    size: cols >= 4 ? 26 : 34,
                    color: isPlaying ? Colors.white : Colors.white54,
                  ),
                ),
                const Spacer(),
              ],
            ),
          );
        }

        final interactivePad = DragTarget<int>(
          onAcceptWithDetails: (details) =>
              controller.moveOrSwapButton(details.data, idx),
          builder: (_, candidateData, __) {
            return LongPressDraggable<int>(
              data: idx,
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: 110,
                  height: 90,
                  child: pad(dragging: true),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: pad()),
              child: GestureDetector(
                onTap: () => controller.onButtonTapped(btn),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: candidateData.isNotEmpty
                        ? [
                            BoxShadow(
                              color: const Color(0xFF00F0FF).withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: pad(),
                ),
              ),
            );
          },
        );

        return _buildButtonWithBottomTitle(
          padWidget: interactivePad,
          title: btn.title,
          isPlaying: isPlaying,
          onDoubleTapTitle: () => _openButtonSettings(btn),
        );
      },
    );
  }
}

class _AutoScrollingSingleLineTitle extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _AutoScrollingSingleLineTitle({
    required this.text,
    required this.style,
  });

  @override
  State<_AutoScrollingSingleLineTitle> createState() =>
      _AutoScrollingSingleLineTitleState();
}

class _AutoScrollingSingleLineTitleState
    extends State<_AutoScrollingSingleLineTitle> {
  final ScrollController _scrollController = ScrollController();
  Timer? _loopTimer;
  bool _isDisposed = false;
  bool _overflows = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScrollLoopIfNeeded());
  }

  @override
  void didUpdateWidget(covariant _AutoScrollingSingleLineTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _loopTimer?.cancel();
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _startScrollLoopIfNeeded());
    }
  }

  void _startScrollLoopIfNeeded() {
    if (_isDisposed || !_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    final hasOverflow = maxExtent > 1.0;
    if (_overflows != hasOverflow && mounted) {
      setState(() => _overflows = hasOverflow);
    }
    if (!hasOverflow) return;

    _loopTimer?.cancel();
    _loopTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (_isDisposed || !_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (target <= 1.0) return;

      final durationMs = (target * 35).round().clamp(900, 4500);
      await _scrollController.animateTo(
        target,
        duration: Duration(milliseconds: durationMs),
        curve: Curves.easeInOut,
      );
      if (_isDisposed || !_scrollController.hasClients) return;
      await Future.delayed(const Duration(milliseconds: 700));
      if (_isDisposed || !_scrollController.hasClients) return;
      await _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _loopTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Align(
        alignment: _overflows ? Alignment.centerLeft : Alignment.center,
        child: Text(
          widget.text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          style: widget.style,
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