/// Re-exports of global providers used during app composition.
///
/// Keeping a single import surface makes it easy to override providers in
/// tests via `ProviderScope(overrides: [...])`.
library;

export 'package:flutter_template/core/network/dio_provider.dart';
export 'package:flutter_template/core/router/app_router.dart';
