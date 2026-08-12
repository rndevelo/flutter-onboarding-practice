#!/usr/bin/env bash
#
# Renames the Flutter template to a new project name.
# Run this once when starting a new project from this template.
#
# Usage: ./scripts/rename_template.sh

set -euo pipefail

OLD_PACKAGE="flutter_template"
OLD_BUNDLE="com.example.flutter_template"

echo "=== Flutter Template Rename Script ==="
echo ""

read -rp "New project name (snake_case, e.g. my_app): " NEW_PACKAGE
read -rp "New bundle ID (e.g. com.mycompany.myapp): " NEW_BUNDLE
read -rp "New app display name (e.g. My App): " NEW_DISPLAY_NAME

if [[ -z "$NEW_PACKAGE" || -z "$NEW_BUNDLE" || -z "$NEW_DISPLAY_NAME" ]]; then
  echo "❌ All fields are required."
  exit 1
fi

echo ""
echo "Renaming '$OLD_PACKAGE' → '$NEW_PACKAGE'"
echo "Bundle ID: '$OLD_BUNDLE' → '$NEW_BUNDLE'"
echo "Display: '$NEW_DISPLAY_NAME'"
echo ""

# Rename package in Dart files
find lib test -name "*.dart" -exec sed -i '' \
  "s/package:${OLD_PACKAGE}/package:${NEW_PACKAGE}/g" {} \;

# Rename in pubspec.yaml
sed -i '' "s/^name: ${OLD_PACKAGE}/name: ${NEW_PACKAGE}/" pubspec.yaml

# Replace display name in app.dart and app.arb
sed -i '' "s/Flutter Template/${NEW_DISPLAY_NAME}/g" \
  lib/app/app.dart \
  l10n/app_en.arb \
  l10n/app_es.arb 2>/dev/null || true

echo "✅ Dart sources updated."
echo ""
echo "Next steps:"
echo "  1. Update Android bundle ID in android/app/build.gradle.kts"
echo "  2. Update iOS bundle ID in Xcode → Runner → Signing & Capabilities"
echo "  3. Run: flutter pub get && make codegen"
echo "  4. Run: flutter run"
