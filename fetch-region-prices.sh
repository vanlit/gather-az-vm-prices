#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <region>" >&2
  exit 1
fi

REGION="$1"

#
# Build a JSON object like:
#
# {
#   "Standard_B1s": true,
#   "Standard_B1ls": true,
#   ...
# }
#
AVAILABLE_SKUS="$(
  az vm list-skus \
    --location "$REGION" \
    --resource-type virtualMachines \
    --all \
    -o json |
  jq '
    map(
      select((.restrictions // []) | length == 0)
      | .name
    )
    | map({key: ., value: true})
    | from_entries
  '
)"

url="https://prices.azure.com/api/retail/prices?\$filter=serviceName%20eq%20'Virtual%20Machines'%20and%20armRegionName%20eq%20'$REGION'"

first=1

echo "["

while [[ -n "${url:-}" ]]; do
  json="$(curl -s "$url")"


  echo "$json" > ./last-response.json


  while IFS= read -r item; do
    if [[ $first -eq 0 ]]; then
      echo ","
    fi

    first=0
    echo "$item"

  done < <(
    jq -c \
      --arg region "$REGION" \
      --argjson available "$AVAILABLE_SKUS" '
        .Items[]
        | select(
            .retailPrice != null
            and (.productName | test("Windows"; "i") | not)
            and ($available[.armSkuName] == true)
          )
        | {
            region: $region,
            sku: .armSkuName,
            skuName: .skuName,
            product: .productName,
            meter: .meterName,
            price: .retailPrice,
            currency: .currencyCode,
            unit: .unitOfMeasure
          }
      ' <<< "$json"
  )

  url="$(
    jq -r '.NextPageLink // empty' <<< "$json" |
    tr -d '\r'
  )"

done

echo "]"