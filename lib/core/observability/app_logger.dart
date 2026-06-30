import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Lightweight structured logging plus a single funnel for error reporting.
///
/// Every uncaught error (Flutter framework, platform/engine, and zone errors)
/// is routed here from `main()`, so this is the one place that forwards to a
/// crash-reporting backend. The backend is injected via [onError] (see the
/// Crashlytics wiring in `main()`), keeping this class dependency-free and the
/// reporter fully optional/configurable.
class AppLogger {
  const AppLogger._();

  /// Optional sink for forwarding errors to a crash-reporting backend
  /// (e.g. Crashlytics/Sentry). Null until wired in `main()`.
  static void Function(
    Object error,
    StackTrace? stack, {
    bool fatal,
    String? reason,
  })?
  onError;

  static void debug(String message, {String name = 'app'}) {
    if (kDebugMode) developer.log(message, name: name, level: 500);
  }

  static void info(String message, {String name = 'app'}) {
    developer.log(message, name: name, level: 800);
  }

  static void warn(String message, {String name = 'app', Object? error}) {
    developer.log(message, name: name, level: 900, error: error);
  }

  /// Records a handled or uncaught error. [fatal] distinguishes crashes from
  /// non-fatal/recovered errors for the reporting backend.
  static void error(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
    String name = 'app',
  }) {
    developer.log(
      reason ?? 'Unhandled error',
      name: name,
      level: 1000,
      error: error,
      stackTrace: stack,
    );
    onError?.call(error, stack, fatal: fatal, reason: reason);
  }
}
