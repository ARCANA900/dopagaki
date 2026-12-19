import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';

/// Keeps an Android media-playback foreground service alive while the UI task
/// is moved to the background. Actual sound playback remains owned by the
/// existing MuseumController players.
class BackgroundAudioService {
  BackgroundAudioService._();

  static final BackgroundAudioService instance = BackgroundAudioService._();

  static const MethodChannel _platform =
      MethodChannel('dopagaki/background');

  AudioHandler? _handler;
  bool _initialized = false;
  Future<void>? _initializing;

  Future<void> init() async {
    if (_initialized) return;
    final pending = _initializing;
    if (pending != null) {
      await pending;
      return;
    }

    final initialization = _initialize();
    _initializing = initialization;
    try {
      await initialization;
    } finally {
      if (identical(_initializing, initialization)) {
        _initializing = null;
      }
    }
  }

  Future<void> _initialize() async {
    if (_initialized) return;
    _handler = await AudioService.init(
      builder: () => _DopagakiKeepAliveHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.example.dopagaki.audio',
        androidNotificationChannelName: 'ドパガキミュージアム再生',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
    _initialized = true;
  }

  Future<void> enterBackground() async {
    // 起動時には初期化せず、実際にバックグラウンド移行するときだけ準備する。
    await init();
    if (_handler == null) {
      throw StateError('Background audio service initialization failed.');
    }
    await _handler!.customAction('keepAlive');
    await _platform.invokeMethod<void>('moveTaskToBack');
  }

  Future<void> leaveBackground() async {
    if (!_initialized || _handler == null) return;
    await _handler!.customAction('releaseKeepAlive');
  }
}

class _DopagakiKeepAliveHandler extends BaseAudioHandler {
  bool _keepAlive = false;

  @override
  Future<dynamic> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'keepAlive') {
      _keepAlive = true;
      playbackState.add(playbackState.value.copyWith(
        controls: const [],
        playing: true,
        processingState: AudioProcessingState.ready,
        updatePosition: Duration.zero,
        bufferedPosition: Duration.zero,
        speed: 1.0,
      ));
      mediaItem.add(const MediaItem(
        id: 'dopagaki-background',
        title: 'ドパガキミュージアム',
        artist: 'バックグラウンド再生中',
      ));
      return null;
    }
    if (name == 'releaseKeepAlive') {
      _keepAlive = false;
      playbackState.add(playbackState.value.copyWith(
        playing: false,
        processingState: AudioProcessingState.idle,
        controls: const [],
      ));
      return null;
    }
    return null;
  }

  @override
  Future<void> onTaskRemoved() async {
    // The app intentionally remains available after moving its task to the
    // background. Do not stop the service here.
    if (_keepAlive) return;
    await super.onTaskRemoved();
  }

}
