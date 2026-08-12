import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/products/data/data_sources/products_remote_data_source.dart';
import 'package:flutter_template/features/products/data/mappers/product_mapper.dart';
import 'package:flutter_template/features/products/domain/repositories/products_repository.dart';
import 'package:flutter_template/features/products/entity/product.dart';

final productsRepositoryProvider = Provider.autoDispose<ProductsRepository>(
  (ref) => ProductsRepositoryImpl(
    remoteDataSource: ref.watch(productsRemoteDataSourceProvider),
    mapper: ref.watch(productMapperProvider),
  ),
);

class ProductsRepositoryImpl implements ProductsRepository {
  const ProductsRepositoryImpl({
    required final ProductsRemoteDataSource remoteDataSource,
    required final ProductMapper mapper,
  }) : _remoteDataSource = remoteDataSource,
       _mapper = mapper;

  final ProductsRemoteDataSource _remoteDataSource;
  final ProductMapper _mapper;

  @override
  Future<List<Product>> getProducts({final int limit = 20}) async {
    final dtos = await _remoteDataSource.getProducts(limit: limit);
    return _mapper.toEntities(dtos);
  }

  @override
  Future<Product> getProductById(final int id) async {
    final dto = await _remoteDataSource.getProductById(id);
    return _mapper.toEntity(dto);
  }
}
