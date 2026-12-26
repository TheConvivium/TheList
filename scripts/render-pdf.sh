#!/usr/bin/env bash
# Render Home.md (or another page) to PDF with Pandoc.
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
OUT=${2:-$ROOT/Home.pdf}
CSS="$HERE/print.css"

PANDOC=${PANDOC:-$(command -v pandoc || true)}
WEASYPRINT=${WEASYPRINT:-$(command -v weasyprint || true)}
[ -n "$PANDOC" ] || { echo "pandoc not found; set PANDOC" >&2; exit 1; }
[ -n "$WEASYPRINT" ] || { echo "weasyprint not found; set WEASYPRINT" >&2; exit 1; }

# Put the weasyprint executable on PATH so pandoc's --pdf-engine=weasyprint finds it.
PATH="$(dirname "$WEASYPRINT"):$PATH" "$PANDOC" \
  --from gfm \
  --standalone \
  --metadata title="$(basename "$SRC" .md)" \
  --css "$CSS" \
  --pdf-engine=weasyprint \
  --output "$OUT" \
  "$SRC"

echo "Wrote $OUT"
