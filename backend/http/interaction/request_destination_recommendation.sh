#!/usr/bin/env bash
set -euo pipefail


# stream通信のため.httpが不可なので.sh
BASE_URL = "http://localhost:8080"
DEV_BASE_URL = "https://api-dev.tech11-handson.ca26.ca-developers.io"
BEARER_TOKEN=""
PARTY_ID=""

buf curl \
  --schema proto \
  --protocol connect \
  -H "Authorization: Bearer ${BEARER_TOKEN}" \
  --data "{\"party_id\":\"${PARTY_ID}\"}" \
  "${BASE_URL%/}/public.interaction.v1.DestinationRecommendationService/RequestDestinationRecommendation"
