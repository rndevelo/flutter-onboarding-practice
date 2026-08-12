# Tutorial: tu primera feature, paso a paso

> Vas a construir la feature **`todos`** completa: una lista de tareas leída de la API pública [DummyJSON](https://dummyjson.com/todos), desde la entidad hasta la pantalla. Es el mismo viaje que la feature `products`, pero tecleado por ti.
> Tiempo estimado: medio día — un día. Requisito: entorno funcionando ([`GETTING_STARTED.md`](GETTING_STARTED.md)) y `ARCHITECTURE.md` leído.
>
> 💡 **Cómo usar la IA aquí:** el modo correcto es *teclear tú y preguntar cuando algo no encaje* («¿por qué el DTO no puede vivir en domain?»). El modo incorrecto es pedirle la feature entera y pegarla: aprenderías a pegar. Al final del tutorial te contamos cómo se haría CON la IA, que es como trabajarás después.

La API: `GET https://dummyjson.com/todos?limit=20` devuelve

```json
{ "todos": [ { "id": 1, "todo": "Do something nice", "completed": true, "userId": 26 } ], "total": 254 }
```

**Orden de construcción: de dentro hacia fuera** — entidad → dominio → datos → wiring → presentación. Así cada capa solo depende de lo que ya existe.

---

## Paso 1 — La entidad (`entity/`)

`lib/features/todos/entity/todo.dart` — el modelo de NEGOCIO. Dart puro: sin JSON, sin Flutter. Fíjate: la API llama `todo` al texto; nosotros lo llamamos `title` porque la entidad usa NUESTRO vocabulario, no el de la API.

```dart
import 'package:flutter/foundation.dart';

@immutable
class Todo {
  const Todo({required this.id, required this.title, required this.completed});

  final int id;
  final String title;
  final bool completed;
}
```

## Paso 2 — El contrato del repositorio (`domain/repositories/`)

`lib/features/todos/domain/repositories/todos_repository.dart` — QUÉ se puede pedir, sin decir de dónde sale. Devuelve entidades, jamás DTOs.

```dart
import 'package:flutter_template/features/todos/entity/todo.dart';

abstract class TodosRepository {
  Future<List<Todo>> getTodos({final int limit});
}
```

## Paso 3 — El use case y su Result (`domain/use_cases/`)

`lib/features/todos/domain/use_cases/get_todos_use_case.dart`. Una acción de negocio = una clase con `call()`. Devuelve un **sealed Result** y captura las excepciones de la capa de datos: **a presentación nunca le llega una excepción**.

```dart
import 'package:dio/dio.dart';
import 'package:flutter_template/features/todos/domain/repositories/todos_repository.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';

class GetTodosUseCase {
  const GetTodosUseCase(this._repository);

  final TodosRepository _repository;

  Future<GetTodosResult> call({final int limit = 20}) async {
    try {
      final todos = await _repository.getTodos(limit: limit);
      return GetTodosSuccess(todos);
    } on DioException {
      return const GetTodosNetworkError();
    } on Exception {
      return const GetTodosUnknownError();
    }
  }
}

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
```

> Nota honesta: el `GetProductsUseCase` de ejemplo no tiene este try/catch — es deuda conocida de la plantilla (§9 de ARCHITECTURE). El patrón bueno es este.

## Paso 4 — Los DTOs (`data/dto/`)

Los DTOs copian la forma EXACTA del JSON (por eso el campo se llama `todo`, no `title`). Freezed + json_serializable generan el `fromJson`.

`lib/features/todos/data/dto/todo_dto.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo_dto.freezed.dart';
part 'todo_dto.g.dart';

@freezed
abstract class TodoDto with _$TodoDto {
  const factory TodoDto({
    required final int id,
    required final String todo,
    required final bool completed,
    final int? userId,
  }) = _TodoDto;

  factory TodoDto.fromJson(final Map<String, dynamic> json) => _$TodoDtoFromJson(json);
}
```

`lib/features/todos/data/dto/todos_response_dto.dart` (la respuesta viene envuelta):

```dart
import 'package:flutter_template/features/todos/data/dto/todo_dto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'todos_response_dto.freezed.dart';
part 'todos_response_dto.g.dart';

@freezed
abstract class TodosResponseDto with _$TodosResponseDto {
  const factory TodosResponseDto({
    required final List<TodoDto> todos,
    final int? total,
  }) = _TodosResponseDto;

  factory TodosResponseDto.fromJson(final Map<String, dynamic> json) => _$TodosResponseDtoFromJson(json);
}
```

**Ahora genera el código**: `make codegen`. Hasta que no lo hagas, el analizador se quejará de los `part` — es normal.

💡 *Con IA:* generar un DTO desde un JSON de ejemplo es EL caso perfecto para pedírselo («hazme el DTO Freezed de este JSON siguiendo el estilo de `product_dto.dart`»). Revisa que use `@freezed` y los mismos imports que los existentes.

## Paso 5 — El mapper (`data/mappers/`)

`lib/features/todos/data/mappers/todo_mapper.dart` — la aduana entre API y negocio. Aquí `todo` se convierte en `title`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/data/dto/todo_dto.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';

final todoMapperProvider = Provider.autoDispose<TodoMapper>((ref) => const TodoMapper());

class TodoMapper {
  const TodoMapper();

  Todo toEntity(final TodoDto dto) => Todo(id: dto.id, title: dto.todo, completed: dto.completed);

  List<Todo> toEntities(final List<TodoDto> dtos) => dtos.map(toEntity).toList(growable: false);
}
```

## Paso 6 — El data source (`data/data_sources/`)

`lib/features/todos/data/data_sources/todos_remote_data_source.dart` — el único que habla HTTP. Contrato + implementación con el `Dio` del provider global:

```dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/network/dio_provider.dart';
import 'package:flutter_template/features/todos/data/dto/todo_dto.dart';
import 'package:flutter_template/features/todos/data/dto/todos_response_dto.dart';

final todosRemoteDataSourceProvider = Provider.autoDispose<TodosRemoteDataSource>(
  (ref) => DioTodosRemoteDataSource(ref.watch(dioProvider)),
);

/// Remote data source. Speaks DTOs only — never domain entities.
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
```

## Paso 7 — La implementación del repositorio (`data/repositories/`)

`lib/features/todos/data/repositories/todos_repository_impl.dart` — une data source + mapper y cumple el contrato de domain:

```dart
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
```

## Paso 8 — El wiring de DI (`providers/`)

`lib/features/todos/providers/todos_providers.dart` — casa el use case con su repositorio:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/data/repositories/todos_repository_impl.dart';
import 'package:flutter_template/features/todos/domain/use_cases/get_todos_use_case.dart';

final getTodosUseCaseProvider = Provider.autoDispose<GetTodosUseCase>(
  (ref) => GetTodosUseCase(ref.watch(todosRepositoryProvider)),
);
```

Párate un segundo: acabas de cerrar el grafo `dio → dataSource → repositorio → useCase`. Ningún `new` manual, ningún singleton: todo sustituible en tests.

## Paso 9 — El controller (`presentation/controllers/`)

`lib/features/todos/presentation/controllers/todos_list_controller.dart` — un `AsyncNotifier` por pantalla. El `switch` sobre el Result es exhaustivo: si mañana añades una variante, el compilador te perseguirá hasta que la trates.

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/domain/use_cases/get_todos_use_case.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';
import 'package:flutter_template/features/todos/providers/todos_providers.dart';

final todosListControllerProvider = AsyncNotifierProvider.autoDispose<TodosListController, TodosListData>(
  TodosListController.new,
);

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

@immutable
class TodosListData {
  const TodosListData({required this.todos, required this.hasError});

  final List<Todo> todos;
  final bool hasError;
}
```

## Paso 10 — La página (`presentation/pages/`)

`lib/features/todos/presentation/pages/todos_list_page.dart`. Regla sagrada: **pinta los tres estados** de `AsyncValue`. (No importes widgets de `products/` — son de esa feature; si un widget merece compartirse, se promociona a `core/`.)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/presentation/controllers/todos_list_controller.dart';

class TodosListPage extends ConsumerWidget {
  const TodosListPage({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final state = ref.watch(todosListControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Todos')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        data: (data) {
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
              itemBuilder: (context, index) {
                final todo = data.todos[index];
                return CheckboxListTile(
                  value: todo.completed,
                  onChanged: null, // solo lectura, de momento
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
```

## Paso 11 — Las rutas y el registro en el router

`lib/features/todos/presentation/routes/todos_routes.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/presentation/pages/todos_list_page.dart';
import 'package:go_router/go_router.dart';

const String todosPath = '/todos';

final todosRoutesProvider = Provider<List<RouteBase>>((ref) {
  return [
    GoRoute(
      path: todosPath,
      builder: (context, state) => const TodosListPage(),
    ),
  ];
});
```

Y regístralas en `lib/core/router/app_router.dart` (es el ÚNICO archivo de fuera de tu feature que tocas):

```dart
routes: [
  ...ref.watch(productsRoutesProvider),
  ...ref.watch(todosRoutesProvider),
],
```

Crea también el barrel `lib/features/todos/todos.dart` exportando lo público (mira `products.dart` de referencia).

## Paso 12 — Verifica

```bash
make codegen          # si no lo habías vuelto a correr
flutter analyze       # CERO issues
make run-dev
```

Navega a la pantalla: cambia temporalmente `initialLocation` a `todosPath` en `app_router.dart` (o navega con `context.go(todosPath)` desde un botón). Deberías ver la lista de tareas de DummyJSON con sus checkboxes. Tira de *pull-to-refresh* y verás el loading → data otra vez.

**Remate obligatorio:** los tests del use case y del controller — están explicados con este mismo código en [`TESTING.md`](TESTING.md).

---

## Epílogo: cómo se hace esto CON la IA

Ahora que has tecleado la feature entera, ya sabes evaluar lo que la IA produce. El flujo real del equipo para la próxima:

1. Pídele: *«Crea la feature `<nombre>` siguiendo `docs/ARCHITECTURE.md` §8 y calcando la estructura de `features/todos`. La API es `<endpoint>` y este es un JSON de ejemplo: …»*.
2. **Revisa el diff como si fuera la PR de un compañero**: ¿respeta las capas? ¿el use case captura excepciones? ¿los tres estados de la UI? ¿tests incluidos?
3. `flutter analyze` + tests en verde, y de ahí a la PR.

La IA te ahorra el 80 % del tecleo; el criterio que acabas de ganar con este tutorial es lo que te permite firmar el otro 20 %. Más en [`IA.md`](IA.md).
