import 'package:flutter/material.dart';
import 'package:flutter_template/core/logger/logger.dart';

class AppRouterObserver extends NavigatorObserver {
  @override
  void didPush(final Route<dynamic> route, final Route<dynamic>? previousRoute) {
    logger.d(
      'GoRouter: push → ${route.settings.name} '
      '(from: ${previousRoute?.settings.name ?? 'none'})',
    );
  }

  @override
  void didPop(final Route<dynamic> route, final Route<dynamic>? previousRoute) {
    logger.d(
      'GoRouter: pop ← ${route.settings.name} '
      '(back to: ${previousRoute?.settings.name ?? 'none'})',
    );
  }

  @override
  void didReplace({
    final Route<dynamic>? newRoute,
    final Route<dynamic>? oldRoute,
  }) {
    logger.d(
      'GoRouter: replace ${oldRoute?.settings.name} → ${newRoute?.settings.name}',
    );
  }

  @override
  void didRemove(final Route<dynamic> route, final Route<dynamic>? previousRoute) {
    logger.d(
      'GoRouter: remove ${route.settings.name} '
      '(previous: ${previousRoute?.settings.name ?? 'none'})',
    );
  }
}
