#!/usr/bin/env bash
# Compila el "cerebro" del bot (Dart) a JavaScript para el servidor: bot/src/cerebro.js
set -euo pipefail
cd "$(dirname "$0")/.."
dart compile js -O2 --csp --no-source-maps -o bot/src/cerebro.js bot/cerebro.dart
rm -f bot/src/cerebro.js.deps
echo "Listo: bot/src/cerebro.js"
