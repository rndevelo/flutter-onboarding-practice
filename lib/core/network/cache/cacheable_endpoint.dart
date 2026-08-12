import 'package:dio/dio.dart';

final class CacheableEndpoint {
  const CacheableEndpoint({
    required this.id,
    required this.pathPattern,
    this.method = 'GET',
    this.maxAgeMs = _defaultMaxAgeMs,
  });

  static const int _defaultMaxAgeMs = 86400000; // 1 day in milliseconds

  final String id;
  final String pathPattern;
  final String method;
  final int maxAgeMs;

  bool matches(final RequestOptions request) {
    return request.method.toUpperCase() == method.toUpperCase() &&
        matchesPathPattern(
          pathPattern: pathPattern,
          path: request.path,
        );
  }
}

bool matchesPathPattern({
  required final String pathPattern,
  required final String path,
}) {
  final patternSegments = _segmentsFor(pathPattern);
  final pathSegments = _segmentsFor(path);

  if (patternSegments.length != pathSegments.length) {
    return false;
  }

  for (var index = 0; index < patternSegments.length; index++) {
    final patternSegment = patternSegments[index];
    if (patternSegment == '*' || patternSegment.startsWith(':')) {
      continue;
    }

    if (patternSegment != pathSegments[index]) {
      return false;
    }
  }

  return true;
}

List<String> _segmentsFor(final String rawPath) {
  final normalizedPath = Uri.parse(rawPath).path;
  return normalizedPath.split('/').where((final segment) => segment.isNotEmpty).toList(growable: false);
}
