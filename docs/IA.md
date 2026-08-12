# IA en el equipo — cómo la usamos (y cómo no)

> Aquí la IA no es un experimento: es parte del flujo diario y **todo se vitamina con ella** — el código, los tests, la docu, el debugging. Este doc es el contrato de uso: qué esperamos que hagas con ella y las líneas rojas.

## El principio

**La IA multiplica; el criterio lo pones tú.** Todo lo que entregas lo firmas tú, lo haya tecleado quien lo haya tecleado. La regla operativa que lo resume:

> Si no sabes explicar una línea, no la commitees.

Para quien empieza esto es una ventaja brutal: tienes un tutor senior disponible 24/7 que jamás se cansa de tus preguntas. Úsalo así de literal.

## Setup

- **Claude Code** abierto en la raíz del repo: lee el `CLAUDE.md` del proyecto automáticamente (contexto de arquitectura y convenciones). Mantén ese archivo al día cuando cambies algo estructural — es documentación PARA la IA.
- Esta carpeta `docs/` está escrita para personas **y para agentes**: cuando pidas trabajo a la IA, referencia los docs («siguiendo `docs/ARCHITECTURE.md`») para anclarla a nuestros patrones y no a los genéricos de internet.
- ⚠️ Estado del equipo: la decisión de plataforma de IA corporativa sigue **en definición** (conviven varias herramientas). Mientras tanto: usa solo las herramientas aprobadas en tu proyecto, y ante la duda pregunta ANTES de pegar código en ningún sitio.

## Para qué usarla (con el prompt de ejemplo)

**Aprender** — tu caso principal las primeras semanas:
- *«Explícame `lib/features/products/presentation/controllers/products_list_controller.dart` línea a línea, soy nuevo en Riverpod»*
- *«¿Por qué esta plantilla separa DTO y entidad? Dame un ejemplo de qué se rompería sin mapper»*

**Scaffolding de features** — el flujo del [tutorial, epílogo](TUTORIAL_PRIMERA_FEATURE.md):
- *«Crea la feature `invoices` siguiendo `docs/ARCHITECTURE.md` §8, calcando `features/todos`. Endpoint: … JSON de ejemplo: …»*

**Tests primero o tests después**:
- *«Tests unit para este use case con mocktail, casos success/network/unknown, estilo `docs/TESTING.md`»*

**Debugging** — pégale SIEMPRE el error completo, no tu resumen:
- *«Este es el comando, este el stacktrace completo. Diagnóstico y fix, en este orden»*

**Revisión previa a la PR** — el hábito que más calidad mete:
- *«Revisa mi diff como revisor exigente del equipo: capas de `docs/ARCHITECTURE.md`, manejo de errores, estados de UI, strings sin l10n»*

**Documentar**: pedirle el borrador del `Changes.md`, de un comentario de PR o de la actualización de un doc de esta carpeta. El borrador; la verdad la pones tú.

## Las líneas rojas 🚫

1. **Secretos jamás**: ni keystores, ni tokens, ni credenciales, ni `.env` en ningún prompt. Nunca. (Si pasa: avisa YA para rotarlos — sin drama, pero sin silencio.)
2. **Código de cliente solo en herramientas aprobadas** para ese proyecto. La comodidad no justifica una fuga.
3. **No mergees lo que no entiendes.** «Lo generó la IA» no existe como explicación en una PR: el autor eres tú.
4. **Datos personales** (usuarios, empleados, clientes) anonimizados antes de cualquier prompt.
5. La IA **propone, no decide**: decisiones de arquitectura, versiones o alcance se hablan con el equipo. Si la IA te sugiere desviarte de `ARCHITECTURE.md`, la respuesta es no (o una propuesta de cambio de la plantilla, que es distinto).

## El ciclo virtuoso

La IA trabaja bien aquí porque la docu está bien: `CLAUDE.md`, `docs/ARCHITECTURE.md` y compañía son su contexto. Cada vez que mejoras la documentación, la IA de TODO el equipo mejora con ella. Trátalo como infraestructura: si un prompt tuyo funcionó porque un doc estaba claro, devuelve el favor cuando encuentres uno que no lo esté.
