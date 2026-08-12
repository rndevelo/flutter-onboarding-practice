import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/domain/use_cases/get_todos_use_case.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';
import 'package:flutter_template/features/todos/providers/todos_providers.dart';

final todosListControllerProvider = AsyncNotifierProvider.autoDispose<TodosListController, TodosListData>(
  TodosListController.new,
);

/// Contenedor del estado de pantalla para la lista de tareas — un [AsyncNotifier] por pantalla,
/// que se destruye (`autoDispose`) cuando nadie lo está observando.
class TodosListController extends AsyncNotifier<TodosListData> {
  @override
  Future<TodosListData> build() async {
    final useCase = ref.watch(getTodosUseCaseProvider);
    return _load(useCase);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final useCase = ref.read(getTodosUseCaseProvider);
    final next = await _load(useCase);
    if (!ref.mounted) return;
    state = AsyncValue.data(next);
  }

  Future<TodosListData> _load(final GetTodosUseCase useCase) async {
    final result = await useCase();
    return switch (result) {
      GetTodosSuccess(:final todos) => TodosListData(todos: todos, hasError: false),
      GetTodosNetworkError() => const TodosListData(todos: [], hasError: true),
      GetTodosUnknownError() => const TodosListData(todos: [], hasError: true),
    };
  }
}

/// Estado de UI inmutable para `TodosListPage` — nunca el DTO ni la lista de entidades a pelo.
@immutable
class TodosListData {
  const TodosListData({required this.todos, required this.hasError});

  final List<Todo> todos;
  final bool hasError;
}
