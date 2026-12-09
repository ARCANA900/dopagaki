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
  late final AnimationController _turntableSpinController;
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
    _turntableSpinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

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
    if (controller.turntablePlaying || controller.isTurntableScratching) {
      if (!_turntableSpinController.isAnimating) {
        _turntableSpinController.repeat();
      }
    } else if (_turntableSpinController.isAnimating) {
      _turntableSpinController.stop();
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
    _turntableSpinController.dispose();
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
        return '最大3曲の音楽ファイルを登録できる1ターンテーブルと、押下中再生／指定時間重ね再生に対応したDJボタンで演奏できるモードです。';
      case PlayMode.revival:
        return '録音バッファから切り出した音声や、過去のアーカイブ音源を展示・再生する特別モードです。';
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
                '1. 音源の配置と録音',
                '「ボタン配置」から手持ちの音声ファイルを追加できます。また、「録音」ボタンで音声を録り、リバイバル用の切り抜き保存も可能です。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '2. ドパガキ機能（ランダム区間再生）',
                '各ボタン右上の「⋮」メニューから設定を開き、ドパガキ機能をONにすると、指定した開始〜終了位置の間でランダムな位置から再生されます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '3. DJモードの操作',
                'ターンテーブルは最大3曲まで音楽ファイルを直接登録（事前読み込み）できます。なぞり操作でスクラッチ再生、指を離すとそのまま再生、再生中タップで停止します。ボタンは設定から「押している間再生」または「指定時間再生（重ね再生）」を選べます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '4. ボタンの並び替えとモード切替',
                '通常モードではボタンを長押しドラッグで並び替え可能。上部のモードボタンはタップで切替、長押しで説明を表示します。',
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


  (double, double) _initialInsetRange(
    double rawStart,
    double? rawEnd,
    double maxSec, {
    double minGap = 0.5,
  }) {
    final safeMax = max(1.0, maxSec);
    final gap = min(minGap, safeMax * 0.25);
    final insetMin = min(safeMax * 0.08, safeMax * 0.2);
    final insetMax = max(insetMin + gap, safeMax - insetMin);

    double s = rawStart;
    double e = rawEnd ?? safeMax;

    // Keep start away from exact 0.0 and end away from exact maxSec when possible
    if (s <= 0.001 && safeMax > gap * 2) {
      s = insetMin;
    }
    if ((e >= safeMax - 0.001 || rawEnd == null) && safeMax > gap * 2) {
      e = insetMax;
    }

    s = s.clamp(0.0, max(0.0, safeMax - gap));
    e = e.clamp(min(safeMax, s + gap), safeMax);
    if (e - s < gap) {
      if (s + gap <= safeMax) {
        e = s + gap;
      } else {
        s = max(0.0, safeMax - gap);
        e = safeMax;
      }
    }
    return (s, e);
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
        title: const Text('手元のボタンが0個です'),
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
      isDjTab: isDj,
      initialTitle: btn.title,
      initialDopagakiRandom: btn.dopagakiRandom,
      initialStartSec: (btn.rangeStartMs / 1000).clamp(0.0, maxSec),
      initialEndSec:
          btn.rangeEndMs != null ? btn.rangeEndMs! / 1000 : maxSec,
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
    final insetRange = _initialInsetRange(
      initialStartSec,
      initialEndSec,
      maxSec,
      minGap: 0.5,
    );
    double startSec = insetRange.$1;
    double endSec = insetRange.$2;
    double volume = initialVolume.clamp(0.0, 1.0);
    DjButtonPlayType djPlayType = initialDjPlayType;
    double djTouchSec =
        (initialDjTouchDurationMs / 1000.0).clamp(0.2, 15.0);
    double lastPreviewPosSec = startSec;
    Timer? debounce;

    void schedulePreview(double seekSec, double vol, {int durationMs = 2500}) {
      lastPreviewPosSec = seekSec;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: filePath,
          seekMs: (seekSec * 1000).round(),
          volume: vol,
          durationMs: durationMs,
        );
      });
    }

    schedulePreview(startSec, volume, durationMs: 2000);

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) {
          final hasEnd = isDjTab || dopagakiRandom;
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
                  if (hasEnd) ...[
                    _AlignedRangeBar(
                      labelText: '再生区間',
                      startValue: startSec,
                      endValue: endSec,
                      minBound: 0.0,
                      maxBound: max(1.0, maxSec),
                      minGap: 0.5,
                      summaryBuilder: (s, e) =>
                          '開始: ${s.toStringAsFixed(1)}秒  〜  終了: ${e.toStringAsFixed(1)}秒',
                      onChanged: (s, e, thumb) {
                        setLocal(() {
                          startSec = s;
                          endSec = e;
                        });
                        if (thumb == 'start') {
                          schedulePreview(s, volume);
                        } else {
                          schedulePreview(max(s, e - 2.0), volume, durationMs: 2200);
                        }
                      },
                    ),
                  ] else ...[
                    _AlignedRangeBar(
                      labelText: '開始位置',
                      startValue: startSec,
                      endValue: max(startSec + 0.5, maxSec),
                      minBound: 0.0,
                      maxBound: max(1.0, maxSec),
                      minGap: 0.5,
                      summaryBuilder: (s, _) =>
                          '開始位置: ${s.toStringAsFixed(1)}秒',
                      onChanged: (s, _, __) {
                        setLocal(() => startSec = s);
                        schedulePreview(s, volume);
                      },
                    ),
                  ],
                  if (!isDjTab) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('ドパガキ機能（ランダム再生）'),
                      subtitle: Text(
                        dopagakiRandom
                            ? 'ON: 開始位置〜終了位置の間でランダム再生'
                            : 'OFF: 開始位置からそのまま再生',
                      ),
                      value: dopagakiRandom,
                      onChanged: (v) {
                        setLocal(() {
                          dopagakiRandom = v;
                          if (dopagakiRandom && endSec < startSec + 0.5) {
                            endSec = min(maxSec, startSec + 0.5);
                          }
                        });
                        schedulePreview(startSec, volume);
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
                      schedulePreview(lastPreviewPosSec, volume);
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
      final allowEnd = isDjTab || dopagakiRandom;
      await onSave(
        titleCtrl.text,
        isDjTab ? false : dopagakiRandom,
        (startSec * 1000).round(),
        allowEnd ? (endSec * 1000).round() : null,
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

    final bufSec = max(1, controller.recordedBufferSec);
    final previewFilePath = controller.recordingSourceFilePath ??
        (controller.allAvailableButtons.isNotEmpty
            ? controller.allAvailableButtons.first.filePath
            : null);

    final clipRange = _initialInsetRange(
      0.0,
      min(
        MuseumController.maxClipDurationSec.toDouble(),
        bufSec.toDouble(),
      ),
      bufSec.toDouble(),
      minGap: 0.5,
    );
    double startVal = clipRange.$1;
    double endVal = clipRange.$2;
    double vol = 1.0;
    double lastPreviewSec = startVal;
    Timer? debounce;

    final titleCtrl = TextEditingController(
      text: '奇跡の15秒 #${controller.revivalClips.length + 1}',
    );

    void scheduleClipPreview(
      double seekSec,
      double volumeVal, {
      int durMs = 2500,
    }) {
      lastPreviewSec = seekSec;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: previewFilePath,
          seekMs: (seekSec * 1000).round(),
          volume: volumeVal,
          durationMs: durMs,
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
            '画面を閉じると今回の録音データは破棄され、あとから切り抜けなくなります。\n終了してもよろしいですか？',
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
              bufSec.toDouble(),
              startVal + MuseumController.maxClipDurationSec,
            );
            if (endVal > maxEndForStart) {
              endVal = maxEndForStart;
            }
            if (endVal <= startVal) {
              endVal = min(bufSec.toDouble(), startVal + 1.0);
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
                    '録音バッファ: ${bufSec}秒（スライダーを動かすとその箇所を再生します）',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: '保存名'),
                  ),
                  const SizedBox(height: 10),
                  _AlignedRangeBar(
                    labelText: '切り抜き範囲',
                    startValue: startVal,
                    endValue: endVal,
                    minBound: 0.0,
                    maxBound: bufSec.toDouble(),
                    minGap: 0.5,
                    summaryBuilder: (s, e) {
                      final clampedE = min(
                        e,
                        min(
                          bufSec.toDouble(),
                          s + MuseumController.maxClipDurationSec,
                        ),
                      );
                      return '開始: ${s.toStringAsFixed(1)}s  終了: ${clampedE.toStringAsFixed(1)}s（${(clampedE - s).toStringAsFixed(1)}s / 最大15s）';
                    },
                    onChanged: (s, e, thumb) {
                      setLocal(() {
                        startVal = s;
                        endVal = min(
                          e,
                          min(
                            bufSec.toDouble(),
                            s + MuseumController.maxClipDurationSec,
                          ),
                        );
                        if (endVal - startVal < 0.5) {
                          endVal = min(
                            bufSec.toDouble(),
                            startVal + 0.5,
                          );
                        }
                      });
                      if (thumb == 'start') {
                        scheduleClipPreview(startVal, vol);
                      } else {
                        scheduleClipPreview(
                          max(startVal, endVal - 2.0),
                          vol,
                          durMs: 2200,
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
                      scheduleClipPreview(lastPreviewSec, vol);
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await controller.saveRevivalClipFromBuffer(
                          title: titleCtrl.text,
                          startSec: startVal.round(),
                          endSec: max(startVal.round() + 1, endVal.round()),
                          volume: vol,
                        );
                        titleCtrl.text =
                            '奇跡の15秒 #${controller.revivalClips.length + 1}';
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
          seekMs: clip.startSec * 1000,
          volume: v,
          durationMs: clip.durationSec * 1000,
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

  Future<void> _showTurntableSettingsDialog() async {
    await controller.stopAllPlayback();

    int selectedSlot = controller.activeTurntableSlot;
    final List<DjTrackSlot?> draftTracks = List<DjTrackSlot?>.generate(
      MuseumController.maxTurntableTracks,
      (i) {
        final t = controller.turntableTracks[i];
        return t == null
            ? null
            : DjTrackSlot(
                title: t.title,
                filePath: t.filePath,
                durationMs: t.durationMs,
                volume: t.volume,
              );
      },
    );

    double sens = controller.turntableSensitivity;
    DjTrackSlot? activeDraft() => draftTracks[selectedSlot];

    double maxSec = activeDraft()?.durationMs != null
        ? max(1.0, activeDraft()!.durationMs! / 1000)
        : 60.0;
    double startSec =
        (controller.turntableStartMs / 1000).clamp(0.0, maxSec);
    double endSec = (controller.turntableEndMs != null
            ? controller.turntableEndMs! / 1000
            : maxSec)
        .clamp(startSec, maxSec);
    double vol = activeDraft()?.volume ?? 1.0;

    Timer? debounce;

    void scheduleTrackPreview(double seekSec, double volumeVal, {int durMs = 2200}) {
      final t = activeDraft();
      if (t == null || t.filePath.isEmpty) return;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: t.filePath,
          seekMs: (seekSec * 1000).round(),
          volume: volumeVal,
          durationMs: durMs,
        );
      });
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) {
          final currentDraft = activeDraft();
          return AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text('ターンテーブル設定（最大3曲）'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '登録スロット（1〜3）',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(
                      MuseumController.maxTurntableTracks,
                      (idx) {
                        final isSelected = selectedSlot == idx;
                        final hasTrack = draftTracks[idx] != null;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: idx < MuseumController.maxTurntableTracks - 1
                                  ? 6
                                  : 0,
                            ),
                            child: ChoiceChip(
                              label: Text(
                                '${idx + 1}${hasTrack ? '●' : ''}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              selected: isSelected,
                              onSelected: (_) {
                                setLocal(() {
                                  selectedSlot = idx;
                                  final t = activeDraft();
                                  maxSec = t?.durationMs != null
                                      ? max(1.0, t!.durationMs! / 1000)
                                      : 60.0;
                                  startSec = 0.0;
                                  endSec = maxSec;
                                  vol = t?.volume ?? 1.0;
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E30),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentDraft?.title ?? 'スロット ${selectedSlot + 1}：未登録',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF00F0FF),
                                  foregroundColor: Colors.black,
                                ),
                                onPressed: () async {
                                  final (cand, err) =
                                      await controller.pickAudioFile();
                                  if (err != null && mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(err)),
                                    );
                                    return;
                                  }
                                  if (cand == null) return;
                                  setLocal(() {
                                    final newSlot = DjTrackSlot(
                                      title: cand.title,
                                      filePath: cand.filePath,
                                      durationMs: cand.durationMs,
                                      volume: 1.0,
                                    );
                                    draftTracks[selectedSlot] = newSlot;
                                    maxSec = cand.durationMs != null
                                        ? max(1.0, cand.durationMs! / 1000)
                                        : 60.0;
                                    startSec = 0.0;
                                    endSec = maxSec;
                                    vol = 1.0;
                                  });
                                  scheduleTrackPreview(0.0, 1.0);
                                },
                                icon: const Icon(Icons.audio_file, size: 16),
                                label: Text(
                                  currentDraft == null ? '音楽登録' : '曲を変更',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            if (currentDraft != null) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'スロット解除',
                                onPressed: () {
                                  setLocal(() {
                                    draftTracks[selectedSlot] = null;
                                    startSec = 0.0;
                                    endSec = 60.0;
                                    maxSec = 60.0;
                                  });
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('開始位置: ${startSec.toStringAsFixed(1)}秒'),
                  Slider(
                    min: 0.0,
                    max: max(0.5, maxSec - 0.5),
                    value: startSec.clamp(0.0, max(0.5, maxSec - 0.5)),
                    onChanged: (v) {
                      setLocal(() {
                        startSec = v;
                        if (endSec < startSec + 0.5) {
                          endSec = min(maxSec, startSec + 0.5);
                        }
                      });
                      scheduleTrackPreview(startSec, vol);
                    },
                  ),
                  Text('終了位置: ${endSec.toStringAsFixed(1)}秒'),
                  Slider(
                    min: min(maxSec, startSec + 0.5),
                    max: max(1.0, maxSec),
                    value: endSec.clamp(
                      min(maxSec, startSec + 0.5),
                      max(1.0, maxSec),
                    ),
                    onChanged: (v) {
                      setLocal(() {
                        endSec = max(startSec + 0.5, v).clamp(0.0, maxSec);
                      });
                      scheduleTrackPreview(max(startSec, endSec - 2.0), vol);
                    },
                  ),
                  Text('音量: ${(vol * 100).round()}%'),
                  Slider(
                    min: 0.0,
                    max: 1.0,
                    value: vol,
                    onChanged: (v) {
                      setLocal(() => vol = v);
                      scheduleTrackPreview(startSec, vol);
                    },
                  ),
                  Text('スクラッチ感度: ${sens.toStringAsFixed(1)}x'),
                  Slider(
                    min: 0.5,
                    max: 3.0,
                    divisions: 25,
                    value: sens,
                    onChanged: (v) => setLocal(() => sens = v),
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
                child: const Text('適用（読込）'),
              ),
            ],
          );
        },
      ),
    );

    debounce?.cancel();
    await controller.stopPreviewPlayback();

    if (ok == true) {
      for (int i = 0; i < MuseumController.maxTurntableTracks; i++) {
        final existing = controller.turntableTracks[i];
        final next = draftTracks[i];
        if (next == null) {
          if (existing != null) {
            await controller.clearTurntableSlot(i);
          }
        } else {
          final changed = existing == null ||
              existing.filePath != next.filePath ||
              existing.title != next.title;
          if (changed) {
            await controller.registerTurntableTrack(
              i,
              next,
              selectAfterRegister: i == selectedSlot,
            );
          } else {
            existing.volume = next.volume;
          }
        }
      }

      if (controller.activeTurntableSlot != selectedSlot) {
        await controller.selectTurntableSlot(selectedSlot);
      }

      await controller.updateTurntableConfig(
        startMs: (startSec * 1000).round(),
        endMs: (endSec * 1000).round(),
        sensitivity: sens,
        volume: vol,
      );
    }
  }

  Future<void> _quickPickSlotTrack(int slotIndex) async {
    await controller.stopAllPlayback();
    final ok = await controller.pickAndRegisterTurntableTrack(slotIndex);
    if (ok && mounted) {
      final track = controller.turntableTracks[slotIndex];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'スロット${slotIndex + 1}に「${track?.title ?? ''}」を登録・読込しました',
          ),
        ),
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
                            if (controller.currentMode == PlayMode.dj)
                              SizedBox(
                                height:
                                    max(190.0, screenHeight * 0.31).toDouble(),
                                child: _buildSingleTurntable(),
                              ),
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
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.w600,
                      ),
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

    final cols = controller.currentLabel.gridColumns;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: cols == 2 ? 1.4 : 1.2,
      ),
      itemCount: clips.length,
      itemBuilder: (_, idx) {
        final clip = clips[idx];
        final isPlaying = controller.playingRevivalClipId == clip.id;
        return GestureDetector(
          onTap: () => controller.playRevivalClip(clip),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.3)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPlaying ? const Color(0xFFFF2A85) : Colors.white12,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                    InkWell(
                      onTap: () => _openRevivalClipSettings(clip),
                      child: const Icon(Icons.more_vert, size: 16),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  clip.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${clip.durationSec}秒 / Vol ${(clip.volume * 100).round()}%',
                  style: const TextStyle(fontSize: 10, color: Colors.white54),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDjKeyboardGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns;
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
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: cols == 2 ? 1.45 : 1.2,
        ),
        itemCount: buttons.length,
        itemBuilder: (_, idx) {
          final btn = buttons[idx];
          final isPlaying = controller.activeButtonIds.contains(btn.id);
          final isTimed = btn.djPlayType == DjButtonPlayType.timed;
          return Container(
            key: keys[idx],
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.32)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPlaying ? const Color(0xFFFF2A85) : Colors.white12,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                    InkWell(
                      onTap: () => _openButtonSettings(btn),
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
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStandardButtonsGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: cols == 2 ? 1.35 : 1.15,
      ),
      itemCount: buttons.length,
      itemBuilder: (_, idx) {
        final btn = buttons[idx];
        final isPlaying = controller.activeButtonIds.contains(btn.id);

        Widget card({bool dragging = false}) {
          return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.28)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: dragging
                    ? Colors.amber
                    : (isPlaying ? const Color(0xFFFF2A85) : Colors.white12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    InkWell(
                      onTap: () => _openButtonSettings(btn),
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
                  btn.dopagakiRandom ? 'ドパガキON' : 'ドパガキOFF',
                  style: const TextStyle(fontSize: 10, color: Colors.white54),
                ),
              ],
            ),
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
                  width: 120,
                  height: 90,
                  child: card(dragging: true),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: card()),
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
                  child: card(),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSingleTurntable() {
    final activeSlot = controller.activeTurntableSlot;
    final activeTrack = controller.activeTurntableTrack;
    final isPlaying = controller.turntablePlaying;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      decoration: const BoxDecoration(
        color: Color(0xFF11111C),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Container(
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
            Row(
              children: [
                ...List.generate(MuseumController.maxTurntableTracks, (idx) {
                  final hasTrack = controller.turntableTracks[idx] != null;
                  final selected = activeSlot == idx;
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: InkWell(
                      onTap: () => controller.selectTurntableSlot(idx),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF00F0FF)
                              : (hasTrack
                                  ? const Color(0xFF282840)
                                  : Colors.white10),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '曲${idx + 1}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Colors.black
                                : (hasTrack ? Colors.white : Colors.white38),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    activeTrack?.title ?? '未登録（中央または曲変更から登録）',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: activeTrack != null ? Colors.white : Colors.white38,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _quickPickSlotTrack(activeSlot),
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.swap_horiz,
                          size: 15,
                          color: Color(0xFF00F0FF),
                        ),
                        SizedBox(width: 2),
                        Text(
                          '変更',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00F0FF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: _showTurntableSettingsDialog,
                  child: const Icon(
                    Icons.settings,
                    size: 16,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: controller.turntableProgress.clamp(0.0, 1.0),
                backgroundColor: Colors.black45,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Color(0xFF00F0FF)),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (_, constraints) {
                    final side = min(constraints.maxWidth, constraints.maxHeight);
                    final deckSize = Size(side, side);
                    final centerDiameter = max(68.0, min(92.0, side * 0.56));

                    return SizedBox(
                      width: side,
                      height: side,
                      child: Listener(
                        onPointerDown: (e) => controller.onTurntablePointerDown(
                          e.localPosition,
                          deckSize,
                        ),
                        onPointerMove: (e) => controller.onTurntablePointerMove(
                          e.localPosition,
                          deckSize,
                        ),
                        onPointerUp: (e) =>
                            controller.onTurntablePointerUp(e.localPosition),
                        onPointerCancel: (e) =>
                            controller.onTurntablePointerUp(e.localPosition),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            RotationTransition(
                              turns: _turntableSpinController,
                              child: Container(
                                width: side,
                                height: side,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const SweepGradient(
                                    colors: [
                                      Color(0xFF2D2D48),
                                      Color(0xFF101018),
                                      Color(0xFF00F0FF),
                                      Color(0xFF101018),
                                      Color(0xFFFF2A85),
                                      Color(0xFF101018),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white38,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _quickPickSlotTrack(activeSlot),
                              onLongPress: _showTurntableSettingsDialog,
                              child: Container(
                                width: centerDiameter,
                                height: centerDiameter,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF0C0C16).withOpacity(0.92),
                                  border: Border.all(
                                    color: isPlaying
                                        ? const Color(0xFFFF2A85)
                                        : const Color(0xFF00F0FF),
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.library_music,
                                      size: 16,
                                      color: Color(0xFF00F0FF),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      activeTrack == null
                                          ? '曲登録'
                                          : '曲${activeSlot + 1}変更',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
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
          ],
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
  String? _draggingThumb; // 'start' or 'end'
  double? _lastDx;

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
    _lastDx = null;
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

                  // Pick nearest thumb without allowing overlap lock
                  if ((distStart - distEnd).abs() < 4.0) {
                    _draggingThumb =
                        event.localPosition.dx <= (startCenterX + endCenterX) * 0.5
                            ? 'start'
                            : 'end';
                  } else {
                    _draggingThumb = distStart <= distEnd ? 'start' : 'end';
                  }
                  _lastDx = dx;
                  _updateFromLocalDx(dx, trackWidth);
                },
                onPointerMove: (event) {
                  if (_draggingThumb == null) return;
                  final dx = clampDxToTrack(event.localPosition.dx);
                  _lastDx = dx;
                  _updateFromLocalDx(dx, trackWidth);
                },
                onPointerUp: (_) => _finishDrag(),
                onPointerCancel: (_) => _finishDrag(),
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    // Base rail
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
                    // Selected range highlight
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
                    // Start thumb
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
                    // End thumb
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
