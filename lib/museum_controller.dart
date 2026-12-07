import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

enum PlayMode {
  single, // 単発切替
  multi, // 同時再生（最大5曲）
  autoTimer, // 自動タイマー
  fullRandom, // 全ランダム
  soloAndBg, // ソロ＆BG（BG最大4曲＋ソロ1曲）
  revival, // リバイバル
}

enum RandomScope {
  currentLabelOnly,
  allLabels,
}

class SoundButtonModel {
  final String id;
  final String labelId;
  String title;
  final String filePath;
  final int? durationMs;
  int? playDurationSec;

  SoundButtonModel({
    required this.id,
    required this.labelId,
    required this.title,
    required this.filePath,
    this.durationMs,
    this.playDurationSec,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelId': labelId,
        'title': title,
        'filePath': filePath,
        'durationMs': durationMs,
        'playDurationSec': playDurationSec,
      };

  factory SoundButtonModel.fromJson(Map<String, dynamic> json) =>
      SoundButtonModel(
        id: json['id'] as String,
        labelId: json['labelId'] as String,
        title: json['title'] as String,
        filePath: json['filePath'] as String,
        durationMs: json['durationMs'] as int?,
        playDurationSec: json['playDurationSec'] as int?,
      );
}

class LabelModel {
  final String id;
  String name;
  int gridColumns; // 2〜4
  int unlockedSlotCount; // 初期4、最大20
  final List<SoundButtonModel> buttons;
  final List<String> backgroundTrackIds; // 最大4件

  LabelModel({
    required this.id,
    required this.name,
    this.gridColumns = 2,
    this.unlockedSlotCount = 4,
    List<SoundButtonModel>? buttons,
    List<String>? backgroundTrackIds,
  })  : buttons = buttons ?? [],
        backgroundTrackIds = backgroundTrackIds ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'gridColumns': gridColumns,
        'unlockedSlotCount': unlockedSlotCount,
        'buttons': buttons.map((b) => b.toJson()).toList(),
        'backgroundTrackIds': backgroundTrackIds,
      };

  factory LabelModel.fromJson(Map<String, dynamic> json) => LabelModel(
        id: json['id'] as String,
        name: json['name'] as String,
        gridColumns: (json['gridColumns'] as int? ?? 2).clamp(2, 4),
        unlockedSlotCount:
            (json['unlockedSlotCount'] as int? ?? 4).clamp(4, 20),
        buttons: ((json['buttons'] as List?) ?? [])
            .map((e) => SoundButtonModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        backgroundTrackIds: List<String>.from(json['backgroundTrackIds'] ?? []),
      );
}

class RevivalSpotModel {
  final String id;
  final String labelId;
  final String buttonId;
  final String title;
  final int startPositionMs;

  RevivalSpotModel({
    required this.id,
    required this.labelId,
    required this.buttonId,
    required this.title,
    required this.startPositionMs,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelId': labelId,
        'buttonId': buttonId,
        'title': title,
        'startPositionMs': startPositionMs,
      };

  factory RevivalSpotModel.fromJson(Map<String, dynamic> json) =>
      RevivalSpotModel(
        id: json['id'] as String,
        labelId: json['labelId'] as String,
        buttonId: json['buttonId'] as String,
        title: json['title'] as String,
        startPositionMs: json['startPositionMs'] as int,
      );
}

class _ActivePlayback {
  final AudioPlayer player;
  final String buttonId;
  final bool isBackground;
  final int startMs;
  Timer? stopTimer;

  _ActivePlayback({
    required this.player,
    required this.buttonId,
    required this.isBackground,
    required this.startMs,
    this.stopTimer,
  });
}

class MuseumController extends ChangeNotifier {
  static const int maxButtonsPerLabel = 20;
  static const int maxConcurrentPlayers = 5;
  static const int maxBackgroundTracks = 4;
  static const String _storageKey = 'dopagaki_museum_state_v1';

  final Random _rng = Random();
  final List<_ActivePlayback> _activePlaybacks = [];

  List<LabelModel> labels = [
    LabelModel(id: 'lbl_default', name: 'メイン展示'),
  ];
  String activeLabelId = 'lbl_default';

  PlayMode currentMode = PlayMode.single;
  int autoIntervalSec = 30;
  RandomScope randomScope = RandomScope.currentLabelOnly;

  final List<RevivalSpotModel> revivalSpots = [];
  Timer? _autoTimer;

  String? lastActiveButtonId;
  int? lastStartPositionMs;
  String? statusMessage;

  // グリッチ＆シェイク演出用
  int glitchNonce = 0;
  String? lastGlitchedButtonId;

  LabelModel get currentLabel => labels.firstWhere(
        (l) => l.id == activeLabelId,
        orElse: () => labels.first,
      );

  List<String> get activeButtonIds =>
      _activePlaybacks.map((p) => p.buttonId).toList();

  bool isBackgroundTrack(String buttonId) =>
      currentLabel.backgroundTrackIds.contains(buttonId);

  Future<void> init() async {
    await _loadFromStorage();
    notifyListeners();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final loadedLabels = ((data['labels'] as List?) ?? [])
          .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loadedLabels.isNotEmpty) {
        labels = loadedLabels;
        activeLabelId = data['activeLabelId'] as String? ?? labels.first.id;
      }
      final loadedSpots = ((data['revivalSpots'] as List?) ?? [])
          .map((e) => RevivalSpotModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      revivalSpots
        ..clear()
        ..addAll(loadedSpots);
    } catch (_) {}
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'activeLabelId': activeLabelId,
        'labels': labels.map((l) => l.toJson()).toList(),
        'revivalSpots': revivalSpots.map((s) => s.toJson()).toList(),
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  void selectLabel(String labelId) {
    activeLabelId = labelId;
    if (currentMode == PlayMode.autoTimer) {
      _restartAutoTimer();
    }
    _saveToStorage();
    notifyListeners();
  }

  void renameCurrentLabel(String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    currentLabel.name = trimmed;
    _saveToStorage();
    notifyListeners();
  }

  void addLabel(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final id = 'lbl_${DateTime.now().millisecondsSinceEpoch}';
    labels.add(LabelModel(id: id, name: trimmed));
    activeLabelId = id;
    _saveToStorage();
    notifyListeners();
  }

  void setGridColumns(int columns) {
    currentLabel.gridColumns = columns.clamp(2, 4);
    _saveToStorage();
    notifyListeners();
  }

  bool canAddMoreButtons() {
    final lbl = currentLabel;
    return lbl.buttons.length < lbl.unlockedSlotCount &&
        lbl.buttons.length < maxButtonsPerLabel;
  }

  bool canUnlockMoreSlots() {
    return currentLabel.unlockedSlotCount < maxButtonsPerLabel;
  }

  void unlockButtonSlots({int addCount = 2}) {
    final lbl = currentLabel;
    lbl.unlockedSlotCount =
        (lbl.unlockedSlotCount + addCount).clamp(4, maxButtonsPerLabel);
    statusMessage = '展示枠が ${lbl.unlockedSlotCount} 枠に拡張されました';
    _saveToStorage();
    notifyListeners();
  }

  Future<String?> pickAndRegisterSoundButton() async {
    final lbl = currentLabel;
    if (!canAddMoreButtons()) {
      return 'このラベルの解放済み枠がいっぱいです（最大$maxButtonsPerLabel曲）';
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    final path = file.path;
    if (path == null) return 'ファイルパスを取得できませんでした';

    int? durationMs;
    final probePlayer = AudioPlayer();
    try {
      final dur = await probePlayer.setFilePath(path);
      durationMs = dur?.inMilliseconds;
    } catch (_) {
    } finally {
      await probePlayer.dispose();
    }

    final cleanTitle = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');
    final button = SoundButtonModel(
      id: 'btn_${DateTime.now().microsecondsSinceEpoch}',
      labelId: lbl.id,
      title: cleanTitle.isEmpty ? '無題の展示品' : cleanTitle,
      filePath: path,
      durationMs: durationMs,
    );

    lbl.buttons.add(button);
    await _saveToStorage();
    notifyListeners();
    return null;
  }

  void renameButton(String buttonId, String newTitle) {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;
    for (final btn in currentLabel.buttons) {
      if (btn.id == buttonId) {
        btn.title = trimmed;
        break;
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  void setButtonPlayDurationSec(String buttonId, int? sec) {
    for (final btn in currentLabel.buttons) {
      if (btn.id == buttonId) {
        btn.playDurationSec = sec;
        break;
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  Future<void> deleteButton(String buttonId) async {
    await _stopPlaybackByButtonId(buttonId);
    currentLabel.buttons.removeWhere((b) => b.id == buttonId);
    currentLabel.backgroundTrackIds.remove(buttonId);
    revivalSpots.removeWhere((s) => s.buttonId == buttonId);
    if (lastActiveButtonId == buttonId) {
      lastActiveButtonId = null;
      lastStartPositionMs = null;
    }
    await _saveToStorage();
    notifyListeners();
  }

  void setPlayMode(PlayMode mode) {
    currentMode = mode;
    _stopAutoTimer();

    if (mode == PlayMode.autoTimer) {
      _restartAutoTimer();
    } else if (mode == PlayMode.fullRandom) {
      triggerFullRandomBurst();
    } else if (mode == PlayMode.soloAndBg) {
      _syncBackgroundTracks();
    }

    notifyListeners();
  }

  void setAutoIntervalSec(int sec) {
    autoIntervalSec = sec.clamp(3, 300);
    if (currentMode == PlayMode.autoTimer) {
      _restartAutoTimer();
    }
    notifyListeners();
  }

  void setRandomScope(RandomScope scope) {
    randomScope = scope;
    notifyListeners();
  }

  Future<void> toggleBackgroundTrack(String buttonId) async {
    final bgIds = currentLabel.backgroundTrackIds;
    if (bgIds.contains(buttonId)) {
      bgIds.remove(buttonId);
      await _stopPlaybackByButtonId(buttonId);
    } else {
      if (bgIds.length >= maxBackgroundTracks) {
        statusMessage = 'バックトラックは最大$maxBackgroundTracks曲までです';
        notifyListeners();
        return;
      }
      bgIds.add(buttonId);
      final btn = _findButtonById(buttonId);
      if (btn != null) {
        await _playButtonRandomPosition(btn, asBackground: true, loop: true);
      }
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> _syncBackgroundTracks() async {
    final activeBgIds = _activePlaybacks
        .where((p) => p.isBackground)
        .map((p) => p.buttonId)
        .toSet();

    for (final bgId in currentLabel.backgroundTrackIds) {
      if (!activeBgIds.contains(bgId)) {
        final btn = _findButtonById(bgId);
        if (btn != null) {
          await _playButtonRandomPosition(btn, asBackground: true, loop: true);
        }
      }
    }
  }

  void _emitGlitch(String buttonId) {
    lastGlitchedButtonId = buttonId;
    glitchNonce++;
  }

  Future<void> onButtonTapped(SoundButtonModel button) async {
    await _pulseFeedback();

    switch (currentMode) {
      case PlayMode.single:
        await _stopAllPlaybacks();
        await _playButtonRandomPosition(button, asBackground: false);
        _emitGlitch(button.id);
        break;

      case PlayMode.multi:
        final existing =
            _activePlaybacks.where((p) => p.buttonId == button.id).toList();
        if (existing.isNotEmpty) {
          await _stopPlaybacks(existing);
        } else {
          await _playButtonRandomPosition(button, asBackground: false);
          _emitGlitch(button.id);
        }
        break;

      case PlayMode.autoTimer:
        await _stopAllPlaybacks();
        await _playButtonRandomPosition(button, asBackground: false);
        _emitGlitch(button.id);
        _restartAutoTimer();
        break;

      case PlayMode.fullRandom:
        await triggerFullRandomBurst();
        break;

      case PlayMode.soloAndBg:
        if (isBackgroundTrack(button.id)) {
          await toggleBackgroundTrack(button.id);
        } else {
          final nonBg =
              _activePlaybacks.where((p) => !p.isBackground).toList();
          await _stopPlaybacks(nonBg);
          await _playButtonRandomPosition(button, asBackground: false);
          _emitGlitch(button.id);
        }
        break;

      case PlayMode.revival:
        final spots =
            revivalSpots.where((s) => s.buttonId == button.id).toList();
        if (spots.isNotEmpty) {
          final spot = spots[_rng.nextInt(spots.length)];
          await _stopAllPlaybacks();
          await _playButtonAtPosition(
            button,
            startMs: spot.startPositionMs,
            asBackground: false,
          );
        } else {
          await _stopAllPlaybacks();
          await _playButtonRandomPosition(button, asBackground: false);
        }
        _emitGlitch(button.id);
        break;
    }

    notifyListeners();
  }

  Future<void> playRevivalSpot(RevivalSpotModel spot) async {
    final btn = _findButtonById(spot.buttonId);
    if (btn == null) return;
    await _pulseFeedback();
    await _stopAllPlaybacks();
    await _playButtonAtPosition(
      btn,
      startMs: spot.startPositionMs,
      asBackground: false,
    );
    _emitGlitch(btn.id);
    notifyListeners();
  }

  Future<bool> saveCurrentMomentAsRevival({String? customTitle}) async {
    final btnId = lastActiveButtonId;
    final startMs = lastStartPositionMs;
    if (btnId == null || startMs == null) return false;

    final btn = _findButtonById(btnId);
    if (btn == null) return false;

    final secText = _formatMs(startMs);
    final spot = RevivalSpotModel(
      id: 'rev_${DateTime.now().microsecondsSinceEpoch}',
      labelId: btn.labelId,
      buttonId: btn.id,
      title: customTitle?.trim().isNotEmpty == true
          ? customTitle!.trim()
          : '${btn.title} ($secText)',
      startPositionMs: startMs,
    );

    revivalSpots.insert(0, spot);
    await _saveToStorage();
    notifyListeners();
    return true;
  }

  Future<void> triggerFullRandomBurst() async {
    final pool = randomScope == RandomScope.allLabels
        ? labels.expand((l) => l.buttons).toList()
        : currentLabel.buttons;

    if (pool.isEmpty) return;

    await _stopAllPlaybacks();
    await _pulseFeedback();

    final count = _rng.nextInt(maxConcurrentPlayers) + 1;
    final shuffled = List<SoundButtonModel>.from(pool)..shuffle(_rng);
    final targets = shuffled.take(min(count, shuffled.length)).toList();

    for (final btn in targets) {
      final sec = _rng.nextInt(25) + 5;
      await _playButtonRandomPosition(
        btn,
        asBackground: false,
        maxPlaySec: sec,
      );
    }

    if (targets.isNotEmpty) {
      _emitGlitch(targets.first.id);
    }

    notifyListeners();
  }

  void _restartAutoTimer() {
    _stopAutoTimer();
    _autoTimer = Timer.periodic(Duration(seconds: autoIntervalSec), (_) async {
      final pool = currentLabel.buttons;
      if (pool.isEmpty) return;
      final btn = pool[_rng.nextInt(pool.length)];
      await _stopAllPlaybacks();
      await _playButtonRandomPosition(
        btn,
        asBackground: false,
        maxPlaySec: btn.playDurationSec ?? autoIntervalSec,
      );
      _emitGlitch(btn.id);
      notifyListeners();
    });
  }

  void _stopAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  Future<void> _playButtonRandomPosition(
    SoundButtonModel button, {
    required bool asBackground,
    bool loop = false,
    int? maxPlaySec,
  }) async {
    final totalMs = button.durationMs ?? 60000;
    final safeMaxMs = max(0, totalMs - 2000);
    final startMs = safeMaxMs > 0 ? _rng.nextInt(safeMaxMs) : 0;

    await _playButtonAtPosition(
      button,
      startMs: startMs,
      asBackground: asBackground,
      loop: loop,
      maxPlaySec: maxPlaySec ?? button.playDurationSec,
    );
  }

  Future<void> _playButtonAtPosition(
    SoundButtonModel button, {
    required int startMs,
    required bool asBackground,
    bool loop = false,
    int? maxPlaySec,
  }) async {
    while (_activePlaybacks.length >= maxConcurrentPlayers) {
      final oldest = _activePlaybacks.removeAt(0);
      oldest.stopTimer?.cancel();
      await oldest.player.dispose();
    }

    final player = AudioPlayer();
    final playback = _ActivePlayback(
      player: player,
      buttonId: button.id,
      isBackground: asBackground,
      startMs: startMs,
    );

    try {
      await player.setFilePath(button.filePath);
      if (loop) {
        await player.setLoopMode(LoopMode.one);
      }
           final clampedStart = (button.durationMs != null
              ? startMs.clamp(0, max(0, button.durationMs! - 500))
              : startMs)
          .toInt();
      await player.seek(Duration(milliseconds: clampedStart));
      _activePlaybacks.add(playback);

      lastActiveButtonId = button.id;
      lastStartPositionMs = clampedStart;

      if (maxPlaySec != null && maxPlaySec > 0 && !loop) {
        playback.stopTimer = Timer(Duration(seconds: maxPlaySec), () {
          _stopPlaybacks([playback]);
          notifyListeners();
        });
      }

      unawaited(player.play());
    } catch (_) {
      playback.stopTimer?.cancel();
      await player.dispose();
    }
  }

  Future<void> _stopPlaybackByButtonId(String buttonId) async {
    final targets =
        _activePlaybacks.where((p) => p.buttonId == buttonId).toList();
    await _stopPlaybacks(targets);
  }

  Future<void> _stopPlaybacks(List<_ActivePlayback> targets) async {
    for (final p in targets) {
      p.stopTimer?.cancel();
      _activePlaybacks.remove(p);
      await p.player.dispose();
    }
  }

  Future<void> _stopAllPlaybacks() async {
    final copy = List<_ActivePlayback>.from(_activePlaybacks);
    _activePlaybacks.clear();
    for (final p in copy) {
      p.stopTimer?.cancel();
      await p.player.dispose();
    }
  }

  SoundButtonModel? _findButtonById(String buttonId) {
    for (final lbl in labels) {
      for (final btn in lbl.buttons) {
        if (btn.id == buttonId) return btn;
      }
    }
    return null;
  }

  Future<void> _pulseFeedback() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(duration: 35);
      }
    } catch (_) {}
  }

  String _formatMs(int ms) {
    final totalSec = ms ~/ 1000;
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _stopAutoTimer();
    for (final p in _activePlaybacks) {
      p.stopTimer?.cancel();
      p.player.dispose();
    }
    super.dispose();
  }
}
