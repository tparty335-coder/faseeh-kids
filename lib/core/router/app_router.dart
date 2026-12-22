import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/services/parent_gate_session.dart';
import 'package:faseeh_kids/core/utils/age_group.dart';

// ─── Onboarding Screens ───
import 'package:faseeh_kids/features/onboarding/screens/splash_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/onboarding_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/age_selection_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/avatar_selection_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/name_input_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/placement_test_screen.dart';

// ─── Home / Oasis Map ───
import 'package:faseeh_kids/features/home/screens/oasis_map_screen.dart';
import 'package:faseeh_kids/features/home/screens/luxury_oasis_showcase_screen.dart';

// ─── Lessons ───
import 'package:faseeh_kids/features/lessons/screens/universal_letter_hub_screen.dart';
import 'package:faseeh_kids/features/lessons/screens/alif/alif_lesson_screen.dart';
import 'package:faseeh_kids/features/lessons/screens/baa/baa_lesson_screen.dart';

// ─── Rewards & Profile ───
import 'package:faseeh_kids/features/rewards/screens/celebration_screen.dart';
import 'package:faseeh_kids/features/rewards/screens/rewards_store_screen.dart';
import 'package:faseeh_kids/features/rewards/screens/profile_screen.dart';

// ─── Parent Dashboard ───
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_gate_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_dashboard_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/progress_report_screen.dart';

// ─── Stories ───
import 'package:faseeh_kids/features/stories/screens/story_reader_screen.dart';

// ─── Daily Mission (God Mode SM-2) ───
import 'package:faseeh_kids/features/daily_mission/screens/daily_mission_screen.dart';

// ─── Paywall ───
import 'package:faseeh_kids/features/paywall/screens/paywall_screen.dart';
import 'package:faseeh_kids/features/assessment/models/assessment_models.dart';
import 'package:faseeh_kids/features/assessment/screens/assessment_hub_screen.dart';
import 'package:faseeh_kids/features/assessment/screens/assessment_session_screen.dart';

/// Strongly Typed Route Argument Classes (Prevents runtime Map casting crashes)
class NameInputArgs {
  final AgeGroup ageGroup;
  final int avatarIndex;
  const NameInputArgs({
    this.ageGroup = AgeGroup.preschool3to5,
    this.avatarIndex = 0,
  });
}

class PlacementTestArgs {
  final AgeGroup ageGroup;
  final int avatarIndex;
  final String childName;
  const PlacementTestArgs({
    this.ageGroup = AgeGroup.emerging6to8,
    this.avatarIndex = 0,
    this.childName = 'طفل',
  });
}

class CelebrationArgs {
  final int stars;
  final int xpEarned;
  final String? badgeIcon;
  const CelebrationArgs({
    this.stars = 3,
    this.xpEarned = 20,
    this.badgeIcon,
  });
}

/// Faseeh Kids App Router
/// Defines all navigation routes using GoRouter
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Route path constants
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String ageSelection = '/age-selection';
  static const String avatarSelection = '/avatar-selection';
  static const String nameInput = '/name-input';
  static const String placementTest = '/placement-test';
  static const String homeMap = '/home';
  static const String lesson = '/lesson/:lessonId';
  static const String celebration = '/celebration';
  static const String parentGate = '/parent-gate';
  static const String parentDashboard = '/parent-dashboard';
  static const String progressReport = '/progress-report';
  static const String rewardsStore = '/rewards-store';
  static const String profile = '/profile';
  static const String storyReader = '/story/:storyId';
  static const String letterExplorer = '/letter/:letterId';
  static const String paywall = '/paywall';
  static const String dailyMission = '/daily-mission';
  static const String assessmentHub = '/assessment';
  static const String assessmentSession = '/assessment/session';

  /// Custom slide transition (RTL aware)
  static CustomTransitionPage<void> _slideTransition({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Slide from left for RTL
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(begin: begin, end: end)
            .chain(CurveTween(curve: Curves.fastOutSlowIn));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  /// Scale-up transition for celebrations
  static CustomTransitionPage<void> _scaleTransition({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: animation.drive(
            Tween(begin: 0.8, end: 1.0)
                .chain(CurveTween(curve: Curves.easeOutBack)),
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  /// Protected routes that always require an active [ParentGateSession].
  static const Set<String> _gatedRoutes = {
    parentDashboard,
    progressReport,
    paywall,
  };

  /// The GoRouter configuration
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: splash,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (_gatedRoutes.contains(loc) && !ParentGateSession.isUnlocked) {
        final safeTarget = Uri.encodeComponent(
          ParentGateSession.sanitizeTarget(state.uri.toString(), fallback: parentDashboard),
        );
        return '$parentGate?target=$safeTarget';
      }
      return null;
    },
    errorBuilder: (context, state) => const OasisMapScreen(),
    routes: [
      // ─── Onboarding Flow ───
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: ageSelection,
        name: 'ageSelection',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const AgeSelectionScreen(),
        ),
      ),
      GoRoute(
        path: avatarSelection,
        name: 'avatarSelection',
        pageBuilder: (context, state) {
          final ageGroup = state.extra is AgeGroup ? state.extra as AgeGroup : AgeGroup.preschool3to5;
          return _slideTransition(
            state: state,
            child: AvatarSelectionScreen(ageGroup: ageGroup),
          );
        },
      ),
      GoRoute(
        path: nameInput,
        name: 'nameInput',
        pageBuilder: (context, state) {
          final args = state.extra is NameInputArgs ? state.extra as NameInputArgs : const NameInputArgs();
          return _slideTransition(
            state: state,
            child: NameInputScreen(
              ageGroup: args.ageGroup,
              avatarIndex: args.avatarIndex,
            ),
          );
        },
      ),
      GoRoute(
        path: placementTest,
        name: 'placementTest',
        pageBuilder: (context, state) {
          final args = state.extra is PlacementTestArgs
              ? state.extra as PlacementTestArgs
              : const PlacementTestArgs();
          return _slideTransition(
            state: state,
            child: PlacementTestScreen(
              ageGroup: args.ageGroup,
              avatarIndex: args.avatarIndex,
              childName: args.childName,
            ),
          );
        },
      ),

      // ─── Main App: Oasis Map (Home) ───
      GoRoute(
        path: homeMap,
        name: 'homeMap',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const OasisMapScreen(),
        ),
      ),
      if (!kReleaseMode)
        GoRoute(
          path: '/luxury_oasis',
          name: 'luxuryOasis',
          pageBuilder: (context, state) => _scaleTransition(
            state: state,
            child: const LuxuryOasisShowcaseScreen(),
          ),
        ),

      // ─── Lessons ───
      GoRoute(
        path: '/alif-lesson',
        name: 'alifLesson',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const AlifLessonScreen(initialStationIndex: 1),
        ),
      ),
      GoRoute(
        path: '/baa-lesson',
        name: 'baaLesson',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const BaaLessonScreen(initialStationIndex: 1),
        ),
      ),
      GoRoute(
        path: lesson,
        name: 'lesson',
        pageBuilder: (context, state) {
          return _slideTransition(
            state: state,
            child: UniversalLetterHubScreen(
              letterChar: state.pathParameters['letterId'] ??
                  state.pathParameters['lessonId'],
            ),
          );
        },
      ),

      // ─── Celebration ───
      GoRoute(
        path: celebration,
        name: 'celebration',
        pageBuilder: (context, state) {
          final args = state.extra is CelebrationArgs ? state.extra as CelebrationArgs : const CelebrationArgs();
          return _scaleTransition(
            state: state,
            child: CelebrationScreen(
              stars: args.stars,
              xpEarned: args.xpEarned,
              badgeIcon: args.badgeIcon,
            ),
          );
        },
      ),

      // ─── Parent Gate & Dashboard ───
      GoRoute(
        path: parentGate,
        name: 'parentGate',
        pageBuilder: (context, state) {
          final queryTarget = state.uri.queryParameters['target'];
          final extraTarget = state.extra is String ? state.extra as String : null;
          final targetRoute = ParentGateSession.sanitizeTarget(
            queryTarget ?? extraTarget,
            fallback: parentDashboard,
          );
          return _slideTransition(
            state: state,
            child: ParentGateScreen(targetRoute: targetRoute),
          );
        },
      ),
      GoRoute(
        path: parentDashboard,
        name: 'parentDashboard',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const ParentDashboardScreen(),
        ),
      ),
      GoRoute(
        path: progressReport,
        name: 'progressReport',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const ProgressReportScreen(),
        ),
      ),

      // ─── Profile & Rewards ───
      GoRoute(
        path: profile,
        name: 'profile',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: rewardsStore,
        name: 'rewardsStore',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const RewardsStoreScreen(),
        ),
      ),

      // ─── Stories ───
      GoRoute(
        path: storyReader,
        name: 'storyReader',
        pageBuilder: (context, state) {
          final storyId = state.pathParameters['storyId'] ?? 'story_01';
          return _slideTransition(
            state: state,
            child: StoryReaderScreen(storyId: storyId),
          );
        },
      ),

      // ─── Letter Explorer (uses lesson screen with specific letter) ───
      GoRoute(
        path: letterExplorer,
        name: 'letterExplorer',
        pageBuilder: (context, state) {
          return _slideTransition(
            state: state,
            child: UniversalLetterHubScreen(
              letterChar: state.pathParameters['letterId'] ??
                  state.pathParameters['lessonId'],
            ),
          );
        },
      ),

      // ─── Daily Mission (Adaptive SM-2) ───
      GoRoute(
        path: dailyMission,
        name: 'dailyMission',
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const DailyMissionScreen(),
        ),
      ),

      // ─── Paywall ───
      GoRoute(
        path: paywall,
        name: 'paywall',
        pageBuilder: (context, state) {
          return _slideTransition(
            state: state,
            child: const PaywallScreen(),
          );
        },
      ),

      // ─── Assessment Hub, Unit Checkpoints & Remedial Clinic ───
      GoRoute(
        path: assessmentHub,
        name: 'assessmentHub',
        pageBuilder: (context, state) {
          final initialTab = state.extra is int ? state.extra as int : 0;
          return _slideTransition(
            state: state,
            child: AssessmentHubScreen(initialTab: initialTab),
          );
        },
      ),
      GoRoute(
        path: assessmentSession,
        name: 'assessmentSession',
        pageBuilder: (context, state) {
          final args = state.extra is AssessmentSessionArgs
              ? state.extra as AssessmentSessionArgs
              : const AssessmentSessionArgs(
                  mode: AssessmentSessionMode.unitExam,
                  unitIndex: 1,
                );
          return _slideTransition(
            state: state,
            child: AssessmentSessionScreen(args: args),
          );
        },
      ),
    ],
  );
}

