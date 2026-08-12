# Testing — cómo probamos aquí

> La regla del equipo es simple: **nada se mergea en rojo** — `flutter analyze` limpio y tests en verde. Este doc te enseña a escribir los dos tests que acompañan a cada feature, con el código de la feature `todos` del [tutorial](TUTORIAL_PRIMERA_FEATURE.md).

## Cómo se ejecutan

```bash
make test                                    # toda la suite
flutter test test/features/todos/            # una carpeta
flutter test --plain-name "devuelve Success" # un test concreto
```

Los tests viven en `test/` **espejando la estructura de `lib/`**: el test de `lib/features/todos/domain/use_cases/get_todos_use_case.dart` va en `test/features/todos/domain/use_cases/get_todos_use_case_test.dart` (sufijo `_test.dart`, obligatorio).

## Qué se testea (mínimos por feature)

1. **El use case** — es donde vive la lógica de negocio y el mapeo de errores. Unit test puro, repositorio mockeado.
2. **El controller** — que convierte Results en estado de pantalla. Test con `ProviderContainer` y overrides.
3. **Widget tests** cuando la pantalla tiene lógica visual que romperse (condicionales, formateos); no por cada pixel.

Los mocks se hacen con **mocktail** (sin codegen). La estructura es siempre **AAA**: *Arrange* (prepara), *Act* (ejecuta), *Assert* (comprueba).

## Test 1: el use case

`test/features/todos/domain/use_cases/get_todos_use_case_test.dart`

```dart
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
    when(() => repository.getTodos(limit: any(named: 'limit')))
        .thenAnswer((_) async => todos);

    // Act
    final result = await useCase();

    // Assert
    expect(result, isA<GetTodosSuccess>());
    expect((result as GetTodosSuccess).todos, todos);
  });

  test('devuelve NetworkError cuando el repositorio lanza DioException', () async {
    when(() => repository.getTodos(limit: any(named: 'limit')))
        .thenThrow(DioException(requestOptions: RequestOptions(path: '/todos')));

    final result = await useCase();

    expect(result, isA<GetTodosNetworkError>());
  });
}
```

Fíjate en lo que estamos comprobando de verdad: **el contrato del Result** — que las excepciones de abajo se convierten en variantes tipadas y nunca escapan.

## Test 2: el controller (con overrides de Riverpod)

Aquí está la gracia del grafo de providers: **sustituimos el use case real por uno con el repo mockeado**, sin tocar nada más.

`test/features/todos/presentation/controllers/todos_list_controller_test.dart`

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/todos/domain/use_cases/get_todos_use_case.dart';
import 'package:flutter_template/features/todos/domain/repositories/todos_repository.dart';
import 'package:flutter_template/features/todos/entity/todo.dart';
import 'package:flutter_template/features/todos/presentation/controllers/todos_list_controller.dart';
import 'package:flutter_template/features/todos/providers/todos_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTodosRepository extends Mock implements TodosRepository {}

void main() {
  test('expone los todos cuando el use case devuelve Success', () async {
    // Arrange: use case real, repositorio mockeado, provider overrideado
    final repository = _MockTodosRepository();
    when(() => repository.getTodos(limit: any(named: 'limit')))
        .thenAnswer((_) async => const [Todo(id: 1, title: 'Test', completed: true)]);

    final container = ProviderContainer(
      overrides: [
        getTodosUseCaseProvider.overrideWithValue(GetTodosUseCase(repository)),
      ],
    );
    addTearDown(container.dispose);

    // El provider es autoDispose: mantenemos una escucha viva durante el test
    final subscription = container.listen(todosListControllerProvider, (_, __) {});
    addTearDown(subscription.close);

    // Act: espera a que build() termine
    final data = await container.read(todosListControllerProvider.future);

    // Assert
    expect(data.hasError, isFalse);
    expect(data.todos, hasLength(1));
    expect(data.todos.first.title, 'Test');
  });
}
```

Dos detalles que SIEMPRE se olvidan la primera vez:

- `addTearDown(container.dispose)` — sin esto los tests se contaminan entre sí.
- El `container.listen(...)` — los providers `autoDispose` se destruyen si nadie los escucha; la escucha los mantiene vivos mientras el test corre.

## Widget tests (la versión corta)

```dart
await tester.pumpWidget(
  ProviderScope(
    overrides: [/* mismos overrides que arriba */],
    child: const MaterialApp(home: TodosListPage()),
  ),
);
await tester.pump();                       // primer frame: loading
expect(find.byType(CircularProgressIndicator), findsOneWidget);
await tester.pumpAndSettle();              // deja resolver el Future
expect(find.text('Test'), findsOneWidget); // estado data
```

## Reglas de la casa

- Nombres de test en castellano y descriptivos: *qué* pasa *cuándo* («devuelve NetworkError cuando el repositorio lanza DioException»).
- Un test, una razón para fallar. Si un test comprueba cinco cosas, son cinco tests.
- No testees el framework (que `ListView` pinta filas ya lo testea Google) ni los generados de Freezed.
- El mock se hace **del contrato** (`TodosRepository`), no de la implementación.
- 💡 *Con IA:* pedirle los tests de un use case que acabas de escribir funciona muy bien («tests unit para este use case, estilo mocktail, casos success y error, como en docs/TESTING.md»). Léelos antes de commitear: un test que no entiendes es peor que no tener test — te dará falsa confianza.
