import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/observability/app_logger.dart';
import 'core/routes/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized before handling background messages.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AppLogger.info('Handling a background message: ${message.messageId}');
}

/// Application entry point.
///
/// Runs inside a guarded zone and installs framework + platform error hooks so
/// uncaught errors are reported through [AppLogger] instead of being silently
/// swallowed (or only shown as the red/grey error screen). Firebase and the
/// notification service are initialized defensively so a failure there is
/// logged rather than crashing startup with no diagnostics.
void main() {
  runZonedGuarded(
    () async {
      final binding = WidgetsFlutterBinding.ensureInitialized();

      // Flutter framework (build/layout/paint) errors.
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        AppLogger.error(
          details.exception,
          details.stack,
          reason: details.context?.toString(),
          fatal: true,
        );
      };

      // Errors from the platform/engine outside the Flutter framework.
      binding.platformDispatcher.onError = (error, stack) {
        AppLogger.error(error, stack, fatal: true);
        return true;
      };

      // In release, show a friendly fallback instead of the grey error box.
      if (!kDebugMode) {
        ErrorWidget.builder = (details) => const _ReleaseErrorView();
      }

      // Initialize Firebase + crash reporting.
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );

        // Collect crashes in release only; in debug, errors stay in the console.
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          !kDebugMode,
        );
        // Funnel everything AppLogger captures into Crashlytics.
        AppLogger.onError =
            (error, stack, {bool fatal = false, String? reason}) {
              FirebaseCrashlytics.instance.recordError(
                error,
                stack,
                reason: reason,
                fatal: fatal,
              );
            };

        // Bounded offline cache for snappier reads and offline resilience.
        FirebaseFirestore.instance.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: 100 * 1024 * 1024,
        );
      } catch (e, st) {
        AppLogger.error(
          e,
          st,
          reason: 'Firebase initialization failed',
          fatal: true,
        );
      }

      // Set up Firebase Cloud Messaging background handler.
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Initialize Notification Service (foreground + permissions).
      try {
        await NotificationService().init();
      } catch (e, st) {
        AppLogger.error(e, st, reason: 'NotificationService init failed');
      }

      // Lock to portrait orientation.
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      // Set system UI overlay style for the dark theme.
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFF16101F),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      );

      runApp(const ProviderScope(child: HRMSApp()));
    },
    (error, stack) {
      // Uncaught asynchronous errors that escape the widget tree.
      AppLogger.error(error, stack, reason: 'Uncaught zone error', fatal: true);
    },
  );
}

class HRMSApp extends ConsumerWidget {
  const HRMSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'NEXUS HRMS',
      theme: AppTheme.darkTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Minimal, branded fallback shown (release only) when a widget fails to build.
class _ReleaseErrorView extends StatelessWidget {
  const _ReleaseErrorView();

  @override
  Widget build(BuildContext context) {
    return const Material(
      color: Color(0xFF16101F),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Something went wrong.\nPlease restart the app.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
