import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/theme/app_spacing.dart';
import 'package:flutter_template/features/products/entity/product.dart';
import 'package:flutter_template/features/products/presentation/controllers/product_detail_controller.dart';
import 'package:flutter_template/features/products/presentation/widgets/app_error_view.dart';
import 'package:flutter_template/features/products/presentation/widgets/app_loading_view.dart';
import 'package:flutter_template/features/products/presentation/widgets/app_scaffold.dart';
import 'package:flutter_template/features/products/presentation/widgets/product_price_text.dart';
import 'package:flutter_template/features/products/presentation/widgets/product_thumbnail.dart';

class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({required this.productId, super.key});

  final int productId;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final asyncState = ref.watch(productDetailControllerProvider(productId));
    final controller = ref.read(
      productDetailControllerProvider(productId).notifier,
    );

    return AppScaffold(
      appBar: AppBar(title: const Text('Product')),
      body: asyncState.when(
        loading: () => const AppLoadingView(),
        error: (final e, _) => AppErrorView(message: 'An error occurred', onRetry: controller.refresh),
        data: (final product) => product == null
            ? AppErrorView(
                message: 'An error occurred',
                onRetry: controller.refresh,
              )
            : _ProductDetailContent(
                product: product,
              ),
      ),
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  const _ProductDetailContent({required this.product});

  final Product product;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ProductThumbnail(
              url: product.thumbnailUrl,
              size: 220,
              borderRadius: 20,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(product.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          ProductPriceText(
            price: product.price,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          if (product.brand != null || product.category != null)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (product.brand != null) Chip(label: Text('Brand: ${product.brand}')),
                if (product.category != null) Chip(label: Text('Category: ${product.category}')),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          Text(product.description, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
