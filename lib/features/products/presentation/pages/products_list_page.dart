import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/theme/app_spacing.dart';
import 'package:flutter_template/features/products/entity/product.dart';
import 'package:flutter_template/features/products/presentation/controllers/products_list_controller.dart';
import 'package:flutter_template/features/products/presentation/routes/products_routes.dart';
import 'package:flutter_template/features/products/presentation/widgets/app_empty_view.dart';
import 'package:flutter_template/features/products/presentation/widgets/app_error_view.dart';
import 'package:flutter_template/features/products/presentation/widgets/app_loading_view.dart';
import 'package:flutter_template/features/products/presentation/widgets/app_scaffold.dart';
import 'package:flutter_template/features/products/presentation/widgets/product_card.dart';
import 'package:go_router/go_router.dart';

class ProductsListPage extends ConsumerWidget {
  const ProductsListPage({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final asyncState = ref.watch(productsListControllerProvider);
    final controller = ref.read(productsListControllerProvider.notifier);

    return AppScaffold(
      appBar: AppBar(title: const Text('Products')),
      body: asyncState.when(
        loading: () => const AppLoadingView(),
        error: (final e, _) => AppErrorView(message: e.toString(), onRetry: controller.refresh),
        data: (final data) => _ProductsListBody(
          data: data,
          onRefresh: controller.refresh,
          onProductTap: (final product) => context.go(productDetail(product.id)),
        ),
      ),
    );
  }
}

class _ProductsListBody extends StatelessWidget {
  const _ProductsListBody({
    required this.data,
    required this.onRefresh,
    required this.onProductTap,
  });

  final ProductsListData data;
  final Future<void> Function() onRefresh;
  final void Function(Product product) onProductTap;

  @override
  Widget build(final BuildContext context) {
    if (data.hasError) {
      return AppErrorView(
        message: 'An error occurred',
        onRetry: onRefresh,
      );
    }

    if (data.products.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: const [SizedBox(height: 240, child: AppEmptyView())],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: data.products.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, final index) {
          final product = data.products[index];
          return ProductCard(
            product: product,
            onTap: () => onProductTap(product),
          );
        },
      ),
    );
  }
}
