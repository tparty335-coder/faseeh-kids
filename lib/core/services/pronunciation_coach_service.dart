import 'dart:convert';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';

enum PronunciationTargetKind {
  letter('letter'),
  vowel('vowel'),
  word('word');

  final String wireValue;
  const PronunciationTargetKind(this.wireValue);
}

enum PronunciationStatus {
  success,
  consentRequired,
  permissionDenied,
  tooQuiet,
  offline,
  serviceUnavailable,
  rateLimited,
  error,
}

class PronunciationAssessment {
  final PronunciationStatus status;
  final int score;
  final int stars;
  final bool isMatch;
  final String feedbackAr;
  final String tipAr;

  const PronunciationAssessment({
    required this.status,
    this.score = 0,
    this.stars = 0,
    this.isMatch = false,
    this.feedbackAr = '',
    this.tipAr = '',
  });

  bool get isOk => status == PronunciationStatus.success;

  factory PronunciationAssessment.fromMap(Map<Object?, Object?> raw) {
    final rawScore = raw['score'];
    final score = rawScore is num ? rawScore.round().clamp(0, 100) : 0;
    final rawStars = raw['stars'];
    final stars = rawStars is num
        ? rawStars.round().clamp(0, 3)
        : (score >= 85 ? 3 : score >= 60 ? 2 : score >= 35 ? 1 : 0);
    final isMatch = raw['isMatch'] is bool ? raw['isMatch'] as bool : score >= 65;
    final feedback = raw['feedbackAr']?.toString().trim() ?? '';
    final tip = raw['tipAr']?.toString().trim() ?? '';

    return PronunciationAssessment(
      status: PronunciationStatus.success,
      score: score,
      stars: stars,
      isMatch: isMatch,
      feedbackAr: feedback.isNotEmpty
          ? feedback
          : (isMatch
              ? 'مُمْتَازٌ يَا بَطَلُ! نُطْقُكَ وَاضِحٌ وَجَمِيلٌ.'
              : 'مُحَاوَلَةٌ رَائِعَةٌ! اِسْتَمِعْ مَرَّةً أُخْرَى ثُمَّ حَاوِلْ.'),
      tipAr: tip,
    );
  }
}

class RecordedAudioClip {
  final Uint8List bytes;
  final String mimeType;
  final int durationMs;

  const RecordedAudioClip({
    required this.bytes,
    required this.mimeType,
    required this.durationMs,
  });
}

abstract class PronunciationRecorder {
  Future<bool> hasPermission();
  Future<bool> requestPermission();
  Future<void> startRecording();
  Future<double> getAmplitude();
  Future<RecordedAudioClip> stopRecording();
  Future<void> cancelAndCleanup();
}

class MethodChannelPronunciationRecorder implements PronunciationRecorder {
  static const MethodChannel _channel =
      MethodChannel('com.faseeh.kids/pronunciation_recorder');

  const MethodChannelPronunciationRecorder();

  @override
  Future<bool> hasPermission() async {
    try {
      return (await _channel.invokeMethod<bool>('hasPermission')) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      return (await _channel.invokeMethod<bool>('requestPermission')) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> startRecording() async {
    await _channel.invokeMethod<bool>('startRecording');
  }

  @override
  Future<double> getAmplitude() async {
    try {
      final amp = await _channel.invokeMethod<num>('getAmplitude');
      return (amp?.toDouble() ?? 0.0).clamp(0.0, 1.0);
    } catch (_) {
      return 0.0;
    }
  }

  @override
  Future<RecordedAudioClip> stopRecording() async {
    final map = await _channel.invokeMapMethod<String, Object?>('stopRecording');
    final bytes = map?['bytes'];
    final mime = map?['mimeType']?.toString() ?? 'audio/mp4';
    final dur = (map?['durationMs'] as num?)?.toInt() ?? 0;
    return RecordedAudioClip(
      bytes: bytes is Uint8List ? bytes : Uint8List(0),
      mimeType: mime,
      durationMs: dur,
    );
  }

  @override
  Future<void> cancelAndCleanup() async {
    try {
      await _channel.invokeMethod<void>('cancelAndCleanup');
    } catch (_) {
      // Best-effort cleanup of volatile temp recording.
    }
  }
}

abstract class PronunciationBackend {
  Future<PronunciationAssessment> assess({
    required String targetText,
    required PronunciationTargetKind targetKind,
    required RecordedAudioClip clip,
    required int ageGroup,
  });
}

class CloudFunctionsPronunciationBackend implements PronunciationBackend {
  static const String region = 'europe-west1';
  static const String functionName = 'assessArabicPronunciation';

  const CloudFunctionsPronunciationBackend();

  @override
  Future<PronunciationAssessment> assess({
    required String targetText,
    required PronunciationTargetKind targetKind,
    required RecordedAudioClip clip,
    required int ageGroup,
  }) async {
    final callable = FirebaseFunctions.instanceFor(region: region).httpsCallable(
      functionName,
      options: HttpsCallableOptions(timeout: const Duration(seconds: 20)),
    );
    final response = await callable.call<Object?>({
      'targetText': targetText,
      'targetKind': targetKind.wireValue,
      'audioBase64': base64Encode(clip.bytes),
      'mimeType': clip.mimeType,
      'ageGroup': ageGroup.clamp(3, 10),
    });
    final data = response.data;
    if (data is Map) {
      return PronunciationAssessment.fromMap(data);
    }
    return const PronunciationAssessment(status: PronunciationStatus.error);
  }
}

/// Orchestrates consent-gated, ephemeral Arabic pronunciation scoring.
/// Never invents fake scores when offline or when cloud scoring is unavailable.
class PronunciationCoachService {
  static const int minAudioBytes = 400;
  static const int maxAudioBytes = 262144; // 256 KiB cap

  final PronunciationRecorder recorder;
  final PronunciationBackend backend;

  const PronunciationCoachService({
    this.recorder = const MethodChannelPronunciationRecorder(),
    this.backend = const CloudFunctionsPronunciationBackend(),
  });

  Future<PronunciationStatus?> prepareAndStart({
    required bool consentGranted,
  }) async {
    if (!consentGranted) return PronunciationStatus.consentRequired;
    var ok = await recorder.hasPermission();
    if (!ok) {
      ok = await recorder.requestPermission();
    }
    if (!ok) return PronunciationStatus.permissionDenied;
    try {
      await recorder.startRecording();
      return null;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'pronunciation_start');
      await recorder.cancelAndCleanup();
      return PronunciationStatus.error;
    }
  }

  Future<PronunciationAssessment> stopAndAssess({
    required bool consentGranted,
    required String targetText,
    required PronunciationTargetKind targetKind,
    required int ageGroup,
  }) async {
    if (!consentGranted) {
      await recorder.cancelAndCleanup();
      return const PronunciationAssessment(
        status: PronunciationStatus.consentRequired,
      );
    }

    RecordedAudioClip clip;
    try {
      clip = await recorder.stopRecording();
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'pronunciation_stop');
      await recorder.cancelAndCleanup();
      return const PronunciationAssessment(status: PronunciationStatus.error);
    }

    if (clip.bytes.length < minAudioBytes || clip.durationMs < 250) {
      return const PronunciationAssessment(
        status: PronunciationStatus.tooQuiet,
        feedbackAr: 'لَمْ أَسْمَعْكَ جَيِّداً، اقْتَرِبْ قَلِيلاً وَقُلْهَا بِصَوْتٍ وَاضِحٍ.',
      );
    }
    if (clip.bytes.length > maxAudioBytes) {
      return const PronunciationAssessment(
        status: PronunciationStatus.error,
        feedbackAr: 'التَّسْجِيلُ طَوِيلٌ قَلِيلاً، حَاوِلْ نُطْقَ الْحَرْفِ بِسُرْعَةٍ وَلُطْفٍ.',
      );
    }

    try {
      return await backend.assess(
        targetText: targetText,
        targetKind: targetKind,
        clip: clip,
        ageGroup: ageGroup,
      );
    } on FirebaseFunctionsException catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'pronunciation_fn_${e.code}');
      switch (e.code) {
        case 'resource-exhausted':
          return const PronunciationAssessment(
            status: PronunciationStatus.rateLimited,
          );
        case 'unimplemented':
        case 'not-found':
        case 'failed-precondition':
        case 'permission-denied':
        case 'unauthenticated':
          return const PronunciationAssessment(
            status: PronunciationStatus.serviceUnavailable,
          );
        case 'unavailable':
        case 'deadline-exceeded':
          return const PronunciationAssessment(
            status: PronunciationStatus.offline,
          );
        default:
          return const PronunciationAssessment(
            status: PronunciationStatus.error,
          );
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'pronunciation_assess');
      return const PronunciationAssessment(
        status: PronunciationStatus.offline,
      );
    }
  }
}
