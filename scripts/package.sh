#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT_DIR/src"
DIST_DIR="$ROOT_DIR/dist"
OUT_ZIP="$DIST_DIR/DWxtream.zip"

mkdir -p "$DIST_DIR"
rm -f "$OUT_ZIP"

python3 - "$SRC_DIR" "$OUT_ZIP" <<'PY'
import os, sys, zipfile

src_dir, out_zip = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out_zip, "w", zipfile.ZIP_DEFLATED) as zf:
    for root, dirs, files in os.walk(src_dir):
        dirs.sort()
        files.sort()
        for f in files:
            if f == ".DS_Store":
                continue
            full = os.path.join(root, f)
            rel = os.path.relpath(full, src_dir)
            zf.write(full, rel)

print(f"Paquete Roku creado: {out_zip} ({os.path.getsize(out_zip) / 1024:.1f} KB)")
PY
