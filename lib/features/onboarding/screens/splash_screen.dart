import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/core/router/app_router.dart';

/// Splash Screen — App launch screen
/// Shows app logo with fade-in animation, falcon mascot
/// Auto-navigates after 2 seconds
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _navTimer = Timer(const Duration(seconds: 2), _navigate);
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    // Check if any child profiles exist (returning user)
    final profileBox = Hive.box(AppConstants.childProfileBox);
    // Auto-create default profile in debug mode for rapid testing
    if (kDebugMode && profileBox.isEmpty) {
      await profileBox.put('activeChild', 'طفل_1');
      if (!mounted) return;
    }
    if (profileBox.isNotEmpty) {
      // Returning user — go to home
      context.go(AppRouter.homeMap);
    } else {
      // New user — go to onboarding
      context.go(AppRouter.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppSemanticColors.amberDark,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppSemanticColors.amberDark,
                AppSemanticColors.amberDeep,
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Falcon mascot asset (responsive, crisp contrast ring, Impeller-safe animation)
                Builder(
                  builder: (context) {
                    final size = MediaQuery.sizeOf(context).width * 0.45;
                    final clampedSize = size.clamp(160.0, 260.0);
                    return Container(
                      width: clampedSize,
                      height: clampedSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppSemanticColors.brightYellow,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/mascot/falcon_happy.webp',
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0.85, 0.85),
                          end: const Offset(1.0, 1.0),
                          duration: 700.ms,
                          curve: Curves.easeOutBack,
                        );
                  },
                ),

                const SizedBox(height: 32),

                // App name in Arabic (WCAG AA+ >= 4.9:1 on amberDark/amberDeep)
                Text(
                  AppConstants.appName,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 500.ms)
                    .slideY(begin: 0.25, end: 0),

                const SizedBox(height: 8),

                // Tagline (crisp cream white for strong contrast)
                const Text(
                  'تعلّم العربية بمرح!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppSemanticColors.creamAmber,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 500.ms),

                const SizedBox(height: 48),

                // Loading indicator
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    color: AppSemanticColors.brightYellow,
                    strokeWidth: 3.5,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 900.ms, duration: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
