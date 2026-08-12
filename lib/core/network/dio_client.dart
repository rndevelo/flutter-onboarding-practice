import 'package:curl_logger_dio_interceptor/curl_logger_dio_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/network/cache/cache_interceptor.dart';
import 'package:flutter_template/core/network/network_cache_config.dart';
import 'package:flutter_template/core/network/network_constants.dart';
import 'package:flutter_template/core/network/network_interceptors.dart';

/// Builds and configures the application-wide [Dio] instance.
///
/// Centralizing this prevents features from instantiating Dio on their own.
class DioClient {
  const DioClient({required AppConfig config}) : _config = config;

  final AppConfig _config;

  Dio build() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: NetworkConstants.connectTimeout,
        receiveTimeout: NetworkConstants.receiveTimeout,
        sendTimeout: NetworkConstants.sendTimeout,
      ),
    );

    dio.interceptors.add(AuthInterceptor());
    dio.interceptors.add(
      CacheInterceptor(
        cacheableEndpoints: NetworkCacheConfig.cacheableEndpoints,
        evictionStrategy: NetworkCacheConfig.evictionStrategy,
        timeBasedEvictionConfig: NetworkCacheConfig.timeBasedEvictionConfig,
      ),
    );
    dio.interceptors.add(EmojiDioLogger());
    dio.interceptors.add(CurlLoggerDioInterceptor(printOnSuccess: true));
    return dio;
  }
}
