import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

enum PlayMode {
  single, // 単発切替
  multi, // 同時再生（最大5曲）
  autoTimer, // 自動タイマー
  dj, // DJモード（鍵盤なぞり再生・最大5同時・独立タブ・1ターンテーブル）
  revival, // リバイバル（他モード録音・切り抜き15秒の展示再生）
}

enum DjButtonPlayType {
  hold, // 押している間再生
  timed, // 指定時間再生（重ね再生対応）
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

  Map<String, dynamic> toJson() => {
        'title': title,
        'filePath': filePath,
        'durationMs': durationMs,
      };

  factory PickedAudioCandidate.fromJson(Map<String, dynamic> json) =>
      PickedAudioCandidate(
        title: json['title'] as String? ?? '無題の音源',
        filePath: json['filePath'] as String? ?? '',
        durationMs: json['durationMs'] as int?,
      );
}

class DjTrackSlot {
  final String title;
  final String filePath;
  final int? durationMs;
  double volume;

  DjTrackSlot({
    required this.title,
    required this.filePath,
    this.durationMs,
    this.volume = 1.0,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'filePath': filePath,
        'durationMs': durationMs,
        'volume': volume,
      };

  factory DjTrackSlot.fromJson(Map<String, dynamic> json) => DjTrackSlot(
        title: json['title'] as String? ?? '無題のトラック',
        filePath: json['filePath'] as String? ?? '',
        durationMs: json['durationMs'] as int?,
        volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      );
}

class SoundButtonModel {
  final String id;
  final String labelId;
  String title;
  final String filePath;
  final int? durationMs;
  bool dopagakiRandom; // 通常モード用：ドパガキ機能（ランダム再生）の有無
  int rangeStartMs; // 開始位置（ms）
  int? rangeEndMs; // 終了位置（ms）
  double volume; // 0.0〜1.0
  DjButtonPlayType djPlayType; // DJモード用：押下中再生 / 指定時間再生
  int djTouchDurationMs; // DJモード用：指定時間再生の長さ（ms）

  SoundButtonModel({
    required this.id,
    required this.labelId,
    required this.title,
    required this.filePath,
    this.durationMs,
    this.dopagakiRandom = false,
    this.rangeStartMs = 0,
    this.rangeEndMs,
    this.volume = 1.0,
    this.djPlayType = DjButtonPlayType.hold,
    this.djTouchDurationMs = 1500,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelId': labelId,
        'title': title,
        'filePath': filePath,
        'durationMs': durationMs,
        'dopagakiRandom': dopagakiRandom,
        'rangeStartMs': rangeStartMs,
        'rangeEndMs': rangeEndMs,
        'volume': volume,
        'djPlayType': djPlayType.name,
        'djTouchDurationMs': djTouchDurationMs,
      };

  factory SoundButtonModel.fromJson(Map<String, dynamic> json) {
    final playTypeName = json['djPlayType'] as String?;
    final parsedPlayType = DjButtonPlayType.values.firstWhere(
      (e) => e.name == playTypeName,
      orElse: () => DjButtonPlayType.hold,
    );
    return SoundButtonModel(
      id: json['id'] as String,
      labelId: json['labelId'] as String,
      title: json['title'] as String,
      filePath: json['filePath'] as String,
      durationMs: json['durationMs'] as int?,
      dopagakiRandom: json['dopagakiRandom'] as bool? ?? false,
      rangeStartMs: max(0, json['rangeStartMs'] as int? ?? 0),
      rangeEndMs: json['rangeEndMs'] as int?,
      volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      djPlayType: parsedPlayType,
      djTouchDurationMs:
          max(100, json['djTouchDurationMs'] as int? ?? 1500),
    );
  }
}

class LabelModel {
  final String id;
  String name;
  final bool isDjTab;
  int gridColumns; // 2〜4
  int ownedCapacity; // このタブが所持しているボタン枠上限（初期4、最大20）
  final List<SoundButtonModel> buttons;

  LabelModel({
    required this.id,
    required this.name,
    this.isDjTab = false,
    this.gridColumns = 2,
    this.ownedCapacity = 4,
    List<SoundButtonModel>? buttons,
  }) : buttons = buttons ?? [];

  int get remainingButtons => max(
        0,
        ownedCapacity.clamp(0, MuseumController.maxButtonsPerTab) -
            buttons.length,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isDjTab': isDjTab,
        'gridColumns': gridColumns,
        'ownedCapacity': ownedCapacity,
        'buttons': buttons.map((b) => b.toJson()).toList(),
      };

  factory LabelModel.fromJson(Map<String, dynamic> json) => LabelModel(
        id: json['id'] as String,
        name: json['name'] as String,
        isDjTab: json['isDjTab'] as bool? ?? false,
        gridColumns: (json['gridColumns'] as int? ?? 2).clamp(2, 4).toInt(),
        ownedCapacity:
            (json['ownedCapacity'] as int? ?? 4).clamp(0, 20).toInt(),
        buttons: ((json['buttons'] as List?) ?? [])
            .map((e) => SoundButtonModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class RevivalClipModel {
  final String id;
  String title;
  double volume; // 0.0〜1.0
  bool isNew; // 未再生なら true
  final int recordedBufferSec;
  final int startSec;
  final int endSec;
  final String? sourceFilePath;

  RevivalClipModel({
    required this.id,
    required this.title,
    this.volume = 1.0,
    this.isNew = true,
    required this.recordedBufferSec,
    required this.startSec,
    required this.endSec,
    this.sourceFilePath,
  });

  int get durationSec => max(1, min(15, endSec - startSec));

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'volume': volume,
        'isNew': isNew,
        'recordedBufferSec': recordedBufferSec,
        'startSec': startSec,
        'endSec': endSec,
        'sourceFilePath': sourceFilePath,
      };

  factory RevivalClipModel.fromJson(Map<String, dynamic> json) =>
      RevivalClipModel(
        id: json['id'] as String,
        title: json['title'] as String,
        volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
        isNew: json['isNew'] as bool? ?? false,
        recordedBufferSec: json['recordedBufferSec'] as int? ?? 60,
        startSec: json['startSec'] as int? ?? 0,
        endSec: json['endSec'] as int? ?? 15,
        sourceFilePath: json['sourceFilePath'] as String?,
      );
}

class _ActivePlayback {
  final AudioPlayer player;
  final String buttonId;
  final int startMs;
  Timer? stopTimer;

  _ActivePlayback({
    required this.player,
    required this.buttonId,
    required this.startMs,
    this.stopTimer,
  });
}

class _ActiveDjTimedSession {
  final String sessionId;
  final String buttonId;
  final AudioPlayer player;
  Timer? stopTimer;

  _ActiveDjTimedSession({
    required this.sessionId,
    required this.buttonId,
    required this.player,
    this.stopTimer,
  });
}

abstract class MonetizationGateway {
  Future<bool> showRewardedAdForExtraButtons();
  Future<bool> purchaseFullTabCapacity();
  Future<bool> showRewardedAdForNewTab();
  Future<bool> purchaseFullNewTab();
}

class MockMonetizationGateway implements MonetizationGateway {
  @override
  Future<bool> showRewardedAdForExtraButtons() async => true;

  @override
  Future<bool> purchaseFullTabCapacity() async => true;

  @override
  Future<bool> showRewardedAdForNewTab() async => true;

  @override
  Future<bool> purchaseFullNewTab() async => true;
}

class MuseumController extends ChangeNotifier {
  static const int maxButtonsPerTab = 20;
  static const int defaultOwnedPerTab = 4;
  static const int maxConcurrentPlayers = 5;
  static const int maxDjTimedOverlays = 8;
  static const int maxTurntableTracks = 3;
  static const int maxRecordingBufferSec = 60;
  static const int maxClipDurationSec = 15;
  static const String _storageKey = 'dopagaki_museum_state_v9';

  final MonetizationGateway monetization;
  final Random _rng = Random();

  MuseumController({MonetizationGateway? monetization})
      : monetization = monetization ?? MockMonetizationGateway();

  final List<_ActivePlayback> _activePlaybacks = [];

  // DJ鍵盤ポインター＆プレイヤー一元管理（ホールド再生＋指定時間重ね再生）
  final Map<String, AudioPlayer> _djKeyPlayers = {};
  final Map<String, AudioPlayer> _djPreloadedPlayers = {};
  final Set<String> _djPreloadingIds = {};
  final Map<String, Timer> _djKeyEndTimers = {};
  final Map<int, String> _djPointerToButtonId = {};
  final Set<String> _pressedDjButtonIds = {};
  final List<_ActiveDjTimedSession> _djTimedSessions = [];

  // ライブ試聴プレイヤー
  final AudioPlayer _previewPlayer = AudioPlayer();
  Timer? _previewStopTimer;

  final List<PickedAudioCandidate> audioLibrary = [];

  List<LabelModel> standardLabels = [
    LabelModel(
      id: 'lbl_std_1',
      name: 'メイン展示',
      isDjTab: false,
      ownedCapacity: defaultOwnedPerTab,
    ),
  ];
  String activeStandardLabelId = 'lbl_std_1';

  List<LabelModel> djLabels = [
    LabelModel(
      id: 'lbl_dj_1',
      name: 'DJフロア1',
      isDjTab: true,
      ownedCapacity: defaultOwnedPerTab,
    ),
  ];
  String activeDjLabelId = 'lbl_dj_1';

  PlayMode currentMode = PlayMode.single;
  int autoIntervalSec = 30;
  bool isFullScreen = false;

  // 1ターンテーブル状態（最大3曲の音楽ファイルを直接登録＆事前読み込み）
  final List<DjTrackSlot?> turntableTracks =
      List<DjTrackSlot?>.filled(maxTurntableTracks, null);
  final List<AudioPlayer> _turntableSlotPlayers =
      List<AudioPlayer>.generate(maxTurntableTracks, (_) => AudioPlayer());
  final List<bool> _turntableSlotPreloaded =
      List<bool>.filled(maxTurntableTracks, false);
  final List<StreamSubscription<Duration>> _turntablePosSubs = [];

  int activeTurntableSlot = 0;
  bool turntablePlaying = false;
  double turntableProgress = 0.0;
  int turntableStartMs = 0;
  int? turntableEndMs;
  double turntableSensitivity = 1.0;
  bool turntableScratchEnabled = true;
  bool turntableScratchBarOnRight = true;

  double? _lastTurntableAngle;
  DateTime? _lastTurntableMoveAt;
  DateTime? _lastTurntableSeekAt;
  Offset? _turntableDownPos;
  DateTime? _turntableDownAt;
  bool _turntableDragged = false;
  bool _isScratching = false;

  // リバイバル録音（他モード共通：最大60秒リング更新）＆切り抜き展示（最大15秒）
  bool isRecordingBuffer = false;
  int recordedBufferSec = 0;
  Timer? _recordingTimer;
  String? recordingSourceFilePath;

  final List<RevivalClipModel> revivalClips = [];
  String? playingRevivalClipId;
  Timer? _revivalTimer;

  Timer? _autoTimer;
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

  List<SoundButtonModel> get allAvailableButtons => [
        for (final l in [...standardLabels, ...djLabels]) ...l.buttons,
      ];

  DjTrackSlot? get activeTurntableTrack =>
      turntableTracks[activeTurntableSlot.clamp(0, maxTurntableTracks - 1)];

  AudioPlayer get _activeTurntablePlayer =>
      _turntableSlotPlayers[activeTurntableSlot.clamp(0, maxTurntableTracks - 1)];

  bool get isTurntableScratching => _isScratching;

  List<String> get activeButtonIds {
    final ids = <String>{
      ..._activePlaybacks.map((p) => p.buttonId),
      ..._pressedDjButtonIds,
      ..._djTimedSessions.map((s) => s.buttonId),
    };
    return ids.toList();
  }

  Future<void> init() async {
    _bindTurntablePositionListeners();
    await _loadFromStorage();
    await _preloadAllTurntableSlots();
    notifyListeners();
  }

  void _bindTurntablePositionListeners() {
    for (final sub in _turntablePosSubs) {
      sub.cancel();
    }
    _turntablePosSubs.clear();

    for (int i = 0; i < maxTurntableTracks; i++) {
      final player = _turntableSlotPlayers[i];
      final sub = player.positionStream.listen((pos) {
        if (i != activeTurntableSlot) return;
        final track = turntableTracks[i];
        if (track == null) return;
        final totalMs =
            track.durationMs ?? player.duration?.inMilliseconds ?? 0;
        if (totalMs <= 0) return;

        final posMs = pos.inMilliseconds;
        final endBound = turntableEndMs;
        if (endBound != null &&
            endBound > turntableStartMs &&
            posMs >= endBound &&
            player.playing &&
            !_isScratching) {
          unawaited(pauseTurntable());
          return;
        }

        if (!_isScratching) {
          final nextProg = (posMs / totalMs).clamp(0.0, 1.0).toDouble();
          if ((nextProg - turntableProgress).abs() >= 0.002) {
            turntableProgress = nextProg;
            notifyListeners();
          }
        }
      });
      _turntablePosSubs.add(sub);
    }
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;

      final loadedLib = ((data['audioLibrary'] as List?) ?? [])
          .map(
            (e) => PickedAudioCandidate.fromJson(Map<String, dynamic>.from(e)),
          )
          .where((c) => c.filePath.isNotEmpty)
          .toList();
      audioLibrary
        ..clear()
        ..addAll(loadedLib);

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

      final loadedTracks = (data['turntableTracks'] as List?) ?? [];
      for (int i = 0; i < maxTurntableTracks; i++) {
        if (i < loadedTracks.length && loadedTracks[i] != null) {
          final parsed = DjTrackSlot.fromJson(
            Map<String, dynamic>.from(loadedTracks[i]),
          );
          turntableTracks[i] =
              parsed.filePath.isNotEmpty ? parsed : null;
        } else {
          turntableTracks[i] = null;
        }
      }

      activeTurntableSlot = (data['activeTurntableSlot'] as int? ?? 0)
          .clamp(0, maxTurntableTracks - 1)
          .toInt();
      turntableStartMs = max(0, data['turntableStartMs'] as int? ?? 0);
      turntableEndMs = data['turntableEndMs'] as int?;
      turntableSensitivity =
          ((data['turntableSensitivity'] as num?)?.toDouble() ?? 1.0)
              .clamp(0.5, 3.0)
              .toDouble();
      turntableScratchEnabled =
          data['turntableScratchEnabled'] as bool? ?? true;
      turntableScratchBarOnRight =
          data['turntableScratchBarOnRight'] as bool? ?? true;
    } catch (_) {}
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'audioLibrary': audioLibrary.map((c) => c.toJson()).toList(),
        'standardLabels': standardLabels.map((l) => l.toJson()).toList(),
        'activeStandardLabelId': activeStandardLabelId,
        'djLabels': djLabels.map((l) => l.toJson()).toList(),
        'activeDjLabelId': activeDjLabelId,
        'revivalClips': revivalClips.map((c) => c.toJson()).toList(),
        'turntableTracks':
            turntableTracks.map((t) => t?.toJson()).toList(),
        'activeTurntableSlot': activeTurntableSlot,
        'turntableStartMs': turntableStartMs,
        'turntableEndMs': turntableEndMs,
        'turntableSensitivity': turntableSensitivity,
        'turntableScratchEnabled': turntableScratchEnabled,
        'turntableScratchBarOnRight': turntableScratchBarOnRight,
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
      preloadCurrentDjTabButtons();
    } else {
      activeStandardLabelId = labelId;
      if (currentMode == PlayMode.autoTimer) {
        _restartAutoTimer();
      }
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> addLabelWithOption({
    required String name,
    required bool fullCapacityPurchase,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final ok = fullCapacityPurchase
        ? await monetization.purchaseFullNewTab()
        : await monetization.showRewardedAdForNewTab();
    if (!ok) return;

    final id = 'lbl_${DateTime.now().millisecondsSinceEpoch}';
    final capacity = fullCapacityPurchase ? maxButtonsPerTab : defaultOwnedPerTab;

    if (currentMode == PlayMode.dj) {
      djLabels.add(
        LabelModel(
          id: id,
          name: trimmed,
          isDjTab: true,
          ownedCapacity: capacity,
        ),
      );
      activeDjLabelId = id;
    } else {
      standardLabels.add(
        LabelModel(
          id: id,
          name: trimmed,
          isDjTab: false,
          ownedCapacity: capacity,
        ),
      );
      activeStandardLabelId = id;
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> grantExtraButtonsForCurrentTab({
    required bool fullPurchase,
  }) async {
    final lbl = currentLabel;
    final ok = fullPurchase
        ? await monetization.purchaseFullTabCapacity()
        : await monetization.showRewardedAdForExtraButtons();
    if (!ok) return;

    if (fullPurchase) {
      lbl.ownedCapacity = maxButtonsPerTab;
    } else {
      lbl.ownedCapacity = min(maxButtonsPerTab, lbl.ownedCapacity + 2).toInt();
    }
    await _saveToStorage();
    notifyListeners();
  }

  void setGridColumns(int columns) {
    currentLabel.gridColumns = columns.clamp(2, 4).toInt();
    _saveToStorage();
    notifyListeners();
  }

  Future<(PickedAudioCandidate?, String?)> pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return (null, null);

    final file = result.files.first;
    final path = file.path;
    if (path == null) return (null, 'ファイルパスを取得できませんでした');

    int? durationMs;
    final probe = AudioPlayer();
    try {
      final dur = await probe.setFilePath(path);
      durationMs = dur?.inMilliseconds;
    } catch (_) {
    } finally {
      await probe.dispose();
    }

    final cleanName = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');
    final candidate = PickedAudioCandidate(
      title: cleanName.isEmpty ? '無題の音源' : cleanName,
      filePath: path,
      durationMs: durationMs,
    );

    if (!audioLibrary.any((c) => c.filePath == candidate.filePath)) {
      audioLibrary.add(candidate);
    }

    return (candidate, null);
  }

  Future<bool> placeButtonInCurrentLabel({
    required PickedAudioCandidate candidate,
    required String title,
    required bool dopagakiRandom,
    required int rangeStartMs,
    int? rangeEndMs,
    required double volume,
    DjButtonPlayType djPlayType = DjButtonPlayType.hold,
    int djTouchDurationMs = 1500,
  }) async {
    final lbl = currentLabel;
    if (lbl.remainingButtons <= 0 || lbl.buttons.length >= maxButtonsPerTab) {
      return false;
    }

    final isDj = lbl.isDjTab;
    final safeStart = max(0, rangeStartMs);
    final safeEnd = (isDj || dopagakiRandom) && rangeEndMs != null
        ? max(safeStart + 200, rangeEndMs)
        : null;

    final trimmed = title.trim();
    final button = SoundButtonModel(
      id: 'btn_${DateTime.now().microsecondsSinceEpoch}',
      labelId: lbl.id,
      title: trimmed.isEmpty ? candidate.title : trimmed,
      filePath: candidate.filePath,
      durationMs: candidate.durationMs,
      dopagakiRandom: isDj ? false : dopagakiRandom,
      rangeStartMs: safeStart,
      rangeEndMs: safeEnd,
      volume: volume.clamp(0.0, 1.0),
      djPlayType: isDj ? djPlayType : DjButtonPlayType.hold,
      djTouchDurationMs: max(100, djTouchDurationMs),
    );

    lbl.buttons.add(button);
    if (isDj) unawaited(preloadDjKey(button));
    await _saveToStorage();
    notifyListeners();
    return true;
  }

  Future<void> moveOrSwapButton(int fromIndex, int toIndex) async {
    if (currentMode == PlayMode.dj) return;
    final btns = currentLabel.buttons;
    if (fromIndex < 0 || fromIndex >= btns.length) return;
    if (toIndex < 0 || toIndex >= btns.length || fromIndex == toIndex) return;

    await _pulseFeedback();
    final temp = btns[fromIndex];
    btns[fromIndex] = btns[toIndex];
    btns[toIndex] = temp;

    await _saveToStorage();
    notifyListeners();
  }

  void updateButtonSettings(
    String buttonId, {
    required String title,
    required bool dopagakiRandom,
    required int rangeStartMs,
    int? rangeEndMs,
    required double volume,
    DjButtonPlayType? djPlayType,
    int? djTouchDurationMs,
  }) {
    for (final lbl in [...standardLabels, ...djLabels]) {
      for (final btn in lbl.buttons) {
        if (btn.id == buttonId) {
          final trimmed = title.trim();
          if (trimmed.isNotEmpty) btn.title = trimmed;
          final safeStart = max(0, rangeStartMs);
          final allowEnd = lbl.isDjTab || dopagakiRandom;
          btn.dopagakiRandom = lbl.isDjTab ? false : dopagakiRandom;
          btn.rangeStartMs = safeStart;
          btn.rangeEndMs = allowEnd && rangeEndMs != null
              ? max(safeStart + 200, rangeEndMs)
              : null;
          btn.volume = volume.clamp(0.0, 1.0);
          if (lbl.isDjTab) {
            if (djPlayType != null) {
              btn.djPlayType = djPlayType;
            }
            if (djTouchDurationMs != null) {
              btn.djTouchDurationMs = max(100, djTouchDurationMs);
            }
          }
          break;
        }
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  Future<void> deleteButton(String buttonId) async {
    await _stopPlaybackByButtonId(buttonId);
    await releaseDjKey(buttonId);
    await _stopDjTimedSessionsByButtonId(buttonId);
    await _disposePreloadedDjPlayers(onlyButtonId: buttonId);
    for (final lbl in [...standardLabels, ...djLabels]) {
      lbl.buttons.removeWhere((b) => b.id == buttonId);
    }
    await _saveToStorage();
    notifyListeners();
  }

  // =========================================================================
  // 1ターンテーブル管理（最大3曲登録・順逆再生・範囲制限・タップ停止）
  // =========================================================================

  Future<void> _preloadAllTurntableSlots() async {
    for (int i = 0; i < maxTurntableTracks; i++) {
      final track = turntableTracks[i];
      if (track != null && track.filePath.isNotEmpty) {
        await _preloadTurntableSlot(i, track);
      }
    }
  }

  Future<void> _preloadTurntableSlot(int slotIndex, DjTrackSlot track) async {
    if (slotIndex < 0 || slotIndex >= maxTurntableTracks) return;
    final player = _turntableSlotPlayers[slotIndex];
    try {
      await player.pause();
      await player.setFilePath(track.filePath);
      await player.setVolume(track.volume.clamp(0.0, 1.0));
      await player.setLoopMode(LoopMode.off);
      await player.setSpeed(1.0);
      await player.seek(Duration.zero);
      _turntableSlotPreloaded[slotIndex] = true;
    } catch (_) {
      _turntableSlotPreloaded[slotIndex] = false;
    }
  }

  Future<bool> pickAndRegisterTurntableTrack(int slotIndex) async {
    if (slotIndex < 0 || slotIndex >= maxTurntableTracks) return false;
    final (candidate, _) = await pickAudioFile();
    if (candidate == null) return false;

    final track = DjTrackSlot(
      title: candidate.title,
      filePath: candidate.filePath,
      durationMs: candidate.durationMs,
      volume: 1.0,
    );
    await registerTurntableTrack(slotIndex, track);
    return true;
  }

  Future<void> registerTurntableTrack(
    int slotIndex,
    DjTrackSlot track, {
    bool selectAfterRegister = true,
  }) async {
    if (slotIndex < 0 || slotIndex >= maxTurntableTracks) return;
    await _pulseFeedback();

    if (slotIndex == activeTurntableSlot && turntablePlaying) {
      await pauseTurntable();
    }

    turntableTracks[slotIndex] = track;
    await _preloadTurntableSlot(slotIndex, track);

    if (selectAfterRegister) {
      activeTurntableSlot = slotIndex;
      turntableStartMs = 0;
      turntableEndMs = track.durationMs;
      turntableProgress = 0.0;
      turntablePlaying = false;
      _isScratching = false;
      recordingSourceFilePath = track.filePath;
    }

    await _saveToStorage();
    notifyListeners();
  }

  Future<void> clearTurntableSlot(int slotIndex) async {
    if (slotIndex < 0 || slotIndex >= maxTurntableTracks) return;
    final player = _turntableSlotPlayers[slotIndex];
    try {
      await player.stop();
      await player.setSpeed(1.0);
    } catch (_) {}
    turntableTracks[slotIndex] = null;
    _turntableSlotPreloaded[slotIndex] = false;

    if (slotIndex == activeTurntableSlot) {
      turntablePlaying = false;
      turntableProgress = 0.0;
      turntableStartMs = 0;
      turntableEndMs = null;
      _isScratching = false;
    }

    await _saveToStorage();
    notifyListeners();
  }

  Future<void> selectTurntableSlot(int slotIndex) async {
    if (slotIndex < 0 || slotIndex >= maxTurntableTracks) return;
    if (slotIndex == activeTurntableSlot) return;

    await _pulseFeedback();
    final wasPlaying = turntablePlaying;
    await pauseTurntable();

    activeTurntableSlot = slotIndex;
    turntableStartMs = 0;
    turntableEndMs = turntableTracks[slotIndex]?.durationMs;
    turntableProgress = 0.0;
    _isScratching = false;

    final track = activeTurntableTrack;
    if (track != null) {
      recordingSourceFilePath = track.filePath;
      final player = _activeTurntablePlayer;
      if (!_turntableSlotPreloaded[slotIndex] || player.audioSource == null) {
        await _preloadTurntableSlot(slotIndex, track);
      } else {
        try {
          await player.setSpeed(1.0);
          await player.seek(Duration(milliseconds: turntableStartMs));
        } catch (_) {}
      }

      if (wasPlaying) {
        await resumeTurntable();
      }
    }

    await _saveToStorage();
    notifyListeners();
  }

  Future<void> resumeTurntable() async {
    final track = activeTurntableTrack;
    if (track == null) return;
    await stopPreviewPlayback();
    recordingSourceFilePath = track.filePath;

    final player = _activeTurntablePlayer;
    if (!_turntableSlotPreloaded[activeTurntableSlot] ||
        player.audioSource == null) {
      await _preloadTurntableSlot(activeTurntableSlot, track);
    }

    final totalMs =
        track.durationMs ?? player.duration?.inMilliseconds ?? 60000;
    final startBound = turntableStartMs.clamp(0, max(0, totalMs - 100));
    final endBound = (turntableEndMs ?? totalMs)
        .clamp(startBound + 100, max(startBound + 100, totalMs));
    final seekMs = (totalMs * turntableProgress)
        .round()
        .clamp(startBound, endBound)
        .toInt();

    try {
      await player.setVolume(track.volume.clamp(0.0, 1.0));
      await player.setSpeed(1.0);
      await player.seek(Duration(milliseconds: seekMs));
      unawaited(player.play());
      turntablePlaying = true;
    } catch (_) {
      turntablePlaying = false;
    }
    notifyListeners();
  }

  Future<void> pauseTurntable() async {
    _lastTurntableAngle = null;
    _lastTurntableMoveAt = null;
    _isScratching = false;
    try {
      final player = _activeTurntablePlayer;
      await player.setSpeed(1.0);
      await player.pause();
    } catch (_) {}
    turntablePlaying = false;
    notifyListeners();
  }

  void onTurntablePointerDown(Offset localPos, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    _lastTurntableAngle =
        atan2(localPos.dy - center.dy, localPos.dx - center.dx);
    _lastTurntableMoveAt = DateTime.now();
    _turntableDownPos = localPos;
    _turntableDownAt = DateTime.now();
    _turntableDragged = false;
  }

  Future<void> onTurntablePointerMove(Offset localPos, Size size) async {
    final track = activeTurntableTrack;
    if (track == null) return;
    recordingSourceFilePath = track.filePath;

    if (_turntableDownPos != null &&
        (localPos - _turntableDownPos!).distance > 8.0) {
      _turntableDragged = true;
      _isScratching = true;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final angle = atan2(localPos.dy - center.dy, localPos.dx - center.dx);
    final now = DateTime.now();

    final prevAngle = _lastTurntableAngle;
    final prevTime = _lastTurntableMoveAt;
    _lastTurntableAngle = angle;
    _lastTurntableMoveAt = now;
    if (prevAngle == null || prevTime == null) return;

    // 画面座標系（Y下向き）では角度増加が時計回り（順再生）、減少が反時計回り（逆再生）
    double deltaAngle = angle - prevAngle;
    if (deltaAngle > pi) deltaAngle -= 2 * pi;
    if (deltaAngle < -pi) deltaAngle += 2 * pi;

    final isClockwise = deltaAngle >= 0;
    final dtSec = max(0.004, now.difference(prevTime).inMilliseconds / 1000.0);
    final angularVelocity = deltaAngle.abs() / dtSec;
    final normalizedVel = (angularVelocity / 14.0).clamp(0.0, 1.0);
    final targetSpeed = (0.30 + pow(normalizedVel, 0.85) * 2.30)
        .clamp(0.30, 2.60)
        .toDouble();

    final player = _activeTurntablePlayer;
    final totalMs =
        track.durationMs ?? player.duration?.inMilliseconds ?? 60000;
    if (totalMs <= 0) return;

    final minProg = (turntableStartMs / totalMs).clamp(0.0, 1.0);
    final maxProg = turntableEndMs != null
        ? (turntableEndMs! / totalMs).clamp(minProg, 1.0)
        : 1.0;

    final nextProg =
        (turntableProgress + (deltaAngle / (2 * pi)) * turntableSensitivity)
            .clamp(minProg, maxProg)
            .toDouble();
    turntableProgress = nextProg;

    final seekMs =
        (totalMs * nextProg).round().clamp(0, max(0, totalMs - 80)).toInt();

    try {
      if (!_turntableSlotPreloaded[activeTurntableSlot] ||
          player.audioSource == null) {
        await _preloadTurntableSlot(activeTurntableSlot, track);
      }

      unawaited(player.setVolume(track.volume.clamp(0.0, 1.0)));

      if (isClockwise) {
        // 時計回り：スライド速さに応じた順再生
        unawaited(player.setSpeed(targetSpeed));
        final elapsedSeekMs = _lastTurntableSeekAt == null
            ? 999
            : now.difference(_lastTurntableSeekAt!).inMilliseconds;
        if (elapsedSeekMs >= 55) {
          _lastTurntableSeekAt = now;
          unawaited(player.seek(Duration(milliseconds: seekMs)));
        }
        if (!player.playing) {
          unawaited(player.play());
        }
        turntablePlaying = true;
      } else {
        // 反時計回り：スライド速さに応じた逆再生（逆方向シーク＋短尺再生）
        final reverseStepMs = max(
          15,
          (deltaAngle.abs() * 140 * turntableSensitivity * targetSpeed).round(),
        );
        final reverseSeekMs =
            (seekMs - reverseStepMs).clamp(turntableStartMs, seekMs).toInt();
        turntableProgress =
            (reverseSeekMs / totalMs).clamp(minProg, maxProg).toDouble();
        unawaited(player.setSpeed(targetSpeed));
        unawaited(player.seek(Duration(milliseconds: reverseSeekMs)));
        if (!player.playing) {
          unawaited(player.play());
        }
        turntablePlaying = true;
      }
    } catch (_) {}

    notifyListeners();
  }

  Future<void> onTurntablePointerUp([Offset? localPos]) async {
    final elapsedMs = _turntableDownAt != null
        ? DateTime.now().difference(_turntableDownAt!).inMilliseconds
        : 9999;
    final movedDist = (localPos != null && _turntableDownPos != null)
        ? (localPos - _turntableDownPos!).distance
        : (_turntableDragged ? 999.0 : 0.0);
    final isTap = !_turntableDragged && movedDist <= 8.0 && elapsedMs <= 280;

    _lastTurntableAngle = null;
    _lastTurntableMoveAt = null;
    _turntableDownPos = null;
    _turntableDownAt = null;
    _turntableDragged = false;
    _isScratching = false;

    final track = activeTurntableTrack;
    if (track == null) {
      notifyListeners();
      return;
    }

    final player = _activeTurntablePlayer;
    try {
      if (isTap && turntablePlaying) {
        await player.setSpeed(1.0);
        await player.pause();
        turntablePlaying = false;
      } else {
        await player.setSpeed(1.0);
        if (!player.playing) {
          unawaited(player.play());
        }
        turntablePlaying = true;
      }
    } catch (_) {}

    notifyListeners();
  }

  Future<void> updateTurntableConfig({
    required int startMs,
    int? endMs,
    required double sensitivity,
    double? volume,
    bool? scratchEnabled,
    bool? scratchBarOnRight,
  }) async {
    final clampedSens = sensitivity.clamp(0.5, 3.0).toDouble();
    final track = activeTurntableTrack;
    final totalMs = track?.durationMs ?? 60000;
    final safeStart = startMs.clamp(0, max(0, totalMs - 500)).toInt();
    final safeEnd = endMs != null
        ? endMs.clamp(safeStart + 500, max(safeStart + 500, totalMs)).toInt()
        : null;

    turntableStartMs = safeStart;
    turntableEndMs = safeEnd;
    turntableSensitivity = clampedSens;
    if (scratchEnabled != null) {
      turntableScratchEnabled = scratchEnabled;
    }
    if (scratchBarOnRight != null) {
      turntableScratchBarOnRight = scratchBarOnRight;
    }
    turntableProgress =
        totalMs > 0 ? (safeStart / totalMs).clamp(0.0, 1.0).toDouble() : 0.0;

    if (track != null && volume != null) {
      track.volume = volume.clamp(0.0, 1.0).toDouble();
      try {
        await _activeTurntablePlayer.setVolume(track.volume);
      } catch (_) {}
    }

    await _saveToStorage();
    notifyListeners();
  }

  // =========================================================================
  // モード切替・試聴・通常ボタン再生
  // =========================================================================

  Future<bool> setPlayMode(PlayMode mode) async {
    if (currentMode == mode) return false;

    bool shouldOpenClipping = false;
    if (isRecordingBuffer) {
      stopBufferRecording();
      shouldOpenClipping = true;
    }

    await stopAllPlayback();
    currentMode = mode;
    _stopAutoTimer();

    if (mode == PlayMode.autoTimer) {
      _restartAutoTimer();
    } else if (mode == PlayMode.dj) {
      preloadCurrentDjTabButtons();
      unawaited(_preloadAllTurntableSlots());
    }

    notifyListeners();
    return shouldOpenClipping;
  }

  void setAutoIntervalSec(int sec) {
    autoIntervalSec = sec.clamp(3, 300).toInt();
    if (currentMode == PlayMode.autoTimer) {
      _restartAutoTimer();
    }
    notifyListeners();
  }

  void _emitGlitch(String buttonId) {
    lastGlitchedButtonId = buttonId;
    glitchNonce++;
  }

  Future<void> previewAudio({
    required String? filePath,
    required int seekMs,
    required double volume,
    int durationMs = 2500,
  }) async {
    if (filePath == null || filePath.isEmpty) return;
    await stopAllPlayback();
    await stopPreviewPlayback();

    final safeSeek = max(0, seekMs).toInt();
    final safeVol = volume.clamp(0.0, 1.0).toDouble();

    try {
      await _previewPlayer.setFilePath(filePath);
      await _previewPlayer.setVolume(safeVol);
      await _previewPlayer.setSpeed(1.0);
      await _previewPlayer.seek(Duration(milliseconds: safeSeek));
      unawaited(_previewPlayer.play());

      _previewStopTimer = Timer(
        Duration(milliseconds: max(400, durationMs)),
        () {
          stopPreviewPlayback();
        },
      );
    } catch (_) {}
  }

  Future<void> stopPreviewPlayback() async {
    _previewStopTimer?.cancel();
    _previewStopTimer = null;
    try {
      await _previewPlayer.stop();
    } catch (_) {}
  }

  Future<void> onButtonTapped(SoundButtonModel button) async {
    await stopPreviewPlayback();
    await _pulseFeedback();
    recordingSourceFilePath = button.filePath;

    switch (currentMode) {
      case PlayMode.single:
        await _stopAllPlaybacks();
        await _playConfiguredButton(button);
        _emitGlitch(button.id);
        break;

      case PlayMode.multi:
        final existing =
            _activePlaybacks.where((p) => p.buttonId == button.id).toList();
        if (existing.isNotEmpty) {
          await _stopPlaybacks(existing);
        } else {
          await _playConfiguredButton(button);
          _emitGlitch(button.id);
        }
        break;

      case PlayMode.autoTimer:
        await _stopAllPlaybacks();
        await _playConfiguredButton(button);
        _emitGlitch(button.id);
        _restartAutoTimer();
        break;

      case PlayMode.dj:
        await pressDjKey(button);
        break;

      case PlayMode.revival:
        await _stopAllPlaybacks();
        await _playConfiguredButton(button);
        _emitGlitch(button.id);
        break;
    }

    notifyListeners();
  }

  // =========================================================================
  // DJボタン再生（押している間再生 / 指定時間重ね再生）
  // =========================================================================

  Future<void> handleDjPointerMove(int pointerId, String? targetButtonId) async {
    final prevId = _djPointerToButtonId[pointerId];
    if (prevId == targetButtonId) return;

    if (prevId != null) {
      _djPointerToButtonId.remove(pointerId);
      final prevBtn = findButtonById(prevId);
      if (prevBtn != null &&
          prevBtn.djPlayType == DjButtonPlayType.hold &&
          !_djPointerToButtonId.values.contains(prevId)) {
        await releaseDjKey(prevId);
      }
    }

    if (targetButtonId != null) {
      _djPointerToButtonId[pointerId] = targetButtonId;
      final btn = findButtonById(targetButtonId);
      if (btn != null) {
        await pressDjKey(btn);
      }
    }
  }

  Future<void> handleDjPointerEnd(int pointerId) async {
    final prevId = _djPointerToButtonId.remove(pointerId);
    if (prevId != null) {
      final prevBtn = findButtonById(prevId);
      if (prevBtn != null &&
          prevBtn.djPlayType == DjButtonPlayType.hold &&
          !_djPointerToButtonId.values.contains(prevId)) {
        await releaseDjKey(prevId);
      }
    }
    if (_djPointerToButtonId.isEmpty && _pressedDjButtonIds.isNotEmpty) {
      await _releaseAllHoldDjKeys();
    }
  }

  Future<void> preloadDjKey(SoundButtonModel button) async {
    if (_djPreloadedPlayers.containsKey(button.id) ||
        _djPreloadingIds.contains(button.id)) {
      return;
    }
    _djPreloadingIds.add(button.id);
    final player = AudioPlayer();
    try {
      await player.setFilePath(button.filePath);
      await player.setVolume(button.volume.clamp(0.0, 1.0));
      await player.setLoopMode(LoopMode.off);
      await player.seek(Duration(milliseconds: max(0, button.rangeStartMs)));
      _djPreloadedPlayers[button.id] = player;
    } catch (_) {
      await player.dispose();
    } finally {
      _djPreloadingIds.remove(button.id);
    }
  }

  void preloadCurrentDjTabButtons() {
    if (currentMode != PlayMode.dj) return;
    for (final btn in currentLabel.buttons) {
      unawaited(preloadDjKey(btn));
    }
  }

  Future<void> _disposePreloadedDjPlayers({String? onlyButtonId}) async {
    if (onlyButtonId != null) {
      final p = _djPreloadedPlayers.remove(onlyButtonId);
      if (p != null) {
        try {
          await p.stop();
        } catch (_) {}
        await p.dispose();
      }
      return;
    }
    final list = _djPreloadedPlayers.values.toList();
    _djPreloadedPlayers.clear();
    for (final p in list) {
      try {
        await p.stop();
      } catch (_) {}
      await p.dispose();
    }
  }

  Future<void> pressDjKey(SoundButtonModel button) async {
    if (button.djPlayType == DjButtonPlayType.timed) {
      await _triggerDjTimedOverlay(button);
      return;
    }

    if (_pressedDjButtonIds.contains(button.id)) return;
    unawaited(stopPreviewPlayback());
    recordingSourceFilePath = button.filePath;

    while (_pressedDjButtonIds.length >= maxConcurrentPlayers) {
      final oldestId = _pressedDjButtonIds.first;
      await releaseDjKey(oldestId);
    }

    _pressedDjButtonIds.add(button.id);
    unawaited(_pulseFeedback());
    _emitGlitch(button.id);
    notifyListeners();

    final startMs = max(0, button.rangeStartMs);
    final endMs = button.rangeEndMs;
    final vol = button.volume.clamp(0.0, 1.0).toDouble();

    final preloaded = _djPreloadedPlayers.remove(button.id);
    if (preloaded != null) {
      _djKeyPlayers[button.id] = preloaded;
      try {
        await preloaded.setVolume(vol);
        await preloaded.setLoopMode(LoopMode.off);
        await preloaded.seek(Duration(milliseconds: startMs));
        unawaited(preloaded.play());
      } catch (_) {
        _djKeyPlayers.remove(button.id);
        _pressedDjButtonIds.remove(button.id);
        await preloaded.dispose();
        notifyListeners();
        return;
      }
    } else {
      final player = AudioPlayer();
      _djKeyPlayers[button.id] = player;
      try {
        await player.setFilePath(button.filePath);
        await player.setVolume(vol);
        await player.setLoopMode(LoopMode.off);
        await player.seek(Duration(milliseconds: startMs));
        unawaited(player.play());
      } catch (_) {
        _djKeyPlayers.remove(button.id);
        _pressedDjButtonIds.remove(button.id);
        await player.dispose();
        notifyListeners();
        return;
      }
    }

    if (endMs != null && endMs > startMs) {
      _djKeyEndTimers[button.id]?.cancel();
      _djKeyEndTimers[button.id] = Timer(
        Duration(milliseconds: endMs - startMs),
        () {
          releaseDjKey(button.id);
        },
      );
    }

    unawaited(preloadDjKey(button));
  }

  Future<void> _triggerDjTimedOverlay(SoundButtonModel button) async {
    unawaited(stopPreviewPlayback());
    recordingSourceFilePath = button.filePath;
    unawaited(_pulseFeedback());
    _emitGlitch(button.id);

    while (_djTimedSessions.length >= maxDjTimedOverlays) {
      final oldest = _djTimedSessions.removeAt(0);
      oldest.stopTimer?.cancel();
      try {
        await oldest.player.stop();
      } catch (_) {}
      await oldest.player.dispose();
    }

    final startMs = max(0, button.rangeStartMs);
    final configuredDurationMs = max(100, button.djTouchDurationMs);
    int playDurationMs = configuredDurationMs;
    if (button.rangeEndMs != null && button.rangeEndMs! > startMs) {
      playDurationMs = min(playDurationMs, button.rangeEndMs! - startMs);
    }

    final vol = button.volume.clamp(0.0, 1.0).toDouble();
    final preloaded = _djPreloadedPlayers.remove(button.id);
    final player = preloaded ?? AudioPlayer();
    final sessionId =
        'dj_timed_${button.id}_${DateTime.now().microsecondsSinceEpoch}';

    final session = _ActiveDjTimedSession(
      sessionId: sessionId,
      buttonId: button.id,
      player: player,
    );

    try {
      if (preloaded == null) {
        await player.setFilePath(button.filePath);
      }
      await player.setVolume(vol);
      await player.setLoopMode(LoopMode.off);
      await player.setSpeed(1.0);
      await player.seek(Duration(milliseconds: startMs));

      _djTimedSessions.add(session);
      session.stopTimer = Timer(
        Duration(milliseconds: max(100, playDurationMs)),
        () {
          unawaited(_finishDjTimedSession(sessionId));
        },
      );

      notifyListeners();
      unawaited(player.play());
    } catch (_) {
      session.stopTimer?.cancel();
      _djTimedSessions.removeWhere((s) => s.sessionId == sessionId);
      await player.dispose();
      notifyListeners();
    }

    unawaited(preloadDjKey(button));
  }

  Future<void> _finishDjTimedSession(String sessionId) async {
    final idx = _djTimedSessions.indexWhere((s) => s.sessionId == sessionId);
    if (idx == -1) return;
    final session = _djTimedSessions.removeAt(idx);
    session.stopTimer?.cancel();
    notifyListeners();
    try {
      await session.player.stop();
    } catch (_) {}
    await session.player.dispose();
  }

  Future<void> _stopDjTimedSessionsByButtonId(String buttonId) async {
    final targets =
        _djTimedSessions.where((s) => s.buttonId == buttonId).toList();
    for (final s in targets) {
      await _finishDjTimedSession(s.sessionId);
    }
  }

  Future<void> _stopAllDjTimedSessions() async {
    final copy = List<_ActiveDjTimedSession>.from(_djTimedSessions);
    _djTimedSessions.clear();
    for (final s in copy) {
      s.stopTimer?.cancel();
      try {
        await s.player.stop();
      } catch (_) {}
      await s.player.dispose();
    }
  }

  Future<void> releaseDjKey(String buttonId) async {
    _pressedDjButtonIds.remove(buttonId);
    _djKeyEndTimers.remove(buttonId)?.cancel();
    final player = _djKeyPlayers.remove(buttonId);
    notifyListeners();
    if (player != null) {
      try {
        await player.stop();
      } catch (_) {}
      await player.dispose();
    }
  }

  Future<void> _releaseAllHoldDjKeys() async {
    _djPointerToButtonId.clear();
    final keys = <String>{
      ..._pressedDjButtonIds,
      ..._djKeyPlayers.keys,
    }.toList();
    for (final id in keys) {
      await releaseDjKey(id);
    }
  }

  Future<void> _releaseAllDjKeys() async {
    await _releaseAllHoldDjKeys();
    await _stopAllDjTimedSessions();
  }

  // =========================================================================
  // リバイバル録音・クリップ管理
  // =========================================================================

  void startBufferRecording() {
    if (currentMode == PlayMode.revival || isRecordingBuffer) return;
    isRecordingBuffer = true;
    recordedBufferSec = 0;
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      recordedBufferSec =
          min(maxRecordingBufferSec, recordedBufferSec + 1).toInt();
      notifyListeners();
    });
    notifyListeners();
  }

  void stopBufferRecording() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    isRecordingBuffer = false;
    notifyListeners();
  }

  bool toggleBufferRecording() {
    if (currentMode == PlayMode.revival) return isRecordingBuffer;
    if (!isRecordingBuffer) {
      startBufferRecording();
      return true;
    } else {
      stopBufferRecording();
      return false;
    }
  }

  Future<void> saveRevivalClipFromBuffer({
    required String title,
    required int startSec,
    required int endSec,
    required double volume,
  }) async {
    final maxSec = max(1, recordedBufferSec);
    final safeStart = startSec.clamp(0, max(0, maxSec - 1)).toInt();
    final clampedEnd = endSec
        .clamp(safeStart + 1, min(maxSec, safeStart + maxClipDurationSec))
        .toInt();

    final clip = RevivalClipModel(
      id: 'clip_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim().isEmpty
          ? 'リバイバル (${clampedEnd - safeStart}s)'
          : title.trim(),
      volume: volume.clamp(0.0, 1.0),
      isNew: true,
      recordedBufferSec: maxSec,
      startSec: safeStart,
      endSec: clampedEnd,
      sourceFilePath: recordingSourceFilePath ??
          (allAvailableButtons.isNotEmpty
              ? allAvailableButtons.first.filePath
              : null),
    );

    revivalClips.insert(0, clip);
    await _saveToStorage();
    notifyListeners();
  }

  void clearRecordedBuffer() {
    recordedBufferSec = 0;
    notifyListeners();
  }

  Future<void> playRevivalClip(RevivalClipModel clip) async {
    await stopAllPlayback();
    await stopPreviewPlayback();
    await _pulseFeedback();

    if (clip.isNew) {
      clip.isNew = false;
      await _saveToStorage();
    }

    playingRevivalClipId = clip.id;

    if (clip.sourceFilePath != null) {
      final player = AudioPlayer();
      final playback = _ActivePlayback(
        player: player,
        buttonId: clip.id,
        startMs: clip.startSec * 1000,
      );
      try {
        await player.setFilePath(clip.sourceFilePath!);
        await player.setVolume(clip.volume.clamp(0.0, 1.0));
        await player.seek(Duration(seconds: clip.startSec));
        _activePlaybacks.add(playback);
        unawaited(player.play());
      } catch (_) {
        await player.dispose();
      }
    }

    _revivalTimer?.cancel();
    _revivalTimer = Timer(
      Duration(seconds: clip.durationSec),
      () async {
        playingRevivalClipId = null;
        await _stopAllPlaybacks();
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void updateRevivalClip(
    String clipId, {
    required String title,
    required double volume,
  }) {
    for (final c in revivalClips) {
      if (c.id == clipId) {
        final trimmed = title.trim();
        if (trimmed.isNotEmpty) c.title = trimmed;
        c.volume = volume.clamp(0.0, 1.0);
        break;
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  Future<void> deleteRevivalClip(String clipId) async {
    if (playingRevivalClipId == clipId) {
      playingRevivalClipId = null;
      _revivalTimer?.cancel();
      await _stopAllPlaybacks();
    }
    revivalClips.removeWhere((c) => c.id == clipId);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> stopAllPlayback() async {
    _stopAutoTimer();
    _revivalTimer?.cancel();
    playingRevivalClipId = null;
    await _releaseAllDjKeys();
    await _stopAllPlaybacks();
    turntablePlaying = false;
    _isScratching = false;
    _lastTurntableAngle = null;
    _lastTurntableMoveAt = null;
    for (final player in _turntableSlotPlayers) {
      try {
        await player.setSpeed(1.0);
        await player.pause();
      } catch (_) {}
    }
    notifyListeners();
  }

  void _restartAutoTimer() {
    _stopAutoTimer();
    _autoTimer = Timer.periodic(Duration(seconds: autoIntervalSec), (_) async {
      final pool = currentLabel.buttons;
      if (pool.isEmpty) return;
      final btn = pool[_rng.nextInt(pool.length)];
      recordingSourceFilePath = btn.filePath;
      await _stopAllPlaybacks();
      await _playConfiguredButton(btn);
      _emitGlitch(btn.id);
      notifyListeners();
    });
  }

  void _stopAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  int _resolveStartMs(SoundButtonModel button) {
    final total = button.durationMs ?? 60000;
    final startBound =
        button.rangeStartMs.clamp(0, max(0, total - 300)).toInt();

    if (button.dopagakiRandom) {
      final endBound = (button.rangeEndMs ?? total)
          .clamp(startBound + 300, max(startBound + 300, total))
          .toInt();
      final span = max(1, endBound - startBound);
      return startBound + _rng.nextInt(span);
    }
    return startBound;
  }

  Future<void> _playConfiguredButton(SoundButtonModel button) async {
    final startMs = _resolveStartMs(button);
    int? maxPlayMs;
    if (button.dopagakiRandom &&
        button.rangeEndMs != null &&
        button.rangeEndMs! > startMs) {
      maxPlayMs = button.rangeEndMs! - startMs;
    }

    while (_activePlaybacks.length >= maxConcurrentPlayers) {
      final oldest = _activePlaybacks.removeAt(0);
      oldest.stopTimer?.cancel();
      await oldest.player.dispose();
    }

    final player = AudioPlayer();
    final playback = _ActivePlayback(
      player: player,
      buttonId: button.id,
      startMs: startMs,
    );

    try {
      await player.setFilePath(button.filePath);
      await player.setVolume(button.volume.clamp(0.0, 1.0));
      await player.seek(Duration(milliseconds: startMs));
      _activePlaybacks.add(playback);

      if (maxPlayMs != null && maxPlayMs > 0) {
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
        await Vibration.vibrate(duration: 25);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _stopAutoTimer();
    _recordingTimer?.cancel();
    _revivalTimer?.cancel();
    _previewStopTimer?.cancel();
    for (final sub in _turntablePosSubs) {
      sub.cancel();
    }
    for (final t in _djKeyEndTimers.values) {
      t.cancel();
    }
    for (final s in _djTimedSessions) {
      s.stopTimer?.cancel();
      s.player.dispose();
    }
    for (final p in _activePlaybacks) {
      p.stopTimer?.cancel();
      p.player.dispose();
    }
    for (final p in _djKeyPlayers.values) {
      p.dispose();
    }
    unawaited(_disposePreloadedDjPlayers());
    _previewPlayer.dispose();
    for (final p in _turntableSlotPlayers) {
      p.dispose();
    }
    super.dispose();
  }
}
