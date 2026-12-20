import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// مساعدات التنقل الموحّدة على مستوى التطبيق بالكامل:
/// - إيقاف الصوت تلقائياً قبل أي انتقال لمنع تداخل الأصوات
/// - التعامل الآمن مع المسارات المكدسة بـ Navigator.push و GoRouter.push و GoRouter.go
class FaseehNavigation {
  FaseehNavigation._();

  /// العودة خطوة واحدة للخلف بأمان (مع احتياطي العودة للرئيسية إن لم يوجد مسار سابق)
  static void goBack(
    BuildContext context, {
    String fallbackRoute = AppRouter.homeMap,
  }) {
    HapticFeedback.lightImpact();
    try {
      AudioService.instance.stop();
    } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }

    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
      return;
    }

    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(fallbackRoute);
      }
    }
  }

  /// العودة الفورية إلى القائمة الرئيسية (خريطة الواحة) بنقرة واحدة من أي صفحة
  static void goHome(BuildContext context) {
    HapticFeedback.lightImpact();
    try {
      AudioService.instance.stop();
    } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }

    final router = GoRouter.maybeOf(context);
    final nav = Navigator.of(context);
    if (router != null) {
      if (nav.canPop()) {
        nav.popUntil((route) => route.isFirst);
      }
      router.go(AppRouter.homeMap);
    } else if (nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
  }
}

/// شريط التنقل العلوي الموحّد لتطبيق فصيح الصغار
/// يستبدل السهم الصغير المعزول بزرّين لمسيّين ثلاثيّي الأبعاد واضحين للأطفال:
///   • «رُجُوعٌ» (←)  للعودة خطوة للخلف
///   • «الرَّئِيسِيَّةُ» (🏠)  للعودة الفورية للقائمة الرئيسية
/// متجاوب تماماً من 320dp حتى أكبر التابلت (960×1600) بلا أي Overflow.
class FaseehTopNavBar extends StatelessWidget {
  final String? titleAr;
  final String? subtitleAr;
  final String? emoji;
  final Widget? centerWidget;
  final Widget? trailingWidget;
  final Color accentColor;
  final Color? backgroundColor;
  final bool onColoredBackground;
  final bool showBackButton;
  final bool showHomeButton;
  final String backLabel;
  final String homeLabel;
  final bool forceRtl;
  final VoidCallback? onBack;
  final VoidCallback? onHome;
  final String fallbackBackRoute;
  final EdgeInsetsGeometry? padding;
  final double? maxContentWidth;

  const FaseehTopNavBar({
    super.key,
    this.titleAr,
    this.subtitleAr,
    this.emoji,
    this.centerWidget,
    this.trailingWidget,
    this.accentColor = AppSemanticColors.blueDeep,
    this.backgroundColor,
    this.onColoredBackground = false,
    this.showBackButton = true,
    this.showHomeButton = true,
    this.backLabel = 'رُجُوعٌ',
    this.homeLabel = 'الرَّئِيسِيَّةُ',
    this.forceRtl = true,
    this.onBack,
    this.onHome,
    this.fallbackBackRoute = AppRouter.homeMap,
    this.padding,
    this.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final effectiveW = screenW / textScale.clamp(1.0, 2.0);
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final isUltraCompact = effectiveW < 350;
    final isCompact = effectiveW < 420;

    final resolvedPadding = padding ??
        EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : (isUltraCompact ? 8 : 12),
          vertical: isTablet ? 10 : (onColoredBackground ? 8 : 6),
        );

    final Widget barRow = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showBackButton)
          FaseehNavPillButton(
            label: backLabel,
            icon: Icons.arrow_back_rounded,
            showLabel: !isUltraCompact,
            compact: isCompact,
            isTablet: isTablet,
            fillColor: Colors.white,
            borderColor: onColoredBackground
                ? Colors.white.withValues(alpha: 0.90)
                : accentColor.withValues(alpha: 0.35),
            lipColor: onColoredBackground
                ? Colors.black.withValues(alpha: 0.24)
                : accentColor.withValues(alpha: 0.28),
            foregroundColor: accentColor,
            tooltip: backLabel,
            onPressed: onBack ??
                () => FaseehNavigation.goBack(
                      context,
                      fallbackRoute: fallbackBackRoute,
                    ),
          ),

        if (showBackButton) SizedBox(width: isCompact ? 6 : 10),

        // ── المنطقة الوسطى (العنوان أو عنصر مخصص) ──
        Expanded(
          child: centerWidget ?? _buildDefaultTitle(isTablet, isCompact),
        ),

        if (trailingWidget != null) ...[
          SizedBox(width: isCompact ? 6 : 8),
          trailingWidget!,
        ],

        if (showHomeButton) ...[
          SizedBox(width: isCompact ? 6 : 10),
          FaseehNavPillButton(
            label: homeLabel,
            icon: Icons.home_rounded,
            showLabel: !isUltraCompact,
            compact: isCompact,
            isTablet: isTablet,
            fillColor: onColoredBackground
                ? AppSemanticColors.brightYellow
                : const Color(0xFFFFF8DC),
            borderColor: onColoredBackground
                ? const Color(0xFFFACC15)
                : AppSemanticColors.goldenAmber,
            lipColor: onColoredBackground
                ? const Color(0xFFCA8A04)
                : AppSemanticColors.amberMedium,
            foregroundColor: const Color(0xFF78350F),
            tooltip: homeLabel,
            onPressed: onHome ?? () => FaseehNavigation.goHome(context),
          ),
        ],
      ],
    );

    final Widget framed = maxContentWidth != null
        ? Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth!),
              child: barRow,
            ),
          )
        : barRow;

    return Directionality(
      textDirection: forceRtl ? TextDirection.rtl : Directionality.of(context),
      child: Container(
        width: double.infinity,
        padding: resolvedPadding,
        decoration: onColoredBackground
            ? BoxDecoration(
                color: backgroundColor ?? accentColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              )
            : (backgroundColor != null
                ? BoxDecoration(color: backgroundColor)
                : null),
        child: framed,
      ),
    );
  }

  Widget _buildDefaultTitle(bool isTablet, bool isCompact) {
    if (titleAr == null || titleAr!.isEmpty) {
      return const SizedBox.shrink();
    }
    final textColor = onColoredBackground ? Colors.white : AppSemanticColors.slateDark;
    final subColor = onColoredBackground
        ? Colors.white.withValues(alpha: 0.90)
        : AppSemanticColors.slateMuted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            emoji != null && emoji!.isNotEmpty ? '$emoji ${titleAr!}' : titleAr!,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: isTablet ? 20 : (isCompact ? 15 : 17),
              fontWeight: FontWeight.w900,
              color: textColor,
              height: 1.2,
            ),
          ),
        ),
        if (subtitleAr != null && subtitleAr!.isNotEmpty)
          Text(
            subtitleAr!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: isTablet ? 13 : 11,
              fontWeight: FontWeight.w700,
              color: subColor,
              height: 1.2,
            ),
          ),
      ],
    );
  }
}

/// زر تنقل لمسي ثلاثي الأبعاد (Tactile 3D Pill) — ارتفاع لمسي مريح ≥ 44dp للأطفال
class FaseehNavPillButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool showLabel;
  final bool compact;
  final bool isTablet;
  final Color fillColor;
  final Color borderColor;
  final Color lipColor;
  final Color foregroundColor;
  final String? tooltip;
  final VoidCallback onPressed;

  const FaseehNavPillButton({
    super.key,
    required this.label,
    required this.icon,
    this.showLabel = true,
    this.compact = false,
    this.isTablet = false,
    required this.fillColor,
    required this.borderColor,
    required this.lipColor,
    required this.foregroundColor,
    this.tooltip,
    required this.onPressed,
  });

  @override
  State<FaseehNavPillButton> createState() => _FaseehNavPillButtonState();
}

class _FaseehNavPillButtonState extends State<FaseehNavPillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const lipDepth = 3.5;
    final minH = widget.isTablet ? 50.0 : 44.0;
    final hPad = widget.showLabel
        ? (widget.isTablet ? 16.0 : (widget.compact ? 10.0 : 13.0))
        : (widget.isTablet ? 13.0 : 10.0);
    final iconSize = widget.isTablet ? 24.0 : (widget.compact ? 20.0 : 22.0);
    final fontSize = widget.isTablet ? 16.0 : (widget.compact ? 13.0 : 14.5);

    final button = Semantics(
      button: true,
      excludeSemantics: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minH, minWidth: minH),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            margin: EdgeInsets.only(
              top: _pressed ? lipDepth : 0,
              bottom: _pressed ? 0 : lipDepth,
            ),
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 6),
            decoration: BoxDecoration(
              color: widget.fillColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: widget.borderColor, width: 2),
              boxShadow: _pressed
                  ? null
                  : [
                      BoxShadow(
                        color: widget.lipColor,
                        offset: const Offset(0, lipDepth),
                        blurRadius: 0,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        offset: const Offset(0, 6),
                        blurRadius: 10,
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: widget.foregroundColor,
                  size: iconSize,
                ),
                if (widget.showLabel) ...[
                  SizedBox(width: widget.compact ? 4 : 6),
                  Text(
                    widget.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: fontSize,
                      fontWeight: FontWeight.w900,
                      color: widget.foregroundColor,
                      height: 1.15,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      return Tooltip(message: widget.tooltip!, child: button);
    }
    return button;
  }
}
