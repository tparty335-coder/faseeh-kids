import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/features/parent_dashboard/logic/parent_provider.dart';
import 'package:faseeh_kids/services/audio_manager.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// Wraps the application router to actively count foreground learning time
/// and display a calm break screen once the parent-configured daily limit ends.
///
/// Parent management routes (`/parent-gate`, `/parent-dashboard`,
/// `/progress-report`, `/paywall`) and the splash screen (`/`) are exempt.
class DailyLimitGate extends ConsumerStatefulWidget {
  final Widget child;
  final String? Function()? currentPathOverride;
  final VoidCallback? onLimitReached;

  const DailyLimitGate({
    super.key,
    required this.child,
    this.currentPathOverride,
    this.onLimitReached,
  });

  static const Set<String> exemptPaths = {
    AppRouter.splash,
    AppRouter.parentGate,
    AppRouter.parentDashboard,
    AppRouter.progressReport,
    AppRouter.paywall,
  };

  @override
  ConsumerState<DailyLimitGate> createState() => _DailyLimitGateState();
}

class _DailyLimitGateState extends ConsumerState<DailyLimitGate>
    with WidgetsBindingObserver {
  Timer? _ticker;
  bool _isForeground = true;
  bool _wasExpired = false;
  String _currentPath = AppRouter.splash;
  late final DailyUsageNotifier _usageNotifier;

  @override
  void initState() {
    super.initState();
    _usageNotifier = ref.read(dailyUsageProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
    _currentPath = _readCurrentPath();
    if (widget.currentPathOverride == null) {
      AppRouter.router.routeInformationProvider.addListener(_onRouteChanged);
    }
    _startTicker();
  }

  @override
  void didUpdateWidget(covariant DailyLimitGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextPath = _readCurrentPath();
    if (nextPath != _currentPath) {
      _currentPath = nextPath;
    }
  }

  String _readCurrentPath() {
    if (widget.currentPathOverride != null) {
      return widget.currentPathOverride!() ?? AppRouter.homeMap;
    }
    try {
      return AppRouter.router.routeInformationProvider.value.uri.path;
    } catch (_) {
      return AppRouter.splash;
    }
  }

  void _onRouteChanged() {
    final nextPath = _readCurrentPath();
    if (nextPath != _currentPath && mounted) {
      setState(() => _currentPath = nextPath);
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isForeground) return;
      if (DailyLimitGate.exemptPaths.contains(_currentPath)) return;

      final limitMinutes = ref.read(
        parentSettingsProvider.select((s) => s.dailyTimeLimit),
      );
      final usage = ref.read(dailyUsageProvider);
      if (usage.isLimitReached(limitMinutes)) return;

      ref.read(dailyUsageProvider.notifier).tick(deltaSeconds: 1);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inForeground = state == AppLifecycleState.resumed;
    if (inForeground == _isForeground) return;
    _isForeground = inForeground;
    if (!inForeground) {
      _usageNotifier.flush();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    if (widget.currentPathOverride == null) {
      try {
        AppRouter.router.routeInformationProvider.removeListener(_onRouteChanged);
      } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }
    }
    _usageNotifier.flush();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final limitMinutes = ref.watch(
      parentSettingsProvider.select((s) => s.dailyTimeLimit),
    );
    final usage = ref.watch(dailyUsageProvider);
    final activePath = widget.currentPathOverride?.call() ?? _currentPath;
    final isExempt = DailyLimitGate.exemptPaths.contains(activePath);
    final shouldBlock = !isExempt && usage.isLimitReached(limitMinutes);

    if (shouldBlock && !_wasExpired) {
      _wasExpired = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.onLimitReached != null) {
          widget.onLimitReached!();
        } else {
          AudioManager.instance.stop();
        }
        _usageNotifier.flush();
      });
    } else if (!shouldBlock && _wasExpired) {
      _wasExpired = false;
    }

    return Stack(
      children: [
        widget.child,
        if (shouldBlock)
          Positioned.fill(
            child: _DailyBreakOverlay(
              effectiveMinutes: usage.effectiveLimitMinutes(limitMinutes),
              onOpenParentGate: () {
                AppRouter.router.go(
                  '${AppRouter.parentGate}?target=${Uri.encodeComponent(AppRouter.parentDashboard)}',
                );
              },
            ),
          ),
      ],
    );
  }
}

class _DailyBreakOverlay extends StatelessWidget {
  final int effectiveMinutes;
  final VoidCallback onOpenParentGate;

  const _DailyBreakOverlay({
    required this.effectiveMinutes,
    required this.onOpenParentGate,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: const Color(0xFF0D1B2A),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppSemanticColors.goldStar.withValues(alpha: 0.16),
                        border: Border.all(
                          color: AppSemanticColors.goldStar,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.bedtime_rounded,
                        size: 62,
                        color: AppSemanticColors.goldStar,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'أحسنت يا بطل!\nانتهى وقت التعلم اليوم',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'لقد أكملت $effectiveMinutes دقيقة من التعلم المفيد اليوم. أرح عينيك الآن ونراك غداً بإذن الله!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 16,
                        color: Colors.white70,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: onOpenParentGate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppSemanticColors.goldStar,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.lock_open_rounded),
                        label: const Text(
                          'دخول ولي الأمر',
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
