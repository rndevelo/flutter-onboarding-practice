# Onboarding Flutter — de cero a tu primera PR

> Itinerario guiado para quien llega al equipo **sin saber Flutter** (o casi). Si ya tienes experiencia, sáltate la Semana 0 y ve directo al día 1.
> Tu otra herramienta desde el minuto uno es la **IA** ([`IA.md`](IA.md)): úsala como tutor personal durante TODO este itinerario — pídele que te explique cada archivo, cada término y cada error que te encuentres. Eso sí: la IA explica, **tú** entiendes; no avances con algo que no sabrías re-explicar.

## El mapa

| Etapa | Qué haces | Con qué doc |
|---|---|---|
| Semana 0 | Aprender Dart y Flutter básico | Esta guía (abajo) |
| Día 1 | Montar el entorno y arrancar la app | [`GETTING_STARTED.md`](GETTING_STARTED.md) + [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) |
| Día 2 | Entender cómo está montada la plantilla | [`ARCHITECTURE.md`](ARCHITECTURE.md) con [`GLOSARIO.md`](GLOSARIO.md) al lado |
| Días 3–4 | Construir tu primera feature completa | [`TUTORIAL_PRIMERA_FEATURE.md`](TUTORIAL_PRIMERA_FEATURE.md) |
| Día 5 | Tests, ejercicios y tu primera PR real | [`TESTING.md`](TESTING.md) + [`EJERCICIOS.md`](EJERCICIOS.md) |

Y en paralelo, desde el primer día: el [`../ONBOARDING.md`](../ONBOARDING.md) (cultura y reglas del equipo) y el [`PLAYBOOK.md`](PLAYBOOK.md) (cómo jugamos). No son opcionales.

## Semana 0 — Flutter desde cero

No intentes leer la plantilla todavía: sin las bases, la arquitectura parece magia negra. Orden recomendado (2–5 días según tu punto de partida):

1. **Dart, el idioma** — [dart.dev/language](https://dart.dev/language). Objetivo: variables y null-safety (`?`, `!`, `late`), clases y constructores con `required`, `final` vs `const`, colecciones, y **`async`/`await`/`Future`** (imprescindible: toda la app es asíncrona). Si vienes de TypeScript/Kotlin/Swift, esto es una tarde.
2. **Tu primera app Flutter** — el codelab oficial [«Write your first Flutter app»](https://docs.flutter.dev/get-started/codelab). Objetivo: entender qué es un **widget**, que la UI es un **árbol** de widgets, `StatelessWidget` vs `StatefulWidget`, y el ciclo `build()`.
3. **Layouts** — [docs.flutter.dev/ui/layout](https://docs.flutter.dev/ui/layout). Objetivo: `Row`, `Column`, `Expanded`, `Padding`, `ListView`, `Scaffold`/`AppBar`. Con esto lees el 90 % de las pantallas.
4. **Vocabulario visual** — la lista [Widget of the Week](https://www.youtube.com/playlist?list=PLjxrf2q8roU23XGwz3Km7sQZFTdB996iG) (vídeos de 1–2 min). No para memorizar: para saber que existe.
5. **Riverpod, solo la idea** — en [riverpod.dev](https://riverpod.dev), la página de conceptos. Objetivo: entender qué es un *provider* (un valor observable y sustituible) y qué hace `ref.watch`. El cómo lo usamos nosotros exactamente te lo cuenta `ARCHITECTURE.md` §4 — no te pierdas en los tutoriales genéricos de internet, nuestro patrón está cerrado.

💡 **Cómo usar la IA en esta etapa:** pídele cosas como *«explícame la diferencia entre `final` y `const` en Dart con 3 ejemplos»* o *«¿qué hace este código?»* pegándole cualquier snippet que no entiendas. Es más rápido que buscarlo y puedes repreguntar hasta que encaje.

**Checkpoint de salida de la Semana 0** — sabes responder sin mirar: ¿qué es un widget? ¿por qué `build()` puede ejecutarse muchas veces? ¿qué diferencia hay entre `Future<String>` y `String`? ¿qué pinta `await`? Si dudas en alguna, dedícale una hora más ahí: te la vas a encontrar en el día 3.

## Día 1 — Entorno

Sigue [`GETTING_STARTED.md`](GETTING_STARTED.md) de arriba abajo. Si algo falla (fallará: a todos nos pasó), primero [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md), después la IA con el log completo, y si en ~30 min sigues atascado, pregunta al equipo — está en nuestra cultura, nadie te va a mirar raro.

**Hecho cuando:** la app corre en un emulador con `make run-dev`, tocas un color del theme y ves el hot reload aplicarlo.

## Día 2 — El mapa mental de la plantilla

1. Lee [`ARCHITECTURE.md`](ARCHITECTURE.md) entero, con [`GLOSARIO.md`](GLOSARIO.md) abierto al lado para el vocabulario.
2. Abre `lib/features/products/` y recórrela **en el orden del flujo**: `entity/product.dart` → `domain/repositories/` → `domain/use_cases/` → `data/` → `providers/` → `presentation/controllers/` → `pages/`. Es el mismo viaje que hace un dato desde la API hasta el pixel.
3. 💡 Ejercicio con IA: abre Claude Code en el repo y pídele *«explícame el recorrido completo de una petición en la feature products, archivo por archivo, como si fuera nuevo en el equipo»*. Después comprueba que lo que te ha contado cuadra con lo que has leído — detectar cuándo la IA se equivoca también es parte del entrenamiento.

**Hecho cuando:** puedes dibujar en un papel las tres capas y explicar por qué `presentation` no puede importar un DTO.

## Días 3–4 — Tu primera feature

Sigue [`TUTORIAL_PRIMERA_FEATURE.md`](TUTORIAL_PRIMERA_FEATURE.md): construirás la feature `todos` completa (API real → pantalla), tecleando cada capa. Consejo: **no copies-pegues a ciegas** — tras cada paso, pregúntate (o pregúntale a la IA) por qué ese archivo va en esa carpeta.

## Día 5 — Tests y primera PR

1. [`TESTING.md`](TESTING.md): escribe los tests del tutorial.
2. [`EJERCICIOS.md`](EJERCICIOS.md): haz al menos los tres primeros.
3. Pide a tu buddy una tarea pequeña real y abre tu **primera PR** siguiendo las reglas del [`PLAYBOOK.md`](PLAYBOOK.md). El objetivo de tu primera semana es mergear algo, aunque sea mínimo.

## Si te atascas

| Situación | Primer movimiento |
|---|---|
| No entiendo un término | [`GLOSARIO.md`](GLOSARIO.md), luego IA |
| No entiendo un código | Pídele a la IA que te lo explique línea a línea |
| Un comando/build falla | [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md), luego IA con el log |
| No sé dónde va mi código | [`ARCHITECTURE.md`](ARCHITECTURE.md) §2 y §8 |
| Llevo 30 min bloqueado | Pregunta al equipo. En serio. Es la regla. |
