#!/usr/bin/env bash
# Render a page (default input: Home.md at the repo root) to TheList.pdf with Pandoc + WeasyPrint.
#
# Usage: scripts/render-pdf.sh [input.md] [output.pdf]
#
# Needs:
#   pandoc       (set PANDOC, or it is looked up on PATH)
#   weasyprint   (the PDF engine; set WEASYPRINT, or it is looked up on PATH)
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(dirname "$HERE")
SRC=${1:-$ROOT/Home.md}
OUT=${2:-$ROOT/TheList.pdf}
CSS="$HERE/print.css"

PANDOC=${PANDOC:-$(command -v pandoc || true)}
WEASYPRINT=${WEASYPRINT:-$(command -v weasyprint || true)}
[ -n "$PANDOC" ] || { echo "pandoc not found; set PANDOC" >&2; exit 1; }
[ -n "$WEASYPRINT" ] || { echo "weasyprint not found; set WEASYPRINT" >&2; exit 1; }

# Task-list checkboxes become raw HTML spans with the glyph (U+2612 / U+2610).
# Pandoc's task-list reader would otherwise emit a separate <input> box that
# WeasyPrint draws on its own line. Pandoc reads the result from stdin.
sed -E -e 's/^([[:space:]]*)([-*+]) \[[xX]\] /\1\2 <span class="box">\&#x2612;<\/span> /' \
       -e 's/^([[:space:]]*)([-*+]) \[ \] /\1\2 <span class="box">\&#x2610;<\/span> /' "$SRC" |
PATH="$(dirname "$WEASYPRINT"):$PATH" "$PANDOC" \
  --from gfm+smart \
  --standalone \
  --metadata pagetitle="$(basename "$SRC" .md)" \
  --css "$CSS" \
  --pdf-engine=weasyprint \
  --output "$OUT"

echo "Wrote $OUT"
