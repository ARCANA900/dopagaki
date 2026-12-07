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

  // --- ラベル操作 ---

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

  // --- ボタン枠拡張・音楽登録・長押し編集 ---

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
      final dur = await probePlayer.setFilePath
