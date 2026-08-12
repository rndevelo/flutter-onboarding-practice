ç# Glosario del equipo

> Los términos que vas a oír (y leer en esta docu) desde el día 1, en una frase cada uno. Cuando un doc te suene a chino, vuelve aquí.

| Término | Qué es |
|---|---|
| **Widget** | La pieza básica de UI en Flutter; TODO es un widget y la pantalla es un árbol de widgets. |
| **StatelessWidget / StatefulWidget** | Widget sin estado propio / con estado propio. En esta plantilla casi nunca usamos `StatefulWidget`: el estado vive en Riverpod. |
| **`build()`** | Método que describe la UI de un widget; puede ejecutarse muchísimas veces — nunca hagas trabajo pesado dentro. |
| **Hot reload / hot restart** | Aplicar cambios de código sin reiniciar (`r`) / reiniciando el estado (`R`). |
| **Provider (Riverpod)** | Un valor observable, cacheado y sustituible que se declara global y se lee con `ref`. Es nuestro mecanismo de inyección de dependencias. |
| **`ref.watch` / `ref.read`** | Leer un provider *suscribiéndose* a sus cambios (en `build`) / leerlo una sola vez (en callbacks y acciones). |
| **`AsyncNotifier`** | Clase de Riverpod que gestiona el estado asíncrono de una pantalla; su `build()` carga los datos iniciales. |
| **`AsyncValue`** | El envoltorio del estado asíncrono: siempre es `data`, `loading` o `error` — la UI debe pintar los tres. |
| **`autoDispose`** | Modificador que destruye el provider cuando nadie lo escucha; lo usamos por defecto en pantallas y use cases. |
| **Override** | Sustituir un provider por otro valor (p. ej. un mock) en `ProviderScope(overrides: [...])`; la base de nuestros tests. |
| **Entity (entidad)** | El modelo de negocio puro (Dart sin Flutter/JSON); vive en `entity/` y es lo que usan domain y presentation. |
| **DTO** | *Data Transfer Object*: el modelo con la forma EXACTA del JSON de la API; solo existe en `data/`. |
| **Mapper** | Traductor DTO → entidad; la frontera entre el mundo API y el mundo negocio. |
| **Repository (contrato)** | Interfaz en `domain/` que dice QUÉ datos se pueden pedir, sin decir de dónde salen. |
| **Repository impl / data source** | En `data/`: la implementación del contrato y la clase que habla con la API vía Dio. |
| **Use case** | Una acción de negocio (una clase con `call()`), p. ej. «obtener productos»; devuelve un Result, nunca lanza excepciones hacia arriba. |
| **Sealed class / Result** | Jerarquía cerrada de tipos (`Success`/`NetworkError`/…) que el compilador obliga a tratar exhaustivamente con `switch`. |
| **Feature-first** | Organizar el código por funcionalidad (`features/products/`) y no por tipo técnico; cada feature contiene sus tres capas. |
| **Barrel file** | Archivo que re-exporta lo público de una carpeta (`products.dart`); las otras features solo pueden importar ese. |
| **go_router / ruta** | La librería de navegación; cada feature declara sus rutas (paths + builders) y el router global las agrega. |
| **Freezed** | Generador de clases inmutables (con `copyWith`, `==`, JSON); requiere ejecutar build_runner. |
| **build_runner / codegen** | El generador de código (`make codegen`); crea los `.g.dart`/`.freezed.dart` que NUNCA se editan a mano. |
| **Flavor / entorno** | Variante de build (develop/pre/pro); aquí se materializa con `--dart-define-from-file=envs/<env>.json`. |
| **`pubspec.yaml` / lockfile** | Manifiesto de dependencias / versiones exactas resueltas (`pubspec.lock`, se commitea). |
| **Lefthook** | Hooks de git del repo: pasa lint/checks antes de dejarte commitear. |
| **lint / analyze** | Análisis estático (`flutter analyze` + reglas de `very_good_analysis`); en verde SIEMPRE antes de PR. |
| **mocktail** | Librería para crear mocks en tests sin codegen. |
| **PR (pull request)** | La unidad de entrega de código: pequeña, revisada por al menos una persona, con analyze y tests en verde. |
