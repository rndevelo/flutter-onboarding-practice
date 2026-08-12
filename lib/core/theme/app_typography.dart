import 'package:flutter/material.dart';

/// Typography helpers. We rely on Material 3 defaults but expose a small
/// helper so feature widgets do not hardcode styles.
class AppTypography {
  const AppTypography._();

  static TextTheme textTheme(final ColorScheme scheme) {
    final base = Typography.material2021().black;
    return base.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
  }
}
