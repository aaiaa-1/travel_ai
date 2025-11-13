#!/usr/bin/env bash
# demo_personalized_accuracy.sh
# Usage: ./demo_personalized_accuracy.sh [BASE_URL]
# Default BASE_URL: http://localhost:3000/api/v1

set -euo pipefail

BASE_URL="${1:-http://localhost:3000/api/v1}"

QUERY="Aya Hamza wants to travel to Spain and she wants to visit historical places and experience a flamenco show but doesn't like to walk a lot"

USER_CONTEXT='{"userId":"u_demo"}'

echo "Using BASE_URL=$BASE_URL"
echo

call_endpoint() {
  local id="$1"
  local body="$2"

  echo "=== $id ==="
  curl -sS -X POST "$BASE_URL/accuracy/evaluate-personal" \
    -H "Content-Type: application/json" \
    -d "$body"
  echo
  echo
}

S1_BODY=$(cat <<JSON
{
  "searchQuery": "$QUERY",
  "userContext": $USER_CONTEXT,
  "productResult": {
    "id": "s1",
    "country": "spain",
    "city": "barcelona",
    "type": "hotel",
    "title": "Hotel Ramblas Barcelona",
    "snippet": "Budget hotel near La Rambla and the Gothic Quarter · €130/night",
    "url": "https://ex.com/hotel-ramblas"
  }
}
JSON
)

S2_BODY=$(cat <<JSON
{
  "searchQuery": "$QUERY",
  "userContext": $USER_CONTEXT,
  "productResult": {
    "id": "s2",
    "country": "spain",
    "city": "madrid",
    "type": "activity",
    "title": "Madrid City Walking Tour",
    "snippet": "2-hour guided tour through Puerta del Sol and Plaza Mayor · €25/person",
    "url": "https://ex.com/madrid-walk"
  }
}
JSON
)

S3_BODY=$(cat <<JSON
{
  "searchQuery": "$QUERY",
  "userContext": $USER_CONTEXT,
  "productResult": {
    "id": "s3",
    "country": "spain",
    "city": "sevilla",
    "type": "activity",
    "title": "Flamenco Show in Seville",
    "snippet": "Authentic nightly flamenco performance · €40 · cultural experience",
    "url": "https://ex.com/flamenco-seville"
  }
}
JSON
)

call_endpoint "Hotel Ramblas Barcelona (s1)" "$S1_BODY"
call_endpoint "Madrid City Walking Tour (s2)" "$S2_BODY"
call_endpoint "Flamenco Show in Seville (s3)" "$S3_BODY"
