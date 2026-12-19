import 'package:purchases_flutter/purchases_flutter.dart';

/// Pure helpers for Paywall pricing, free-trial discovery, and savings math.
class PaywallHelpers {
  PaywallHelpers._();

  /// Picks the annual package index if present; otherwise defaults to 0.
  static int selectDefaultPackageIndex(List<Package> packages) {
    if (packages.isEmpty) return 0;
    final annualIdx =
        packages.indexWhere((p) => p.packageType == PackageType.annual);
    return annualIdx >= 0 ? annualIdx : 0;
  }

  /// Extracts a human-readable Arabic free-trial description from Google Play
  /// [SubscriptionOption.freePhase] or StoreKit [IntroductoryPrice].
  static String? describeFreeTrial(StoreProduct product) {
    final Period? defaultFreePeriod = product.defaultOption?.freePhase?.billingPeriod;
    if (defaultFreePeriod != null && defaultFreePeriod.value > 0) {
      return _formatFreeTrial(defaultFreePeriod.unit, defaultFreePeriod.value);
    }

    final options = product.subscriptionOptions;
    if (options != null) {
      for (final opt in options) {
        final period = opt.freePhase?.billingPeriod;
        if (period != null && period.value > 0) {
          return _formatFreeTrial(period.unit, period.value);
        }
      }
    }

    final intro = product.introductoryPrice;
    if (intro != null && intro.price == 0 && intro.periodNumberOfUnits > 0) {
      final totalUnits =
          intro.cycles > 0 ? intro.periodNumberOfUnits * intro.cycles : intro.periodNumberOfUnits;
      return _formatFreeTrial(intro.periodUnit, totalUnits);
    }

    return null;
  }

  static String _formatFreeTrial(PeriodUnit unit, int value) {
    switch (unit) {
      case PeriodUnit.day:
        if (value == 1) return 'تجربة مجانية ليوم واحد';
        if (value == 2) return 'تجربة مجانية يومين';
        if (value >= 3 && value <= 10) return 'تجربة مجانية $value أيام';
        return 'تجربة مجانية $value يوماً';
      case PeriodUnit.week:
        if (value == 1) return 'تجربة مجانية 7 أيام';
        if (value == 2) return 'تجربة مجانية 14 يوماً';
        return 'تجربة مجانية $value أسابيع';
      case PeriodUnit.month:
        if (value == 1) return 'تجربة مجانية لمدة شهر';
        if (value == 2) return 'تجربة مجانية لمدة شهرين';
        return 'تجربة مجانية $value أشهر';
      case PeriodUnit.year:
        if (value == 1) return 'تجربة مجانية لمدة سنة';
        return 'تجربة مجانية $value سنوات';
      case PeriodUnit.unknown:
        return 'تجربة مجانية متاحة';
    }
  }

  /// Dynamically computes percentage savings for an annual plan against monthly * 12.
  /// Returns null when monthly plan is unavailable or currencies differ.
  static int? computeAnnualSavingsPercent(
    List<Package> packages,
    Package target,
  ) {
    if (target.packageType != PackageType.annual) return null;
    Package? monthly;
    for (final p in packages) {
      if (p.packageType == PackageType.monthly) {
        monthly = p;
        break;
      }
    }
    if (monthly == null) return null;
    if (monthly.storeProduct.currencyCode != target.storeProduct.currencyCode) {
      return null;
    }
    final monthlyYearTotal = monthly.storeProduct.price * 12.0;
    final annualPrice = target.storeProduct.price;
    if (monthlyYearTotal <= 0 || annualPrice >= monthlyYearTotal) return null;
    final pct = ((1.0 - (annualPrice / monthlyYearTotal)) * 100.0).round();
    return pct > 0 ? pct : null;
  }

  static String packageTitle(PackageType type) {
    switch (type) {
      case PackageType.monthly:
        return 'شهري';
      case PackageType.annual:
        return 'سنوي';
      case PackageType.lifetime:
        return 'مدى الحياة';
      default:
        return 'مميز';
    }
  }

  static String packageSubtitle(
    PackageType type, {
    int? annualSavingsPercent,
  }) {
    switch (type) {
      case PackageType.monthly:
        return 'وصول لكل الحروف شهرياً';
      case PackageType.annual:
        if (annualSavingsPercent != null && annualSavingsPercent > 0) {
          return 'وفّر $annualSavingsPercent% مقارنةً بالشهري';
        }
        return 'وصول لكل الحروف لمدة عام كامل';
      case PackageType.lifetime:
        return 'ادفع مرة واحدة للأبد';
      default:
        return '';
    }
  }
}
