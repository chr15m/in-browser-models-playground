#!/usr/bin/env bash
set -euo pipefail

DEST_DIR="vendor/needle"
mkdir -p "$DEST_DIR"

BASE_URL="https://huggingface.co/Cactus-Compute"

curl -L -o "$DEST_DIR/whistle.cact" \
  "$BASE_URL/whistle/resolve/main/whistle.cact"

curl -L -o "$DEST_DIR/needle2.cact" \
  "$BASE_URL/needle2/resolve/main/needle2.cact"

curl -L -o "$DEST_DIR/needle3.cact" \
  "$BASE_URL/needle3/resolve/main/needle3.cact"

curl -L -o "$DEST_DIR/needle.wasm" \
  "$BASE_URL/needle3/resolve/main/wasm/needle.wasm"

curl -L -o "$DEST_DIR/needle.js" \
  "$BASE_URL/needle3/raw/main/wasm/needle.js"
