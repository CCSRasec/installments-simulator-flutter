#!/usr/bin/env bash
# Pipeline completa na máquina; o GitHub Actions roda este mesmo script.
# Uso: scripts/ci.sh [--skip-build]
set -euo pipefail
cd "$(dirname "$0")/.."

if command -v fvm >/dev/null 2>&1; then
  FLUTTER="fvm flutter"
  DART="fvm dart"
else
  FLUTTER="flutter"
  DART="dart"
fi

COVERAGE_MIN="${COVERAGE_MIN:-90}"

echo "==> Dependências"
$FLUTTER pub get

echo "==> Formatação"
$DART format --output=none --set-exit-if-changed lib test integration_test tool

echo "==> Análise estática (warnings e infos quebram o build)"
$FLUTTER analyze --fatal-infos --fatal-warnings

echo "==> Testes com cobertura"
$FLUTTER test --coverage

echo "==> Cobertura mínima (domínio + cubits >= ${COVERAGE_MIN}%)"
$DART run tool/coverage_report.dart "$COVERAGE_MIN"

if [[ "${1:-}" != "--skip-build" ]]; then
  echo "==> APK debug do flavor dev (não precisa de aparelho)"
  $FLUTTER build apk --flavor dev --debug
  echo "APK: build/app/outputs/flutter-apk/app-dev-debug.apk"
fi
