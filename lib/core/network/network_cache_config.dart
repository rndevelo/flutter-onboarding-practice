import 'package:flutter_template/core/network/cache/cache_eviction_strategy.dart';
import 'package:flutter_template/core/network/cache/cacheable_endpoint.dart';

abstract final class NetworkCacheConfig {
  // 1 day in milliseconds: 24 * 60 * 60 * 1000 = 86,400,000
  static const int _oneDayMs = 86400000;

  static const List<CacheableEndpoint> cacheableEndpoints =
      <CacheableEndpoint>[
    CacheableEndpoint(
      id: 'products-list',
      pathPattern: '/products',
    ),
    CacheableEndpoint(
      id: 'product-detail',
      pathPattern: '/products/:id',
    ),
  ];

  static const CacheEvictionStrategy evictionStrategy =
      RuleBasedCacheEvictionStrategy(
    <CacheEvictionRule>[
      CacheEvictionRule(
        pathPattern: '/products',
        methods: <String>{'POST'},
        targetEndpointIds: <String>{'products-list'},
      ),
      CacheEvictionRule(
        pathPattern: '/products/:id',
        methods: <String>{'PUT', 'PATCH', 'DELETE'},
        targetEndpointIds: <String>{
          'products-list',
          'product-detail',
        },
      ),
    ],
  );

  /// Time-based cache eviction: removes entries older than 1 day
  static const TimeBasedCacheEvictionConfig timeBasedEvictionConfig =
      TimeBasedCacheEvictionConfig(maxAgeMs: _oneDayMs);
}
