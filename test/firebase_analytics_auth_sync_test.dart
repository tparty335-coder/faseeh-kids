import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/features/parent_dashboard/widgets/parent_cloud_account_card.dart';
import 'package:faseeh_kids/shared/widgets/legal_info_dialog.dart';

void main() {
  tearDown(() => AnalyticsService.externalSink = null);

  test('AnalyticsService forwards sanitized non-PII events to externalSink', () {
    final received = <(String, Map<String, String>)>[];
    AnalyticsService.externalSink = (name, params) => received.add((name, params));

    AnalyticsService.log(
      AnalyticsEvent.letterCompleted,
      params: {'count': '1234567890123456789012345678901234567890'},
    );

    expect(received, hasLength(1));
    expect(received.first.$1, 'letter_completed');
    expect(received.first.$2['count']!.length, 32);
  });

  test('AndroidManifest strips AD_ID and enforces Families-safe Analytics flags', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(
      manifest,
      contains('com.google.android.gms.permission.AD_ID'),
    );
    expect(
      manifest,
      contains('android.permission.ACCESS_ADSERVICES_ATTRIBUTION'),
    );
    expect(
      manifest,
      contains('android.permission.ACCESS_ADSERVICES_AD_ID'),
    );
    expect(manifest, contains('tools:node="remove"'));
    expect(manifest, contains('google_analytics_adid_collection_enabled'));
    expect(manifest, contains('google_analytics_ssaid_collection_enabled'));
    expect(manifest, contains('google_analytics_default_allow_ad_storage'));
    expect(manifest, contains('google_analytics_default_allow_ad_user_data'));
    expect(
      manifest,
      contains('google_analytics_default_allow_ad_personalization_signals'),
    );
    expect(
      manifest,
      contains('google_analytics_default_allow_analytics_storage'),
    );
  });

  test('firestore.rules enforces least-privilege owner access with default deny', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('match /parent_backups/{uid}'));
    expect(rules, contains('request.auth != null && request.auth.uid == uid'));
    expect(rules, contains('allow read, write: if false;'));
  });

  test('LegalInfoDialog and web privacy policy disclose all active SDKs', () {
    for (final text in [
      LegalInfoDialog.privacyText,
      File('web/privacy_policy.html').readAsStringSync(),
    ]) {
      expect(text, contains('Firebase Crashlytics'));
      expect(text, contains('Firebase Analytics'));
      expect(text, contains('AD_ID'));
      expect(text, contains('Firebase Auth'));
      expect(text, contains('Cloud Firestore'));
      expect(text, contains('RevenueCat'));
    }
  });

  for (final locale in ParentLocale.values) {
    testWidgets(
      'ParentCloudAccountCard renders offline safely in ${locale.code} at 320x568',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              parentStringsProvider.overrideWithValue(ParentStrings(locale)),
            ],
            child: MaterialApp(
              locale: Locale(locale.code),
              supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: ParentCloudAccountCard(),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(ParentCloudAccountCard), findsOneWidget);
      },
    );
  }
}
