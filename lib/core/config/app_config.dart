import 'package:flutter/foundation.dart';

/// Runtime environment of the app.
enum AppEnvironment { dev, prod }

/// Environment configuration (lab 7, task 1).
///
/// Values are passed at build/run time, so switching environments never
/// requires editing the code:
///
/// ```bash
/// flutter run -d chrome --dart-define-from-file=config/dev.json
/// flutter run -d chrome --dart-define-from-file=config/prod.json
/// flutter build web --dart-define-from-file=config/prod.json
/// ```
///
/// `--dart-define-from-file` turns every key of the JSON file into a
/// compile-time constant that `String.fromEnvironment` / `bool.fromEnvironment`
/// read. Without a file the app falls back to the dev values below.
///
/// These values end up in the compiled JavaScript, so they are not secrets:
/// only non-sensitive settings belong here.
class AppConfig {
  const AppConfig._();

  static const String _environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  /// Shown as the browser tab / window title.
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'choreMate (dev)',
  );

  /// Verbose diagnostic messages in the browser console.
  static const bool enableLogging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  );

  /// «DEV» ribbon in the corner of the screen.
  static const bool showEnvBanner = bool.fromEnvironment(
    'SHOW_ENV_BANNER',
    defaultValue: true,
  );

  static AppEnvironment get environment =>
      _environment == 'prod' ? AppEnvironment.prod : AppEnvironment.dev;

  static bool get isProd => environment == AppEnvironment.prod;

  /// One-line summary printed on start-up.
  static String describe() =>
      'env=${environment.name}, name="$appName", '
      'logging=$enableLogging, banner=$showEnvBanner';
}

/// Diagnostic log that is printed only when [AppConfig.enableLogging] is on
/// (dev). In prod the call does nothing.
void appLog(String message) {
  if (!AppConfig.enableLogging) return;
  debugPrint('[choreMate/${AppConfig.environment.name}] $message');
}
