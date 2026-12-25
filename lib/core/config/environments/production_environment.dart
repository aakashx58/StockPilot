import 'environment_definition.dart';

/// Production release environment.
///
/// Used by release builds when nothing is defined, by
/// `--dart-define=APP_ENV=production` or the Android `production` flavor
/// (application id `com.stockpilot.app`, launcher label `StockPilot`).
/// Verbose logging is disabled (and logger/network logging are debug-only).
const EnvironmentDefinition productionEnvironment = EnvironmentDefinition(
  id: 'production',
  label: 'Production',
  appTitle: 'StockPilot',
  defaultApiBaseUrl: 'https://dummyjson.com',
  enableLogging: false,
  enableNetworkLogging: false,
  seedDefaultAccounts: true,
  applicationIdBase: 'com.stockpilot.app',
);
