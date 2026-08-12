import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/network/dio_provider.dart';
import 'package:flutter_template/features/todos/data/dto/todo_dto.dart';
import 'package:flutter_template/features/todos/data/dto/todos_response_dto.dart';

final todosRemoteDataSourceProvider = Provider.autoDispose<TodosRemoteDataSource>(
  (ref) => DioTodosRemoteDataSource(ref.watch(dioProvider)),
);

/// Data source remoto. Habla solo de DTOs — nunca de entidades de dominio.
abstract class TodosRemoteDataSource {
  Future<List<TodoDto>> getTodos({final int limit});
}

class DioTodosRemoteDataSource implements TodosRemoteDataSource {
  const DioTodosRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<TodoDto>> getTodos({final int limit = 20}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/todos',
      queryParameters: {'limit': limit},
    );
    final body = response.data ?? const <String, dynamic>{};
    return TodosResponseDto.fromJson(body).todos;
  }
}
