import 'package:flutter_template/features/todos/entity/todo.dart';

/// Contrato de dominio — la implementación vive en `data/repositories/`.
abstract class TodosRepository {
  Future<List<Todo>> getTodos({final int limit = 20});
}
