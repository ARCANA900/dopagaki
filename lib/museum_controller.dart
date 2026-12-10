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
  dj, // DJモード（鍵盤なぞり再生・最大5同時・独立タブ）
  revival, // リバイバル（アプリ内再生履歴からの切り抜き展示再生）
}

enum AutoTimerPattern {
  singleRepeat, // 1つのボタンリピート
  sequenceOnce, // ボタンを順番に1度
  sequenceRepeat, // ボタンを順番にリピート
  randomOnce, // ボタンをランダムに1度
  randomRepeat, // ボタンをランダムリピート
}

enum DjButtonPlayType {
  hold, // 押している間再生
  timed, // 指定時間再生（重ね再生対応）
}

class PickedAudioCandidate {
  final String title;
  final String filePath;
  final int? durationMs;
  final bool isAsset;

  PickedAudioCandidate({
    required this.title,
    required this.filePath,
    this.durationMs,
    this.isAsset = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'filePath': filePath,
        'durationMs': durationMs,
        'isAsset': isAsset,
      };

  factory PickedAudioCandidate.fromJson(Map<String, dynamic> json) =>
      PickedAudioCandidate(
        title: json['title'] as String? ?? '無題の音源',
        filePath: json['filePath'] as String? ?? '',
        durationMs: json['durationMs'] as int?,
        isAsset: json['isAsset'] as bool? ?? false,
      );
}

class SoundButtonModel {
  final String id;
  final String labelId;
  String title;
  final String filePath;
  final int? durationMs;
  final bool isAsset;
  bool dopagakiRandom; // 通常モード用：ドパガキ機能（ランダム再生／自動間隔リピート）の有無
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
    this.isAsset = false,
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
        'isAsset': isAsset,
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
      isAsset: json['isAsset'] as bool? ?? false,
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

class RecordedAudioEvent {
  final String title;
  final String filePath;
  final bool isAsset;
  final int startMs;
  final int endMs;
  final double volume;
  final int recordedAtOffsetMs;

  RecordedAudioEvent({
    required this.title,
    required this.filePath,
    required this.isAsset,
    required this.startMs,
    required this.endMs,
    required this.volume,
    required this.recordedAtOffsetMs,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'filePath': filePath,
        'isAsset': isAsset,
        'startMs': startMs,
        'endMs': endMs,
        'volume': volume,
        'recordedAtOffsetMs': recordedAtOffsetMs,
      };

  factory RecordedAudioEvent.fromJson(Map<String, dynamic> json) =>
      RecordedAudioEvent(
        title: json['title'] as String? ?? '音源',
        filePath: json['filePath'] as String? ?? '',
        isAsset: json['isAsset'] as bool? ?? false,
        startMs: max(0, json['startMs'] as int? ?? 0),
        endMs: max(0, json['endMs'] as int? ?? 0),
        volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
        recordedAtOffsetMs: max(0, json['recordedAtOffsetMs'] as int? ?? 0),
      );
}

class RevivalClipModel {
  final String id;
  String title;
  double volume; // 0.0〜1.0
  bool isNew; // 未再生なら true
  final int startRelMs; // 録音タイムライン上の開始位置（ms）
  final int endRelMs; // 録音タイムライン上の終了位置（ms）
  final List<RecordedAudioEvent> layers; // 該当区間に鳴っていた全イベント

  RevivalClipModel({
    required this.id,
    required this.title,
    this.volume = 1.0,
    this.isNew = true,
    required this.startRelMs,
    required this.endRelMs,
    required this.layers,
  });

  int get durationMs => max(
        500,
        min(MuseumController.maxClipDurationSec * 1000, endRelMs - startRelMs),
      );

  int get durationSec => max(1, (durationMs / 1000).round());

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'volume': volume,
        'isNew': isNew,
        'startRelMs': startRelMs,
        'endRelMs': endRelMs,
        'layers': layers.map((e) => e.toJson()).toList(),
      };

  factory RevivalClipModel.fromJson(Map<String, dynamic> json) {
    final parsedLayers = ((json['layers'] as List?) ?? [])
        .map((e) => RecordedAudioEvent.fromJson(Map<String, dynamic>.from(e)))
        .where((ev) => ev.filePath.isNotEmpty)
        .toList();

    final legacyStartMs = json['startMs'] as int? ?? 0;
    final legacyEndMs = json['endMs'] as int? ?? (legacyStartMs + 15000);
    final resolvedStartRelMs = max(0, json['startRelMs'] as int? ?? 0);
    final resolvedEndRelMs = max(
      resolvedStartRelMs + 500,
      json['endRelMs'] as int? ??
          (resolvedStartRelMs + max(500, legacyEndMs - legacyStartMs)),
    );

    if (parsedLayers.isEmpty &&
        (json['sourceFilePath'] as String? ?? '').isNotEmpty) {
      parsedLayers.add(
        RecordedAudioEvent(
          title: json['title'] as String? ?? '切り抜き',
          filePath: json['sourceFilePath'] as String,
          isAsset: json['isAsset'] as bool? ?? false,
          startMs: legacyStartMs,
          endMs: legacyEndMs,
          volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
          recordedAtOffsetMs: resolvedStartRelMs,
        ),
      );
    }

    return RevivalClipModel(
      id: json['id'] as String,
      title: json['title'] as String,
      volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      isNew: json['isNew'] as bool? ?? false,
      startRelMs: resolvedStartRelMs,
      endRelMs: resolvedEndRelMs,
      layers: parsedLayers,
    );
  }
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
  static const int maxRecordingBufferSec = 60;
  static const int maxClipDurationSec = 15;
  static const String _storageKey = 'dopagaki_museum_state_v12';

  final MonetizationGateway monetization;
  final Random _rng = Random();

  MuseumController({MonetizationGateway? monetization})
      : monetization = monetization ?? MockMonetizationGateway();

  final List<_ActivePlayback> _activePlaybacks = [];
  final List<AudioPlayer> _layerPlayers = [];
  final List<Timer> _layerTimers = [];

  final Map<String, AudioPlayer> _djKeyPlayers = {};
  final Map<String, AudioPlayer> _djPreloadedPlayers = {};
  final Set<String> _djPreloadingIds = {};
  final Map<String, Timer> _djKeyEndTimers = {};
  final Map<int, String> _djPointerToButtonId = {};
  final Set<String> _pressedDjButtonIds = {};
  final List<_ActiveDjTimedSession> _djTimedSessions = [];

  final AudioPlayer _previewPlayer = AudioPlayer();
  Timer? _previewStopTimer;

  final List<PickedAudioCandidate> audioLibrary = [];

  late List<LabelModel> standardLabels;
  late String activeStandardLabelId;

  late List<LabelModel> djLabels;
  late String activeDjLabelId;

  PlayMode currentMode = PlayMode.single;
  int autoIntervalSec = 30;
  AutoTimerPattern autoTimerPattern = AutoTimerPattern.singleRepeat;
  bool isFullScreen = false;

  // 選択削除モード状態（全モード共通）
  bool isSelectionDeleteMode = false;
  final Set<String> _selectedDeleteIds = <String>{};

  // 自動タイマー状態管理
  String? _autoSingleTargetButtonId;
  final List<String> _autoQueueButtonIds = [];
  DateTime? _autoCycleStartedAt;
  Timer? _autoStepTimer;
  Timer? _autoCycleTimer;
  String? _currentAutoPlayingButtonId;
  bool _currentAutoButtonHasDopagaki = false;

  // アプリ内再生履歴（最大60秒）ベースのタイムライン記録
  bool isRecordingBuffer = false;
  int recordedBufferSec = 0;
  Timer? _recordingTimer;
  DateTime? _recordingStartedAt;
  final List<RecordedAudioEvent> _recordedEvents = [];

  // 1回の切り抜き画面内での重複保存防止（直前に保存した開始・終了ms）
  int? _lastSavedClipStartMs;
  int? _lastSavedClipEndMs;

  final List<RevivalClipModel> revivalClips = [];
  String? playingRevivalClipId;
  Timer? _revivalTimer;

  int glitchNonce = 0;
  String? lastGlitchedButtonId;

  void _applyDefaultTabs() {
    const stdId = 'lbl_std_1';
    const djId = 'lbl_dj_1';

    standardLabels = [
      LabelModel(
        id: stdId,
        name: 'メイン展示',
        isDjTab: false,
        ownedCapacity: defaultOwnedPerTab,
        buttons: [],
      ),
    ];
    activeStandardLabelId = stdId;

    djLabels = [
      LabelModel(
        id: djId,
        name: 'DJフロア1',
        isDjTab: true,
        ownedCapacity: defaultOwnedPerTab,
        buttons: [],
      ),
    ];
    activeDjLabelId = djId;
  }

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

  List<RecordedAudioEvent> get recordedEvents =>
      List<RecordedAudioEvent>.unmodifiable(_recordedEvents);

  int get recordedTimelineDurationMs {
    final timerMs = recordedBufferSec * 1000;
    int maxEventEnd = 0;
    for (final ev in _recordedEvents) {
      final evSpan = max(500, ev.endMs - ev.startMs);
      maxEventEnd = max(maxEventEnd, ev.recordedAtOffsetMs + evSpan);
    }
    return max(1000, max(timerMs, maxEventEnd));
  }

  int get selectedDeleteCount => _selectedDeleteIds.length;

  bool isSelectedForDelete(String id) => _selectedDeleteIds.contains(id);

  List<String> get activeButtonIds {
    final ids = <String>{
      ..._activePlaybacks.map((p) => p.buttonId),
      ..._pressedDjButtonIds,
      ..._djTimedSessions.map((s) => s.buttonId),
    };
    return ids.toList();
  }

  Future<void> init() async {
    _applyDefaultTabs();
    await _loadFromStorage();
    if (currentMode == PlayMode.dj) {
      preloadCurrentDjTabButtons();
    }
    notifyListeners();
  }

  Future<Duration?> _setAudioSource(
    AudioPlayer player, {
    required String filePath,
    required bool isAsset,
  }) async {
    if (isAsset) {
      return await player.setAsset(filePath);
    } else {
      return await player.setFilePath(filePath);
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
      if (loadedLib.isNotEmpty) {
        audioLibrary
          ..clear()
          ..addAll(loadedLib);
      }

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
          .where((c) => c.layers.isNotEmpty)
          .toList();
      revivalClips
        ..clear()
        ..addAll(loadedClips);
    } catch (_) {
      _applyDefaultTabs();
    }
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
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  void toggleFullScreen() {
    isFullScreen = !isFullScreen;
    notifyListeners();
  }

  // =========================================================================
  // 選択削除モード制御（全モード共通・タブ/モード切替ロック）
  // =========================================================================

  void enterSelectionDeleteMode() {
    if (isSelectionDeleteMode) return;
    isSelectionDeleteMode = true;
    _selectedDeleteIds.clear();
    notifyListeners();
  }

  void exitSelectionDeleteMode() {
    isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();
    notifyListeners();
  }

  void toggleDeleteSelection(String itemId) {
    if (!isSelectionDeleteMode) return;
    if (_selectedDeleteIds.contains(itemId)) {
      _selectedDeleteIds.remove(itemId);
    } else {
      _selectedDeleteIds.add(itemId);
    }
    notifyListeners();
  }

  Future<void> confirmSelectionDelete() async {
    if (_selectedDeleteIds.isEmpty) {
      exitSelectionDeleteMode();
      return;
    }

    final targetIds = Set<String>.from(_selectedDeleteIds);
    isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();

    if (currentMode == PlayMode.revival) {
      for (final id in targetIds) {
        if (playingRevivalClipId == id) {
          playingRevivalClipId = null;
          _revivalTimer?.cancel();
          await _stopLayerPlayers();
          await _stopAllPlaybacks();
        }
      }
      revivalClips.removeWhere((c) => targetIds.contains(c.id));
    } else {
      for (final id in targetIds) {
        await _stopPlaybackByButtonId(id);
        await releaseDjKey(id);
        await _stopDjTimedSessionsByButtonId(id);
        await _disposePreloadedDjPlayers(onlyButtonId: id);
        _autoQueueButtonIds.removeWhere((qId) => qId == id);
        if (_autoSingleTargetButtonId == id) {
          _autoSingleTargetButtonId = null;
        }
      }
      for (final lbl in [...standardLabels, ...djLabels]) {
        lbl.buttons.removeWhere((b) => targetIds.contains(b.id));
      }
    }

    await _saveToStorage();
    notifyListeners();
  }

  Future<void> selectLabel(String labelId) async {
    if (isSelectionDeleteMode) return;
    if (currentLabel.id == labelId) return;
    await stopAllPlayback();
    if (currentMode == PlayMode.dj) {
      activeDjLabelId = labelId;
      preloadCurrentDjTabButtons();
    } else {
      activeStandardLabelId = labelId;
      if (currentMode == PlayMode.autoTimer) {
        _resetAutoTimerState(
          waitForUserTap: autoTimerPattern == AutoTimerPattern.singleRepeat,
        );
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
      isAsset: false,
    );

    if (!audioLibrary.any((c) => c.filePath == candidate.filePath)) {
      audioLibrary.add(candidate);
    }

    return (candidate, null);
  }

  int _normalizeEndMs(int startMs, int? rangeEndMs, int? durationMs) {
    final effectiveEnd = rangeEndMs ?? durationMs;
    if (effectiveEnd == null || effectiveEnd <= startMs) {
      return startMs + 200;
    }
    if (durationMs != null && durationMs > startMs) {
      return min(durationMs, max(startMs + 200, effectiveEnd));
    }
    return max(startMs + 200, effectiveEnd);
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
    final safeEnd = _normalizeEndMs(safeStart, rangeEndMs, candidate.durationMs);

    final trimmed = title.trim();
    final button = SoundButtonModel(
      id: 'btn_${DateTime.now().microsecondsSinceEpoch}',
      labelId: lbl.id,
      title: trimmed.isEmpty ? candidate.title : trimmed,
      filePath: candidate.filePath,
      durationMs: candidate.durationMs,
      isAsset: candidate.isAsset,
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
          btn.dopagakiRandom = lbl.isDjTab ? false : dopagakiRandom;
          btn.rangeStartMs = safeStart;
          btn.rangeEndMs = _normalizeEndMs(safeStart, rangeEndMs, btn.durationMs);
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
    _autoQueueButtonIds.removeWhere((id) => id == buttonId);
    if (_autoSingleTargetButtonId == buttonId) {
      _autoSingleTargetButtonId = null;
    }
    for (final lbl in [...standardLabels, ...djLabels]) {
      lbl.buttons.removeWhere((b) => b.id == buttonId);
    }
    await _saveToStorage();
    notifyListeners();
  }

  // =========================================================================
  // 自動タイマー5パターン制御
  // =========================================================================

  Future<void> cycleAutoTimerPattern() async {
    final values = AutoTimerPattern.values;
    final nextIdx = (values.indexOf(autoTimerPattern) + 1) % values.length;
    autoTimerPattern = values[nextIdx];

    await _stopAllPlaybacks();
    _stopAutoTimersOnly();
    _autoSingleTargetButtonId = null;
    _autoQueueButtonIds.clear();
    _autoCycleStartedAt = null;
    _currentAutoPlayingButtonId = null;
    _currentAutoButtonHasDopagaki = false;

    notifyListeners();
  }

  void _stopAutoTimersOnly() {
    _autoStepTimer?.cancel();
    _autoStepTimer = null;
    _autoCycleTimer?.cancel();
    _autoCycleTimer = null;
  }

  void _resetAutoTimerState({required bool waitForUserTap}) {
    _stopAutoTimersOnly();
    _autoQueueButtonIds.clear();
    _autoCycleStartedAt = null;
    _currentAutoPlayingButtonId = null;
    _currentAutoButtonHasDopagaki = false;
    if (waitForUserTap) {
      _autoSingleTargetButtonId = null;
    }
  }

  int get _autoIntervalMs => max(3000, autoIntervalSec * 1000);

  void _buildQueueFromAnchor(SoundButtonModel anchor) {
    final btns = currentLabel.buttons;
    _autoQueueButtonIds.clear();
    if (btns.isEmpty) return;

    final startIdx = btns.indexWhere((b) => b.id == anchor.id);
    if (startIdx == -1) return;

    if (autoTimerPattern == AutoTimerPattern.sequenceOnce ||
        autoTimerPattern == AutoTimerPattern.sequenceRepeat) {
      for (int offset = 1; offset < btns.length; offset++) {
        final nextBtn = btns[(startIdx + offset) % btns.length];
        _autoQueueButtonIds.add(nextBtn.id);
      }
    } else if (autoTimerPattern == AutoTimerPattern.randomOnce) {
      final others = [
        for (final b in btns)
          if (b.id != anchor.id) b.id,
      ];
      others.shuffle(_rng);
      _autoQueueButtonIds.addAll(others);
    }
  }

  Future<void> _onAutoButtonTapped(SoundButtonModel button) async {
    await _stopAllPlaybacks();
    _stopAutoTimersOnly();

    if (autoTimerPattern == AutoTimerPattern.singleRepeat) {
      _autoSingleTargetButtonId = button.id;
      await _startAutoButtonPlayback(button, isUserInitialTap: true);
      notifyListeners();
      return;
    }

    if (autoTimerPattern == AutoTimerPattern.sequenceOnce ||
        autoTimerPattern == AutoTimerPattern.sequenceRepeat ||
        autoTimerPattern == AutoTimerPattern.randomOnce) {
      _buildQueueFromAnchor(button);
    }

    await _startAutoButtonPlayback(button, isUserInitialTap: true);
    notifyListeners();
  }

  int? _resolveNonDopagakiAutoDurationMs(
    SoundButtonModel button,
    int? actualDurationMs,
    int startMs,
  ) {
    final int maxByIntervalMs = _autoIntervalMs;
    int? targetEndMs = button.rangeEndMs ?? actualDurationMs;
    if (targetEndMs != null && actualDurationMs != null) {
      targetEndMs = min<int>(targetEndMs, actualDurationMs);
    }
    if (targetEndMs != null && targetEndMs > startMs) {
      final spanMs = targetEndMs - startMs;
      return min<int>(spanMs, maxByIntervalMs);
    }
    return maxByIntervalMs;
  }

  Future<void> _startAutoButtonPlayback(
    SoundButtonModel button, {
    required bool isUserInitialTap,
  }) async {
    _stopAutoTimersOnly();
    _currentAutoPlayingButtonId = button.id;
    _currentAutoButtonHasDopagaki = button.dopagakiRandom;

    final vol = button.volume.clamp(0.0, 1.0).toDouble();

    while (_activePlaybacks.length >= maxConcurrentPlayers) {
      final oldest = _activePlaybacks.removeAt(0);
      oldest.stopTimer?.cancel();
      await oldest.player.dispose();
    }

    final player = AudioPlayer();
    try {
      final loadedDur = await _setAudioSource(
        player,
        filePath: button.filePath,
        isAsset: button.isAsset,
      );
      final int? actualDurationMs = player.duration?.inMilliseconds ??
          loadedDur?.inMilliseconds ??
          button.durationMs;

      final startMs = _resolveStartMs(button, actualDurationMs);

      _recordPlaybackEvent(
        title: button.title,
        filePath: button.filePath,
        isAsset: button.isAsset,
        startMs: startMs,
        maxDurationMs: _autoIntervalMs,
        volume: vol,
      );

      final playback = _ActivePlayback(
        player: player,
        buttonId: button.id,
        startMs: startMs,
      );

      await player.setVolume(vol);
      await player.setLoopMode(LoopMode.off);
      await player.seek(Duration(milliseconds: startMs));
      _activePlaybacks.add(playback);
      _emitGlitch(button.id);
      unawaited(player.play());

      if (button.dopagakiRandom) {
        if (isUserInitialTap || _autoCycleStartedAt == null) {
          _autoCycleStartedAt = DateTime.now();
        }
        final elapsedMs =
            DateTime.now().difference(_autoCycleStartedAt!).inMilliseconds;
        final remainingCycleMs = max(100, _autoIntervalMs - elapsedMs);

        int? segEndMs = button.rangeEndMs ?? actualDurationMs;
        if (segEndMs != null && actualDurationMs != null) {
          segEndMs = min<int>(segEndMs, actualDurationMs);
        }
        final int segSpanMs = (segEndMs != null && segEndMs > startMs)
            ? min<int>(segEndMs - startMs, remainingCycleMs)
            : remainingCycleMs;

        playback.stopTimer = Timer(
          Duration(milliseconds: max(100, segSpanMs)),
          () {
            unawaited(_handleDopagakiSegmentTick(button));
          },
        );
      } else {
        _autoCycleStartedAt = null;
        final int playMs = max(
          100,
          _resolveNonDopagakiAutoDurationMs(button, actualDurationMs, startMs) ??
              _autoIntervalMs,
        );
        playback.stopTimer = Timer(Duration(milliseconds: playMs), () {
          unawaited(_advanceToNextAutoButton());
        });
      }
    } catch (_) {
      await player.dispose();
    }
  }

  Future<void> _handleDopagakiSegmentTick(SoundButtonModel button) async {
    if (currentMode != PlayMode.autoTimer ||
        _currentAutoPlayingButtonId != button.id) {
      return;
    }

    final startedAt = _autoCycleStartedAt ?? DateTime.now();
    final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;

    if (elapsedMs >= _autoIntervalMs) {
      _autoCycleStartedAt = null;
      await _advanceToNextAutoButton();
      return;
    }

    await _stopAllPlaybacks();
    await _startAutoButtonPlayback(button, isUserInitialTap: false);
    notifyListeners();
  }

  SoundButtonModel? _pickNextAutoButton() {
    final btns = currentLabel.buttons;
    if (btns.isEmpty) return null;

    switch (autoTimerPattern) {
      case AutoTimerPattern.singleRepeat:
        if (_autoSingleTargetButtonId == null) return null;
        return btns.firstWhere(
          (b) => b.id == _autoSingleTargetButtonId,
          orElse: () => btns.first,
        );

      case AutoTimerPattern.sequenceOnce:
        while (_autoQueueButtonIds.isNotEmpty) {
          final nextId = _autoQueueButtonIds.removeAt(0);
          final idx = btns.indexWhere((b) => b.id == nextId);
          if (idx != -1) return btns[idx];
        }
        return null;

      case AutoTimerPattern.sequenceRepeat:
        if (_autoQueueButtonIds.isEmpty) {
          final currentId = _currentAutoPlayingButtonId;
          final currentIdx = currentId != null
              ? btns.indexWhere((b) => b.id == currentId)
              : -1;
          final baseIdx = currentIdx >= 0 ? currentIdx : -1;
          for (int offset = 1; offset <= btns.length; offset++) {
            _autoQueueButtonIds.add(btns[(baseIdx + offset) % btns.length].id);
          }
        }
        while (_autoQueueButtonIds.isNotEmpty) {
          final nextId = _autoQueueButtonIds.removeAt(0);
          final idx = btns.indexWhere((b) => b.id == nextId);
          if (idx != -1) return btns[idx];
        }
        return btns.first;

      case AutoTimerPattern.randomOnce:
        while (_autoQueueButtonIds.isNotEmpty) {
          final nextId = _autoQueueButtonIds.removeAt(0);
          final idx = btns.indexWhere((b) => b.id == nextId);
          if (idx != -1) return btns[idx];
        }
        return null;

      case AutoTimerPattern.randomRepeat:
        return btns[_rng.nextInt(btns.length)];
    }
  }

  Future<void> _advanceToNextAutoButton() async {
    if (currentMode != PlayMode.autoTimer) return;
    await _stopAllPlaybacks();

    final nextBtn = _pickNextAutoButton();
    if (nextBtn == null) {
      _stopAutoTimersOnly();
      _currentAutoPlayingButtonId = null;
      _currentAutoButtonHasDopagaki = false;
      notifyListeners();
      return;
    }

    await _startAutoButtonPlayback(nextBtn, isUserInitialTap: true);
    notifyListeners();
  }

  // =========================================================================
  // モード切替・試聴・通常ボタン再生
  // =========================================================================

  Future<bool> setPlayMode(PlayMode mode) async {
    if (isSelectionDeleteMode) return false;
    if (currentMode == mode) return false;

    bool shouldOpenClipping = false;
    if (isRecordingBuffer) {
      stopBufferRecording();
      shouldOpenClipping = true;
    }

    await stopAllPlayback();
    currentMode = mode;
    _resetAutoTimerState(waitForUserTap: true);

    if (mode == PlayMode.dj) {
      preloadCurrentDjTabButtons();
    }

    notifyListeners();
    return shouldOpenClipping;
  }

  void setAutoIntervalSec(int sec) {
    autoIntervalSec = sec.clamp(3, 300).toInt();
    if (currentMode == PlayMode.autoTimer &&
        _currentAutoPlayingButtonId != null &&
        _currentAutoButtonHasDopagaki) {
      _autoCycleStartedAt = DateTime.now();
      final btn = findButtonById(_currentAutoPlayingButtonId!);
      if (btn != null) {
        unawaited(_restartCurrentDopagakiWithNewInterval(btn));
      }
    }
    notifyListeners();
  }

  Future<void> _restartCurrentDopagakiWithNewInterval(
    SoundButtonModel button,
  ) async {
    if (currentMode != PlayMode.autoTimer) return;
    await _stopAllPlaybacks();
    await _startAutoButtonPlayback(button, isUserInitialTap: true);
    notifyListeners();
  }

  void _emitGlitch(String buttonId) {
    lastGlitchedButtonId = buttonId;
    glitchNonce++;
  }

  Future<void> previewAudio({
    required String? filePath,
    bool isAsset = false,
    required int seekMs,
    required double volume,
    int? durationMs,
  }) async {
    if (filePath == null || filePath.isEmpty) return;
    await stopAllPlayback();
    await stopPreviewPlayback();

    final safeSeek = max(0, seekMs).toInt();
    final safeVol = volume.clamp(0.0, 1.0).toDouble();

    try {
      final loadedDur = await _setAudioSource(
        _previewPlayer,
        filePath: filePath,
        isAsset: isAsset,
      );
      await _previewPlayer.setVolume(safeVol);
      await _previewPlayer.setSpeed(1.0);
      await _previewPlayer.seek(Duration(milliseconds: safeSeek));
      unawaited(_previewPlayer.play());

      final totalMs =
          _previewPlayer.duration?.inMilliseconds ?? loadedDur?.inMilliseconds;
      int? stopAfterMs = durationMs;
      if (stopAfterMs == null && totalMs != null && totalMs > safeSeek) {
        stopAfterMs = totalMs - safeSeek;
      }

      if (stopAfterMs != null && stopAfterMs > 0) {
        _previewStopTimer = Timer(
          Duration(milliseconds: max(200, stopAfterMs)),
          () {
            stopPreviewPlayback();
          },
        );
      }
    } catch (_) {}
  }

  Future<void> stopPreviewPlayback() async {
    _previewStopTimer?.cancel();
    _previewStopTimer = null;
    await _stopLayerPlayers();
    try {
      await _previewPlayer.stop();
    } catch (_) {}
  }

  Future<void> onButtonTapped(SoundButtonModel button) async {
    if (isSelectionDeleteMode) {
      toggleDeleteSelection(button.id);
      return;
    }

    await stopPreviewPlayback();
    await _pulseFeedback();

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
        await _onAutoButtonTapped(button);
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
    if (isSelectionDeleteMode) return;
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
      await _setAudioSource(
        player,
        filePath: button.filePath,
        isAsset: button.isAsset,
      );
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

    _recordPlaybackEvent(
      title: button.title,
      filePath: button.filePath,
      isAsset: button.isAsset,
      startMs: startMs,
      maxDurationMs: (endMs != null && endMs > startMs)
          ? (endMs - startMs)
          : maxClipDurationSec * 1000,
      volume: vol,
    );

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
        await _setAudioSource(
          player,
          filePath: button.filePath,
          isAsset: button.isAsset,
        );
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
    _recordPlaybackEvent(
      title: button.title,
      filePath: button.filePath,
      isAsset: button.isAsset,
      startMs: startMs,
      maxDurationMs: playDurationMs,
      volume: vol,
    );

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
        await _setAudioSource(
          player,
          filePath: button.filePath,
          isAsset: button.isAsset,
        );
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
  // 再生履歴（最大60秒）＆ 時間軸ベースひとまとめ切り抜き（最大15秒）
  // =========================================================================

  void _recordPlaybackEvent({
    required String title,
    required String filePath,
    required bool isAsset,
    required int startMs,
    required int maxDurationMs,
    required double volume,
  }) {
    if (!isRecordingBuffer || filePath.isEmpty) return;
    final now = DateTime.now();
    final offsetMs = _recordingStartedAt != null
        ? max(0, now.difference(_recordingStartedAt!).inMilliseconds)
        : 0;
    final spanMs = max(1000, min(maxDurationMs, maxClipDurationSec * 1000));

    _recordedEvents.add(
      RecordedAudioEvent(
        title: title,
        filePath: filePath,
        isAsset: isAsset,
        startMs: max(0, startMs),
        endMs: max(0, startMs) + spanMs,
        volume: volume.clamp(0.0, 1.0),
        recordedAtOffsetMs: offsetMs,
      ),
    );
  }

  void startBufferRecording() {
    if (currentMode == PlayMode.revival || isRecordingBuffer) return;
    isRecordingBuffer = true;
    recordedBufferSec = 0;
    _lastSavedClipStartMs = null;
    _lastSavedClipEndMs = null;
    _recordingStartedAt = DateTime.now();
    _recordedEvents.clear();
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (recordedBufferSec + 1 >= maxRecordingBufferSec) {
        recordedBufferSec = maxRecordingBufferSec;
        stopBufferRecording();
        notifyListeners();
        return;
      }
      recordedBufferSec++;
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

  List<RecordedAudioEvent> eventsInTimelineWindow({
    required int startRelMs,
    required int endRelMs,
    List<RecordedAudioEvent>? sourceEvents,
  }) {
    final pool = sourceEvents ?? _recordedEvents;
    final winStart = max(0, startRelMs);
    final winEnd = max(winStart + 100, endRelMs);
    return pool.where((ev) {
      final evStart = ev.recordedAtOffsetMs;
      final evEnd = evStart + max(500, ev.endMs - ev.startMs);
      return evStart < winEnd && evEnd > winStart;
    }).toList();
  }

  bool isClipRangeAlreadySaved({
    required int startMs,
    required int endMs,
  }) {
    return _lastSavedClipStartMs == startMs && _lastSavedClipEndMs == endMs;
  }

  Future<void> saveTimelineClip({
    required String title,
    required int startRelMs,
    required int endRelMs,
    required double volume,
  }) async {
    final safeStart = max(0, startRelMs);
    final maxAllowedEnd = safeStart + maxClipDurationSec * 1000;
    final safeEnd = endRelMs.clamp(safeStart + 500, maxAllowedEnd).toInt();

    if (isClipRangeAlreadySaved(startMs: safeStart, endMs: safeEnd)) {
      return;
    }

    final layers = eventsInTimelineWindow(
      startRelMs: safeStart,
      endRelMs: safeEnd,
    );

    _lastSavedClipStartMs = safeStart;
    _lastSavedClipEndMs = safeEnd;

    final clip = RevivalClipModel(
      id: 'clip_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim().isEmpty
          ? '切り抜き ${((safeEnd - safeStart) / 1000).toStringAsFixed(1)}s'
          : title.trim(),
      volume: volume.clamp(0.0, 1.0),
      isNew: true,
      startRelMs: safeStart,
      endRelMs: safeEnd,
      layers: layers.isNotEmpty
          ? layers
          : (_recordedEvents.isNotEmpty ? [_recordedEvents.last] : []),
    );

    revivalClips.insert(0, clip);
    await _saveToStorage();
    notifyListeners();
  }

  void clearRecordedBuffer() {
    recordedBufferSec = 0;
    _lastSavedClipStartMs = null;
    _lastSavedClipEndMs = null;
    _recordingStartedAt = null;
    _recordedEvents.clear();
    notifyListeners();
  }

  Future<void> _stopLayerPlayers() async {
    for (final t in _layerTimers) {
      t.cancel();
    }
    _layerTimers.clear();

    final players = List<AudioPlayer>.from(_layerPlayers);
    _layerPlayers.clear();
    for (final p in players) {
      try {
        await p.stop();
      } catch (_) {}
      await p.dispose();
    }
  }

  Future<void> _playMultiLayerWindow({
    required List<RecordedAudioEvent> layers,
    required int windowStartRelMs,
    required int windowEndRelMs,
    required double masterVolume,
  }) async {
    await _stopLayerPlayers();
    final spanMs = max(200, windowEndRelMs - windowStartRelMs);
    final safeMasterVol = masterVolume.clamp(0.0, 1.0).toDouble();

    for (final ev in layers) {
      final evStartRel = ev.recordedAtOffsetMs;
      final evDurationMs = max(200, ev.endMs - ev.startMs);
      final evEndRel = evStartRel + evDurationMs;

      final overlapStartRel = max(windowStartRelMs, evStartRel);
      final overlapEndRel = min(windowEndRelMs, evEndRel);
      if (overlapEndRel <= overlapStartRel) continue;

      final delayMs = max(0, overlapStartRel - windowStartRelMs);
      final seekOffsetWithinEventMs = max(0, overlapStartRel - evStartRel);
      final playMs = max(150, overlapEndRel - overlapStartRel);
      final layerVol =
          (ev.volume.clamp(0.0, 1.0) * safeMasterVol).clamp(0.0, 1.0).toDouble();

      Future<void> launchOne() async {
        final player = AudioPlayer();
        _layerPlayers.add(player);
        try {
          await _setAudioSource(
            player,
            filePath: ev.filePath,
            isAsset: ev.isAsset,
          );
          await player.setVolume(layerVol);
          await player.setLoopMode(LoopMode.off);
          await player.seek(
            Duration(milliseconds: ev.startMs + seekOffsetWithinEventMs),
          );
          unawaited(player.play());

          final stopT = Timer(Duration(milliseconds: playMs), () async {
            _layerPlayers.remove(player);
            try {
              await player.stop();
            } catch (_) {}
            await player.dispose();
          });
          _layerTimers.add(stopT);
        } catch (_) {
          _layerPlayers.remove(player);
          await player.dispose();
        }
      }

      if (delayMs == 0) {
        unawaited(launchOne());
      } else {
        final startT = Timer(Duration(milliseconds: delayMs), () {
          unawaited(launchOne());
        });
        _layerTimers.add(startT);
      }
    }

    final masterStop = Timer(Duration(milliseconds: spanMs), () async {
      await _stopLayerPlayers();
      if (playingRevivalClipId != null) {
        playingRevivalClipId = null;
        notifyListeners();
      }
    });
    _layerTimers.add(masterStop);
  }

  Future<void> previewTimelineRange({
    required int startRelMs,
    required int endRelMs,
    required double volume,
    List<RecordedAudioEvent>? layers,
  }) async {
    await stopAllPlayback();
    await stopPreviewPlayback();

    final safeStart = max(0, startRelMs);
    final safeEnd = max(safeStart + 200, endRelMs);
    final matched = layers ??
        eventsInTimelineWindow(startRelMs: safeStart, endRelMs: safeEnd);

    if (matched.isNotEmpty) {
      await _playMultiLayerWindow(
        layers: matched,
        windowStartRelMs: safeStart,
        windowEndRelMs: safeEnd,
        masterVolume: volume,
      );
      return;
    }

    if (_recordedEvents.isNotEmpty) {
      final fallback = _recordedEvents.first;
      await previewAudio(
        filePath: fallback.filePath,
        isAsset: fallback.isAsset,
        seekMs: fallback.startMs,
        volume: volume,
        durationMs: min(2500, safeEnd - safeStart),
      );
    }
  }

  Future<void> playRevivalClip(RevivalClipModel clip) async {
    if (isSelectionDeleteMode) {
      toggleDeleteSelection(clip.id);
      return;
    }

    await stopAllPlayback();
    await stopPreviewPlayback();
    await _pulseFeedback();

    if (clip.layers.isEmpty) return;

    if (clip.isNew) {
      clip.isNew = false;
      await _saveToStorage();
    }

    playingRevivalClipId = clip.id;
    notifyListeners();

    await _playMultiLayerWindow(
      layers: clip.layers,
      windowStartRelMs: clip.startRelMs,
      windowEndRelMs: clip.startRelMs + clip.durationMs,
      masterVolume: clip.volume,
    );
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
      await _stopLayerPlayers();
      await _stopAllPlaybacks();
    }
    revivalClips.removeWhere((c) => c.id == clipId);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> stopAllPlayback() async {
    _stopAutoTimersOnly();
    _currentAutoPlayingButtonId = null;
    _currentAutoButtonHasDopagaki = false;
    _revivalTimer?.cancel();
    playingRevivalClipId = null;
    await _stopLayerPlayers();
    await _releaseAllDjKeys();
    await _stopAllPlaybacks();
    notifyListeners();
  }

  int _resolveStartMs(SoundButtonModel button, int? totalDurationMs) {
    final total = totalDurationMs ?? button.durationMs ?? 60000;
    final startBound =
        button.rangeStartMs.clamp(0, max(0, total - 300)).toInt();

    if (button.dopagakiRandom) {
      final rawEnd = button.rangeEndMs ?? total;
      final endBound = rawEnd
          .clamp(startBound + 300, max(startBound + 300, total))
          .toInt();
      final span = max(1, endBound - startBound);
      return startBound + _rng.nextInt(span);
    }
    return startBound;
  }

  Future<void> _playConfiguredButton(SoundButtonModel button) async {
    final vol = button.volume.clamp(0.0, 1.0).toDouble();

    while (_activePlaybacks.length >= maxConcurrentPlayers) {
      final oldest = _activePlaybacks.removeAt(0);
      oldest.stopTimer?.cancel();
      await oldest.player.dispose();
    }

    final player = AudioPlayer();
    try {
      final loadedDur = await _setAudioSource(
        player,
        filePath: button.filePath,
        isAsset: button.isAsset,
      );
      final int? actualDurationMs = player.duration?.inMilliseconds ??
          loadedDur?.inMilliseconds ??
          button.durationMs;

      final startMs = _resolveStartMs(button, actualDurationMs);

      int? stopAfterMs;
      if (button.rangeEndMs != null && button.rangeEndMs! > startMs) {
        final int effectiveEndMs = actualDurationMs != null
            ? min<int>(button.rangeEndMs!, actualDurationMs)
            : button.rangeEndMs!;
        if (effectiveEndMs > startMs) {
          stopAfterMs = effectiveEndMs - startMs;
        }
      } else if (actualDurationMs != null && actualDurationMs > startMs) {
        stopAfterMs = actualDurationMs - startMs;
      }

      _recordPlaybackEvent(
        title: button.title,
        filePath: button.filePath,
        isAsset: button.isAsset,
        startMs: startMs,
        maxDurationMs: stopAfterMs ?? (maxClipDurationSec * 1000),
        volume: vol,
      );

      final playback = _ActivePlayback(
        player: player,
        buttonId: button.id,
        startMs: startMs,
      );

      await player.setVolume(vol);
      await player.setLoopMode(LoopMode.off);
      await player.seek(Duration(milliseconds: startMs));
      _activePlaybacks.add(playback);

      if (stopAfterMs != null && stopAfterMs > 0) {
        playback.stopTimer = Timer(Duration(milliseconds: stopAfterMs), () {
          _stopPlaybacks([playback]);
          notifyListeners();
        });
      }

      unawaited(player.play());
    } catch (_) {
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
    _stopAutoTimersOnly();
    _recordingTimer?.cancel();
    _revivalTimer?.cancel();
    _previewStopTimer?.cancel();
    unawaited(_stopLayerPlayers());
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
    super.dispose();
  }
}