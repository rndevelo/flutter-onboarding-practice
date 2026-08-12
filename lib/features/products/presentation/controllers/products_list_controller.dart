import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/products/domain/use_cases/get_products_use_case.dart';
import 'package:flutter_template/features/products/entity/product.dart';
import 'package:flutter_template/features/products/providers/products_providers.dart';

final productsListControllerProvider = AsyncNotifierProvider.autoDispose<ProductsListController, ProductsListData>(
  ProductsListController.new,
);

class ProductsListController extends AsyncNotifier<ProductsListData> {
  @override
  Future<ProductsListData> build() async {
    final useCase = ref.watch(getProductsUseCaseProvider);
    return _load(useCase);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final useCase = ref.read(getProductsUseCaseProvider);
    final next = await _load(useCase);
    if (!ref.mounted) return;
    state = AsyncValue.data(next);
  }

  Future<ProductsListData> _load(final GetProductsUseCase useCase) async {
    final result = await useCase();
    return switch (result) {
      GetProductsSuccess(:final products) => ProductsListData(products: products, hasError: false),
      GetProductsNetworkError() => const ProductsListData(products: [], hasError: true),
      GetProductsUnknownError() => const ProductsListData(products: [], hasError: true),
    };
  }
}

@immutable
class ProductsListData {
  const ProductsListData({required this.products, required this.hasError});

  final List<Product> products;
  final bool hasError;

  @override
  bool operator ==(final Object other) =>
      identical(this, other) ||
      other is ProductsListData &&
          runtimeType == other.runtimeType &&
          products == other.products &&
          hasError == other.hasError;

  @override
  int get hashCode => products.hashCode ^ hasError.hashCode;
}
