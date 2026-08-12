#!/usr/bin/env bash
#
# Regenerates the Dart API client from openapi.yaml using openapi-generator-cli.
#
# Prerequisites:
#   brew install openapi-generator
#
# Usage:
#   ./scripts/generate_api.sh

set -euo pipefail

SPEC="openapi.yaml"
OUT="lib/core/api/generated"

echo "Generating Dart client from $SPEC…"

openapi-generator generate \
  --input-spec "$SPEC" \
  --generator-name dart-dio \
  --output "$OUT" \
  --additional-properties=pubName=app_api_client,pubVersion=1.0.0 \
  # --skip-validate-spec

echo "Done. Files written to $OUT"
echo "Run: dart run build_runner build --delete-conflicting-outputs"
