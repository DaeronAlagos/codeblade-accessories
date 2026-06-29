#!/usr/bin/env bash
# Build CodeBlade token STLs from the source SVG icons.
#
# Produces:
#   - 5 double-sided round status tokens (src/token.scad), one status per face.
#   - 1 hexagonal single-sided HONOUR token (src/honour.scad).
#
# For each icon it pre-processes the SVG (Inkscape: strokes -> filled paths,
# union, simplify) so OpenSCAD can import it as solid geometry, then renders an
# STL plus a preview PNG.
#
# Outputs: STLs in stl/ ; processed SVGs + previews in stl/build/ (gitignored).
# Requires: inkscape, openscad on PATH.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"   # stl/src
STL_DIR="$(dirname "$SCRIPT_DIR")"                           # stl
SRC_SVG="$SCRIPT_DIR/status-tokens"
BUILD="$STL_DIR/build"
PROC="$BUILD/svg"
OUT="$STL_DIR"
SCAD="$SCRIPT_DIR/token.scad"
HONOUR_SCAD="$SCRIPT_DIR/honour.scad"

mkdir -p "$PROC"

# Status pairings — one face each. (Honour is built separately below.)
pairs=(
  "flow:stun"
  "honoured:dishonoured"
  "powered-up:depleted"
  "hidden:spotted"
  "in-cyberspace:disconnected"
)

# Convert one source icon's strokes to filled paths, then simplify to cut node
# count (~70% fewer nodes -> proportionally faster CGAL render and smaller STLs,
# with negligible quality loss at 12mm). Idempotent / cached on mtime.
preprocess() {
  local name="$1"
  local in="$SRC_SVG/$name.svg"
  local out="$PROC/$name.svg"
  [[ -f "$out" && "$out" -nt "$in" && "$out" -nt "${BASH_SOURCE[0]}" ]] && return 0
  inkscape "$in" \
    --actions="select-all;object-stroke-to-path;select-all;path-union;path-simplify;export-area-drawing;export-filename:$out;export-plain-svg;export-do" \
    >/dev/null 2>&1
}

# Echo "<width> <height>" (viewBox units = mm) from a processed icon's header.
dims() {
  local svg="$PROC/$1.svg"
  local w h
  w=$(grep -oE 'width="[0-9.]+' "$svg" | head -1 | grep -oE '[0-9.]+')
  h=$(grep -oE 'height="[0-9.]+' "$svg" | head -1 | grep -oE '[0-9.]+')
  echo "$w $h"
}

for p in "${pairs[@]}"; do
  top="${p%%:*}"; bot="${p##*:}"
  preprocess "$top"
  preprocess "$bot"
  name="${top}-${bot}"
  echo "==> $name"

  read -r tw th < <(dims "$top")
  read -r bw bh < <(dims "$bot")
  args=(
    -D "top_svg=\"../build/svg/$top.svg\"" -D "top_w=$tw" -D "top_h=$th"
    -D "bottom_svg=\"../build/svg/$bot.svg\"" -D "bottom_w=$bw" -D "bottom_h=$bh"
  )

  # STL
  openscad -o "$OUT/$name.stl" "${args[@]}" "$SCAD" >/dev/null 2>&1

  # Preview PNG
  openscad -o "$BUILD/$name.png" --imgsize=500,500 \
    --camera=0,0,0,58,0,30,36 --projection=perspective \
    "${args[@]}" "$SCAD" >/dev/null 2>&1
done

# HONOUR token — special hexagonal, single-sided shape (src/honour.scad).
echo "==> honour"
preprocess honour
read -r hw hh < <(dims honour)
hargs=( -D "icon_svg=\"../build/svg/honour.svg\"" -D "icon_w=$hw" -D "icon_h=$hh" )
openscad -o "$OUT/honour.stl" "${hargs[@]}" "$HONOUR_SCAD" >/dev/null 2>&1
openscad -o "$BUILD/honour.png" --imgsize=500,500 \
  --camera=0,0,0,58,0,30,82 --projection=perspective \
  "${hargs[@]}" "$HONOUR_SCAD" >/dev/null 2>&1

echo "Done. STLs in $OUT/ ; previews in $BUILD/"
