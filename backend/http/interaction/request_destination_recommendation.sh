#!/usr/bin/env bash
set -euo pipefail

# stream通信のため.httpが不可なので.sh
BASE_URL="${BASE_URL:-http://localhost:8080}"
USER_ID="${USER_ID:-33333333-3333-3333-3333-333333333331}"
BEARER_TOKEN="${BEARER_TOKEN:-${USER_ID}}"
PARTY_ID="${PARTY_ID:-22222222-2222-2222-2222-222222222221}"

buf curl \
  --schema proto \
  --protocol connect \
  -H "Authorization: Bearer ${BEARER_TOKEN}" \
  --data "{\"party_id\":\"${PARTY_ID}\"}" \
  "${BASE_URL%/}/public.interaction.v1.DestinationRecommendationService/RequestDestinationRecommendation"
