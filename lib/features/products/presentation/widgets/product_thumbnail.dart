import 'package:flutter/material.dart';

/// Image with safe fallback for null URLs / load errors.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({
    required this.url,
    this.size = 64,
    this.borderRadius = 12,
    super.key,
  });

  final String? url;
  final double size;
  final double borderRadius;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(Icons.image_outlined, color: theme.colorScheme.outline),
    );

    if (url == null || url!.isEmpty) {
      return Semantics(label: 'No image', child: placeholder);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
        loadingBuilder: (final context, final child, final progress) {
          if (progress == null) return child;
          return SizedBox(
            width: size,
            height: size,
            child: const Center(
              child: CircularProgressIndicator.adaptive(strokeWidth: 2),
            ),
          );
        },
      ),
    );
  }
}
