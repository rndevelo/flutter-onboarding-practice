import 'package:flutter_template/features/products/data/dto/product_dto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'products_response_dto.freezed.dart';
part 'products_response_dto.g.dart';

@freezed
abstract class ProductsResponseDto with _$ProductsResponseDto {
  const factory ProductsResponseDto({
    @Default(<ProductDto>[]) final List<ProductDto> products,
    final int? total,
    final int? skip,
    final int? limit,
  }) = _ProductsResponseDto;

  factory ProductsResponseDto.fromJson(final Map<String, dynamic> json) => _$ProductsResponseDtoFromJson(json);
}
