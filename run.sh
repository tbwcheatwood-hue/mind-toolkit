#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE_BIN="$SCRIPT_DIR/build/linux/x64/release/bundle/mind_toolkit"

export PATH="$HOME/.local/bin:$PATH"

if [ ! -x "$BUNDLE_BIN" ]; then
  echo "Building Mind Toolkit Linux release bundle..."
  (cd "$SCRIPT_DIR" && flutter build linux --release)
fi

exec "$BUNDLE_BIN" "$@"
