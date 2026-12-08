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
  dj, // DJモード（鍵盤なぞり再生・最大5同時・独立タブ・2ターンテーブル）
  soloAndBg, // ソロ＆BG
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
  bool dopagakiRandom; // ドパガキ機能（ランダム再生）の有無
  int? rangeStartMs; // ランダム再生時の開始位置
  int? rangeEndMs; // ランダム再生時の終了位置
  double volume; // 0.0〜1.0

  SoundButtonModel({
    required this.id,
    required this.labelId,
    required this.title,
    required this.filePath,
    this.durationMs,
    this.dopagakiRandom = true,
    this.rangeStartMs,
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
        dopagakiRandom: json['dopagakiRandom'] as bool? ?? true,
        rangeStartMs: json['rangeStartMs'] as int?,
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
  final List<String> backgroundTrackIds; // 最大4件

  LabelModel({
    required this.id,
    required this.name,
    this.isDjTab = false,
    this.gridColumns = 2,
    this.ownedCapacity = 4,
    List<SoundButtonModel>? buttons,
    List<String>? backgroundTrackIds,
  })  : buttons = buttons ?? [],
        backgroundTrackIds = backgroundTrackIds ?? [];

  /// 手元に残っている配置可能ボタン数
  int get remainingButtons =>
      max(0, ownedCapacity.clamp(0, MuseumController.maxButtonsPerTab) - buttons.length);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isDjTab': isDjTab,
        'gridColumns': gridColumns,
        'ownedCapacity': ownedCapacity,
        'buttons': buttons.map((b) => b.toJson()).toList(),
        'backgroundTrackIds': backgroundTrackIds,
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
        backgroundTrackIds: List<String>.from(json['backgroundTrackIds'] ?? []),
      );
}

class RevivalClipModel {
  final String id;
  String title;
  double volume; // 0.0〜1.0
  bool isNew; // 未再生なら true
  final int recordedBufferSec; // 録音バッファ秒数（最大60秒）
  final int startSec; // 切り抜き開始秒
  final int endSec; // 切り抜き終了秒（最大15秒幅）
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

/// 広告・課金処理の差し替え用フック（現状はアプリ内モック処理）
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
  static const int maxBackgroundTracks = 4;
  static const int maxRecordingBufferSec = 60;
  static const int maxClipDurationSec = 15;
  static const String _storageKey = 'dopagaki_museum_state_v5';

  final MonetizationGateway monetization;
  final Random _rng = Random();

  MuseumController({MonetizationGateway? monetization})
      : monetization = monetization ?? MockMonetizationGateway();

  final List<_ActivePlayback> _activePlaybacks = [];
  final Map<String, AudioPlayer> _djKeyPlayers = {};
  final Set<String> _pressedDjButtonIds = {};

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
  bool deckANeedleDown = false; // 中央再生/停止ボタン＝針の上げ下げ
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
  int recordedBufferSec = 0; // 61秒目で最初の1秒が消え、最大60秒維持
  Timer? _recordingTimer;
  String? _recordingSourceFilePath;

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

  bool isBackgroundTrack(String buttonId) =>
      currentLabel.backgroundTrackIds.contains(buttonId);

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
          .map((e) => PickedAudioCandidate.fromJson(Map<String, dynamic>.from(e)))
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

  /// 広告（ボタン4個所持）または購入（ボタン満20個所持）でタブを追加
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

  /// 残り0個のときに「30秒広告（+2個）」または「購入（満20個）」を適用
  Future<void> grantExtraButtonsForCurrentTab({required bool fullPurchase}) async {
    final lbl = currentLabel;
    final ok = fullPurchase
        ? await monetization.purchaseFullTabCapacity()
        : await monetization.showRewardedAdForExtraButtons();
    if (!ok) return;

    if (fullPurchase) {
      lbl.ownedCapacity = maxButtonsPerTab;
    } else {
      lbl.ownedCapacity =
          min(maxButtonsPerTab, lbl.ownedCapacity + 2).toInt();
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

  /// ボタン配置（残りボタンを1個消費）
  Future<bool> placeButtonInCurrentLabel({
    required PickedAudioCandidate candidate,
    required String title,
    required bool dopagakiRandom,
    int? rangeStartMs,
    int? rangeEndMs,
    required double volume,
  }) async {
    final lbl = currentLabel;
    if (lbl.remainingButtons <= 0 || lbl.buttons.length >= maxButtonsPerTab) {
      return false;
    }

    final trimmed = title.trim();
    final button = SoundButtonModel(
      id: 'btn_${DateTime.now().microsecondsSinceEpoch}',
      labelId: lbl.id,
      title: trimmed.isEmpty ? candidate.title : trimmed,
      filePath: candidate.filePath,
      durationMs: candidate.durationMs,
      dopagakiRandom: dopagakiRandom,
      rangeStartMs: rangeStartMs,
      rangeEndMs: rangeEndMs,
      volume: volume.clamp(0.0, 1.0),
    );

    lbl.buttons.add(button);
    await _saveToStorage();
    notifyListeners();
    return true;
  }

  /// DJモード以外での長押しドラッグ並べ替え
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

  /// ボタン設定の更新（名称・ドパガキ有無・範囲・音量）
  void updateButtonSettings(
    String buttonId, {
    required String title,
    required bool dopagakiRandom,
    int? rangeStartMs,
    int? rangeEndMs,
    required double volume,
  }) {
    for (final btn in allAvailableButtons) {
      if (btn.id == buttonId) {
        final trimmed = title.trim();
        if (trimmed.isNotEmpty) btn.title = trimmed;
        btn.dopagakiRandom = dopagakiRandom;
        btn.rangeStartMs = rangeStartMs;
        btn.rangeEndMs = rangeEndMs;
        btn.volume = volume.clamp(0.0, 1.0);
        break;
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
      lbl.backgroundTrackIds.remove(buttonId);
    }
    await _saveToStorage();
    notifyListeners();
  }

  /// ターンテーブル設定画面からのデッキA / B 割り当て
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
      if (bgIds.length >= maxBackgroundTracks) return;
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
    _recordingSourceFilePath = button.filePath;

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

      case PlayMode.dj:
      case PlayMode.revival:
        await _stopAllPlaybacks();
        await _playConfiguredButton(button, asBackground: false);
        _emitGlitch(button.id);
        break;
    }

    notifyListeners();
  }

  /// DJモード：鍵盤を押した瞬間に鳴らし始め、押している間は鳴り続ける（最大5同時）
  Future<void> pressDjKey(SoundButtonModel button) async {
    if (_pressedDjButtonIds.contains(button.id)) return;
    _recordingSourceFilePath = button.filePath;

    while (_pressedDjButtonIds.length >= maxConcurrentPlayers) {
      final oldestId = _pressedDjButtonIds.first;
      await releaseDjKey(oldestId);
    }

    _pressedDjButtonIds.add(button.id);
    await _pulseFeedback();
    _emitGlitch(button.id);

    final player = AudioPlayer();
    _djKeyPlayers[button.id] = player;

    final startMs = _resolveStartMs(button);
    try {
      await player.setFilePath(button.filePath);
      await player.setVolume(button.volume.clamp(0.0, 1.0));
      await player.setLoopMode(LoopMode.one);
      await player.seek(Duration(milliseconds: startMs));
      unawaited(player.play());
    } catch (_) {
      _djKeyPlayers.remove(button.id);
      await player.dispose();
    }
    notifyListeners();
  }

  /// DJモード：鍵盤から指を離したときに停止
  Future<void> releaseDjKey(String buttonId) async {
    _pressedDjButtonIds.remove(buttonId);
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
    final keys = List<String>.from(_pressedDjButtonIds);
    for (final id in keys) {
      await releaseDjKey(id);
    }
  }

  /// ターンテーブル中央ボタン（針の上げ下げ：再生中＝離しても再生継続、停止中＝離すと停止）
  Future<void> toggleDeckNeedle(int deckIndex) async {
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    if (btn == null) return;
    _recordingSourceFilePath = btn.filePath;
    await _pulseFeedback();

    final player = deckIndex == 0 ? _deckAPlayer : _deckBPlayer;
    final currentNeedleDown =
        deckIndex == 0 ? deckANeedleDown : deckBNeedleDown;

    if (currentNeedleDown) {
      // 針を上げる（停止）
      if (deckIndex == 0) {
        deckANeedleDown = false;
        _lastAngleA = null;
      } else {
        deckBNeedleDown = false;
        _lastAngleB = null;
      }
      try {
        await player.setSpeed(1.0);
        await player.pause();
      } catch (_) {}
    } else {
      // 針を落とす（再生）
      if (deckIndex == 0) {
        deckANeedleDown = true;
      } else {
        deckBNeedleDown = true;
      }
      final totalMs = btn.durationMs ?? player.duration?.inMilliseconds ?? 60000;
      final startMs = deckIndex == 0 ? deckAStartMs : deckBStartMs;
      final prog = deckIndex == 0 ? deckAProgress : deckBProgress;
      final seekMs = max(
        startMs,
        (totalMs * prog).round().clamp(0, max(0, totalMs - 200)),
      ).toInt();

      try {
        await player.setFilePath(btn.filePath);
        await player.setVolume(btn.volume.clamp(0.0, 1.0));
        await player.setSpeed(1.0);
        await player.seek(Duration(milliseconds: seekMs));
        unawaited(player.play());
      } catch (_) {}
      _emitGlitch(btn.id);
    }
    notifyListeners();
  }

  /// ターンテーブル円周タッチ開始
  void onTurntablePointerDown(int deckIndex, Offset localPos, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final angle = atan2(localPos.dy - center.dy, localPos.dx - center.dx);
    if (deckIndex == 0) {
      _lastAngleA = angle;
    } else {
      _lastAngleB = angle;
    }
  }

  /// ターンテーブル円周回転：時計回り＝早送り、反時計回り＝巻き戻し（針が落ちていれば回している最中も音が鳴る）
  Future<void> onTurntablePointerMove(
    int deckIndex,
    Offset localPos,
    Size size,
  ) async {
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    if (btn == null) return;
    _recordingSourceFilePath = btn.filePath;

    final center = Offset(size.width / 2, size.height / 2);
    final angle = atan2(localPos.dy - center.dy, localPos.dx - center.dx);
    final prev = deckIndex == 0 ? _lastAngleA : _lastAngleB;
    if (prev == null) {
      if (deckIndex == 0) {
        _lastAngleA = angle;
      } else {
        _lastAngleB = angle;
      }
      return;
    }

    // -pi..pi 折り返し補正
    double deltaAngle = angle - prev;
    if (deltaAngle > pi) deltaAngle -= 2 * pi;
    if (deltaAngle < -pi) deltaAngle += 2 * pi;

    if (deckIndex == 0) {
      _lastAngleA = angle;
    } else {
      _lastAngleB = angle;
    }

    final sens = deckIndex == 0 ? deckASensitivity : deckBSensitivity;
    final player = deckIndex == 0 ? _deckAPlayer : _deckBPlayer;
    final needleDown = deckIndex == 0 ? deckANeedleDown : deckBNeedleDown;
    final totalMs = btn.durationMs ?? player.duration?.inMilliseconds ?? 60000;
    if (totalMs <= 0) return;

    final currentProg = deckIndex == 0 ? deckAProgress : deckBProgress;
    // 時計回り（deltaAngle > 0）で早送り、反時計回り（deltaAngle < 0）で巻き戻し
    final nextProg =
        (currentProg + (deltaAngle / (2 * pi)) * sens).clamp(0.0, 1.0).toDouble();

    if (deckIndex == 0) {
      deckAProgress = nextProg;
    } else {
      deckBProgress = nextProg;
    }

    final seekMs =
        (totalMs * nextProg).round().clamp(0, max(0, totalMs - 100)).toInt();

    if (needleDown) {
      try {
        if (player.audioSource == null) {
          await player.setFilePath(btn.filePath);
        }
        await player.setVolume(btn.volume.clamp(0.0, 1.0));
        // レコードを手動で回しているような高速スクラブ再生
        await player.setSpeed(deltaAngle >= 0 ? 1.85 : 1.55);
        await player.seek(Duration(milliseconds: seekMs));
        if (!player.playing) {
          unawaited(player.play());
        }
      } catch (_) {}
    }

    notifyListeners();
  }

  /// 指を離したとき：針が落ちていれば通常再生速度に戻して継続、針が上がっていれば停止のまま
  Future<void> onTurntablePointerUp(int deckIndex) async {
    final player = deckIndex == 0 ? _deckAPlayer : _deckBPlayer;
    final needleDown = deckIndex == 0 ? deckANeedleDown : deckBNeedleDown;
    if (deckIndex == 0) {
      _lastAngleA = null;
    } else {
      _lastAngleB = null;
    }

    try {
      await player.setSpeed(1.0);
      if (!needleDown) {
        await player.pause();
      }
    } catch (_) {}
    notifyListeners();
  }

  /// ターンテーブルダブルタップ設定（開始位置・終了位置・操作感度）
  Future<void> updateDeckConfig(
    int deckIndex, {
    required int startMs,
    int? endMs,
    required double sensitivity,
  }) async {
    final clampedSens = sensitivity.clamp(0.5, 3.0).toDouble();
    final btn = deckIndex == 0 ? deckAButton : deckBButton;
    final totalMs = btn?.durationMs ?? 60000;
    final safeStart = startMs.clamp(0, max(0, totalMs - 500)).toInt();
    final safeEnd = endMs != null
        ? endMs.clamp(safeStart + 500, max(safeStart + 500, totalMs)).toInt()
        : null;

    if (deckIndex == 0) {
      deckAStartMs = safeStart;
      deckAEndMs = safeEnd;
      deckASensitivity = clampedSens;
      deckAProgress =
          totalMs > 0 ? (safeStart / totalMs).clamp(0.0, 1.0).toDouble() : 0.0;
    } else {
      deckBStartMs = safeStart;
      deckBEndMs = safeEnd;
      deckBSensitivity = clampedSens;
      deckBProgress =
          totalMs > 0 ? (safeStart / totalMs).clamp(0.0, 1.0).toDouble() : 0.0;
    }

    await _saveToStorage();
    notifyListeners();
  }

  /// リバイバル録音（他モード共通）：最大60秒連続録音（61秒目で最古1秒を押し出し）
  bool toggleBufferRecording() {
    if (currentMode == PlayMode.revival) return isRecordingBuffer;

    if (!isRecordingBuffer) {
      isRecordingBuffer = true;
      recordedBufferSec = 0;
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        // 61秒目で最初の1秒が消え、最大60秒の最新バッファを維持
        recordedBufferSec =
            min(maxRecordingBufferSec, recordedBufferSec + 1).toInt();
        notifyListeners();
      });
      notifyListeners();
      return true;
    } else {
      _recordingTimer?.cancel();
      _recordingTimer = null;
      isRecordingBuffer = false;
      notifyListeners();
      return false;
    }
  }

  /// 録音した60秒の中から範囲指定して最大15秒を切り抜き保存（同一画面で複数保存可）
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
      sourceFilePath: _recordingSourceFilePath ??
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

  /// リバイバルモードのボタン再生（タップで再生、再生するとNEWマークが消える）
  Future<void> playRevivalClip(RevivalClipModel clip) async {
    await stopAllPlayback();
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
        isBackground: false,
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
    deckANeedleDown = false;
    deckBNeedleDown = false;
    _lastAngleA = null;
    _lastAngleB = null;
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
      _recordingSourceFilePath = btn.filePath;
      await _stopAllPlaybacks();
      await _playConfiguredButton(btn, asBackground: false);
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
    final startBound = (button.rangeStartMs ?? 0).clamp(0, max(0, total - 500)).toInt();
    final endBound = (button.rangeEndMs ?? total)
        .clamp(startBound + 500, max(startBound + 500, total))
        .toInt();
    final span = max(1, endBound - startBound);

    if (button.dopagakiRandom) {
      return startBound + _rng.nextInt(span);
    }
    return 0;
  }

  Future<void> _playConfiguredButton(
    SoundButtonModel button, {
    required bool asBackground,
    bool loop = false,
  }) async {
    final startMs = _resolveStartMs(button);
    int? maxPlayMs;
    if (button.dopagakiRandom && button.rangeEndMs != null && button.rangeEndMs! > startMs) {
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
      isBackground: asBackground,
      startMs: startMs,
    );

    try {
      await player.setFilePath(button.filePath);
      await player.setVolume(button.volume.clamp(0.0, 1.0));
      if (loop) {
        await player.setLoopMode(LoopMode.one);
      }
      await player.seek(Duration(milliseconds: startMs));
      _activePlaybacks.add(playback);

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
        await Vibration.vibrate(duration: 25);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _stopAutoTimer();
    _recordingTimer?.cancel();
    _revivalTimer?.cancel();
    for (final p in _activePlaybacks) {
      p.stopTimer?.cancel();
      p.player.dispose();
    }
    for (final p in _djKeyPlayers.values) {
      p.dispose();
    }
    _deckAPlayer.dispose();
    _deckBPlayer.dispose();
    super.dispose();
  }
}
