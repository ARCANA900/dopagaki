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
  late final AnimationController _turntableAController;
  late final AnimationController _turntableBController;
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
        return '2つのターンテーブル（A/B）に音源を割り当ててスクラッチや速度変化、専用キーボードでの演奏が楽しめるモードです。';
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
                '3. ボタンの並び替え',
                '配置したボタンを長押ししてドラッグすると、好きな位置へ自由に並び替えられます。',
              ),
              const SizedBox(height: 12),
              _buildGuideSection(
                '4. プレイモードの切り替え',
                '上部のモードボタンをタップで切り替え、長押しすると各モードの詳しい説明を確認できます。',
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
      onSave: (title, dopagakiRandom, startMs, endMs, volume) async {
        await controller.placeButtonInCurrentLabel(
          candidate: candidate,
          title: title,
          dopagakiRandom: dopagakiRandom,
          rangeStartMs: startMs,
          rangeEndMs: endMs,
          volume: volume,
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
      onSave: (title, dopagakiRandom, startMs, endMs, volume) async {
        controller.updateButtonSettings(
          btn.id,
          title: title,
          dopagakiRandom: dopagakiRandom,
          rangeStartMs: startMs,
          rangeEndMs: endMs,
          volume: volume,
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
    required Future<void> Function(
      String title,
      bool dopagakiRandom,
      int rangeStartMs,
      int? rangeEndMs,
      double volume,
    ) onSave,
    Future<void> Function()? onDelete,
  }) async {
    await controller.stopAllPlayback();

    final titleCtrl = TextEditingController(text: initialTitle);
    bool dopagakiRandom = isDjTab ? false : initialDopagakiRandom;
    double startSec = initialStartSec.clamp(0.0, max(0.0, maxSec - 0.5));
    double endSec = initialEndSec.clamp(startSec + 0.5, maxSec);
    double volume = initialVolume.clamp(0.0, 1.0);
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
                      schedulePreview(startSec, volume);
                    },
                  ),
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
                  if (hasEnd) ...[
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
                        final previewStart = max(startSec, endSec - 2.0);
                        schedulePreview(previewStart, volume, durationMs: 2200);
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

    double startVal = 0.0;
    double endVal = min(
      MuseumController.maxClipDurationSec.toDouble(),
      bufSec.toDouble(),
    );
    double vol = 1.0;
    double lastPreviewSec = startVal;
    Timer? debounce;

    final titleCtrl = TextEditingController(
      text: '奇跡の15秒 #${controller.revivalClips.length + 1}',
    );

    void scheduleClipPreview(double seekSec, double volumeVal, {int durMs = 2500}) {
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
                  Text('開始位置: ${startVal.toStringAsFixed(1)}秒'),
                  Slider(
                    min: 0.0,
                    max: max(0.5, bufSec - 0.5),
                    value: startVal.clamp(0.0, max(0.5, bufSec - 0.5)),
                    onChanged: (v) {
                      setLocal(() => startVal = v);
                      scheduleClipPreview(startVal, vol);
                    },
                  ),
                  Text(
                    '終了位置: ${endVal.toStringAsFixed(1)}秒（長さ ${(endVal - startVal).toStringAsFixed(1)}秒 / 最大15秒）',
                  ),
                  Slider(
                    min: min(bufSec.toDouble(), startVal + 0.5),
                    max: min(
                      bufSec.toDouble(),
                      startVal + MuseumController.maxClipDurationSec,
                    ),
                    value: endVal.clamp(
                      min(bufSec.toDouble(), startVal + 0.5),
                      max(
                        min(bufSec.toDouble(), startVal + 0.5),
                        min(
                          bufSec.toDouble(),
                          startVal + MuseumController.maxClipDurationSec,
                        ),
                      ),
                    ),
                    onChanged: (v) {
                      setLocal(() => endVal = v);
                      scheduleClipPreview(
                        max(startVal, endVal - 2.0),
                        vol,
                        durMs: 2200,
                      );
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

  Future<void> _showTurntableSettingsDialog(int deckIndex) async {
    await controller.stopAllPlayback();

    final isA = deckIndex == 0;
    String? selectedBtnId =
        isA ? controller.deckAButtonId : controller.deckBButtonId;
    double sens =
        isA ? controller.deckASensitivity : controller.deckBSensitivity;

    SoundButtonModel? findSelectedBtn() =>
        selectedBtnId != null ? controller.findButtonById(selectedBtnId!) : null;

    final initialBtn = findSelectedBtn();
    double maxSec = initialBtn?.durationMs != null
        ? max(1.0, initialBtn!.durationMs! / 1000)
        : 60.0;
    double startSec =
        ((isA ? controller.deckAStartMs : controller.deckBStartMs) / 1000)
            .clamp(0.0, maxSec);
    final rawEndMs = isA ? controller.deckAEndMs : controller.deckBEndMs;
    double endSec =
        (rawEndMs != null ? rawEndMs / 1000 : maxSec).clamp(startSec, maxSec);
    Timer? debounce;

    void scheduleDeckPreview(double seekSec, {int durMs = 2200}) {
      final b = findSelectedBtn();
      if (b == null) return;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: b.filePath,
          seekMs: (seekSec * 1000).round(),
          volume: b.volume,
          durationMs: durMs,
        );
      });
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text('ターンテーブル ${isA ? 'A' : 'B'} 設定'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('割り当てボタン', style: TextStyle(fontSize: 12)),
                DropdownButton<String?>(
                  isExpanded: true,
                  value: selectedBtnId,
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('未割り当て'),
                    ),
                    ...controller.allAvailableButtons.map(
                      (b) => DropdownMenuItem<String?>(
                        value: b.id,
                        child: Text(b.title, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    setLocal(() {
                      selectedBtnId = v;
                      final b = findSelectedBtn();
                      maxSec = b?.durationMs != null
                          ? max(1.0, b!.durationMs! / 1000)
                          : 60.0;
                      startSec = 0.0;
                      endSec = maxSec;
                    });
                    scheduleDeckPreview(startSec);
                  },
                ),
                const SizedBox(height: 10),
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
                    scheduleDeckPreview(startSec);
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
                    scheduleDeckPreview(max(startSec, endSec - 2.0));
                  },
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

    debounce?.cancel();
    await controller.stopPreviewPlayback();

    if (ok == true) {
      await controller.assignButtonToDeck(deckIndex, selectedBtnId);
      await controller.updateDeckConfig(
        deckIndex,
        startMs: (startSec * 1000).round(),
        endMs: (endSec * 1000).round(),
        sensitivity: sens,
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
                                    max(180.0, screenHeight * 0.30).toDouble(),
                                child: _buildDualTurntables(),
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
          final deckLetter = controller.pinnedDeckLetter(btn.id);
          return Container(
            key: keys[idx],
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.32)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                width: deckLetter.isNotEmpty ? 2 : 1,
                color: deckLetter.isNotEmpty
                    ? const Color(0xFF00F0FF)
                    : (isPlaying ? const Color(0xFFFF2A85) : Colors.white12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (deckLetter.isNotEmpty) _deckBadge(deckLetter),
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
        final deckLetter = controller.pinnedDeckLetter(btn.id);

        Widget card({bool dragging = false}) {
          return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.28)
                  : const Color(0xFF171724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                width: deckLetter.isNotEmpty ? 2 : 1,
                color: dragging
                    ? Colors.amber
                    : (deckLetter.isNotEmpty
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
                    if (deckLetter.isNotEmpty) _deckBadge(deckLetter),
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

  Widget _deckBadge(String letter) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: const Color(0xFF00F0FF),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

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
            child: _buildTurntableDeck(
              deckIndex: 0,
              letter: 'A',
              button: controller.deckAButton,
              progress: controller.deckAProgress,
              needleDown: controller.deckANeedleDown,
              spinController: _turntableAController,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildTurntableDeck(
              deckIndex: 1,
              letter: 'B',
              button: controller.deckBButton,
              progress: controller.deckBProgress,
              needleDown: controller.deckBNeedleDown,
              spinController: _turntableBController,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTurntableDeck({
    required int deckIndex,
    required String letter,
    required SoundButtonModel? button,
    required double progress,
    required bool needleDown,
    required AnimationController spinController,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF19192B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: needleDown ? const Color(0xFFFF2A85) : Colors.white12,
          width: needleDown ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _deckBadge(letter),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  button?.title ?? '未割当（ダブルタップで設定）',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: button != null ? Colors.white : Colors.white38,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _showTurntableSettingsDialog(deckIndex),
                child: const Icon(
                  Icons.settings,
                  size: 15,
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
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.black45,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00F0FF)),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Center(
              child: GestureDetector(
                onDoubleTap: () => _showTurntableSettingsDialog(deckIndex),
                child: LayoutBuilder(
                  builder: (_, constraints) {
                    final side = min(constraints.maxWidth, constraints.maxHeight);
                    final deckSize = Size(side, side);

                    return SizedBox(
                      width: side,
                      height: side,
                      child: Listener(
                        onPointerDown: (e) => controller.onTurntablePointerDown(
                          deckIndex,
                          e.localPosition,
                          deckSize,
                        ),
                        onPointerMove: (e) => controller.onTurntablePointerMove(
                          deckIndex,
                          e.localPosition,
                          deckSize,
                        ),
                        onPointerUp: (_) =>
                            controller.onTurntablePointerUp(deckIndex),
                        onPointerCancel: (_) =>
                            controller.onTurntablePointerUp(deckIndex),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            RotationTransition(
                              turns: spinController,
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
                              onTap: () => controller.toggleDeckNeedle(deckIndex),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF0C0C16),
                                  border: Border.all(
                                    color: needleDown
                                        ? const Color(0xFFFF2A85)
                                        : const Color(0xFF00F0FF),
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  needleDown ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 22,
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
        ],
      ),
    );
  }
}
