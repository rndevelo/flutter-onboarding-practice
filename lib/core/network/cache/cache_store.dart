final class CachedResponse {
  const CachedResponse({
    required this.key,
    required this.endpointId,
    required this.data,
    required this.expiresAt,
    required this.headers,
    required this.statusCode,
    required this.statusMessage,
  });

  final String key;
  final String endpointId;
  final Object? data;
  final DateTime expiresAt;
  final Map<String, List<String>> headers;
  final int? statusCode;
  final String? statusMessage;
}

abstract interface class ResponseCacheStore {
  Future<CachedResponse?> get(final String key);

  Future<void> save(final CachedResponse response);

  Future<void> remove(final String key);

  Future<void> removeByEndpointIds(final Set<String> endpointIds);

  Future<void> removeOlderThan(final DateTime cutoffTime);
}

final class InMemoryResponseCacheStore implements ResponseCacheStore {
  final Map<String, CachedResponse> _responses = <String, CachedResponse>{};

  @override
  Future<CachedResponse?> get(final String key) async => _responses[key];

  @override
  Future<void> save(final CachedResponse response) async {
    _responses[response.key] = response;
  }

  @override
  Future<void> remove(final String key) async {
    _responses.remove(key);
  }

  @override
  Future<void> removeByEndpointIds(final Set<String> endpointIds) async {
    _responses.removeWhere(
      (final _, final response) => endpointIds.contains(response.endpointId),
    );
  }

  @override
  Future<void> removeOlderThan(final DateTime cutoffTime) async {
    _responses.removeWhere(
      (final _, final response) => response.expiresAt.isBefore(cutoffTime),
    );
  }
}
