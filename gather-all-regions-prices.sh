#!/usr/bin/env bash

set -euo pipefail

OUT="${1:-azure-vm-prices.json}"

tmpdir='./outputs'
mkdir -p $tmpdir

cleanup() {
  rm -rf "$tmpdir"
}

regions=$(az account list-locations \
  --query "
    [?metadata.regionCategory=='Recommended']
    | sort_by(@,&name)
    | [].name
  " \
  -o tsv)
regions=`echo "$regions" | tr -d '\r'`

echo "$regions" > regions.json

for region in $regions; do
  echo "Fetching $region"
  echo "..."

  ./fetch-region-prices.sh "$region" \
    > "$tmpdir/$region.json"
done

jq -s 'add | sort_by(.price)' "$tmpdir"/*.json > "$OUT"

echo
echo "Saved to $OUT"
echo

jq '.[0:20]' "$OUT"
