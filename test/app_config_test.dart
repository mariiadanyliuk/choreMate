import 'package:flutter_test/flutter_test.dart';

import 'package:chores_organizer/core/config/app_config.dart';

/// Run with each environment file to check the values arrive unchanged:
///
///   flutter test test/app_config_test.dart --dart-define-from-file=config/dev.json
///   flutter test test/app_config_test.dart --dart-define-from-file=config/prod.json
///
/// Without a file the dev defaults apply.
void main() {
  test('configuration matches the selected environment', () {
    if (AppConfig.isProd) {
      expect(AppConfig.appName, 'choreMate');
      expect(AppConfig.enableLogging, isFalse);
      expect(AppConfig.showEnvBanner, isFalse);
    } else {
      expect(AppConfig.environment, AppEnvironment.dev);
      expect(AppConfig.appName, 'choreMate (dev)');
      expect(AppConfig.enableLogging, isTrue);
      expect(AppConfig.showEnvBanner, isTrue);
    }
    // ignore: avoid_print
    print('AppConfig: ${AppConfig.describe()}');
  });
}
