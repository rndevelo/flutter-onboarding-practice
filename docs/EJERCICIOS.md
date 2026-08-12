# Ejercicios de calentamiento

> Tareas de dificultad creciente para tus primeros días, pensadas para tocar cada zona de la plantilla una vez. Hazlas **después** del [tutorial](TUTORIAL_PRIMERA_FEATURE.md) — los tres primeros deberían caer el mismo día 5.
>
> Modo de empleo: intenta cada uno **primero sin IA** (20–30 min de pelea honesta); después úsala como revisor («¿qué mejorarías de este diff?») o como rescate si te encallas. El criterio «Hecho cuando» de cada ejercicio no es negociable: incluye `flutter analyze` limpio.

## 1. El color corporativo 🎨

Cambia el color primario de la app (claro y oscuro) y el spacing base.

- **Dónde**: `lib/core/theme/app_colors.dart`, `app_spacing.dart`, `app_theme.dart`.
- **Hecho cuando**: la app cambia de cara en ambos temas con hot reload y NINGÚN widget tiene un color hardcodeado nuevo.

## 2. Un string bien puesto 🌍

Añade un texto nuevo a la pantalla de productos («Catálogo», por ejemplo) que se muestre en español y en inglés.

- **Dónde**: los `.arb` de `l10n/`, luego `AppLocalizations` en el widget. Recuerda regenerar (`flutter gen-l10n` o correr la app).
- **Hecho cuando**: cambias el idioma del emulador y el texto cambia solo. Prohibido el string a pelo en el widget.

## 3. Un campo más en la entidad 📦

La API de products devuelve `rating` y no lo estamos usando. Llévalo hasta la UI: DTO → mapper → entidad → widget (píntalo en la card).

- **Dónde**: toda la cadena de `features/products/` — es EL ejercicio de capas.
- **Hecho cuando**: el rating se ve en la lista y sabrías explicar por qué has tocado 4 archivos y no 1.

## 4. El detalle del todo 🔍

Añade a tu feature `todos` del tutorial una pantalla de detalle (`/todos/:id`, endpoint `GET /todos/{id}`), navegando al tocar una fila.

- **Dónde**: nuevo use case + ruta anidada con validación del `:id` + controller de detalle. Copia el patrón de `products` (detalle con `AutoDisposeFamilyAsyncNotifier`).
- **Hecho cuando**: tocar una fila navega, el back vuelve, y un id inválido en la URL muestra la página de error, no un crash.

## 5. El use case honesto 🧯

Arregla la deuda real de la plantilla: añade el try/catch al `GetProductsUseCase` y al de detalle (§5 de [`ARCHITECTURE.md`](ARCHITECTURE.md)), con sus tests de error.

- **Hecho cuando**: modo avión + pull-to-refresh en products muestra el estado de error con reintento en vez de reventar. Tests de `NetworkError` en verde. *(Esta puede ser tu primera PR real — coordínalo con tu buddy.)*

## 6. Persistencia ligera 💾

Guarda en `KeyValueStorage` el último `todo` visitado y márcalo visualmente en la lista («último visto»).

- **Dónde**: `core/storage/` (usa el CONTRATO vía provider, no `shared_preferences` directo).
- **Hecho cuando**: matas la app, la reabres y el marcado sigue. El import de `shared_preferences` no aparece por ningún sitio fuera de `core/storage/impl/`.

## 7. Modo offline decente 📡

Integra el `OfflineBannerWidget` de `core/connectivity/` para que toda la app avise cuando no hay red.

- **Dónde**: `core/app/app.dart` (envolver) + `connectivity_notifier`.
- **Hecho cuando**: activar modo avión muestra el banner en cualquier pantalla y quitarlo lo oculta, sin reiniciar.

---

¿Terminaste los 7? Entonces ya no eres «el nuevo»: pide tarea real. Y si algún ejercicio te descubrió un hueco en la docu, **tu último ejercicio es una PR mejorándola** — así se mantiene viva esta carpeta.
