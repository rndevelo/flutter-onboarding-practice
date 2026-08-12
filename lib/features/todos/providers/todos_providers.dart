import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/data/repositories/todos_repository_impl.dart';
import 'package:flutter_template/features/todos/domain/use_cases/get_todos_use_case.dart';

/// Cableado de DI de la feature todos — cierra la cadena `repositorio -> use case`.
final getTodosUseCaseProvider = Provider.autoDispose<GetTodosUseCase>(
  (ref) => GetTodosUseCase(ref.watch(todosRepositoryProvider)),
);
