#!/bin/bash
set -euo pipefail

PREFIX="${PREFIX:-/usr/local}"
BIN_DIR="$PREFIX/bin"

# Ensure target bin dir exists (or fallback)
if [ ! -d "$BIN_DIR" ]; then
  mkdir -p "$BIN_DIR" 2>/dev/null || true
fi

# fallback
if [ ! -w "$BIN_DIR" ]; then
  BIN_DIR="$HOME/.local/bin"
  mkdir -p "$BIN_DIR"
  echo "ℹ️ No permission for $PREFIX/bin, using $BIN_DIR"
fi

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
INSTALL_PREFIX="${BIN_DIR%/bin}"
SHARE_DIR="$INSTALL_PREFIX/share/asset-pack"

# Install executable
install -m 0755 "$SCRIPT_DIR/bin/asset-pack" "$BIN_DIR/asset-pack"

# Install builtin resources (presets/templates)
mkdir -p "$SHARE_DIR/presets" "$SHARE_DIR/templates"

for f in "$SCRIPT_DIR/presets"/*.json; do
  [ -f "$f" ] || continue
  install -m 0644 "$f" "$SHARE_DIR/presets/$(basename "$f")"
done

for f in "$SCRIPT_DIR/templates"/*; do
  [ -f "$f" ] || continue
  install -m 0644 "$f" "$SHARE_DIR/templates/$(basename "$f")"
done

echo "✅ Installed: $BIN_DIR/asset-pack"
echo "✅ Resources: $SHARE_DIR"
echo "Try: asset-pack doctor"
