import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/network/dio_provider.dart';
import 'package:flutter_template/features/products/data/dto/product_dto.dart';
import 'package:flutter_template/features/products/data/dto/products_response_dto.dart';

final productsRemoteDataSourceProvider = Provider.autoDispose<ProductsRemoteDataSource>(
  (ref) => DioProductsRemoteDataSource(ref.watch(dioProvider)),
);

/// Remote data source. Speaks DTOs only — never domain entities.
abstract class ProductsRemoteDataSource {
  Future<List<ProductDto>> getProducts({final int limit});

  Future<ProductDto> getProductById(final int id);
}

class DioProductsRemoteDataSource implements ProductsRemoteDataSource {
  const DioProductsRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<ProductDto>> getProducts({final int limit = 20}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products',
      queryParameters: {'limit': limit},
    );
    final body = response.data ?? const <String, dynamic>{};
    return ProductsResponseDto.fromJson(body).products;
  }

  @override
  Future<ProductDto> getProductById(final int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/products/$id');
    final body = response.data;
    if (body == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message: 'Empty response body for product $id',
      );
    }
    return ProductDto.fromJson(body);
  }
}
