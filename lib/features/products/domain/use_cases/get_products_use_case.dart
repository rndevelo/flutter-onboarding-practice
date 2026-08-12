import 'package:flutter_template/features/products/domain/repositories/products_repository.dart';
import 'package:flutter_template/features/products/entity/product.dart';

class GetProductsUseCase {
  const GetProductsUseCase(this._repository);

  final ProductsRepository _repository;

  Future<GetProductsResult> call({final int limit = 20}) async {
    final result = await _repository.getProducts(limit: limit);
    return GetProductsSuccess(result);
  }
}


sealed class GetProductsResult {
  const GetProductsResult();
}

final class GetProductsSuccess extends GetProductsResult {
  const GetProductsSuccess(this.products);
  final List<Product> products;
}

final class GetProductsNetworkError extends GetProductsResult {
  const GetProductsNetworkError();
}

final class GetProductsUnknownError extends GetProductsResult {
  const GetProductsUnknownError();
}
