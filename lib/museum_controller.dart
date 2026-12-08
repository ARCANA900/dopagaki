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
  dj, // DJモード（スライド再生・押下中再生・独立タブ・2ターンテーブル）
  soloAndBg, // ソロ＆BG（BG最大4曲＋ソロ1曲）
  revival, // リバイバル（最大60秒更新録音＋最大15秒切り抜き展示）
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
  final bool isDjTab;
  int gridColumns; // 2〜4
  int unlockedSlotCount; // 初期4、最大20
  final List<SoundButtonModel> buttons;
  final List<String> backgroundTrackIds; // 最大4件

  LabelModel({
    required this.id,
    required this.name,
    this.isDjTab = false,
    this.gridColumns = 2,
    this.unlockedSlotCount = 4,
    List<SoundButtonModel>? buttons,
    List<String>? backgroundTrackIds,
  })  : buttons = buttons ?? [],
        backgroundTrackIds = backgroundTrackIds ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isDjTab': isDjTab,
        'gridColumns': gridColumns,
        'unlockedSlotCount': unlockedSlotCount,
        'buttons': buttons.map((b) => b.toJson()).toList(),
        'backgroundTrackIds': backgroundTrackIds,
      };

  factory LabelModel.fromJson(Map<String, dynamic> json) => LabelModel(
        id: json['id'] as String,
        name: json['name'] as String,
        isDjTab: json['isDjTab'] as bool? ?? false,
        gridColumns: (json['gridColumns'] as int? ?? 2).clamp(2, 4).toInt(),
        unlockedSlotCount:
            (json['unlockedSlotCount'] as int? ?? 4).clamp(4, 20).toInt(),
        buttons: ((json['buttons'] as List?) ?? [])
            .map((e) => SoundButtonModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        backgroundTrackIds: List<String>.from(json['backgroundTrackIds'] ?? []),
      );
}

class RevivalClipModel {
  final String id;
  final String title;
  final int recordedBufferSec; // 録音時のバッファ秒数（最大60秒）
  final int clipStartSec; // 切り抜き開始秒（録音バッファ内）
  final int clipDurationSec; // 切り抜き長さ（最大15秒）
  final String? sourceButtonTitle;
  final String? sourceFilePath;

  RevivalClipModel({
    required this.id,
    required this.title,
    required this.recordedBufferSec,
    required this.clipStartSec,
    required this.clipDurationSec,
    this.sourceButtonTitle,
    this.sourceFilePath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'recordedBufferSec': recordedBufferSec,
        'clipStartSec': clipStartSec,
        'clipDurationSec': clipDurationSec,
        'sourceButtonTitle': sourceButtonTitle,
        'sourceFilePath': sourceFilePath,
      };

  factory RevivalClipModel.fromJson(Map<String, dynamic> json) =>
      RevivalClipModel(
        id: json['id'] as String,
        title: json['title'] as String,
        recordedBufferSec: json['recordedBufferSec'] as int,
        clipStartSec: json['clipStartSec'] as int,
        clipDurationSec: (json['clipDurationSec'] as int).clamp(1, 15).toInt(),
        sourceButtonTitle: json['sourceButtonTitle'] as String?,
        sourceFilePath: json['sourceFilePath'] as String?,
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
  static const int maxRecordingBufferSec = 60;
  static const int maxClipDurationSec = 15;
  static const String _storageKey = 'dopagaki_museum_state_v4';

  final Random _rng = Random();
  final List<_ActivePlayback> _activePlaybacks = [];

  // 所持音源プール（未配置残数の計算と配置に使用）
  final List<PickedAudioCandidate> ownedAudioPool = [];

  // 通常モード用ラベル & DJモード専用独立ラベル
  List<LabelModel> standardLabels = [
    LabelModel(id: 'lbl_std_1', name: 'メイン展示', isDjTab: false),
  ];
  String activeStandardLabelId = 'lbl_std_1';

  List<LabelModel> djLabels = [
    LabelModel(id: 'lbl_dj_1', name: 'DJフロアA', isDjTab: true),
  ];
  String activeDjLabelId = 'lbl_dj_1';

  PlayMode currentMode = PlayMode.single;
  int autoIntervalSec = 30;
  bool isFullScreen = false;

  // DJデッキ状態（左: Deck A, 右: Deck B）
  final AudioPlayer _deckAPlayer = AudioPlayer();
  final AudioPlayer _deckBPlayer = AudioPlayer();
  String? deckAButtonId;
  String? deckBButtonId;
  String? activeDjButtonId;
  double deckAProgress = 0.0;
  double deckBProgress = 0.0;
  double deckASensitivity = 1.0; // 操作感度（0.5〜3.0）
  double deckBSensitivity = 1.0;

  // リバイバル録音（最大60秒リング更新）＆切り抜き展示（最大15秒）
  bool isRecordingRevival = false;
  int recordingElapsedSec = 0; // 61秒目で60秒維持
  Timer? _recordingTimer;
  final List<RevivalClipModel> revivalClips = [];
  String? playingRevivalClipId;
  Timer? _revivalPlaybackTimer;

  Timer? _autoTimer;
  String? lastActiveButtonId;
  int? lastStartPositionMs;
  String? statusMessage;

  int glitchNonce = 0;
  String? lastGlitchedButtonId;

  LabelModel get currentLabel {
    if (currentMode == PlayMode.dj) {
      return djLabels.firstWhere(
        (l) => l.id == activeDjLabelId,
        orElse: () => djLabels.first,
      );
    }
    return standardLabels.firstWhere(
      (l) => l.id == activeStandardLabelId,
      orElse: () => standardLabels.first,
    );
  }

  List<LabelModel> get visibleTabs =>
      currentMode == PlayMode.dj ? djLabels : standardLabels;

  /// 現在ラベルに配置済みのボタン数から、所持音源のうち未配置の残り数を返す
  int get remainingUnplacedAudioCount {
    final placedPaths = <String>{};
    for (final l in [...standardLabels, ...djLabels]) {
      for (final b in l.buttons) {
        placedPaths.add(b.filePath);
      }
    }
    final unplaced = ownedAudioPool
        .where((c) => !placedPaths.contains(c.filePath))
        .length;
    return max(0, unplaced);
  }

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
    if (deckAButtonId == buttonId) return 'A';
    if (deckBButtonId == buttonId) return 'B';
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

      final loadedPool = ((data['ownedAudioPool'] as List?) ?? [])
          .map(
            (e) => PickedAudioCandidate(
              title: e['title'] as String? ?? '無題',
              filePath: e['filePath'] as String? ?? '',
              durationMs: e['durationMs'] as int?,
            ),
          )
          .where((c) => c.filePath.isNotEmpty)
          .toList();
      ownedAudioPool
        ..clear()
        ..addAll(loadedPool);

      final loadedStd = ((data['standardLabels'] as List?) ?? [])
          .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loadedStd.isNotEmpty) {
        standardLabels = loadedStd;
        activeStandardLabelId =
            data['activeStandardLabelId'] as String? ?? standardLabels.first.id;
      }

      final loadedDj = ((data['djLabels'] as List?) ?? [])
          .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loadedDj.isNotEmpty) {
        djLabels = loadedDj;
        activeDjLabelId =
            data['activeDjLabelId'] as String? ?? djLabels.first.id;
      }

      final loadedClips = ((data['revivalClips'] as List?) ?? [])
          .map((e) => RevivalClipModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      revivalClips
        ..clear()
        ..addAll(loadedClips);

      deckAButtonId = data['deckAButtonId'] as String?;
      deckBButtonId = data['deckBButtonId'] as String?;
      deckASensitivity = (data['deckASensitivity'] as num?)?.toDouble() ?? 1.0;
      deckBSensitivity = (data['deckBSensitivity'] as num?)?.toDouble() ?? 1.0;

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
        'ownedAudioPool': ownedAudioPool
            .map((c) => {
                  'title': c.title,
                  'filePath': c.filePath,
                  'durationMs': c.durationMs,
                })
            .toList(),
        'standardLabels': standardLabels.map((l) => l.toJson()).toList(),
        'activeStandardLabelId': activeStandardLabelId,
        'djLabels': djLabels.map((l) => l.toJson()).toList(),
        'activeDjLabelId': activeDjLabelId,
        'revivalClips': revivalClips.map((c) => c.toJson()).toList(),
        'deckAButtonId': deckAButtonId,
        'deckBButtonId': deckBButtonId,
        'deckASensitivity': deckASensitivity,
        'deckBSensitivity': deckBSensitivity,
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  void toggleFullScreen() {
    isFullScreen = !isFullScreen;
    notifyListeners();
  }

  Future<void> selectLabel(String labelId) async {
    if (currentLabel.id == labelId) return;
    await stopAllPlayback();
    if (currentMode == PlayMode.dj) {
      activeDjLabelId = labelId;
    } else {
      activeStandardLabelId = labelId;
      if (currentMode == PlayMode.autoTimer) {
        _restartAutoTimer();
      }
    }
    await _saveToStorage();
    notifyListeners();
  }

  void addLabel(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final id = 'lbl_${DateTime.now().millisecondsSinceEpoch}';
    if (currentMode == PlayMode.dj) {
      djLabels.add(LabelModel(id: id, name: trimmed, isDjTab: true));
      activeDjLabelId = id;
    } else {
      standardLabels.add(LabelModel(id: id, name: trimmed, isDjTab: false));
      activeStandardLabelId = id;
    }
    _saveToStorage();
    notifyListeners();
  }

  void setGridColumns(int columns) {
    currentLabel.gridColumns = columns.clamp(2, 4).toInt();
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

  /// 「ボタン2個追加」
  void unlockTwoButtonSlots() {
    final lbl = currentLabel;
    lbl.unlockedSlotCount =
        (lbl.unlockedSlotCount + 2).clamp(4, maxButtonsPerLabel).toInt();
    statusMessage = 'ボタン枠が2個追加されました（現在${lbl.unlockedSlotCount}枠）';
    _saveToStorage();
    notifyListeners();
  }

  Future<(PickedAudioCandidate?, String?)> pickAudioCandidate() async {
    final lbl = currentLabel;
    if (!canAddMoreButtons()) {
      return (null, 'このタブの枠がいっぱいです（最大$maxButtonsPerLabel曲。「ボタン2個追加」で拡張できます）');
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
    final candidate = PickedAudioCandidate(
      title: cleanTitle.isEmpty ? '無題の音源' : cleanTitle,
      filePath: path,
      durationMs: durationMs,
    );

    if (!ownedAudioPool.any((c) => c.filePath == candidate.filePath)) {
      ownedAudioPool.add(candidate);
    }

    return (candidate, null);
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

  /// DJモード以外で長押しドラッグによる移動・入れ替え
  Future<void> moveOrSwapButton(int fromIndex, int toIndex) async {
    if (currentMode == PlayMode.dj) return;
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
    if (lastActiveButtonId == buttonId) {
      lastActiveButtonId = null;
      lastStartPositionMs = null;
    }
    await _saveToStorage();
    notifyListeners();
  }

  /// 全モード共通：ダブルタップでデッキA / デッキBへ固定・解除
  Future<void> togglePinButtonToDeck(String buttonId) async {
    await _pulseFeedback();
    final btn = findButtonById(buttonId);
    if (btn == null) return;

    if (deckAButtonId == buttonId) {
      deckAButtonId = null;
      deckAProgress = 0.0;
    } else if (deckBButtonId == buttonId) {
      deckBButtonId = null;
      deckBProgress = 0.0;
    } else if (deckAButtonId == null) {
      deckAButtonId = buttonId;
      deckAProgress = 0.0;
    } else if (deckBButtonId == null) {
      deckBButtonId = buttonId;
      deckBProgress = 0.0;
    } else {
      deckAButtonId = buttonId;
      deckAProgress = 0.0;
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
        // DJモードは押している間だけ再生（タップ単発は即停止）
        await playDjHoldStart(button);
        await Future<void>.delayed(const Duration(milliseconds: 120));
        await stopDjHoldPlayback();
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
        await _stopAllPlaybacks();
        await _playConfiguredButton(button, asBackground: false);
        _emitGlitch(button.id);
        break;
    }

    notifyListeners();
  }

  /// DJモード：押している間だけ再生を開始（スライドでボタンA→ボタンBへ切替）
  Future<void> playDjHoldStart(SoundButtonModel button) async {
    if (activeDjButtonId == button.id && _deckAPlayer.playing) return;
    await _pulseFeedback();
    activeDjButtonId = button.id;
    lastActiveButtonId = button.id;
    lastStartPositionMs = 0;

    try {
      await _deckAPlayer.stop();
      await _deckAPlayer.setFilePath(button.filePath);
      await _deckAPlayer.seek(Duration.zero);
      unawaited(_deckAPlayer.play());
    } catch (_) {}
    _emitGlitch(button.id);
    notifyListeners();
  }

  /// DJモード：指を離したときに停止
  Future<void> stopDjHoldPlayback() async {
    activeDjButtonId = null;
    try {
      await _deckAPlayer.stop();
    } catch (_) {}
    notifyListeners();
  }

  /// ターンテーブル中央：再生/停止切り替え（0: Deck A, 1: Deck B）
  Future<void> toggleDeckPlayPause(int deckIndex) async {
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    if (btn == null) return;
    await _pulseFeedback();

    final player = deckIndex == 0 ? _deckAPlayer : _deckBPlayer;
    if (activeDjButtonId == btn.id && player.playing) {
      await player.pause();
      activeDjButtonId = null;
    } else {
      await _stopAllPlaybacks();
      activeDjButtonId = btn.id;
      lastActiveButtonId = btn.id;
      try {
        if (player.audioSource == null) {
          await player.setFilePath(btn.filePath);
        }
        final totalMs =
            btn.durationMs ?? player.duration?.inMilliseconds ?? 60000;
        final prog = deckIndex == 0 ? deckAProgress : deckBProgress;
        final seekMs = (totalMs * prog).round().clamp(0, max(0, totalMs - 200)).toInt();
        await player.seek(Duration(milliseconds: seekMs));
        unawaited(player.play());
      } catch (_) {}
      _emitGlitch(btn.id);
    }
    notifyListeners();
  }

  /// ターンテーブル左右回転操作（dx < 0 で左回転＝巻き戻し、dx > 0 で右回転＝早送り＋高速再生）
  Future<void> scratchTurntable(int deckIndex, double deltaDx) async {
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    if (btn == null) return;

    final sens = deckIndex == 0 ? deckASensitivity : deckBSensitivity;
    final player = deckIndex == 0 ? _deckAPlayer : _deckBPlayer;
    final totalMs = btn.durationMs ?? player.duration?.inMilliseconds ?? 60000;
    if (totalMs <= 0) return;

    final currentProg = deckIndex == 0 ? deckAProgress : deckBProgress;
    final deltaProg = (deltaDx / 180.0) * sens;
    final nextProg = (currentProg + deltaProg).clamp(0.0, 1.0).toDouble();

    if (deckIndex == 0) {
      deckAProgress = nextProg;
    } else {
      deckBProgress = nextProg;
    }

    final seekMs = (totalMs * nextProg).round().clamp(0, max(0, totalMs - 100)).toInt();
    activeDjButtonId = btn.id;
    lastActiveButtonId = btn.id;
    lastStartPositionMs = seekMs;

    try {
      if (player.audioSource == null) {
        await player.setFilePath(btn.filePath);
      }
      // キュルキュルと高速再生感を出すため再生速度をブーストしてシーク再生
      await player.setSpeed(deltaDx >= 0 ? 1.8 : 1.4);
      await player.seek(Duration(milliseconds: seekMs));
      if (!player.playing) {
        unawaited(player.play());
      }
    } catch (_) {}
    notifyListeners();
  }

  /// ターンテーブルダブルタップ設定反映（再生位置0.0〜1.0、操作感度0.5〜3.0）
  Future<void> configureDeck(
    int deckIndex, {
    required double progress,
    required double sensitivity,
  }) async {
    final clampedProg = progress.clamp(0.0, 1.0).toDouble();
    final clampedSens = sensitivity.clamp(0.5, 3.0).toDouble();

    if (deckIndex == 0) {
      deckAProgress = clampedProg;
      deckASensitivity = clampedSens;
      final btn = deckAButton;
      if (btn != null) {
        final totalMs = btn.durationMs ?? _deckAPlayer.duration?.inMilliseconds ?? 60000;
        final seekMs = (totalMs * clampedProg).round().clamp(0, max(0, totalMs - 100)).toInt();
        try {
          if (_deckAPlayer.audioSource == null) {
            await _deckAPlayer.setFilePath(btn.filePath);
          }
          await _deckAPlayer.seek(Duration(milliseconds: seekMs));
        } catch (_) {}
      }
    } else {
      deckBProgress = clampedProg;
      deckBSensitivity = clampedSens;
      final btn = deckBButton;
      if (btn != null) {
        final totalMs = btn.durationMs ?? _deckBPlayer.duration?.inMilliseconds ?? 60000;
        final seekMs = (totalMs * clampedProg).round().clamp(0, max(0, totalMs - 100)).toInt();
        try {
          if (_deckBPlayer.audioSource == null) {
            await _deckBPlayer.setFilePath(btn.filePath);
          }
          await _deckBPlayer.seek(Duration(milliseconds: seekMs));
        } catch (_) {}
      }
    }

    await _saveToStorage();
    notifyListeners();
  }

  /// リバイバル録音ボタン押下：録音開始 ⇔ 録音停止（切り抜き保存へ）
  bool toggleRevivalRecording() {
    if (!isRecordingRevival) {
      isRecordingRevival = true;
      recordingElapsedSec = 0;
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        // 61秒目で最初の1秒が消え、最大60秒の最新バッファを維持
        recordingElapsedSec = min(maxRecordingBufferSec, recordingElapsedSec + 1);
        notifyListeners();
      });
      notifyListeners();
      return true; // 録音開始
    } else {
      _recordingTimer?.cancel();
      _recordingTimer = null;
      isRecordingRevival = false;
      notifyListeners();
      return false; // 録音停止（切り抜き保存画面へ）
    }
  }

  /// 最大60秒録音バッファから最大15秒を切り抜き保存
  Future<void> saveRevivalClip({
    required String title,
    required int clipStartSec,
    required int clipDurationSec,
  }) async {
    final bufferSec = max(1, recordingElapsedSec).clamp(1, maxRecordingBufferSec);
    final safeDur = clipDurationSec.clamp(1, maxClipDurationSec).toInt();
    final safeStart = clipStartSec.clamp(0, max(0, bufferSec - 1)).toInt();

    final srcBtn =
        lastActiveButtonId != null ? findButtonById(lastActiveButtonId!) : null;

    final clip = RevivalClipModel(
      id: 'clip_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim().isEmpty
          ? 'リバイバル切り抜き (${safeDur}秒)'
          : title.trim(),
      recordedBufferSec: bufferSec,
      clipStartSec: safeStart,
      clipDurationSec: safeDur,
      sourceButtonTitle: srcBtn?.title,
      sourceFilePath: srcBtn?.filePath,
    );

    revivalClips.insert(0, clip);
    recordingElapsedSec = 0;
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> playRevivalClip(RevivalClipModel clip) async {
    await stopAllPlayback();
    await _pulseFeedback();
    playingRevivalClipId = clip.id;

    if (clip.sourceFilePath != null) {
      final player = AudioPlayer();
      final playback = _ActivePlayback(
        player: player,
        buttonId: clip.id,
        isBackground: false,
        startMs: clip.clipStartSec * 1000,
      );
      try {
        await player.setFilePath(clip.sourceFilePath!);
        await player.seek(Duration(seconds: clip.clipStartSec));
        _activePlaybacks.add(playback);
        unawaited(player.play());
      } catch (_) {
        await player.dispose();
      }
    }

    _revivalPlaybackTimer?.cancel();
    _revivalPlaybackTimer = Timer(
      Duration(seconds: clip.clipDurationSec.clamp(1, maxClipDurationSec)),
      () async {
        playingRevivalClipId = null;
        await _stopAllPlaybacks();
        notifyListeners();
      },
    );
    notifyListeners();
  }

  Future<void> deleteRevivalClip(String clipId) async {
    if (playingRevivalClipId == clipId) {
      playingRevivalClipId = null;
      _revivalPlaybackTimer?.cancel();
      await _stopAllPlaybacks();
    }
    revivalClips.removeWhere((c) => c.id == clipId);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> stopAllPlayback() async {
    _stopAutoTimer();
    _revivalPlaybackTimer?.cancel();
    playingRevivalClipId = null;
    await _stopAllPlaybacks();
    activeDjButtonId = null;
    try {
      await _deckAPlayer.setSpeed(1.0);
      await _deckBPlayer.setSpeed(1.0);
      await _deckAPlayer.stop();
      await _deckBPlayer.stop();
    } catch (_) {}
    notifyListeners();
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
    for (final lbl in [...standardLabels, ...djLabels]) {
      for (final btn in lbl.buttons) {
        if (btn.id == buttonId) return btn;
      }
    }
    return null;
  }

  Future<void> _pulseFeedback() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(duration: 30);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _stopAutoTimer();
    _recordingTimer?.cancel();
    _revivalPlaybackTimer?.cancel();
    for (final p in _activePlaybacks) {
      p.stopTimer?.cancel();
      p.player.dispose();
    }
    _deckAPlayer.dispose();
    _deckBPlayer.dispose();
    super.dispose();
  }
}
