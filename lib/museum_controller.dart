import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:archive/archive.dart';
import 'package:audio_session/audio_session.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_waveform/just_waveform.dart';
import 'background_audio_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PlayMode { single, multi, autoTimer, dj, myVoice, concert }

enum AutoTimerPattern { random, sequential, singleRepeat }

enum DjButtonPlayType { hold, timed }

class _DjPlaybackEntry {
  final AudioPlayer player;
  final String buttonId;
  final int? pointerId;
  final bool isHold;
  Timer? timer;
  StreamSubscription<PlayerState>? completionSub;

  _DjPlaybackEntry({
    required this.player,
    required this.buttonId,
    required this.pointerId,
    required this.isHold,
  });
}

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
  final int? durationMs;
  final int priceYen;
  final bool isAsset;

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
    this.durationMs,
    this.priceYen = 0,
    this.isAsset = true,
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
  String? processedFilePath;
  bool useProcessedAudio;
  int shopPriceYen;
  String? concertVideoFilePath;

  String get playbackFilePath =>
      useProcessedAudio && processedFilePath != null && processedFilePath!.isNotEmpty
          ? processedFilePath!
          : filePath;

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
    this.djPlayType = DjButtonPlayType.timed,
    this.djTouchDurationMs = 60000,
    this.costumeId,
    this.normalAssetPath,
    this.activeAssetPath,
    this.processedFilePath,
    this.useProcessedAudio = false,
    this.shopPriceYen = -1,
    this.concertVideoFilePath,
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
        'processedFilePath': processedFilePath,
        'useProcessedAudio': useProcessedAudio,
        'shopPriceYen': shopPriceYen,
        'concertVideoFilePath': concertVideoFilePath,
      };

  factory SoundButtonModel.fromJson(Map<String, dynamic> json) {
    final rawType = json['djPlayType'] as String?;
    final parsedType = rawType == DjButtonPlayType.hold.name
        ? DjButtonPlayType.hold
        : DjButtonPlayType.timed;
    final parsedStartMs = json['rangeStartMs'] as int? ?? 0;
    final parsedEndMs = json['rangeEndMs'] as int? ??
        json['durationMs'] as int? ?? 60000;
    final parsedTouchDurationMs = json['djTouchDurationMs'] as int? ??
        max<int>(100, parsedEndMs - parsedStartMs);
    final parsedFilePath = json['filePath'] as String;
    final parsedBaseName = parsedFilePath
        .split('/')
        .last
        .replaceAll(RegExp(r'\.[^.]+$'), '');
    final parsedShopPrice = int.tryParse(
      RegExp(r'\(￥(\d+)\)$').firstMatch(parsedBaseName)?.group(1) ?? '',
    );
    return SoundButtonModel(
      id: json['id'] as String,
      title: json['title'] as String,
      filePath: parsedFilePath,
      isAsset: json['isAsset'] as bool? ?? false,
      durationMs: json['durationMs'] as int?,
      dopagakiRandom: json['dopagakiRandom'] as bool? ?? false,
      rangeStartMs: parsedStartMs,
      rangeEndMs: json['rangeEndMs'] as int?,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      djPlayType: parsedType,
      djTouchDurationMs: parsedTouchDurationMs.clamp(100, 60000).toInt(),
      costumeId: json['costumeId'] as String?,
      normalAssetPath: json['normalAssetPath'] as String?,
      activeAssetPath: json['activeAssetPath'] as String?,
      processedFilePath: json['processedFilePath'] as String?,
      useProcessedAudio: json['useProcessedAudio'] as bool? ?? false,
      shopPriceYen: json['shopPriceYen'] as int? ?? parsedShopPrice ?? -1,
      concertVideoFilePath: json['concertVideoFilePath'] as String?,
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

  bool isValidAt(int nowMs) => true;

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
  int ticketCost;
  int? sessionExpiresAtEpochMs;
  final String mainImageAsset;
  final List<String> stageGifAssets;
  final List<String> stageVideoAssets;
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
    this.ticketCost = 1,
    this.sessionExpiresAtEpochMs,
    required this.mainImageAsset,
    required this.stageGifAssets,
    this.stageVideoAssets = const [],
    required this.buttonNormalAsset,
    required this.buttonActiveAsset,
    required this.buttons,
  });

  bool isSessionExpiredAt(int nowMs) {
    final exp = sessionExpiresAtEpochMs;
    if (exp == null) return false;
    return exp <= nowMs;
  }

  String remainingSessionHmTextAt(int nowMs) {
    final exp = sessionExpiresAtEpochMs;
    if (exp == null) return '00:00';
    final diffMs = exp - nowMs;
    if (diffMs <= 0) return '00:00';
    final totalMinutes = diffMs ~/ 60000;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  double get progressRatio {
    if (isCompleted) return 1.0;
    if (fileSizeBytes <= 0) return 0.0;
    return (downloadedBytes / fileSizeBytes).clamp(0.0, 1.0).toDouble();
  }

  Map<String, dynamic> toJson() => {
        'concertId': concertId,
        'tabName': tabName,
        'zipFileName': zipFileName,
        'fileSizeBytes': fileSizeBytes,
        'downloadedBytes': downloadedBytes,
        'isCompleted': isCompleted,
        'ticketCost': ticketCost,
        'sessionExpiresAtEpochMs': sessionExpiresAtEpochMs,
        'mainImageAsset': mainImageAsset,
        'stageGifAssets': stageGifAssets,
        'stageVideoAssets': stageVideoAssets,
        'buttonNormalAsset': buttonNormalAsset,
        'buttonActiveAsset': buttonActiveAsset,
        'buttons': buttons.map((b) => b.toJson()).toList(),
      };

  factory ConcertPackModel.fromJson(Map<String, dynamic> json) {
    final rawTabName = json['tabName'] as String;
    final rawZipName = json['zipFileName'] as String;
    final parsedCost = json['ticketCost'] as int? ??
        MuseumController.parseTicketCostFromName('$rawZipName $rawTabName');
    return ConcertPackModel(
      concertId: json['concertId'] as String,
      tabName: rawTabName,
      zipFileName: rawZipName,
      fileSizeBytes: json['fileSizeBytes'] as int? ??
          (MuseumController.parseSizeBytesFromName(rawZipName) > 0
              ? MuseumController.parseSizeBytesFromName(rawZipName)
              : 1024 * 1024),
      downloadedBytes: json['downloadedBytes'] as int? ?? 0,
      isCompleted: json['isCompleted'] as bool? ?? false,
      ticketCost: parsedCost > 0 ? parsedCost : 1,
      sessionExpiresAtEpochMs: json['sessionExpiresAtEpochMs'] as int?,
      mainImageAsset: json['mainImageAsset'] as String? ?? 'concert_main.png',
      stageGifAssets: (json['stageGifAssets'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      stageVideoAssets: (json['stageVideoAssets'] as List<dynamic>? ?? [])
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
  static const int maxConcurrentMultiPlayers = 15;
  static const int maxConcurrentDjPlaybacks = 5;
  static const int maxDailyCostumePreviews = 3;
  static const int maxButtonsPerLabel = 20;

  static int parseTicketCostFromName(String rawName) {
    final match = RegExp(r'#(\d+)#').firstMatch(rawName);
    if (match == null) return 1;
    final parsed = int.tryParse(match.group(1) ?? '') ?? 1;
    return parsed > 0 ? parsed : 1;
  }

  /// ZIP名の「（71.6）」または「(71.6MB)」を容量(MB)として解釈する。
  static int parseSizeBytesFromName(String rawName) {
    final match = RegExp(r'[（(]\s*(\d+(?:[.,]\d+)?)\s*(?:MB)?\s*[）)]', caseSensitive: false)
        .firstMatch(rawName);
    if (match == null) return 0;
    final mb = double.tryParse((match.group(1) ?? '').replaceAll(',', '.'));
    if (mb == null || mb <= 0) return 0;
    return (mb * 1024 * 1024).round();
  }

  static String stripTicketCostTags(String rawName) {
    return rawName
        .replaceAll(RegExp(r'#\d+#'), '')
        .replaceAll(RegExp(r'[（(]\s*\d+(?:[.,]\d+)?\s*(?:MB)?\s*[）)]', caseSensitive: false), '')
        .trim();
  }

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
  final List<_DjPlaybackEntry> _djActivePlaybacks = [];
  final Map<int, _DjPlaybackEntry> _djHoldPlayersByPointer = {};
  final Map<int, String> _djActiveButtonByPointer = {};

  final Map<String, List<double>> _waveformCache = {};
  final Map<String, AudioPlayer> _multiPlayerByButtonId = {};
  final Map<AudioPlayer, String> _multiButtonIdByPlayer = {};
  final Map<String, Timer> _multiStopTimers = {};
  final Map<String, int> _multiPlaybackGenerations = {};
  Timer? _singleStopTimer;
  String? _singleActiveButtonId;

  PlayMode _currentMode = PlayMode.single;
  AppLanguage _appLanguage = AppLanguage.ja;

  List<LabelModel> _standardLabels = [];
  String _activeStandardLabelId = '';

  List<LabelModel> _djLabels = [];
  String _activeDjLabelId = '';

  List<LabelModel> _myVoiceLabels = [];
  String _activeMyVoiceLabelId = '';


  bool _isFullScreen = false;
  int _autoIntervalSec = 10;
  AutoTimerPattern _autoTimerPattern = AutoTimerPattern.random;
  bool _autoTimerPlayToEnd = false;
  String? _lastPlayedButtonIdForRepeat;
  int _sequentialCursor = 0;

  final Set<String> _activeButtonIds = {};
  int _glitchNonce = 0;
  bool _hasShownFirstLaunchPrecautions = false;


  Timer? _autoTimer;
  bool _autoTimerStartedByUser = false;
  String? _lastAutoTriggeredButtonId;
  bool _isPlayingAutoTrack = false;
  bool _isAdvancingAutoTimerTrack = false;
  int _singlePlaybackGeneration = 0;
  StreamSubscription<PlayerState>? _singleCompletionSub;
  final Map<int, StreamSubscription<PlayerState>> _multiCompletionSubs = {};
  final List<StreamSubscription<PlayerState>> _previewSubs = [];

  bool _isSelectionDeleteMode = false;
  final Set<String> _selectedDeleteIds = {};

  final Set<String> _ownedCostumeIds = {};
  final Map<String, CostumeItemModel> _purchasedConcertCostumes = {};
  final Map<String, int> _dailyPreviewCounts = {};
  String _previewCountDateKey = '';
  bool _showOwnedCostumesOnly = false;
  String? _previewingItemId;

  // Concert mode state (Cloudflare Worker + R2)
  static const String _workerBaseUrl =
      'https://little-fog-20b7.amadurumiyu.workers.dev';
  static const String _appSecret = 'ARCANA';
  static const String ticketBoothTabId = '__ticket_booth__';

  final List<ConcertTicketEntry> _concertTickets = [];
  int _reservedTickets = 0;
  final Map<String, ConcertPackModel> _concertPacks = {};
  final List<String> _concertTabOrder = [];
  final List<String> _remoteZipNames = [];
  final Map<String, int> _remoteZipSizes = {};
  final Map<String, double> _concertDownloadProgress = {};
  final Map<String, int> _concertDownloadBytes = {};
  final Set<String> _concertDownloadFailed = <String>{};
  double concertDownloadProgress(String zipName) => _concertDownloadProgress[zipName] ?? 0.0;
  int concertDownloadBytes(String zipName) => _concertDownloadBytes[zipName] ?? 0;
  bool isConcertDownloadFailed(String zipName) => _concertDownloadFailed.contains(zipName);
  int concertDisplaySizeBytes(String zipName) =>
      parseSizeBytesFromName(zipName) > 0 ? parseSizeBytesFromName(zipName) : remoteZipSizeBytes(zipName);
  bool _isLoadingRemoteConcerts = false;
  bool _hasFetchedRemoteConcertList = false;
  String? _concertErrorMessage;
  String? _activeConcertId;
  bool _concertStageVisible = true;
  int _concertStageIndex = 0;
  String? _activeConcertVideoPath;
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
  Set<String> get activeButtonIds => Set.unmodifiable(_activeButtonIds);
  int get glitchNonce => _glitchNonce;
  bool get hasShownFirstLaunchPrecautions => _hasShownFirstLaunchPrecautions;

  bool get isSelectionDeleteMode => _isSelectionDeleteMode;
  int get selectedDeleteCount => _selectedDeleteIds.length;
  bool get selectedDeleteIncludesMyVoicePlacements =>
      _currentMode == PlayMode.myVoice &&
      _selectedDeleteIds.any(myVoiceButtonIsUsedElsewhere);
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

  List<String> get remoteZipNames => List.unmodifiable(_remoteZipNames);
  bool get isLoadingRemoteConcerts => _isLoadingRemoteConcerts;
  String? get concertErrorMessage => _concertErrorMessage;
  bool get isTicketBoothSelected =>
      _currentMode == PlayMode.concert &&
      (_activeConcertId == null || _activeConcertId == ticketBoothTabId);

  int remoteZipSizeBytes(String zipName) => _remoteZipSizes[zipName] ?? 0;

  static String zipToConcertTitle(String zipName) {
    final base = zipName.split('/').last;
    final dot = base.lastIndexOf('.');
    final raw = dot > 0 ? base.substring(0, dot) : base;
    final cleaned = stripTicketCostTags(raw);
    return cleaned.isEmpty ? raw : cleaned;
  }

  Map<String, String> get _workerHeaders => const {
        'X-App-Secret': _appSecret,
      };

  Set<String> get availableStorageZipNames => _remoteZipNames.toSet();

  bool isConcertButtonOn(String buttonId) =>
      _concertOnButtonIds.contains(buttonId);

  String? get activeConcertVideoPath => _activeConcertVideoPath;

  String? get activeConcertStageGifPath {
    final pack = _activeConcertPack;
    if (pack == null || pack.stageGifAssets.isEmpty) return null;
    final idx = _concertStageIndex % pack.stageGifAssets.length;
    return pack.stageGifAssets[idx];
  }

  String? get activeConcertStageVideoPath {
    final pack = _activeConcertPack;
    if (pack == null || pack.stageVideoAssets.isEmpty) return null;
    final idx = _concertStageIndex % pack.stageVideoAssets.length;
    return pack.stageVideoAssets[idx];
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
      // 犬タブは正式なショップ仕様に存在しないため、表示対象から除外する。
      if (item.animalId == 'dog') continue;
      if (seen.add(item.animalId)) {
        result.add((animalId: item.animalId, label: item.animalLabel));
      }
    }
    for (final pack in _concertPacks.values.where((p) => p.isCompleted)) {
      if (shopItemsForAnimal(pack.concertId).isNotEmpty && seen.add(pack.concertId)) {
        result.add((animalId: pack.concertId, label: pack.tabName));
      }
    }
    return result;
  }

  // 着せ替え画面専用のタブ一覧。SHOPの個別コンサートタブとは分離し、
  // 購入済みコンサート衣装をまとめた「コンサート」タブだけを追加する。
  List<({String animalId, String label})> get costumeAnimalTabs {
    final result = shopAnimalTabs.toList();
    if (_purchasedConcertCostumes.isNotEmpty &&
        !result.any((tab) => tab.animalId == 'concert_purchased')) {
      result.add((animalId: 'concert_purchased', label: 'コンサート'));
    }
    return result;
  }

  List<CostumeItemModel> get myVoiceCostumeItems {
    final result = <CostumeItemModel>[];
    for (final label in _myVoiceLabels) {
      for (final button in label.buttons) {
        result.add(CostumeItemModel(
          id: 'my_voice_button:${button.id}',
          animalId: 'my_voice',
          animalLabel: 'マイボイス',
          category: CostumeCategory.voice,
          title: button.title,
          assetPath: button.playbackFilePath,
          // マイボイスは猫ボタンではなく標準ボタンの画像/GIFを使う。
          normalAssetPath: 'assets/images/button_red_normal.png',
          activeAssetPath: 'assets/images/button_red_active.gif',
          defaultStartMs: button.rangeStartMs,
          defaultEndMs: button.rangeEndMs ?? button.durationMs,
          durationMs: button.durationMs,
          isAsset: button.isAsset && !button.useProcessedAudio,
        ));
      }
    }
    return result;
  }

  bool myVoiceButtonIsUsedElsewhere(String buttonId) {
    final costumeId = 'my_voice_button:$buttonId';
    for (final label in [..._standardLabels, ..._djLabels]) {
      if (label.buttons.any((button) => button.costumeId == costumeId)) return true;
    }
    return false;
  }

  String myVoiceDeletionWarning(String buttonId) =>
      myVoiceButtonIsUsedElsewhere(buttonId)
          ? 'このマイボイスは他のモードにも配置されています。削除すると、他のモードに配置した同じボタンも削除されます。'
          : '';

  List<CostumeItemModel> shopItemsForAnimal(
    String animalId, {
    CostumeCategory? category,
  }) {
    if (animalId == 'concert_purchased') {
      return _purchasedConcertCostumes.values
          .where((item) => category == null || item.category == category)
          .toList();
    }
    final pack = _concertPacks[animalId];
    if (pack != null && pack.isCompleted) {
      return pack.buttons
          .where((button) => button.shopPriceYen >= 0)
          .map((button) => CostumeItemModel(
                id: '${pack.concertId}:${button.id}',
                animalId: pack.concertId,
                animalLabel: pack.tabName,
                category: CostumeCategory.voice,
                title: button.title,
                assetPath: button.filePath,
                // 購入候補は、コンサート本編で使っている同じ画像/GIFを引き継ぐ。
                // ボタン個別のパスがファイル名だけの場合は、パック共通素材を優先する。
                normalAssetPath: (button.normalAssetPath != null && button.normalAssetPath!.contains('/'))
                    ? button.normalAssetPath!
                    : (pack.buttonNormalAsset.contains('/')
                        ? pack.buttonNormalAsset
                        : 'assets/images/button_red_normal.png'),
                activeAssetPath: (button.activeAssetPath != null && button.activeAssetPath!.contains('/'))
                    ? button.activeAssetPath!
                    : (pack.buttonActiveAsset.contains('/')
                        ? pack.buttonActiveAsset
                        : 'assets/images/button_red_active.gif'),
                defaultStartMs: button.rangeStartMs,
                defaultEndMs: button.rangeEndMs,
                durationMs: button.durationMs,
                priceYen: button.shopPriceYen,
                isAsset: false,
              ))
          .toList();
    }
    return kCostumeCatalog
        .where((item) =>
            item.animalId == animalId &&
            (category == null || item.category == category))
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
    if (_currentMode == PlayMode.myVoice) {
      return _myVoiceLabels;
    }
    if (_currentMode == PlayMode.dj) {
      return _djLabels;
    }
    if (_currentMode == PlayMode.concert) {
      final list = <LabelModel>[
        LabelModel(
          id: ticketBoothTabId,
          name: 'チケット売り場',
          maxButtons: 0,
          gridColumns: 2,
        ),
      ];
      for (final id in _concertTabOrder) {
        final pack = _concertPacks[id];
        if (pack != null && pack.isCompleted) {
          list.add(
            LabelModel(
              id: pack.concertId,
              name: pack.tabName,
              maxButtons: pack.buttons.length,
              gridColumns: 2,
              buttons: pack.buttons,
            ),
          );
        }
      }
      return list;
    }
    return _standardLabels;
  }

  LabelModel get currentLabel {
    if (_currentMode == PlayMode.myVoice) {
      return _myVoiceLabels.firstWhere(
        (label) => label.id == _activeMyVoiceLabelId,
        orElse: () => _myVoiceLabels.first,
      );
    }
    if (_currentMode == PlayMode.dj) {
      return _djLabels.firstWhere(
        (label) => label.id == _activeDjLabelId,
        orElse: () => _djLabels.first,
      );
    }
    if (_currentMode == PlayMode.concert) {
      if (isTicketBoothSelected) {
        return LabelModel(
          id: ticketBoothTabId,
          name: 'チケット売り場',
          maxButtons: 0,
          gridColumns: 2,
        );
      }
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
      (label) => label.id == _activeStandardLabelId,
      orElse: () => _standardLabels.first,
    );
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

  Future<List<double>> loadWaveformBars({
    required String filePath,
    required bool isAsset,
    int barCount = 64,
  }) async {
    final cacheKey = '${isAsset ? 'asset' : 'file'}:$filePath:$barCount';
    final cached = _waveformCache[cacheKey];
    if (cached != null && cached.isNotEmpty) return cached;

    try {
      final tempDir = await getTemporaryDirectory();
      final key = cacheKey.hashCode.abs();
      final extension = filePath.contains('.')
          ? filePath.substring(filePath.lastIndexOf('.'))
          : '.audio';
      final audioFile = isAsset
          ? File('${tempDir.path}/dopagaki_wave_source_$key$extension')
          : File(filePath);
      if (isAsset && !await audioFile.exists()) {
        final data = await rootBundle.load(filePath);
        await audioFile.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          flush: true,
        );
      }
      if (!await audioFile.exists()) return const <double>[];

      final waveFile = File('${tempDir.path}/dopagaki_wave_$key.wave');
      Waveform? waveform;
      if (await waveFile.exists()) {
        try {
          waveform = await JustWaveform.parse(waveFile);
        } catch (_) {
          await waveFile.delete();
        }
      }
      if (waveform == null) {
        final progress = await JustWaveform.extract(
          audioInFile: audioFile,
          waveOutFile: waveFile,
          zoom: const WaveformZoom.pixelsPerSecond(100),
        ).last;
        waveform = progress.waveform;
      }
      final extractedWaveform = waveform;
      if (extractedWaveform == null || extractedWaveform.length == 0) {
        return const <double>[];
      }

      final maxAmplitude = extractedWaveform.flags == 0 ? 32768.0 : 128.0;
      final bars = List<double>.generate(barCount, (index) {
        final first = (index * extractedWaveform.length / barCount).floor();
        final last = (((index + 1) * extractedWaveform.length / barCount).ceil())
            .clamp(first + 1, extractedWaveform.length);
        var peak = 0.0;
        for (var pixel = first; pixel < last; pixel++) {
          final minValue = extractedWaveform.getPixelMin(pixel).abs().toDouble();
          final maxValue = extractedWaveform.getPixelMax(pixel).abs().toDouble();
          peak = max<double>(peak, max<double>(minValue, maxValue));
        }
        final normalized = (peak / maxAmplitude).clamp(0.0, 1.0);
        if (normalized < 0.025) return 0.02;
        return sqrt(normalized).clamp(0.0, 1.0).toDouble();
      });
      _waveformCache[cacheKey] = bars;
      return bars;
    } catch (_) {
      // デコードできない場合は架空の波形を表示せず、波形なしとして扱う。
      return const <double>[];
    }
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
        _onSingleTrackCompleted();
      }
    });

    for (int i = 0; i < _multiPlayers.length; i++) {
      final player = _multiPlayers[i];
      _multiCompletionSubs[i] ??= player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          _onMultiPlayerCompleted(player);
        }
      });
    }

    await _loadState();
    _ensureTodayPreviewBucket();
    await _cleanupExpiredConcertTickets();
    await cleanupEndedConcertTabs();
    notifyListeners();
  }

  void _onSingleTrackCompleted() {
    final buttonId = _singleActiveButtonId;
    if (buttonId == null) return;
    unawaited(_finishSinglePlayback(buttonId, _singlePlaybackGeneration));
  }

  Future<void> _finishSinglePlayback(
    String buttonId,
    int generation, {
    bool stopPlayer = false,
  }) async {
    if (generation != _singlePlaybackGeneration ||
        _singleActiveButtonId != buttonId) {
      return;
    }
    _singleActiveButtonId = null;
    _singleStopTimer?.cancel();
    _singleStopTimer = null;
    if (stopPlayer) {
      try {
        await _singlePlayer.stop();
      } catch (_) {}
    }
    if (generation != _singlePlaybackGeneration) return;
    final changed = _activeButtonIds.remove(buttonId);
    final concertChanged = _concertOnButtonIds.remove(buttonId);
    if (changed || concertChanged) notifyListeners();

    if (_currentMode == PlayMode.autoTimer &&
        _autoTimerStartedByUser &&
        !_isSelectionDeleteMode) {
      _isPlayingAutoTrack = false;
      if (_autoTimerPlayToEnd) {
        _cancelAutoTimer();
      } else {
        _restartAutoTimer();
      }
      unawaited(_triggerNextAutoTimerTrack());
    }
  }

  void _onMultiPlayerCompleted(AudioPlayer player) {
    final buttonId = _multiButtonIdByPlayer.remove(player);
    if (buttonId == null) return;
    if (identical(_multiPlayerByButtonId[buttonId], player)) {
      _multiPlayerByButtonId.remove(buttonId);
    }
    _multiStopTimers.remove(buttonId)?.cancel();
    final changed = _activeButtonIds.remove(buttonId);
    final concertChanged = _concertOnButtonIds.remove(buttonId);
    if (changed || concertChanged) notifyListeners();
  }

  Future<void> _stopMultiButton(String buttonId) async {
    final generation = (_multiPlaybackGenerations[buttonId] ?? 0) + 1;
    _multiPlaybackGenerations[buttonId] = generation;
    _multiStopTimers.remove(buttonId)?.cancel();
    final player = _multiPlayerByButtonId.remove(buttonId);
    _activeButtonIds.remove(buttonId);
    _concertOnButtonIds.remove(buttonId);
    notifyListeners();
    if (player != null) {
      try {
        await player.stop();
      } catch (_) {}
      if (_multiButtonIdByPlayer[player] == buttonId) {
        _multiButtonIdByPlayer.remove(player);
      }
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

        final myVoiceList = (decoded['myVoiceLabels'] as List<dynamic>? ?? [])
            .map((e) => LabelModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        if (myVoiceList.isNotEmpty) {
          _myVoiceLabels = myVoiceList;
          _activeMyVoiceLabelId =
              decoded['activeMyVoiceLabelId'] as String? ?? myVoiceList.first.id;
          if (!_myVoiceLabels.any((l) => l.id == _activeMyVoiceLabelId)) {
            _activeMyVoiceLabelId = _myVoiceLabels.first.id;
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

        final ownedList = (decoded['ownedCostumeIds'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList();
        _ownedCostumeIds
          ..clear()
          ..addAll(ownedList);
        _purchasedConcertCostumes.clear();
        final purchasedRaw = decoded['purchasedConcertCostumes'] as List<dynamic>? ?? [];
        for (final rawItem in purchasedRaw) {
          final item = Map<String, dynamic>.from(rawItem as Map);
          final id = item['id'] as String?;
          if (id == null || id.isEmpty) continue;
          _purchasedConcertCostumes[id] = CostumeItemModel(
            id: id, animalId: 'concert_purchased', animalLabel: 'コンサート',
            category: CostumeCategory.voice,
            title: item['title'] as String? ?? 'コンサート音声',
            assetPath: item['assetPath'] as String? ?? '',
            normalAssetPath: item['normalAssetPath'] as String? ?? 'assets/images/button_red_normal.png',
            activeAssetPath: item['activeAssetPath'] as String? ?? 'assets/images/button_red_active.gif',
            defaultStartMs: item['defaultStartMs'] as int? ?? 0,
            defaultEndMs: item['defaultEndMs'] as int?,
            durationMs: item['durationMs'] as int?,
            priceYen: item['priceYen'] as int? ?? 0,
            isAsset: item['isAsset'] as bool? ?? false,
          );
        }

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
        final savedReserved = decoded['reservedTickets'] as int? ?? 0;
        if (savedReserved > 0) {
          // 未完了の仮押さえ分を返却
          final now = DateTime.now().millisecondsSinceEpoch;
          for (int i = 0; i < savedReserved; i++) {
            _concertTickets.add(ConcertTicketEntry(id: 'refund_${now}_$i', expiresAtEpochMs: 0x7fffffffffffffff));
          }
          _reservedTickets = 0;
        }

        final packsRaw = (decoded['concertPacks'] as List<dynamic>? ?? [])
            .map((e) =>
                ConcertPackModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        _concertPacks.clear();
        for (final p in packsRaw) {
          _concertPacks[p.concertId] = p;
          // 旧バージョンで保存済みのコンサートにも、展開済みZIP内の
          // concert_stage_01～10.mp4を読み直して既定映像として登録する。
          if (p.isCompleted && p.stageVideoAssets.isEmpty) {
            try {
              final extractedDir = await _concertExtractDir(p.concertId);
              if (await extractedDir.exists()) {
                final found = extractedDir
                    .listSync(recursive: true)
                    .whereType<File>()
                    .where((file) => RegExp(
                          r'^concert_stage_\d+\.mp4$',
                          caseSensitive: false,
                        ).hasMatch(file.uri.pathSegments.last))
                    .map((file) => file.path)
                    .toList()
                  ..sort();
                p.stageVideoAssets.addAll(found.take(10));
              }
            } catch (_) {}
          }
        }
        final savedOrder = (decoded['concertTabOrder'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .where((id) => _concertPacks.containsKey(id))
            .toList();
        _concertTabOrder
          ..clear()
          ..addAll(savedOrder);
        for (final id in _concertPacks.keys) {
          if (!_concertTabOrder.contains(id)) {
            _concertTabOrder.add(id);
          }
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

    if (_myVoiceLabels.isEmpty) {
      final initialMyVoice = LabelModel(
        id: 'my_voice_label_1',
        name: 'マイボイス1',
        maxButtons: 4,
        gridColumns: 3,
      );
      _myVoiceLabels = [initialMyVoice];
      _activeMyVoiceLabelId = initialMyVoice.id;
    }

    _activeConcertId ??= ticketBoothTabId;
    if (_activeConcertId != ticketBoothTabId &&
        !_concertPacks.containsKey(_activeConcertId)) {
      _activeConcertId = ticketBoothTabId;
    }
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

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'appLanguage': _appLanguage.name,
      'isFullScreen': _isFullScreen,
      'autoIntervalSec': _autoIntervalSec,
      'autoTimerPattern': _autoTimerPattern.name,
      'autoTimerPlayToEnd': _autoTimerPlayToEnd,
      'hasShownFirstLaunchPrecautions': _hasShownFirstLaunchPrecautions,
      'activeStandardLabelId': _activeStandardLabelId,
      'standardLabels': _standardLabels.map((l) => l.toJson()).toList(),
      'activeDjLabelId': _activeDjLabelId,
      'djLabels': _djLabels.map((l) => l.toJson()).toList(),
      'activeMyVoiceLabelId': _activeMyVoiceLabelId,
      'myVoiceLabels': _myVoiceLabels.map((l) => l.toJson()).toList(),
      'ownedCostumeIds': _ownedCostumeIds.toList(),
      'purchasedConcertCostumes': _purchasedConcertCostumes.values.map((item) => {
        'id': item.id, 'title': item.title, 'assetPath': item.assetPath,
        'normalAssetPath': item.normalAssetPath, 'activeAssetPath': item.activeAssetPath,
        'defaultStartMs': item.defaultStartMs, 'defaultEndMs': item.defaultEndMs,
        'durationMs': item.durationMs, 'priceYen': item.priceYen, 'isAsset': item.isAsset,
      }).toList(),
      'previewCountDateKey': _previewCountDateKey,
      'dailyPreviewCounts': _dailyPreviewCounts,
      'showOwnedCostumesOnly': _showOwnedCostumesOnly,
      'concertTickets': _concertTickets.map((t) => t.toJson()).toList(),
      'reservedTickets': _reservedTickets,
      'concertPacks': _concertPacks.values.map((p) => p.toJson()).toList(),
      'concertTabOrder': _concertTabOrder,
      'activeConcertId': _activeConcertId,
      'concertStageVisible': _concertStageVisible,
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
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
    _concertTickets.add(
      ConcertTicketEntry(
        id: 'ticket_${now}_${_rng.nextInt(9999)}',
        expiresAtEpochMs: 0x7fffffffffffffff,
      ),
    );
    notifyListeners();
    await _saveState();
  }

  Future<bool> consumeConcertTickets(int count) async {
    final need = max<int>(1, count);
    await _cleanupExpiredConcertTickets();
    final now = DateTime.now().millisecondsSinceEpoch;
    _concertTickets.sort((a, b) => a.expiresAtEpochMs.compareTo(b.expiresAtEpochMs));
    final validIndices = <int>[];
    for (int i = 0; i < _concertTickets.length && validIndices.length < need; i++) {
      if (_concertTickets[i].isValidAt(now)) validIndices.add(i);
    }
    if (validIndices.length < need) return false;
    for (final idx in validIndices.reversed) {
      _concertTickets.removeAt(idx);
    }
    notifyListeners();
    await _saveState();
    return true;
  }

  Future<bool> consumeOneConcertTicket() => consumeConcertTickets(1);

  Future<bool> reserveConcertTickets(String zipFileName, int count) async {
    return reserveTicketsForDownload(count);
  }

  Future<void> refundReservedConcertTickets(String zipFileName) async {
    if (_reservedTickets <= 0) return;
    final refundCount = _reservedTickets;
    _reservedTickets = 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    for (int i = 0; i < refundCount; i++) {
      _concertTickets.add(ConcertTicketEntry(id: 'refund_${now}_$i', expiresAtEpochMs: 0x7fffffffffffffff));
    }
    notifyListeners();
    await _saveState();
  }

  Future<void> commitConcertTickets(String zipFileName) async {
    await commitReservedTickets();
  }

  Future<bool> reserveTicketsForDownload(int count) async {
    final ok = await consumeConcertTickets(count);
    if (!ok) return false;
    _reservedTickets += max<int>(1, count);
    await _saveState();
    return true;
  }

  Future<void> commitReservedTickets() async {
    _reservedTickets = 0;
    await _saveState();
  }

  Future<void> refreshRemoteConcertList() async {
    _isLoadingRemoteConcerts = true;
    _concertErrorMessage = null;
    notifyListeners();
    try {
      final res = await http
          .get(Uri.parse('$_workerBaseUrl/list'), headers: _workerHeaders)
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        _concertErrorMessage = '一覧取得に失敗しました (${res.statusCode})';
        return;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final rawFiles = (data['files'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .where((name) => name.toLowerCase().endsWith('.zip'))
          .toList();
      _remoteZipNames
        ..clear()
        ..addAll(rawFiles);
      for (final zipName in rawFiles) {
        final taggedSize = parseSizeBytesFromName(zipName);
        if (taggedSize > 0) {
          _remoteZipSizes[zipName] = taggedSize;
        } else if (!_remoteZipSizes.containsKey(zipName) || (_remoteZipSizes[zipName] ?? 0) <= 0) {
          unawaited(fetchConcertZipSizeBytes(zipName).then((_) => notifyListeners()));
        }
      }
      _hasFetchedRemoteConcertList = true;
      await cleanupEndedConcertTabs();
    } catch (e) {
      _concertErrorMessage = '通信エラー: $e';
    } finally {
      _isLoadingRemoteConcerts = false;
      notifyListeners();
    }
  }

  Future<int> fetchConcertZipSizeBytes(String zipFileName) async {
    final taggedSize = parseSizeBytesFromName(zipFileName);
    if (taggedSize > 0) {
      _remoteZipSizes[zipFileName] = taggedSize;
      return taggedSize;
    }
    final cached = _remoteZipSizes[zipFileName];
    if (cached != null && cached > 0) return cached;
    try {
      final uri = Uri.parse('$_workerBaseUrl/download').replace(
        queryParameters: {'file': zipFileName},
      );
      final head = await http
          .head(uri, headers: _workerHeaders)
          .timeout(const Duration(seconds: 15));
      final lenHeader = head.headers['content-length'];
      final parsed = int.tryParse(lenHeader ?? '') ?? 0;
      if (parsed > 0) {
        _remoteZipSizes[zipFileName] = parsed;
        return parsed;
      }
    } catch (_) {}
    return 0;
  }

  Future<Directory> _concertExtractDir(String concertId) async {
    final base = await getApplicationDocumentsDirectory();
    return Directory('${base.path}/concerts/$concertId');
  }

  Future<void> _deleteConcertLocalData(String concertId, String? zipFileName) async {
    final extractDir = await _concertExtractDir(concertId);
    if (await extractDir.exists()) {
      try { await extractDir.delete(recursive: true); } catch (_) {}
    }
    if (zipFileName == null || zipFileName.isEmpty) return;
    final base = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${base.path}/concert_downloads');
    final safeZipName = zipFileName.split('/').last.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    for (final suffix in ['', '.part']) {
      final file = File('${downloadDir.path}/$safeZipName$suffix');
      if (await file.exists()) {
        try { await file.delete(); } catch (_) {}
      }
    }
  }

  Future<void> cleanupEndedConcertTabs() async {
    if (!_hasFetchedRemoteConcertList) return;
    if (_remoteZipNames.isEmpty && _concertErrorMessage != null) return;
    final availableZips = _remoteZipNames.toSet();
    final endedIds = _concertPacks.entries
        .where((e) => !availableZips.contains(e.value.zipFileName))
        .map((e) => e.key)
        .toList();
    if (endedIds.isEmpty) return;
    for (final id in endedIds) {
      final endedPack = _concertPacks.remove(id);
      _concertTabOrder.remove(id);
      _concertOnButtonIds.removeWhere((btnId) => btnId.startsWith(id));
      if (endedPack != null) {
        _concertDownloadProgress.remove(endedPack.zipFileName);
        _concertDownloadBytes.remove(endedPack.zipFileName);
        _concertDownloadFailed.remove(endedPack.zipFileName);
      }
      await _deleteConcertLocalData(id, endedPack?.zipFileName);
    }
    if (_activeConcertId != null &&
        _activeConcertId != ticketBoothTabId &&
        !_concertPacks.containsKey(_activeConcertId)) {
      _activeConcertId = ticketBoothTabId;
    }
    notifyListeners();
    await _saveState();
  }

  Future<bool> downloadAndUnpackZipConcert(String zipFileName) async {
    final concertId =
        'concert_${zipFileName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}';
    final tabName = zipToConcertTitle(zipFileName);
    _concertErrorMessage = null;
    _concertDownloadFailed.remove(zipFileName);
    final taggedSize = parseSizeBytesFromName(zipFileName);
    if (taggedSize > 0) _remoteZipSizes[zipFileName] = taggedSize;

    final baseDir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${baseDir.path}/concert_downloads');
    await downloadDir.create(recursive: true);
    final safeZipName = zipFileName.split('/').last.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final partFile = File('${downloadDir.path}/$safeZipName.part');
    final finalZipFile = File('${downloadDir.path}/$safeZipName');

    try {
      var existingBytes = await partFile.exists() ? await partFile.length() : 0;
      _concertDownloadBytes[zipFileName] = existingBytes;
      _concertDownloadProgress[zipFileName] = taggedSize > 0
          ? (existingBytes / taggedSize).clamp(0.0, 0.999).toDouble()
          : 0.0;
      notifyListeners();
      final uri = Uri.parse('$_workerBaseUrl/download').replace(
        queryParameters: {'file': zipFileName},
      );
      final client = http.Client();
      http.StreamedResponse response;
      try {
        final request = http.Request('GET', uri)..headers.addAll(_workerHeaders);
        if (existingBytes > 0) {
          request.headers['Range'] = 'bytes=$existingBytes-';
        }
        response = await client.send(request).timeout(const Duration(minutes: 3));

        // Range非対応サーバーが200を返した場合は、重複追記せず先頭から保存し直す。
        if (existingBytes > 0 && response.statusCode == 200) {
          await partFile.writeAsBytes(const <int>[], flush: true);
          existingBytes = 0;
        } else if (response.statusCode != 200 && response.statusCode != 206) {
          throw HttpException('ダウンロード失敗 (${response.statusCode})');
        }

        final contentRange = response.headers['content-range'];
        int totalBytes = taggedSize;
        if (contentRange != null) {
          final m = RegExp(r'/([0-9]+)$').firstMatch(contentRange);
          if (m != null) totalBytes = int.tryParse(m.group(1)!) ?? totalBytes;
        }
        if (totalBytes <= 0) {
          final contentLength = int.tryParse(response.headers['content-length'] ?? '') ?? 0;
          totalBytes = contentLength > 0 ? contentLength + existingBytes : 0;
        }
        if (totalBytes > 0) _remoteZipSizes[zipFileName] = totalBytes;

        final raf = await partFile.open(mode: FileMode.append);
        try {
          var downloaded = existingBytes;
          _concertDownloadBytes[zipFileName] = downloaded;
          _concertDownloadProgress[zipFileName] = totalBytes > 0
              ? (downloaded / totalBytes).clamp(0.0, 0.999).toDouble()
              : 0.0;
          notifyListeners();
          await for (final chunk in response.stream.timeout(
            const Duration(minutes: 2),
            onTimeout: (sink) => sink.addError(TimeoutException('通信が2分間停止しました')),
          )) {
            await raf.writeFrom(chunk);
            downloaded += chunk.length;
            _concertDownloadBytes[zipFileName] = downloaded;
            _concertDownloadProgress[zipFileName] = totalBytes > 0
                ? (downloaded / totalBytes).clamp(0.0, 0.999).toDouble()
                : 0.0;
            notifyListeners();
          }
          await raf.flush();
        } finally {
          await raf.close();
        }
      } finally {
        client.close();
      }

      final downloadedBytes = await partFile.length();
      final expectedBytes = taggedSize > 0 ? taggedSize : (_remoteZipSizes[zipFileName] ?? 0);
      if (downloadedBytes <= 0 || (expectedBytes > 0 && downloadedBytes < expectedBytes)) {
        throw HttpException('ダウンロードが未完了です ($downloadedBytes / $expectedBytes bytes)');
      }
      if (await finalZipFile.exists()) await finalZipFile.delete();
      await partFile.rename(finalZipFile.path);

      final zipBytes = await finalZipFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(zipBytes);
      final extractDir = await _concertExtractDir(concertId);
      if (await extractDir.exists()) await extractDir.delete(recursive: true);
      await extractDir.create(recursive: true);

      final extractedFiles = <String>[];
      for (final file in archive) {
        if (!file.isFile) continue;
        final safeName = file.name.replaceAll('..', '');
        final outFile = File('${extractDir.path}/$safeName');
        await outFile.parent.create(recursive: true);
        await outFile.writeAsBytes(file.content as List<int>, flush: true);
        extractedFiles.add(outFile.path);
      }

      String? mainImageGif;
      String? mainImagePng;
      final stageGifs = <String>[];
      final stageVideos = <String>[];
      final videoFiles = <String>[];
      String? btnNormal;
      String? btnActive;
      final audioFiles = <String>[];
      for (final path in extractedFiles) {
        final lower = path.toLowerCase();
        final base = lower.split('/').last;
        if (lower.endsWith('.mp3') || lower.endsWith('.wav') ||
            lower.endsWith('.m4a') || lower.endsWith('.ogg')) {
          audioFiles.add(path);
        } else if (base == 'concert_main.gif') {
          mainImageGif = path;
        } else if (base == 'concert_main.png' || base == 'concert_main.jpg') {
          mainImagePng = path;
        } else if (RegExp(r'^concert_stage\d+\.gif$', caseSensitive: false).hasMatch(base)) {
          stageGifs.add(path);
        } else if (RegExp(r'^concert_stage_\d+\.mp4$', caseSensitive: false).hasMatch(base)) {
          stageVideos.add(path);
        } else if (base == 'concert_normal.png' || base == 'concert_normal.jpg') {
          btnNormal = path;
        } else if (base == 'concert_active.gif') {
          btnActive = path;
        } else if (lower.endsWith('.mp4')) {
          videoFiles.add(path);
        }
      }
      stageGifs.sort();
      stageVideos.sort();
      videoFiles.sort();
      int? concertPosition(String path) {
        final name = path.split('/').last;
        final match = RegExp(r'^concert_(\d+)#', caseSensitive: false).firstMatch(name);
        return int.tryParse(match?.group(1) ?? '');
      }
      audioFiles.sort((a, b) {
        final pa = concertPosition(a);
        final pb = concertPosition(b);
        if (pa != null && pb != null && pa != pb) return pa.compareTo(pb);
        return a.compareTo(b);
      });
      final ticketCost = parseTicketCostFromName(zipFileName);
      final limitedAudioFiles = audioFiles.take(20).toList();
      final buttons = <SoundButtonModel>[];
      final durationProbe = AudioPlayer();
      try {
        for (var i = 0; i < limitedAudioFiles.length; i++) {
          final path = limitedAudioFiles[i];
          final baseNoExt = path.split('/').last.replaceAll(RegExp(r'\.[^.]+$'), '');
          final hashMatch = RegExp(r'#([^#]+)#').firstMatch(baseNoExt);
          final rawTitle = (hashMatch != null ? hashMatch.group(1)! : baseNoExt).trim();
          final priceMatch = RegExp(r'\(￥(\d+)\)$').firstMatch(baseNoExt);
          final priceYen = int.tryParse(priceMatch?.group(1) ?? '') ?? -1;
          final title = rawTitle.replaceAll(RegExp(r'\s*\(￥\d+\)$'), '').trim();
          final audioBase = path.split('/').last;
          final audioPrefixMatch = RegExp(r'^(concert_\d+)', caseSensitive: false).firstMatch(audioBase);
          final audioPrefix = audioPrefixMatch?.group(1)?.toLowerCase();
          String? pairedVideo;
          if (audioPrefix != null) {
            for (final candidate in videoFiles) {
              final videoBase = candidate.split('/').last.toLowerCase();
              if (videoBase == '$audioPrefix.mp4') {
                pairedVideo = candidate;
                break;
              }
            }
          }
          int? durationMs;
          try {
            await durationProbe.setFilePath(path);
            durationMs = durationProbe.duration?.inMilliseconds;
          } catch (_) {}
          buttons.add(SoundButtonModel(
            id: '${concertId}_btn_$i',
            title: title.isEmpty ? baseNoExt : title,
            filePath: path,
            isAsset: false,
            durationMs: durationMs,
            volume: 1.0,
            shopPriceYen: priceYen,
            concertVideoFilePath: pairedVideo,
            normalAssetPath: btnNormal ?? 'concert_normal.png',
            activeAssetPath: btnActive ?? 'concert_active.gif',
          ));
        }
      } finally {
        await durationProbe.dispose();
      }
      final existingPack = _concertPacks[concertId];
      _concertPacks[concertId] = ConcertPackModel(
        concertId: concertId, tabName: tabName, zipFileName: zipFileName,
        fileSizeBytes: downloadedBytes, downloadedBytes: downloadedBytes,
        isCompleted: true, ticketCost: ticketCost,
        sessionExpiresAtEpochMs: existingPack?.sessionExpiresAtEpochMs,
        mainImageAsset: mainImageGif ?? mainImagePng ?? 'concert_main.png',
        stageGifAssets: stageGifs.take(10).toList(),
        stageVideoAssets: stageVideos.take(10).toList(),
        buttonNormalAsset: btnNormal ?? 'concert_normal.png',
        buttonActiveAsset: btnActive ?? 'concert_active.gif', buttons: buttons,
      );
      _concertTabOrder.remove(concertId);
      _concertTabOrder.add(concertId);
      _activeConcertId = concertId;
      _activeConcertVideoPath = null;
      _concertStageIndex = 0;
      _concertDownloadBytes[zipFileName] = downloadedBytes;
      _concertDownloadProgress[zipFileName] = 1.0;
      _concertDownloadFailed.remove(zipFileName);
      _remoteZipSizes[zipFileName] = downloadedBytes;
      notifyListeners();
      await _saveState();
      return true;
    } catch (e) {
      // .partを保持し、次回はHTTP Rangeで続きから再開する。
      final partialBytes = await partFile.exists() ? await partFile.length() : 0;
      _concertDownloadBytes[zipFileName] = partialBytes;
      final totalBytes = taggedSize > 0 ? taggedSize : (_remoteZipSizes[zipFileName] ?? 0);
      _concertDownloadProgress[zipFileName] = totalBytes > 0
          ? (partialBytes / totalBytes).clamp(0.0, 0.999).toDouble()
          : 0.0;
      _concertDownloadFailed.add(zipFileName);
      _concertErrorMessage = 'ダウンロードを中断しました。保存済みデータから再開できます。';
      notifyListeners();
      await _saveState();
      return false;
    }
  }

  ConcertPackModel? concertPackById(String concertId) => _concertPacks[concertId];

  ConcertPackModel? concertPackByZipName(String zipFileName) {
    for (final pack in _concertPacks.values) {
      if (pack.zipFileName == zipFileName) return pack;
    }
    return null;
  }

  bool isConcertAlreadyEntered(String zipFileName) {
    final pack = concertPackByZipName(zipFileName);
    if (pack == null || !pack.isCompleted) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    return !pack.isSessionExpiredAt(now);
  }

  Future<void> activateConcertSession(String concertId, {int days = 3, int? hours}) async {
    final pack = _concertPacks[concertId];
    if (pack == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await commitReservedTickets();
    final durationMs = hours != null
        ? hours * 60 * 60 * 1000
        : days * 24 * 60 * 60 * 1000;
    pack.sessionExpiresAtEpochMs = now + durationMs;
    _activeConcertId = concertId;
    _concertStageIndex = 0;
    await stopAllPlayback();
    notifyListeners();
    await _saveState();
  }

  Future<void> deleteConcertPackAndTab(String concertId) async {
    final pack = _concertPacks.remove(concertId);
    _activeConcertVideoPath = null;
    _concertTabOrder.remove(concertId);
    _concertOnButtonIds.removeWhere((btnId) => btnId.startsWith(concertId));
    if (pack != null) {
      _concertDownloadProgress.remove(pack.zipFileName);
      _concertDownloadBytes.remove(pack.zipFileName);
      _concertDownloadFailed.remove(pack.zipFileName);
    }
    await _deleteConcertLocalData(concertId, pack?.zipFileName);
    if (_activeConcertId == concertId) {
      _activeConcertId = ticketBoothTabId;
    }
    await stopAllPlayback();
    notifyListeners();
    await _saveState();
  }

  Future<void> selectConcertTab(String concertId) async {
    _activeConcertVideoPath = null;
    if (concertId == ticketBoothTabId) {
      _activeConcertId = ticketBoothTabId;
      await stopAllPlayback();
      notifyListeners();
      await _saveState();
      return;
    }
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
    if (pack == null) return;
    final stageCount = max(pack.stageGifAssets.length, pack.stageVideoAssets.length);
    if (stageCount <= 1) return;
    if (stageCount >= 3) {
      if (_concertStageIndex == 1) {
        _concertStageIndex = 2;
      } else {
        _concertStageIndex = 1;
      }
    } else {
      _concertStageIndex = (_concertStageIndex + 1) % stageCount;
    }
  }

  Future<void> onConcertButtonTapped(SoundButtonModel btn) async {
    final isCurrentlyOn = _concertOnButtonIds.contains(btn.id);
    if (isCurrentlyOn) {
      _concertOnButtonIds.remove(btn.id);
      _activeConcertVideoPath = null;
      await stopAllPlayback();
      notifyListeners();
      return;
    }

    _concertOnButtonIds
      ..clear()
      ..add(btn.id);
    _activeConcertVideoPath = btn.concertVideoFilePath;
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

    final lbl = currentLabel;
    final removedButtons = lbl.buttons.where((b) => targetIds.contains(b.id)).toList();
    lbl.buttons.removeWhere((b) => targetIds.contains(b.id));
    if (_currentMode == PlayMode.myVoice) {
      for (final button in removedButtons) {
        final costumeId = 'my_voice_button:${button.id}';
        final removedPlacementIds = <String>[];
        for (final otherLabel in [..._standardLabels, ..._djLabels]) {
          removedPlacementIds.addAll(
            otherLabel.buttons.where((placed) => placed.costumeId == costumeId).map((placed) => placed.id),
          );
          otherLabel.buttons.removeWhere((placed) => placed.costumeId == costumeId);
        }
        _activeButtonIds.removeAll(removedPlacementIds);
        await _deleteMyVoiceRecordingFile(button);
      }
    }

    _activeButtonIds.removeAll(targetIds);

    notifyListeners();
    await _saveState();
  }

  void toggleFullScreen() {
    _isFullScreen = !_isFullScreen;
    notifyListeners();
    unawaited(_saveState());
  }

  Future<void> setPlayMode(PlayMode mode) async {
    _isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();
    _cancelAutoTimer();
    _autoTimerStartedByUser = false;
    _isPlayingAutoTrack = false;
    await stopAllPlayback();
    await stopPreviewPlayback();

    _currentMode = mode;
    _sequentialCursor = 0;
    notifyListeners();
    await _saveState();
  }

  Future<void> selectLabel(String labelId) async {
    if (_currentMode == PlayMode.concert) {
      await selectConcertTab(labelId);
      return;
    }
    _isSelectionDeleteMode = false;
    _selectedDeleteIds.clear();
    await stopAllPlayback();
    if (_currentMode == PlayMode.myVoice) {
      if (_activeMyVoiceLabelId != labelId) {
        _activeMyVoiceLabelId = labelId;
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
    final targetList = _currentMode == PlayMode.myVoice
        ? _myVoiceLabels
        : (_currentMode == PlayMode.dj ? _djLabels : _standardLabels);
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

  Future<void> addLabelWithCpPurchase({required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final isDj = _currentMode == PlayMode.dj;
    final isMyVoice = _currentMode == PlayMode.myVoice;
    final now = DateTime.now().millisecondsSinceEpoch;
    final prefix = isMyVoice ? 'my_voice_label' : (isDj ? 'dj_label' : 'label');
    final newLabel = LabelModel(
      id: '${prefix}_${now}_${_rng.nextInt(9999)}',
      name: trimmed,
      maxButtons: 0,
      gridColumns: 3,
    );
    if (isMyVoice) {
      _myVoiceLabels.add(newLabel);
      _activeMyVoiceLabelId = newLabel.id;
    } else if (isDj) {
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

  Future<void> purchaseExtraButtonSlots(int count) async {
    if (_currentMode == PlayMode.concert || count <= 0) return;
    final lbl = currentLabel;
    lbl.maxButtons = min<int>(maxButtonsPerLabel, lbl.maxButtons + count);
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
    final isMyVoice = _currentMode == PlayMode.myVoice;
    final now = DateTime.now().millisecondsSinceEpoch;
    final prefix = isMyVoice ? 'my_voice_label' : (isDj ? 'dj_label' : 'label');
    final newLabel = LabelModel(
      id: '${prefix}_${now}_${_rng.nextInt(9999)}',
      name: trimmed,
      maxButtons: fullCapacityPurchase ? maxButtonsPerLabel : 4,
      gridColumns: 3,
    );
    if (isMyVoice) {
      _myVoiceLabels.add(newLabel);
      _activeMyVoiceLabelId = newLabel.id;
    } else if (isDj) {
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
    final computedDuration = item.durationMs ??
        (item.defaultEndMs != null
            ? max<int>(500, item.defaultEndMs! - item.defaultStartMs)
            : 4000);
    return PickedAudioCandidate(
      filePath: item.assetPath,
      isAsset: item.isAsset,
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
    DjButtonPlayType djPlayType = DjButtonPlayType.timed,
    int djTouchDurationMs = 60000,
    String? costumeId,
    String? normalAssetPath,
    String? activeAssetPath,
    String? processedFilePath,
    bool useProcessedAudio = false,
  }) async {
    if (_currentMode == PlayMode.concert) return;
    final lbl = currentLabel;
    if (lbl.remainingButtons <= 0) return;

    final isDj = _currentMode == PlayMode.dj || _currentMode == PlayMode.myVoice;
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
      processedFilePath: processedFilePath,
      useProcessedAudio: useProcessedAudio && processedFilePath != null,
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
    bool? useProcessedAudio,
    bool updateProcessedFile = false,
    String? processedFilePath,
  }) {
    for (final list in [_standardLabels, _djLabels, _myVoiceLabels]) {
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
            if (updateProcessedFile) btn.processedFilePath = processedFilePath;
            if (useProcessedAudio != null) {
              btn.useProcessedAudio = useProcessedAudio && btn.processedFilePath != null;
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
    SoundButtonModel? removedButton;
    for (final label in _myVoiceLabels) {
      for (final button in label.buttons) {
        if (button.id == buttonId) removedButton = button;
      }
    }
    for (final list in [_standardLabels, _djLabels, _myVoiceLabels]) {
      for (final lbl in list) {
        lbl.buttons.removeWhere((b) => b.id == buttonId);
      }
    }
    if (removedButton != null) {
      final costumeId = 'my_voice_button:$buttonId';
      final removedPlacementIds = <String>[];
      for (final otherLabel in [..._standardLabels, ..._djLabels]) {
        removedPlacementIds.addAll(
          otherLabel.buttons.where((placed) => placed.costumeId == costumeId).map((placed) => placed.id),
        );
        otherLabel.buttons.removeWhere((placed) => placed.costumeId == costumeId);
      }
      _activeButtonIds.removeAll(removedPlacementIds);
      await _deleteMyVoiceRecordingFile(removedButton);
    }
    notifyListeners();
    await _saveState();
  }

  Future<void> _deleteMyVoiceRecordingFile(SoundButtonModel button) async {
    if (button.isAsset || !button.filePath.contains('/my_voice/')) return;
    try {
      final file = File(button.filePath);
      if (await file.exists()) await file.delete();
    } catch (_) {}
    final processed = button.processedFilePath;
    if (processed != null && processed.isNotEmpty) {
      try { final file = File(processed); if (await file.exists()) await file.delete(); } catch (_) {}
      try { final file = File('$processed.settings.json'); if (await file.exists()) await file.delete(); } catch (_) {}
    }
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
      isAsset: item.isAsset,
      seekMs: item.defaultStartMs,
      volume: 1.0,
      durationMs: 3000,
      itemId: item.id,
    );
  }

  Future<void> purchaseConcertCostumeItem(CostumeItemModel item) async {
    if (_ownedCostumeIds.contains(item.id)) return;
    if (!item.assetPath.startsWith('assets/') && !await File(item.assetPath).exists()) {
      throw FileSystemException('購入対象の音声ファイルが見つかりません', item.assetPath);
    }
    final base = await getApplicationDocumentsDirectory();
    final safeId = item.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final targetDir = Directory('${base.path}/owned_concert_costumes/$safeId');
    await targetDir.create(recursive: true);

    Future<String> keepAsset(
      String source,
      String fallbackName,
      String fallbackAsset,
    ) async {
      if (source.startsWith('assets/')) return source;
      final sourceFile = File(source);
      if (!await sourceFile.exists()) return fallbackAsset;
      final ext = sourceFile.path.contains('.')
          ? sourceFile.path.substring(sourceFile.path.lastIndexOf('.'))
          : '';
      final target = File('${targetDir.path}/$fallbackName$ext');
      await sourceFile.copy(target.path);
      return target.path;
    }

    final audioPath = await keepAsset(item.assetPath, 'audio', item.assetPath);
    final normalPath = await keepAsset(
      item.normalAssetPath, 'normal', 'assets/images/button_red_normal.png',
    );
    final activePath = await keepAsset(
      item.activeAssetPath, 'active', 'assets/images/button_red_active.gif',
    );
    final saved = CostumeItemModel(
      id: item.id, animalId: 'concert_purchased', animalLabel: 'コンサート',
      category: CostumeCategory.voice, title: item.title,
      assetPath: audioPath, normalAssetPath: normalPath, activeAssetPath: activePath,
      defaultStartMs: item.defaultStartMs, defaultEndMs: item.defaultEndMs,
      durationMs: item.durationMs, priceYen: item.priceYen, isAsset: audioPath.startsWith('assets/'),
    );
    _purchasedConcertCostumes[item.id] = saved;
    _ownedCostumeIds.add(item.id);
    notifyListeners();
    await _saveState();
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
      // just_audio の play() Future は再生終了まで完了しないため、
      // ここで await すると呼び出し元の画面更新が試聴終了後になってしまう。
      // 再生開始だけを行い、終了・失敗は下の監視処理で扱う。
      unawaited(
        _previewPlayer.play().catchError((Object error) {
          _previewingItemId = null;
          notifyListeners();
        }),
      );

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

    // 同時モードで同じボタンを再タップした場合は、プレビュー停止を待たず対象音声を止める。
    if (_currentMode == PlayMode.multi && _activeButtonIds.contains(btn.id)) {
      await _stopMultiButton(btn.id);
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
      if (_activeButtonIds.length >= maxConcurrentMultiPlayers) {
        _glitchNonce++;
        notifyListeners();
        return;
      }
      _activeButtonIds.add(btn.id);
      notifyListeners();
      await _playOnFreeMultiPlayer(
        buttonId: btn.id,
        filePath: btn.playbackFilePath,
        isAsset: btn.isAsset,
        seekMs: startMs,
        volume: btn.volume,
        durationMs: playDurationMs,
      );
      return;
    }

    _activeButtonIds
      ..clear()
      ..add(btn.id);
    notifyListeners();

    await _playOnSinglePlayer(
      buttonId: btn.id,
      filePath: btn.playbackFilePath,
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
    final generation = ++_singlePlaybackGeneration;
    _singleStopTimer?.cancel();
    _singleStopTimer = null;
    _singleActiveButtonId = null;
    try {
      await _singlePlayer.stop();
      if (generation != _singlePlaybackGeneration) return;
      if (isAsset) {
        await _singlePlayer.setAsset(filePath);
      } else {
        await _singlePlayer.setFilePath(filePath);
      }
      if (generation != _singlePlaybackGeneration) return;
      await _singlePlayer.setVolume(volume.clamp(0.0, 1.0));
      if (generation != _singlePlaybackGeneration) return;
      if (seekMs > 0) {
        await _singlePlayer.seek(Duration(milliseconds: seekMs));
      }
      if (generation != _singlePlaybackGeneration) return;

      _singleActiveButtonId = buttonId;
      if (durationMs != null && durationMs > 0) {
        _singleStopTimer = Timer(Duration(milliseconds: durationMs), () {
          unawaited(_finishSinglePlayback(
            buttonId,
            generation,
            stopPlayer: true,
          ));
        });
      }
      unawaited(_singlePlayer.play().catchError((Object _) {
        if (generation == _singlePlaybackGeneration) {
          unawaited(_finishSinglePlayback(buttonId, generation));
        }
      }));
    } catch (_) {
      if (generation == _singlePlaybackGeneration) {
        _singleActiveButtonId = null;
        _singleStopTimer?.cancel();
        _singleStopTimer = null;
        _activeButtonIds.remove(buttonId);
        _concertOnButtonIds.remove(buttonId);
        notifyListeners();
      }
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
    for (final player in _multiPlayers) {
      if (!_multiButtonIdByPlayer.containsKey(player)) {
        target = player;
        break;
      }
    }
    target ??= _multiPlayers.first;

    final generation = (_multiPlaybackGenerations[buttonId] ?? 0) + 1;
    _multiPlaybackGenerations[buttonId] = generation;
    _multiPlayerByButtonId[buttonId] = target;
    _multiButtonIdByPlayer[target] = buttonId;
    _multiStopTimers.remove(buttonId)?.cancel();

    try {
      await target.stop();
      if (_multiPlaybackGenerations[buttonId] != generation) return;

      // 同時モード専用：指定された再生区間を1つのクリップとして繰り返す。
      // DJモード・単発モードの再生設定には触れない。
      final UriAudioSource source = isAsset
          ? AudioSource.asset(filePath)
          : AudioSource.file(filePath);
      await target.setAudioSource(
        ClippingAudioSource(
          child: source,
          start: Duration(milliseconds: seekMs),
          end: durationMs != null && durationMs > 0
              ? Duration(milliseconds: seekMs + durationMs)
              : null,
        ),
      );
      if (_multiPlaybackGenerations[buttonId] != generation) return;
      await target.setLoopMode(LoopMode.one);
      if (_multiPlaybackGenerations[buttonId] != generation) return;
      await target.setVolume(volume.clamp(0.0, 1.0));
      if (_multiPlaybackGenerations[buttonId] != generation) return;

      // 同時モードは再タップまたは一括停止されるまでループ再生する。
      _multiStopTimers.remove(buttonId)?.cancel();
      unawaited(target.play().catchError((Object _) {
        if (_multiPlaybackGenerations[buttonId] == generation) {
          unawaited(_stopMultiButton(buttonId));
        }
      }));
    } catch (_) {
      if (_multiPlaybackGenerations[buttonId] == generation) {
        _multiStopTimers.remove(buttonId)?.cancel();
        if (identical(_multiPlayerByButtonId[buttonId], target)) {
          _multiPlayerByButtonId.remove(buttonId);
        }
        if (_multiButtonIdByPlayer[target] == buttonId) {
          _multiButtonIdByPlayer.remove(target);
        }
        _activeButtonIds.remove(buttonId);
        _concertOnButtonIds.remove(buttonId);
        notifyListeners();
      }
    }
  }

  void handleDjPointerMove(int pointerId, String? hoveredButtonId) {
    if (_isSelectionDeleteMode ||
        (_currentMode != PlayMode.dj && _currentMode != PlayMode.myVoice)) return;
    final prevBtnId = _djActiveButtonByPointer[pointerId];
    if (prevBtnId == hoveredButtonId) return;

    if (prevBtnId != null) {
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

    if (btn.djPlayType == DjButtonPlayType.timed) {
      final playMs = rangeRemainMs != null
          ? max<int>(100, min<int>(btn.djTouchDurationMs, rangeRemainMs))
          : max<int>(100, btn.djTouchDurationMs);
      unawaited(
        _startDjTimedPlayback(
          buttonId: btn.id,
          filePath: btn.playbackFilePath,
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
          filePath: btn.playbackFilePath,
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
    if (prevBtnId != null) {
      _stopDjHoldForPointer(pointerId, prevBtnId);
    }
    notifyListeners();
  }

  _DjPlaybackEntry _reserveDjPlayback({
    required String buttonId,
    required bool isHold,
    int? pointerId,
  }) {
    // DJの定時再生・ホールド再生を共通の5枠で管理する。
    // 6件目は最も古い再生を終了して新しい再生を開始する。
    if (_djActivePlaybacks.length >= maxConcurrentDjPlaybacks) {
      _removeDjPlayback(_djActivePlaybacks.first);
    }

    final entry = _DjPlaybackEntry(
      player: AudioPlayer(),
      buttonId: buttonId,
      pointerId: pointerId,
      isHold: isHold,
    );
    _djActivePlaybacks.add(entry);
    if (pointerId != null && isHold) {
      _djHoldPlayersByPointer[pointerId] = entry;
    }
    _recomputeActiveDjButtons();
    return entry;
  }

  bool _isDjPlaybackActive(_DjPlaybackEntry entry) =>
      _djActivePlaybacks.contains(entry);

  void _removeDjPlayback(_DjPlaybackEntry entry) {
    if (!_djActivePlaybacks.remove(entry)) return;
    entry.timer?.cancel();
    entry.completionSub?.cancel();
    final pointerId = entry.pointerId;
    if (pointerId != null &&
        identical(_djHoldPlayersByPointer[pointerId], entry)) {
      _djHoldPlayersByPointer.remove(pointerId);
    }
    _recomputeActiveDjButtons();
    notifyListeners();
    unawaited(() async {
      try {
        await entry.player.stop();
      } catch (_) {}
      try {
        await entry.player.dispose();
      } catch (_) {}
    }());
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
    final entry = _reserveDjPlayback(
      buttonId: buttonId,
      isHold: true,
      pointerId: pointerId,
    );
    try {
      await entry.player.setLoopMode(LoopMode.one);
      if (!_isDjPlaybackActive(entry)) return;
      final childSource = isAsset
          ? AudioSource.asset(filePath)
          : AudioSource.file(filePath);
      await entry.player.setAudioSource(
        ClippingAudioSource(
          child: childSource,
          start: Duration(milliseconds: max<int>(0, seekMs)),
          end: maxDurationMs != null && maxDurationMs > 0
              ? Duration(milliseconds: seekMs + maxDurationMs)
              : null,
        ),
      );
      if (!_isDjPlaybackActive(entry)) return;
      await entry.player.setVolume(volume.clamp(0.0, 1.0));
      if (!_isDjPlaybackActive(entry)) return;
      await entry.player.play();
    } catch (_) {
      _removeDjPlayback(entry);
    }
  }

  void _stopDjHoldForPointer(int pointerId, String buttonId) {
    final entry = _djHoldPlayersByPointer[pointerId];
    if (entry != null && entry.isHold && entry.buttonId == buttonId) {
      _removeDjPlayback(entry);
    }
  }

  void _recomputeActiveDjButtons() {
    _activeButtonIds
      ..clear()
      ..addAll(_djActivePlaybacks.map((entry) => entry.buttonId));
  }

  Future<void> _startDjTimedPlayback({
    required String buttonId,
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double volume,
    required int durationMs,
  }) async {
    final entry = _reserveDjPlayback(
      buttonId: buttonId,
      isHold: false,
    );
    try {
      await entry.player.setLoopMode(LoopMode.off);
      if (!_isDjPlaybackActive(entry)) return;
      if (isAsset) {
        await entry.player.setAsset(filePath);
      } else {
        await entry.player.setFilePath(filePath);
      }
      if (!_isDjPlaybackActive(entry)) return;
      await entry.player.setVolume(volume.clamp(0.0, 1.0));
      if (seekMs > 0) {
        await entry.player.seek(Duration(milliseconds: seekMs));
      }
      if (!_isDjPlaybackActive(entry)) return;
      entry.completionSub = entry.player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          _removeDjPlayback(entry);
        }
      });
      entry.timer = Timer(Duration(milliseconds: durationMs), () {
        _removeDjPlayback(entry);
      });
      unawaited(entry.player.play().catchError((_) {
        _removeDjPlayback(entry);
      }));
    } catch (_) {
      _removeDjPlayback(entry);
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
    if (_isSelectionDeleteMode || _isAdvancingAutoTimerTrack) return;
    if (_isPlayingAutoTrack && _autoTimerPlayToEnd) return;
    final buttons = currentLabel.buttons;
    if (buttons.isEmpty) return;
    final nextBtn = _pickNextAutoTimerButton(buttons);
    if (nextBtn == null) return;
    _isAdvancingAutoTimerTrack = true;
    _isPlayingAutoTrack = true;
    try {
      await onButtonTapped(nextBtn, fromAutoTimer: true);
    } finally {
      _isAdvancingAutoTimerTrack = false;
      if (!_autoTimerPlayToEnd) {
        _isPlayingAutoTrack = false;
      }
    }
  }

  Future<void> stopAllPlayback() async {
    _singlePlaybackGeneration++;
    _singleActiveButtonId = null;
    _singleStopTimer?.cancel();
    _singleStopTimer = null;
    for (final id in _multiPlaybackGenerations.keys.toList()) {
      _multiPlaybackGenerations[id] = (_multiPlaybackGenerations[id] ?? 0) + 1;
    }
    for (final timer in _multiStopTimers.values) {
      timer.cancel();
    }
    _multiStopTimers.clear();
    _multiPlayerByButtonId.clear();
    _multiButtonIdByPlayer.clear();
    _cancelAutoTimer();
    _isPlayingAutoTrack = false;
    _activeButtonIds.clear();
    _concertOnButtonIds.clear();

    _djActiveButtonByPointer.clear();
    final djEntries = _djActivePlaybacks.toList();
    _djActivePlaybacks.clear();
    _djHoldPlayersByPointer.clear();
    for (final entry in djEntries) {
      entry.timer?.cancel();
      await entry.completionSub?.cancel();
      try {
        await entry.player.stop();
        await entry.player.dispose();
      } catch (_) {}
    }

    try {
      await _singlePlayer.stop();
    } catch (_) {}

    for (final p in _multiPlayers) {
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
    _singleStopTimer?.cancel();
    for (final timer in _multiStopTimers.values) {
      timer.cancel();
    }
    _singleCompletionSub?.cancel();
    for (final sub in _multiCompletionSubs.values) {
      sub.cancel();
    }
    for (final sub in _previewSubs) {
      sub.cancel();
    }
    for (final entry in _djActivePlaybacks) {
      entry.timer?.cancel();
      unawaited(entry.completionSub?.cancel());
      unawaited(entry.player.dispose());
    }
    _djActivePlaybacks.clear();
    _djHoldPlayersByPointer.clear();

    unawaited(_singlePlayer.dispose());
    unawaited(_previewPlayer.dispose());
    for (final p in _multiPlayers) {
      unawaited(p.dispose());
    }
    super.dispose();
  }
}
