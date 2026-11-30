#!/usr/bin/env bash
# Ajan 0 — ARB parçalarını birleştirir ve lib/l10n/ altındaki Dart kodunu üretir.
# Paralel ajanlar aynı anda çağırabilir; flock ile sıraya girer.
set -euo pipefail
cd "$(dirname "$0")/.."
exec 9>.dart_tool/l10n.lock
flock 9
dart run tool/merge_arb.dart
flutter gen-l10n >/dev/null
