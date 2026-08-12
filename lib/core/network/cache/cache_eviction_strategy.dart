import 'package:dio/dio.dart';
import 'package:flutter_template/core/network/cache/cacheable_endpoint.dart';

abstract interface class CacheEvictionStrategy {
  const CacheEvictionStrategy();

  Set<String> resolveEndpointIdsToEvict(final RequestOptions request);
}

final class NoOpCacheEvictionStrategy implements CacheEvictionStrategy {
  const NoOpCacheEvictionStrategy();

  @override
  Set<String> resolveEndpointIdsToEvict(final RequestOptions request) => const <String>{};
}

final class CacheEvictionRule {
  const CacheEvictionRule({
    required this.pathPattern,
    required this.targetEndpointIds,
    this.methods = const <String>{'POST', 'PUT', 'PATCH', 'DELETE'},
  });

  final String pathPattern;
  final Set<String> targetEndpointIds;
  final Set<String> methods;

  bool matches(final RequestOptions request) {
    return methods.contains(request.method.toUpperCase()) &&
        matchesPathPattern(
          pathPattern: pathPattern,
          path: request.path,
        );
  }
}

final class RuleBasedCacheEvictionStrategy implements CacheEvictionStrategy {
  const RuleBasedCacheEvictionStrategy(this.rules);

  final List<CacheEvictionRule> rules;

  @override
  Set<String> resolveEndpointIdsToEvict(final RequestOptions request) {
    final endpointIds = <String>{};
    for (final rule in rules) {
      if (rule.matches(request)) {
        endpointIds.addAll(rule.targetEndpointIds);
      }
    }
    return endpointIds;
  }
}

final class TimeBasedCacheEvictionConfig {
  const TimeBasedCacheEvictionConfig({
    required this.maxAgeMs,
    this.now = _defaultNow,
  });

  final int maxAgeMs;
  final DateTime Function() now;

  static DateTime _defaultNow() => DateTime.now();

  DateTime getCutoffTime() =>
      now().subtract(Duration(milliseconds: maxAgeMs));
}
