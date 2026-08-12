import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/data/dto/todo_dto.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';

final todoMapperProvider = Provider.autoDispose<TodoMapper>(
  (ref) => const TodoMapper(),
);

/// Traduce los DTOs de transporte a la entidad de dominio.
class TodoMapper {
  const TodoMapper();

  Todo toEntity(final TodoDto dto) {
    return Todo(
      id: dto.id,
      title: dto.todo,
      completed: dto.completed,
    );
  }

  List<Todo> toEntities(final Iterable<TodoDto> dtos) => dtos.map(toEntity).toList(growable: false);
}
