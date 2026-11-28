#!/usr/bin/env bash
set -euo pipefail

export CI=true

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -d "$HOME/flutter" ]; then
    git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$HOME/flutter"
  fi
  git config --global --add safe.directory "$HOME/flutter" || true
  export PATH="$HOME/flutter/bin:$PATH"
fi

flutter --suppress-analytics config --enable-web
flutter --suppress-analytics pub get
# Disable deprecated Flutter service worker to prevent iOS Safari stuck-boot loops.
flutter --suppress-analytics build web --release --pwa-strategy=none --no-wasm-dry-run --no-web-resources-cdn
