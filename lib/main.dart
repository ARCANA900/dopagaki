import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'museum_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = MuseumController()..init();
  runApp(DopagakiMuseumApp(controller: controller));
}

class DopagakiMuseumApp extends StatelessWidget {
  final MuseumController controller;
  const DopagakiMuseumApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ドパガキミュージアム',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F2E7),
      ),
      home: MuseumHomeScreen(controller: controller),
    );
  }
}

class MuseumHomeScreen extends StatelessWidget {
  final MuseumController controller;
  const MuseumHomeScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final label = controller.currentLabel;

        return _GlitchScreenWrapper(
          glitchNonce: controller.glitchNonce,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF1B1426),
              foregroundColor: const Color(0xFFFFD600),
              title: const Text(
                'ドパガキミュージアム',
                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
              ),
              actions: [
                PopupMenuButton<int>(
                  icon: const Icon(Icons.grid_view),
                  tooltip: '列数変更（2〜4列）',
                  onSelected: controller.setGridColumns,
                  itemBuilder: (_) => [2, 3, 4]
                      .map(
                        (c) => PopupMenuItem<int>(
                          value: c,
                          child: Text(
                            '$c列表示 ${label.gridColumns == c ? "✓" : ""}',
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
            body: Column(
              children: [
                // 1. 上部約15%：モード選択エリア
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.15,
                  child: _ModeSelectorBar(controller: controller),
                ),

                // 2. モード下：ラベルタグバー
                _LabelTagBar(controller: controller),

                // 再生中ステータス＆神引き保存バー
                if (controller.lastActiveButtonId != null)
                  _ActiveStatusStrip(controller: controller),

                // 3. 登録済みボタンのみを2〜4列で配置
                Expanded(
                  child: controller.currentMode == PlayMode.revival
                      ? _RevivalSpotList(controller: controller)
                      : _RegisteredButtonGrid(controller: controller),
                ),

                // 4. 下部アクション：音楽登録 / 30秒広告枠拡張
                _BottomActionBar(controller: controller),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 押した瞬間の「画面シェイク＋RGBグリッチ＋走査線」演出ラッパー
class _GlitchScreenWrapper extends StatefulWidget {
  final int glitchNonce;
  final Widget child;

  const _GlitchScreenWrapper({
    required this.glitchNonce,
    required this.child,
  });

  @override
  State<_GlitchScreenWrapper> createState() => _GlitchScreenWrapperState();
}

class _GlitchScreenWrapperState extends State<_GlitchScreenWrapper> {
  final Random _rng = Random();
  Timer? _timer;
  int _remainingTicks = 0;

  Offset _shakeOffset = Offset.zero;
  double _rgbShift = 0.0;
  double _flashOpacity = 0.0;

  @override
  void didUpdateWidget(covariant _GlitchScreenWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.glitchNonce != oldWidget.glitchNonce && widget.glitchNonce > 0) {
      _startGlitchBurst();
    }
  }

  void _startGlitchBurst() {
    _timer?.cancel();
    _remainingTicks = 7;
    _stepGlitch();
    _timer = Timer.periodic(const Duration(milliseconds: 35), (_) {
      _remainingTicks--;
      if (_remainingTicks <= 0) {
        _timer?.cancel();
        if (mounted) {
          setState(() {
            _shakeOffset = Offset.zero;
            _rgbShift = 0.0;
            _flashOpacity = 0.0;
          });
        }
        return;
      }
      _stepGlitch();
    });
  }

  void _stepGlitch() {
    if (!mounted) return;
    final intensity = (_remainingTicks / 7.0).clamp(0.2, 1.0);
    setState(() {
      _shakeOffset = Offset(
        (_rng.nextDouble() * 2 - 1) * 16.0 * intensity,
        (_rng.nextDouble() * 2 - 1) * 9.0 * intensity,
      );
      _rgbShift = (4.0 + _rng.nextDouble() * 9.0) * intensity;
      _flashOpacity = _remainingTicks >= 6 ? 0.18 : 0.05 * intensity;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = _rgbShift > 0.1;

    return Stack(
      children: [
        if (active) ...[
          Transform.translate(
            offset: _shakeOffset + Offset(-_rgbShift, -_rgbShift * 0.4),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                const Color(0xFF00FFFF).withOpacity(0.28),
                BlendMode.screen,
              ),
              child: widget.child,
            ),
          ),
          Transform.translate(
            offset: _shakeOffset + Offset(_rgbShift, _rgbShift * 0.4),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                const Color(0xFFFF00FF).withOpacity(0.28),
                BlendMode.screen,
              ),
              child: widget.child,
            ),
          ),
        ],
        Transform.translate(
          offset: _shakeOffset,
          child: widget.child,
        ),
        if (active)
          IgnorePointer(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    color: const Color(0xFFFFD600).withOpacity(_flashOpacity),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ScanlinePainter(
                      seed: widget.glitchNonce + _remainingTicks,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final int seed;
  _ScanlinePainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed);
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.22)
      ..strokeWidth = 2.0;

    for (int i = 0; i < 6; i++) {
      final y = rng.nextDouble() * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.seed != seed;
}

class _ModeSelectorBar extends StatelessWidget {
  final MuseumController controller;
  const _ModeSelectorBar({required this.controller});

  static const _modeMeta = [
    (PlayMode.single, '単発', Icons.play_arrow),
    (PlayMode.multi, '同時(5)', Icons.layers),
    (PlayMode.autoTimer, 'タイマー', Icons.timer),
    (PlayMode.fullRandom, '全ランダム', Icons.shuffle),
    (PlayMode.soloAndBg, 'ソロ&BG', Icons.graphic_eq),
    (PlayMode.revival, 'リバイバル', Icons.auto_awesome),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF251B35),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _modeMeta.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final item = _modeMeta[index];
                final selected = controller.currentMode == item.$1;
                return ChoiceChip(
                  selected: selected,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.$3, size: 16),
                      const SizedBox(width: 4),
                      Text(item.$2, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  selectedColor: const Color(0xFFFF2E63),
                  backgroundColor: const Color(0xFF3A2B52),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => controller.setPlayMode(item.$1),
                );
              },
            ),
          ),
          if (controller.currentMode == PlayMode.autoTimer)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '切替間隔: ${controller.autoIntervalSec}秒',
                  style: const TextStyle(color: Colors.amber, fontSize: 11),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    final next = controller.autoIntervalSec == 30
                        ? 10
                        : controller.autoIntervalSec == 10
                            ? 60
                            : 30;
                    controller.setAutoIntervalSec(next);
                  },
                  child: const Text('変更', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
          if (controller.currentMode == PlayMode.fullRandom)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  controller.randomScope == RandomScope.currentLabelOnly
                      ? '対象: 現在のラベル内'
                      : '対象: 全ラベル',
                  style: const TextStyle(color: Colors.cyanAccent, fontSize: 11),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    controller.setRandomScope(
                      controller.randomScope == RandomScope.currentLabelOnly
                          ? RandomScope.allLabels
                          : RandomScope.currentLabelOnly,
                    );
                  },
                  child: const Text('切替', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LabelTagBar extends StatelessWidget {
  final MuseumController controller;
  const _LabelTagBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: controller.labels.map((lbl) {
                  final isSelected = lbl.id == controller.activeLabelId;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => controller.selectLabel(lbl.id),
                      onLongPress: () => _showTextInputDialog(
                        context,
                        title: 'ラベル名を変更',
                        initialValue: lbl.name,
                        onConfirm: controller.renameCurrentLabel,
                      ),
                      child: Chip(
                        label: Text(lbl.name),
                        backgroundColor: isSelected
                            ? const Color(0xFFFFD600)
                            : Colors.grey.shade200,
                        side: BorderSide(
                          color: isSelected ? Colors.black : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_note),
            tooltip: '現在のラベル名を変更',
            onPressed: () => _showTextInputDialog(
              context,
              title: 'ラベル名を変更',
              initialValue: controller.currentLabel.name,
              onConfirm: controller.renameCurrentLabel,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'ラベルを追加',
            onPressed: () => _showTextInputDialog(
              context,
              title: '新しいラベルを追加',
              initialValue: '',
              onConfirm: controller.addLabel,
            ),
          ),
        ],
      ),
    );
  }

  void _showTextInputDialog(
    BuildContext context, {
    required String title,
    required String initialValue,
    required ValueChanged<String> onConfirm,
  }) {
    final textCtrl = TextEditingController(text: initialValue);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: '例: 癒し / ユニット名'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () {
              onConfirm(textCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('確定'),
          ),
        ],
      ),
    );
  }
}

class _ActiveStatusStrip extends StatelessWidget {
  final MuseumController controller;
  const _ActiveStatusStrip({required this.controller});

  @override
  Widget build(BuildContext context) {
    final sec = ((controller.lastStartPositionMs ?? 0) / 1000).floor();
    return Container(
      color: const Color(0xFF14141A),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: Color(0xFFFF00FF), size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '再生中 ${controller.activeButtonIds.length}/5曲  |  開始位置: ${sec}秒付近',
              style: const TextStyle(color: Color(0xFF00FFFF), fontSize: 12),
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFFD600),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
            ),
            icon: const Icon(Icons.star, size: 16),
            label: const Text('神引き保存', style: TextStyle(fontSize: 12)),
            onPressed: () async {
              final saved = await controller.saveCurrentMomentAsRevival();
              if (saved && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('リバイバルに保存しました！')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _RegisteredButtonGrid extends StatelessWidget {
  final MuseumController controller;
  const _RegisteredButtonGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns;

    if (buttons.isEmpty) {
      return Center(
        child: Text(
          'まだ曲が登録されていません\n下の「音楽を追加」から曲を登録してください',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: cols >= 4 ? 0.95 : 1.05,
      ),
      itemCount: buttons.length,
      itemBuilder: (context, index) {
        final btn = buttons[index];
        final isPlaying = controller.activeButtonIds.contains(btn.id);
        final isBg = controller.isBackgroundTrack(btn.id);

        return GestureDetector(
          onTap: () => controller.onButtonTapped(btn),
          onLongPress: () => _showButtonLongPressSheet(context, btn),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            decoration: BoxDecoration(
              color: isPlaying ? const Color(0xFF0B0B10) : const Color(0xFFFFD600),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isPlaying ? const Color(0xFF00FFFF) : Colors.black,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isPlaying
                      ? const Color(0xFFFF00FF).withOpacity(0.65)
                      : Colors.black,
                  offset: isPlaying ? const Offset(3, -3) : const Offset(0, 4),
                  blurRadius: isPlaying ? 14 : 0,
                ),
              ],
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: Container(
                      width: cols >= 4 ? 44 : 58,
                      height: cols >= 4 ? 44 : 58,
                      decoration: BoxDecoration(
                        color: isPlaying
                            ? const Color(0xFFFF00FF)
                            : const Color(0xFFE51C23),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2.5),
                      ),
                      child: Icon(
                        isPlaying ? Icons.volume_up : Icons.play_arrow,
                        color: Colors.white,
                        size: cols >= 4 ? 22 : 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  btn.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: cols >= 4 ? 10 : 12,
                    fontWeight: FontWeight.w900,
                    color: isPlaying ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  [
                    if (isBg) 'BG固定',
                    if (btn.playDurationSec != null) '${btn.playDurationSec}秒',
                  ].join(' / ').isEmpty
                      ? '長押しで設定'
                      : [
                          if (isBg) 'BG固定',
                          if (btn.playDurationSec != null) '${btn.playDurationSec}秒',
                        ].join(' / '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    color: isPlaying ? Colors.cyanAccent : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showButtonLongPressSheet(BuildContext context, SoundButtonModel btn) {
    final isBg = controller.isBackgroundTrack(btn.id);

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  btn.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '個別再生秒数: ${btn.playDurationSec == null ? "曲末まで" : "${btn.playDurationSec}秒"}',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('曲名変更'),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _showRenameButtonDialog(context, btn);
                },
              ),
              ListTile(
                leading: const Icon(Icons.timelapse),
                title: const Text('個別再生秒数'),
                subtitle: Text(
                  btn.playDurationSec == null
                      ? '現在: 曲末まで'
                      : '現在: ${btn.playDurationSec}秒',
                ),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _showDurationPickerDialog(context, btn);
                },
              ),
              ListTile(
                leading: Icon(
                  isBg ? Icons.push_pin : Icons.push_pin_outlined,
                  color: isBg ? Colors.deepPurple : null,
                ),
                title: Text(isBg ? 'BG固定を解除' : 'BG（バックトラック）に固定'),
                subtitle: Text(
                  '現在のBG数: ${controller.currentLabel.backgroundTrackIds.length}/${MuseumController.maxBackgroundTracks}',
                ),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  await controller.toggleBackgroundTrack(btn.id);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('ボタン削除', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _showDeleteConfirmDialog(context, btn);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRenameButtonDialog(BuildContext context, SoundButtonModel btn) {
    final ctrl = TextEditingController(text: btn.title);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('曲名変更'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: '表示名'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () {
              controller.renameButton(btn.id, ctrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _showDurationPickerDialog(BuildContext context, SoundButtonModel btn) {
    final options = <(int?, String)>[
      (null, '曲末まで（自動停止なし）'),
      (3, '3秒'),
      (5, '5秒'),
      (10, '10秒'),
      (15, '15秒'),
      (30, '30秒'),
    ];

    showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('個別再生秒数を選択'),
        children: options.map((opt) {
          final selected = btn.playDurationSec == opt.$1;
          return SimpleDialogOption(
            onPressed: () {
              controller.setButtonPlayDurationSec(btn.id, opt.$1);
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                Expanded(child: Text(opt.$2)),
                if (selected) const Icon(Icons.check, color: Colors.red),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, SoundButtonModel btn) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ボタンを削除しますか？'),
        content: Text('「${btn.title}」をこのラベルから削除します。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await controller.deleteButton(btn.id);
            },
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }
}

class _RevivalSpotList extends StatelessWidget {
  final MuseumController controller;
  const _RevivalSpotList({required this.controller});

  @override
  Widget build(BuildContext context) {
    final spots = controller.revivalSpots
        .where((s) => s.labelId == controller.activeLabelId)
        .toList();

    if (spots.isEmpty) {
      return const Center(
        child: Text('保存された神ポイントはありません\n再生中に「神引き保存」を押すとここに追加されます'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: spots.length,
      itemBuilder: (context, index) {
        final spot = spots[index];
        final sec = (spot.startPositionMs / 1000).floor();
        return Card(
          child: ListTile(
            leading: const Icon(Icons.star, color: Color(0xFFFF2E63)),
            title: Text(spot.title),
            subtitle: Text('再生開始位置: $sec秒'),
            trailing: IconButton(
              icon: const Icon(Icons.play_circle_fill, size: 32),
              onPressed: () => controller.playRevivalSpot(spot),
            ),
          ),
        );
      },
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final MuseumController controller;
  const _BottomActionBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final lbl = controller.currentLabel;
    final canAdd = controller.canAddMoreButtons();
    final canUnlock = controller.canUnlockMoreSlots();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Text(
            '枠: ${lbl.buttons.length}/${lbl.unlockedSlotCount} (上限${MuseumController.maxButtonsPerLabel})',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          if (canAdd)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE51C23),
              ),
              icon: const Icon(Icons.library_music, size: 18),
              label: const Text('音楽を追加'),
              onPressed: () async {
                final err = await controller.pickAndRegisterSoundButton();
                if (err != null && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                }
              },
            )
          else if (canUnlock)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1B1426),
                foregroundColor: const Color(0xFFFFD600),
              ),
              icon: const Icon(Icons.ondemand_video, size: 18),
              label: const Text('30秒広告で+2枠'),
              onPressed: () {
                controller.unlockButtonSlots(addCount: 2);
              },
            )
          else
            const Text('最大枠達成', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
