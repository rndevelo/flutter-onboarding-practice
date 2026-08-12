import 'package:flutter_template/features/products/entity/product.dart';

/// Domain contract — implementations live in `data/`.
abstract class ProductsRepository {
  Future<List<Product>> getProducts({final int limit = 20});

  Future<Product> getProductById(final int id);
}
