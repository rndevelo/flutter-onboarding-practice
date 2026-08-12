import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/products/domain/use_cases/get_product_detail_use_case.dart';
import 'package:flutter_template/features/products/entity/product.dart';
import 'package:flutter_template/features/products/providers/products_providers.dart';

final productDetailControllerProvider = AsyncNotifierProvider.autoDispose.family<ProductDetailController, Product?, int>(
  ProductDetailController.new,
);

class ProductDetailController extends AsyncNotifier<Product?> {
  ProductDetailController(this._id);

  final int _id;

  @override
  Future<Product?> build() => _load(_id);

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final next = await _load(_id);
    if (!ref.mounted) return;
    state = AsyncValue.data(next);
  }

  Future<Product?> _load(final int productId) async {
    final result = await ref.read(getProductDetailUseCaseProvider).call(productId);
    return switch (result) {
      GetProductDetailSuccess(:final product) => product,
      GetProductDetailNotFound() => null,
      GetProductDetailNetworkError() => null,
      GetProductDetailUnknownError() => null,
    };
  }
}
