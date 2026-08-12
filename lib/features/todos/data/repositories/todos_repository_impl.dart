import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/data/data_sources/todos_remote_data_source.dart';
import 'package:flutter_template/features/todos/data/mappers/todo_mapper.dart';
import 'package:flutter_template/features/todos/domain/repositories/todos_repository.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';

final todosRepositoryProvider = Provider.autoDispose<TodosRepository>(
  (ref) => TodosRepositoryImpl(
    remoteDataSource: ref.watch(todosRemoteDataSourceProvider),
    mapper: ref.watch(todoMapperProvider),
  ),
);

/// [TodosRepository] concreto: pide DTOs a [TodosRemoteDataSource]
/// y los mapea a entidades con [TodoMapper].
class TodosRepositoryImpl implements TodosRepository {
  const TodosRepositoryImpl({
    required final TodosRemoteDataSource remoteDataSource,
    required final TodoMapper mapper,
  }) : _remoteDataSource = remoteDataSource,
       _mapper = mapper;

  final TodosRemoteDataSource _remoteDataSource;
  final TodoMapper _mapper;

  @override
  Future<List<Todo>> getTodos({final int limit = 20}) async {
    final dtos = await _remoteDataSource.getTodos(limit: limit);
    return _mapper.toEntities(dtos);
  }
}
