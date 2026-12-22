import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/services/pronunciation_coach_service.dart';
import 'package:faseeh_kids/core/services/pronunciation_consent_service.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/lessons/widgets/pronunciation_coach_sheet.dart';
import 'package:faseeh_kids/features/parent_dashboard/widgets/parent_pronunciation_card.dart';

class _FakeRecorder implements PronunciationRecorder {
  bool granted = true;
  bool cancelled = false;
  RecordedAudioClip nextClip = RecordedAudioClip(
    bytes: Uint8List.fromList(List.filled(1200, 3)),
    mimeType: 'audio/mp4',
    durationMs: 1200,
  );

  @override
  Future<void> cancelAndCleanup() async {
    cancelled = true;
  }

  @override
  Future<double> getAmplitude() async => 0.4;

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> startRecording() async {}

  @override
  Future<RecordedAudioClip> stopRecording() async => nextClip;
}

class _FakeBackend implements PronunciationBackend {
  PronunciationAssessment? reply;
  Object? error;

  @override
  Future<PronunciationAssessment> assess({
    required String targetText,
    required PronunciationTargetKind targetKind,
    required RecordedAudioClip clip,
    required int ageGroup,
  }) async {
    if (error != null) throw error!;
    return reply ??
        const PronunciationAssessment(
          status: PronunciationStatus.success,
          score: 92,
          stars: 3,
          isMatch: true,
          feedbackAr: 'مُمْتَازٌ يَا بَطَلُ!',
        );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('faseeh_pronounce_');
    Hive.init(hiveDir.path);
    await Hive.openBox(AppConstants.parentSettingsBox);
  });

  setUp(() async {
    await Hive.box(AppConstants.parentSettingsBox).clear();
  });

  tearDownAll(() async {
    try {
      await Hive.close().timeout(const Duration(milliseconds: 500));
    } catch (_) {}
    try {
      if (hiveDir.existsSync()) hiveDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('PronunciationCoachService safety & scoring', () {
    test('blocks recording when parent consent is false', () async {
      final rec = _FakeRecorder();
      final service = PronunciationCoachService(recorder: rec, backend: _FakeBackend());
      expect(
        await service.prepareAndStart(consentGranted: false),
        PronunciationStatus.consentRequired,
      );
      final stopped = await service.stopAndAssess(
        consentGranted: false,
        targetText: 'بَ',
        targetKind: PronunciationTargetKind.letter,
        ageGroup: 5,
      );
      expect(stopped.status, PronunciationStatus.consentRequired);
      expect(rec.cancelled, isTrue);
    });

    test('returns permissionDenied cleanly when mic permission refused', () async {
      final rec = _FakeRecorder()..granted = false;
      final service = PronunciationCoachService(recorder: rec, backend: _FakeBackend());
      expect(
        await service.prepareAndStart(consentGranted: true),
        PronunciationStatus.permissionDenied,
      );
    });

    test('returns tooQuiet on very short or silent clip without hitting backend', () async {
      final rec = _FakeRecorder()
        ..nextClip = RecordedAudioClip(
          bytes: Uint8List(50),
          mimeType: 'audio/mp4',
          durationMs: 120,
        );
      final backend = _FakeBackend()..error = StateError('should-not-be-called');
      final service = PronunciationCoachService(recorder: rec, backend: backend);
      final res = await service.stopAndAssess(
        consentGranted: true,
        targetText: 'ضَ',
        targetKind: PronunciationTargetKind.vowel,
        ageGroup: 6,
      );
      expect(res.status, PronunciationStatus.tooQuiet);
    });

    test('maps unimplemented Cloud Function honestly to serviceUnavailable', () async {
      final rec = _FakeRecorder();
      final backend = _FakeBackend()
        ..error = FirebaseFunctionsException(
          code: 'unimplemented',
          message: 'not deployed',
        );
      final service = PronunciationCoachService(recorder: rec, backend: backend);
      final res = await service.stopAndAssess(
        consentGranted: true,
        targetText: 'حَ',
        targetKind: PronunciationTargetKind.letter,
        ageGroup: 7,
      );
      expect(res.status, PronunciationStatus.serviceUnavailable);
    });

    test('clamps assessment map bounds safely', () {
      final parsed = PronunciationAssessment.fromMap({
        'score': 150,
        'isMatch': true,
        'feedbackAr': 'رَائِعٌ!',
        'tipAr': '',
      });
      expect(parsed.status, PronunciationStatus.success);
      expect(parsed.score, 100);
      expect(parsed.stars, 3);
      expect(parsed.feedbackAr, 'رَائِعٌ!');
    });
  });

  group('Pronunciation UI & consent gate', () {
    test('consent defaults to false and persists to Hive', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(pronunciationConsentProvider), isFalse);
      await container.read(pronunciationConsentProvider.notifier).setConsent(true);
      expect(container.read(pronunciationConsentProvider), isTrue);
      expect(
        Hive.box(AppConstants.parentSettingsBox)
            .get(PronunciationConsentNotifier.storageKey),
        isTrue,
      );
    });

    testWidgets('ParentPronunciationCard toggles consent state', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pronunciationConsentProvider.overrideWith(_InMemoryConsentNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: ParentPronunciationCard(s: ParentStrings(ParentLocale.ar)),
            ),
          ),
        ),
      );

      final toggle = find.byType(Switch);
      expect(toggle, findsOneWidget);
      expect(tester.widget<Switch>(toggle).value, isFalse);
      await tester.tap(toggle);
      await tester.pump();
      expect(tester.widget<Switch>(toggle).value, isTrue);
    });

    testWidgets('PronunciationCoachSheet gates mic behind Parent Dashboard until consented',
        (tester) async {
      var referencePlayed = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pronunciationConsentProvider.overrideWith(_InMemoryConsentNotifier.new),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: PronunciationCoachSheet(
                displayTarget: 'ض',
                targetText: 'ضَ',
                accentColor: const Color(0xFF00695C),
                onPlayHumanReference: () => referencePlayed++,
              ),
            ),
          ),
        ),
      );

      expect(find.text('فَتْحُ لَوْحَةِ الْآبَاءِ'), findsOneWidget);
      expect(find.text('قُلْهَا أَنْتَ الْآنَ'), findsNothing);

      await tester.tap(find.text('اِسْمَعِ النُّطْقَ الصَّحِيحَ'));
      await tester.pump();
      expect(referencePlayed, 1);
    });
  });
}

class _InMemoryConsentNotifier extends PronunciationConsentNotifier {
  @override
  bool build() => false;

  @override
  Future<void> setConsent(bool granted) async {
    state = granted;
  }
}
