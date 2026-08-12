import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/router/app_router_observer.dart';
import 'package:flutter_template/features/products/presentation/routes/products_routes.dart';
import 'package:flutter_template/features/todos/presentation/routes/todos_routes.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: productsPath,
    observers: [AppRouterObserver()],
    routes: [
      ...ref.watch(productsRoutesProvider),
      ...ref.watch(todosRoutesProvider),
    ],
    errorBuilder: (final context, final state) => _InvalidRoutePage(
      message: state.error?.toString() ?? 'Route not found.',
    ),
  );
});

class _InvalidRoutePage extends StatelessWidget {
  const _InvalidRoutePage({required this.message});

  final String message;

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text(message)),
    );
  }
}
