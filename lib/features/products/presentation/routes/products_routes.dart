import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/products/presentation/pages/product_detail_page.dart';
import 'package:flutter_template/features/products/presentation/pages/products_list_page.dart';
import 'package:go_router/go_router.dart';

const String productsPath = '/products';
const String productDetailPath = '/products/:id';
String productDetail(final int id) => '/products/$id';

final productsRoutesProvider = Provider<List<RouteBase>>((ref) {
  return [
    GoRoute(
      path: productsPath,
      builder: (context, state) => const ProductsListPage(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) {
            final raw = state.pathParameters['id'];
            final id = int.tryParse(raw ?? '');
            if (id == null) {
              return const _InvalidProductIdPage(message: 'Invalid product id.');
            }
            return ProductDetailPage(productId: id);
          },
        ),
      ],
    ),
  ];
});

class _InvalidProductIdPage extends StatelessWidget {
  const _InvalidProductIdPage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text(message)),
    );
  }
}
