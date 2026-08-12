import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

@freezed
abstract class ProductDto with _$ProductDto {
  const factory ProductDto({
    required final int id,
    required final String title,
    required final String description,
    required final num price,
    final String? thumbnail,
    final String? category,
    final String? brand,
  }) = _ProductDto;

  factory ProductDto.fromJson(final Map<String, dynamic> json) => _$ProductDtoFromJson(json);
}
