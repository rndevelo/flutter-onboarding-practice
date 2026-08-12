/// Network-layer constants. Kept intentionally small — env-specific values
/// live in `AppConfig`.
class NetworkConstants {
  const NetworkConstants._();

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 15);

  static const String acceptHeader = 'Accept';
  static const String contentTypeHeader = 'Content-Type';
  static const String appEnvironmentHeader = 'X-App-Environment';

  static const String jsonContentType = 'application/json';
}
