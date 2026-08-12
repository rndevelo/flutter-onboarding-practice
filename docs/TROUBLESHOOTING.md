# Troubleshooting — errores típicos y su cura

> Los tropiezos más comunes montando el entorno y trabajando con la plantilla, en formato *síntoma → causa → arreglo*. La última puesta en marcha real encadenó 6 fallos — no eres tú, es el ecosistema.
>
> 💡 Regla general: cualquier error que no esté aquí, pégaselo **completo** (comando + stacktrace) a la IA y pídele diagnóstico; suele clavar la causa. Y si lo resuelves y era repetible: **añádelo a este doc** en tu PR.

## Entorno / flutter doctor

**`flutter: command not found`** → Flutter no está en el PATH → añade `export PATH="$PATH:<ruta>/flutter/bin"` a tu `~/.zshrc` y abre terminal nueva.

**`Xcode installation is incomplete`** → faltan las command line tools o la licencia → `xcode-select --install`, abre Xcode una vez, `sudo xcodebuild -license accept`, `sudo xcodebuild -runFirstLaunch`.

**`Android sdkmanager not found` / licencias** → SDK a medias → en Android Studio instala *Android SDK Command-line Tools* (SDK Manager → SDK Tools) y luego `flutter doctor --android-licenses`.

**`CocoaPods not installed` o `pod install` falla** → `brew install cocoapods`; si el error es de specs desactualizados: `cd ios && pod repo update && pod install`. En Macs Apple Silicon con errores raros de `ffi`: borra `ios/Pods` y `ios/Podfile.lock` y repite `pod install`.

## Build / arranque

**La app muestra `MISSING API BASE URL` o `MISSING ENVIRONMENT`** → arrancaste sin configuración → usa `make run-dev` (o añade `--dart-define-from-file=envs/develop.json`). En VS Code, configúralo en los `args` del `launch.json`.

**`Target of URI doesn't exist: '*.g.dart'` / `part '...' not found` / clases `_$Xxx` que no existen** → falta generar código → `make codegen` (= `dart run build_runner build --delete-conflicting-outputs`).

**`build_runner` se queja de *conflicting outputs*** → generados viejos → el flag `--delete-conflicting-outputs` ya va en `make codegen`; si persiste: `flutter clean && flutter pub get && make codegen`.

**`AppLocalizations` no existe / strings sin resolver** → l10n sin generar → `flutter gen-l10n` (o simplemente `flutter run`, que lo genera al vuelo; `flutter pub get` también con `generate: true`).

**Error de Gradle / JDK (`Unsupported class file major version`)** → JDK incompatible con el Gradle del proyecto → usa el JDK embebido de Android Studio: `flutter config --jdk-dir "/Applications/Android Studio.app/Contents/jbr/Contents/Home"`.

**iOS: `Signing for "Runner" requires a development team`** → abre `ios/Runner.xcworkspace` en Xcode → target Runner → *Signing & Capabilities* → selecciona tu equipo (con tu Apple ID personal basta para el simulador… que además no requiere firma: prueba primero en simulador).

**`flutter clean` como comodín** → cuando el build hace cosas inexplicables tras cambiar de rama: `flutter clean && flutter pub get && make codegen`. Resuelve un porcentaje indecente de misterios.

## Día a día

**Hot reload no aplica mi cambio** → los cambios en `main()`, providers globales, `initState` o código generado necesitan **hot restart** (`R`) o reinicio completo.

**Lefthook me bloquea el commit** → el lint ha fallado → mira su salida, arregla (o `dart fix --apply` para lo automático) y vuelve a commitear. No lo puentees con `--no-verify`: si el hook molesta, se habla, no se esquiva.

**`flutter analyze` da cientos de warnings de repente** → suele ser un archivo generado sin regenerar o una versión de SDK distinta → `make codegen`; comprueba `flutter --version` contra la que usa el equipo.

**La API de ejemplo no responde / SSL raro en emulador Android** → comprueba que el emulador tiene internet (DNS del emulador a veces muere: reinícialo). Recuerda que la caché HTTP de `core/network/cache/` puede servirte respuestas cacheadas mientras depuras.

**El emulador va a pedales** → usa un dispositivo de gama media sin Play Store, o mejor: un móvil físico por USB (`flutter devices` debe listarlo; en Android activa *Depuración USB*).
