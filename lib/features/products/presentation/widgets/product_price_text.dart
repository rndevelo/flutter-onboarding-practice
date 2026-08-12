import 'package:flutter/material.dart';

/// Formats a price in a simple, locale-friendly way without pulling
/// `intl`. Replace with a `NumberFormat` when localization is needed.
class ProductPriceText extends StatelessWidget {
  const ProductPriceText({
    required this.price,
    this.currencySymbol = r'$',
    this.style,
    super.key,
  });

  final double price;
  final String currencySymbol;
  final TextStyle? style;

  String _format() {
    final fixed = price.toStringAsFixed(2);
    return '$currencySymbol$fixed';
  }

  @override
  Widget build(final BuildContext context) {
    final effective = style ?? Theme.of(context).textTheme.titleMedium;
    return Text(
      _format(),
      style: effective?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
