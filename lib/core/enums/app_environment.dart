import 'package:flutter/foundation.dart';

import '../config/environments/development_environment.dart';
import '../config/environments/environment_definition.dart';
import '../config/environments/production_environment.dart';
import '../config/environments/test_environment.dart';

/// Build/run environments supported by StockPilot.
///
/// Each environment's settings live in its own file under
/// `lib/core/config/environments/`; this enum only resolves which one is
/// active.
///
/// Resolution order:
/// 1. `--dart-define=APP_ENV=development|test|production` (aliases below)
/// 2. `FLUTTER_APP_FLAVOR`, forwarded by Flutter from `--flavor`
///    (`development` / `qa` / `production`; Android flavors cannot start
///    with `test`, so the test environment's user-facing flavor is `qa`)
/// 3. `kReleaseMode ? production : development`
///
/// `API_BASE_URL` can override the environment's API origin on any platform.
enum AppEnvironment {
  development(developmentEnvironment),
  test(testEnvironment),
  production(productionEnvironment);

  const AppEnvironment(this.definition);

  /// Settings loaded from the environment's dedicated file.
  final EnvironmentDefinition definition;

  String get id => definition.id;
  String get label => definition.label;
  String get appTitle => definition.appTitle;
  String get defaultApiBaseUrl => definition.defaultApiBaseUrl;
  bool get enableLogging => definition.enableLogging;
  bool get enableNetworkLogging => definition.enableNetworkLogging;
  bool get seedDefaultAccounts => definition.seedDefaultAccounts;
  String get applicationIdBase => definition.applicationIdBase;

  static const String _explicitEnvironment = String.fromEnvironment('APP_ENV');
  static const String _flutterAppFlavor = String.fromEnvironment(
    'FLUTTER_APP_FLAVOR',
  );
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
  );

  bool get isDevelopment => this == AppEnvironment.development;
  bool get isTest => this == AppEnvironment.test;
  bool get isProduction => this == AppEnvironment.production;

  /// `API_BASE_URL` dart-define when supplied, otherwise the environment default.
  String get apiBaseUrl {
    final override = _apiBaseUrlOverride.trim();
    return override.isEmpty ? defaultApiBaseUrl : override;
  }

  /// Environment for the current build/run.
  static AppEnvironment get current {
    final raw = _explicitEnvironment.trim().isNotEmpty
        ? _explicitEnvironment
        : _flutterAppFlavor;
    if (raw.trim().isNotEmpty) return parse(raw);
    return kReleaseMode ? AppEnvironment.production : AppEnvironment.development;
  }

  /// Parses environment ids and common aliases, case-insensitively.
  ///
  /// - `development`, `dev`, `debug` -> [development]
  /// - `test`, `qa` -> [test]
  /// - `production`, `prod`, `release` -> [production]
  static AppEnvironment parse(String value) {
    switch (value.trim().toLowerCase()) {
      case 'development':
      case 'dev':
      case 'debug':
        return AppEnvironment.development;
      case 'test':
      case 'qa':
        return AppEnvironment.test;
      case 'production':
      case 'prod':
      case 'release':
        return AppEnvironment.production;
      default:
        throw ArgumentError.value(
          value,
          'APP_ENV',
          'Expected "development", "test" or "production".',
        );
    }
  }
}
