import 'package:dio/dio.dart';
import 'package:flutter_template/features/todos/domain/repositories/todos_repository.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';

/// Obtiene la lista de tareas y convierte los fallos de la capa de datos (p.ej. [DioException])
/// en un [GetTodosResult] tipado — a presentación nunca le llega una excepción cruda.
class GetTodosUseCase {
  const GetTodosUseCase(this._todosRepository);

  final TodosRepository _todosRepository;

  Future<GetTodosResult> call({final int limit = 20}) async {
    try {
      final result = await _todosRepository.getTodos(limit: limit);
      return GetTodosSuccess(result);
    } on DioException {
      return const GetTodosNetworkError();
    } on Exception {
      return const GetTodosUnknownError();
    }
  }
}

/// Resultado de [GetTodosUseCase.call] — el controller lo resuelve con un switch exhaustivo.
sealed class GetTodosResult {
  const GetTodosResult();
}

final class GetTodosSuccess extends GetTodosResult {
  const GetTodosSuccess(this.todos);
  final List<Todo> todos;
}

final class GetTodosNetworkError extends GetTodosResult {
  const GetTodosNetworkError();
}

final class GetTodosUnknownError extends GetTodosResult {
  const GetTodosUnknownError();
}
