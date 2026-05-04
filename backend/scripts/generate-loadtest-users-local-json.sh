#!/usr/bin/env bash
set -euo pipefail

output="${1:-loadtest-users-local.json}"

{
  echo "["
  for i in $(seq 1 500); do
    suffix="$(printf "%012d" "${i}")"
    user_id="44444444-4444-4444-4444-${suffix}"
    comma=","
    if [ "${i}" -eq 500 ]; then
      comma=""
    fi
    cat <<JSON
  {
    "user_id": "${user_id}",
    "authorization": "Bearer ${user_id}"
  }${comma}
JSON
  done
  echo "]"
} > "${output}"

echo "wrote ${output}"
