import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:faseeh_kids/core/constants/audio_manifest.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/services/tts_service.dart';

Future<void> _flushMicrotasks([int count = 5]) async {
  for (int i = 0; i < count; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AudioService.instance.resetForTest();
  });

  tearDown(() async {
    await AudioService.instance.resetForTest();
  });

  test('1. Strict mutual exclusion: voice and sfx never overlap concurrently', () async {
    final completers = <String, Completer<void>>{};
    int playCount = 0;
    int stopCount = 0;

    AudioService.instance.debugOnPlay = (channel, label, volume) {
      playCount++;
      final c = Completer<void>();
      completers[label] = c;
      return c.future;
    };
    AudioService.instance.debugOnStop = (_) => stopCount++;

    // Fire SFX and voice without awaiting (simulating tracing celebration + encourage)
    final f1 = AudioService.instance.playAsset(
      'audio/sfx/celebration.mp3',
      channel: AudioChannel.sfx,
    );
    final f2 = AudioService.instance.playAsset(
      'audio/common/encourage_1.mp3',
      channel: AudioChannel.voice,
    );

    await _flushMicrotasks();

    // Only the first sound must have started; the second is held on the foreground queue!
    expect(playCount, 1);
    expect(completers.containsKey('asset audio/sfx/celebration.mp3'), isTrue);
    expect(completers.containsKey('asset audio/common/encourage_1.mp3'), isFalse);

    // Complete SFX -> after breath gap, voice starts
    completers['asset audio/sfx/celebration.mp3']!.complete();
    await f1;
    await Future<void>.delayed(const Duration(milliseconds: 160));
    await _flushMicrotasks();

    expect(playCount, 2);
    expect(completers.containsKey('asset audio/common/encourage_1.mp3'), isTrue);
    expect(stopCount, greaterThanOrEqualTo(2));

    completers['asset audio/common/encourage_1.mp3']!.complete();
    await f2;
  });

  test('2. playSequenceAndWait aborts immediately when stop() or interrupt hits', () async {
    final completers = <String, Completer<void>>{};
    AudioService.instance.debugOnPlay = (channel, label, volume) {
      final c = Completer<void>();
      completers[label] = c;
      return c.future;
    };

    final sequenceFuture = AudioService.instance.playSequenceAndWait([
      const AudioClipSpec('audio/clip1.mp3', pauseAfter: Duration(milliseconds: 20)),
      const AudioClipSpec('audio/clip2.mp3', pauseAfter: Duration(milliseconds: 20)),
      const AudioClipSpec('audio/clip3.mp3', pauseAfter: Duration(milliseconds: 20)),
    ], interruptCurrent: true);

    await _flushMicrotasks(8);
    expect(completers.containsKey('asset audio/clip1.mp3'), isTrue);

    completers['asset audio/clip1.mp3']!.complete();
    await Future<void>.delayed(const Duration(milliseconds: 160));
    await _flushMicrotasks(8);
    expect(completers.containsKey('asset audio/clip2.mp3'), isTrue);

    // Interrupt mid-sequence before clip2 ends
    await AudioService.instance.stop();
    await sequenceFuture;

    expect(completers.containsKey('asset audio/clip3.mp3'), isFalse);
  });

  test('3. skipIfBusy protects active spoken instruction from tap SFX', () async {
    final completers = <String, Completer<void>>{};
    int totalPlays = 0;

    AudioService.instance.debugOnPlay = (channel, label, volume) {
      totalPlays++;
      final c = Completer<void>();
      completers[label] = c;
      return c.future;
    };

    final fVoice = AudioService.instance.playAsset(
      'audio/voice/narration.mp3',
      channel: AudioChannel.voice,
    );
    await _flushMicrotasks();
    expect(totalPlays, 1);

    // Subtle tap SFX should yield silently while narration is speaking
    await AudioService.instance.playAsset(
      'audio/sfx/tap.mp3',
      channel: AudioChannel.sfx,
      skipIfBusy: true,
    );
    expect(totalPlays, 1);

    // Finish narration
    completers['asset audio/voice/narration.mp3']!.complete();
    await fVoice;
    await _flushMicrotasks();

    // When foreground is idle, tap SFX plays normally
    final fTap = AudioService.instance.playAsset(
      'audio/sfx/tap.mp3',
      channel: AudioChannel.sfx,
      skipIfBusy: true,
    );
    await _flushMicrotasks();
    expect(totalPlays, 2);

    completers['asset audio/sfx/tap.mp3']!.complete();
    await fTap;
  });

  test('4. Anti-spam guard deduplicates identical taps and bounds queue <= 3', () async {
    final completers = <String, Completer<void>>{};
    int starts = 0;

    AudioService.instance.debugOnPlay = (channel, label, volume) {
      starts++;
      final c = Completer<void>();
      completers[label] = c;
      return c.future;
    };

    await AudioService.instance.playAsset('audio/word1.mp3');
    await _flushMicrotasks();
    expect(starts, 1);

    for (int i = 0; i < 6; i++) {
      AudioService.instance.playAsset('audio/word1.mp3');
    }
    for (int i = 0; i < 5; i++) {
      AudioService.instance.playAsset('audio/other_$i.mp3');
    }

    expect(AudioService.instance.queuedForegroundCount <= 3, isTrue);

    completers['asset audio/word1.mp3']!.complete();
    await _flushMicrotasks();
    await AudioService.instance.stop();
  });

  test('5. TtsService routes strictly through unified AudioService queue', () async {
    final completers = <String, Completer<void>>{};
    int starts = 0;

    AudioService.instance.debugOnPlay = (channel, label, volume) {
      starts++;
      final c = Completer<void>();
      completers[label] = c;
      return c.future;
    };

    final fBusy = AudioService.instance.playAsset(
      'audio/common/encourage_1.mp3',
      channel: AudioChannel.voice,
    );
    await _flushMicrotasks();
    expect(starts, 1);

    final fullSample = AudioManifest.availableAssets.firstWhere(
      (p) => p != 'assets/audio/common/encourage_1.mp3',
    );
    final subPath = fullSample.replaceFirst('assets/audio/', '');
    final ttsFuture = TtsService.instance.playBySubpath(subPath);

    await _flushMicrotasks();
    // TTS must wait for the currently active AudioService clip
    expect(starts, 1);

    completers['asset audio/common/encourage_1.mp3']!.complete();
    await fBusy;
    await Future<void>.delayed(const Duration(milliseconds: 160));
    await _flushMicrotasks(8);

    expect(starts, 2);
    expect(completers.containsKey('asset $fullSample'), isTrue);

    completers['asset $fullSample']!.complete();
    await ttsFuture;
  });
}
