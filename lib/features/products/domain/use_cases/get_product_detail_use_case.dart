import 'package:flutter_template/features/products/domain/repositories/products_repository.dart';
import 'package:flutter_template/features/products/entity/product.dart';

class GetProductDetailUseCase {
  const GetProductDetailUseCase(this._repository);

  final ProductsRepository _repository;

  Future<GetProductDetailResult> call(final int id) async {
    final result = await _repository.getProductById(id);
    return GetProductDetailSuccess(result);
  }
}

sealed class GetProductDetailResult {
  const GetProductDetailResult();
}

final class GetProductDetailSuccess extends GetProductDetailResult {
  const GetProductDetailSuccess(this.product);
  final Product product;
}

final class GetProductDetailNotFound extends GetProductDetailResult {
  const GetProductDetailNotFound();
}

final class GetProductDetailNetworkError extends GetProductDetailResult {
  const GetProductDetailNetworkError();
}

final class GetProductDetailUnknownError extends GetProductDetailResult {
  const GetProductDetailUnknownError();
}
