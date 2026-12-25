import 'environment_definition.dart';

/// Local development environment.
///
/// Used by debug/profile runs when nothing is defined, and by the Android
/// `development` flavor (`applicationIdSuffix = ".dev"`, app title
/// `StockPilot Dev`). Verbose app + network logging are enabled in debug.
const EnvironmentDefinition developmentEnvironment = EnvironmentDefinition(
  id: 'development',
  label: 'Development',
  appTitle: 'StockPilot Dev',
  defaultApiBaseUrl: 'https://dummyjson.com',
  enableLogging: true,
  enableNetworkLogging: true,
  seedDefaultAccounts: true,
  applicationIdBase: 'com.stockpilot.app',
);
