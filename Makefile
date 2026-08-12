.PHONY: setup get codegen test analyze format run-dev run-staging run-prod run-mocked clean rename

## Install dependencies and git hooks
setup:
	flutter pub get
	lefthook install

## Fetch packages
get:
	flutter pub get

## Run code generation (Freezed, Riverpod, JSON)
codegen:
	dart run build_runner build --delete-conflicting-outputs

## Watch and re-generate on file changes
codegen-watch:
	dart run build_runner watch --delete-conflicting-outputs

## Run all tests
test:
	flutter test

## Run tests with coverage
test-coverage:
	flutter test --coverage
	genhtml coverage/lcov.info -o coverage/html

## Analyze code
analyze:
	flutter analyze

## Format code
format:
	dart format lib test

## Run app in develop environment
run-dev:
	flutter run --dart-define-from-file=envs/develop.json -t lib/main.dart

## Run app in staging environment
run-staging:
	flutter run --dart-define-from-file=envs/staging.json -t lib/main.dart

## Run app in production environment
run-prod:
	flutter run --dart-define-from-file=envs/production.json -t lib/main.dart

## Run app with mocked services
run-mocked:
	flutter run --dart-define-from-file=envs/develop.json -t lib/main.mocked.dart

## Generate API client from openapi.yaml
generate-api:
	./scripts/generate_api.sh

## Clean build artifacts
clean:
	flutter clean
	dart run build_runner clean

## Rename the template to a new project name (interactive)
rename:
	./scripts/rename_template.sh
