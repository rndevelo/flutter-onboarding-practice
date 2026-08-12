# Arquitectura — Flutter Template

> Cómo está construida la plantilla y cómo debe estructurarse cualquier app que nazca de ella.
> Documento vivo: si cambias algo estructural, actualízalo. Última actualización: 05/08/2026.

---

## 1. Visión general

**Clean Architecture con organización feature-first.** Cada funcionalidad vive completa en su carpeta (`lib/features/<feature>/`) con sus tres capas dentro; lo transversal vive en `lib/core/`. Sin service locator: **la inyección de dependencias se hace con providers de Riverpod**.

Stack: Riverpod (`AsyncNotifier`) · go_router · Dio · Freezed + json_serializable · intl/l10n · very_good_analysis.

Regla de oro de dependencias:

```
presentation  →  domain  ←  data
```

- `presentation` solo conoce `domain` (use cases, entidades). Jamás importa DTOs ni data sources.
- `data` implementa los contratos de `domain` (repositorios) y es la única capa que conoce Dio y los DTOs.
- `domain` y `entity` son **Dart puro**: sin Flutter, sin Dio, sin JSON.
- Una feature nunca importa los internals de otra feature; solo su barrel público (`<feature>.dart`).

## 2. Estructura de carpetas (real, tal cual está el código)

```
lib/
  main.dart                 # arranque
  core/                     # transversal, reutilizable por cualquier feature
    app/                    #   composición de la app (App widget, app_providers)
    config/                 #   AppConfig desde --dart-define-from-file
    connectivity/           #   estado de red + banner offline
    forms/                  #   validadores compartidos
    l10n/                   #   helpers de localización
    logger/                 #   logging centralizado
    network/                #   DioClient, interceptores, caché HTTP
    router/                 #   GoRouter global + observer
    storage/                #   contratos KeyValueStorage/SecureStorage + impls
    theme/                  #   colores, tipografía, spacing, AppTheme
  features/
    products/               # feature de EJEMPLO completa (master → detail, API DummyJSON)
      entity/               #   entidades de dominio (Dart puro)
      domain/
        repositories/       #   contratos (interfaces)
        use_cases/          #   casos de uso + sealed Results
      data/
        dto/                #   DTOs (Freezed/json_serializable)
        mappers/            #   DTO → entidad
        data_sources/       #   acceso remoto (Dio)
        repositories/       #   implementación de los contratos
      presentation/
        controllers/        #   AsyncNotifiers (estado de pantalla)
        pages/              #   pantallas
        routes/             #   rutas go_router de la feature
        widgets/            #   widgets propios de la feature
      providers/            #   wiring de DI de la feature (use cases ↔ repos)
  l10n/                     # AppLocalizations generadas (es/en)
```

> ⚠️ El README describe una estructura antigua (`bootstrap.dart`, `app/` en la raíz de `lib/`). **El código manda**: la composición vive en `lib/core/app/`. Pendiente de sincronizar el README.

## 3. Startup: qué pasa al arrancar

1. **`main.dart`** — `WidgetsFlutterBinding.ensureInitialized()`, instala `FlutterError.onError` y monta `ProviderScope(overrides: [...])` envolviendo `App`. El parámetro `overrides` existe para que los tests (o un `main_dev.dart` futuro) sustituyan providers sin tocar producción.
2. **`App` (`core/app/app.dart`)** — `ConsumerWidget` que observa `appRouterProvider` y construye `MaterialApp.router` con tema claro/oscuro (`AppTheme`) y localización (`AppLocalizations`).
3. **Configuración** — `AppConfig.fromEnvironment()` lee `APP_ENV`, `API_BASE_URL` y `ENABLE_NETWORK_LOGS` inyectados con `--dart-define-from-file=envs/<entorno>.json` (hay `develop`, `preproduction` y `production`). No hay ficheros de config en runtime: todo entra en compilación.

```bash
flutter run --dart-define-from-file=envs/develop.json
```

## 4. Gestión de estado con Riverpod (tutorial)

**El grafo de providers ES la inyección de dependencias.** Cadena completa de la feature de ejemplo:

```
appConfigProvider → dioProvider → productsRepositoryProvider
    → getProductsUseCaseProvider → productsListControllerProvider → UI
```

**Patrón de controller de pantalla** — un `AsyncNotifier` por pantalla, expuesto con `AsyncNotifierProvider.autoDispose`:

```dart
final productsListControllerProvider =
    AsyncNotifierProvider.autoDispose<ProductsListController, ProductsListData>(
  ProductsListController.new,
);

class ProductsListController extends AsyncNotifier<ProductsListData> {
  @override
  Future<ProductsListData> build() async {
    final useCase = ref.watch(getProductsUseCaseProvider);
    return _load(useCase);
  }
}
```

Reglas del equipo:

- `ref.watch` en `build()`; `ref.read` en acciones puntuales (callbacks, `refresh()`).
- Tras un `await` en un método de acción, comprueba `if (!ref.mounted) return;` antes de tocar `state`.
- `autoDispose` por defecto en providers de pantalla y use cases; providers globales (router, dio, config) sin autoDispose.
- El estado de pantalla es una clase **inmutable** propia (`ProductsListData`), no el DTO ni la entidad a pelo.
- En la UI, `ref.watch(...)` devuelve `AsyncValue<T>`: resuelve siempre los tres casos (`data` / `loading` / `error`), idealmente con los widgets compartidos (`AppLoadingView`, `AppErrorView`, `AppEmptyView`).
- **Tests**: sobreescribe providers con `ProviderScope(overrides: [...])` — para eso existe el barrel `core/app/app_providers.dart`.

## 5. Casos de uso y manejo de errores (tutorial)

Cada use case es una clase con `call()` que devuelve un **sealed Result propio**, y el controller lo resuelve con un `switch` exhaustivo — el compilador te obliga a tratar todos los casos:

```dart
sealed class GetProductsResult { const GetProductsResult(); }
final class GetProductsSuccess extends GetProductsResult { ... }
final class GetProductsNetworkError extends GetProductsResult { ... }
final class GetProductsUnknownError extends GetProductsResult { ... }

// En el controller:
return switch (result) {
  GetProductsSuccess(:final products) => ProductsListData(products: products, hasError: false),
  GetProductsNetworkError() => const ProductsListData(products: [], hasError: true),
  GetProductsUnknownError() => const ProductsListData(products: [], hasError: true),
};
```

**El use case es quien captura las excepciones** de la capa de datos y las convierte en variantes del Result — a la presentación nunca le llega una excepción:

```dart
Future<GetProductsResult> call({final int limit = 20}) async {
  try {
    final result = await _repository.getProducts(limit: limit);
    return GetProductsSuccess(result);
  } on DioException {
    return const GetProductsNetworkError();
  } on Exception {
    return const GetProductsUnknownError();
  }
}
```

> ⚠️ Ojo: el `GetProductsUseCase` de ejemplo aún **no** tiene el try/catch (siempre devuelve Success). El patrón correcto es el de arriba — corrígelo al usarlo de referencia. (Purista: capturar `DioException` en domain acopla con Dio; si esto molesta, mapea en el repositorio a excepciones propias y captura esas.)

## 6. Navegación con go_router (tutorial)

El router es un provider global (`core/router/app_router.dart`) que **agrega las rutas que aporta cada feature**:

```dart
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: productsPath,
    observers: [AppRouterObserver()],
    routes: ref.watch(productsRoutesProvider),   // ← rutas por feature
    errorBuilder: ...,                            // 404 centralizado
  );
});
```

Cada feature define las suyas en `presentation/routes/` con tres piezas: **constantes de path**, **helpers de construcción** y el **provider de rutas**:

```dart
const String productsPath = '/products';
String productDetail(final int id) => '/products/$id';

final productsRoutesProvider = Provider<List<RouteBase>>((ref) => [
  GoRoute(path: productsPath, builder: ..., routes: [
    GoRoute(path: ':id', builder: ...),  // valida el pathParameter y muestra página de error si es inválido
  ]),
]);
```

Reglas: nunca strings mágicos al navegar (usa las constantes/helpers: `context.go(productDetail(42))`); valida los parámetros de ruta en el builder; para añadir una feature al router, concatena su provider de rutas en `appRouterProvider`.

## 7. Red, storage y demás piezas de core

- **Red**: `dioProvider` construye un `Dio` vía `DioClient` con la config del entorno. Interceptores en `network_interceptors.dart` (logging condicionado a `ENABLE_NETWORK_LOGS` vía `curl_logger_dio_interceptor`) y **caché HTTP propia** (`network/cache/`: store + estrategia de evicción + endpoints cacheables declarativos).
- **Storage**: dos contratos — `KeyValueStorage` (impl. `shared_preferences`) y `SecureStorage` (impl. `flutter_secure_storage`) — expuestos por providers en `storage_providers.dart`. Las features dependen del contrato, nunca de la impl.
- **Theme**: `AppTheme.light()/dark()` sobre tokens de `app_colors` / `app_typography` / `app_spacing`. No hardcodees colores ni tamaños en widgets.
- **l10n**: strings SIEMPRE por `AppLocalizations` (es/en, `generate: true`). Un string a pelo en la UI es un bug de revisión.
- **Connectivity**: `connectivity_notifier` + `OfflineBannerWidget` listos para envolver la app.

## 8. Cómo crear una feature nueva (checklist)

1. `lib/features/<nombre>/` copiando la estructura de `products` (es la referencia canónica).
2. `entity/` — entidades de dominio (Dart puro, Freezed si conviene).
3. `domain/repositories/` — contrato del repositorio. `domain/use_cases/` — use cases con su sealed Result **y try/catch** (§5).
4. `data/` — DTOs + mapper + data source (Dio) + impl del repositorio.
5. `providers/` — providers que caseen use cases ↔ repositorio.
6. `presentation/` — controller (`AsyncNotifier.autoDispose`), page, widgets y `routes/` con paths + provider de rutas.
7. Registra las rutas en `appRouterProvider` y exporta lo público en el barrel `<nombre>.dart`.
8. Tests: unit del use case (repo mockeado con mocktail) y del controller (providers overrideados). `flutter analyze` limpio.
9. `dart run build_runner build --delete-conflicting-outputs` si tocaste Freezed/JSON.

## 9. Deuda conocida de la plantilla

- README/`CLAUDE.md`/Makefile desincronizados con el código real (estructura antigua con `bootstrap.dart`).
- `scripts/rename_template.sh` desactualizado — el renombrado de un proyecto nuevo hoy es manual.
- Use case de ejemplo sin manejo de errores (§5).
- Dependencias del `pubspec.yaml` sin versión fijada (las resueltas viven solo en el lock).
