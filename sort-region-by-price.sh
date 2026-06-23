#!/usr/bin/env bash

set -euo pipefail

INPUT_DIR="./outputs"
INPUT_FILE="$INPUT_DIR/${1}.json"

cat "$INPUT_FILE"  | jq 'map(. + {monthlyPrice: (.price * 30 * 24)}) | sort_by(.price)'