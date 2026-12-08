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
  dj, // DJモード（頭出し・なぞり再生・2ターンテーブル）
  soloAndBg, // ソロ＆BG（BG最大4曲＋ソロ1曲）
  revival, // リバイバル
}

class PickedAudioCandidate {
  final String title;
  final String filePath;
  final int? durationMs;

  PickedAudioCandidate({
    required this.title,
    required this.filePath,
    this.durationMs,
  });
}

class SoundButtonModel {
  final String id;
  final String labelId;
  String title;
  final String filePath;
  final int? durationMs;
  int? playDurationSec;
  bool randomStart;
  int? endPositionMs;

  SoundButtonModel({
    required this.id,
    required this.labelId,
    required this.title,
    required this.filePath,
    this.durationMs,
    this.playDurationSec,
    this.randomStart = true,
    this.endPositionMs,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelId': labelId,
        'title': title,
        'filePath': filePath,
        'durationMs': durationMs,
        'playDurationSec': playDurationSec,
        'randomStart': randomStart,
        'endPositionMs': endPositionMs,
      };

  factory SoundButtonModel.fromJson(Map<String, dynamic> json) =>
      SoundButtonModel(
        id: json['id'] as String,
        labelId: json['labelId'] as String,
        title: json['title'] as String,
        filePath: json['filePath'] as String,
        durationMs: json['durationMs'] as int?,
        playDurationSec: json['playDurationSec'] as int?,
        randomStart: json['randomStart'] as bool? ?? true,
        endPositionMs: json['endPositionMs'] as int?,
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
  static const String _storageKey = 'dopagaki_museum_state_v3';

  final Random _rng = Random();
  final List<_ActivePlayback> _activePlaybacks = [];

  final AudioPlayer _deckAPlayer = AudioPlayer();
  final AudioPlayer _deckBPlayer = AudioPlayer();
  String? deckAButtonId;
  String? deckBButtonId;
  String? activeDjButtonId;
  double djScrubProgress = 0.0;

  List<LabelModel> labels = [
    LabelModel(id: 'lbl_default', name: 'メイン展示'),
  ];
  String activeLabelId = 'lbl_default';

  PlayMode currentMode = PlayMode.single;
  int autoIntervalSec = 30;
  bool isFullScreen = false;

  final List<RevivalSpotModel> revivalSpots = [];
  Timer? _autoTimer;

  String? lastActiveButtonId;
  int? lastStartPositionMs;
  String? statusMessage;

  int glitchNonce = 0;
  String? lastGlitchedButtonId;

  LabelModel get currentLabel => labels.firstWhere(
        (l) => l.id == activeLabelId,
        orElse: () => labels.first,
      );

  SoundButtonModel? get deckAButton =>
      deckAButtonId == null ? null : findButtonById(deckAButtonId!);

  SoundButtonModel? get deckBButton =>
      deckBButtonId == null ? null : findButtonById(deckBButtonId!);

  List<String> get activeButtonIds {
    final ids = _activePlaybacks.map((p) => p.buttonId).toList();
    if (currentMode == PlayMode.dj && activeDjButtonId != null) {
      ids.add(activeDjButtonId!);
    }
    return ids;
  }

  bool isBackgroundTrack(String buttonId) =>
      currentLabel.backgroundTrackIds.contains(buttonId);

  String pinnedDeckLabel(String buttonId) {
    if (deckAButtonId == buttonId) return 'DECK A';
    if (deckBButtonId == buttonId) return 'DECK B';
    return '';
  }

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

      deckAButtonId = data['deckAButtonId'] as String?;
      deckBButtonId = data['deckBButtonId'] as String?;
      if (deckAButtonId != null && findButtonById(deckAButtonId!) == null) {
        deckAButtonId = null;
      }
      if (deckBButtonId != null && findButtonById(deckBButtonId!) == null) {
        deckBButtonId = null;
      }
    } catch (_) {}
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'activeLabelId': activeLabelId,
        'labels': labels.map((l) => l.toJson()).toList(),
        'revivalSpots': revivalSpots.map((s) => s.toJson()).toList(),
        'deckAButtonId': deckAButtonId,
        'deckBButtonId': deckBButtonId,
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  void toggleFullScreen() {
    isFullScreen = !isFullScreen;
    notifyListeners();
  }

  Future<void> selectLabel(String labelId) async {
    if (activeLabelId == labelId) return;
    await stopAllPlayback();
    activeLabelId = labelId;
    if (currentMode == PlayMode.autoTimer) {
      _restartAutoTimer();
    }
    await _saveToStorage();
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
        (lbl.unlockedSlotCount + addCount).clamp(4, maxButtonsPerLabel).toInt();
    statusMessage = '展示枠が ${lbl.unlockedSlotCount} 枠に拡張されました';
    _saveToStorage();
    notifyListeners();
  }

  Future<(PickedAudioCandidate?, String?)> pickAudioCandidate() async {
    final lbl = currentLabel;
    if (!canAddMoreButtons()) {
      return (null, 'このラベルの解放済み枠がいっぱいです（最大$maxButtonsPerLabel曲）');
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return (null, null);

    final file = result.files.first;
    final path = file.path;
    if (path == null) return (null, 'ファイルパスを取得できませんでした');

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
    return (
      PickedAudioCandidate(
        title: cleanTitle.isEmpty ? '無題の展示品' : cleanTitle,
        filePath: path,
        durationMs: durationMs,
      ),
      null,
    );
  }

  Future<void> registerAudioWithConfig({
    required PickedAudioCandidate candidate,
    required String title,
    required bool randomStart,
    int? endPositionMs,
    int? playDurationSec,
  }) async {
    final lbl = currentLabel;
    final trimmed = title.trim();
    final button = SoundButtonModel(
      id: 'btn_${DateTime.now().microsecondsSinceEpoch}',
      labelId: lbl.id,
      title: trimmed.isEmpty ? candidate.title : trimmed,
      filePath: candidate.filePath,
      durationMs: candidate.durationMs,
      playDurationSec: playDurationSec,
      randomStart: randomStart,
      endPositionMs: endPositionMs,
    );

    lbl.buttons.add(button);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> moveOrSwapButton(int fromIndex, int toIndex) async {
    final btns = currentLabel.buttons;
    if (fromIndex < 0 || fromIndex >= btns.length) return;
    if (toIndex < 0) return;

    await _pulseFeedback();
    if (toIndex >= btns.length) {
      final item = btns.removeAt(fromIndex);
      final targetIdx = toIndex.clamp(0, btns.length).toInt();
      btns.insert(targetIdx, item);
    } else if (fromIndex != toIndex) {
      final temp = btns[fromIndex];
      btns[fromIndex] = btns[toIndex];
      btns[toIndex] = temp;
    }

    await _saveToStorage();
    notifyListeners();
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

  void updateButtonPlaybackConfig(
    String buttonId, {
    required bool randomStart,
    int? endPositionMs,
    int? playDurationSec,
  }) {
    for (final btn in currentLabel.buttons) {
      if (btn.id == buttonId) {
        btn.randomStart = randomStart;
        btn.endPositionMs = endPositionMs;
        btn.playDurationSec = playDurationSec;
        break;
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  Future<void> deleteButton(String buttonId) async {
    await _stopPlaybackByButtonId(buttonId);
    if (deckAButtonId == buttonId) deckAButtonId = null;
    if (deckBButtonId == buttonId) deckBButtonId = null;
    if (activeDjButtonId == buttonId) {
      activeDjButtonId = null;
      await _deckAPlayer.stop();
      await _deckBPlayer.stop();
    }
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

  Future<void> togglePinButtonToDeck(String buttonId) async {
    await _pulseFeedback();
    final btn = findButtonById(buttonId);
    if (btn == null) return;

    if (deckAButtonId == buttonId) {
      deckAButtonId = null;
      statusMessage = 'DECK A の固定を解除: ${btn.title}';
    } else if (deckBButtonId == buttonId) {
      deckBButtonId = null;
      statusMessage = 'DECK B の固定を解除: ${btn.title}';
    } else if (deckAButtonId == null) {
      deckAButtonId = buttonId;
      statusMessage = 'DECK A に固定: ${btn.title}';
    } else if (deckBButtonId == null) {
      deckBButtonId = buttonId;
      statusMessage = 'DECK B に固定: ${btn.title}';
    } else {
      deckAButtonId = buttonId;
      statusMessage = 'DECK A を入替固定: ${btn.title}';
    }

    _emitGlitch(buttonId);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> setPlayMode(PlayMode mode) async {
    if (currentMode == mode) return;
    await stopAllPlayback();
    currentMode = mode;
    _stopAutoTimer();

    if (mode == PlayMode.autoTimer) {
      _restartAutoTimer();
    } else if (mode == PlayMode.soloAndBg) {
      await _syncBackgroundTracks();
    }

    notifyListeners();
  }

  void setAutoIntervalSec(int sec) {
    autoIntervalSec = sec.clamp(3, 300).toInt();
    if (currentMode == PlayMode.autoTimer) {
      _restartAutoTimer();
    }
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
      final btn = findButtonById(buttonId);
      if (btn != null) {
        await _playConfiguredButton(btn, asBackground: true, loop: true);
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
        final btn = findButtonById(bgId);
        if (btn != null) {
          await _playConfiguredButton(btn, asBackground: true, loop: true);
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
        await _playConfiguredButton(button, asBackground: false);
        _emitGlitch(button.id);
        break;

      case PlayMode.multi:
        final existing =
            _activePlaybacks.where((p) => p.buttonId == button.id).toList();
        if (existing.isNotEmpty) {
          await _stopPlaybacks(existing);
        } else {
          await _playConfiguredButton(button, asBackground: false);
          _emitGlitch(button.id);
        }
        break;

      case PlayMode.autoTimer:
        await _stopAllPlaybacks();
        await _playConfiguredButton(button, asBackground: false);
        _emitGlitch(button.id);
        _restartAutoTimer();
        break;

      case PlayMode.dj:
        await playDjFromStart(button);
        _emitGlitch(button.id);
        break;

      case PlayMode.soloAndBg:
        if (isBackgroundTrack(button.id)) {
          await toggleBackgroundTrack(button.id);
        } else {
          final nonBg =
              _activePlaybacks.where((p) => !p.isBackground).toList();
          await _stopPlaybacks(nonBg);
          await _playConfiguredButton(button, asBackground: false);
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
          await _playConfiguredButton(button, asBackground: false);
        }
        _emitGlitch(button.id);
        break;
    }

    notifyListeners();
  }

  Future<void> playDjFromStart(SoundButtonModel button) async {
    await _stopAllPlaybacks();
    activeDjButtonId = button.id;
    djScrubProgress = 0.0;
    lastActiveButtonId = button.id;
    lastStartPositionMs = 0;

    final player = _playerForButtonInDj(button.id);
    final otherPlayer = player == _deckAPlayer ? _deckBPlayer : _deckAPlayer;
    await otherPlayer.stop();

    try {
      await player.setFilePath(button.filePath);
      await player.seek(Duration.zero);
      unawaited(player.play());
    } catch (_) {}
    notifyListeners();
  }

  Future<void> scrubDjTrack(double normalizedPos, {SoundButtonModel? target}) async {
    final clamped = normalizedPos.clamp(0.0, 1.0).toDouble();
    djScrubProgress = clamped;

    final btn = target ??
        (activeDjButtonId != null ? findButtonById(activeDjButtonId!) : null) ??
        deckAButton ??
        deckBButton ??
        (currentLabel.buttons.isNotEmpty ? currentLabel.buttons.first : null);
    if (btn == null) {
      notifyListeners();
      return;
    }

    activeDjButtonId = btn.id;
    final player = _playerForButtonInDj(btn.id);
    final totalMs = btn.durationMs ?? player.duration?.inMilliseconds ?? 60000;
    final int seekMs =
        (totalMs * clamped).round().clamp(0, max(0, totalMs - 200)).toInt();

    lastActiveButtonId = btn.id;
    lastStartPositionMs = seekMs;

    try {
      if (player.audioSource == null) {
        await player.setFilePath(btn.filePath);
      }
      await player.seek(Duration(milliseconds: seekMs));
      if (!player.playing) {
        unawaited(player.play());
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> playOrToggleDeck(int deckIndex) async {
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    if (btn == null) return;
    await _pulseFeedback();

    final player = deckIndex == 0 ? _deckAPlayer : _deckBPlayer;
    final otherPlayer = deckIndex == 0 ? _deckBPlayer : _deckAPlayer;

    if (activeDjButtonId == btn.id && player.playing) {
      await player.pause();
    } else {
      await _stopAllPlaybacks();
      await otherPlayer.stop();
      activeDjButtonId = btn.id;
      lastActiveButtonId = btn.id;
      try {
        if (player.audioSource == null) {
          await player.setFilePath(btn.filePath);
        }
        unawaited(player.play());
      } catch (_) {}
      _emitGlitch(btn.id);
    }
    notifyListeners();
  }

  Future<void> rewindDeck(int deckIndex, {int deltaMs = -1500}) async {
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    if (btn == null) return;
    final player = deckIndex == 0 ? _deckAPlayer : _deckBPlayer;

    try {
      if (player.audioSource == null) {
        await player.setFilePath(btn.filePath);
      }
      final currentMs = player.position.inMilliseconds;
      final totalMs = btn.durationMs ?? player.duration?.inMilliseconds ?? 60000;
      final int nextMs = (currentMs + deltaMs)
          .clamp(0, max(0, totalMs - 200))
          .toInt();
      await player.seek(Duration(milliseconds: nextMs));
      if (totalMs > 0) {
        djScrubProgress = (nextMs / totalMs).clamp(0.0, 1.0).toDouble();
      }
      activeDjButtonId = btn.id;
      lastActiveButtonId = btn.id;
      lastStartPositionMs = nextMs;
    } catch (_) {}
    notifyListeners();
  }

  AudioPlayer _playerForButtonInDj(String buttonId) {
    if (buttonId == deckBButtonId) return _deckBPlayer;
    return _deckAPlayer;
  }

  Future<void> stopAllPlayback() async {
    _stopAutoTimer();
    await _stopAllPlaybacks();
    activeDjButtonId = null;
    try {
      await _deckAPlayer.stop();
      await _deckBPlayer.stop();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> playRevivalSpot(RevivalSpotModel spot) async {
    final btn = findButtonById(spot.buttonId);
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

    final btn = findButtonById(btnId);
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

  void _restartAutoTimer() {
    _stopAutoTimer();
    _autoTimer = Timer.periodic(Duration(seconds: autoIntervalSec), (_) async {
      final pool = currentLabel.buttons;
      if (pool.isEmpty) return;
      final btn = pool[_rng.nextInt(pool.length)];
      await _stopAllPlaybacks();
      await _playConfiguredButton(
        btn,
        asBackground: false,
        overridePlaySec: btn.playDurationSec ?? autoIntervalSec,
      );
      _emitGlitch(btn.id);
      notifyListeners();
    });
  }

  void _stopAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  Future<void> _playConfiguredButton(
    SoundButtonModel button, {
    required bool asBackground,
    bool loop = false,
    int? overridePlaySec,
  }) async {
    final effectiveEndMs = button.endPositionMs ?? button.durationMs ?? 60000;
    final upperBoundMs = max(0, effectiveEndMs - 500);
    final startMs = (button.randomStart && upperBoundMs > 0)
        ? _rng.nextInt(upperBoundMs)
        : 0;

    int? computedPlayMs;
    final playSec = overridePlaySec ?? button.playDurationSec;
    if (playSec != null && playSec > 0) {
      computedPlayMs = playSec * 1000;
    }
    if (button.endPositionMs != null && button.endPositionMs! > startMs) {
      final spanMs = button.endPositionMs! - startMs;
      computedPlayMs =
          computedPlayMs != null ? min(computedPlayMs, spanMs) : spanMs;
    }

    await _playButtonAtPosition(
      button,
      startMs: startMs,
      asBackground: asBackground,
      loop: loop,
      maxPlayMs: computedPlayMs,
    );
  }

  Future<void> _playButtonAtPosition(
    SoundButtonModel button, {
    required int startMs,
    required bool asBackground,
    bool loop = false,
    int? maxPlayMs,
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

      if (maxPlayMs != null && maxPlayMs > 0 && !loop) {
        playback.stopTimer = Timer(Duration(milliseconds: maxPlayMs), () {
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

  SoundButtonModel? findButtonById(String buttonId) {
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
    _deckAPlayer.dispose();
    _deckBPlayer.dispose();
    super.dispose();
  }
}
