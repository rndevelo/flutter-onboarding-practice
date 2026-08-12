import 'package:dio/dio.dart';
import 'package:flutter_template/features/todos/domain/repositories/todos_repository.dart';
import 'package:flutter_template/features/todos/domain/use_cases/get_todos_use_case.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTodosRepository extends Mock implements TodosRepository {}

void main() {
  late _MockTodosRepository repository;
  late GetTodosUseCase useCase;

  setUp(() {
    repository = _MockTodosRepository();
    useCase = GetTodosUseCase(repository);
  });

  test('devuelve Success con la lista cuando el repositorio responde', () async {
    // Arrange
    const todos = [Todo(id: 1, title: 'Aprender Flutter', completed: false)];
    when(() => repository.getTodos(limit: any(named: 'limit'))).thenAnswer((_) async => todos);

    // Act
    final result = await useCase();

    // Assert
    expect(result, isA<GetTodosSuccess>());
    expect((result as GetTodosSuccess).todos, todos);
  });

  test('devuelve NetworkError cuando el repositorio lanza DioException', () async {
    // Arrange
    when(
      () => repository.getTodos(limit: any(named: 'limit')),
    ).thenThrow(DioException(requestOptions: RequestOptions(path: '/todos')));

    // Act
    final result = await useCase();

    // Assert
    expect(result, isA<GetTodosNetworkError>());
  });

  test('devuelve UnknownError cuando el repositorio lanza una excepcion no controlada', () async {
    // Arrange
    when(() => repository.getTodos(limit: any(named: 'limit'))).thenThrow(Exception('boom'));

    // Act
    final result = await useCase();

    // Assert
    expect(result, isA<GetTodosUnknownError>());
  });
}
