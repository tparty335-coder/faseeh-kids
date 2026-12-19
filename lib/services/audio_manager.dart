import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faseeh_kids/core/services/asset_pack_service.dart';
import 'package:faseeh_kids/services/audio_registry.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/services/tts_service.dart';
import 'package:faseeh_kids/core/utils/age_group.dart';

/// Riverpod provider for AudioManager (replaces Singleton access pattern)
/// Usage: ref.read(audioManagerProvider).playLetterAudio(...)
final audioManagerProvider = Provider<AudioManager>((ref) {
  final manager = AudioManager._();
  ref.onDispose(() => manager.dispose());
  return manager;
});

/// Audio Manager — Unified facade for all audio playback
/// Strategy: Try pre-recorded asset first, fall back to TTS
class AudioManager {
  AudioManager._();

  // Keep legacy singleton for gradual migration (screens not yet on ref)
  static final AudioManager _instance = AudioManager._();
  static AudioManager get instance => _instance;

  final AudioService _audioService = AudioService.instance;
  final TtsService _ttsService = TtsService.instance;
  bool _soundEnabled = true;

  /// Cache of known-existing asset paths (prevents repeated rootBundle.load)
  final Set<String> _existingAssets = {};
  /// Cache of known-missing asset paths
  final Set<String> _missingAssets = {};

  /// Initialize with age group
  Future<void> init({AgeGroup ageGroup = AgeGroup.preschool3to5}) async {
    await _ttsService.init(ageGroup: ageGroup);
  }

  /// Enable or disable all sound
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    if (!enabled) {
      stop();
    }
  }

  /// Play audio by registry key on a specific channel.
  /// Queues strictly on the shared foreground coordinator unless [interruptCurrent] is true.
  /// Falls back to TTS if asset is not found.
  Future<void> playByKey(
    String key, {
    String? fallbackText,
    AudioChannel channel = AudioChannel.voice,
    bool interruptCurrent = false,
    bool skipIfBusy = false,
    bool waitForCompletion = false,
  }) async {
    if (!_soundEnabled) return;

    final assetPath = AudioRegistry.getPath(key);
    if (assetPath != null) {
      // Try pre-recorded audio first (with cache)
      final exists = await _assetExists(assetPath);
      if (exists) {
        // Strip 'assets/' prefix for audioplayers AssetSource
        final relativePath = assetPath.replaceFirst('assets/', '');
        if (waitForCompletion) {
          await _audioService.playAssetAndWait(
            relativePath,
            channel: channel,
            interruptCurrent: interruptCurrent,
            skipIfBusy: skipIfBusy,
          );
        } else {
          await _audioService.playAsset(
            relativePath,
            channel: channel,
            interruptCurrent: interruptCurrent,
            skipIfBusy: skipIfBusy,
          );
        }
        return;
      }
    }

    // Fall back to TTS (only for voice channel)
    if (channel == AudioChannel.voice && fallbackText != null && fallbackText.isNotEmpty) {
      debugPrint('AudioManager: Asset not found for "$key", using TTS');
      await _ttsService.speak(fallbackText, interruptCurrent: interruptCurrent);
    } else {
      debugPrint('AudioManager: No audio available for key "$key"');
    }
  }

  /// Play a letter's audio variant (Voice Channel)
  /// [letterKey] e.g., 'alif', 'baa'
  /// [variant] e.g., 'name', 'sound', 'fatha', 'kasra', 'damma', 'word'
  Future<void> playLetterAudio(
    String letterKey,
    String variant, {
    bool interruptCurrent = false,
    bool waitForCompletion = false,
  }) async {
    final key = '${letterKey}_$variant';

    // Determine fallback text based on variant
    String? fallback;
    switch (variant) {
      case 'name':
        fallback = AudioRegistry.letterNamesArabic[letterKey];
        break;
      case 'word':
        fallback = AudioRegistry.exampleWords[letterKey];
        break;
      case 'sound':
      case 'fatha':
        final char = AudioRegistry.letterCharsArabic[letterKey];
        if (char != null) fallback = '$char\u064E'; // Add fatha
        break;
      case 'kasra':
        final char = AudioRegistry.letterCharsArabic[letterKey];
        if (char != null) fallback = '$char\u0650'; // Add kasra
        break;
      case 'damma':
        final char = AudioRegistry.letterCharsArabic[letterKey];
        if (char != null) fallback = '$char\u064F'; // Add damma
        break;
      default:
        fallback = AudioRegistry.letterNamesArabic[letterKey];
    }

    await playByKey(
      key,
      fallbackText: fallback,
      channel: AudioChannel.voice,
      interruptCurrent: interruptCurrent,
      waitForCompletion: waitForCompletion,
    );
  }

  /// Play feedback audio through the unified foreground coordinator so it NEVER clashes
  /// with letter pronunciation, prompts, or word narration.
  Future<void> playFeedback(
    String feedbackKey, {
    bool interruptCurrent = false,
    bool skipIfBusy = false,
    bool waitForCompletion = false,
  }) async {
    final key = 'feedback_$feedbackKey';
    final fallbacks = {
      'excellent': 'أحسنت!',
      'great': 'ممتاز!',
      'wonderful': 'رائع!',
      'try_again': 'لنجرب مرة أخرى!',
      'close': 'قريب جداً!',
      'champion': 'بطل!',
      'wow': 'يا سلام!',
      'correct': 'صحيح!',
      'congrats': 'أحسنت!',
      'continue': 'هيا نكمل!',
      'smart': 'أنت ذكي!',
    };
    await playByKey(
      key,
      fallbackText: fallbacks[feedbackKey],
      channel: AudioChannel.sfx,
      interruptCurrent: interruptCurrent,
      skipIfBusy: skipIfBusy,
      waitForCompletion: waitForCompletion,
    );
  }

  /// Play SFX (SFX Channel, serialized on the shared foreground bus)
  Future<void> playSfx(
    String sfxKey, {
    bool interruptCurrent = false,
    bool skipIfBusy = false,
  }) async {
    if (!_soundEnabled) return;
    final key = 'sfx_$sfxKey';
    final assetPath = AudioRegistry.getPath(key);
    if (assetPath != null) {
      final relativePath = assetPath.replaceFirst('assets/', '');
      await _audioService.playAsset(
        relativePath,
        channel: AudioChannel.sfx,
        interruptCurrent: interruptCurrent,
        skipIfBusy: skipIfBusy,
      );
    }
  }

  /// Play Background Music (BGM Channel)
  Future<void> playBgm(String bgmKey) async {
    if (!_soundEnabled) return;
    final assetPath = AudioRegistry.getPath(bgmKey);
    if (assetPath != null) {
      final relativePath = assetPath.replaceFirst('assets/', '');
      await _audioService.playAsset(relativePath, channel: AudioChannel.bgm, volume: 0.3);
    }
  }

  /// Speak arbitrary Arabic text via TTS (Voice Channel)
  Future<void> speakText(String text) async {
    if (!_soundEnabled) return;
    await _ttsService.speak(text);
  }

  /// Stop all audio across all channels
  Future<void> stop({AudioChannel? channel}) async {
    await _audioService.stop(channel: channel);
    if (channel == null || channel == AudioChannel.voice) {
      await _ttsService.stop();
    }
  }

  /// Update age group (affects TTS speech rate)
  Future<void> setAgeGroup(AgeGroup ageGroup) async {
    await _ttsService.setAgeGroup(ageGroup);
  }

  /// Check if an asset file exists — CACHED to prevent memory leak
  Future<bool> _assetExists(String assetPath) async {
    if (_existingAssets.contains(assetPath)) return true;
    if (_missingAssets.contains(assetPath)) return false;

    if (AssetPackService.resolveDeliveredFileSync(assetPath) != null) {
      _existingAssets.add(assetPath);
      return true;
    }

    try {
      await rootBundle.load(assetPath);
      _existingAssets.add(assetPath);
      return true;
    } catch (_) {
      _missingAssets.add(assetPath);
      return false;
    }
  }

  /// Dispose all audio resources without killing the global AudioService singleton.
  Future<void> dispose() async {
    _existingAssets.clear();
    _missingAssets.clear();
    await _audioService.stop();
    await _ttsService.dispose();
  }
}

