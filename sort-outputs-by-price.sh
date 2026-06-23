#!/usr/bin/env bash

set -euo pipefail

INPUT_DIR="${1:-outputs}"
OUTPUT_FILE="${2:-all-regions-sorted-by-price.json}"

jq -s '
  add
  | sort_by(.price)
' "$INPUT_DIR"/*.json > "$OUTPUT_FILE"

echo "Wrote $OUTPUT_FILE"
echo "Entries: $(jq length "$OUTPUT_FILE")"