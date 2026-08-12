# Flutter Template — Equipo Flutter · Hiberus

Plantilla corporativa para proyectos móviles Flutter: **Clean Architecture feature-first**, **Riverpod**, **go_router** y **Dio**. Todos los proyectos del equipo nacen de aquí — y no solo el código: también la cultura, el onboarding y la forma de trabajar (con IA incluida) viajan con la plantilla.

Incluye una feature de ejemplo completa (`products`, master → detail contra la API pública [DummyJSON](https://dummyjson.com)) que demuestra el patrón de punta a punta.

---

## 🚀 Quick start

```bash
git clone <URL_DEL_REPO> && cd <carpeta>
./scripts/setup.sh     # comprueba Flutter, pub get, codegen, lefthook
make run-dev           # arranca con envs/develop.json
```

¿Primera vez con la plantilla (o con Flutter)? Tu punto de entrada es **[`docs/GETTING_STARTED.md`](docs/GETTING_STARTED.md)** — y si llegas de cero, el itinerario completo **[`docs/ONBOARDING_FLUTTER.md`](docs/ONBOARDING_FLUTTER.md)**.

---

## 📚 Documentación

| Doc | Qué cuenta |
|---|---|
| [`ONBOARDING.md`](ONBOARDING.md) | Reglas y cultura del equipo — lectura del día 1 |
| [`docs/PLAYBOOK.md`](docs/PLAYBOOK.md) | Cómo jugamos: las reglas de oro del equipo |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | La referencia técnica: capas, startup, Riverpod, go_router, red, storage |
| [`docs/ONBOARDING_FLUTTER.md`](docs/ONBOARDING_FLUTTER.md) | Itinerario guiado: de cero en Flutter a la primera PR |
| [`docs/GETTING_STARTED.md`](docs/GETTING_STARTED.md) | Montar el entorno y arrancar la app |
| [`docs/TUTORIAL_PRIMERA_FEATURE.md`](docs/TUTORIAL_PRIMERA_FEATURE.md) | Construir una feature completa paso a paso |
| [`docs/TESTING.md`](docs/TESTING.md) | Cómo probamos: use cases, controllers, widgets |
| [`docs/GLOSARIO.md`](docs/GLOSARIO.md) | El vocabulario del equipo en una frase por término |
| [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) | Errores típicos y su cura |
| [`docs/EJERCICIOS.md`](docs/EJERCICIOS.md) | Calentamiento progresivo para incorporaciones |
| [`docs/IA.md`](docs/IA.md) | Cómo usamos la IA (y las líneas rojas) |
| [`CLAUDE.md`](CLAUDE.md) | Contexto del repo para agentes de IA |

## 🧰 Stack

- **Flutter** stable (Dart `^3.11`), Material 3.
- **Estado y DI**: [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) (`AsyncNotifier` + providers; sin service locator).
- **Navegación**: [`go_router`](https://pub.dev/packages/go_router) — rutas declaradas por feature, agregadas en un router global.
- **Red**: [`dio`](https://pub.dev/packages/dio) con interceptores (logging vía `curl_logger_dio_interceptor`) y **caché HTTP propia** (`core/network/cache/`).
- **Modelos**: [`freezed`](https://pub.dev/packages/freezed) + [`json_serializable`](https://pub.dev/packages/json_serializable).
- **Persistencia**: contratos `KeyValueStorage` / `SecureStorage` (impl. `shared_preferences` / `flutter_secure_storage`).
- **i18n**: `flutter_localizations` + `intl` (es/en, `generate: true`).
- **Conectividad**: `connectivity_plus` + banner offline listo para usar.
- **Calidad**: [`very_good_analysis`](https://pub.dev/packages/very_good_analysis) + `flutter_lints`, hooks de git con **lefthook**, tests con `mocktail`.
- Bloques comentados en el `pubspec.yaml` listos para activar por proyecto: auth (Google/Apple/AppAuth), biometría, geolocalización, Firebase, notificaciones.

Sin `get_it`, sin `dartz`/`fpdart`, sin infra de CI — deliberadamente lean.

## 🏛️ Arquitectura (resumen)

```
presentation  →  domain  ←  data
```

- Cada feature vive completa en `lib/features/<feature>/` con sus capas dentro.
- `domain` y `entity` son Dart puro; los DTOs solo existen en `data`; `presentation` nunca los ve.
- La DI es el grafo de providers de Riverpod; los use cases devuelven **sealed Results** que la UI resuelve con `switch` exhaustivo.
- Una feature nunca importa los internals de otra — solo su barrel público.

El detalle completo, con tutoriales y el checklist de feature nueva: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## 📁 Estructura real

```
lib/
  main.dart               # ProviderScope + App
  core/                   # transversal: app, config, network (+caché), router,
                          # storage, theme, l10n, logger, connectivity, forms
  features/
    products/             # feature de ejemplo (referencia canónica)
      entity/  domain/  data/  providers/  presentation/
  l10n/                   # AppLocalizations generadas (es/en)
envs/                     # develop / preproduction / production (.json)
scripts/                  # setup.sh (día 1) · rename_template.sh (⚠️ desactualizado)
test/                     # espeja lib/
```

## ⚙️ Configuración

Todo entra **en compilación** vía `--dart-define-from-file=envs/<entorno>.json` (no hay config en runtime ni valores por defecto — sin el flag verás `MISSING API BASE URL`):

| Variable | Ejemplo (develop) | Notas |
|---|---|---|
| `APP_ENV` | `develop` | `develop` · `preproduction` · `production` |
| `API_BASE_URL` | `https://dummyjson.com` | Base URL inyectada en Dio |
| `ENABLE_NETWORK_LOGS` | `true` | Logs de red (apágalo en producción) |

## 🛠️ Comandos

```bash
make run-dev       # flutter run con envs/develop.json
make run-mocked    # arrancar con servicios mockeados
make test          # toda la suite
make codegen       # regenerar Freezed / JSON (build_runner)
flutter analyze    # cero issues antes de cualquier PR
dart format .
```

## ➕ Añadir una feature

Checklist en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) §8; versión paso a paso con código en [`docs/TUTORIAL_PRIMERA_FEATURE.md`](docs/TUTORIAL_PRIMERA_FEATURE.md). Resumen: entidad → contrato → use case (sealed Result **con try/catch**) → DTOs/mapper/data source/repo impl → providers → controller/página/rutas → registrar en `appRouterProvider` → tests.

## ⚠️ Deuda conocida

Inventario honesto en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) §9: `rename_template.sh` desactualizado (renombrado manual), use case de ejemplo sin try/catch (arreglarlo es el ejercicio 5 de [`docs/EJERCICIOS.md`](docs/EJERCICIOS.md)), y dependencias sin versión fijada en el `pubspec.yaml`.

## 🗺️ Roadmap

- Fijar versiones mínimas en `pubspec.yaml`.
- Reescribir `rename_template.sh` para el arranque de proyectos.
- Pipeline de CI (analyze + tests) al subir a Bitbucket.
- Abstracción de analytics en `core/analytics/`.
- Golden tests de los widgets compartidos.
