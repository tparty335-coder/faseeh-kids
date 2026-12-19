// ====================================================
// core/providers/purchase_provider.dart
// Riverpod providers for RevenueCat state
// ====================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:faseeh_kids/features/parent_dashboard/logic/parent_provider.dart';
import 'package:faseeh_kids/services/revenue_cat_service.dart';

// ─── Notifier that holds premium status ───
class PurchaseNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return RevenueCatService.instance.refreshPremiumStatus();
  }

  Future<PurchaseOutcome> purchaseWithOutcome(Package package) async {
    state = const AsyncLoading();
    final outcome = await RevenueCatService.instance.purchaseWithOutcome(package);
    state = AsyncData(RevenueCatService.instance.isPremium);
    return outcome;
  }

  Future<bool> purchase(Package package) async {
    final outcome = await purchaseWithOutcome(package);
    return outcome == PurchaseOutcome.success;
  }

  Future<RestoreOutcome> restoreWithOutcome() async {
    state = const AsyncLoading();
    final outcome = await RevenueCatService.instance.restorePurchasesWithOutcome();
    state = AsyncData(RevenueCatService.instance.isPremium);
    return outcome;
  }

  Future<bool> restore() async {
    final outcome = await restoreWithOutcome();
    return outcome == RestoreOutcome.restored;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final isPremium = await RevenueCatService.instance.refreshPremiumStatus();
    state = AsyncData(isPremium);
  }
}

// ─── Main premium status provider ───
final purchaseProvider = AsyncNotifierProvider<PurchaseNotifier, bool>(
  PurchaseNotifier.new,
);

// ─── Convenience: sync bool (defaults to false if loading) ───
final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(purchaseProvider).valueOrNull ?? false;
});

// ─── Per-letter access provider ───
final letterAccessProvider = Provider.family<bool, int>((ref, letterIndex) {
  final unlockAllForReview = ref.watch(
    parentSettingsProvider.select((s) => s.unlockAllLettersForReview),
  );
  if (unlockAllForReview) {
    return true;
  }
  final isPremium = ref.watch(isPremiumProvider);
  return RevenueCatService.instance.isLetterAccessible(letterIndex) || isPremium;
});

// ─── Offerings provider ───
final offeringsProvider = FutureProvider<Offerings?>((ref) async {
  return RevenueCatService.instance.getOfferings();
});
