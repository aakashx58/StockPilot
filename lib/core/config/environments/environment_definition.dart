import 'package:flutter/foundation.dart';

/// Immutable definition of one StockPilot build/run environment.
///
/// Each environment lives in its own file under `lib/core/config/environments/`:
/// - `development_environment.dart`
/// - `test_environment.dart`
/// - `production_environment.dart`
///
/// [AppEnvironment] in `lib/core/config/app_environment.dart` resolves which
/// definition is active for the current process.
@immutable
class EnvironmentDefinition {
  const EnvironmentDefinition({
    required this.id,
    required this.label,
    required this.appTitle,
    required this.defaultApiBaseUrl,
    required this.enableLogging,
    required this.enableNetworkLogging,
    required this.seedDefaultAccounts,
    required this.applicationIdBase,
  });

  /// Stable identifier used by `--dart-define=APP_ENV` and
  /// `FLUTTER_APP_FLAVOR` (Android flavor name).
  final String id;

  /// Human-readable environment name (`Development` / `Test` / `Production`).
  final String label;

  /// Title used for `MaterialApp.title` (browser tab / window title).
  final String appTitle;

  /// API origin used when `API_BASE_URL` is not overridden.
  final String defaultApiBaseUrl;

  /// Whether `AppLogger` writes output (debug builds only).
  final bool enableLogging;

  /// Whether Dio request/response logging is attached (debug builds only).
  final bool enableNetworkLogging;

  /// Whether the default Admin/User accounts are seeded on first launch.
  final bool seedDefaultAccounts;

  /// Android application id base; flavors add their own suffix.
  final String applicationIdBase;

  @override
  String toString() => 'EnvironmentDefinition($id)';
}
