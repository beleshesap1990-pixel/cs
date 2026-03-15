#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="${GAME_DIR:-$ROOT_DIR/game}"
DIST_DIR="${DIST_DIR:-$ROOT_DIR/dist}"

ENGINE_VERSION="${ENGINE_VERSION:-1.2.2}"
CSCLIENT_VERSION="${CSCLIENT_VERSION:-latest}"

echo "Running asset download script..."
bash "$ROOT_DIR/setup_assets.sh"

mkdir -p "$DIST_DIR"

echo "Creating valve.zip from cstrike/ and valve/..."
cd "$GAME_DIR"
if [ ! -d "cstrike" ] || [ ! -d "valve" ]; then
  echo "Expected cstrike/ and valve/ folders in $GAME_DIR after running SteamCMD." >&2
  exit 1
fi

zip -r "$DIST_DIR/valve.zip" cstrike valve

cd "$DIST_DIR"

echo "Downloading Xash3D FWGS WebAssembly engine files..."
ENGINE_BASE_URL="https://cdn.jsdelivr.net/npm/xash3d-fwgs@${ENGINE_VERSION}/dist"
for f in raw.js xash.wasm libref_gles3compat.wasm libref_soft.wasm filesystem_stdio.wasm; do
  if [ ! -f "$f" ]; then
    echo "  -> $f"
    curl -fL "$ENGINE_BASE_URL/$f" -o "$f"
  fi
done

echo "Downloading Counter-Strike client wasm libraries..."
CS_BASE_URL="https://cdn.jsdelivr.net/npm/cs16-client@${CSCLIENT_VERSION}/dist"

mkdir -p "$DIST_DIR/cl_dlls" "$DIST_DIR/dlls"

if [ ! -f "cl_dlls/menu_emscripten_wasm32.wasm" ]; then
  curl -fL "$CS_BASE_URL/cl_dll/menu_emscripten_wasm32.wasm" -o "cl_dlls/menu_emscripten_wasm32.wasm"
fi

if [ ! -f "dlls/cs_emscripten_wasm32.so" ]; then
  curl -fL "$CS_BASE_URL/dlls/cs_emscripten_wasm32.so" -o "dlls/cs_emscripten_wasm32.so"
fi

if [ ! -f "cl_dlls/client_emscripten_wasm32.wasm" ]; then
  curl -fL "$CS_BASE_URL/cl_dll/client_emscripten_wasm32.wasm" -o "cl_dlls/client_emscripten_wasm32.wasm"
fi

echo "Copying frontend files into dist/..."
cp "$ROOT_DIR/index.html" "$DIST_DIR/index.html"

echo "Build complete. dist/ is ready for deployment."

