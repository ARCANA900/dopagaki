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
  dj, // DJモード（鍵盤なぞり再生・最大5同時・独立タブ・2ターンテーブル）
  revival, // リバイバル（他モード録音・切り抜き15秒の展示再生）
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
      };

  factory SoundButtonModel.fromJson(Map<String, dynamic> json) =>
      SoundButtonModel(
        id: json['id'] as String,
        labelId: json['labelId'] as String,
        title: json['title'] as String,
        filePath: json['filePath'] as String,
        durationMs: json['durationMs'] as int?,
        dopagakiRandom: json['dopagakiRandom'] as bool? ?? false,
        rangeStartMs: max(0, json['rangeStartMs'] as int? ?? 0),
        rangeEndMs: json['rangeEndMs'] as int?,
        volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      );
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
  static const int maxRecordingBufferSec = 60;
  static const int maxClipDurationSec = 15;
  static const String _storageKey = 'dopagaki_museum_state_v7';

  final MonetizationGateway monetization;
  final Random _rng = Random();

  MuseumController({MonetizationGateway? monetization})
      : monetization = monetization ?? MockMonetizationGateway();

  final List<_ActivePlayback> _activePlaybacks = [];

  // DJ鍵盤ポインター＆プレイヤー一元管理（長押し離し漏れ防止）
  final Map<String, AudioPlayer> _djKeyPlayers = {};
  final Map<String, Timer> _djKeyEndTimers = {};
  final Map<int, String> _djPointerToButtonId = {};
  final Set<String> _pressedDjButtonIds = {};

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

  // DJターンテーブル状態（左: A、右: B）
  final AudioPlayer _deckAPlayer = AudioPlayer();
  final AudioPlayer _deckBPlayer = AudioPlayer();
  String? deckAButtonId;
  String? deckBButtonId;
  bool deckANeedleDown = false;
  bool deckBNeedleDown = false;
  double deckAProgress = 0.0;
  double deckBProgress = 0.0;
  int deckAStartMs = 0;
  int? deckAEndMs;
  int deckBStartMs = 0;
  int? deckBEndMs;
  double deckASensitivity = 1.0;
  double deckBSensitivity = 1.0;
  double? _lastAngleA;
  double? _lastAngleB;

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

  SoundButtonModel? get deckAButton =>
      deckAButtonId == null ? null : findButtonById(deckAButtonId!);

  SoundButtonModel? get deckBButton =>
      deckBButtonId == null ? null : findButtonById(deckBButtonId!);

  List<String> get activeButtonIds {
    final ids = <String>[
      ..._activePlaybacks.map((p) => p.buttonId),
      ..._pressedDjButtonIds,
    ];
    if (deckANeedleDown && deckAButtonId != null) ids.add(deckAButtonId!);
    if (deckBNeedleDown && deckBButtonId != null) ids.add(deckBButtonId!);
    return ids;
  }

  String pinnedDeckLetter(String buttonId) {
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

      deckAButtonId = data['deckAButtonId'] as String?;
      deckBButtonId = data['deckBButtonId'] as String?;
      deckAStartMs = data['deckAStartMs'] as int? ?? 0;
      deckAEndMs = data['deckAEndMs'] as int?;
      deckBStartMs = data['deckBStartMs'] as int? ?? 0;
      deckBEndMs = data['deckBEndMs'] as int?;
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
        'audioLibrary': audioLibrary.map((c) => c.toJson()).toList(),
        'standardLabels': standardLabels.map((l) => l.toJson()).toList(),
        'activeStandardLabelId': activeStandardLabelId,
        'djLabels': djLabels.map((l) => l.toJson()).toList(),
        'activeDjLabelId': activeDjLabelId,
        'revivalClips': revivalClips.map((c) => c.toJson()).toList(),
        'deckAButtonId': deckAButtonId,
        'deckBButtonId': deckBButtonId,
        'deckAStartMs': deckAStartMs,
        'deckAEndMs': deckAEndMs,
        'deckBStartMs': deckBStartMs,
        'deckBEndMs': deckBEndMs,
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
    );

    lbl.buttons.add(button);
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
    if (deckAButtonId == buttonId) {
      deckAButtonId = null;
      deckANeedleDown = false;
      await _deckAPlayer.stop();
    }
    if (deckBButtonId == buttonId) {
      deckBButtonId = null;
      deckBNeedleDown = false;
      await _deckBPlayer.stop();
    }
    for (final lbl in [...standardLabels, ...djLabels]) {
      lbl.buttons.removeWhere((b) => b.id == buttonId);
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> assignButtonToDeck(int deckIndex, String? buttonId) async {
    await _pulseFeedback();
    if (deckIndex == 0) {
      deckAButtonId = buttonId;
      deckAProgress = 0.0;
      deckAStartMs = 0;
      deckAEndMs = null;
      deckANeedleDown = false;
      await _deckAPlayer.stop();
    } else {
      deckBButtonId = buttonId;
      deckBProgress = 0.0;
      deckBStartMs = 0;
      deckBEndMs = null;
      deckBNeedleDown = false;
      await _deckBPlayer.stop();
    }
    await _saveToStorage();
    notifyListeners();
  }

  /// モード変更時：録音中であれば自動停止し、切り抜きモーダルを開くべきかを返す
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

  /// 設定・切り抜き中のライブ試聴（他の再生をすべて止めて対象音源だけを再生）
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
      case PlayMode.revival:
        await _stopAllPlaybacks();
        await _playConfiguredButton(button);
        _emitGlitch(button.id);
        break;
    }

    notifyListeners();
  }

  /// DJモードポインター更新（押下・なぞり移動を一元管理）
  Future<void> handleDjPointerMove(int pointerId, String? targetButtonId) async {
    final prevId = _djPointerToButtonId[pointerId];
    if (prevId == targetButtonId) return;

    if (prevId != null) {
      _djPointerToButtonId.remove(pointerId);
      if (!_djPointerToButtonId.values.contains(prevId)) {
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

  /// DJモードポインター解放（指を離した・キャンセル時に確実に停止）
  Future<void> handleDjPointerEnd(int pointerId) async {
    final prevId = _djPointerToButtonId.remove(pointerId);
    if (prevId != null && !_djPointerToButtonId.values.contains(prevId)) {
      await releaseDjKey(prevId);
    }
    if (_djPointerToButtonId.isEmpty && _pressedDjButtonIds.isNotEmpty) {
      await _releaseAllDjKeys();
    }
  }

  /// DJモード：鍵盤を押している間だけ再生（最大5同時・ランダムなし・開始/終了位置指定）
  Future<void> pressDjKey(SoundButtonModel button) async {
    if (_pressedDjButtonIds.contains(button.id)) return;
    await stopPreviewPlayback();
    recordingSourceFilePath = button.filePath;

    while (_pressedDjButtonIds.length >= maxConcurrentPlayers) {
      final oldestId = _pressedDjButtonIds.first;
      await releaseDjKey(oldestId);
    }

    _pressedDjButtonIds.add(button.id);
    await _pulseFeedback();
    _emitGlitch(button.id);

    final player = AudioPlayer();
    _djKeyPlayers[button.id] = player;

    final startMs = max(0, button.rangeStartMs);
    final endMs = button.rangeEndMs;

    try {
      await player.setFilePath(button.filePath);
      await player.setVolume(button.volume.clamp(0.0, 1.0));
      await player.setLoopMode(LoopMode.off);
      await player.seek(Duration(milliseconds: startMs));
      unawaited(player.play());

      if (endMs != null && endMs > startMs) {
        _djKeyEndTimers[button.id]?.cancel();
        _djKeyEndTimers[button.id] = Timer(
          Duration(milliseconds: endMs - startMs),
          () {
            releaseDjKey(button.id);
          },
        );
      }
    } catch (_) {
      _djKeyPlayers.remove(button.id);
      _pressedDjButtonIds.remove(button.id);
      await player.dispose();
    }
    notifyListeners();
  }

  /// DJモード：指を離したら確実に停止＆状態解除
  Future<void> releaseDjKey(String buttonId) async {
    _pressedDjButtonIds.remove(buttonId);
    _djKeyEndTimers.remove(buttonId)?.cancel();
    final player = _djKeyPlayers.remove(buttonId);
    if (player != null) {
      try {
        await player.stop();
      } catch (_) {}
      await player.dispose();
    }
    notifyListeners();
  }

  Future<void> _releaseAllDjKeys() async {
    _djPointerToButtonId.clear();
    final keys = <String>{
      ..._pressedDjButtonIds,
      ..._djKeyPlayers.keys,
    }.toList();
    for (final id in keys) {
      await releaseDjKey(id);
    }
  }

  /// ターンテーブル中央ボタン（針の上げ下げ）
  Future<void> toggleDeckNeedle(int deckIndex) async {
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    if (btn == null) return;
    await stopPreviewPlayback
