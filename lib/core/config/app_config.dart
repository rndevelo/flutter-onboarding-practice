import 'package:flutter/foundation.dart';

/// Immutable application configuration loaded from `--dart-define-from-file`.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableNetworkLogs,
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      environment: String.fromEnvironment('APP_ENV', defaultValue: 'MISSING ENVIRONMENT'),
      apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'MISSING API BASE URL'),
      enableNetworkLogs: bool.fromEnvironment('ENABLE_NETWORK_LOGS', defaultValue: true) 
    );
  }

  final String environment;
  final String apiBaseUrl;
  final bool enableNetworkLogs;
}
