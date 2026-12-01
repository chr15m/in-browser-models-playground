#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------
# Pinned Cactus / Needle downloads
#
# Every URL below is pinned to an immutable Hugging Face revision (a 40-char
# commit SHA), so re-running this script always produces byte-identical files.
# Following `main` is deliberately avoided: those files can change under us.
#
#   Cactus runtime      v4.2.2  @ 7a7cdaecce37d83bea9060a1b8be81daba02c00c
#   Needle 3 weights           @ d6c7d6a2e9655505e0f8e23339356dd1705900eb
#   Needle 2 weights           @ 32e9e3a93b205f786929697446ae669cf0a84579
#   Whistle weights            @ 88cb00eeb8928ddbcd410b491584f938ba030b07
#
# These are the same revisions the latest `cactus-compute` client (4.3.1)
# ships in cactus/agent/fetch.py. 4.2.2 is the newest engine release with a
# published `wasm/` build; newer source tags (4.2.3 ... 4.3.1) only ship
# native wheels/binaries, so 4.2.2 is the latest browser runtime.
# ---------------------------------------------------------------------------

DEST_DIR="vendor/needle"
mkdir -p "$DEST_DIR"

HF="https://huggingface.co/Cactus-Compute"

CACTUS_VERSION="4.2.2"
CACTUS_REVISION="7a7cdaecce37d83bea9060a1b8be81daba02c00c"
NEEDLE3_REVISION="d6c7d6a2e9655505e0f8e23339356dd1705900eb"
NEEDLE2_REVISION="32e9e3a93b205f786929697446ae669cf0a84579"
WHISTLE_REVISION="88cb00eeb8928ddbcd410b491584f938ba030b07"

download() {
  local url="$1" out="$2"
  echo "  fetch  $out"
  curl --fail --silent --show-error --location --retry 3 -o "$out" "$url"
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

verify() {
  local file="$1" expected="$2" actual
  actual="$(sha256_of "$file")"
  if [[ "$actual" != "$expected" ]]; then
    echo "checksum mismatch for $file" >&2
    echo "  expected: $expected" >&2
    echo "  actual:   $actual" >&2
    exit 1
  fi
  echo "  ok     $file"
}

echo "Downloading pinned Needle / Cactus artifacts into $DEST_DIR"

# --- Model weights (commit-pinned) -----------------------------------------
download "$HF/needle3/resolve/$NEEDLE3_REVISION/needle3.cact" \
  "$DEST_DIR/needle3.cact"

download "$HF/needle2/resolve/$NEEDLE2_REVISION/needle2.cact" \
  "$DEST_DIR/needle2.cact"

download "$HF/whistle/resolve/$WHISTLE_REVISION/whistle.cact" \
  "$DEST_DIR/whistle.cact"

# --- Cactus runtime, WASM build (release + revision pinned) -----------------
download "$HF/cactus/resolve/$CACTUS_REVISION/releases/$CACTUS_VERSION/wasm/cactus.wasm" \
  "$DEST_DIR/cactus.wasm"

download "$HF/cactus/resolve/$CACTUS_REVISION/releases/$CACTUS_VERSION/wasm/cactus.js" \
  "$DEST_DIR/cactus.js"

# Drop the legacy Needle runtime filenames. Everything now loads the Cactus
# engine directly (cactus.js / cactus.wasm).
rm -f "$DEST_DIR/needle.js" "$DEST_DIR/needle.wasm"

# --- Reproducibility checks -------------------------------------------------
# Checksums from the release manifest:
#   https://huggingface.co/Cactus-Compute/cactus/resolve/$CACTUS_REVISION/releases/$CACTUS_VERSION/manifest.json
echo "Verifying pinned checksums"
verify "$DEST_DIR/cactus.wasm"   "97e7cd983709da956bd9a9baf53ca452d4c82c78a128ca04ec5676310e554b39"
verify "$DEST_DIR/cactus.js"     "5c86183d227d5a4a82f7cc80079fff3d85543841c7086a357953218a4a7f0912"

verify "$DEST_DIR/needle3.cact"  "c9d915eca282ed42d1a09b143b592adb4cc6744ffe2d294adf5cfc5548170c38"
verify "$DEST_DIR/needle2.cact"  "b43aabfcaf1a6db6acf488076eab71d823c08697c7af4521fc1d174b60ede5ba"
verify "$DEST_DIR/whistle.cact"  "b6e02f048568ac5d01a2042556c658061e699acbc0aa2a1439f52f3d461dffeb"

echo "All artifacts downloaded and verified (Cactus $CACTUS_VERSION @ ${CACTUS_REVISION:0:10})."
