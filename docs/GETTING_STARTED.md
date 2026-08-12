# Getting Started — entorno y primer arranque

> Objetivo: de un Mac limpio a la app corriendo en un emulador. Tiempo realista: 1–3 h (las descargas de Xcode/Android Studio son lo lento).
> Si algo falla, ve a [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) antes de pelearte a solas.

## 1. Requisitos

1. **Homebrew** — [brew.sh](https://brew.sh).
2. **Flutter SDK** (canal stable, Dart `^3.11`) — [instalación oficial](https://docs.flutter.dev/get-started/install/macos). Añade `flutter` al PATH.
3. **Xcode** (App Store) + líneas de comando: `xcode-select --install`, abre Xcode una vez y acepta la licencia. Después: `sudo xcodebuild -runFirstLaunch`.
4. **CocoaPods**: `brew install cocoapods`.
5. **Android Studio** — con SDK y un emulador creado (Device Manager → dispositivo de gama media). Acepta licencias: `flutter doctor --android-licenses`.
6. **Verifica**: `flutter doctor -v` — todo en verde o con avisos que entiendas. No sigas con ❌ sin resolver.

## 2. Clonar y preparar el proyecto

```bash
git clone <URL_DEL_REPO> && cd <carpeta>
./scripts/setup.sh
```

El script comprueba Flutter, instala **lefthook** (hooks de git: lint antes de commit), hace `flutter pub get`, genera el código de Freezed/JSON (`build_runner`) e instala los hooks. Si termina con «✅ Setup complete!», estás listo.

> ⚠️ `make rename` / `scripts/rename_template.sh` está **desactualizado** — si estás creando un proyecto nuevo desde la plantilla, el renombrado hoy es manual (pregunta al equipo).

## 3. Entornos y arranque

La configuración entra **en compilación** vía `--dart-define-from-file` con los JSON de `envs/` (`develop`, `preproduction`, `production`): define `APP_ENV`, `API_BASE_URL` y `ENABLE_NETWORK_LOGS`. No hay config en runtime.

```bash
make run-dev        # equivale a: flutter run --dart-define-from-file=envs/develop.json
```

Otros targets útiles del Makefile: `make test`, `make codegen` (regenerar Freezed/JSON), `make run-mocked`.

> Si arrancas con `flutter run` a secas verás la app quejarse de `MISSING API BASE URL` — te faltó el `--dart-define-from-file`. Es EL clásico del primer día.

## 4. Tu primer contacto

Con la app corriendo (verás la lista de productos de la API de ejemplo):

- **Hot reload**: pulsa `r` en la terminal (o guarda en tu IDE) — aplica cambios de UI sin reiniciar. `R` = hot restart (reinicia el estado). `q` = salir.
- Prueba: abre `lib/core/theme/app_colors.dart`, cambia un color, guarda, mira la app.
- **DevTools**: la terminal imprime una URL de DevTools al arrancar — ábrela y curiosea el *Widget Inspector* y la pestaña *Network*.

## 5. IDE

- **VS Code**: extensiones oficiales *Flutter* y *Dart*. F5 arranca con debugger; configura los args de `--dart-define-from-file` en `launch.json`.
- **Android Studio/IntelliJ**: plugin de Flutter; edita la Run Configuration para añadir los additional args.
- 💡 **Claude Code**: ábrelo en la raíz del repo — el `CLAUDE.md` le da el contexto del proyecto. Más en [`IA.md`](IA.md).

## 6. Siguiente paso

Sigue el itinerario de [`ONBOARDING_FLUTTER.md`](ONBOARDING_FLUTTER.md) (día 2: arquitectura). Y recuerda la regla de los 30 minutos: si algo te bloquea más de eso, se pregunta.
