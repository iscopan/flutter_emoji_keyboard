#!/usr/bin/env bash
# Downloads the emoji metadata and CLDR annotation files needed by
# generate_emoji_data.dart into tool/data/.
#
# Usage:
#   ./tool/download_sources.sh              # Unicode 17.0, default languages
#   ./tool/download_sources.sh 16_0         # Unicode 16.0
#   ./tool/download_sources.sh 17_0 "en es" # Only English + Spanish
#
# Requirements: curl

set -euo pipefail

VERSION="${1:-17_0}"
LANGS="${2:-en es fr de pt it nl ru zh ja ko ar}"

METADATA_REPO="https://raw.githubusercontent.com/googlefonts/emoji-metadata/main"
CLDR_REPO="https://raw.githubusercontent.com/unicode-org/cldr-json/main/cldr-json/cldr-annotations-full/annotations"
OUT_DIR="$(dirname "$0")/data"

mkdir -p "$OUT_DIR"

echo "▶ Downloading emoji metadata (Unicode $VERSION)…"
curl -sL "$METADATA_REPO/emoji_${VERSION}_ordering.json" \
     -o "$OUT_DIR/emoji_${VERSION}_ordering.json"
echo "  ✓ emoji_${VERSION}_ordering.json"

echo "▶ Downloading CLDR annotations…"
for lang in $LANGS; do
  curl -sL "$CLDR_REPO/$lang/annotations.json" \
       -o "$OUT_DIR/cldr_annotations_${lang}.json"
  echo "  ✓ $lang"
done

echo ""
echo "✅ All source files saved to $OUT_DIR"
echo "   Run: dart run tool/generate_emoji_data.dart --version $VERSION"
