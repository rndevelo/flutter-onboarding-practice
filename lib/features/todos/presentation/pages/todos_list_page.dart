import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/presentation/controllers/todos_list_controller.dart';

/// Pantalla de lista de tareas. Resuelve los tres estados de [AsyncValue] (loading/error/data)
/// — la regla del equipo para cualquier pantalla alimentada por un controller.
class TodosListPage extends ConsumerWidget {
  const TodosListPage({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final state = ref.watch(todosListControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Todos')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (final error, final stackTrace) => Center(child: Text('Error: $error')),
        data: (final data) {
          if (data.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => ref.read(todosListControllerProvider.notifier).refresh(),
                child: const Text('Algo falló. Reintentar'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(todosListControllerProvider.notifier).refresh(),
            child: ListView.builder(
              itemCount: data.todos.length,
              itemBuilder: (final context, final index) {
                final todo = data.todos[index];
                return CheckboxListTile(
                  value: todo.completed,
                  onChanged: null,
                  title: Text(todo.title),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
