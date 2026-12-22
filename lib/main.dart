import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:faseeh_kids/firebase_options.dart';
import 'package:faseeh_kids/core/theme/app_theme.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/core/services/asset_pack_service.dart';
import 'package:faseeh_kids/core/services/parent_auth_service.dart';
import 'package:faseeh_kids/core/storage/hive_init.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/features/parent_dashboard/logic/parent_provider.dart';
import 'package:faseeh_kids/services/revenue_cat_service.dart';
import 'package:faseeh_kids/shared/widgets/daily_limit_gate.dart';

/// فصيح الصغار — Faseeh Kids
/// Arabic Language Learning App for Children (3-10 years)
void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Keep decoded image memory bounded on budget Android tablets (40 MB / 120 images)
  PaintingBinding.instance.imageCache.maximumSizeBytes = 40 << 20;
  PaintingBinding.instance.imageCache.maximumSize = 120;

  // Allow all orientations so tablets & phones adapt cleanly in portrait and landscape
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Hive local database
  await HiveInit.init();

  // ──── Firebase Initialization ────
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ──── Firebase App Check (Play Integrity in release; Debug provider in dev) ────
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
  } catch (e, stack) {
    AppErrorReporter.reportNonFatal(e, stack, reason: 'app_check_init');
  }

  // ──── Families-Safe Firebase Analytics (zero AD_ID / zero ad personalization) ────
  try {
    final analytics = FirebaseAnalytics.instance;
    await analytics.setConsent(
      adStorageConsentGranted: false,
      adUserDataConsentGranted: false,
      adPersonalizationSignalsConsentGranted: false,
      analyticsStorageConsentGranted: true,
    );
    await analytics.setAnalyticsCollectionEnabled(!kDebugMode);
    if (!kDebugMode) {
      AnalyticsService.externalSink = (eventName, params) {
        unawaited(
          analytics.logEvent(
            name: eventName,
            parameters: params.isEmpty ? null : params,
          ),
        );
      };
    }
  } catch (e, stack) {
    AppErrorReporter.reportNonFatal(e, stack, reason: 'analytics_init');
  }

  // ──── Optional Parent Cloud Sync Bootstrap (no-op when signed out) ────
  await ParentAuthNotifier.bootstrapOnStartup();

  // ──── RevenueCat Initialization ────
  await RevenueCatService.instance.init();

  // Warm cached Play Asset Delivery pack location (non-blocking; null when inline/sideloaded).
  AssetPackService.getPackAssetsPath();

  // ──── Crashlytics Configuration ────
  // Disable Crashlytics collection in debug mode so local development layout warnings
  // do not pollute production crash metrics.
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);

  // ──── Crashlytics: Catch Flutter framework errors ────
  FlutterError.onError = (errorDetails) {
    FlutterError.presentError(errorDetails);
    if (kDebugMode) return;

    final isLayoutOrImageError = errorDetails.library == 'rendering library' ||
        errorDetails.library == 'image resource service' ||
        errorDetails.silent;

    if (isLayoutOrImageError) {
      FirebaseCrashlytics.instance.recordFlutterError(errorDetails, fatal: false);
    } else {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    }
  };

  // ──── Crashlytics: Catch async errors outside Flutter framework ────
  PlatformDispatcher.instance.onError = (error, stack) {
    if (!kDebugMode) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    return true;
  };

  // Run the app inside a zone to catch any remaining errors
  runApp(
    const ProviderScope(
      child: FaseehKidsApp(),
    ),
  );
}

/// Root Application Widget
class FaseehKidsApp extends ConsumerWidget {
  const FaseehKidsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nightMode = ref.watch(parentSettingsProvider.select((s) => s.nightMode));

    return MaterialApp.router(
      // ─── App Identity ───
      title: 'فصيح الصغار',
      debugShowCheckedModeBanner: false,

      // ─── Theme (Day Mode default, Night Mode via settings) ───
      theme: AppTheme.dayTheme,
      darkTheme: AppTheme.nightTheme,
      themeMode: nightMode ? ThemeMode.dark : ThemeMode.light,

      // ─── RTL Support (curriculum stays Arabic; Parent UI supports AR/EN/FR) ───
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'), // Arabic
        Locale('en'), // English (Parent UI)
        Locale('fr'), // French (Parent UI)
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // ─── Respect user font scaling safely (capped at 1.3x to protect layouts) ───
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.textScalerOf(context).clamp(
            minScaleFactor: 1.0,
            maxScaleFactor: 1.3,
          ),
        ),
        child: DailyLimitGate(child: child!),
      ),

      // ─── Navigation ───
      routerConfig: AppRouter.router,
    );
  }
}
