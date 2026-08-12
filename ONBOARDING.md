# Onboarding — Equipo Flutter (Hiberus)

> Guía de incorporación al equipo. Versión simple: reglas, cultura y cómo está montado todo.
> Última actualización: 05/08/2026.

## 1. Qué hacemos

Desarrollamos apps móviles multiplataforma en **Flutter** para clientes (El Debate, INECO, Finanzauto, Veolia, EITB…). Todos los proyectos nuevos nacen de la misma **plantilla corporativa** (`flutter-template`, rama `feature/ai-setup`), así que si conoces la plantilla, conoces cualquier proyecto del equipo.

## 2. Cultura de equipo

Tenemos una cultura muy arraigada y es lo primero que se absorbe al llegar. Esto es lo que la define:

- **Somos un equipo dinámico y proactivo.** No esperamos a que las cosas exploten ni a que nos las pidan: si ves un riesgo, una mejora o algo raro, muévelo tú.
- **Comunicación constante.** Hablamos mucho entre nosotros, y a propósito: los bloqueos se comparten el mismo día, las decisiones se cuentan y nadie se guarda información. Si dudas entre avisar o no avisar, avisa.
- **El reporting es parte del trabajo, no un extra.** El avance se reporta con regularidad para que el estado de cada tarea sea visible para el equipo y para quien gestiona el proyecto. Sin reporting no hay visibilidad, y sin visibilidad no hay confianza del cliente.
- **La plantilla es la fuente de verdad.** No inventes arquitectura en un proyecto: si algo falta, se mejora en la plantilla y se propaga.
- **Nada se mergea en rojo.** `flutter analyze` limpio y tests en verde antes de pedir revisión. El linting es estricto a propósito.
- **PRs pequeñas y revisables.** Mejor tres PRs de una cosa que una de tres cosas.
- **El conocimiento se escribe.** Lo que resuelvas y no documentes, lo volverá a sufrir el siguiente. Las convenciones viven en `docs/PLAYBOOK.md`.
- **Pregunta pronto.** Media hora atascado es el límite razonable antes de levantar la mano.

## 3. Reglas de trabajo

- **Repos:** Bitbucket corporativo. Ramas desde `develop`: `feature/...`, `fix/...`, `hotfix/...`; merge por PR con al menos una revisión.
- **Commits:** convencionales (`feat:`, `fix:`, `chore:`…), en el idioma del proyecto, mensaje que explique el porqué.
- **Convenciones de naming, ramas y PRs:** detalladas en el `PLAYBOOK.md` del repo — es lectura obligatoria del día 1.
- **Secretos y keystores:** nunca en el repo ni circulando por Downloads; pídelos por el canal oficial del proyecto.

## 4. Cómo está estructurado un proyecto (la plantilla)

> El detalle completo — estructura de carpetas, startup, capas, y tutoriales de Riverpod, go_router, red y storage — está en **`docs/ARCHITECTURE.md`**. Esto es solo el resumen:

Arquitectura por capas con **feature-first**:

- **Estado:** Riverpod con `AsyncNotifier`.
- **Dominio:** casos de uso (`use case`) que devuelven un **sealed Result** (éxito/error tipados).
- **Navegación:** `go_router`, con las rutas centralizadas en `app_router` (`RoutesProvider`).
- **Modelos:** `Freezed` (inmutables, con `copyWith`/serialización generadas).
- **Flavors nativos** para entornos (dev/pre/prod) en Android e iOS.
- **Arranque de proyecto nuevo:** scaffold desde la rama `feature/ai-setup` de la plantilla + renombrado (ojo: `scripts/rename_template.sh` está desactualizado; a día de hoy el renombrado es manual).

## 5. Setup del día 1

1. Acceso a Bitbucket corporativo y al canal del equipo.
2. Instala Flutter (SDK Dart `^3.11.x`), Xcode y Android Studio; verifica con `flutter doctor`.
3. Clona la plantilla y el proyecto que te asignen; `flutter pub get` y arranca el flavor de dev.
4. Lee `docs/ARCHITECTURE.md` (cómo está montada la app), `docs/PLAYBOOK.md` y el `CLAUDE.md` del repo (contexto para trabajar con IA). Si vienes de cero en Flutter, tu ruta guiada es `docs/ONBOARDING_FLUTTER.md`.
5. Pídele a tu buddy la primera tarea pequeña: el objetivo de la semana 1 es mergear algo, aunque sea mínimo.

## 6. IA en el equipo

Usamos asistentes de IA (Claude Code, entre otros) como herramienta de trabajo diaria. Cada repo lleva su `CLAUDE.md` con el contexto del proyecto — mantenlo al día cuando cambies cosas estructurales. Las decisiones de plataforma de IA del equipo están aún en definición; mientras tanto, no subas código de cliente a herramientas no aprobadas.

## 7. A quién preguntar

- **Plantilla y arquitectura:** J.T. (autor original de la plantilla) y S.M.
- **Accesos y entornos:** responsable del proyecto correspondiente.
- Si no sabes a quién: pregunta en el canal del equipo, siempre hay alguien que lo sabe.
