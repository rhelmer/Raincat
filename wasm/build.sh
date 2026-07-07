#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/wasm/dist"

mkdir -p "$OUT"

echo "Building Raincat WASM (exporting artifacts only, not a full image)..."
docker buildx build \
  -f "$ROOT/wasm/Dockerfile" \
  --target export \
  --output "type=local,dest=$OUT" \
  "$ROOT"

echo "Copying static assets..."
rm -rf "$OUT/data"
cp -R "$ROOT/data" "$OUT/data"
cp "$ROOT/wasm/index.html" "$OUT/index.html"
cp "$ROOT/wasm/_headers" "$OUT/_headers"

echo "Done. Serve with: cd wasm/dist && python3 -m http.server 8000"
echo "Then open http://localhost:8000"
