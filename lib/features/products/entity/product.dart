import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required final int id,
    required final String title,
    required final String description,
    required final double price,
    final String? thumbnailUrl,
    final String? category,
    final String? brand,
  }) = _Product;
}
