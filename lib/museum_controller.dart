import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:audio_session/audio_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new_audio/ffmpeg_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'background_audio_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PlayMode { single, multi, autoTimer, dj, revival, concert }

enum AutoTimerPattern { random, sequential, singleRepeat }

enum DjButtonPlayType { hold, timed }

enum CostumeCategory { voice, song }

enum AppLanguage { ja, en, zhHans, zhHant }

class CostumeItemModel {
  final String id;
  final String animalId;
  final String animalLabel;
  final CostumeCategory category;
  final String title;
  final String assetPath;
  final String normalAssetPath;
  final String activeAssetPath;
  final int defaultStartMs;
  final int? defaultEndMs;
  final int priceYen;

  const CostumeItemModel({
    required this.id,
    required this.animalId,
    required this.animalLabel,
    required this.category,
    required this.title,
    required this.assetPath,
    this.normalAssetPath = 'assets/images/button_red_normal_cat.png',
    this.activeAssetPath = 'assets/images/button_red_active_cat.gif',
    this.defaultStartMs = 0,
    this.defaultEndMs,
    this.priceYen = 0,
  });
}

class SoundButtonModel {
  final String id;
  String title;
  final String filePath;
  final bool isAsset;
  final int? durationMs;
  bool dopagakiRandom;
  int rangeStartMs;
  int? rangeEndMs;
  double volume;
  DjButtonPlayType djPlayType;
  int djTouchDurationMs;
  String? costumeId;
  String? normalAssetPath;
  String? activeAssetPath;

  SoundButtonModel({
    required this.id,
    required this.title,
    required this.filePath,
    this.isAsset = false,
    this.durationMs,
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
        'title': title,
        'filePath': filePath,
        'isAsset': isAsset,
        'durationMs': durationMs,
        'dopagakiRandom': dopagakiRandom,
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
    final rawType = json['djPlayType'] as String?;
    final parsedType = rawType == DjButtonPlayType.timed.name
        ? DjButtonPlayType.timed
        : DjButtonPlayType.hold;
    return SoundButtonModel(
      id: json['id'] as String,
      title: json['title'] as String,
      filePath: json['filePath'] as String,
      isAsset: json['isAsset'] as bool? ?? false,
      durationMs: json['durationMs'] as int?,
      dopagakiRandom: json['dopagakiRandom'] as bool? ?? false,
      rangeStartMs: json['rangeStartMs'] as int? ?? 0,
      rangeEndMs: json['rangeEndMs'] as int?,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      djPlayType: parsedType,
      djTouchDurationMs: json['djTouchDurationMs'] as int? ?? 1500,
      costumeId: json['costumeId'] as String?,
      normalAssetPath: json['normalAssetPath'] as String?,
      activeAssetPath: json['activeAssetPath'] as String?,
    );
  }
}

class LabelModel {
  final String id;
  String name;
  int maxButtons;
  int gridColumns;
  List<SoundButtonModel> buttons;

  LabelModel({
    required this.id,
    required this.name,
    this.maxButtons = 4,
    this.gridColumns = 3,
    List<SoundButtonModel>? buttons,
  }) : buttons = buttons ?? [];

  int get remainingButtons => max<int>(0, maxButtons - buttons.length);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'maxButtons': maxButtons,
        'gridColumns': gridColumns,
        'buttons': buttons.map((b) => b.toJson()).toList(),
      };

  factory LabelModel.fromJson(Map<String, dynamic> json) {
    final rawList = (json['buttons'] as List<dynamic>? ?? [])
        .map((e) => SoundButtonModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final loadedMax = json['maxButtons'] as int? ?? 4;
    return LabelModel(
      id: json['id'] as String,
      name: json['name'] as String,
      maxButtons: max<int>(loadedMax, rawList.length),
      gridColumns: (json['gridColumns'] as int? ?? 3).clamp(2, 4),
      buttons: rawList,
    );
  }
}

class RecordedTriggerEvent {
  final int elapsedMs;
  final String title;
  final String filePath;
  final bool isAsset;
  final int seekMs;
  final int? playDurationMs;
  final double volume;
  final int? buttonDurationMs;
  final String? normalAssetPath;
  final String? activeAssetPath;

  const RecordedTriggerEvent({
    required this.elapsedMs,
    required this.title,
    required this.filePath,
    this.isAsset = false,
    this.seekMs = 0,
    this.playDurationMs,
    this.volume = 1.0,
    this.buttonDurationMs,
    this.normalAssetPath,
    this.activeAssetPath,
  });

  Map<String, dynamic> toJson() => {
        'elapsedMs': elapsedMs,
        'title': title,
        'filePath': filePath,
        'isAsset': isAsset,
        'seekMs': seekMs,
        'playDurationMs': playDurationMs,
        'volume': volume,
        'buttonDurationMs': buttonDurationMs,
        'normalAssetPath': normalAssetPath,
        'activeAssetPath': activeAssetPath,
      };

  factory RecordedTriggerEvent.fromJson(Map<String, dynamic> json) {
    return RecordedTriggerEvent(
      elapsedMs: json['elapsedMs'] as int? ?? 0,
      title: json['title'] as String? ?? '音',
      filePath: json['filePath'] as String? ?? '',
      isAsset: json['isAsset'] as bool? ?? false,
      seekMs: json['seekMs'] as int? ?? 0,
      playDurationMs: json['playDurationMs'] as int?,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      buttonDurationMs: json['buttonDurationMs'] as int?,
      normalAssetPath: json['normalAssetPath'] as String?,
      activeAssetPath: json['activeAssetPath'] as String?,
    );
  }
}

class RevivalClipModel {
  final String id;
  String title;
  final String tabId;
  final List<RecordedTriggerEvent> events;
  final String? audioFilePath;
  final int durationMs;
  final int createdAtEpochMs;
  double volume;
  bool isNew;

  RevivalClipModel({
    required this.id,
    required this.title,
    required this.tabId,
    required this.events,
    this.audioFilePath,
    required this.durationMs,
    required this.createdAtEpochMs,
    this.volume = 1.0,
    this.isNew = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'tabId': tabId,
        'events': events.map((e) => e.toJson()).toList(),
        'audioFilePath': audioFilePath,
        'durationMs': durationMs,
        'createdAtEpochMs': createdAtEpochMs,
        'volume': volume,
        'isNew': isNew,
      };

  factory RevivalClipModel.fromJson(Map<String, dynamic> json) {
    final rawEvents = (json['events'] as List<dynamic>? ?? [])
        .map((e) =>
            RecordedTriggerEvent.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return RevivalClipModel(
      id: json['id'] as String,
      title: json['title'] as String,
      tabId: json['tabId'] as String? ?? 'revival_label_1',
      events: rawEvents,
      audioFilePath: json['audioFilePath'] as String?,
      durationMs: json['durationMs'] as int? ?? 3000,
      createdAtEpochMs: json['createdAtEpochMs'] as int? ?? 0,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      isNew: json['isNew'] as bool? ?? false,
    );
  }
}

class PickedAudioCandidate {
  final String filePath;
  final bool isAsset;
  final String title;
  final int? durationMs;

  const PickedAudioCandidate({
    required this.filePath,
    required this.isAsset,
    required this.title,
    this.durationMs,
  });
}

class ConcertTicketEntry {
  final String id;
  final int expiresAtEpochMs;

  const ConcertTicketEntry({
    required this.id,
    required this.expiresAtEpochMs,
  });

  bool isValidAt(int nowMs) => expiresAtEpochMs > nowMs;

  Map<String, dynamic> toJson() => {
        'id': id,
        'expiresAtEpochMs': expiresAtEpochMs,
      };

  factory ConcertTicketEntry.fromJson(Map<String, dynamic> json) {
    return ConcertTicketEntry(
      id: json['id'] as String,
      expiresAtEpochMs: json['expiresAtEpochMs'] as int? ?? 0,
    );
  }
}

class ConcertPackModel {
  final String concertId;
  final String tabName;
  final String zipFileName;
  final int fileSizeBytes;
  int downloadedBytes;
  bool isCompleted;
  final String mainImageAsset;
  final List<String> stageGifAssets;
  final String buttonNormalAsset;
  final String buttonActiveAsset;
  final List<SoundButtonModel> buttons;

  ConcertPackModel({
    required this.concertId,
    required this.tabName,
    required this.zipFileName,
    required this.fileSizeBytes,
    this.downloadedBytes = 0,
    this.isCompleted = false,
    required this.mainImageAsset,
    required this.stageGifAssets,
    required this.buttonNormalAsset,
    required this.buttonActiveAsset,
    required this.buttons,
  });

  double get progressRatio {
    if (isCompleted) return 1.0;
    if (fileSizeBytes <= 0) return 0.0;
    return (downloadedBytes / fileSizeBytes).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
        'concertId': concertId,
        'tabName': tabName,
        'zipFileName': zipFileName,
        'fileSizeBytes': fileSizeBytes,
        'downloadedBytes': downloadedBytes,
        'isCompleted': isCompleted,
        'mainImageAsset': mainImageAsset,
        'stageGifAssets': stageGifAssets,
        'buttonNormalAsset': buttonNormalAsset,
        'buttonActiveAsset': buttonActiveAsset,
        'buttons': buttons.map((b) => b.toJson()).toList(),
      };

  factory ConcertPackModel.fromJson(Map<String, dynamic> json) {
    return ConcertPackModel(
      concertId: json['concertId'] as String,
      tabName: json['tabName'] as String,
      zipFileName: json['zipFileName'] as String,
      fileSizeBytes: json['fileSizeBytes'] as int? ?? 1024 * 1024,
      downloadedBytes: json['downloadedBytes'] as int? ?? 0,
      isCompleted: json['isCompleted'] as bool? ?? false,
      mainImageAsset: json['mainImageAsset'] as String? ?? 'concert_main.png',
      stageGifAssets: (json['stageGifAssets'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      buttonNormalAsset:
          json['buttonNormalAsset'] as String? ?? 'concert_normal.png',
      buttonActiveAsset:
          json['buttonActiveAsset'] as String? ?? 'concert_active.gif',
      buttons: (json['buttons'] as List<dynamic>? ?? [])
          .map((e) => SoundButtonModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class MuseumController extends ChangeNotifier {
  static const String _storageKey = 'dopagaki_museum_state_v1';
  static const int maxConcurrentMultiPlayers = 5;
  static const int maxRecordingBufferSec = 60;
  static const int maxClipDurationSec = maxRecordingBufferSec;
  static const int maxRevivalTabs = 12;
  static const int maxRevivalClipsPerTab = 12;
  static const int maxDailyCostumePreviews = 3;
  static const int maxButtonsPerLabel = 20;

  static const String concertExpirationNotice =
      'コンサートは期間限定の為、開催の終了次第、今回のデータは消去されます。コンサート毎に追加パッチをダウンロードする必要があります。(※)購入した着せ替えは残ります。';

  static const List<CostumeItemModel> kCostumeCatalog = [
    CostumeItemModel(
      id: 'cat_voice_1',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 01',
      assetPath: 'assets/audio/cat/cat_voice_01.mp3',
    ),
    CostumeItemModel(
      id: 'cat_voice_2',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 02',
      assetPath: 'assets/audio/cat/cat_voice_02.mp3',
    ),
    CostumeItemModel(
      id: 'cat_voice_3',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 03',
      assetPath: 'assets/audio/cat/cat_voice_03.mp3',
    ),
    CostumeItemModel(
      id: 'cat_voice_4',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 04',
      assetPath: 'assets/audio/cat/cat_voice_04.mp3',
    ),
    CostumeItemModel(
      id: 'cat_voice_5',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 05',
      assetPath: 'assets/audio/cat/cat_voice_05.mp3',
    ),
    CostumeItemModel(
      id: 'cat_voice_6',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 06',
      assetPath: 'assets/audio/cat/cat_voice_06.wav',
    ),
    CostumeItemModel(
      id: 'cat_voice_7',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 07',
      assetPath: 'assets/audio/cat/cat_voice_07.wav',
    ),
    CostumeItemModel(
      id: 'cat_voice_8',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 08',
      assetPath: 'assets/audio/cat/cat_voice_08.wav',
    ),
    CostumeItemModel(
      id: 'cat_voice_9',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 09',
      assetPath: 'assets/audio/cat/cat_voice_09.wav',
    ),
    CostumeItemModel(
      id: 'cat_voice_10',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.voice,
      title: '猫の声 10',
      assetPath: 'assets/audio/cat/cat_voice_10.mp3',
    ),
    CostumeItemModel(
      id: 'cat_song_1',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 01',
      assetPath: 'assets/audio/cat/cat_song_01.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_2',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 02',
      assetPath: 'assets/audio/cat/cat_song_02.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_3',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 03',
      assetPath: 'assets/audio/cat/cat_song_03.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_4',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 04',
      assetPath: 'assets/audio/cat/cat_song_04.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_5',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 05',
      assetPath: 'assets/audio/cat/cat_song_05.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_6',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 06',
      assetPath: 'assets/audio/cat/cat_song_06.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_7',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 07',
      assetPath: 'assets/audio/cat/cat_song_07.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_8',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 08',
      assetPath: 'assets/audio/cat/cat_song_08.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_9',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 09',
      assetPath: 'assets/audio/cat/cat_song_09.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'cat_song_10',
      animalId: 'cat',
      animalLabel: 'ねこ',
      category: CostumeCategory.song,
      title: '猫の歌 10',
      assetPath: 'assets/audio/cat/cat_song_10.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
    ),
    CostumeItemModel(
      id: 'dog_voice_1',
      animalId: 'dog',
      animalLabel: 'いぬ',
      category: CostumeCategory.voice,
      title: 'わんっ元気声',
      assetPath: 'assets/audio/app_main_song.mp3',
      defaultStartMs: 1000,
      defaultEndMs: 3500,
    ),
    CostumeItemModel(
      id: 'dog_song_1',
      animalId: 'dog',
      animalLabel: 'いぬ',
      category: CostumeCategory.song,
      title: 'お散歩ビート曲',
      assetPath: 'assets/audio/app_main_song.mp3',
      activeAssetPath: 'assets/images/button_red_active_cat2.gif',
      defaultStartMs: 2000,
      defaultEndMs: 7500,
    ),
  ];

  final Random _rng = Random();
  final AudioPlayer _singlePlayer = AudioPlayer();
  final AudioPlayer _previewPlayer = AudioPlayer();
  final List<AudioPlayer> _multiPlayers =
      List.generate(maxConcurrentMultiPlayers, (_) => AudioPlayer());
  final List<AudioPlayer> _clipPlayers = List.generate(4, (_) => AudioPlayer());
  final List<AudioPlayer> _djTimedPlayers = List.generate(6, (_) => AudioPlayer());
  final Map<int, AudioPlayer> _djHoldPlayersByPointer = {};
  final Map<int, String> _djActiveButtonByPointer = {};
  final Map<int, Timer> _djTimedTimers = {};
  int _djTimedTokenSeq = 0;

  final Map<String, List<double>> _waveformCache = {};

  PlayMode _currentMode = PlayMode.single;
  PlayMode _lastNonRevivalMode = PlayMode.single;
  AppLanguage _appLanguage = AppLanguage.ja;

  List<LabelModel> _standardLabels = [];
  String _activeStandardLabelId = '';

  List<LabelModel> _djLabels = [];
  String _activeDjLabelId = '';

  List<LabelModel> _revivalLabels = [];
  String _activeRevivalLabelId = '';

  bool _isFullScreen = false;
  int _autoIntervalSec = 10;
  AutoTimerPattern _autoTimerPattern = AutoTimerPattern.random;
  bool _autoTimerPlayToEnd = false;
  AutoTimerPattern _revivalPattern = AutoTimerPattern.sequential;
  String? _lastPlayedButtonIdForRepeat;
  int _sequentialCursor = 0;
  String? _lastPlayedRevivalClipIdForRepeat;
  int _revivalSequentialCursor = 0;

  final Set<String> _activeButtonIds = {};
  String? _playingRevivalClipId;
  int _glitchNonce = 0;
  bool _hasShownFirstLaunchPrecautions = false;

  bool _isRecordingBuffer = false;
  bool _recordingAutoStopped = false;
  int _recordedBufferSec = 0;
  Timer? _recordingSecTimer;
  DateTime? _recordingStartedAt;
  final List<RecordedTriggerEvent> _recordedEvents = [];
  final Set<int> _recordingOpenEventIndexes = <int>{};
  final Map<int, int> _recordingDjEventIndexes = <int, int>{};
  final Map<String, int> _recordingMultiEventIndexes = <String, int>{};
  int _lastRecordedTimelineMs = 0;
  final List<RevivalClipModel> _revivalClips = [];
  final List<Timer> _clipPlaybackTimers = [];
  final Map<String, DateTime> _clipPlayStartById = {};

  Timer? _autoTimer;
  bool _autoTimerStartedByUser = false;
  String? _lastAutoTriggeredButtonId;
  bool _isPlayingAutoTrack = false;
  StreamSubscription<PlayerState>? _singleCompletionSub;
  final Map<int, StreamSubscription<PlayerState>> _multiCompletionSubs = {};
  final List<StreamSubscription<PlayerState>> _previewSubs = [];

  bool _isSelectionDeleteMode = false;
  final Set<String> _selectedDeleteIds = {};

  final Set<String> _ownedCostumeIds = {};
  final Map<String, int> _dailyPreviewCounts = {};
  String _previewCountDateKey = '';
  bool _showOwnedCostumesOnly = false;
  String? _previewingItemId;

  // Concert mode state
  final List<ConcertTicketEntry> _concertTickets = [];
  final Map<String, ConcertPackModel> _concertPacks = {};
  String? _activeConcertId;
  bool _concertStageVisible = true;
  int _concertStageIndex = 0;
  final Set<String> _concertOnButtonIds = {};

  // Explicit background flag (only true when バックグラウンド button is pressed)
  bool _explicitBackgroundRequested = false;

  PlayMode get currentMode => _currentMode;
  AppLanguage get appLanguage => _appLanguage;

  bool get isChineseSelected =>
      _appLanguage == AppLanguage.zhHans || _appLanguage == AppLanguage.zhHant;

  String get primaryLanguageButtonLabel {
    switch (_appLanguage) {
      case AppLanguage.ja:
        return '日本語';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.zhHans:
      case AppLanguage.zhHant:
        return '中文';
    }
  }

  Future<void> setAppLanguage(AppLanguage lang) async {
    if (_appLanguage == lang) return;
    _appLanguage = lang;
    notifyListeners();
    await _saveState();
  }

  Future<void> cycleLanguagePrimary() async {
    final AppLanguage next;
    switch (_appLanguage) {
      case AppLanguage.ja:
        next = AppLanguage.en;
        break;
      case AppLanguage.en:
        next = AppLanguage.zhHans;
        break;
      case AppLanguage.zhHans:
      case AppLanguage.zhHant:
        next = AppLanguage.ja;
        break;
    }
    await setAppLanguage(next);
  }

  static String tr(AppLanguage lang, String key) {
    const map = <String, Map<AppLanguage, String>>{
      'close': {
        AppLanguage.ja: '閉じる',
        AppLanguage.en: 'Close',
        AppLanguage.zhHans: '关闭',
        AppLanguage.zhHant: '關閉',
      },
      'confirm': {
        AppLanguage.ja: '確認',
        AppLanguage.en: 'OK',
        AppLanguage.zhHans: '确认',
        AppLanguage.zhHant: '確認',
      },
      'back': {
        AppLanguage.ja: '戻る',
        AppLanguage.en: 'Back',
        AppLanguage.zhHans: '返回',
        AppLanguage.zhHant: '返回',
      },
      'next': {
        AppLanguage.ja: '次へ',
        AppLanguage.en: 'Next',
        AppLanguage.zhHans: '下一步',
        AppLanguage.zhHant: '下一步',
      },
      'done_close': {
        AppLanguage.ja: '完了して閉じる',
        AppLanguage.en: 'Done',
        AppLanguage.zhHans: '完成并关闭',
        AppLanguage.zhHant: '完成並關閉',
      },
      'view_images': {
        AppLanguage.ja: '画像を見る',
        AppLanguage.en: 'View Images',
        AppLanguage.zhHans: '查看图片',
        AppLanguage.zhHant: '查看圖片',
      },
      'view_images_2': {
        AppLanguage.ja: '画像を見る（2枚）',
        AppLanguage.en: 'View Images (2)',
        AppLanguage.zhHans: '查看图片（2张）',
        AppLanguage.zhHant: '查看圖片（2張）',
      },
      'image_preparing': {
        AppLanguage.ja: '画像準備中',
        AppLanguage.en: 'Image Coming Soon',
        AppLanguage.zhHans: '图片准备中',
        AppLanguage.zhHant: '圖片準備中',
      },
      'must_read_btn': {
        AppLanguage.ja: '注意事項',
        AppLanguage.en: 'Notices',
        AppLanguage.zhHans: '注意事项',
        AppLanguage.zhHant: '注意事項',
      },
      'precautions_header': {
        AppLanguage.ja: 'ご利用前の注意事項',
        AppLanguage.en: 'Important Notices',
        AppLanguage.zhHans: '使用前注意事项',
        AppLanguage.zhHant: '使用前注意事項',
      },
      'guide_list_title': {
        AppLanguage.ja: '遊び方一覧（全11項目）',
        AppLanguage.en: 'How to Play (11 Rules)',
        AppLanguage.zhHans: '玩法说明（共11项）',
        AppLanguage.zhHant: '玩法說明（共11項）',
      },
      'back_to_title': {
        AppLanguage.ja: 'タイトルへ',
        AppLanguage.en: 'Title',
        AppLanguage.zhHans: '返回标题',
        AppLanguage.zhHant: '返回標題',
      },
      'back_to_list': {
        AppLanguage.ja: '一覧へ戻る',
        AppLanguage.en: 'Back to List',
        AppLanguage.zhHans: '返回列表',
        AppLanguage.zhHant: '返回列表',
      },
      'guide_detail': {
        AppLanguage.ja: '詳細ガイド',
        AppLanguage.en: 'Full Guide',
        AppLanguage.zhHans: '详细指南',
        AppLanguage.zhHant: '詳細指南',
      },
    };
    return map[key]?[lang] ?? map[key]?[AppLanguage.ja] ?? key;
  }

  bool get isExplicitBackgroundRequested => _explicitBackgroundRequested;

  bool get isFullScreen => _isFullScreen;
  int get autoIntervalSec => _autoIntervalSec;
  AutoTimerPattern get autoTimerPattern => _autoTimerPattern;
  bool get autoTimerPlayToEnd => _autoTimerPlayToEnd;
  AutoTimerPattern get revivalPattern => _revivalPattern;
  Set<String> get activeButtonIds => Set.unmodifiable(_activeButtonIds);
  String? get playingRevivalClipId => _playingRevivalClipId;
  int get glitchNonce => _glitchNonce;
  bool get hasShownFirstLaunchPrecautions => _hasShownFirstLaunchPrecautions;
  bool get isRecordingBuffer => _isRecordingBuffer;
  int get recordedBufferSec => _recordedBufferSec;
  bool get recordingAutoStopped => _recordingAutoStopped;
  List<RecordedTriggerEvent> get recordedEvents =>
      List.unmodifiable(_recordedEvents);
  List<RevivalClipModel> get revivalClips => List.unmodifiable(_revivalClips);

  bool get isSelectionDeleteMode => _isSelectionDeleteMode;
  int get selectedDeleteCount => _selectedDeleteIds.length;
  bool isItemSelectedForDelete(String id) => _selectedDeleteIds.contains(id);

  bool get showOwnedCostumesOnly => _showOwnedCostumesOnly;
  String? get previewingItemId => _previewingItemId;
  bool get hasAnyOwnedCostume => _ownedCostumeIds.isNotEmpty;

  bool get concertStageVisible => _concertStageVisible;
  Map<String, ConcertPackModel> get concertPacks =>
      Map.unmodifiable(_concertPacks);

  int get validConcertTicketCount {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _concertTickets.where((t) => t.isValidAt(now)).length;
  }

  DateTime? get nearestConcertTicketExpiry {
    final now = DateTime.now().millisecondsSinceEpoch;
    final valid = _concertTickets.where((t) => t.isValidAt(now)).toList()
      ..sort((a, b) => a.expiresAtEpochMs.compareTo(b.expiresAtEpochMs));
    if (valid.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(valid.first.expiresAtEpochMs);
  }

  Set<String> get availableStorageZipNames =>
      _concertPacks.values.map((p) => p.zipFileName).toSet();

  bool isConcertButtonOn(String buttonId) =>
      _concertOnButtonIds.contains(buttonId);

  String? get activeConcertStageGifPath {
    final pack = _activeConcertPack;
    if (pack == null || pack.stageGifAssets.isEmpty) return null;
    final idx = _concertStageIndex % pack.stageGifAssets.length;
    return pack.stageGifAssets[idx];
  }

  ConcertPackModel? get _activeConcertPack {
    if (_concertPacks.isEmpty) return null;
    if (_activeConcertId != null && _concertPacks.containsKey(_activeConcertId)) {
      return _concertPacks[_activeConcertId];
    }
    return _concertPacks.values.first;
  }

  List<({String animalId, String label})> get shopAnimalTabs {
    final seen = <String>{};
    final result = <({String animalId, String label})>[];
    for (final item in kCostumeCatalog) {
      if (seen.add(item.animalId)) {
        result.add((animalId: item.animalId, label: item.animalLabel));
      }
    }
    return result;
  }

  List<CostumeItemModel> shopItemsForAnimal(
    String animalId, {
    CostumeCategory? category,
  }) {
    return kCostumeCatalog
        .where(
          (item) =>
              item.animalId == animalId &&
              (category == null || item.category == category),
        )
        .toList();
  }

  bool isCostumeOwned(String itemId) => _ownedCostumeIds.contains(itemId);

  void _ensureTodayPreviewBucket() {
    final now = DateTime.now();
    final key =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (_previewCountDateKey != key) {
      _previewCountDateKey = key;
      _dailyPreviewCounts.clear();
    }
  }

  int remainingPreviewCount(String itemId) {
    _ensureTodayPreviewBucket();
    final used = _dailyPreviewCounts[itemId] ?? 0;
    return max<int>(0, maxDailyCostumePreviews - used);
  }

  Future<void> setShowOwnedCostumesOnly(bool value) async {
    _showOwnedCostumesOnly = value;
    notifyListeners();
    await _saveState();
  }

  List<LabelModel> get visibleTabs {
    if (_currentMode == PlayMode.revival) {
      return _revivalLabels;
    }
    if (_currentMode == PlayMode.dj) {
      return _djLabels;
    }
    if (_currentMode == PlayMode.concert) {
      return _concertPacks.values
          .map(
            (p) => LabelModel(
              id: p.concertId,
              name: p.tabName,
              maxButtons: p.buttons.length,
              gridColumns: 2,
              buttons: p.buttons,
            ),
          )
          .toList();
    }
    return _standardLabels;
  }

  List<LabelModel> get revivalLabels => List.unmodifiable(_revivalLabels);
  String get activeRevivalLabelId => _activeRevivalLabelId;

  List<RevivalClipModel> clipsForRevivalTab(String tabId) {
    return _revivalClips.where((c) => c.tabId == tabId).toList();
  }

  bool isRevivalTabFull(String tabId) {
    return clipsForRevivalTab(tabId).length >= maxRevivalClipsPerTab;
  }

  LabelModel? firstAvailableRevivalTab() {
    for (final tab in _revivalLabels) {
      if (!isRevivalTabFull(tab.id)) {
        return tab;
      }
    }
    return null;
  }

  LabelModel get currentLabel {
    if (_currentMode == PlayMode.revival) {
      return _revivalLabels.firstWhere(
        (l) => l.id == _activeRevivalLabelId,
        orElse: () => _revivalLabels.first,
      );
    }
    if (_currentMode == PlayMode.dj) {
      return _djLabels.firstWhere(
        (l) => l.id == _activeDjLabelId,
        orElse: () => _djLabels.first,
      );
    }
    if (_currentMode == PlayMode.concert) {
      final pack = _activeConcertPack;
      if (pack != null) {
        return LabelModel(
          id: pack.concertId,
          name: pack.tabName,
          maxButtons: pack.buttons.length,
          gridColumns: 2,
          buttons: pack.buttons,
        );
      }
    }
    return _standardLabels.firstWhere(
      (l) => l.id == _activeStandardLabelId,
      orElse: () => _standardLabels.first,
    );
  }

  List<RevivalClipModel> get currentRevivalClips {
    final activeTabId = currentLabel.id;
    return _revivalClips.where((c) => c.tabId == activeTabId).toList();
  }

  static String formatTabDisplayName(String rawName) {
    final stripped = rawName.replaceAll(RegExp(r'#[^#]*#'), '').trim();
    return stripped.isEmpty ? 'タブ' : stripped;
  }

  static bool tabHasCatTag(String rawName) {
    return RegExp(r'#ねこ#', caseSensitive: false).hasMatch(rawName);
  }

  String get activeBackgroundAssetPath {
    if (_currentMode == PlayMode.concert) {
      return _activeConcertPack?.mainImageAsset ?? 'concert_main.png';
    }
    if (tabHasCatTag(currentLabel.name)) {
      return 'assets/images/bg_cat.png';
    }
    return 'assets/images/bg_main.png';
  }

  int get totalRecordedTimelineMs {
    int maxEventEndMs = 0;
    for (final ev in _recordedEvents) {
      final dur = (ev.playDurationMs != null && ev.playDurationMs! > 0)
          ? ev.playDurationMs!
          : (ev.buttonDurationMs != null && ev.buttonDurationMs! > ev.seekMs
              ? ev.buttonDurationMs! - ev.seekMs
              : 4000);
      maxEventEndMs = max<int>(maxEventEndMs, ev.elapsedMs + dur);
    }
    final liveMs = _isRecordingBuffer && _recordingStartedAt != null
        ? DateTime.now().difference(_recordingStartedAt!).inMilliseconds
        : _lastRecordedTimelineMs;
    return min<int>(
      maxRecordingBufferSec * 1000,
      max<int>(liveMs, maxEventEndMs),
    );
  }

  List<double> buildRecordedTimelineWaveformBars({
    required int totalTimelineMs,
    int barCount = 72,
  }) {
    final safeTotalMs = max<int>(500, totalTimelineMs);
    final safeCount = max<int>(12, barCount);
    final bars = List<double>.filled(safeCount, 0.04);
    for (final ev in _recordedEvents) {
      final startMs = ev.elapsedMs.clamp(0, safeTotalMs);
      final spanMs = max<int>(
        250,
        (ev.playDurationMs != null && ev.playDurationMs! > 0)
            ? ev.playDurationMs!
            : (ev.buttonDurationMs != null && ev.buttonDurationMs! > ev.seekMs
                ? ev.buttonDurationMs! - ev.seekMs
                : 4000),
      );
      final endMs = (startMs + spanMs).clamp(0, safeTotalMs);
      final sIdx = ((startMs / safeTotalMs) * safeCount).floor().clamp(0, safeCount - 1);
      final eIdx = ((endMs / safeTotalMs) * safeCount).ceil().clamp(sIdx + 1, safeCount);
      final peak = (0.45 + 0.55 * ev.volume.clamp(0.1, 1.0)).clamp(0.35, 1.0);
      for (int i = sIdx; i < eIdx; i++) {
        bars[i] = max<double>(bars[i], peak);
      }
    }
    return bars;
  }

  Future<List<double>> loadWaveformBars({
    required String filePath,
    required bool isAsset,
    int barCount = 64,
  }) async {
    final cacheKey = '${isAsset ? 'asset' : 'file'}:$filePath:$barCount';
    final cached = _waveformCache[cacheKey];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    try {
      Uint8List? bytes;
      if (isAsset) {
        final data = await rootBundle.load(filePath);
        bytes = data.buffer.asUint8List();
      } else {
        final file = File(filePath);
        if (await file.exists()) {
          bytes = await file.readAsBytes();
        }
      }

      if (bytes != null && bytes.isNotEmpty) {
        final bars = _extractWaveformFromBytes(bytes, barCount);
        _waveformCache[cacheKey] = bars;
        return bars;
      }
    } catch (_) {}

    final fallback = _fallbackWaveform(filePath, barCount);
    _waveformCache[cacheKey] = fallback;
    return fallback;
  }

  List<double> _extractWaveformFromBytes(Uint8List bytes, int barCount) {
    final int len = bytes.length;
    if (len < 64) {
      return _fallbackWaveform('short', barCount);
    }
    final int headerSkip = min<int>(256, len ~/ 8);
    final int usableLen = max<int>(1, len - headerSkip);
    final int step = max<int>(1, usableLen ~/ barCount);
    final raw = List<double>.filled(barCount, 0.05);
    double maxPeak = 0.001;

    for (int i = 0; i < barCount; i++) {
      final int start = headerSkip + i * step;
      final int end = min<int>(len, start + step);
      if (start >= end) {
        raw[i] = 0.04;
        continue;
      }
      int sum = 0;
      int count = 0;
      for (int j = start; j < end; j += 2) {
        final centered = (bytes[j] - 128).abs();
        sum += centered;
        count++;
      }
      final avg = count > 0 ? (sum / count) / 128.0 : 0.0;
      raw[i] = avg;
      if (avg > maxPeak) {
        maxPeak = avg;
      }
    }

    return List<double>.generate(barCount, (i) {
      final norm = (raw[i] / maxPeak).clamp(0.0, 1.0);
      if (norm < 0.08) return 0.03;
      return (0.14 + pow(norm, 0.75) * 0.86).clamp(0.14, 1.0).toDouble();
    });
  }

  List<double> _fallbackWaveform(String seedStr, int barCount) {
    int hash = 17;
    for (int i = 0; i < seedStr.length; i++) {
      hash = (hash * 31 + seedStr.codeUnitAt(i)) & 0x7fffffff;
    }
    return List<double>.generate(barCount, (i) {
      final env = (0.35 + 0.65 * sin((i / max<int>(1, barCount - 1)) * pi)).abs();
      final wave = (0.35 + 0.65 * sin(i * 0.65 + (hash % 100) * 0.1).abs());
      final v = (env * wave).clamp(0.05, 1.0).toDouble();
      return (i % 9 == 0) ? 0.04 : v;
    });
  }

  Future<void> init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration(
          avAudioSessionCategory: AVAudioSessionCategory.playback,
          avAudioSessionCategoryOptions:
              AVAudioSessionCategoryOptions.mixWithOthers,
          avAudioSessionMode: AVAudioSessionMode.defaultMode,
          androidAudioAttributes: AndroidAudioAttributes(
            contentType: AndroidAudioContentType.music,
            usage: AndroidAudioUsage.media,
          ),
          androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        ),
      );
    } catch (_) {}

    _singleCompletionSub ??= _singlePlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _onSingleOrMultiTrackCompleted();
      }
    });

    for (int i = 0; i < _multiPlayers.length; i++) {
      _multiCompletionSubs[i] ??= _multiPlayers[i].playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          _onSingleOrMultiTrackCompleted();
        }
      });
    }

    await _loadState();
    _ensureTodayPreviewBucket();
    await _cleanupExpiredConcertTickets();
    await cleanupEndedConcertTabs();
    notifyListeners();
  }

  void _onSingleOrMultiTrackCompleted() {
    if (_currentMode == PlayMode.autoTimer &&
        _autoTimerPlayToEnd &&
        _autoTimerStartedByUser &&
        !_isSelectionDeleteMode) {
      _isPlayingAutoTrack = false;
      unawaited(_triggerNextAutoTimerTrack());
    }
  }

  Future<void> markFirstLaunchPrecautionsShown() async {
    if (_hasShownFirstLaunchPrecautions) return;
    _hasShownFirstLaunchPrecautions = true;
    notifyListeners();
    await _saveState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final savedLang = decoded['appLanguage'] as String?;
        if (savedLang != null) {
          for (final l in AppLanguage.values) {
            if (l.name == savedLang) {
              _appLanguage = l;
              break;
            }
          }
        }
        _isFullScreen = decoded['isFullScreen'] as bool? ?? false;
        _autoIntervalSec =
            (decoded['autoIntervalSec'] as int? ?? 10).clamp(3, 120);
        final rawPattern = decoded['autoTimerPattern'] as String?;
        if (rawPattern != null) {
          for (final p in AutoTimerPattern.values) {
            if (p.name == rawPattern) {
              _autoTimerPattern = p;
              break;
            }
          }
        }
        _autoTimerPlayToEnd = decoded['autoTimerPlayToEnd'] as bool? ?? false;
        final rawRevPattern = decoded['revivalPattern'] as String?;
        if (rawRevPattern != null) {
          for (final p in AutoTimerPattern.values) {
            if (p.name == rawRevPattern) {
              _revivalPattern = p;
              break;
            }
          }
        }
        _hasShownFirstLaunchPrecautions =
            decoded['hasShownFirstLaunchPrecautions'] as bool? ?? false;

        final stdList = (decoded['standardLabels'] as List<dynamic>? ?? [])
            .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        if (stdList.isNotEmpty) {
          _standardLabels = stdList;
          _activeStandardLabelId =
              decoded['activeStandardLabelId'] as String? ?? stdList.first.id;
          if (!_standardLabels.any((l) => l.id == _activeStandardLabelId)) {
            _activeStandardLabelId = _standardLabels.first.id;
          }
        }

        final djList = (decoded['djLabels'] as List<dynamic>? ?? [])
            .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        if (djList.isNotEmpty) {
          _djLabels = djList;
          _activeDjLabelId =
              decoded['activeDjLabelId'] as String? ?? djList.first.id;
          if (!_djLabels.any((l) => l.id == _activeDjLabelId)) {
            _activeDjLabelId = _djLabels.first.id;
          }
        }

        final revLabelList = (decoded['revivalLabels'] as List<dynamic>? ?? [])
            .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        if (revLabelList.isNotEmpty) {
          _revivalLabels = revLabelList;
          _activeRevivalLabelId =
              decoded['activeRevivalLabelId'] as String? ?? revLabelList.first.id;
          if (!_revivalLabels.any((l) => l.id == _activeRevivalLabelId)) {
            _activeRevivalLabelId = _revivalLabels.first.id;
          }
        }

        final clipsList = (decoded['revivalClips'] as List<dynamic>? ?? [])
            .map((e) =>
                RevivalClipModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        _revivalClips
          ..clear()
          ..addAll(clipsList);

        final ownedList = (decoded['ownedCostumeIds'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList();
        _ownedCostumeIds
          ..clear()
          ..addAll(ownedList);

        _previewCountDateKey = decoded['previewCountDateKey'] as String? ?? '';
        final rawCounts = decoded['dailyPreviewCounts'] as Map<String, dynamic>?;
        _dailyPreviewCounts.clear();
        if (rawCounts != null) {
          rawCounts.forEach((k, v) {
            if (v is int) _dailyPreviewCounts[k] = v;
          });
        }
        _showOwnedCostumesOnly =
            decoded['showOwnedCostumesOnly'] as bool? ?? false;

        final ticketsRaw = (decoded['concertTickets'] as List<dynamic>? ?? [])
            .map((e) => ConcertTicketEntry.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .toList();
        _concertTickets
          ..clear()
          ..addAll(ticketsRaw);

        final packsRaw = (decoded['concertPacks'] as List<dynamic>? ?? [])
            .map((e) =>
                ConcertPackModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        _concertPacks.clear();
        for (final p in packsRaw) {
          _concertPacks[p.concertId] = p;
        }
        _activeConcertId = decoded['activeConcertId'] as String?;
        _concertStageVisible = decoded['concertStageVisible'] as bool? ?? true;
      } catch (_) {}
    }

    if (_standardLabels.isEmpty) {
      final initialLabel = LabelModel(
        id: 'label_1',
        name: 'メイン展示',
        maxButtons: 4,
        gridColumns: 3,
      );
      _standardLabels = [initialLabel];
      _activeStandardLabelId = initialLabel.id;
    }

    if (_djLabels.isEmpty) {
      final initialDj = LabelModel(
        id: 'dj_label_1',
        name: 'DJフロア1',
        maxButtons: 4,
        gridColumns: 3,
      );
      _djLabels = [initialDj];
      _activeDjLabelId = initialDj.id;
    }

    if (_revivalLabels.isEmpty) {
      final initialRev = LabelModel(
        id: 'revival_label_1',
        name: 'リバイバル1',
        maxButtons: maxRevivalClipsPerTab,
        gridColumns: 3,
      );
      _revivalLabels = [initialRev];
      _activeRevivalLabelId = initialRev.id;
    }

    for (int i = 0; i < _revivalClips.length; i++) {
      final c = _revivalClips[i];
      if (!_revivalLabels.any((l) => l.id == c.tabId)) {
        _revivalClips[i] = RevivalClipModel(
          id: c.id,
          title: c.title,
          tabId: _revivalLabels.first.id,
          events: c.events,
          audioFilePath: c.audioFilePath,
          durationMs: c.durationMs,
          createdAtEpochMs: c.createdAtEpochMs,
          volume: c.volume,
          isNew: c.isNew,
        );
      }
    }

    if (_concertPacks.isEmpty) {
      _seedSampleConcertPacks();
    }
    _activeConcertId ??= _concertPacks.keys.first;
  }

  void _seedSampleConcertPacks() {
    final pack1 = ConcertPackModel(
      concertId: 'concert_neon_live_2026',
      tabName: 'ネオンライブ2026',
      zipFileName: 'concert_neon_live_2026.zip',
      fileSizeBytes: 6 * 1024 * 1024,
      downloadedBytes: 0,
      isCompleted: false,
      mainImageAsset: 'concert_main.png',
      stageGifAssets: [
        'concert_stage01.gif',
        'concert_stage02.gif',
        'concert_stage03.gif',
      ],
      buttonNormalAsset: 'concert_normal.png',
      buttonActiveAsset: 'concert_active.gif',
      buttons: List.generate(
        4,
        (i) => SoundButtonModel(
          id: 'c_neon_btn_${i + 1}',
          title: 'コール＆ソング #${(i + 1).toString().padLeft(2, '0')}',
          filePath: 'assets/audio/app_main_song.mp3',
          isAsset: true,
          rangeStartMs: (i * 1500).clamp(0, 6000),
          rangeEndMs: ((i + 1) * 1500 + 1000).clamp(1500, 9000),
          volume: 1.0,
          normalAssetPath: 'concert_normal.png',
          activeAssetPath: 'concert_active.gif',
        ),
      ),
    );
    _concertPacks[pack1.concertId] = pack1;
  }

  Future<void> _saveState({bool throwOnFailure = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'appLanguage': _appLanguage.name,
      'isFullScreen': _isFullScreen,
      'autoIntervalSec': _autoIntervalSec,
      'autoTimerPattern': _autoTimerPattern.name,
      'autoTimerPlayToEnd': _autoTimerPlayToEnd,
      'revivalPattern': _revivalPattern.name,
      'hasShownFirstLaunchPrecautions': _hasShownFirstLaunchPrecautions,
      'activeStandardLabelId': _activeStandardLabelId,
      'standardLabels': _standardLabels.map((l) => l.toJson()).toList(),
      'activeDjLabelId': _activeDjLabelId,
      'djLabels': _djLabels.map((l) => l.toJson()).toList(),
      'activeRevivalLabelId': _activeRevivalLabelId,
      'revivalLabels': _revivalLabels.map((l) => l.toJson()).toList(),
      'revivalClips': _revivalClips.map((c) => c.toJson()).toList(),
      'ownedCostumeIds': _ownedCostumeIds.toList(),
      'previewCountDateKey': _previewCountDateKey,
      'dailyPreviewCounts': _dailyPreviewCounts,
      'showOwnedCostumesOnly': _showOwnedCostumesOnly,
      'concertTickets': _concertTickets.map((t) => t.toJson()).toList(),
      'concertPacks': _concertPacks.values.map((p) => p.toJson()).toList(),
      'activeConcertId': _activeConcertId,
      'concertStageVisible': _concertStageVisible,
    };
    final saved = await prefs.setString(_storageKey, jsonEncode(payload));
    if (!saved && throwOnFailure) {
      throw StateError('アプリデータの保存に失敗しました。');
    }
  }

  Future<void> _cleanupExpiredConcertTickets() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final before = _concertTickets.length;
    _concertTickets.removeWhere((t) => !t.isValidAt(now));
    if (_concertTickets.length != before) {
      await _saveState();
    }
  }

  Future<void> grantConcertTicketFromAd() async {
    await _cleanupExpiredConcertTickets();
    final now = DateTime.now().millisecondsSinceEpoch;
    const threeDaysMs = 3 * 24 * 60 * 60 * 1000;
    _concertTickets.add(
      ConcertTicketEntry(
        id: 'ticket_${now}_${_rng.nextInt(9999)}',
        expiresAtEpochMs: now + threeDaysMs,
      ),
    );
    notifyListeners();
    await _saveState();
  }

  Future<bool> consumeOneConcertTicket() async {
    await _cleanupExpiredConcertTickets();
    final now = DateTime.now().millisecondsSinceEpoch;
    _concertTickets.sort((a, b) => a.expiresAtEpochMs.compareTo(b.expiresAtEpochMs));
    final idx = _concertTickets.indexWhere((t) => t.isValidAt(now));
    if (idx < 0) return false;
    _concertTickets.removeAt(idx);
    notifyListeners();
    await _saveState();
    return true;
  }

  Future<void> cleanupEndedConcertTabs() async {
    final availableZips = availableStorageZipNames;
    final endedIds = _concertPacks.entries
        .where((e) => !availableZips.contains(e.value.zipFileName))
        .map((e) => e.key)
        .toList();
    if (endedIds.isEmpty) return;
    for (final id in endedIds) {
      _concertPacks.remove(id);
      _concertOnButtonIds.removeWhere((btnId) => btnId.startsWith(id));
    }
    if (_activeConcertId != null && !_concertPacks.containsKey(_activeConcertId)) {
      _activeConcertId = _concertPacks.isNotEmpty ? _concertPacks.keys.first : null;
    }
    notifyListeners();
    await _saveState();
  }

  Future<bool> downloadAndUnpackConcertPack(String concertId) async {
    final pack = _concertPacks[concertId];
    if (pack == null) return false;
    if (pack.isCompleted) return true;

    final total = max<int>(1024, pack.fileSizeBytes);
    int current = pack.downloadedBytes.clamp(0, total);
    final chunkStep = max<int>(256 * 1024, total ~/ 4);

    while (current < total) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      current = min<int>(total, current + chunkStep);
      pack.downloadedBytes = current;
      notifyListeners();
      await _saveState();
    }

    pack.isCompleted = true;
    pack.downloadedBytes = total;
    notifyListeners();
    await _saveState();
    return true;
  }

  Future<void> selectConcertTab(String concertId) async {
    if (!_concertPacks.containsKey(concertId)) return;
    _activeConcertId = concertId;
    _concertStageIndex = 0;
    await stopAllPlayback();
    notifyListeners();
    await _saveState();
  }

  void setConcertStageVisible(bool visible) {
    if (_concertStageVisible == visible) return;
    _concertStageVisible = visible;
    notifyListeners();
    unawaited(_saveState());
  }

  void _cycleConcertStageGifIfMulti() {
    final pack = _activeConcertPack;
    if (pack == null || pack.stageGifAssets.length <= 1) return;
    if (pack.stageGifAssets.length >= 3) {
      if (_concertStageIndex == 1) {
        _concertStageIndex = 2;
      } else {
        _concertStageIndex = 1;
      }
    } else {
      _concertStageIndex = (_concertStageIndex + 1) % pack.stageGifAssets.length;
    }
  }

  Future<void> onConcertButtonTapped(SoundButtonModel btn) async {
    final isCurrentlyOn = _concertOnButtonIds.contains(btn.id);
    if (isCurrentlyOn) {
      _concertOnButtonIds.remove(btn.id);
      await stopAllPlayback();
      notifyListeners();
      return;
    }

    _concertOnButtonIds
      ..clear()
      ..add(btn.id);
    _cycleConcertStageGifIfMulti();
    await onButtonTapped(btn);
  }

  Future<void> enterSelectionDeleteMode() async {
    _cancelAutoTimer();
    await stopAllPlayback();
    await stopPreviewPlayback();
    _selectedDeleteIds.clear();
    _isSelectionDeleteMode = true;
    notifyListeners();
  }

  void cancelSelectionDeleteMode() {
    _selectedDeleteIds.clear();
    _isSelectionDeleteMode = false;
    if (_currentMode == PlayMode.autoTimer && _autoTimerStartedByUser) {
      _restartAutoTimer();
    }
    notifyListeners();
  }

  void toggleSelectionForDelete(String id) {
    if (!_isSelectionDeleteMode) return;
    if (_selectedDeleteIds.contains(id)) {
      _selectedDeleteIds.remove(id);
    } else {
      _selectedDeleteIds.add(id);
    }
    notifyListeners();
  }

  Future<void> executeSelectionDelete() async {
    if (!_isSelectionDeleteMode) return;
    final targetIds = Set<String>.from(_selectedDeleteIds);
    _selectedDeleteIds.clear();
    _isSelectionDeleteMode = false;

    if (targetIds.isEmpty) {
      notifyListeners();
      return;
    }

    if (_currentMode == PlayMode.revival) {
      _revivalClips.removeWhere((c) => targetIds.contains(c.id));
    } else {
      final lbl = currentLabel;
      lbl.buttons.removeWhere((b) => targetIds.contains(b.id));
    }

    _activeButtonIds.removeAll(targetIds);
    if (_playingRevivalClipId != null &&
        targetIds.contains(_playingRevivalClipId)) {
      _playingRevivalClipId = null;
    }

    notifyListeners();
    await _saveState();
  }

  void toggleFullScreen() {
    _isFullScreen = !_isFullScreen;
    notifyListeners();
    unawaited(_saveState());
  }

  Future<bool> setPlayMode(PlayMode mode) async {
    _isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();
    _cancelAutoTimer();
    _autoTimerStartedByUser = false;
    _isPlayingAutoTrack = false;
    await stopAllPlayback();
    await stopPreviewPlayback();

    final wasRecording = _isRecordingBuffer;
    if (wasRecording) {
      _stopBufferRecordingInternal();
    }

    if (mode != PlayMode.revival) {
      _lastNonRevivalMode = mode;
    }
    _currentMode = mode;
    _sequentialCursor = 0;
    _revivalSequentialCursor = 0;
    notifyListeners();
    await _saveState();

    if (wasRecording && _recordedEvents.isNotEmpty) {
      return true;
    }
    return false;
  }

  Future<void> selectLabel(String labelId) async {
    if (_currentMode == PlayMode.concert) {
      await selectConcertTab(labelId);
      return;
    }
    _isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();
    await stopAllPlayback();
    if (_currentMode == PlayMode.revival) {
      if (_activeRevivalLabelId != labelId) {
        _activeRevivalLabelId = labelId;
        _revivalSequentialCursor = 0;
        _lastPlayedRevivalClipIdForRepeat = null;
        notifyListeners();
        await _saveState();
      }
      return;
    }
    if (_currentMode == PlayMode.dj) {
      if (_activeDjLabelId != labelId) {
        _activeDjLabelId = labelId;
        _sequentialCursor = 0;
        notifyListeners();
        await _saveState();
      }
      return;
    }
    if (_activeStandardLabelId != labelId) {
      _activeStandardLabelId = labelId;
      _sequentialCursor = 0;
      notifyListeners();
      await _saveState();
    }
  }

  void renameTab(String tabId, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final targetList =
        _currentMode == PlayMode.revival ? _revivalLabels : _standardLabels;
    for (final lbl in targetList) {
      if (lbl.id == tabId) {
        lbl.name = trimmed;
        break;
      }
    }
    notifyListeners();
    unawaited(_saveState());
  }

  void setGridColumns(int cols) {
    final clamped = cols.clamp(2, 4);
    if (_currentMode == PlayMode.concert) return;
    final lbl = currentLabel;
    if (lbl.gridColumns == clamped) return;
    lbl.gridColumns = clamped;
    notifyListeners();
    unawaited(_saveState());
  }

  Future<void> setAutoIntervalSec(int sec) async {
    _autoIntervalSec = sec.clamp(3, 120);
    if (_currentMode == PlayMode.autoTimer &&
        !_autoTimerPlayToEnd &&
        _autoTimerStartedByUser &&
        !_isSelectionDeleteMode) {
      _restartAutoTimer();
    }
    notifyListeners();
    await _saveState();
  }

  Future<void> toggleAutoTimerPlayToEnd() async {
    _autoTimerPlayToEnd = !_autoTimerPlayToEnd;
    await stopAllPlayback();
    _isPlayingAutoTrack = false;
    if (_currentMode == PlayMode.autoTimer &&
        _autoTimerStartedByUser &&
        !_isSelectionDeleteMode) {
      if (_autoTimerPlayToEnd) {
        _cancelAutoTimer();
        unawaited(_triggerNextAutoTimerTrack());
      } else {
        _restartAutoTimer();
      }
    }
    notifyListeners();
    await _saveState();
  }

  Future<void> cycleAutoTimerPattern() async {
    final values = AutoTimerPattern.values;
    final nextIdx = (values.indexOf(_autoTimerPattern) + 1) % values.length;
    _autoTimerPattern = values[nextIdx];
    _sequentialCursor = 0;
    _lastAutoTriggeredButtonId = null;
    await stopAllPlayback();
    _isPlayingAutoTrack = false;
    if (_currentMode == PlayMode.autoTimer &&
        _autoTimerStartedByUser &&
        !_isSelectionDeleteMode) {
      if (_autoTimerPlayToEnd) {
        _cancelAutoTimer();
        unawaited(_triggerNextAutoTimerTrack());
      } else {
        _restartAutoTimer();
      }
    }
    notifyListeners();
    await _saveState();
  }

  Future<void> cycleRevivalPattern() async {
    final values = AutoTimerPattern.values;
    final nextIdx = (values.indexOf(_revivalPattern) + 1) % values.length;
    _revivalPattern = values[nextIdx];
    _revivalSequentialCursor = 0;
    await stopAllPlayback();
    notifyListeners();
    await _saveState();
  }

  Future<void> grantExtraButtonsForCurrentTab({
    required bool fullPurchase,
  }) async {
    if (_currentMode == PlayMode.concert) return;
    final lbl = currentLabel;
    if (fullPurchase) {
      lbl.maxButtons = maxButtonsPerLabel;
    } else {
      lbl.maxButtons = min<int>(maxButtonsPerLabel, lbl.maxButtons + 2);
    }
    notifyListeners();
    await _saveState();
  }

  Future<void> addLabelWithOption({
    required String name,
    required bool fullCapacityPurchase,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final isDj = _currentMode == PlayMode.dj;
    final now = DateTime.now().millisecondsSinceEpoch;
    final newLabel = LabelModel(
      id: '${isDj ? 'dj_label' : 'label'}_${now}_${_rng.nextInt(9999)}',
      name: trimmed,
      maxButtons: fullCapacityPurchase ? maxButtonsPerLabel : 4,
      gridColumns: 3,
    );
    if (isDj) {
      _djLabels.add(newLabel);
      _activeDjLabelId = newLabel.id;
    } else {
      _standardLabels.add(newLabel);
      _activeStandardLabelId = newLabel.id;
    }
    _sequentialCursor = 0;
    await stopAllPlayback();
    notifyListeners();
    await _saveState();
  }

  Future<LabelModel?> purchaseNewRevivalTab({String? name}) async {
    if (_revivalLabels.length >= maxRevivalTabs) {
      return null;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final nextIndex = _revivalLabels.length + 1;
    final resolvedName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : 'リバイバル$nextIndex';
    final newTab = LabelModel(
      id: 'revival_label_${now}_${_rng.nextInt(9999)}',
      name: resolvedName,
      maxButtons: maxRevivalClipsPerTab,
      gridColumns: 3,
    );
    _revivalLabels.add(newTab);
    _activeRevivalLabelId = newTab.id;
    _revivalSequentialCursor = 0;
    notifyListeners();
    await _saveState();
    return newTab;
  }

  Future<(PickedAudioCandidate?, String?)> pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac'],
      );
      if (result == null || result.files.isEmpty) {
        return (null, null);
      }
      final picked = result.files.first;
      final path = picked.path;
      if (path == null || path.isEmpty) {
        return (null, '音声ファイルのパスを取得できませんでした');
      }

      final dotIdx = picked.name.lastIndexOf('.');
      final cleanTitle =
          dotIdx > 0 ? picked.name.substring(0, dotIdx) : picked.name;

      int? durationMs;
      final probe = AudioPlayer();
      try {
        await probe.setFilePath(path);
        durationMs = probe.duration?.inMilliseconds;
      } catch (_) {}
      await probe.dispose();

      return (
        PickedAudioCandidate(
          filePath: path,
          isAsset: false,
          title: cleanTitle.isEmpty ? 'サウンド' : cleanTitle,
          durationMs: durationMs,
        ),
        null,
      );
    } catch (e) {
      return (null, '音声選択に失敗しました: $e');
    }
  }

  PickedAudioCandidate candidateFromCostume(CostumeItemModel item) {
    final computedDuration = item.defaultEndMs != null
        ? max<int>(500, item.defaultEndMs! - item.defaultStartMs)
        : 4000;
    return PickedAudioCandidate(
      filePath: item.assetPath,
      isAsset: true,
      title: item.title,
      durationMs: computedDuration,
    );
  }

  Future<void> placeButtonInCurrentLabel({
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
    if (_currentMode == PlayMode.concert) return;
    final lbl = currentLabel;
    if (lbl.remainingButtons <= 0) return;

    final isDj = _currentMode == PlayMode.dj;
    final resolvedTitle = title.trim().isEmpty ? candidate.title : title.trim();
    final newBtn = SoundButtonModel(
      id: 'btn_${DateTime.now().millisecondsSinceEpoch}_${_rng.nextInt(99999)}',
      title: resolvedTitle,
      filePath: candidate.filePath,
      isAsset: candidate.isAsset,
      durationMs: candidate.durationMs,
      dopagakiRandom: isDj ? false : dopagakiRandom,
      rangeStartMs: max<int>(0, rangeStartMs),
      rangeEndMs: rangeEndMs,
      volume: volume.clamp(0.0, 1.0),
      djPlayType: djPlayType,
      djTouchDurationMs: djTouchDurationMs.clamp(100, 60000),
      costumeId: costumeId,
      normalAssetPath: normalAssetPath,
      activeAssetPath: activeAssetPath,
    );

    lbl.buttons.add(newBtn);
    notifyListeners();
    await _saveState();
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
    for (final list in [_standardLabels, _djLabels]) {
      for (final lbl in list) {
        for (final btn in lbl.buttons) {
          if (btn.id == buttonId) {
            final trimmed = title.trim();
            if (trimmed.isNotEmpty) {
              btn.title = trimmed;
            }
            btn.dopagakiRandom = dopagakiRandom;
            btn.rangeStartMs = max<int>(0, rangeStartMs);
            btn.rangeEndMs = rangeEndMs;
            btn.volume = volume.clamp(0.0, 1.0);
            if (djPlayType != null) {
              btn.djPlayType = djPlayType;
            }
            if (djTouchDurationMs != null) {
              btn.djTouchDurationMs = djTouchDurationMs.clamp(100, 60000);
            }
            notifyListeners();
            unawaited(_saveState());
            return;
          }
        }
      }
    }
  }

  Future<void> deleteButton(String buttonId) async {
    _activeButtonIds.remove(buttonId);
    for (final list in [_standardLabels, _djLabels]) {
      for (final lbl in list) {
        lbl.buttons.removeWhere((b) => b.id == buttonId);
      }
    }
    notifyListeners();
    await _saveState();
  }

  void moveOrSwapButton(int fromIndex, int toIndex) {
    final lbl = currentLabel;
    final buttons = lbl.buttons;
    if (fromIndex < 0 ||
        fromIndex >= buttons.length ||
        toIndex < 0 ||
        toIndex >= buttons.length ||
        fromIndex == toIndex) {
      return;
    }
    final moved = buttons.removeAt(fromIndex);
    buttons.insert(toIndex, moved);
    notifyListeners();
    unawaited(_saveState());
  }

  Future<void> onShopCatButtonPressed(CostumeItemModel item) async {
    _ensureTodayPreviewBucket();
    if (remainingPreviewCount(item.id) <= 0) {
      return;
    }
    final used = _dailyPreviewCounts[item.id] ?? 0;
    _dailyPreviewCounts[item.id] = used + 1;
    await _saveState();

    await previewAudio(
      filePath: item.assetPath,
      isAsset: true,
      seekMs: item.defaultStartMs,
      volume: 1.0,
      durationMs: 3000,
      itemId: item.id,
    );
  }

  Future<void> purchaseCostumeItem(String itemId) async {
    if (_ownedCostumeIds.add(itemId)) {
      notifyListeners();
      await _saveState();
    }
  }

  Future<void> previewAudio({
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double volume,
    int? durationMs,
    String? itemId,
  }) async {
    await stopPreviewPlayback();
    _previewingItemId = itemId;
    notifyListeners();

    try {
      if (isAsset) {
        await _previewPlayer.setAsset(filePath);
      } else {
        await _previewPlayer.setFilePath(filePath);
      }
      await _previewPlayer.setVolume(volume.clamp(0.0, 1.0));
      if (seekMs > 0) {
        await _previewPlayer.seek(Duration(milliseconds: seekMs));
      }
      await _previewPlayer.play();

      if (durationMs != null && durationMs > 0) {
        final timer = Timer(Duration(milliseconds: durationMs), () {
          unawaited(stopPreviewPlayback());
        });
        _previewSubs.add(
          _previewPlayer.playerStateStream.listen((state) {
            if (state.processingState == ProcessingState.completed) {
              timer.cancel();
              _previewingItemId = null;
              notifyListeners();
            }
          }),
        );
      }
    } catch (_) {
      _previewingItemId = null;
      notifyListeners();
    }
  }

  Future<void> stopHoldCostumePreview() async {
    await stopPreviewPlayback();
  }

  Future<void> stopPreviewPlayback() async {
    for (final sub in _previewSubs) {
      await sub.cancel();
    }
    _previewSubs.clear();
    _previewingItemId = null;
    try {
      await _previewPlayer.stop();
    } catch (_) {}
    notifyListeners();
  }

  int _computeStartMsForButton(SoundButtonModel btn) {
    final int startMs = max<int>(0, btn.rangeStartMs);
    final int? rawEnd = btn.rangeEndMs;
    final int upperBound = rawEnd != null && rawEnd > startMs
        ? rawEnd
        : (btn.durationMs != null && btn.durationMs! > startMs
            ? btn.durationMs!
            : startMs + 5000);

    if (btn.dopagakiRandom && upperBound > startMs + 50) {
      return startMs + _rng.nextInt(upperBound - startMs);
    }
    return startMs;
  }

  int? _computePlayDurationMsForButton(SoundButtonModel btn, int chosenStartMs) {
    if (btn.rangeEndMs != null && btn.rangeEndMs! > chosenStartMs) {
      return btn.rangeEndMs! - chosenStartMs;
    }
    return null;
  }

  Future<void> onButtonTapped(
    SoundButtonModel btn, {
    bool fromAutoTimer = false,
  }) async {
    if (_isSelectionDeleteMode) {
      toggleSelectionForDelete(btn.id);
      return;
    }

    await stopPreviewPlayback();

    final buttons = currentLabel.buttons;
    final tappedIdx = buttons.indexWhere((b) => b.id == btn.id);
    if (tappedIdx >= 0) {
      _sequentialCursor = (tappedIdx + 1) % max<int>(1, buttons.length);
    }

    if (!fromAutoTimer) {
      _lastPlayedButtonIdForRepeat = btn.id;
      if (_currentMode == PlayMode.autoTimer) {
        _autoTimerStartedByUser = true;
        _lastAutoTriggeredButtonId = btn.id;
        if (_autoTimerPlayToEnd) {
          _cancelAutoTimer();
        } else {
          _restartAutoTimer();
        }
      }
    }

    final int startMs = _computeStartMsForButton(btn);
    final int? playDurationMs = _computePlayDurationMsForButton(btn, startMs);

    if (_currentMode == PlayMode.multi) {
      if (_activeButtonIds.contains(btn.id)) {
        final recordedIndex = _recordingMultiEventIndexes.remove(btn.id);
        if (recordedIndex != null) {
          _closeRecordedEventAtCurrentTime(recordedIndex);
        }
        _activeButtonIds.remove(btn.id);
        notifyListeners();
        return;
      }
      if (_activeButtonIds.length >= maxConcurrentMultiPlayers) {
        _glitchNonce++;
        notifyListeners();
        return;
      }
      if (_isRecordingBuffer) {
        final recordedDuration = playDurationMs ?? 4000;
        _recordTriggerEvent(
          title: btn.title,
          filePath: btn.filePath,
          isAsset: btn.isAsset,
          seekMs: startMs,
          playDurationMs: recordedDuration,
          volume: btn.volume,
          buttonDurationMs: btn.durationMs,
          normalAssetPath: btn.normalAssetPath,
          activeAssetPath: btn.activeAssetPath,
        );
        final index = _recordedEvents.length - 1;
        _recordingOpenEventIndexes.add(index);
        _recordingMultiEventIndexes[btn.id] = index;
      }
      _activeButtonIds.add(btn.id);
      notifyListeners();
      await _playOnFreeMultiPlayer(
        buttonId: btn.id,
        filePath: btn.filePath,
        isAsset: btn.isAsset,
        seekMs: startMs,
        volume: btn.volume,
        durationMs: playDurationMs,
      );
      return;
    }

    if (_isRecordingBuffer) {
      _closeOpenRecordedEventsAtCurrentTime();
      final recordedDuration = playDurationMs ??
          (btn.durationMs != null && btn.durationMs! > startMs
              ? btn.durationMs! - startMs
              : null);
      _recordTriggerEvent(
        title: btn.title,
        filePath: btn.filePath,
        isAsset: btn.isAsset,
        seekMs: startMs,
        playDurationMs: recordedDuration,
        volume: btn.volume,
        buttonDurationMs: btn.durationMs,
        normalAssetPath: btn.normalAssetPath,
        activeAssetPath: btn.activeAssetPath,
      );
      _recordingOpenEventIndexes.add(_recordedEvents.length - 1);
    }

    _activeButtonIds
      ..clear()
      ..add(btn.id);
    notifyListeners();

    await _playOnSinglePlayer(
      buttonId: btn.id,
      filePath: btn.filePath,
      isAsset: btn.isAsset,
      seekMs: startMs,
      volume: btn.volume,
      durationMs: playDurationMs,
    );
  }

  Future<void> _playOnSinglePlayer({
    required String buttonId,
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double volume,
    int? durationMs,
  }) async {
    try {
      await _singlePlayer.stop();
      if (isAsset) {
        await _singlePlayer.setAsset(filePath);
      } else {
        await _singlePlayer.setFilePath(filePath);
      }
      await _singlePlayer.setVolume(volume.clamp(0.0, 1.0));
      if (seekMs > 0) {
        await _singlePlayer.seek(Duration(milliseconds: seekMs));
      }
      await _singlePlayer.play();

      if (durationMs != null && durationMs > 0) {
        Timer(Duration(milliseconds: durationMs), () {
          if (_activeButtonIds.remove(buttonId)) {
            notifyListeners();
          }
          if (_currentMode == PlayMode.autoTimer &&
              _autoTimerPlayToEnd &&
              _autoTimerStartedByUser &&
              !_isSelectionDeleteMode) {
            _isPlayingAutoTrack = false;
            unawaited(_triggerNextAutoTimerTrack());
          }
        });
      }
    } catch (_) {
      _activeButtonIds.remove(buttonId);
      notifyListeners();
    }
  }

  Future<void> _playOnFreeMultiPlayer({
    required String buttonId,
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double volume,
    int? durationMs,
  }) async {
    AudioPlayer? target;
    for (final p in _multiPlayers) {
      if (!p.playing) {
        target = p;
        break;
      }
    }
    target ??= _multiPlayers.first;

    try {
      await target.stop();
      if (isAsset) {
        await target.setAsset(filePath);
      } else {
        await target.setFilePath(filePath);
      }
      await target.setVolume(volume.clamp(0.0, 1.0));
      if (seekMs > 0) {
        await target.seek(Duration(milliseconds: seekMs));
      }
      await target.play();

      final stopAfterMs = durationMs ?? 4000;
      Timer(Duration(milliseconds: stopAfterMs), () {
        unawaited(target!.stop());
        if (_activeButtonIds.remove(buttonId)) {
          notifyListeners();
        }
      });
    } catch (_) {
      _activeButtonIds.remove(buttonId);
      notifyListeners();
    }
  }

  void handleDjPointerMove(int pointerId, String? hoveredButtonId) {
    if (_isSelectionDeleteMode || _currentMode != PlayMode.dj) return;
    final prevBtnId = _djActiveButtonByPointer[pointerId];
    if (prevBtnId == hoveredButtonId) return;

    if (prevBtnId != null) {
      final recordedIndex = _recordingDjEventIndexes[pointerId];
      if (recordedIndex != null) {
        _closeRecordedEventAtCurrentTime(recordedIndex);
      }
      _stopDjHoldForPointer(pointerId, prevBtnId);
    }

    if (hoveredButtonId == null) {
      _djActiveButtonByPointer.remove(pointerId);
      notifyListeners();
      return;
    }

    final btn = currentLabel.buttons.cast<SoundButtonModel?>().firstWhere(
          (b) => b?.id == hoveredButtonId,
          orElse: () => null,
        );
    if (btn == null) return;

    _djActiveButtonByPointer[pointerId] = btn.id;
    final int startMs = _computeStartMsForButton(btn);
    final int? rangeRemainMs =
        (btn.rangeEndMs != null && btn.rangeEndMs! > startMs)
            ? (btn.rangeEndMs! - startMs)
            : null;

    if (_isRecordingBuffer) {
      final isTimed = btn.djPlayType == DjButtonPlayType.timed;
      final recordedDur = isTimed
          ? (rangeRemainMs != null
              ? min<int>(btn.djTouchDurationMs, rangeRemainMs)
              : btn.djTouchDurationMs)
          : rangeRemainMs;
      _recordTriggerEvent(
        title: btn.title,
        filePath: btn.filePath,
        isAsset: btn.isAsset,
        seekMs: startMs,
        playDurationMs: recordedDur,
        volume: btn.volume,
        buttonDurationMs: btn.durationMs,
        normalAssetPath: btn.normalAssetPath,
        activeAssetPath: btn.activeAssetPath,
      );
      if (!isTimed) {
        final index = _recordedEvents.length - 1;
        _recordingOpenEventIndexes.add(index);
        _recordingDjEventIndexes[pointerId] = index;
      }
    }

    if (btn.djPlayType == DjButtonPlayType.timed) {
      final playMs = rangeRemainMs != null
          ? max<int>(100, min<int>(btn.djTouchDurationMs, rangeRemainMs))
          : max<int>(100, btn.djTouchDurationMs);
      unawaited(
        _startDjTimedPlayback(
          buttonId: btn.id,
          filePath: btn.filePath,
          isAsset: btn.isAsset,
          seekMs: startMs,
          volume: btn.volume,
          durationMs: playMs,
        ),
      );
    } else {
      unawaited(
        _startDjHoldPlayback(
          pointerId: pointerId,
          buttonId: btn.id,
          filePath: btn.filePath,
          isAsset: btn.isAsset,
          seekMs: startMs,
          volume: btn.volume,
          maxDurationMs: rangeRemainMs,
        ),
      );
    }
    notifyListeners();
  }

  void handleDjPointerEnd(int pointerId) {
    final prevBtnId = _djActiveButtonByPointer.remove(pointerId);
    final recordedIndex = _recordingDjEventIndexes[pointerId];
    if (recordedIndex != null) {
      _closeRecordedEventAtCurrentTime(recordedIndex);
    }
    if (prevBtnId != null) {
      _stopDjHoldForPointer(pointerId, prevBtnId);
      notifyListeners();
    }
  }

  Future<void> _startDjHoldPlayback({
    required int pointerId,
    required String buttonId,
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double volume,
    int? maxDurationMs,
  }) async {
    final oldPlayer = _djHoldPlayersByPointer.remove(pointerId);
    if (oldPlayer != null) {
      try {
        await oldPlayer.stop();
        await oldPlayer.dispose();
      } catch (_) {}
    }

    final player = AudioPlayer();
    _djHoldPlayersByPointer[pointerId] = player;
    _activeButtonIds.add(buttonId);

    try {
      if (isAsset) {
        await player.setAsset(filePath);
      } else {
        await player.setFilePath(filePath);
      }
      await player.setVolume(volume.clamp(0.0, 1.0));
      if (seekMs > 0) {
        await player.seek(Duration(milliseconds: seekMs));
      }
      await player.play();

      if (maxDurationMs != null && maxDurationMs > 0) {
        Timer(Duration(milliseconds: maxDurationMs), () {
          if (_djActiveButtonByPointer[pointerId] == buttonId) {
            handleDjPointerEnd(pointerId);
          }
        });
      }
    } catch (_) {
      _djHoldPlayersByPointer.remove(pointerId);
      _recomputeActiveDjButtons();
      notifyListeners();
    }
  }

  void _stopDjHoldForPointer(int pointerId, String buttonId) {
    final player = _djHoldPlayersByPointer.remove(pointerId);
    if (player != null) {
      unawaited(() async {
        try {
          await player.stop();
          await player.dispose();
        } catch (_) {}
      }());
    }
    _recomputeActiveDjButtons();
  }

  void _recomputeActiveDjButtons() {
    _activeButtonIds.removeWhere(
      (id) => !_djActiveButtonByPointer.values.contains(id),
    );
  }

  Future<void> _startDjTimedPlayback({
    required String buttonId,
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double volume,
    required int durationMs,
  }) async {
    final token = ++_djTimedTokenSeq;
    final player = _djTimedPlayers[token % _djTimedPlayers.length];
    _activeButtonIds.add(buttonId);

    try {
      await player.stop();
      if (isAsset) {
        await player.setAsset(filePath);
      } else {
        await player.setFilePath(filePath);
      }
      await player.setVolume(volume.clamp(0.0, 1.0));
      if (seekMs > 0) {
        await player.seek(Duration(milliseconds: seekMs));
      }
      await player.play();

      final timer = Timer(Duration(milliseconds: durationMs), () {
        _djTimedTimers.remove(token);
        unawaited(player.stop());
        _activeButtonIds.remove(buttonId);
        notifyListeners();
      });
      _djTimedTimers[token] = timer;
    } catch (_) {
      _activeButtonIds.remove(buttonId);
      notifyListeners();
    }
  }

  void _cancelAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  void _restartAutoTimer() {
    _cancelAutoTimer();
    if (_currentMode != PlayMode.autoTimer ||
        !_autoTimerStartedByUser ||
        _autoTimerPlayToEnd ||
        _isSelectionDeleteMode) {
      return;
    }
    _autoTimer = Timer.periodic(Duration(seconds: _autoIntervalSec), (_) {
      if (_isSelectionDeleteMode) return;
      unawaited(_triggerNextAutoTimerTrack());
    });
  }

  SoundButtonModel? _pickNextAutoTimerButton(List<SoundButtonModel> buttons) {
    if (buttons.isEmpty) return null;

    if (_autoTimerPattern == AutoTimerPattern.singleRepeat) {
      if (_lastPlayedButtonIdForRepeat != null) {
        final found = buttons.cast<SoundButtonModel?>().firstWhere(
              (b) => b?.id == _lastPlayedButtonIdForRepeat,
              orElse: () => null,
            );
        if (found != null) return found;
      }
      return buttons.first;
    }

    if (_autoTimerPattern == AutoTimerPattern.sequential) {
      final idx = _sequentialCursor % buttons.length;
      _sequentialCursor = (idx + 1) % buttons.length;
      return buttons[idx];
    }

    if (buttons.length == 1) {
      return buttons.first;
    }
    final candidates =
        buttons.where((b) => b.id != _lastAutoTriggeredButtonId).toList();
    final pool = candidates.isNotEmpty ? candidates : buttons;
    final picked = pool[_rng.nextInt(pool.length)];
    _lastAutoTriggeredButtonId = picked.id;
    return picked;
  }

  Future<void> _triggerNextAutoTimerTrack() async {
    if (_isSelectionDeleteMode) return;
    if (_isPlayingAutoTrack && _autoTimerPlayToEnd) return;
    final buttons = currentLabel.buttons;
    if (buttons.isEmpty) return;
    final nextBtn = _pickNextAutoTimerButton(buttons);
    if (nextBtn == null) return;
    _isPlayingAutoTrack = true;
    try {
      await onButtonTapped(nextBtn, fromAutoTimer: true);
    } finally {
      if (!_autoTimerPlayToEnd) {
        _isPlayingAutoTrack = false;
      }
    }
  }

  Future<bool> toggleBufferRecording() async {
    if (!_isRecordingBuffer) {
      if (_recordingAutoStopped) {
        _recordingAutoStopped = false;
        notifyListeners();
        return false;
      }
      _isRecordingBuffer = true;
      _recordingAutoStopped = false;
      _recordedBufferSec = 0;
      _recordingStartedAt = DateTime.now();
      _lastRecordedTimelineMs = 0;
      _recordedEvents.clear();
      _recordingOpenEventIndexes.clear();
      _recordingDjEventIndexes.clear();
      _recordingMultiEventIndexes.clear();
      _recordingSecTimer?.cancel();
      _recordingSecTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!_isRecordingBuffer) return;
        _recordedBufferSec = min<int>(
          maxRecordingBufferSec,
          _recordedBufferSec + 1,
        );
        if (_recordingStartedAt != null) {
          _lastRecordedTimelineMs =
              DateTime.now().difference(_recordingStartedAt!).inMilliseconds;
        }
        if (_recordedBufferSec >= maxRecordingBufferSec) {
          _stopBufferRecordingInternal();
          _recordingAutoStopped = true;
        }
        notifyListeners();
      });
      notifyListeners();
      return true;
    } else {
      _stopBufferRecordingInternal();
      _recordingAutoStopped = false;
      notifyListeners();
      return false;
    }
  }

  void _closeRecordedEventAtCurrentTime(int index) {
    final startedAt = _recordingStartedAt;
    if (startedAt == null ||
        index < 0 ||
        index >= _recordedEvents.length ||
        !_recordingOpenEventIndexes.contains(index)) {
      return;
    }
    final nowMs = DateTime.now().difference(startedAt).inMilliseconds;
    final old = _recordedEvents[index];
    final elapsedDuration = max<int>(100, nowMs - old.elapsedMs);
    final actualDuration = old.playDurationMs != null && old.playDurationMs! > 0
        ? min<int>(old.playDurationMs!, elapsedDuration)
        : elapsedDuration;
    _recordedEvents[index] = RecordedTriggerEvent(
      elapsedMs: old.elapsedMs,
      title: old.title,
      filePath: old.filePath,
      isAsset: old.isAsset,
      seekMs: old.seekMs,
      playDurationMs: actualDuration,
      volume: old.volume,
      buttonDurationMs: old.buttonDurationMs,
      normalAssetPath: old.normalAssetPath,
      activeAssetPath: old.activeAssetPath,
    );
    _recordingOpenEventIndexes.remove(index);
    _recordingDjEventIndexes.removeWhere((_, eventIndex) => eventIndex == index);
    _recordingMultiEventIndexes.removeWhere((_, eventIndex) => eventIndex == index);
  }

  void _closeOpenRecordedEventsAtCurrentTime() {
    for (final index in _recordingOpenEventIndexes.toList()) {
      _closeRecordedEventAtCurrentTime(index);
    }
  }

  void _stopBufferRecordingInternal() {
    _closeOpenRecordedEventsAtCurrentTime();
    _isRecordingBuffer = false;
    _recordingSecTimer?.cancel();
    _recordingSecTimer = null;
    if (_recordingStartedAt != null) {
      _lastRecordedTimelineMs =
          DateTime.now().difference(_recordingStartedAt!).inMilliseconds;
      _recordingStartedAt = null;
    }
  }

  void _recordTriggerEvent({
    required String title,
    required String filePath,
    required bool isAsset,
    required int seekMs,
    int? playDurationMs,
    required double volume,
    int? buttonDurationMs,
    String? normalAssetPath,
    String? activeAssetPath,
  }) {
    final now = DateTime.now();
    final elapsedMs = _recordingStartedAt != null
        ? min<int>(
            maxRecordingBufferSec * 1000,
            max<int>(0, now.difference(_recordingStartedAt!).inMilliseconds),
          )
        : 0;
    _lastRecordedTimelineMs = max<int>(_lastRecordedTimelineMs, elapsedMs);

    _recordedEvents.add(
      RecordedTriggerEvent(
        elapsedMs: elapsedMs,
        title: title,
        filePath: filePath,
        isAsset: isAsset,
        seekMs: seekMs,
        playDurationMs: playDurationMs,
        volume: volume,
        buttonDurationMs: buttonDurationMs,
        normalAssetPath: normalAssetPath,
        activeAssetPath: activeAssetPath,
      ),
    );

  }

  Future<void> stopRecordedTimelinePreview() async {
    for (final t in _clipPlaybackTimers) {
      t.cancel();
    }
    _clipPlaybackTimers.clear();
    for (final p in _clipPlayers) {
      try {
        await p.stop();
      } catch (_) {}
    }
  }

  Future<void> previewRecordedTimeline({
    required int startOffsetMs,
    required int endOffsetMs,
  }) async {
    await stopRecordedTimelinePreview();
    final int safeStart = max<int>(0, startOffsetMs);
    final int safeEnd = max<int>(safeStart + 100, endOffsetMs);
    final int clampedEnd = safeEnd;
    final int spanMs = max<int>(100, clampedEnd - safeStart);

    int playerCursor = 0;
    for (final ev in _recordedEvents) {
      final evStart = ev.elapsedMs;
      final evDur = (ev.playDurationMs != null && ev.playDurationMs! > 0)
          ? ev.playDurationMs!
          : (ev.buttonDurationMs != null && ev.buttonDurationMs! > ev.seekMs
              ? ev.buttonDurationMs! - ev.seekMs
              : 4000);
      final evEnd = evStart + evDur;

      if (evEnd <= safeStart || evStart >= clampedEnd) {
        continue;
      }

      final delayMs = max<int>(0, evStart - safeStart);
      final overlapStartInEvMs = max<int>(0, safeStart - evStart);
      final playSliceMs =
          min<int>(evEnd, clampedEnd) - max<int>(evStart, safeStart);
      if (playSliceMs <= 0) continue;

      final targetPlayer = _clipPlayers[playerCursor % _clipPlayers.length];
      playerCursor++;

      final timer = Timer(Duration(milliseconds: delayMs), () async {
        try {
          await targetPlayer.stop();
          if (ev.isAsset) {
            await targetPlayer.setAsset(ev.filePath);
          } else {
            await targetPlayer.setFilePath(ev.filePath);
          }
          await targetPlayer.setVolume(ev.volume.clamp(0.0, 1.0));
          await targetPlayer.seek(
            Duration(milliseconds: ev.seekMs + overlapStartInEvMs),
          );
          await targetPlayer.play();

          final stopT = Timer(Duration(milliseconds: playSliceMs), () {
            unawaited(targetPlayer.stop());
          });
          _clipPlaybackTimers.add(stopT);
        } catch (_) {}
      });
      _clipPlaybackTimers.add(timer);
    }

    final masterStop = Timer(Duration(milliseconds: spanMs), () {
      unawaited(stopRecordedTimelinePreview());
    });
    _clipPlaybackTimers.add(masterStop);
  }

  String _quoteFfmpegArgument(String value) {
    final escaped = value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return '"$escaped"';
  }

  Future<String> _renderRecordedEventsToMp3({
    required String clipId,
    required List<RecordedTriggerEvent> events,
    required int durationMs,
  }) async {
    final documents = await getApplicationDocumentsDirectory();
    final outputDirectory = Directory('${documents.path}/revival_clips');
    if (!await outputDirectory.exists()) {
      await outputDirectory.create(recursive: true);
    }
    final outputFile = File('${outputDirectory.path}/$clipId.mp3');
    if (await outputFile.exists()) await outputFile.delete();

    final tempDirectory = await Directory.systemTemp.createTemp('dopagaki_mix_');
    final inputPaths = <String>[];
    final filterParts = <String>[];
    try {
      for (var i = 0; i < events.length; i++) {
        final event = events[i];
        final sourceFile = event.isAsset
            ? await _copyAssetAudioToTemp(event.filePath, tempDirectory, i)
            : File(event.filePath);
        if (!await sourceFile.exists() || await sourceFile.length() == 0) {
          throw FileSystemException('録音元の音声ファイルが見つかりません', sourceFile.path);
        }
        inputPaths.add(sourceFile.path);

        final startSec = max<int>(0, event.seekMs) / 1000.0;
        final fallbackDuration = event.buttonDurationMs != null &&
                event.buttonDurationMs! > event.seekMs
            ? event.buttonDurationMs! - event.seekMs
            : 4000;
        final segmentMs = max<int>(1, event.playDurationMs ?? fallbackDuration);
        final segmentSec = segmentMs / 1000.0;
        final delayMs = max<int>(0, event.elapsedMs);
        final gain = event.volume.clamp(0.0, 1.0).toStringAsFixed(4);
        filterParts.add(
          '[$i:a]atrim=start=${startSec.toStringAsFixed(3)}:duration=${segmentSec.toStringAsFixed(3)},'
          'asetpts=PTS-STARTPTS,volume=$gain,adelay=$delayMs:all=1[a$i]',
        );
      }

      if (inputPaths.isEmpty) {
        throw StateError('切り抜き範囲に再生音声がありません。');
      }

      final mixInputs = List.generate(inputPaths.length, (i) => '[a$i]').join();
      final paddedDuration = (durationMs / 1000.0).toStringAsFixed(3);
      final mixFilter = inputPaths.length == 1
          ? '${filterParts.single};$mixInputs apad=whole_dur=$paddedDuration,atrim=duration=$paddedDuration[out]'
          : '${filterParts.join(';')};$mixInputs amix=inputs=${inputPaths.length}:duration=longest:dropout_transition=0:normalize=0,alimiter=limit=0.95,apad=whole_dur=$paddedDuration,atrim=duration=$paddedDuration[out]';
      final command = StringBuffer();
      for (final path in inputPaths) {
        command.write('-i ${_quoteFfmpegArgument(path)} ');
      }
      command.write(
        '-filter_complex ${_quoteFfmpegArgument(mixFilter)} '
        '-map "[out]" -t ${(durationMs / 1000.0).toStringAsFixed(3)} '
        '-vn -ar 44100 -ac 2 -c:a libmp3lame -b:a 192k -y '
        '${_quoteFfmpegArgument(outputFile.path)}',
      );

      final session = await FFmpegKit.execute(command.toString());
      final returnCode = await session.getReturnCode();
      if (returnCode?.isValueSuccess() != true ||
          !await outputFile.exists() ||
          await outputFile.length() < 128) {
        final logs = await session.getOutput();
        throw StateError('MP3の生成に失敗しました。${logs ?? ''}');
      }
      return outputFile.path;
    } catch (_) {
      if (await outputFile.exists()) await outputFile.delete();
      rethrow;
    } finally {
      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    }
  }

  Future<File> _copyAssetAudioToTemp(
    String assetPath,
    Directory tempDirectory,
    int index,
  ) async {
    final data = await rootBundle.load(assetPath);
    final extension = assetPath.contains('.')
        ? assetPath.substring(assetPath.lastIndexOf('.'))
        : '.audio';
    final file = File('${tempDirectory.path}/source_$index$extension');
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file;
  }

  Future<RevivalClipModel?> createClipFromRecordedEvents({
    String? customTitle,
    String? targetTabId,
    int? clipStartOffsetMs,
    int? clipEndOffsetMs,
  }) async {
    if (_recordedEvents.isEmpty) return null;

    final int totalMs = max<int>(500, totalRecordedTimelineMs);
    final int startMs = (clipStartOffsetMs ?? 0).clamp(0, totalMs - 100);
    final int maxAllowedEnd = totalMs;
    final int endMs = (clipEndOffsetMs ?? maxAllowedEnd)
        .clamp(startMs + 100, maxAllowedEnd);
    final int spanMs = max<int>(100, endMs - startMs);

    final slicedEvents = <RecordedTriggerEvent>[];
    for (final ev in _recordedEvents) {
      final evStart = ev.elapsedMs;
      final evDur = (ev.playDurationMs != null && ev.playDurationMs! > 0)
          ? ev.playDurationMs!
          : (ev.buttonDurationMs != null && ev.buttonDurationMs! > ev.seekMs
              ? ev.buttonDurationMs! - ev.seekMs
              : 4000);
      final evEnd = evStart + evDur;
      if (evEnd <= startMs || evStart >= endMs) continue;

      final relStartMs = max<int>(0, evStart - startMs);
      final overlapInEvMs = max<int>(0, startMs - evStart);
      final sliceDurMs = min<int>(evEnd, endMs) - max<int>(evStart, startMs);
      if (sliceDurMs <= 0) continue;

      slicedEvents.add(
        RecordedTriggerEvent(
          elapsedMs: relStartMs,
          title: ev.title,
          filePath: ev.filePath,
          isAsset: ev.isAsset,
          seekMs: ev.seekMs + overlapInEvMs,
          playDurationMs: sliceDurMs,
          volume: ev.volume,
          buttonDurationMs: ev.buttonDurationMs,
          normalAssetPath: ev.normalAssetPath,
          activeAssetPath: ev.activeAssetPath,
        ),
      );
    }

    if (slicedEvents.isEmpty) return null;
    final sourceEvents = slicedEvents;

    String resolvedTabId = targetTabId ?? _activeRevivalLabelId;
    if (!_revivalLabels.any((l) => l.id == resolvedTabId) ||
        isRevivalTabFull(resolvedTabId)) {
      final available = firstAvailableRevivalTab();
      if (available == null) {
        return null;
      }
      resolvedTabId = available.id;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final trimmedTitle = customTitle?.trim() ?? '';
    final defaultTitle = '奇跡クリップ ${_revivalClips.length + 1}';

    final clipId = 'clip_${now}_${_rng.nextInt(99999)}';
    final audioFilePath = await _renderRecordedEventsToMp3(
      clipId: clipId,
      events: sourceEvents,
      durationMs: spanMs,
    );
    final clip = RevivalClipModel(
      id: clipId,
      title: trimmedTitle.isNotEmpty ? trimmedTitle : defaultTitle,
      tabId: resolvedTabId,
      events: sourceEvents,
      audioFilePath: audioFilePath,
      durationMs: spanMs,
      createdAtEpochMs: now,
      volume: 1.0,
      isNew: true,
    );

    _revivalClips.insert(0, clip);
    _activeRevivalLabelId = resolvedTabId;
    try {
      await _saveState(throwOnFailure: true);
    } catch (_) {
      _revivalClips.removeWhere((savedClip) => savedClip.id == clipId);
      if (audioFilePath.isNotEmpty) {
        try {
          final generatedFile = File(audioFilePath);
          if (await generatedFile.exists()) {
            await generatedFile.delete();
          }
        } catch (_) {}
      }
      rethrow;
    }

    // クリップの永続保存が完了した場合に限り、元の録音データを解放する。
    _recordingSecTimer?.cancel();
    _recordingSecTimer = null;
    _isRecordingBuffer = false;
    _recordedEvents.clear();
    _recordingOpenEventIndexes.clear();
    _recordingDjEventIndexes.clear();
    _recordingMultiEventIndexes.clear();
    _recordedBufferSec = 0;
    _lastRecordedTimelineMs = 0;
    _recordingStartedAt = null;
    _recordingAutoStopped = false;
    notifyListeners();
    return clip;
  }

  Future<void> playRevivalClip(RevivalClipModel clip) async {
    if (_isSelectionDeleteMode) {
      toggleSelectionForDelete(clip.id);
      return;
    }

    final wasPlayingSame = _playingRevivalClipId == clip.id;
    final wasRecentStart = _clipPlayStartById[clip.id] != null &&
        DateTime.now().difference(_clipPlayStartById[clip.id]!).inMilliseconds <
            350;
    if (wasPlayingSame && !wasRecentStart) {
      await stopAllPlayback();
      return;
    }

    await stopAllPlayback();
    _clipPlayStartById[clip.id] = DateTime.now();
    _playingRevivalClipId = clip.id;
    if (clip.isNew) {
      clip.isNew = false;
      unawaited(_saveState());
    }

    final clipsInTab = currentRevivalClips;
    final idxInTab = clipsInTab.indexWhere((c) => c.id == clip.id);
    if (idxInTab >= 0 && clipsInTab.isNotEmpty) {
      _revivalSequentialCursor = (idxInTab + 1) % clipsInTab.length;
    }
    _lastPlayedRevivalClipIdForRepeat = clip.id;

    notifyListeners();

    final mixedAudioPath = clip.audioFilePath;
    bool mixedAudioStarted = false;
    if (mixedAudioPath != null && await File(mixedAudioPath).exists()) {
      final player = _clipPlayers.first;
      try {
        await player.setFilePath(mixedAudioPath);
        await player.setVolume(clip.volume.clamp(0.0, 1.0));
        unawaited(player.play());
        mixedAudioStarted = true;
      } catch (_) {
        // MP3再生に失敗した場合は、保存済みイベントから再生する。
        try {
          await player.stop();
        } catch (_) {}
      }
    }

    if (!mixedAudioStarted) {
      // MP3がない場合や再生に失敗した場合のイベント再生。
      int playerCursor = 0;
      for (final ev in clip.events) {
        final targetPlayer = _clipPlayers[playerCursor % _clipPlayers.length];
        playerCursor++;
        final timer = Timer(Duration(milliseconds: ev.elapsedMs), () async {
          if (_playingRevivalClipId != clip.id) return;
          try {
            await targetPlayer.stop();
            if (ev.isAsset) {
              await targetPlayer.setAsset(ev.filePath);
            } else {
              await targetPlayer.setFilePath(ev.filePath);
            }
            final effectiveVol = (ev.volume * clip.volume).clamp(0.0, 1.0);
            await targetPlayer.setVolume(effectiveVol);
            if (ev.seekMs > 0) {
              await targetPlayer.seek(Duration(milliseconds: ev.seekMs));
            }
            await targetPlayer.play();
            if (ev.playDurationMs != null && ev.playDurationMs! > 0) {
              final stopT = Timer(Duration(milliseconds: ev.playDurationMs!), () {
                unawaited(targetPlayer.stop());
              });
              _clipPlaybackTimers.add(stopT);
            }
          } catch (_) {}
        });
        _clipPlaybackTimers.add(timer);
      }
    }

    final endTimer = Timer(Duration(milliseconds: clip.durationMs), () {
      if (_playingRevivalClipId == clip.id) {
        _playingRevivalClipId = null;
        notifyListeners();
        unawaited(_triggerNextRevivalClipIfNeeded(completedClipId: clip.id));
      }
    });
    _clipPlaybackTimers.add(endTimer);
  }

  Future<void> _triggerNextRevivalClipIfNeeded({
    required String completedClipId,
  }) async {
    if (_currentMode != PlayMode.revival || _isSelectionDeleteMode) return;
    final clips = currentRevivalClips;
    if (clips.isEmpty) return;

    RevivalClipModel? nextClip;
    if (_revivalPattern == AutoTimerPattern.singleRepeat) {
      nextClip = clips.cast<RevivalClipModel?>().firstWhere(
            (c) => c?.id == (_lastPlayedRevivalClipIdForRepeat ?? completedClipId),
            orElse: () => clips.first,
          );
    } else if (_revivalPattern == AutoTimerPattern.sequential) {
      final idx = _revivalSequentialCursor % clips.length;
      _revivalSequentialCursor = (idx + 1) % clips.length;
      nextClip = clips[idx];
    } else {
      if (clips.length == 1) {
        nextClip = clips.first;
      } else {
        final candidates = clips.where((c) => c.id != completedClipId).toList();
        final pool = candidates.isNotEmpty ? candidates : clips;
        nextClip = pool[_rng.nextInt(pool.length)];
      }
    }

    if (nextClip != null) {
      await playRevivalClip(nextClip);
    }
  }

  Future<void> previewRevivalClipWithVolume(
    RevivalClipModel clip,
    double volume,
  ) async {
    for (final t in _clipPlaybackTimers) {
      t.cancel();
    }
    _clipPlaybackTimers.clear();
    for (final p in _clipPlayers) {
      try {
        await p.stop();
      } catch (_) {}
    }

    final clampedVol = volume.clamp(0.0, 1.0);
    int playerCursor = 0;
    for (final ev in clip.events) {
      final targetPlayer = _clipPlayers[playerCursor % _clipPlayers.length];
      playerCursor++;
      final timer = Timer(Duration(milliseconds: ev.elapsedMs), () async {
        try {
          await targetPlayer.stop();
          if (ev.isAsset) {
            await targetPlayer.setAsset(ev.filePath);
          } else {
            await targetPlayer.setFilePath(ev.filePath);
          }
          await targetPlayer.setVolume(
            (ev.volume * clampedVol).clamp(0.0, 1.0),
          );
          if (ev.seekMs > 0) {
            await targetPlayer.seek(Duration(milliseconds: ev.seekMs));
          }
          await targetPlayer.play();

          if (ev.playDurationMs != null && ev.playDurationMs! > 0) {
            final stopT = Timer(Duration(milliseconds: ev.playDurationMs!), () {
              unawaited(targetPlayer.stop());
            });
            _clipPlaybackTimers.add(stopT);
          }
        } catch (_) {}
      });
      _clipPlaybackTimers.add(timer);
    }

    final endTimer = Timer(Duration(milliseconds: clip.durationMs), () {
      unawaited(stopPreviewPlayback());
    });
    _clipPlaybackTimers.add(endTimer);
  }

  void updateRevivalClip(
    String clipId, {
    String? title,
    required double volume,
  }) {
    for (final c in _revivalClips) {
      if (c.id == clipId) {
        if (title != null && title.trim().isNotEmpty) {
          c.title = title.trim();
        }
        c.volume = volume.clamp(0.0, 1.0);
        notifyListeners();
        unawaited(_saveState());
        return;
      }
    }
  }

  Future<void> deleteRevivalClip(String clipId) async {
    if (_playingRevivalClipId == clipId) {
      await stopAllPlayback();
    }
    final removed = _revivalClips.where((c) => c.id == clipId).toList();
    _revivalClips.removeWhere((c) => c.id == clipId);
    for (final clip in removed) {
      final path = clip.audioFilePath;
      if (path != null) {
        try {
          final file = File(path);
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
    }
    notifyListeners();
    await _saveState();
  }

  Future<void> stopAllPlayback() async {
    _cancelAutoTimer();
    _isPlayingAutoTrack = false;
    _activeButtonIds.clear();
    _concertOnButtonIds.clear();
    _playingRevivalClipId = null;

    for (final timer in _djTimedTimers.values) {
      timer.cancel();
    }
    _djTimedTimers.clear();
    _djActiveButtonByPointer.clear();

    final holdPlayers = _djHoldPlayersByPointer.values.toList();
    _djHoldPlayersByPointer.clear();
    for (final hp in holdPlayers) {
      try {
        await hp.stop();
        await hp.dispose();
      } catch (_) {}
    }

    for (final t in _clipPlaybackTimers) {
      t.cancel();
    }
    _clipPlaybackTimers.clear();

    try {
      await _singlePlayer.stop();
    } catch (_) {}

    for (final p in _multiPlayers) {
      try {
        await p.stop();
      } catch (_) {}
    }
    for (final p in _clipPlayers) {
      try {
        await p.stop();
      } catch (_) {}
    }
    for (final p in _djTimedPlayers) {
      try {
        await p.stop();
      } catch (_) {}
    }

    notifyListeners();
  }

  Future<void> sendAppToBackground() async {
    // コンサートモード中はバックグラウンド継続しない
    if (_currentMode == PlayMode.concert) {
      await stopAllPlayback();
      return;
    }
    _explicitBackgroundRequested = true;
    notifyListeners();
    try {
      await BackgroundAudioService.instance.enterBackground();
    } catch (_) {
      _explicitBackgroundRequested = false;
      notifyListeners();
      rethrow;
    }
  }

  void onAppResumedFromBackground() {
    _explicitBackgroundRequested = false;
    unawaited(BackgroundAudioService.instance.leaveBackground());
    notifyListeners();
  }

  Future<void> exportDebugStateToFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/dopagaki_museum_backup.json');
    final prefs = await SharedPreferences.getInstance();
    await file.writeAsString(prefs.getString(_storageKey) ?? '{}');
  }

  @override
  void dispose() {
    _cancelAutoTimer();
    _recordingSecTimer?.cancel();
    _singleCompletionSub?.cancel();
    for (final sub in _multiCompletionSubs.values) {
      sub.cancel();
    }
    for (final sub in _previewSubs) {
      sub.cancel();
    }
    for (final t in _djTimedTimers.values) {
      t.cancel();
    }
    for (final t in _clipPlaybackTimers) {
      t.cancel();
    }
    for (final hp in _djHoldPlayersByPointer.values) {
      unawaited(hp.dispose());
    }
    _djHoldPlayersByPointer.clear();

    unawaited(_singlePlayer.dispose());
    unawaited(_previewPlayer.dispose());
    for (final p in _multiPlayers) {
      unawaited(p.dispose());
    }
    for (final p in _clipPlayers) {
      unawaited(p.dispose());
    }
    for (final p in _djTimedPlayers) {
      unawaited(p.dispose());
    }
    super.dispose();
  }
}
