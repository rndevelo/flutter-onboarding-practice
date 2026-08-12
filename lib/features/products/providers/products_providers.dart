import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/products/data/repositories/products_repository_impl.dart';
import 'package:flutter_template/features/products/domain/use_cases/get_product_detail_use_case.dart';
import 'package:flutter_template/features/products/domain/use_cases/get_products_use_case.dart';

final getProductsUseCaseProvider = Provider.autoDispose<GetProductsUseCase>(
  (ref) => GetProductsUseCase(ref.watch(productsRepositoryProvider)),
);

final getProductDetailUseCaseProvider = Provider.autoDispose<GetProductDetailUseCase>(
  (ref) => GetProductDetailUseCase(ref.watch(productsRepositoryProvider)),
);
