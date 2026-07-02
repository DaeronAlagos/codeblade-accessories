#!/usr/bin/env bash
# Generate card HTML and render print.html -> PDF (+ PNG previews).
# Usage: ./build.sh [file_name ...]   (no args = all 38)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/../"          # cards/ (gitignored output)

python3 "$HERE/generate.py" "$@"

CHROME="$(command -v chromium || command -v chromium-browser || command -v google-chrome-stable)"
"$CHROME" --headless --no-sandbox --disable-gpu \
  --print-to-pdf="$OUT/cards.pdf" \
  --no-pdf-header-footer \
  "file://$OUT/print.html" 2>/dev/null

echo "wrote $OUT/cards.pdf"

# Optional PNG preview of the first two pages (front+back of first card).
if command -v pdftoppm >/dev/null; then
  pdftoppm -png -r 200 -f 1 -l 2 "$OUT/cards.pdf" "$OUT/preview" >/dev/null
  echo "wrote $OUT/preview-*.png"
fi
