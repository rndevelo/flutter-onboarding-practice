# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run flavors (develop, staging, production)
flutter run --flavor develop -t lib/main_develop.dart --dart-define-from-file=envs/develop.json
flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=envs/staging.json
flutter run --flavor production -t lib/main_production.dart --dart-define-from-file=envs/production.json

# Build APK
flutter build apk --flavor develop -t lib/main_develop.dart --dart-define-from-file=envs/develop.json

# Build IPA (iOS)
flutter build ipa --flavor develop -t lib/main_develop.dart --dart-define-from-file=envs/develop.json

# Run all tests
flutter test

# Run a single test file
flutter test test/features/products/domain/get_products_use_case_test.dart

# Lint / analyze
flutter analyze

# Generate code (freezed models, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Watch mode for codegen
dart run build_runner watch --delete-conflicting-outputs
```

## Architecture

Feature-first Clean Architecture. Each feature lives under `lib/features/<feature>/` and is split into three layers:

```
data/
  data_sources/   # Remote API calls via Dio
  dto/            # Freezed + json_serializable DTOs (has generated .g.dart / .freezed.dart siblings)
  mappers/        # DTO → domain entity conversion
  repositories/   # Implements the domain repository interface
domain/
  entities/       # Plain Dart classes, no framework deps
  repositories/   # Abstract interface
  use_cases/      # Single-method classes; return Result<T>
presentation/
  controllers/    # AsyncNotifier subclasses; hold business logic
  pages/          # UI screens
  providers/      # Riverpod Provider wiring: data source → repo → use case
  state/          # Sealed/freezed state classes consumed by controllers
  widgets/        # Feature-scoped widgets
```

**Shared infrastructure** lives in `lib/core/`:
- `config/` — `AppConfig` loaded from `--dart-define` values; `AppEnvironment` enum (dev/staging/prod)
- `error/` — `Result<T>` sealed type (`Success` / `ResultFailure`), `Failure`, `AppException`
- `network/` — Dio setup, `DioProvider`, `NetworkExceptionMapper`, logging and header interceptors
- `presentation/` — `AppScaffold`, `AppLoadingView`, `AppErrorView`, `AppEmptyView`, `AsyncValue` UI extensions

**App-level** wiring is in `lib/app/`:
- `router/` — go_router setup; routes defined as constants in `AppRoutes`, named in `RouteNames`
- `theme/` — colors, typography, spacing, `AppTheme`
- `app_providers.dart` — top-level Riverpod providers (e.g. `appConfigProvider`)

Entry point is `lib/main.dart` → `lib/bootstrap.dart` → wraps `App` in `ProviderScope`.

## Key conventions

- **Result type**: repositories and use cases return `Result<T>`. Use `.when(success:, failure:)` or the `map`/`dataOrNull` helpers — never throw across layer boundaries.
- **Codegen**: DTOs use `@freezed` + `@JsonSerializable`. After modifying a DTO, regenerate with `build_runner`.
- **DI**: all wiring is done through Riverpod `Provider`s in `*_providers.dart` files per feature. `bootstrap()` accepts `List<Override>` for test/flavor overrides.
- **Linting**: uses `very_good_analysis` with strict mode (`strict-casts`, `strict-inference`, `strict-raw-types`). Generated files are excluded. `public_member_api_docs` and `lines_longer_than_80_chars` are disabled.
- **Testing**: uses `mocktail` for mocks. Tests mirror the `lib/` structure under `test/`.
