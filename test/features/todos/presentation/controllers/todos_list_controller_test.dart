import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/domain/repositories/todos_repository.dart';
import 'package:flutter_template/features/todos/domain/use_cases/get_todos_use_case.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';
import 'package:flutter_template/features/todos/presentation/controllers/todos_list_controller.dart';
import 'package:flutter_template/features/todos/providers/todos_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTodosRepository extends Mock implements TodosRepository {}

void main() {
  late _MockTodosRepository repository;

  setUp(() {
    repository = _MockTodosRepository();
  });

  test('expone los todos cuando el use case devuelve Success', () async {
    // Arrange: use case real, repositorio mockeado, provider overrideado
    when(
      () => repository.getTodos(limit: any(named: 'limit')),
    ).thenAnswer((_) async => const [Todo(id: 1, title: 'Test', completed: true)]);

    final container = ProviderContainer(
      overrides: [getTodosUseCaseProvider.overrideWithValue(GetTodosUseCase(repository))],
    );
    addTearDown(container.dispose);

    // El provider es autoDispose: mantenemos una escucha viva durante el test
    final subscription = container.listen(todosListControllerProvider, (_, _) {});
    addTearDown(subscription.close);

    // Act: espera a que build() termine
    final data = await container.read(todosListControllerProvider.future);

    // Assert
    expect(data.hasError, isFalse);
    expect(data.todos, hasLength(1));
    expect(data.todos.first.title, 'Test');
  });

  test('expone hasError cuando el use case devuelve NetworkError', () async {
    // Arrange
    when(
      () => repository.getTodos(limit: any(named: 'limit')),
    ).thenThrow(DioException(requestOptions: RequestOptions(path: '/todos')));

    final container = ProviderContainer(
      overrides: [getTodosUseCaseProvider.overrideWithValue(GetTodosUseCase(repository))],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(todosListControllerProvider, (_, _) {});
    addTearDown(subscription.close);

    // Act
    final data = await container.read(todosListControllerProvider.future);

    // Assert
    expect(data.hasError, isTrue);
    expect(data.todos, isEmpty);
  });
}
