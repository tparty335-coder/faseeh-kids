// ====================================================
// features/paywall/screens/paywall_screen.dart
// شاشة الاشتراك المميز — Premium Paywall
// تصميم: Desert Oasis + Glassmorphism + عربي RTL
// ====================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:faseeh_kids/core/providers/purchase_provider.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/features/paywall/logic/paywall_helpers.dart';
import 'package:faseeh_kids/services/revenue_cat_service.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/shared/widgets/legal_info_dialog.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String? _selectedPackageId;
  bool _isPurchasing = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService.log(AnalyticsEvent.paywallViewed);
  }

  Package? _resolveSelectedPackage(List<Package> packages) {
    if (packages.isEmpty) return null;
    if (_selectedPackageId != null) {
      for (final pkg in packages) {
        if (pkg.identifier == _selectedPackageId) return pkg;
      }
    }
    final defaultIdx = PaywallHelpers.selectDefaultPackageIndex(packages);
    return packages[defaultIdx];
  }

  @override
  Widget build(BuildContext context) {
    final offeringsAsync = ref.watch(offeringsProvider);
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(AppRouter.homeMap);
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
        backgroundColor: const Color(0xFF0D1B2A),
        body: Stack(
          children: [
            // ─── Background gradient ───
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF1A1040),
                    Color(0xFF0D2137),
                    Color(0xFF0A1628),
                  ],
                ),
              ),
            ),

            // ─── Stars background ───
            ..._buildStars(size),

            // ─── Main content ───
            SafeArea(
              child: Column(
                children: [
                  const FaseehTopNavBar(
                    titleAr: 'فَصِيحُ الصِّغَارِ الْمُمَيَّزُ',
                    accentColor: Color(0xFF1A1040),
                    backgroundColor: Colors.transparent,
                    onColoredBackground: true,
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          // ─── Hero: Falcon mascot ───
                          _buildHeroSection(),
                          const SizedBox(height: 24),

                          // ─── Title ───
                          _buildTitle(),
                          const SizedBox(height: 20),

                          // ─── Features list ───
                          _buildFeaturesList(),
                          const SizedBox(height: 28),

                          // ─── Pricing packages ───
                          offeringsAsync.when(
                            data: (offerings) => _buildPricingSection(offerings),
                            loading: () => _buildPricingPlaceholder(),
                            error: (_, __) => _buildOfferingsUnavailable(),
                          ),
                          const SizedBox(height: 20),

                          // ─── CTA Button ───
                          offeringsAsync.when(
                            data: (offerings) => _buildCtaButton(offerings),
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 12),

                          // ─── Restore + Legal ───
                          _buildFooter(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    ),
  );
}

  // ─── Stars decoration ───
  List<Widget> _buildStars(Size size) {
    return List.generate(20, (i) {
      return Positioned(
        top: (i * 37.7) % size.height,
        left: (i * 53.3) % size.width,
        child: Container(
          width: i % 3 == 0 ? 3 : 2,
          height: i % 3 == 0 ? 3 : 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.3 + (i % 4) * 0.1),
          ),
        ).animate(onPlay: (c) => c.repeat()).fadeIn(
          duration: Duration(milliseconds: 1200 + i * 150),
        ).then().fadeOut(duration: Duration(milliseconds: 1200 + i * 150)),
      );
    });
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        const SizedBox(height: 8),
        // Golden crown icon over letter
        Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '★',
                  style: TextStyle(fontFamily: 'NotoNaskhArabic', 
                    fontSize: 48,
                    color: Colors.white,
                  ),
                ),
              ),
            ).animate().scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
              duration: 600.ms,
              curve: Curves.easeOutBack,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          'فصيح الصغار المميز',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'NotoNaskhArabic', 
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.2,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
        const SizedBox(height: 8),
        Text(
          'افتح كامل رحلة الحروف العربية الـ 28',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'NotoNaskhArabic', 
            fontSize: 16,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ).animate().fadeIn(delay: 350.ms),
      ],
    );
  }

  Widget _buildFeaturesList() {
    final features = [
      ('🔤', '28 حرفاً عربياً كاملاً بأصوات بشرية نقية'),
      ('🎵', 'أصوات مستخلصة من أسطوانة تعليمية أصيلة'),
      ('📝', 'تعلّم الحركات والمدود والكلمات والجمل'),
      ('🎮', 'ألعاب تعليمية تفاعلية لكل حرف'),
      ('📊', 'لوحة تقدم الوالدين وتقارير مفصّلة'),
      ('⭐', 'مكافآت وشارات تشجيعية للطفل'),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: features.asMap().entries.map((entry) {
          final idx = entry.key;
          final (emoji, text) = entry.value;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(fontFamily: 'NotoNaskhArabic', 
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 20),
              ],
            ).animate().fadeIn(delay: Duration(milliseconds: 400 + idx * 80))
              .slideX(begin: 0.2, end: 0),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPricingPlaceholder() {
    return Column(
      children: List.generate(3, (i) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 72,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white.withValues(alpha: 0.06),
        ),
      )),
    );
  }

  Widget _buildPricingSection(Offerings? offerings) {
    final packages = offerings?.current?.availablePackages ?? [];

    if (packages.isEmpty) {
      return _buildOfferingsUnavailable();
    }

    final selectedPkg = _resolveSelectedPackage(packages);

    return Column(
      children: packages.asMap().entries.map((entry) {
        final idx = entry.key;
        final pkg = entry.value;
        final isSelected = selectedPkg?.identifier == pkg.identifier;
        final isBestValue = pkg.packageType == PackageType.annual;
        final trialLabel = PaywallHelpers.describeFreeTrial(pkg.storeProduct);
        final savingsPct =
            PaywallHelpers.computeAnnualSavingsPercent(packages, pkg);

        return Semantics(
          button: true,
          selected: isSelected,
          excludeSemantics: true,
          label: '${PaywallHelpers.packageTitle(pkg.packageType)} ${pkg.storeProduct.priceString}${trialLabel != null ? " - $trialLabel" : ""}',
          child: GestureDetector(
            onTap: () => setState(() => _selectedPackageId = pkg.identifier),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isSelected
                  ? const Color(0xFFFFD700).withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.06),
              border: Border.all(
                color: isSelected ? const Color(0xFFFFD700) : Colors.white24,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? const Color(0xFFFFD700) : Colors.white54,
                      width: 2,
                    ),
                    color: isSelected ? const Color(0xFFFFD700) : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: Colors.black)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            PaywallHelpers.packageTitle(pkg.packageType),
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          if (isBestValue)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'الأفضل قيمةً',
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          if (trialLabel != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF50).withValues(alpha: 0.22),
                                border: Border.all(color: const Color(0xFF66BB6A)),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                trialLabel,
                                style: const TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFA5D6A7),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        PaywallHelpers.packageSubtitle(
                          pkg.packageType,
                          annualSavingsPercent: savingsPct,
                        ),
                        style: const TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  pkg.storeProduct.priceString,
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: isSelected ? const Color(0xFFFFD700) : Colors.white,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 500 + idx * 100)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOfferingsUnavailable() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, color: Colors.orangeAccent, size: 36),
          const SizedBox(height: 10),
          const Text(
            'تعذر تحميل الباقات والأسعار من المتجر حالياً.\nتحقق من اتصال الإنترنت ثم أعد المحاولة.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => ref.invalidate(offeringsProvider),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFFD700),
              side: const BorderSide(color: Color(0xFFFFD700)),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text(
              'إعادة المحاولة',
              style: TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCtaButton(Offerings? offerings) {
    final packages = offerings?.current?.availablePackages ?? [];
    final selectedPkg = _resolveSelectedPackage(packages);
    if (selectedPkg == null) {
      return const SizedBox.shrink();
    }
    final trialLabel = PaywallHelpers.describeFreeTrial(selectedPkg.storeProduct);

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: _isPurchasing
            ? null
            : () async {
                setState(() => _isPurchasing = true);
                final outcome = await ref
                    .read(purchaseProvider.notifier)
                    .purchaseWithOutcome(selectedPkg);
                if (!mounted) return;
                setState(() => _isPurchasing = false);

                if (outcome == PurchaseOutcome.success) {
                  AnalyticsService.log(
                    trialLabel != null
                        ? AnalyticsEvent.trialStarted
                        : AnalyticsEvent.purchaseCompleted,
                    params: {'type': selectedPkg.packageType.name},
                  );
                  if (context.canPop()) {
                    context.pop(true);
                  } else {
                    context.go(AppRouter.homeMap);
                  }
                } else if (outcome == PurchaseOutcome.networkError) {
                  _showMessage(
                    'تعذر إتمام الشراء بسبب الاتصال بالإنترنت. يرجى المحاولة مجدداً.',
                    Colors.redAccent,
                  );
                } else if (outcome == PurchaseOutcome.storeError) {
                  _showMessage(
                    'لم تكتمل عملية الشراء من المتجر. لم يتم خصم أي مبلغ.',
                    Colors.orange,
                  );
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          foregroundColor: Colors.black,
          elevation: 8,
          shadowColor: const Color(0xFFFFD700).withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isPurchasing
            ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(Colors.black),
                strokeWidth: 2,
              )
            : Text(
                trialLabel != null
                    ? 'ابدأ الـ $trialLabel ✨'
                    : 'ابدأ الرحلة الكاملة ✨',
                style: const TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
      ),
    ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildFooter() {
    return Column(
      children: [
        TextButton(
          onPressed: _isPurchasing
              ? null
              : () async {
                  setState(() => _isPurchasing = true);
                  final outcome = await ref
                      .read(purchaseProvider.notifier)
                      .restoreWithOutcome();
                  if (!mounted) return;
                  setState(() => _isPurchasing = false);

                  if (outcome == RestoreOutcome.restored) {
                    AnalyticsService.log(AnalyticsEvent.purchaseRestored);
                    _showMessage(
                      'تم استعادة اشتراكك بنجاح! 🎉',
                      const Color(0xFF4CAF50),
                    );
                    if (context.canPop()) {
                      context.pop(true);
                    } else {
                      context.go(AppRouter.homeMap);
                    }
                  } else if (outcome == RestoreOutcome.noActiveSubscription) {
                    _showMessage(
                      'لم يُعثر على اشتراك فعّال مرتبط بحساب المتجر الحالي.',
                      Colors.orange,
                    );
                  } else {
                    _showMessage(
                      'تعذر استعادة المشتريات حالياً. تحقق من الاتصال وأعد المحاولة.',
                      Colors.redAccent,
                    );
                  }
                },
          child: const Text(
            'استعادة المشتريات',
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Text(
          'يُجدَّد الاشتراك تلقائياً · يمكن الإلغاء في أي وقت من إعدادات Google Play',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'NotoNaskhArabic',
            color: Colors.white60,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: () => LegalInfoDialog.show(context, isPrivacy: false),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: const Size(48, 36),
              ),
              child: const Text(
                'شروط الاستخدام',
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white70,
                ),
              ),
            ),
            const Text('·', style: TextStyle(color: Colors.white54)),
            TextButton(
              onPressed: () => LegalInfoDialog.show(context, isPrivacy: true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: const Size(48, 36),
              ),
              child: const Text(
                'سياسة الخصوصية',
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showMessage(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 14),
        ),
        backgroundColor: backgroundColor,
      ),
    );
  }
}
