#!/usr/bin/env bash
#
# First-time setup for developers cloning this template.
#
# Usage: ./scripts/setup.sh

set -euo pipefail

echo "=== Flutter Template — Developer Setup ==="
echo ""

# Check Flutter
if ! command -v flutter &>/dev/null; then
  echo "❌ Flutter not found. Install from https://docs.flutter.dev/get-started/install"
  exit 1
fi

# Check Lefthook
if ! command -v lefthook &>/dev/null; then
  echo "⚠️  lefthook not found. Installing via brew…"
  brew install lefthook
fi

echo "→ Installing Flutter dependencies…"
flutter pub get

echo "→ Running code generation…"
dart run build_runner build --delete-conflicting-outputs

echo "→ Installing git hooks…"
lefthook install

echo ""
echo "✅ Setup complete!"
echo ""
echo "Available commands:"
echo "  make run-dev      Run in develop environment"
echo "  make run-mocked   Run with mocked services"
echo "  make test         Run all tests"
echo "  make codegen      Regenerate Freezed / Riverpod / JSON code"
echo "  make rename       Rename template to your project name"
