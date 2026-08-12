# Mejoras consolidadas para el template Flutter

## 1. Objetivo

Definir una versión mejorada del template Flutter, alineada con la arquitectura objetivo y con una base más completa para proyectos reales, manteniendo el equilibrio entre **solidez técnica**, **reutilización**, **claridad para nuevos desarrolladores** y **utilidad para generación asistida por IA**.

---

## 2. Decisiones ya tomadas

### Estructura y arquitectura

* **No es necesario renombrar las capas** por números.
* **Sí hay que extraer `entity` fuera de `domain`**, para dejarla como capa separada y compartida.
* Las **rutas se mantendrán separadas por features**.
* Se usará **Riverpod SIN etiquetas ni code generation**.
* Se adoptarán **tipos de respuesta sealed por caso de uso**.
* Se añadirá `ref.mounted` tras operaciones async en controladores.
* Se añadirán **barrels por capa**.
* Se añadirá `main.mocked.dart`.

* Se integrará **OpenAPI** con generación de cliente y script de soporte. Dejamos solo el script sin ejemplo implementado
* Se añadirá soporte para **BDD testing**.

### Configuración y entorno

* Se usará **configuración por entorno con `--dart-define-from-file`**.
* Se añadirán **flavors**. Incluidos por entorno para poder tener distintos bundleId/packageName, nombre de app, API keys, Firebase configs, etc..

### Calidad y proceso

* **Sí se forzará Conventional Commits**.
* Se añadirán **git hooks**.

### Auth y capacidades base

LO QUITAMOS

### Design System

* El **Design System no se añadirá todavía**.
* Se incorporará cuando exista una base clara proporcionada por diseño.

### Observabilidad

PARA LUEGO

* La herramienta por defecto para:

  * **crash reporting** → Firebase
  * **analytics** → Firebase

### Capacidades adicionales a incluir

PARA LUEGO

* **Biometría**
* **Ubicación**
* **Notificaciones push** con Firebase
* **Notificaciones locales**

---

## 3. Cambios consolidados

### 3.1. Estructura de capas

* Mantener la estructura actual por feature.
* **Extraer `entity` fuera de `domain`**.
* Objetivo:

  * dejar claro que las entidades son compartidas,
  * evitar acoplarlas a la lógica de dominio,
  * facilitar su uso desde `data` y `domain`.

### 3.2. Entidades

* Usar **Freezed** para entidades.
* Mantenerlas limpias:

  * sin Flutter,
  * sin Riverpod,
  * sin dependencias de infraestructura.

  FALTA DEFINIR UN PAQUETE DE SERIALIZACION DE JSON. 

### 3.3. Casos de uso

* Sustituir el patrón genérico `Result<T>` en use cases por **resultados sealed específicos por caso de uso**.
* Cada caso de uso debe devolver algo del estilo:

  * `LoginSuccess`
  * `LoginInvalidCredentials`
  * `LoginNetworkError`
* Los casos de uso deben contener **lógica real**, no ser solo pass-through al repositorio.

### 3.4. Presentation / estado

* Usar **Riverpod SIN annotations** Sin `riverpod_generator` sin codigo generado.
* Añadir `ref.mounted` después de cada `await`.
* Eliminar el patrón de doble loading:

  * no combinar `AsyncValue<T>` con estados internos `.loading()`.
* Mantener una organización pragmática de estado:

  * estados de vista simples pueden vivir junto al notifier,
  * estados más complejos o reutilizables pueden ir separados.

### 3.5. Rutas y navegación

* Mantener la **navegación centralizada**.
* Aun así, la definición debe contemplar:

  * rutas limpias,
  * anidamiento,
  * `ShellRoute` cuando aplique,
  * deep linking,
  * compatibilidad razonable con web.
* Favorecer el estilo declarativo con GoRouter.

### 3.6. Configuración por entorno y flavors

* Usar `--dart-define-from-file`.
* Añadir configuraciones por entorno en JSON.
* Añadir **flavors** como base mínima:

  * `develop`
  * `production`
* Idealmente dejar preparado también:

  * `staging` / `preproduction`

### 3.7. OpenAPI

* Añadir capa de integración basada en cliente generado.
* Incorporar:

  * carpeta `generated/`,
  * wrappers desde `data`,
  * **script de generación OpenAPI**.
* Las features no deben depender directamente del código generado.

### 3.8. Testing

* Mantener:

  * unit tests,
  * widget tests,
  * integration tests.
* Añadir:

  * **BDD testing**
  * Gherkin / `bdd_widget_test`
  * pasos compartidos
* Añadir también:

  * **golden tests**

### 3.9. Tooling y automatización

* Añadir: (RECUPERAR!)

  * `Makefile`
  * scripts de setup
  * script de renombrado del template
  * scripts de build/test/generación
* Añadir **git hooks** con una solución como Lefthook o equivalente.
* Forzar: (FICHERO settings.json. + analisysoptions.json

  * format
  * analyze
  * checks mínimos de calidad
* Aplicar **Conventional Commits**.

### 3.10. Internacionalización

* Añadir base de i18n desde el inicio.
* Idiomas mínimos:

  * `es`
  * `en`

### 3.11. Storage y seguridad

* Añadir patrón de almacenamiento local simple:

  * `KeyValueStorage`
* Añadir almacenamiento seguro:

  * `flutter_secure_storage`
* Preferencia:

  * que cada feature pueda definir/extender sus propias keys.

### 3.12. Auth

* Añadir módulo base de autenticación con:

  * Google Sign-In
  * Apple Sign-In
  * login usuario/password
  * OAuth/OpenID con `flutter_appauth`
* Preparar:

  * interceptores Bearer
  * route guards
  * soporte para refresh token si aplica

### 3.13. Observabilidad y errores

* Añadir **logger estándar**, pero se decidirá más adelante cuál reutilizar.
* Añadir:

  * manejador global de errores
  * `ErrorReporter` abstracto
  * implementación por defecto con **Firebase Crashlytics**
* Añadir **Analytics** abstracto con implementación por defecto en **Firebase Analytics**.

### 3.14. Conectividad y utilidades base

COMO PAQUETE COMO OTRAS COSAS. 

* Añadir:

  * `ConnectivityNotifier`
  * banners offline
* Añadir estructura reutilizable para:

  * validadores de formularios,
  * paginación (`PaginatedState<T>`),
  * operaciones de escritura,
  * búsquedas con validación.

### 3.15. Capacidades de dispositivo y plataforma

Añadir ejemplos o base reusable para:

* **Biometría**
* **Ubicación**
* **Notificaciones push** con Firebase
* **Notificaciones locales**
* **Deep linking**
* Base para App Links / Universal Links

### 3.16. Caché

* Añadir soporte para:

  * caché de red configurable por endpoint 

  * caché de imágenes OJO!!! que esto no es tan positivo en varios casos (peta memoria, falla run)
* Puede estar como base o ejemplo reusable.

### 3.17. CI/CD

SÍ, vamos a centrar en Bitbucket. 

* Añadir ejemplos base de pipeline para:

  * GitHub Actions
  * GitLab CI
  * Bitbucket Pipelines
* Mínimos recomendados:

  * format/analyze
  * tests
  * coverage
  * build

---

## 4. Cambios concretos a incluir en la siguiente versión del template

### Alta prioridad

* Extraer `entity` fuera de `domain`
* Freezed para entidades
* Riverpod annotations + codegen
* Use cases con resultados sealed
* Añadir `ref.mounted`
* Eliminar doble estado de carga
* Configuración por entorno con `--dart-define-from-file`
* Añadir flavors
* `main.mocked.dart`
* Barrels por capa
* OpenAPI + script
* i18n base
* Git hooks
* Conventional Commits

### Prioridad media

* Auth base:

  * Google
  * Apple
  * user/password
  * `flutter_appauth`
* Storage local y seguro
* Logger
* Error boundary
* Firebase Crashlytics
* Firebase Analytics
* Connectivity
* Paginación reusable
* Validadores
* Deep linking

### Prioridad media/alta como capacidades base útiles

* Biometría
* Ubicación
* Push notifications con Firebase
* Notificaciones locales

### Prioridad posterior / ampliación

* Caché de red
* Caché de imágenes
* Features estándar tipo home/auth de ejemplo
* Design System cuando exista base válida desde diseño

---

## 5. Temas que se dejan definidos

### Logger

* Se añadirá más adelante.
* Se reutilizará uno ya existente.

### Design System

* Se incorporará cuando se disponga de un DS base válido.

### Crash reporting y analytics

* Solución por defecto: **Firebase**.

### Navegación

* Se mantiene **centralizada**.

---

## 6. Resultado esperado

El template debe quedar preparado para servir como base real de proyecto, con:

* arquitectura consistente,
* base sólida para features habituales,
* configuración por entornos,
* testing amplio,
* observabilidad,
* integraciones comunes,
* y suficiente estructura para que tanto desarrolladores como herramientas de IA puedan trabajar con patrones claros y reutilizables.

---

## 7. Resumen ejecutivo

La siguiente evolución del template debe centrarse en:

* separar correctamente `entity`,
* mejorar use cases con sealed results,
* adoptar Riverpod moderno con codegen,
* añadir configuración por entorno y flavors,
* incorporar auth realista,
* preparar observabilidad con Firebase,
* incluir capacidades frecuentes de app moderna:

  * biometría,
  * ubicación,
  * push,
  * notificaciones locales,
* y reforzar testing, tooling y automatización.

Con eso, el template pasa de ser una buena base técnica a una **base de proyecto realmente productiva y reutilizable**.
