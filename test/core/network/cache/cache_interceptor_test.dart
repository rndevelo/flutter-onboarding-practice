import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_template/core/network/cache/cache_eviction_strategy.dart';
import 'package:flutter_template/core/network/cache/cache_interceptor.dart';
import 'package:flutter_template/core/network/cache/cacheable_endpoint.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CacheInterceptor', () {
    late _FakeHttpClientAdapter adapter;
    late Dio dio;

    setUp(() {
      adapter = _FakeHttpClientAdapter(
        handlers: <String, ResponseBody Function(RequestOptions)>{
          'GET /products': (_) => _jsonResponse(
            <String, Object?>{'products': <Object?>[]},
          ),
          'GET /products?limit=20': (_) => _jsonResponse(
            <String, Object?>{'products': <Object?>[]},
          ),
          'GET /products/1': (_) => _jsonResponse(
            <String, Object?>{'id': 1, 'title': 'Phone'},
          ),
          'PATCH /products/1': (_) => _jsonResponse(
            <String, Object?>{'id': 1, 'title': 'Updated phone'},
          ),
        },
      );

      dio = Dio(
        BaseOptions(
          baseUrl: 'https://example.com',
        ),
      )
        ..httpClientAdapter = adapter
        ..interceptors.add(
          CacheInterceptor(
            cacheableEndpoints: const <CacheableEndpoint>[
              CacheableEndpoint(
                id: 'products-list',
                pathPattern: '/products',
              ),
              CacheableEndpoint(
                id: 'product-detail',
                pathPattern: '/products/:id',
              ),
            ],
            evictionStrategy: const RuleBasedCacheEvictionStrategy(
              <CacheEvictionRule>[
                CacheEvictionRule(
                  pathPattern: '/products/:id',
                  methods: <String>{'PATCH'},
                  targetEndpointIds: <String>{
                    'products-list',
                    'product-detail',
                  },
                ),
              ],
            ),
          ),
        );
    });

    test('returns a cached response for configured endpoints', () async {
      final firstResponse = await dio.get<Map<String, dynamic>>(
        '/products',
        queryParameters: <String, dynamic>{'limit': 20},
      );
      final secondResponse = await dio.get<Map<String, dynamic>>(
        '/products',
        queryParameters: <String, dynamic>{'limit': 20},
      );

      expect(firstResponse.data?['products'], isEmpty);
      expect(secondResponse.data?['products'], isEmpty);
      expect(secondResponse.extra['fromCache'], isTrue);
      expect(adapter.callsFor('GET /products?limit=20'), 1);
    });

    test(
      'evicts related cached responses after a matching mutation',
      () async {
        await dio.get<Map<String, dynamic>>('/products');
        await dio.get<Map<String, dynamic>>('/products/1');

        expect(adapter.callsFor('GET /products'), 1);
        expect(adapter.callsFor('GET /products/1'), 1);

        await dio.patch<Map<String, dynamic>>(
          '/products/1',
          data: <String, dynamic>{'title': 'Updated phone'},
        );

        await dio.get<Map<String, dynamic>>('/products');
        await dio.get<Map<String, dynamic>>('/products/1');

        expect(adapter.callsFor('PATCH /products/1'), 1);
        expect(adapter.callsFor('GET /products'), 2);
        expect(adapter.callsFor('GET /products/1'), 2);
      },
    );

    test('evicts old cache entries after time-based cutoff', () async {
      final now = DateTime.now();
      DateTime mockTime = now;

      final adapter2 = _FakeHttpClientAdapter(
        handlers: <String, ResponseBody Function(RequestOptions)>{
          'GET /products': (_) => _jsonResponse(
            <String, Object?>{'products': <Object?>[]},
          ),
        },
      );

      final cacheInterceptor = CacheInterceptor(
        cacheableEndpoints: const <CacheableEndpoint>[
          CacheableEndpoint(
            id: 'products-list',
            pathPattern: '/products',
          ),
        ],
         evictionStrategy: const NoOpCacheEvictionStrategy(),
         timeBasedEvictionConfig: const TimeBasedCacheEvictionConfig(
           maxAgeMs: 259200000, // 3 days
         ),
        now: () => mockTime,
      );

      final dio2 = Dio(
        BaseOptions(baseUrl: 'https://example.com'),
      )
        ..httpClientAdapter = adapter2
        ..interceptors.add(cacheInterceptor);

      await dio2.get<Map<String, dynamic>>('/products');
      expect(adapter2.callsFor('GET /products'), 1);

      final cachedResponse =
          await dio2.get<Map<String, dynamic>>('/products');
      expect(cachedResponse.extra['fromCache'], isTrue);
      expect(adapter2.callsFor('GET /products'), 1);

      mockTime = now.add(const Duration(days: 4));

      final secondResponse =
          await dio2.get<Map<String, dynamic>>('/products');
      expect(secondResponse.extra['fromCache'], isNull);
      expect(adapter2.callsFor('GET /products'), 2);
    });
  });

  group('matchesPathPattern', () {
    test('matches path parameter segments', () {
      expect(
        matchesPathPattern(
          pathPattern: '/products/:id',
          path: '/products/42',
        ),
        isTrue,
      );
      expect(
        matchesPathPattern(
          pathPattern: '/products/:id',
          path: '/products',
        ),
        isFalse,
      );
    });
  });
}

ResponseBody _jsonResponse(final Object? body) {
  return ResponseBody.fromString(
    jsonEncode(body),
    200,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );
}

final class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter({
    required final Map<String, ResponseBody Function(RequestOptions)> handlers,
  }) : _handlers = handlers;

  final Map<String, ResponseBody Function(RequestOptions)> _handlers;
  final Map<String, int> _callCounts = <String, int>{};

  int callsFor(final String requestKey) => _callCounts[requestKey] ?? 0;

  @override
  Future<ResponseBody> fetch(
    final RequestOptions options,
    final Stream<Uint8List>? requestStream,
    final Future<void>? cancelFuture,
  ) async {
    final requestKey = _requestKey(options);
    _callCounts.update(
      requestKey,
      (final currentCount) => currentCount + 1,
      ifAbsent: () => 1,
    );

    final handler = _handlers[requestKey];
    if (handler == null) {
      return ResponseBody.fromString(
        jsonEncode(<String, String>{'message': 'Not found'}),
        404,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }

    return handler(options);
  }

  @override
  void close({final bool force = false}) {}

  String _requestKey(final RequestOptions options) {
    final uri = options.uri;
    final query = uri.hasQuery ? '?${uri.query}' : '';
    return '${options.method.toUpperCase()} ${uri.path}$query';
  }
}
