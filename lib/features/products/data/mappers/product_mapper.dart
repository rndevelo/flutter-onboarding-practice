import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/products/data/dto/product_dto.dart';
import 'package:flutter_template/features/products/entity/product.dart';

final productMapperProvider = Provider.autoDispose<ProductMapper>(
  (ref) => const ProductMapper(),
);

/// Maps transport DTOs to the domain entity.
class ProductMapper {
  const ProductMapper();

  Product toEntity(final ProductDto dto) {
    return Product(
      id: dto.id,
      title: dto.title,
      description: dto.description,
      price: dto.price.toDouble(),
      thumbnailUrl: dto.thumbnail,
      category: dto.category,
      brand: dto.brand,
    );
  }

  List<Product> toEntities(final Iterable<ProductDto> dtos) => dtos.map(toEntity).toList(growable: false);
}
