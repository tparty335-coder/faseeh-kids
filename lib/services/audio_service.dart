import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:faseeh_kids/core/audio_clip_durations.dart';
import 'package:faseeh_kids/core/services/asset_pack_service.dart';

/// Audio Channels for isolated playback pools
enum AudioChannel {
  voice, // Letter sounds, narration, TTS
  sfx,   // Effects, feedback, stars, confetti
  bgm,   // Background music
}

/// Descriptor for a single audio clip inside a strictly serialized sequence.
class AudioClipSpec {
  final String assetPath;
  final AudioChannel channel;
  final double volume;
  final int? maxWaitMs;
  final Duration pauseAfter;

  const AudioClipSpec(
    this.assetPath, {
    this.channel = AudioChannel.voice,
    this.volume = 1.0,
    this.maxWaitMs,
    this.pauseAfter = const Duration(milliseconds: 140),
  });
}

/// Optional test hook returning a Future that completes when the simulated
/// native clip finishes (returns null/completes immediately if skipped/error).
@visibleForTesting
typedef AudioPlayTestHandler = Future<void>? Function(
  AudioChannel channel,
  String label,
  double volume,
);

/// Audio Service — handles serialized non-overlapping foreground playback.
/// Strictly serializes BOTH `AudioChannel.voice` and `AudioChannel.sfx` on one
/// single foreground coordinator bus so two exercises/feedback/narration sounds
/// NEVER overlap or cut each other off mid-clip.
class AudioService {
  AudioService._();

  static final AudioService _instance = AudioService._();
  static AudioService get instance => _instance;

  final Map<AudioChannel, AudioPlayer> _players = {};
  Future<void> _foregroundQueue = Future<void>.value();
  Future<void> _bgmQueue = Future<void>.value();

  bool _isDisposed = false;

  /// Monotonically bumped on `stop()` (foreground) or `interruptCurrent: true`
  /// so cancelled/stale queued sequences drain immediately without playing.
  int _foregroundSessionId = 0;
  int _bgmSessionId = 0;

  /// Count of pending unstarted foreground clips in [_foregroundQueue].
  int _queuedForegroundCount = 0;
  String? _lastQueuedForegroundKey;

  /// Active foreground playback state + completion synchronization.
  bool _isForegroundPlaying = false;
  AudioChannel? _activeForegroundChannel;
  Completer<void>? _activeForegroundDone;
  Timer? _activeForegroundTimer;
  Timer? _breathTimer;
  Completer<void>? _breathCompleter;
  StreamSubscription<void>? _activeCompleteSub;
  StreamSubscription<PlayerState>? _activeStateSub;

  @visibleForTesting
  AudioPlayTestHandler? debugOnPlay;

  @visibleForTesting
  void Function(AudioChannel? channel)? debugOnStop;

  bool get isForegroundBusy =>
      _isForegroundPlaying || _queuedForegroundCount > 0;

  AudioChannel? get activeForegroundChannel => _activeForegroundChannel;

  @visibleForTesting
  int get queuedForegroundCount => _queuedForegroundCount;

  int get currentForegroundSessionId => _foregroundSessionId;

  AudioPlayer? _getOrCreatePlayer(AudioChannel channel) {
    if (_isDisposed) return null;
    final existing = _players[channel];
    if (existing != null) return existing;
    final player = AudioPlayer();
    if (channel == AudioChannel.bgm) {
      player.setReleaseMode(ReleaseMode.loop);
    }
    _players[channel] = player;
    return player;
  }

  /// Reset foreground playback state and release any active waiter immediately.
  Future<void> _stopForegroundNative() async {
    debugOnStop?.call(null);
    _cancelBreathWait();
    _releaseActiveWaiter();
    _isForegroundPlaying = false;
    _activeForegroundChannel = null;
    if (debugOnPlay != null) return;
    for (final ch in const [AudioChannel.voice, AudioChannel.sfx]) {
      try {
        await _players[ch]?.stop();
      } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }
    }
  }

  void _cancelBreathWait() {
    _breathTimer?.cancel();
    _breathTimer = null;
    if (_breathCompleter != null && !_breathCompleter!.isCompleted) {
      _breathCompleter!.complete();
    }
    _breathCompleter = null;
  }

  void _releaseActiveWaiter() {
    _activeForegroundTimer?.cancel();
    _activeForegroundTimer = null;
    _activeCompleteSub?.cancel();
    _activeCompleteSub = null;
    _activeStateSub?.cancel();
    _activeStateSub = null;
    final c = _activeForegroundDone;
    if (c != null && !c.isCompleted) {
      c.complete();
    }
    _activeForegroundDone = null;
    _isForegroundPlaying = false;
    _activeForegroundChannel = null;
  }

  Future<void> _interruptForegroundSession() async {
    _foregroundSessionId++;
    _queuedForegroundCount = 0;
    _lastQueuedForegroundKey = null;
    _cancelBreathWait();
    _releaseActiveWaiter();
  }

  /// Wait for [duration] while cancelling immediately if foreground [sessionId] changes.
  Future<void> _waitSessionSafe(Duration duration, int sessionId) async {
    if (duration <= Duration.zero || _isDisposed || sessionId != _foregroundSessionId) {
      return;
    }
    _cancelBreathWait();
    final c = Completer<void>();
    _breathCompleter = c;
    _breathTimer = Timer(duration, () {
      _breathTimer = null;
      if (!c.isCompleted) c.complete();
    });
    await c.future;
  }

  Future<void> _enqueueForeground(Future<void> Function() task) {
    final next = _foregroundQueue.catchError((_) {}).then((_) => task());
    _foregroundQueue = next.catchError((_) {});
    return next;
  }

  Future<void> _enqueueBgm(Future<void> Function() task) {
    final next = _bgmQueue.catchError((_) {}).then((_) => task());
    _bgmQueue = next.catchError((_) {});
    return next;
  }

  Future<void> _playBgmSource(
    Source source, {
    required double volume,
    required String label,
  }) async {
    if (_isDisposed) return;
    final session = ++_bgmSessionId;
    await _enqueueBgm(() async {
      if (_isDisposed || session != _bgmSessionId) return;
      try {
        final handler = debugOnPlay;
        if (handler != null) {
          handler(AudioChannel.bgm, label, volume);
          return;
        }
        final player = _getOrCreatePlayer(AudioChannel.bgm);
        if (player == null) return;
        await player.stop();
        if (_isDisposed || session != _bgmSessionId) return;
        await player.setVolume(volume.clamp(0.0, 1.0));
        if (_isDisposed || session != _bgmSessionId) return;
        await player.setSource(source);
        if (_isDisposed || session != _bgmSessionId) return;
        await player.resume();
      } catch (e) {
        debugPrint('AudioService [bgm]: Error playing $label: $e');
      }
    });
  }

  Future<Completer<void>?> _scheduleForegroundSource(
    AudioChannel channel,
    Source source, {
    required String dedupKey,
    required double volume,
    required String label,
    required int? maxWaitMs,
    required bool interruptCurrent,
    required bool skipIfBusy,
    required Duration breathGap,
  }) async {
    if (_isDisposed) return null;

    if (skipIfBusy && isForegroundBusy) {
      return null;
    }

    if (interruptCurrent) {
      await _interruptForegroundSession();
    } else {
      // Anti-spam guard: avoid queueing endless backlogs or back-to-back duplicates
      if (_queuedForegroundCount >= 3) {
        return null;
      }
      if (_lastQueuedForegroundKey == dedupKey && isForegroundBusy) {
        return null;
      }
    }

    final int sessionId = _foregroundSessionId;
    _queuedForegroundCount++;
    _lastQueuedForegroundKey = dedupKey;

    Completer<void>? myClipDone;

    await _enqueueForeground(() async {
      if (_queuedForegroundCount > 0) _queuedForegroundCount--;

      if (_isDisposed || sessionId != _foregroundSessionId) {
        return;
      }

      // Wait strictly for any active foreground sound to complete before starting the next!
      final priorDone = _activeForegroundDone;
      if (priorDone != null && !priorDone.isCompleted) {
        await priorDone.future;
        if (_isDisposed || sessionId != _foregroundSessionId) {
          return;
        }
        await _waitSessionSafe(breathGap, sessionId);
        if (_isDisposed || sessionId != _foregroundSessionId) {
          return;
        }
      }

      await _stopForegroundNative();
      if (_isDisposed || sessionId != _foregroundSessionId) {
        return;
      }

      final clipDone = Completer<void>();
      myClipDone = clipDone;
      _activeForegroundDone = clipDone;
      _activeForegroundChannel = channel;
      _isForegroundPlaying = true;

      final catalogMs = kAudioClipDurationsMs[dedupKey];
      final safetyTimeoutMs =
          maxWaitMs ?? (catalogMs != null ? catalogMs + 2500 : 8000);

      try {
        final handler = debugOnPlay;
        if (handler != null) {
          final simulated = handler(channel, label, volume);
          if (simulated == null) {
            myClipDone = null;
            _releaseActiveWaiter();
            return;
          }
          _activeForegroundTimer =
              Timer(Duration(milliseconds: safetyTimeoutMs), _releaseActiveWaiter);
          unawaited(
            simulated.then((_) {
              if (_activeForegroundDone == clipDone) {
                _releaseActiveWaiter();
              }
            }).catchError((_) {
              if (_activeForegroundDone == clipDone) {
                _releaseActiveWaiter();
              }
            }),
          );
          return;
        }

        final player = _getOrCreatePlayer(channel);
        if (player == null) {
          myClipDone = null;
          _releaseActiveWaiter();
          return;
        }

        await player.setVolume(volume.clamp(0.0, 1.0));
        if (_isDisposed || sessionId != _foregroundSessionId) {
          myClipDone = null;
          _releaseActiveWaiter();
          return;
        }

        await player.setSource(source);
        if (_isDisposed || sessionId != _foregroundSessionId) {
          myClipDone = null;
          _releaseActiveWaiter();
          return;
        }

        _activeCompleteSub = player.onPlayerComplete.listen((_) {
          if (_activeForegroundDone == clipDone) {
            _releaseActiveWaiter();
          }
        });
        _activeStateSub = player.onPlayerStateChanged.listen((state) {
          if ((state == PlayerState.completed || state == PlayerState.stopped) &&
              _activeForegroundDone == clipDone) {
            _releaseActiveWaiter();
          }
        });
        _activeForegroundTimer =
            Timer(Duration(milliseconds: safetyTimeoutMs), () {
          if (_activeForegroundDone == clipDone) {
            _releaseActiveWaiter();
          }
        });

        await player.resume();
        if (_isDisposed || sessionId != _foregroundSessionId) {
          myClipDone = null;
          _releaseActiveWaiter();
          return;
        }
      } catch (e) {
        debugPrint('AudioService [$channel]: Error playing $label: $e');
        myClipDone = null;
        if (_activeForegroundDone == clipDone) {
          _releaseActiveWaiter();
        }
      }
    });

    if (_queuedForegroundCount == 0 && !_isForegroundPlaying) {
      _lastQueuedForegroundKey = null;
    }

    return myClipDone;
  }

  Source _resolveAudioSource(String assetPath, String cleanPath) {
    final delivered = AssetPackService.resolveDeliveredFileSync(assetPath);
    if (delivered != null) {
      return DeviceFileSource(delivered.path);
    }
    return AssetSource(cleanPath);
  }

  /// Play an audio asset from the assets folder on a specific channel.
  /// - Foreground channels (`voice` & `sfx`) share ONE serialized bus so they NEVER overlap.
  /// - By default (`interruptCurrent: false`), queues cleanly behind any active clip until
  ///   real completion instead of cutting off an exercise sound mid-sentence.
  /// - Pass `interruptCurrent: true` (or use [playExclusive]) when the user explicitly
  ///   switches context/card/screen and wants immediate replacement.
  /// - Pass `skipIfBusy: true` for subtle UI clicks (`tap.mp3`) that must yield to narration.
  Future<void> playAsset(
    String assetPath, {
    AudioChannel channel = AudioChannel.voice,
    double volume = 1.0,
    bool interruptCurrent = false,
    bool skipIfBusy = false,
    int? maxWaitMs,
    Duration breathGap = const Duration(milliseconds: 120),
  }) async {
    final cleanPath = assetPath.startsWith('assets/')
        ? assetPath.substring(7)
        : assetPath;
    final source = _resolveAudioSource(assetPath, cleanPath);
    if (channel == AudioChannel.bgm) {
      return _playBgmSource(
        source,
        volume: volume,
        label: 'asset $assetPath',
      );
    }
    await _scheduleForegroundSource(
      channel,
      source,
      dedupKey: cleanPath,
      volume: volume,
      label: 'asset $assetPath',
      maxWaitMs: maxWaitMs,
      interruptCurrent: interruptCurrent,
      skipIfBusy: skipIfBusy,
      breathGap: breathGap,
    );
  }

  /// Play a foreground clip immediately after cleanly stopping any previous clip/sequence.
  Future<void> playExclusive(
    String assetPath, {
    AudioChannel channel = AudioChannel.voice,
    double volume = 1.0,
    int? maxWaitMs,
  }) =>
      playAsset(
        assetPath,
        channel: channel,
        volume: volume,
        interruptCurrent: true,
        maxWaitMs: maxWaitMs,
      );

  /// Returns the duration of an audio asset if known in catalog, or default fallback.
  Duration getAssetDuration(String assetPath) {
    final clean = assetPath.startsWith('assets/')
        ? assetPath.substring(7)
        : assetPath;
    final ms = kAudioClipDurationsMs[clean];
    if (ms != null) {
      return Duration(milliseconds: ms);
    }
    return const Duration(milliseconds: 2500);
  }

  /// Play an audio asset and wait strictly until its real playback finishes (or is stopped).
  /// Never cuts short early via wrong hardcoded guesses; adapts timeout dynamically from [kAudioClipDurationsMs].
  Future<void> playAssetAndWait(
    String assetPath, {
    AudioChannel channel = AudioChannel.voice,
    double volume = 1.0,
    Duration? explicitDuration,
    Duration pauseAfter = const Duration(milliseconds: 140),
    bool interruptCurrent = false,
    bool skipIfBusy = false,
    int? maxWaitMs,
  }) async {
    if (_isDisposed || assetPath.isEmpty) return;
    if (channel == AudioChannel.bgm) {
      await playAsset(assetPath, channel: channel, volume: volume);
      return;
    }

    final cleanPath = assetPath.startsWith('assets/')
        ? assetPath.substring(7)
        : assetPath;
    final effectiveMaxWait = maxWaitMs ??
        (explicitDuration != null ? explicitDuration.inMilliseconds + 1500 : null);

    final int sessionBeforeSchedule =
        interruptCurrent ? _foregroundSessionId + 1 : _foregroundSessionId;

    final clipDone = await _scheduleForegroundSource(
      channel,
      _resolveAudioSource(assetPath, cleanPath),
      dedupKey: cleanPath,
      volume: volume,
      label: 'asset $assetPath',
      maxWaitMs: effectiveMaxWait,
      interruptCurrent: interruptCurrent,
      skipIfBusy: skipIfBusy,
      breathGap: const Duration(milliseconds: 120),
    );

    if (clipDone != null && !clipDone.isCompleted) {
      await clipDone.future;
    }

    if (_isDisposed || sessionBeforeSchedule != _foregroundSessionId) return;
    if (clipDone != null && pauseAfter > Duration.zero) {
      await _waitSessionSafe(pauseAfter, sessionBeforeSchedule);
    }
  }

  /// Interrupts any active clip/sequence and plays [assetPath] cleanly until real completion.
  Future<void> playExclusiveAndWait(
    String assetPath, {
    AudioChannel channel = AudioChannel.voice,
    double volume = 1.0,
    Duration pauseAfter = const Duration(milliseconds: 140),
    int? maxWaitMs,
  }) =>
      playAssetAndWait(
        assetPath,
        channel: channel,
        volume: volume,
        pauseAfter: pauseAfter,
        interruptCurrent: true,
        maxWaitMs: maxWaitMs,
      );

  /// Plays an ordered list of [clips] back-to-back with ZERO overlap and ZERO early cutoffs.
  /// Stops immediately if `stop()` or a newer `interruptCurrent: true` cancels the session.
  Future<void> playSequenceAndWait(
    List<AudioClipSpec> clips, {
    bool interruptCurrent = true,
  }) async {
    if (_isDisposed || clips.isEmpty) return;
    if (interruptCurrent) {
      await _interruptForegroundSession();
    }
    final int sessionId = _foregroundSessionId;
    if (interruptCurrent) {
      await _enqueueForeground(() async {
        if (_isDisposed || sessionId != _foregroundSessionId) return;
        await _stopForegroundNative();
      });
    }
    for (int i = 0; i < clips.length; i++) {
      if (_isDisposed || sessionId != _foregroundSessionId) return;
      final c = clips[i];
      if (c.assetPath.isEmpty) continue;
      await playAssetAndWait(
        c.assetPath,
        channel: c.channel,
        volume: c.volume,
        pauseAfter: i == clips.length - 1 ? Duration.zero : c.pauseAfter,
        interruptCurrent: false,
        maxWaitMs: c.maxWaitMs,
      );
      if (_isDisposed || sessionId != _foregroundSessionId) return;
    }
  }

  /// Play an audio file from a full file path
  Future<void> playFile(
    String filePath, {
    AudioChannel channel = AudioChannel.voice,
    double volume = 1.0,
    bool interruptCurrent = false,
  }) async {
    if (channel == AudioChannel.bgm) {
      return _playBgmSource(
        DeviceFileSource(filePath),
        volume: volume,
        label: 'file $filePath',
      );
    }
    await _scheduleForegroundSource(
      channel,
      DeviceFileSource(filePath),
      dedupKey: filePath,
      volume: volume,
      label: 'file $filePath',
      maxWaitMs: null,
      interruptCurrent: interruptCurrent,
      skipIfBusy: false,
      breathGap: const Duration(milliseconds: 120),
    );
  }

  /// Play from a URL
  Future<void> playUrl(
    String url, {
    AudioChannel channel = AudioChannel.voice,
    double volume = 1.0,
    bool interruptCurrent = false,
  }) async {
    if (channel == AudioChannel.bgm) {
      return _playBgmSource(
        UrlSource(url),
        volume: volume,
        label: 'URL $url',
      );
    }
    await _scheduleForegroundSource(
      channel,
      UrlSource(url),
      dedupKey: url,
      volume: volume,
      label: 'URL $url',
      maxWaitMs: null,
      interruptCurrent: interruptCurrent,
      skipIfBusy: false,
      breathGap: const Duration(milliseconds: 120),
    );
  }

  /// Stop playback on a specific channel, or all channels if channel is null.
  /// Stopping either foreground channel (`voice` or `sfx`) stops the foreground queue cleanly.
  Future<void> stop({AudioChannel? channel}) async {
    if (_isDisposed) return;
    try {
      debugOnStop?.call(channel);
      if (channel == null || channel == AudioChannel.bgm) {
        if (channel == null) {
          await _interruptForegroundSession();
          ++_bgmSessionId;
          await Future.wait([
            _enqueueForeground(_stopForegroundNative),
            _enqueueBgm(() async {
              try {
                await _players[AudioChannel.bgm]?.stop();
              } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }
            }),
          ]);
        } else {
          ++_bgmSessionId;
          await _enqueueBgm(() async {
            try {
              await _players[AudioChannel.bgm]?.stop();
            } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }
          });
        }
      } else {
        // Stopping any foreground channel (`voice` or `sfx`) halts the foreground coordinator cleanly.
        await _interruptForegroundSession();
        await _enqueueForeground(_stopForegroundNative);
      }
    } catch (e) {
      debugPrint('AudioService: Error stopping: $e');
    }
  }

  /// Set playback volume for a channel (or all channels)
  Future<void> setVolume(double volume, {AudioChannel? channel}) async {
    if (_isDisposed) return;
    final clamped = volume.clamp(0.0, 1.0);
    if (channel != null) {
      await _getOrCreatePlayer(channel)?.setVolume(clamped);
    } else {
      for (final p in _players.values) {
        await p.setVolume(clamped);
      }
    }
  }

  /// Set playback speed/rate for a channel
  Future<void> setPlaybackRate(
    double rate, {
    AudioChannel channel = AudioChannel.voice,
  }) async {
    if (_isDisposed) return;
    await _getOrCreatePlayer(channel)?.setPlaybackRate(rate);
  }

  /// Get current player state for a channel
  PlayerState getChannelState(AudioChannel channel) {
    return _players[channel]?.state ?? PlayerState.stopped;
  }

  /// Stream of player state changes for a channel
  Stream<PlayerState>? onPlayerStateChanged(AudioChannel channel) {
    return _getOrCreatePlayer(channel)?.onPlayerStateChanged;
  }

  /// Stream that fires when playback completes for a channel
  Stream<void>? onPlayerComplete(AudioChannel channel) {
    // نحوّل الـ stream إلى Stream<void> حقيقي: audioplayers يُصدر AudioEvent وقت
    // التشغيل، وهذا يكسر onTimeout: () {} (TypeError) عند انتهاء المهلة.
    return _getOrCreatePlayer(channel)?.onPlayerComplete.map<void>((_) {});
  }

  /// Reset coordinator state between unit tests without permanently disabling the singleton.
  @visibleForTesting
  Future<void> resetForTest() async {
    debugOnPlay = null;
    debugOnStop = null;
    _isDisposed = false;
    _foregroundSessionId++;
    _bgmSessionId++;
    _queuedForegroundCount = 0;
    _lastQueuedForegroundKey = null;
    _cancelBreathWait();
    _releaseActiveWaiter();
    _foregroundQueue = Future<void>.value();
    _bgmQueue = Future<void>.value();
  }

  /// Dispose all players
  void dispose() {
    _isDisposed = true;
    ++_foregroundSessionId;
    ++_bgmSessionId;
    _cancelBreathWait();
    _releaseActiveWaiter();
    for (final player in _players.values) {
      player.dispose();
    }
    _players.clear();
  }
}
