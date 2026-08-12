import 'package:dio/dio.dart';
import 'package:flutter_template/core/logger/logger.dart';
import 'package:flutter_template/core/network/cache/cache_eviction_strategy.dart';
import 'package:flutter_template/core/network/cache/cache_store.dart';
import 'package:flutter_template/core/network/cache/cacheable_endpoint.dart';

const _cacheKeyExtra = 'cacheKey';
const _cacheEndpointExtra = 'cacheEndpoint';

class CacheInterceptor extends Interceptor {
  CacheInterceptor({
    required final List<CacheableEndpoint> cacheableEndpoints,
    required final CacheEvictionStrategy evictionStrategy,
    final ResponseCacheStore? store,
    final TimeBasedCacheEvictionConfig? timeBasedEvictionConfig,
    DateTime Function()? now,
  }) : _cacheableEndpoints = List.unmodifiable(cacheableEndpoints),
       _evictionStrategy = evictionStrategy,
       _store = store ?? InMemoryResponseCacheStore(),
       _timeBasedEvictionConfig = timeBasedEvictionConfig,
       _now = now ?? DateTime.now;

  final List<CacheableEndpoint> _cacheableEndpoints;
  final CacheEvictionStrategy _evictionStrategy;
  final ResponseCacheStore _store;
  final TimeBasedCacheEvictionConfig? _timeBasedEvictionConfig;
  final DateTime Function() _now;

  DateTime? _lastCleanupTime;

  @override
  Future<void> onRequest(
    final RequestOptions options,
    final RequestInterceptorHandler handler,
  ) async {
    await _performTimeBasedEvictionIfNeeded();

    final endpoint = _resolveCacheableEndpoint(options);
    if (endpoint == null) {
      handler.next(options);
      return;
    }

    final cacheKey = _buildCacheKey(options, endpoint.id);
    options.extra[_cacheKeyExtra] = cacheKey;
    options.extra[_cacheEndpointExtra] = endpoint;

    final cachedResponse = await _store.get(cacheKey);
    if (cachedResponse == null) {
      logger.d(
        '🟡 Cache MISS [${endpoint.id}] ${options.method} ${options.uri}',
      );
      handler.next(options);
      return;
    }

    if (cachedResponse.expiresAt.isBefore(_now())) {
      logger.d(
        '⏰ Cache EXPIRED [${endpoint.id}] ${options.method} ${options.uri}',
      );
      await _store.remove(cacheKey);
      handler.next(options);
      return;
    }

    logger.d(
      '✅ Cache HIT [${endpoint.id}] ${options.method} ${options.uri}',
    );

    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        data: cachedResponse.data,
        statusCode: cachedResponse.statusCode,
        statusMessage: cachedResponse.statusMessage,
        headers: Headers.fromMap(cachedResponse.headers),
        extra: const <String, dynamic>{'fromCache': true},
      ),
    );
  }

  @override
  Future<void> onResponse(
    final Response<dynamic> response,
    final ResponseInterceptorHandler handler,
  ) async {
    final endpoint = response.requestOptions.extra[_cacheEndpointExtra];
    final cacheKey = response.requestOptions.extra[_cacheKeyExtra];

    if (endpoint is CacheableEndpoint && cacheKey is String) {
      await _store.save(
        CachedResponse(
          key: cacheKey,
          endpointId: endpoint.id,
          data: response.data,
          expiresAt: _now().add(Duration(milliseconds: endpoint.maxAgeMs)),
          headers: _copyHeaders(response.headers.map),
          statusCode: response.statusCode,
          statusMessage: response.statusMessage,
        ),
      );
      final expiresInHours =
          Duration(milliseconds: endpoint.maxAgeMs).inHours;
      final expiresInMinutes =
          Duration(milliseconds: endpoint.maxAgeMs).inMinutes % 60;
      logger.d(
        '💾 Cache STORED [${endpoint.id}] ${response.requestOptions.method} '
        '${response.requestOptions.uri} (expires in ${expiresInHours}h ${expiresInMinutes}m)',
      );
    }

    final endpointIdsToEvict = _evictionStrategy.resolveEndpointIdsToEvict(
      response.requestOptions,
    );
    if (endpointIdsToEvict.isNotEmpty) {
      await _store.removeByEndpointIds(endpointIdsToEvict);
      logger.d(
        '🗑️  Cache EVICTED [${endpointIdsToEvict.join(', ')}] after '
        '${response.requestOptions.method} ${response.requestOptions.uri}',
      );
    }

    handler.next(response);
  }

  Future<void> _performTimeBasedEvictionIfNeeded() async {
    final config = _timeBasedEvictionConfig;
    if (config == null) return;

    final now = _now();
    final lastCleanup = _lastCleanupTime;

    if (lastCleanup == null || now.difference(lastCleanup).inHours >= 1) {
      await _store.removeOlderThan(config.getCutoffTime());
      _lastCleanupTime = now;
      final days = Duration(milliseconds: config.maxAgeMs).inDays;
      logger.d(
        '⏳ Time-based cache cleanup performed (removing entries older than '
        '$days days)',
      );
    }
  }

  CacheableEndpoint? _resolveCacheableEndpoint(final RequestOptions options) {
    for (final endpoint in _cacheableEndpoints) {
      if (endpoint.matches(options)) {
        return endpoint;
      }
    }
    return null;
  }

  String _buildCacheKey(
    final RequestOptions options,
    final String endpointId,
  ) {
    final queryParameters = options.uri.queryParametersAll;
    final sortedKeys = queryParameters.keys.toList()..sort();
    final normalizedQuery = <String>[];

    for (final key in sortedKeys) {
      final values = List<String>.from(
        queryParameters[key] ?? const <String>[],
      )..sort();
      for (final value in values) {
        normalizedQuery.add(
          '${Uri.encodeQueryComponent(key)}='
          '${Uri.encodeQueryComponent(value)}',
        );
      }
    }

    final buffer = StringBuffer(
      Uri.parse(options.path).path,
    );
    if (normalizedQuery.isNotEmpty) {
      buffer
        ..write('?')
        ..write(normalizedQuery.join('&'));
    }

    return '${options.method.toUpperCase()}|$endpointId|$buffer';
  }

  Map<String, List<String>> _copyHeaders(
    final Map<String, List<String>> headers,
  ) {
    return Map<String, List<String>>.unmodifiable(
      headers.map(
        (final key, final value) => MapEntry(
          key,
          List<String>.unmodifiable(value),
        ),
      ),
    );
  }
}
