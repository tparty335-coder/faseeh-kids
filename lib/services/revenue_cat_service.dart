// ====================================================
// services/revenue_cat_service.dart
// RevenueCat Integration — Faseeh Kids Monetization
// ====================================================
//
// نموذج الاشتراك:
//   FREE:    أول 5 حروف (أ ب ت ث ج) — قيمة حقيقية مجانية
//   PREMIUM: 28 حرفاً كاملاً + وضع الوالدين + أنشطة متقدمة
//
// الأسعار المقترحة:
//   faseeh_monthly  → $0.99/شهر (تجربة مجانية 7 أيام)
//   faseeh_yearly   → $4.99/سنة (وفر 58% + تجربة مجانية 14 يوماً)
//   faseeh_lifetime → $9.99 مرة واحدة
// ====================================================

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';

enum PurchaseOutcome {
  success,
  cancelled,
  networkError,
  storeError,
}

enum RestoreOutcome {
  restored,
  noActiveSubscription,
  error,
}

class RevenueCatService {
  static final RevenueCatService _instance = RevenueCatService._internal();
  factory RevenueCatService() => _instance;
  RevenueCatService._internal();

  static RevenueCatService get instance => _instance;

  // ─── API Keys (replace with real keys from RevenueCat Dashboard) ───
  static const String _googleApiKey = 'goog_MTENPXXWalTwcwQEYjHjYLYwXpg';
  static const String _appleApiKey = String.fromEnvironment(
    'REVENUECAT_IOS_KEY',
    defaultValue: 'appl_YOUR_REVENUECAT_KEY_HERE',
  ); // iOS: inject via --dart-define=REVENUECAT_IOS_KEY=appl_xxxx in CI/CD

  // ─── Entitlement identifier (defined in RevenueCat dashboard) ───
  static const String premiumEntitlement = 'faseeh_premium';

  // ─── Product identifiers ───
  static const String monthlyId  = 'faseeh_monthly';
  static const String yearlyId   = 'faseeh_yearly';
  static const String lifetimeId = 'faseeh_lifetime';

  // ─── Free tier: first 5 letters always free; all 28 open during growth phase ───
  static const int freeLetterCount = 5;
  static const bool allLettersFreeDuringGrowth = true;

  bool _isInitialized = false;
  bool _isPremium = false;
  CustomerInfo? _customerInfo;

  bool get isPremium => _isPremium;
  CustomerInfo? get customerInfo => _customerInfo;

  // ─── Initialize RevenueCat ───
  Future<void> init({String? userId}) async {
    if (_isInitialized) return;
    try {
      await Purchases.setLogLevel(LogLevel.warn);

      final config = PurchasesConfiguration(
        Platform.isAndroid ? _googleApiKey : _appleApiKey,
      )..appUserID = userId;

      await Purchases.configure(config);
      _isInitialized = true;

      // Immediately check premium status
      await refreshPremiumStatus();

      debugPrint('RevenueCatService: ✅ Initialized. isPremium=$_isPremium');
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'revenuecat_init');
    }
  }

  // ─── Refresh premium entitlement status ───
  Future<bool> refreshPremiumStatus() async {
    try {
      _customerInfo = await Purchases.getCustomerInfo();
      _isPremium = _customerInfo!
          .entitlements
          .active
          .containsKey(premiumEntitlement);
      return _isPremium;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'revenuecat_refresh');
      return _isPremium;
    }
  }

  // ─── Fetch available offerings ───
  Future<Offerings?> getOfferings() async {
    try {
      return await Purchases.getOfferings();
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'revenuecat_offerings');
      rethrow;
    }
  }

  // ─── Purchase a package with structured outcome ───
  Future<PurchaseOutcome> purchaseWithOutcome(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _customerInfo = result.customerInfo;
      _isPremium = _customerInfo!.entitlements.active.containsKey(premiumEntitlement);
      return _isPremium ? PurchaseOutcome.success : PurchaseOutcome.storeError;
    } on PlatformException catch (e, stack) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      AppErrorReporter.reportNonFatal(
        e,
        stack,
        reason: 'revenuecat_purchase_$errorCode',
      );
      if (errorCode == PurchasesErrorCode.networkError ||
          errorCode == PurchasesErrorCode.offlineConnectionError) {
        return PurchaseOutcome.networkError;
      }
      return PurchaseOutcome.storeError;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'revenuecat_purchase_unknown');
      return PurchaseOutcome.storeError;
    }
  }

  // ─── Purchase a package ───
  Future<bool> purchase(Package package) async {
    final outcome = await purchaseWithOutcome(package);
    return outcome == PurchaseOutcome.success;
  }

  // ─── Restore purchases with structured outcome ───
  Future<RestoreOutcome> restorePurchasesWithOutcome() async {
    try {
      final info = await Purchases.restorePurchases();
      _customerInfo = info;
      _isPremium = info.entitlements.active.containsKey(premiumEntitlement);
      return _isPremium
          ? RestoreOutcome.restored
          : RestoreOutcome.noActiveSubscription;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'revenuecat_restore');
      return RestoreOutcome.error;
    }
  }

  // ─── Restore purchases ───
  Future<bool> restorePurchases() async {
    final outcome = await restorePurchasesWithOutcome();
    return outcome == RestoreOutcome.restored;
  }

  // ─── Check if a specific letter index is accessible ───
  /// Letters 0-4 (first 5) are permanently free; during the growth phase all 28
  /// letters remain open free to match Terms of Use and product policy.
  bool isLetterAccessible(int letterIndex) {
    if (allLettersFreeDuringGrowth) return true;
    if (letterIndex < freeLetterCount) return true;
    return _isPremium;
  }

  // ─── Identify user (call after login) ───
  Future<void> identifyUser(String userId) async {
    try {
      await Purchases.logIn(userId);
      await refreshPremiumStatus();
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'revenuecat_identify');
    }
  }

  // ─── Logout (call on profile switch) ───
  Future<void> logout() async {
    try {
      await Purchases.logOut();
      _isPremium = false;
      _customerInfo = null;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'revenuecat_logout');
    }
  }
}
