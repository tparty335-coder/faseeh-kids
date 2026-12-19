import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/parent_dashboard/logic/parent_provider.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_gate_screen.dart';
import 'package:faseeh_kids/features/paywall/logic/paywall_helpers.dart';
import 'package:faseeh_kids/shared/widgets/daily_limit_gate.dart';
import 'package:faseeh_kids/shared/widgets/legal_info_dialog.dart';

Package _makePackage({
  required String id,
  required PackageType type,
  required double price,
  String currency = 'USD',
  SubscriptionOption? defaultOption,
  List<SubscriptionOption>? subscriptionOptions,
  IntroductoryPrice? intro,
}) {
  return Package(
    id,
    type,
    StoreProduct(
      id,
      'desc',
      'title',
      price,
      '\$$price',
      currency,
      defaultOption: defaultOption,
      subscriptionOptions: subscriptionOptions,
      introductoryPrice: intro,
    ),
    const PresentedOfferingContext('default', null, null),
  );
}

SubscriptionOption _makeFreeTrialOption(Period period) {
  final freePhase = PricingPhase(
    period,
    RecurrenceMode.finiteRecurring,
    1,
    const Price('0', 0, 'USD'),
    OfferPaymentMode.freeTrial,
  );
  return SubscriptionOption(
    'opt_trial',
    'prod_id',
    'prod_id',
    [freePhase],
    const [],
    false,
    period,
    false,
    null,
    freePhase,
    null,
    null,
    null,
  );
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('faseeh_phase0_test_');
    Hive.init(tempDir.path);
    await Hive.openBox(AppConstants.parentSettingsBox);
  });

  tearDownAll(() async {
    if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
      await Hive.box(AppConstants.parentSettingsBox).flush();
    }
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    await Hive.box(AppConstants.parentSettingsBox).clear();
  });

  group('ParentGateScreen & LegalInfoDialog', () {
    testWidgets('ParentGateScreen has no stressful countdown timer', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: ParentGateScreen()),
        ),
      );
      await tester.pump();

      expect(find.textContaining('الوقت المتبقي'), findsNothing);
      expect(find.textContaining('لا يوجد عدّاد زمني'), findsOneWidget);

      // Waiting 15 seconds must NOT trigger failure or lockout
      await tester.pump(const Duration(seconds: 15));
      expect(find.text('تم قفل الشاشة مؤقتاً'), findsNothing);
    });

    testWidgets('LegalInfoDialog discloses RevenueCat in privacy policy', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => LegalInfoDialog.show(context, isPrivacy: true),
                child: const Text('OPEN_PRIVACY'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_PRIVACY'));
      await tester.pumpAndSettle();

      expect(find.textContaining('RevenueCat'), findsOneWidget);
      expect(find.textContaining('Firebase Crashlytics'), findsOneWidget);
    });
  });

  group('PaywallHelpers', () {
    test('selectDefaultPackageIndex picks annual regardless of ordering', () {
      final pkgs = [
        _makePackage(id: 'm', type: PackageType.monthly, price: 0.99),
        _makePackage(id: 'l', type: PackageType.lifetime, price: 9.99),
        _makePackage(id: 'y', type: PackageType.annual, price: 4.99),
      ];
      expect(PaywallHelpers.selectDefaultPackageIndex(pkgs), 2);
      expect(PaywallHelpers.selectDefaultPackageIndex([]), 0);
      expect(
        PaywallHelpers.selectDefaultPackageIndex([pkgs[0], pkgs[1]]),
        0,
      );
    });

    test('describeFreeTrial reads Google Play freePhase and StoreKit intro', () {
      final monthly = _makePackage(
        id: 'm',
        type: PackageType.monthly,
        price: 0.99,
        defaultOption: _makeFreeTrialOption(const Period(PeriodUnit.day, 7, 'P7D')),
      );
      expect(PaywallHelpers.describeFreeTrial(monthly.storeProduct), 'تجربة مجانية 7 أيام');

      final yearly = _makePackage(
        id: 'y',
        type: PackageType.annual,
        price: 4.99,
        subscriptionOptions: [
          _makeFreeTrialOption(const Period(PeriodUnit.week, 2, 'P2W')),
        ],
      );
      expect(PaywallHelpers.describeFreeTrial(yearly.storeProduct), 'تجربة مجانية 14 يوماً');

      final ios = _makePackage(
        id: 'y_ios',
        type: PackageType.annual,
        price: 4.99,
        intro: const IntroductoryPrice(0.0, '\$0.00', 'P1M', 1, PeriodUnit.month, 1),
      );
      expect(PaywallHelpers.describeFreeTrial(ios.storeProduct), 'تجربة مجانية لمدة شهر');

      final paidOnly = _makePackage(
        id: 'l',
        type: PackageType.lifetime,
        price: 9.99,
      );
      expect(PaywallHelpers.describeFreeTrial(paidOnly.storeProduct), isNull);
    });

    test('computeAnnualSavingsPercent computes accurate local discount', () {
      final pkgs = [
        _makePackage(id: 'm', type: PackageType.monthly, price: 0.99),
        _makePackage(id: 'y', type: PackageType.annual, price: 4.99),
      ];
      expect(PaywallHelpers.computeAnnualSavingsPercent(pkgs, pkgs[1]), 58);

      final mismatched = [
        _makePackage(id: 'm', type: PackageType.monthly, price: 0.99, currency: 'USD'),
        _makePackage(id: 'y', type: PackageType.annual, price: 21.99, currency: 'SAR'),
      ];
      expect(
        PaywallHelpers.computeAnnualSavingsPercent(mismatched, mismatched[1]),
        isNull,
      );
    });
  });

  group('DailyUsageNotifier & DailyLimitGate', () {
    test('persists usage, supports bonus minutes, and resets at midnight', () {
      var fakeNow = DateTime(2026, 12, 18, 10, 0);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(dailyUsageProvider.notifier);
      notifier.nowProvider = () => fakeNow;

      notifier.tick(deltaSeconds: 600);
      expect(container.read(dailyUsageProvider).usedSeconds, 600);
      expect(container.read(dailyUsageProvider).isLimitReached(10), isTrue);

      notifier.grantBonusMinutes(15);
      expect(container.read(dailyUsageProvider).bonusMinutes, 15);
      expect(container.read(dailyUsageProvider).isLimitReached(10), isFalse);

      // Verify persisted to Hive
      final box = Hive.box(AppConstants.parentSettingsBox);
      expect(box.get('daily_usage_seconds'), 600);
      expect(box.get('daily_bonus_minutes'), 15);

      // Advance clock to next calendar day -> resets cleanly
      fakeNow = DateTime(2026, 12, 19, 8, 0);
      notifier.tick(deltaSeconds: 5);
      final nextDay = container.read(dailyUsageProvider);
      expect(nextDay.usedSeconds, 5);
      expect(nextDay.bonusMinutes, 0);
      expect(nextDay.isLimitReached(10), isFalse);
    });

    testWidgets('DailyLimitGate blocks child route when expired and exempts parent routes', (tester) async {
      // Close Hive box via runAsync so FakeAsync widget frames do not deadlock on disk writes.
      await tester.runAsync(() => Hive.box(AppConstants.parentSettingsBox).close());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(parentSettingsProvider.notifier).updateSettings(
            const ParentSettings(dailyTimeLimit: 10),
          );
      container.read(dailyUsageProvider.notifier).tick(deltaSeconds: 600);

      var audioStopCount = 0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: DailyLimitGate(
              currentPathOverride: () => '/home',
              onLimitReached: () => audioStopCount++,
              child: const Scaffold(body: Text('CHILD_HOME')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('انتهى وقت التعلم اليوم'), findsOneWidget);
      expect(find.text('دخول ولي الأمر'), findsOneWidget);
      expect(audioStopCount, 1);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: DailyLimitGate(
              currentPathOverride: () => '/parent-dashboard',
              onLimitReached: () => audioStopCount++,
              child: const Scaffold(body: Text('PARENT_DASH')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('انتهى وقت التعلم اليوم'), findsNothing);
      expect(find.text('PARENT_DASH'), findsOneWidget);
    });
  });
}
