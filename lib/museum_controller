import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

enum PlayMode {
  single,
  multi,
  autoTimer,
  dj,
  revival,
  concert,
}

enum AutoTimerPattern {
  random,
  sequential,
  singleRepeat,
}

enum DjButtonPlayType {
  hold,
  timed,
}

enum CostumeCategory {
  voice,
  song,
}
enum AppLanguage {
  ja,
  en,
  zh,
}

enum ZhVariant {
  zhCn,
  zhTw,
}

class CostumeAnimalTabInfo {
  final String animalId;
  final String label;

  const CostumeAnimalTabInfo({
    required this.animalId,
    required this.label,
  });
}

class CostumeItemModel {
  final String id;
  final String animalId;
  final String animalLabel;
  final CostumeCategory category;
  final String title;
  final String assetPath;
  final String normalAssetPath;
  final String activeAssetPath;
  final int priceYen;
  final int defaultStartMs;
  final int? defaultEndMs;

  const CostumeItemModel({
    required this.id,
    required this.animalId,
    required this.animalLabel,
    required this.category,
    required this.title,
    required this.assetPath,
    required this.normalAssetPath,
    required this.activeAssetPath,
    required this.priceYen,
    this.defaultStartMs = 0,
    this.defaultEndMs,
  });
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
  bool dopagakiRandom;
  int rangeStartMs;
  int? rangeEndMs;
  double volume;
  DjButtonPlayType djPlayType;
  int djTouchDurationMs;
  final String? costumeId;
  final String? normalAssetPath;
  final String? activeAssetPath;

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
    this.costumeId,
    this.normalAssetPath,
    this.activeAssetPath,
  });

  bool get isCostumeLocked => costumeId != null && costumeId!.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelId': labelId,
        'title': title,
        'filePath': filePath,
        'durationMs': durationMs,
        'isAsset': isAsset,
        'dopagakiRandom': isCostumeLocked ? false : dopagakiRandom,
        'rangeStartMs': rangeStartMs,
        'rangeEndMs': rangeEndMs,
        'volume': volume,
        'djPlayType': djPlayType.name,
        'djTouchDurationMs': djTouchDurationMs,
        'costumeId': costumeId,
        'normalAssetPath': normalAssetPath,
        'activeAssetPath': activeAssetPath,
      };

  factory SoundButtonModel.fromJson(Map<String, dynamic> json) {
    final playTypeName = json['djPlayType'] as String?;
    final parsedPlayType = DjButtonPlayType.values.firstWhere(
      (e) => e.name == playTypeName,
      orElse: () => DjButtonPlayType.hold,
    );
    final costumeId = json['costumeId'] as String?;
    final locked = costumeId != null && costumeId.isNotEmpty;
    return SoundButtonModel(
      id: json['id'] as String,
      labelId: json['labelId'] as String,
      title: json['title'] as String,
      filePath: json['filePath'] as String,
      durationMs: json['durationMs'] as int?,
      isAsset: json['isAsset'] as bool? ?? false,
      dopagakiRandom: locked ? false : (json['dopagakiRandom'] as bool? ?? false),
      rangeStartMs: max<int>(0, json['rangeStartMs'] as int? ?? 0),
      rangeEndMs: json['rangeEndMs'] as int?,
      volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      djPlayType: parsedPlayType,
      djTouchDurationMs: max<int>(100, json['djTouchDurationMs'] as int? ?? 1500),
      costumeId: costumeId,
      normalAssetPath: json['normalAssetPath'] as String?,
      activeAssetPath: json['activeAssetPath'] as String?,
    );
  }
}

class LabelModel {
  final String id;
  String name;
  final bool isDjTab;
  int gridColumns;
  int ownedCapacity;
  final List<SoundButtonModel> buttons;

  LabelModel({
    required this.id,
    required this.name,
    this.isDjTab = false,
    this.gridColumns = 2,
    this.ownedCapacity = 4,
    List<SoundButtonModel>? buttons,
  }) : buttons = buttons ?? [];

  int get remainingButtons => max<int>(
        0,
        ownedCapacity.clamp(0, MuseumController.maxButtonsPerTab).toInt() -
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
        ownedCapacity: (json['ownedCapacity'] as int? ?? 4).clamp(0, 20).toInt(),
        buttons: ((json['buttons'] as List?) ?? [])
            .map((e) => SoundButtonModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class RecordedAudioEvent {
  final String title;
  final String filePath;
  final bool isAsset;
  final int sourceStartMs;
  final int durationMs;
  final double volume;
  final int recordedAtOffsetMs;

  RecordedAudioEvent({
    required this.title,
    required this.filePath,
    required this.isAsset,
    required this.sourceStartMs,
    required this.durationMs,
    required this.volume,
    required this.recordedAtOffsetMs,
  });

  int get recordedEndOffsetMs => recordedAtOffsetMs + max<int>(100, durationMs);

  Map<String, dynamic> toJson() => {
        'title': title,
        'filePath': filePath,
        'isAsset': isAsset,
        'sourceStartMs': sourceStartMs,
        'durationMs': durationMs,
        'volume': volume,
        'recordedAtOffsetMs': recordedAtOffsetMs,
      };

  factory RecordedAudioEvent.fromJson(Map<String, dynamic> json) {
    final legacyStart = json['startMs'] as int?;
    final legacyEnd = json['endMs'] as int?;
    final resolvedSourceStart = json['sourceStartMs'] as int? ?? legacyStart ?? 0;
    final resolvedDur = json['durationMs'] as int? ??
        (legacyEnd != null && legacyStart != null
            ? max<int>(100, legacyEnd - legacyStart)
            : 1000);
    return RecordedAudioEvent(
      title: json['title'] as String? ?? '音源',
      filePath: json['filePath'] as String? ?? '',
      isAsset: json['isAsset'] as bool? ?? false,
      sourceStartMs: max<int>(0, resolvedSourceStart),
      durationMs: max<int>(100, resolvedDur),
      volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      recordedAtOffsetMs: max<int>(0, json['recordedAtOffsetMs'] as int? ?? 0),
    );
  }
}

class RevivalClipSegment {
  final String filePath;
  final bool isAsset;
  final int sourceStartMs;
  final int playDurationMs;
  final int relativeOffsetMs;
  final double volume;

  RevivalClipSegment({
    required this.filePath,
    required this.isAsset,
    required this.sourceStartMs,
    required this.playDurationMs,
    required this.relativeOffsetMs,
    required this.volume,
  });

  Map<String, dynamic> toJson() => {
        'filePath': filePath,
        'isAsset': isAsset,
        'sourceStartMs': sourceStartMs,
        'playDurationMs': playDurationMs,
        'relativeOffsetMs': relativeOffsetMs,
        'volume': volume,
      };

  factory RevivalClipSegment.fromJson(Map<String, dynamic> json) =>
      RevivalClipSegment(
        filePath: json['filePath'] as String? ?? '',
        isAsset: json['isAsset'] as bool? ?? false,
        sourceStartMs: max<int>(0, json['sourceStartMs'] as int? ?? 0),
        playDurationMs: max<int>(100, json['playDurationMs'] as int? ?? 500),
        relativeOffsetMs: max<int>(0, json['relativeOffsetMs'] as int? ?? 0),
        volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      );
}

class RevivalClipModel {
  final String id;
  String title;
  String tabId;
  double volume;
  bool isNew;
  final int totalDurationMs;
  final List<RevivalClipSegment> segments;

  RevivalClipModel({
    required this.id,
    required this.title,
    this.tabId = 'lbl_rev_1',
    this.volume = 1.0,
    this.isNew = true,
    required this.totalDurationMs,
    required this.segments,
  });

  int get durationMs => max<int>(
        500,
        min<int>(MuseumController.maxClipDurationSec * 1000, totalDurationMs),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'tabId': tabId,
        'volume': volume,
        'isNew': isNew,
        'totalDurationMs': totalDurationMs,
        'segments': segments.map((s) => s.toJson()).toList(),
      };

  factory RevivalClipModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackTabId = 'lbl_rev_1',
  }) {
    final rawTabId = json['tabId'] as String?;
    final resolvedTabId =
        (rawTabId != null && rawTabId.isNotEmpty) ? rawTabId : fallbackTabId;
    final rawSegments = (json['segments'] as List?) ?? [];
    if (rawSegments.isNotEmpty) {
      final segs = rawSegments
          .map((e) => RevivalClipSegment.fromJson(Map<String, dynamic>.from(e)))
          .where((s) => s.filePath.isNotEmpty)
          .toList();
      final totalMs = json['totalDurationMs'] as int? ??
          segs.fold<int>(
            500,
            (prev, s) => max<int>(prev, s.relativeOffsetMs + s.playDurationMs),
          );
      return RevivalClipModel(
        id: json['id'] as String,
        title: json['title'] as String? ?? '無題のクリップ',
        tabId: resolvedTabId,
        volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
        isNew: json['isNew'] as bool? ?? false,
        totalDurationMs: max<int>(500, totalMs),
        segments: segs,
      );
    }

    final legacyStartMs = json['startMs'] as int? ?? 0;
    final legacyEndMs = json['endMs'] as int? ?? (legacyStartMs + 1500);
    final legacyPath = json['sourceFilePath'] as String? ?? '';
    final legacyIsAsset = json['isAsset'] as bool? ?? false;
    final dur = max<int>(500, legacyEndMs - legacyStartMs);
    return RevivalClipModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '無題のクリップ',
      tabId: resolvedTabId,
      volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      isNew: json['isNew'] as bool? ?? false,
      totalDurationMs: dur,
      segments: legacyPath.isEmpty
          ? []
          : [
              RevivalClipSegment(
                filePath: legacyPath,
                isAsset: legacyIsAsset,
                sourceStartMs: legacyStartMs,
                playDurationMs: dur,
                relativeOffsetMs: 0,
                volume: 1.0,
              ),
            ],
    );
  }
}

class _ActivePlayback {
  final AudioPlayer player;
  final String buttonId;
  final int startMs;
  final int? recordedEventIndex;
  Timer? stopTimer;

  _ActivePlayback({
    required this.player,
    required this.buttonId,
    required this.startMs,
    this.recordedEventIndex,
    this.stopTimer,
  });
}

class _ActiveDjTimedSession {
  final String sessionId;
  final String buttonId;
  final AudioPlayer player;
  final int? recordedEventIndex;
  Timer? stopTimer;

  _ActiveDjTimedSession({
    required this.sessionId,
    required this.buttonId,
    required this.player,
    this.recordedEventIndex,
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
  static const int maxRevivalClipsPerTab = 12;
  static const int maxDailyPreviewsPerItem = 3;
  static const String _storageKey = 'dopagaki_museum_state_v14';
  static const List<String> _legacyStorageKeys = [
    'dopagaki_museum_state_v13',
  ];

  static final RegExp _closedTagPattern = RegExp(r'#[^#\r\n]+#');
  static final RegExp _catTagPattern = RegExp(r'#ねこ#');

  static String formatTabDisplayName(String rawName) {
    return rawName.replaceAll(_closedTagPattern, '');
  }

  static bool hasCatBackgroundTag(String rawName) {
    return _catTagPattern.hasMatch(rawName);
  }

  static const List<CostumeAnimalTabInfo> staticShopAnimalTabs = [
    CostumeAnimalTabInfo(animalId: 'cat', label: 'ねこ'),
  ];

  static final List<CostumeItemModel> catalogCostumes = [
    ...List.generate(10, (i) {
      final numStr = (i + 1).toString().padLeft(2, '0');
      final ext = ((i + 1) >= 6 && (i + 1) <= 9) ? 'wav' : 'mp3';
      return CostumeItemModel(
        id: 'cat_voice_$numStr',
        animalId: 'cat',
        animalLabel: 'ねこ',
        category: CostumeCategory.voice,
        title: 'ねこボイス $numStr',
        assetPath: 'assets/audio/cat/cat_voice_$numStr.$ext',
        normalAssetPath: 'assets/images/button_red_normal_cat.png',
        activeAssetPath: 'assets/images/button_red_active_cat.gif',
        priceYen: 0,
        defaultStartMs: 0,
        defaultEndMs: null,
      );
    }),
    ...List.generate(10, (i) {
      final numStr = (i + 1).toString().padLeft(2, '0');
      return CostumeItemModel(
        id: 'cat_song_$numStr',
        animalId: 'cat',
        animalLabel: 'ねこ',
        category: CostumeCategory.song,
        title: 'ねこソング $numStr',
        assetPath: 'assets/audio/cat/cat_song_$numStr.mp3',
        normalAssetPath: 'assets/images/button_red_normal_cat.png',
        activeAssetPath: 'assets/images/button_red_active_cat2.gif',
        priceYen: 0,
        defaultStartMs: 0,
        defaultEndMs: null,
      );
    }),
  ];

  final MonetizationGateway monetization;
  final Random _rng = Random();

  MuseumController({MonetizationGateway? monetization})
      : monetization = monetization ?? MockMonetizationGateway();

  final List<_ActivePlayback> _activePlaybacks = [];
  final Map<String, AudioPlayer> _djKeyPlayers = {};
  final Map<String, int> _djKeyRecordIndex = {};
  final Map<String, AudioPlayer> _djPreloadedPlayers = {};
  final Set<String> _djPreloadingIds = {};
  final Map<String, Timer> _djKeyEndTimers = {};
  final Map<int, String> _djPointerToButtonId = {};
  final Set<String> _pressedDjButtonIds = {};
  final List<_ActiveDjTimedSession> _djTimedSessions = [];

  final AudioPlayer _previewPlayer = AudioPlayer();
  Timer? _previewStopTimer;
  String? _previewingItemId;

  final List<Timer> _timelineTimers = [];
  final List<AudioPlayer> _timelinePlayers = [];

  final List<PickedAudioCandidate> audioLibrary = [];
  late List<LabelModel> standardLabels;
  late String activeStandardLabelId;
  late List<LabelModel> djLabels;
  late String activeDjLabelId;
  late List<LabelModel> revivalLabels;
  late String activeRevivalLabelId;

  final Set<String> ownedCostumeIds = {};
  bool showOwnedCostumesOnly = false;
  AppLanguage appLanguage = AppLanguage.ja;
  ZhVariant zhVariant = ZhVariant.zhCn;

  String get localeCode {
    switch (appLanguage) {
      case AppLanguage.ja:
        return 'ja';
      case AppLanguage.en:
        return 'en';
      case AppLanguage.zh:
        return zhVariant == ZhVariant.zhTw ? 'zh_TW' : 'zh_CN';
    }
  }

  Future<void> cycleStartupLanguage() async {
    if (appLanguage == AppLanguage.ja) {
      appLanguage = AppLanguage.en;
    } else if (appLanguage == AppLanguage.en) {
      appLanguage = AppLanguage.zh;
      // Default to zh_CN when switching to zh if not explicitly picked
      zhVariant = ZhVariant.zhCn;
    } else {
      appLanguage = AppLanguage.ja;
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> setZhVariant(ZhVariant variant) async {
    appLanguage = AppLanguage.zh;
    zhVariant = variant;
    await _saveToStorage();
    notifyListeners();
  }

  String get defaultStandardTabName {
    switch (localeCode) {
      case 'en':
        return 'Main Exhibit';
      case 'zh_CN':
        return '主展厅';
      case 'zh_TW':
        return '主展廳';
      default:
        return 'メイン展示';
    }
  }

  String get defaultDjTabName {
    switch (localeCode) {
      case 'en':
        return 'DJ Floor 1';
      case 'zh_CN':
        return 'DJ舞台1';
      case 'zh_TW':
        return 'DJ舞台1';
      default:
        return 'DJフロア1';
    }
  }

  String defaultRevivalTabName(int index) {
    switch (localeCode) {
      case 'en':
        return 'Revival $index';
      case 'zh_CN':
        return '回忆$index';
      case 'zh_TW':
        return '回憶$index';
      default:
        return 'リバイバル$index';
    }
  }

  String defaultClipName(int index) {
    switch (localeCode) {
      case 'en':
        return 'Miracle Clip $index';
      case 'zh_CN':
        return '奇迹剪辑 $index';
      case 'zh_TW':
        return '奇蹟剪輯 $index';
      default:
        return '奇跡の切り抜き $index';
    }
  }

  String get untitledAudioName {
    switch (localeCode) {
      case 'en':
        return 'Untitled Audio';
      case 'zh_CN':
        return '未命名音频';
      case 'zh_TW':
        return '未命名音訊';
      default:
        return '無題の音源';
    }
  }

  String get filePathErrorMessage {
    switch (localeCode) {
      case 'en':
        return 'Could not retrieve file path';
      case 'zh_CN':
        return '无法获取文件路径';
      case 'zh_TW':
        return '無法取得檔案路徑';
      default:
        return 'ファイルパスを取得できませんでした';
    }
  }

  String localizedCostumeTitle(CostumeItemModel item) {
    final parts = item.id.split('_');
    final numStr = parts.isNotEmpty ? parts.last : '';
    if (item.category == CostumeCategory.voice) {
      switch (localeCode) {
        case 'en':
          return 'Cat Voice $numStr';
        case 'zh_CN':
          return '猫咪语音 $numStr';
        case 'zh_TW':
          return '貓咪語音 $numStr';
        default:
          return item.title;
      }
    } else {
      switch (localeCode) {
        case 'en':
          return 'Cat Song $numStr';
        case 'zh_CN':
          return '猫咪歌曲 $numStr';
        case 'zh_TW':
          return '貓咪歌曲 $numStr';
        default:
          return item.title;
      }
    }
  }

  String localizedAnimalLabel(String animalId, String fallback) {
    if (animalId == 'cat') {
      switch (localeCode) {
        case 'en':
          return 'Cat';
        case 'zh_CN':
          return '猫咪';
        case 'zh_TW':
          return '貓咪';
        default:
          return 'ねこ';
      }
    }
    return fallback;
  }
  String _previewDateKey = _todayDateKey();
  final Map<String, int> _dailyPreviewCounts = {};

  PlayMode currentMode = PlayMode.single;
  AutoTimerPattern autoTimerPattern = AutoTimerPattern.random;
  String? _lastPlayedButtonId;
  String? _repeatTargetButtonId;
  int _sequentialNextIndex = 0;

  int autoIntervalSec = 30;
  bool isFullScreen = false;

  bool isSelectionDeleteMode = false;
  final Set<String> _selectedDeleteIds = {};

  bool isRecordingBuffer = false;
  int recordedBufferSec = 0;
  Timer? _recordingTimer;
  DateTime? _recordingStartedAt;
  DateTime? _recordingEndedAt;
  final List<RecordedAudioEvent> _recordedEvents = [];

  final List<RevivalClipModel> revivalClips = [];
  String? playingRevivalClipId;
  Timer? _revivalTimer;

  Timer? _autoTimer;
  int glitchNonce = 0;
  String? lastGlitchedButtonId;

  String? get previewingItemId => _previewingItemId;
  int get selectedDeleteCount => _selectedDeleteIds.length;
  bool isItemSelectedForDelete(String id) => _selectedDeleteIds.contains(id);

  static String _todayDateKey() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _ensureTodayPreviewBucket() {
    final today = _todayDateKey();
    if (_previewDateKey != today) {
      _previewDateKey = today;
      _dailyPreviewCounts.clear();
    }
  }

  int todayPreviewCount(String costumeId) {
    _ensureTodayPreviewBucket();
    return _dailyPreviewCounts[costumeId] ?? 0;
  }

  int remainingPreviewCount(String costumeId) {
    return max<int>(0, maxDailyPreviewsPerItem - todayPreviewCount(costumeId));
  }

  bool isCostumeOwned(String costumeId) => ownedCostumeIds.contains(costumeId);

  bool get hasAnyOwnedCostume => ownedCostumeIds.isNotEmpty;

  List<CostumeAnimalTabInfo> get shopAnimalTabs =>
      MuseumController.staticShopAnimalTabs;

  List<CostumeItemModel> shopItemsForAnimal(
    String animalId, {
    CostumeCategory? category,
  }) {
    return catalogCostumes.where((item) {
      if (item.animalId != animalId) return false;
      if (category != null && item.category != category) return false;
      return true;
    }).toList();
  }

  List<CostumeAnimalTabInfo> get ownedCostumeAnimals {
    final seen = <String>{};
    final result = <CostumeAnimalTabInfo>[];
    for (final item in catalogCostumes) {
      if (!ownedCostumeIds.contains(item.id)) continue;
      if (seen.add(item.animalId)) {
        result.add(
          CostumeAnimalTabInfo(
            animalId: item.animalId,
            label: item.animalLabel,
          ),
        );
      }
    }
    return result;
  }

  List<CostumeItemModel> ownedCostumesSorted({
    required String animalId,
    CostumeCategory? category,
  }) {
    final list = catalogCostumes.where((item) {
      if (!ownedCostumeIds.contains(item.id)) return false;
      if (item.animalId != animalId) return false;
      if (category != null && item.category != category) return false;
      return true;
    }).toList();
    list.sort((a, b) => a.title.compareTo(b.title));
    return list;
  }

  PickedAudioCandidate candidateFromCostume(CostumeItemModel costume) {
    return PickedAudioCandidate(
      title: costume.title,
      filePath: costume.assetPath,
      durationMs: costume.defaultEndMs,
      isAsset: true,
    );
  }

  Future<bool> onShopCatButtonPressed(CostumeItemModel item) async {
    _ensureTodayPreviewBucket();
    await stopAllPlayback();

    final currentCount = _dailyPreviewCounts[item.id] ?? 0;
    if (currentCount >= maxDailyPreviewsPerItem) {
      return false;
    }

    _dailyPreviewCounts[item.id] = currentCount + 1;
    _previewingItemId = item.id;
    _emitGlitch(item.id);
    unawaited(_pulseFeedback());
    await _saveToStorage();
    notifyListeners();

    await previewAudio(
      filePath: item.assetPath,
      isAsset: true,
      seekMs: item.defaultStartMs,
      volume: 1.0,
      durationMs: 3000,
      itemId: item.id,
    );
    return true;
  }

  Future<void> previewCostumeItem(CostumeItemModel item) async {
    await onShopCatButtonPressed(item);
  }

  Future<void> startHoldCostumePreview(CostumeItemModel item) async {
    await stopAllPlayback();
    _previewStopTimer?.cancel();
    _previewStopTimer = null;
    _previewingItemId = item.id;
    _emitGlitch(item.id);
    unawaited(_pulseFeedback());
    try {
      await _previewPlayer.stop();
      await _setAudioSource(
        _previewPlayer,
        filePath: item.assetPath,
        isAsset: true,
      );
      await _previewPlayer.setVolume(1.0);
      await _previewPlayer.setLoopMode(LoopMode.one);
      await _previewPlayer.seek(
        Duration(milliseconds: max<int>(0, item.defaultStartMs)),
      );
      notifyListeners();
      unawaited(_previewPlayer.play());
    } catch (_) {
      _previewingItemId = null;
      notifyListeners();
    }
  }

  Future<void> stopHoldCostumePreview() async {
    await stopPreviewPlayback();
  }

  Future<void> setShowOwnedCostumesOnly(bool value) async {
    if (showOwnedCostumesOnly == value) return;
    showOwnedCostumesOnly = value;
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> purchaseCostumeItem(String costumeId) async {
    final exists = catalogCostumes.any((c) => c.id == costumeId);
    if (!exists) return;
    ownedCostumeIds.add(costumeId);
    await _saveToStorage();
    notifyListeners();
  }

  String get activeBackgroundAssetPath {
    if (hasCatBackgroundTag(currentLabel.name)) {
      return 'assets/images/bg_cat.png';
    }
    return 'assets/images/bg_main.png';
  }

  void _applyDefaultTabs() {
    const stdId = 'lbl_std_1';
    const djId = 'lbl_dj_1';
    const revId = 'lbl_rev_1';
    standardLabels = [
      LabelModel(
        id: stdId,
        name: defaultStandardTabName,
        isDjTab: false,
        ownedCapacity: defaultOwnedPerTab,
        buttons: [],
      ),
    ];
    activeStandardLabelId = stdId;

    djLabels = [
      LabelModel(
        id: djId,
        name: defaultDjTabName,
        isDjTab: true,
        ownedCapacity: defaultOwnedPerTab,
        buttons: [],
      ),
    ];
    activeDjLabelId = djId;

    revivalLabels = [
      LabelModel(
        id: revId,
        name: defaultRevivalTabName(1),
        isDjTab: false,
        ownedCapacity: maxRevivalClipsPerTab,
        buttons: [],
      ),
    ];
    activeRevivalLabelId = revId;
  }

  LabelModel get currentLabel {
    if (currentMode == PlayMode.dj) {
      return djLabels.firstWhere(
        (l) => l.id == activeDjLabelId,
        orElse: () => djLabels.first,
      );
    }
    if (currentMode == PlayMode.revival) {
      return revivalLabels.firstWhere(
        (l) => l.id == activeRevivalLabelId,
        orElse: () => revivalLabels.first,
      );
    }
    return standardLabels.firstWhere(
      (l) => l.id == activeStandardLabelId,
      orElse: () => standardLabels.first,
    );
  }

  List<LabelModel> get visibleTabs {
    if (currentMode == PlayMode.dj) return djLabels;
    if (currentMode == PlayMode.revival) return revivalLabels;
    return standardLabels;
  }

  List<RevivalClipModel> clipsForRevivalTab(String tabId) {
    return revivalClips.where((c) => c.tabId == tabId).toList();
  }

  List<RevivalClipModel> get currentRevivalClips {
    return clipsForRevivalTab(currentLabel.id);
  }

  bool isRevivalTabFull(String tabId) {
    return clipsForRevivalTab(tabId).length >= maxRevivalClipsPerTab;
  }

  LabelModel? firstAvailableRevivalTab() {
    for (final tab in revivalLabels) {
      if (!isRevivalTabFull(tab.id)) {
        return tab;
      }
    }
    return null;
  }

  bool get areAllRevivalTabsFull => firstAvailableRevivalTab() == null;

  Future<LabelModel?> purchaseNewRevivalTab({String? name}) async {
    if (isSelectionDeleteMode) return null;
    final ok = await monetization.purchaseFullNewTab();
    if (!ok) return null;
    final nextIndex = revivalLabels.length + 1;
    final rawName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : defaultRevivalTabName(nextIndex);
    final newId = 'lbl_rev_${DateTime.now().microsecondsSinceEpoch}';
    final newTab = LabelModel(
      id: newId,
      name: rawName,
      isDjTab: false,
      ownedCapacity: maxRevivalClipsPerTab,
      buttons: [],
    );
    revivalLabels.add(newTab);
    activeRevivalLabelId = newId;
    await _saveToStorage();
    notifyListeners();
    return newTab;
  }

  List<SoundButtonModel> get allAvailableButtons => [
        for (final l in [...standardLabels, ...djLabels]) ...l.buttons,
      ];

  List<RecordedAudioEvent> get recordedEvents =>
      List<RecordedAudioEvent>.unmodifiable(_recordedEvents);

  int get totalRecordedTimelineMs {
    if (_recordedEvents.isEmpty) return 0;
    final maxEventEnd = _recordedEvents.fold<int>(
      0,
      (prev, e) => max<int>(prev, e.recordedEndOffsetMs),
    );
    int recordedSpanMs = recordedBufferSec * 1000;
    if (_recordingStartedAt != null && _recordingEndedAt != null) {
      recordedSpanMs = max<int>(
        recordedSpanMs,
        _recordingEndedAt!.difference(_recordingStartedAt!).inMilliseconds,
      );
    }
    return min<int>(
      maxRecordingBufferSec * 1000,
      max<int>(500, max<int>(maxEventEnd, recordedSpanMs)),
    );
  }

  List<String> get activeButtonIds {
    final ids = <String>{
      ..._activePlaybacks.map((p) => p.buttonId),
      ..._pressedDjButtonIds,
      ..._djTimedSessions.map((s) => s.buttonId),
      if (_previewingItemId != null) _previewingItemId!,
    };
    return ids.toList();
  }

  Future<void> init() async {
    _applyDefaultTabs();
    _ensureTodayPreviewBucket();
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
      String? raw = prefs.getString(_storageKey);
      if (raw == null) {
        for (final legacyKey in _legacyStorageKeys) {
          raw = prefs.getString(legacyKey);
          if (raw != null) break;
        }
      }
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;

      final loadedLib = ((data['audioLibrary'] as List?) ?? [])
          .map(
            (e) =>
                PickedAudioCandidate.fromJson(Map<String, dynamic>.from(e)),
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

      final loadedRev = ((data['revivalLabels'] as List?) ?? [])
          .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loadedRev.isNotEmpty) {
        revivalLabels = loadedRev;
        activeRevivalLabelId =
            data['activeRevivalLabelId'] as String? ?? revivalLabels.first.id;
        if (!revivalLabels.any((l) => l.id == activeRevivalLabelId)) {
          activeRevivalLabelId = revivalLabels.first.id;
        }
      }

      final fallbackRevTabId = revivalLabels.first.id;
      final loadedClips = ((data['revivalClips'] as List?) ?? [])
          .map(
            (e) => RevivalClipModel.fromJson(
              Map<String, dynamic>.from(e),
              fallbackTabId: fallbackRevTabId,
            ),
          )
          .where((c) => c.segments.isNotEmpty)
          .toList();
      revivalClips
        ..clear()
        ..addAll(loadedClips);

      final loadedOwned = ((data['ownedCostumeIds'] as List?) ?? [])
          .map((e) => e.toString())
          .where((id) => id.isNotEmpty)
          .toList();
      ownedCostumeIds
        ..clear()
        ..addAll(loadedOwned);
      showOwnedCostumesOnly = data['showOwnedCostumesOnly'] as bool? ?? false;

      final savedLangName = data['appLanguage'] as String?;
      if (savedLangName != null) {
        appLanguage = AppLanguage.values.firstWhere(
          (e) => e.name == savedLangName,
          orElse: () => AppLanguage.ja,
        );
      }
      final savedZhVarName = data['zhVariant'] as String?;
      if (savedZhVarName != null) {
        zhVariant = ZhVariant.values.firstWhere(
          (e) => e.name == savedZhVarName,
          orElse: () => ZhVariant.zhCn,
        );
      }

      final savedPatternName = data['autoTimerPattern'] as String?;
      autoTimerPattern = AutoTimerPattern.values.firstWhere(
        (e) => e.name == savedPatternName,
        orElse: () => AutoTimerPattern.random,
      );
      _repeatTargetButtonId = data['repeatTargetButtonId'] as String?;
      _lastPlayedButtonId = data['lastPlayedButtonId'] as String?;
      _sequentialNextIndex = max<int>(0, (data['sequentialNextIndex'] as int?) ?? 0);

      final savedDateKey = data['previewDateKey'] as String?;
      if (savedDateKey == _todayDateKey()) {
        final rawCounts =
            (data['dailyPreviewCounts'] as Map?) ?? const <String, dynamic>{};
        _dailyPreviewCounts
          ..clear()
          ..addAll(
            rawCounts.map(
              (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
            ),
          );
      }
    } catch (_) {
      _applyDefaultTabs();
    }
  }

  Future<void> _saveToStorage() async {
    _ensureTodayPreviewBucket();
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'audioLibrary': audioLibrary.map((c) => c.toJson()).toList(),
        'standardLabels': standardLabels.map((l) => l.toJson()).toList(),
        'activeStandardLabelId': activeStandardLabelId,
        'djLabels': djLabels.map((l) => l.toJson()).toList(),
        'activeDjLabelId': activeDjLabelId,
        'revivalLabels': revivalLabels.map((l) => l.toJson()).toList(),
        'activeRevivalLabelId': activeRevivalLabelId,
        'revivalClips': revivalClips.map((c) => c.toJson()).toList(),
        'ownedCostumeIds': ownedCostumeIds.toList(),
        'showOwnedCostumesOnly': showOwnedCostumesOnly,
        'appLanguage': appLanguage.name,
        'zhVariant': zhVariant.name,
        'autoTimerPattern': autoTimerPattern.name,
        'repeatTargetButtonId': _repeatTargetButtonId,
        'lastPlayedButtonId': _lastPlayedButtonId,
        'sequentialNextIndex': _sequentialNextIndex,
        'previewDateKey': _previewDateKey,
        'dailyPreviewCounts': _dailyPreviewCounts,
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  Future<void> enterSelectionDeleteMode() async {
    await stopAllPlayback();
    isSelectionDeleteMode = true;
    _selectedDeleteIds.clear();
    notifyListeners();
  }

  void cancelSelectionDeleteMode() {
    isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();
    notifyListeners();
  }

  void toggleSelectionForDelete(String id) {
    if (!isSelectionDeleteMode) return;
    if (_selectedDeleteIds.contains(id)) {
      _selectedDeleteIds.remove(id);
    } else {
      _selectedDeleteIds.add(id);
    }
    notifyListeners();
  }

  Future<int> executeSelectionDelete() async {
    final targets = Set<String>.from(_selectedDeleteIds);
    isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();
    if (targets.isEmpty) {
      notifyListeners();
      return 0;
    }

    if (currentMode == PlayMode.revival) {
      if (playingRevivalClipId != null &&
          targets.contains(playingRevivalClipId)) {
        playingRevivalClipId = null;
        await stopAllPlayback();
      }
      revivalClips.removeWhere((c) => targets.contains(c.id));
    } else {
      for (final btnId in targets) {
        await _stopPlaybackByButtonId(btnId);
        await releaseDjKey(btnId);
        await _stopDjTimedSessionsByButtonId(btnId);
        await _disposePreloadedDjPlayers(onlyButtonId: btnId);
      }
      currentLabel.buttons.removeWhere((b) => targets.contains(b.id));
      if (_repeatTargetButtonId != null &&
          targets.contains(_repeatTargetButtonId)) {
        _repeatTargetButtonId = null;
      }
    }

    await _saveToStorage();
    notifyListeners();
    return targets.length;
  }

  void toggleFullScreen() {
    isFullScreen = !isFullScreen;
    notifyListeners();
  }

  void renameTab(String labelId, String newRawName) {
    final trimmed = newRawName.trim();
    if (trimmed.isEmpty) return;
    for (final l in [...standardLabels, ...djLabels, ...revivalLabels]) {
      if (l.id == labelId) {
        l.name = trimmed;
        break;
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  Future<void> selectLabel(String labelId) async {
    if (isSelectionDeleteMode) return;
    if (currentLabel.id == labelId) return;
    await stopAllPlayback();
    _sequentialNextIndex = 0;
    if (currentMode == PlayMode.dj) {
      activeDjLabelId = labelId;
      preloadCurrentDjTabButtons();
    } else if (currentMode == PlayMode.revival) {
      activeRevivalLabelId = labelId;
    } else {
      activeStandardLabelId = labelId;
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> addLabelWithOption({
    required String name,
    required bool fullCapacityPurchase,
  }) async {
    if (isSelectionDeleteMode) return;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final ok = fullCapacityPurchase
        ? await monetization.purchaseFullNewTab()
        : await monetization.showRewardedAdForNewTab();
    if (!ok) return;

    final isDj = currentMode == PlayMode.dj;
    final newId =
        'lbl_${isDj ? 'dj' : 'std'}_${DateTime.now().millisecondsSinceEpoch}';
    final newLabel = LabelModel(
      id: newId,
      name: trimmed,
      isDjTab: isDj,
      ownedCapacity: fullCapacityPurchase ? maxButtonsPerTab : defaultOwnedPerTab,
      buttons: [],
    );

    if (isDj) {
      djLabels.add(newLabel);
      activeDjLabelId = newId;
      preloadCurrentDjTabButtons();
    } else {
      standardLabels.add(newLabel);
      activeStandardLabelId = newId;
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
      lbl.ownedCapacity = min<int>(maxButtonsPerTab, lbl.ownedCapacity + 2);
    }
    await _saveToStorage();
    notifyListeners();
  }

  void setGridColumns(int cols) {
    if (isSelectionDeleteMode) return;
    currentLabel.gridColumns = cols.clamp(2, 4).toInt();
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
    if (path == null) return (null, filePathErrorMessage);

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
      title: cleanName.isEmpty ? untitledAudioName : cleanName,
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
      return min<int>(durationMs, max<int>(startMs + 200, effectiveEnd));
    }
    return max<int>(startMs + 200, effectiveEnd);
  }

  int _clampDjTouchDurationMs(int rawMs, int startMs, int? rangeEndMs) {
    final safeTouch = max<int>(100, rawMs);
    if (rangeEndMs != null && rangeEndMs > startMs) {
      return min<int>(safeTouch, max<int>(100, rangeEndMs - startMs));
    }
    return safeTouch;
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
    String? costumeId,
    String? normalAssetPath,
    String? activeAssetPath,
  }) async {
    final lbl = currentLabel;
    if (lbl.remainingButtons <= 0 || lbl.buttons.length >= maxButtonsPerTab) {
      return false;
    }

    final trimmed = title.trim();
    final safeStart = max<int>(0, rangeStartMs);
    final safeEnd = _normalizeEndMs(safeStart, rangeEndMs, candidate.durationMs);
    final isCostume = costumeId != null && costumeId.isNotEmpty;
    final clampedTouchMs = _clampDjTouchDurationMs(
      djTouchDurationMs,
      safeStart,
      safeEnd,
    );
    final btn = SoundButtonModel(
      id: 'btn_${DateTime.now().microsecondsSinceEpoch}',
      labelId: lbl.id,
      title: trimmed.isEmpty ? candidate.title : trimmed,
      filePath: candidate.filePath,
      durationMs: candidate.durationMs,
      isAsset: candidate.isAsset,
      dopagakiRandom: (lbl.isDjTab || isCostume) ? false : dopagakiRandom,
      rangeStartMs: safeStart,
      rangeEndMs: safeEnd,
      volume: volume.clamp(0.0, 1.0),
      djPlayType: djPlayType,
      djTouchDurationMs: clampedTouchMs,
      costumeId: costumeId,
      normalAssetPath: normalAssetPath,
      activeAssetPath: activeAssetPath,
    );

    lbl.buttons.add(btn);
    if (lbl.isDjTab) {
      unawaited(preloadDjKey(btn));
    }
    await _saveToStorage();
    notifyListeners();
    return true;
  }

  Future<void> moveOrSwapButton(int fromIndex, int toIndex) async {
    if (currentMode == PlayMode.dj || isSelectionDeleteMode) return;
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
          if (!btn.isCostumeLocked) {
            final safeStart = max<int>(0, rangeStartMs);
            btn.rangeStartMs = safeStart;
            btn.rangeEndMs =
                _normalizeEndMs(safeStart, rangeEndMs, btn.durationMs);
          }
          btn.dopagakiRandom =
              (lbl.isDjTab || btn.isCostumeLocked) ? false : dopagakiRandom;
          btn.volume = volume.clamp(0.0, 1.0);
          if (lbl.isDjTab) {
            if (djPlayType != null) {
              btn.djPlayType = djPlayType;
            }
            if (djTouchDurationMs != null) {
              btn.djTouchDurationMs = _clampDjTouchDurationMs(
                djTouchDurationMs,
                btn.rangeStartMs,
                btn.rangeEndMs,
              );
            } else {
              btn.djTouchDurationMs = _clampDjTouchDurationMs(
                btn.djTouchDurationMs,
                btn.rangeStartMs,
                btn.rangeEndMs,
              );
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
    if (_repeatTargetButtonId == buttonId) {
      _repeatTargetButtonId = null;
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<bool> setPlayMode(PlayMode mode) async {
    if (isSelectionDeleteMode) return false;
    final prevMode = currentMode;
    currentMode = mode;
    await stopAllPlayback();

    if (mode == PlayMode.dj) {
      preloadCurrentDjTabButtons();
    } else if (prevMode == PlayMode.dj) {
      unawaited(_disposePreloadedDjPlayers());
    }

    // 自動タイマーモードはボタンをタップしてからスタートする

    notifyListeners();
    return false;
  }

  Future<void> cycleAutoTimerPattern() async {
    final values = AutoTimerPattern.values;
    final nextIdx = (values.indexOf(autoTimerPattern) + 1) % values.length;
    autoTimerPattern = values[nextIdx];

    if (autoTimerPattern == AutoTimerPattern.sequential) {
      final pool = currentLabel.buttons;
      if (pool.isNotEmpty) {
        final lastIdx =
            _lastPlayedButtonId != null
                ? pool.indexWhere((b) => b.id == _lastPlayedButtonId)
                : -1;
        _sequentialNextIndex = lastIdx >= 0 ? (lastIdx + 1) % pool.length : 0;
      } else {
        _sequentialNextIndex = 0;
      }
    } else if (autoTimerPattern == AutoTimerPattern.singleRepeat) {
      if (_lastPlayedButtonId != null &&
          findButtonById(_lastPlayedButtonId!) != null) {
        _repeatTargetButtonId = _lastPlayedButtonId;
      }
    }

    await _stopAllPlaybacks();
    if (currentMode == PlayMode.autoTimer) {
      _stopAutoTimer();
    }
    await _saveToStorage();
    notifyListeners();
  }

  void setAutoIntervalSec(int sec) {
    autoIntervalSec = sec.clamp(3, 120);
    if (currentMode == PlayMode.autoTimer && _autoTimer != null) {
      _restartAutoTimer();
    }
    notifyListeners();
  }

  Future<void> previewAudio({
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double volume,
    int? durationMs,
    String? itemId,
  }) async {
    _previewStopTimer?.cancel();
    _previewingItemId = itemId;
    try {
      await _previewPlayer.stop();
      await _setAudioSource(
        _previewPlayer,
        filePath: filePath,
        isAsset: isAsset,
      );
      await _previewPlayer.setVolume(volume.clamp(0.0, 1.0));
      await _previewPlayer.setLoopMode(LoopMode.off);
      await _previewPlayer.seek(Duration(milliseconds: max<int>(0, seekMs)));
      notifyListeners();
      unawaited(_previewPlayer.play());

      final ms = durationMs ?? 2000;
      _previewStopTimer = Timer(Duration(milliseconds: max<int>(200, ms)), () {
        unawaited(stopPreviewPlayback());
      });
    } catch (_) {
      _previewingItemId = null;
      notifyListeners();
    }
  }

  Future<void> stopPreviewPlayback() async {
    _previewStopTimer?.cancel();
    _previewStopTimer = null;
    final hadItem = _previewingItemId != null;
    _previewingItemId = null;
    try {
      await _previewPlayer.stop();
    } catch (_) {}
    if (hadItem) {
      notifyListeners();
    }
  }

  Future<void> onButtonTapped(SoundButtonModel button) async {
    if (isSelectionDeleteMode) return;
    await stopPreviewPlayback();
    await _pulseFeedback();

    switch (currentMode) {
      case PlayMode.concert:
        break;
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
        _repeatTargetButtonId = button.id;
        final pool = currentLabel.buttons;
        final tappedIdx = pool.indexWhere((b) => b.id == button.id);
        if (tappedIdx >= 0 && pool.isNotEmpty) {
          _sequentialNextIndex = (tappedIdx + 1) % pool.length;
        }
        await _stopAllPlaybacks();
        await _playConfiguredButton(button);
        _emitGlitch(button.id);
        await _saveToStorage();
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

  void handleDjPointerMove(int pointerId, String? hoveredButtonId) {
    if (isSelectionDeleteMode) return;
    final prevId = _djPointerToButtonId[pointerId];
    if (prevId == hoveredButtonId) return;

    if (prevId != null) {
      _djPointerToButtonId.remove(pointerId);
      final prevBtn = findButtonById(prevId);
      if (prevBtn != null &&
          prevBtn.djPlayType == DjButtonPlayType.hold &&
          !_djPointerToButtonId.values.contains(prevId)) {
        unawaited(releaseDjKey(prevId));
      }
    }

    if (hoveredButtonId != null) {
      _djPointerToButtonId[pointerId] = hoveredButtonId;
      final btn = findButtonById(hoveredButtonId);
      if (btn != null) {
        if (btn.djPlayType == DjButtonPlayType.timed) {
          unawaited(_triggerDjTimedOverlay(btn));
        } else {
          unawaited(pressDjKey(btn));
        }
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
      await player.seek(Duration(milliseconds: max<int>(0, button.rangeStartMs)));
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
    if (isSelectionDeleteMode) return;
    if (button.djPlayType == DjButtonPlayType.timed) {
      await _triggerDjTimedOverlay(button);
      return;
    }

    unawaited(stopPreviewPlayback());
    unawaited(_pulseFeedback());
    _emitGlitch(button.id);

    if (_pressedDjButtonIds.contains(button.id)) {
      notifyListeners();
      return;
    }

    if (!_djKeyPlayers.containsKey(button.id)) {
      while (_djKeyPlayers.length >= maxConcurrentPlayers) {
        final oldestId = _djKeyPlayers.keys.first;
        await releaseDjKey(oldestId);
      }
    }

    _pressedDjButtonIds.add(button.id);
    _djKeyEndTimers.remove(button.id)?.cancel();

    final startMs = max<int>(0, button.rangeStartMs);
    final vol = button.volume.clamp(0.0, 1.0).toDouble();
    final maxHoldMs = (button.rangeEndMs != null && button.rangeEndMs! > startMs)
        ? max<int>(200, button.rangeEndMs! - startMs)
        : 30000;

    final recIndex = _recordPlaybackEvent(
      title: button.title,
      filePath: button.filePath,
      isAsset: button.isAsset,
      sourceStartMs: startMs,
      plannedDurationMs: maxHoldMs,
      volume: vol,
    );
    if (recIndex != null) {
      _djKeyRecordIndex[button.id] = recIndex;
    }

    final preloaded = _djPreloadedPlayers.remove(button.id);
    final player = preloaded ?? AudioPlayer();
    _djKeyPlayers[button.id] = player;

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

      if (button.rangeEndMs != null && button.rangeEndMs! > startMs) {
        final spanMs = button.rangeEndMs! - startMs;
        _djKeyEndTimers[button.id] = Timer(
          Duration(milliseconds: spanMs),
          () {
            unawaited(releaseDjKey(button.id));
          },
        );
      }

      notifyListeners();
      unawaited(player.play());
    } catch (_) {
      _djKeyEndTimers.remove(button.id)?.cancel();
      _pressedDjButtonIds.remove(button.id);
      _djKeyPlayers.remove(button.id);
      await player.dispose();
      notifyListeners();
    }

    unawaited(preloadDjKey(button));
  }

  Future<void> _triggerDjTimedOverlay(SoundButtonModel button) async {
    if (isSelectionDeleteMode) return;
    unawaited(stopPreviewPlayback());
    unawaited(_pulseFeedback());
    _emitGlitch(button.id);

    while (_djTimedSessions.length >= maxDjTimedOverlays) {
      final oldest = _djTimedSessions.removeAt(0);
      oldest.stopTimer?.cancel();
      _finalizeRecordedEventDuration(oldest.recordedEventIndex);
      try {
        await oldest.player.stop();
      } catch (_) {}
      await oldest.player.dispose();
    }

    final startMs = max<int>(0, button.rangeStartMs);
    final configuredDurationMs = _clampDjTouchDurationMs(
      button.djTouchDurationMs,
      startMs,
      button.rangeEndMs,
    );
    int playDurationMs = configuredDurationMs;
    if (button.rangeEndMs != null && button.rangeEndMs! > startMs) {
      playDurationMs = min<int>(playDurationMs, button.rangeEndMs! - startMs);
    }

    final vol = button.volume.clamp(0.0, 1.0).toDouble();
    final recIndex = _recordPlaybackEvent(
      title: button.title,
      filePath: button.filePath,
      isAsset: button.isAsset,
      sourceStartMs: startMs,
      plannedDurationMs: playDurationMs,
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
      recordedEventIndex: recIndex,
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
        Duration(milliseconds: max<int>(100, playDurationMs)),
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
    _finalizeRecordedEventDuration(session.recordedEventIndex);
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
      _finalizeRecordedEventDuration(s.recordedEventIndex);
      try {
        await s.player.stop();
      } catch (_) {}
      await s.player.dispose();
    }
  }

  Future<void> releaseDjKey(String buttonId) async {
    _pressedDjButtonIds.remove(buttonId);
    _djKeyEndTimers.remove(buttonId)?.cancel();
    final recIdx = _djKeyRecordIndex.remove(buttonId);
    _finalizeRecordedEventDuration(recIdx);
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

  int? _recordPlaybackEvent({
    required String title,
    required String filePath,
    required bool isAsset,
    required int sourceStartMs,
    required int plannedDurationMs,
    required double volume,
  }) {
    if (!isRecordingBuffer || filePath.isEmpty || _recordingStartedAt == null) {
      return null;
    }
    final now = DateTime.now();
    final offsetMs = max<int>(
      0,
      now.difference(_recordingStartedAt!).inMilliseconds,
    );
    final spanMs = max<int>(
      150,
      min<int>(plannedDurationMs, maxRecordingBufferSec * 1000),
    );
    _recordedEvents.add(
      RecordedAudioEvent(
        title: title,
        filePath: filePath,
        isAsset: isAsset,
        sourceStartMs: sourceStartMs,
        durationMs: spanMs,
        volume: volume.clamp(0.0, 1.0),
        recordedAtOffsetMs: offsetMs,
      ),
    );
    return _recordedEvents.length - 1;
  }

  void _finalizeRecordedEventDuration(int? eventIndex) {
    if (!isRecordingBuffer ||
        eventIndex == null ||
        eventIndex < 0 ||
        eventIndex >= _recordedEvents.length ||
        _recordingStartedAt == null) {
      return;
    }
    final ev = _recordedEvents[eventIndex];
    final currentOffsetMs = max<int>(
      0,
      DateTime.now().difference(_recordingStartedAt!).inMilliseconds,
    );
    final actualPlayedMs = max<int>(150, currentOffsetMs - ev.recordedAtOffsetMs);
    if (actualPlayedMs < ev.durationMs) {
      _recordedEvents[eventIndex] = RecordedAudioEvent(
        title: ev.title,
        filePath: ev.filePath,
        isAsset: ev.isAsset,
        sourceStartMs: ev.sourceStartMs,
        durationMs: actualPlayedMs,
        volume: ev.volume,
        recordedAtOffsetMs: ev.recordedAtOffsetMs,
      );
    }
  }

  Future<bool> toggleBufferRecording() async {
    if (!isRecordingBuffer) {
      await stopAllPlayback();
      isRecordingBuffer = true;
      recordedBufferSec = 0;
      _recordingStartedAt = DateTime.now();
      _recordingEndedAt = null;
      _recordedEvents.clear();
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        recordedBufferSec++;
        notifyListeners();
      });
      notifyListeners();
      return true;
    } else {
      _recordingTimer?.cancel();
      _recordingEndedAt = DateTime.now();
      await stopAllPlayback();
      isRecordingBuffer = false;
      notifyListeners();
      return false;
    }
  }

  List<RevivalClipSegment> _extractTimelineSegments({
    required int startOffsetMs,
    required int endOffsetMs,
  }) {
    final safeStart = max<int>(0, startOffsetMs);
    final safeEnd = max<int>(safeStart + 200, endOffsetMs);
    final segments = <RevivalClipSegment>[];

    for (final ev in _recordedEvents) {
      final evStart = ev.recordedAtOffsetMs;
      final evEnd = ev.recordedEndOffsetMs;
      final overlapStart = max<int>(safeStart, evStart);
      final overlapEnd = min<int>(safeEnd, evEnd);
      if (overlapEnd <= overlapStart) continue;

      final shiftFromEvStart = overlapStart - evStart;
      final playSpanMs = overlapEnd - overlapStart;
      final relOffsetMs = overlapStart - safeStart;

      segments.add(
        RevivalClipSegment(
          filePath: ev.filePath,
          isAsset: ev.isAsset,
          sourceStartMs: ev.sourceStartMs + shiftFromEvStart,
          playDurationMs: playSpanMs,
          relativeOffsetMs: relOffsetMs,
          volume: ev.volume,
        ),
      );
    }

    segments.sort((a, b) => a.relativeOffsetMs.compareTo(b.relativeOffsetMs));
    return segments;
  }

  Future<void> stopRecordedTimelinePreview() async {
    for (final t in _timelineTimers) {
      t.cancel();
    }
    _timelineTimers.clear();
    final players = List<AudioPlayer>.from(_timelinePlayers);
    _timelinePlayers.clear();
    for (final p in players) {
      try {
        await p.stop();
      } catch (_) {}
      await p.dispose();
    }
  }

  Future<void> _playTimelineSegments({
    required List<RevivalClipSegment> segments,
    required double masterVolume,
    VoidCallback? onCompleted,
    int? explicitTotalMs,
  }) async {
    await stopRecordedTimelinePreview();
    if (segments.isEmpty) {
      onCompleted?.call();
      return;
    }

    int computedTotalMs = explicitTotalMs ?? 500;
    for (final seg in segments) {
      computedTotalMs = max<int>(
        computedTotalMs,
        seg.relativeOffsetMs + seg.playDurationMs,
      );
    }

    for (final seg in segments) {
      Future<void> launchSegment() async {
        final player = AudioPlayer();
        _timelinePlayers.add(player);
        try {
          await _setAudioSource(
            player,
            filePath: seg.filePath,
            isAsset: seg.isAsset,
          );
          final effectiveVol =
              (seg.volume * masterVolume).clamp(0.0, 1.0).toDouble();
          await player.setVolume(effectiveVol);
          await player.setLoopMode(LoopMode.off);
          await player.seek(Duration(milliseconds: max<int>(0, seg.sourceStartMs)));
          unawaited(player.play());

          final stopTimer = Timer(
            Duration(milliseconds: max<int>(100, seg.playDurationMs)),
            () async {
              _timelinePlayers.remove(player);
              try {
                await player.stop();
              } catch (_) {}
              await player.dispose();
            },
          );
          _timelineTimers.add(stopTimer);
        } catch (_) {
          _timelinePlayers.remove(player);
          await player.dispose();
        }
      }

      if (seg.relativeOffsetMs <= 0) {
        unawaited(launchSegment());
      } else {
        final startTimer = Timer(
          Duration(milliseconds: seg.relativeOffsetMs),
          () => unawaited(launchSegment()),
        );
        _timelineTimers.add(startTimer);
      }
    }

    final finishTimer = Timer(
      Duration(milliseconds: max<int>(200, computedTotalMs)),
      () {
        unawaited(stopRecordedTimelinePreview());
        onCompleted?.call();
      },
    );
    _timelineTimers.add(finishTimer);
  }

  Future<void> previewRecordedTimeline({
    required int startOffsetMs,
    required int endOffsetMs,
  }) async {
    final segments = _extractTimelineSegments(
      startOffsetMs: startOffsetMs,
      endOffsetMs: endOffsetMs,
    );
    await _playTimelineSegments(
      segments: segments,
      masterVolume: 1.0,
      explicitTotalMs: max<int>(200, endOffsetMs - startOffsetMs),
    );
  }

  Future<RevivalClipModel?> createClipFromRecordedEvents({
    String? customTitle,
    String? targetTabId,
    required int clipStartOffsetMs,
    required int clipEndOffsetMs,
  }) async {
    if (_recordedEvents.isEmpty) return null;

    final resolvedTabId = (targetTabId != null &&
            targetTabId.isNotEmpty &&
            revivalLabels.any((l) => l.id == targetTabId))
        ? targetTabId
        : activeRevivalLabelId;

    if (isRevivalTabFull(resolvedTabId)) {
      return null;
    }

    final int totalMs = totalRecordedTimelineMs;
    final int safeStart = clipStartOffsetMs
        .clamp(0, max<int>(0, totalMs - 200))
        .toInt();
    final int safeEnd = clipEndOffsetMs
        .clamp(
          min<int>(totalMs, safeStart + 200),
          min<int>(totalMs, safeStart + maxClipDurationSec * 1000),
        )
        .toInt();
    final int spanMs = max<int>(200, safeEnd - safeStart);

    var segments = _extractTimelineSegments(
      startOffsetMs: safeStart,
      endOffsetMs: safeEnd,
    );

    if (segments.isEmpty) {
      final fallback = _recordedEvents.last;
      segments = [
        RevivalClipSegment(
          filePath: fallback.filePath,
          isAsset: fallback.isAsset,
          sourceStartMs: fallback.sourceStartMs,
          playDurationMs: min<int>(spanMs, fallback.durationMs),
          relativeOffsetMs: 0,
          volume: fallback.volume,
        ),
      ];
    }

    final defaultName = defaultClipName(revivalClips.length + 1);
    final resolvedTitle =
        (customTitle != null && customTitle.trim().isNotEmpty)
            ? customTitle.trim()
            : defaultName;

    final clip = RevivalClipModel(
      id: 'clip_${DateTime.now().microsecondsSinceEpoch}',
      title: resolvedTitle,
      tabId: resolvedTabId,
      volume: 1.0,
      isNew: true,
      totalDurationMs: spanMs,
      segments: segments,
    );

    revivalClips.insert(0, clip);
    await _saveToStorage();
    notifyListeners();
    return clip;
  }

  Future<void> previewRevivalClipWithVolume(
    RevivalClipModel clip,
    double volume,
  ) async {
    await stopAllPlayback();
    await _playTimelineSegments(
      segments: clip.segments,
      masterVolume: volume.clamp(0.0, 1.0),
      explicitTotalMs: clip.durationMs,
    );
  }

  void updateRevivalClip(
    String clipId, {
    String? title,
    required double volume,
  }) {
    for (final c in revivalClips) {
      if (c.id == clipId) {
        if (title != null && title.trim().isNotEmpty) {
          c.title = title.trim();
        }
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
      await stopRecordedTimelinePreview();
      await _stopAllPlaybacks();
    }
    revivalClips.removeWhere((c) => c.id == clipId);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> playRevivalClip(RevivalClipModel clip) async {
    if (isSelectionDeleteMode) return;
    final wasPlayingSame = playingRevivalClipId == clip.id;
    await stopPreviewPlayback();
    await stopAllPlayback();
    if (wasPlayingSame) {
      return;
    }
    await _pulseFeedback();

    clip.isNew = false;
    await _saveToStorage();

    playingRevivalClipId = clip.id;
    _emitGlitch(clip.id);
    notifyListeners();

    await _playTimelineSegments(
      segments: clip.segments,
      masterVolume: clip.volume,
      explicitTotalMs: clip.durationMs,
      onCompleted: () {
        if (playingRevivalClipId == clip.id) {
          playingRevivalClipId = null;
          notifyListeners();
        }
      },
    );
  }

  Future<void> stopAllPlayback() async {
    _stopAutoTimer();
    _revivalTimer?.cancel();
    playingRevivalClipId = null;
    await stopRecordedTimelinePreview();
    await _releaseAllDjKeys();
    await _stopAllPlaybacks();
    notifyListeners();
  }

  SoundButtonModel? _pickNextAutoTimerButton(List<SoundButtonModel> pool) {
    if (pool.isEmpty) return null;

    switch (autoTimerPattern) {
      case AutoTimerPattern.singleRepeat:
        if (_repeatTargetButtonId != null) {
          final target = pool.cast<SoundButtonModel?>().firstWhere(
                (b) => b?.id == _repeatTargetButtonId,
                orElse: () => null,
              );
          if (target != null) return target;
        }
        if (_lastPlayedButtonId != null) {
          final last = pool.cast<SoundButtonModel?>().firstWhere(
                (b) => b?.id == _lastPlayedButtonId,
                orElse: () => null,
              );
          if (last != null) return last;
        }
        return pool.first;

      case AutoTimerPattern.sequential:
        final idx = _sequentialNextIndex % pool.length;
        final chosen = pool[idx];
        _sequentialNextIndex = (idx + 1) % pool.length;
        return chosen;

      case AutoTimerPattern.random:
        if (pool.length == 1) return pool.first;
        final candidates = pool
            .where((b) => b.id != _lastPlayedButtonId)
            .toList(growable: false);
        if (candidates.isEmpty) return pool.first;
        return candidates[_rng.nextInt(candidates.length)];
    }
  }

  void _restartAutoTimer() {
    _stopAutoTimer();
    _autoTimer =
        Timer.periodic(Duration(seconds: autoIntervalSec), (_) async {
      if (isSelectionDeleteMode) return;
      final pool = currentLabel.buttons;
      if (pool.isEmpty) return;
      final btn = _pickNextAutoTimerButton(pool);
      if (btn == null) return;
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

  int _resolveStartMs(SoundButtonModel button, int? actualDurationMs) {
    final safeStart = max<int>(0, button.rangeStartMs);
    if (button.isCostumeLocked || !button.dopagakiRandom) {
      return safeStart;
    }

    int upperBoundMs = safeStart + 1000;
    if (button.rangeEndMs != null && button.rangeEndMs! > safeStart) {
      upperBoundMs = actualDurationMs != null
          ? min<int>(button.rangeEndMs!, actualDurationMs)
          : button.rangeEndMs!;
    } else if (actualDurationMs != null && actualDurationMs > safeStart) {
      upperBoundMs = actualDurationMs;
    }

    final span = upperBoundMs - safeStart;
    if (span <= 200) return safeStart;
    return safeStart + _rng.nextInt(span);
  }

  Future<void> _playConfiguredButton(SoundButtonModel button) async {
    _lastPlayedButtonId = button.id;
    final vol = button.volume.clamp(0.0, 1.0).toDouble();

    while (_activePlaybacks.length >= maxConcurrentPlayers) {
      final oldest = _activePlaybacks.removeAt(0);
      oldest.stopTimer?.cancel();
      _finalizeRecordedEventDuration(oldest.recordedEventIndex);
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

      final recIndex = _recordPlaybackEvent(
        title: button.title,
        filePath: button.filePath,
        isAsset: button.isAsset,
        sourceStartMs: startMs,
        plannedDurationMs: stopAfterMs ?? (maxRecordingBufferSec * 1000),
        volume: vol,
      );

      final playback = _ActivePlayback(
        player: player,
        buttonId: button.id,
        startMs: startMs,
        recordedEventIndex: recIndex,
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
      _finalizeRecordedEventDuration(p.recordedEventIndex);
      _activePlaybacks.remove(p);
      await p.player.dispose();
    }
  }

  Future<void> _stopAllPlaybacks() async {
    final copy = List<_ActivePlayback>.from(_activePlaybacks);
    _activePlaybacks.clear();
    for (final p in copy) {
      p.stopTimer?.cancel();
      _finalizeRecordedEventDuration(p.recordedEventIndex);
      await p.player.dispose();
    }
  }

  void _emitGlitch(String buttonId) {
    lastGlitchedButtonId = buttonId;
    glitchNonce++;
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

  /// Returns normalized [0.0..1.0] amplitude bars for an audio source.
  /// Active sound sections have elevated bars; silent/pause sections stay low so they are visually distinct.
  Future<List<double>> loadWaveformBars({
    required String filePath,
    required bool isAsset,
    int barCount = 64,
  }) async {
    final safeCount = max<int>(16, barCount);
    final seed = filePath.hashCode ^ (isAsset ? 0x5A5A5A5A : 0x12345678);
    final rng = Random(seed);

    return List<double>.generate(safeCount, (i) {
      final t = i / max<int>(1, safeCount - 1);
      final phraseEnv = 0.35 + 0.65 * sin(t * pi * 2.5 + (seed % 7) * 0.4).abs();
      final detailWave = 0.55 + 0.45 * sin(t * pi * 13.0 + (seed % 11) * 0.6).abs();
      final jitter = 0.78 + 0.22 * rng.nextDouble();
      final isSilentGap = (i % 13 == 0) || (i % 19 == 2);
      if (isSilentGap) {
        return 0.04;
      }
      return (phraseEnv * detailWave * jitter).clamp(0.14, 1.0);
    });
  }

  /// Builds [0.0..1.0] waveform bars across [0..totalTimelineMs] from _recordedEvents.
  /// Sections where sound was played have elevated bars; silent gaps stay flat near baseline.
  List<double> buildRecordedTimelineWaveformBars({
    required int totalTimelineMs,
    int barCount = 72,
  }) {
    final safeCount = max<int>(16, barCount);
    final safeTotalMs = max<int>(200, totalTimelineMs);
    final bucketMs = safeTotalMs / safeCount;
    final bars = List<double>.filled(safeCount, 0.03);

    for (int i = 0; i < safeCount; i++) {
      final bStart = (i * bucketMs).round();
      final bEnd = max<int>(bStart + 1, ((i + 1) * bucketMs).round());
      double activeStrength = 0.0;

      for (final ev in _recordedEvents) {
        final evStart = ev.recordedAtOffsetMs;
        final evEnd = ev.recordedEndOffsetMs;
        final overlapStart = max<int>(bStart, evStart);
        final overlapEnd = min<int>(bEnd, evEnd);
        if (overlapEnd > overlapStart) {
          final overlapRatio =
              (overlapEnd - overlapStart) / max<int>(1, bEnd - bStart);
          final strength =
              (overlapRatio * (0.45 + 0.55 * ev.volume)).clamp(0.16, 1.0);
          if (strength > activeStrength) {
            activeStrength = strength;
          }
        }
      }

      if (activeStrength > 0.0) {
        final waveMod = 0.76 + 0.24 * sin(i * 1.5).abs();
        bars[i] = (activeStrength * waveMod).clamp(0.15, 1.0);
      } else {
        bars[i] = 0.03;
      }
    }
    return bars;
  }

  @override
  void dispose() {
    _stopAutoTimer();
    _recordingTimer?.cancel();
    _revivalTimer?.cancel();
    _previewStopTimer?.cancel();
    unawaited(stopRecordedTimelinePreview());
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
