import 'environment_definition.dart';

/// Automated/QA test environment.
///
/// Used by `--dart-define=APP_ENV=test` or the Android `qa` flavor
/// (Gradle forbids flavor names starting with `test`, so the flavor is
/// `qa` while the environment id stays `test`). Distinct app id suffix
/// `.test`, version suffix `-test` and launcher label `StockPilot Test`
/// allow it to sit next to production.
const EnvironmentDefinition testEnvironment = EnvironmentDefinition(
  id: 'test',
  label: 'Test',
  appTitle: 'StockPilot Test',
  defaultApiBaseUrl: 'https://dummyjson.com',
  enableLogging: true,
  enableNetworkLogging: true,
  seedDefaultAccounts: true,
  applicationIdBase: 'com.stockpilot.app',
);
