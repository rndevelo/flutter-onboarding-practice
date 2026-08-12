import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/presentation/pages/todos_list_page.dart';
import 'package:go_router/go_router.dart';

const String todosPath = '/todos';

/// Rutas que aporta la feature todos — se fusionan en `appRouterProvider`.
final todosRoutesProvider = Provider<List<RouteBase>>((ref) {
  return [
    GoRoute(
      path: todosPath,
      builder: (final context, final state) => const TodosListPage(),
    ),
  ];
});
