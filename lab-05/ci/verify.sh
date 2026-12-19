#!/usr/bin/env bash
set -euo pipefail

# Caddy may need a few seconds to route a newly started stack.
get() {
  curl -fsS --max-time 8 --retry 12 --retry-delay 3 --retry-all-errors "$1"
}

[[ "$(get "$URL/health")" == ok ]]
if [[ "$GITHUB_JOB" == edge ]]; then
  exit 0
fi

digest=${IMAGE##*@}
get "$URL/version" | jq -e --arg digest "$digest" --arg sha "$GITHUB_SHA" \
  '.digest == $digest and .sha == $sha'

ready=$(get "$URL/ready")
jq -e --arg job "$GITHUB_JOB" '.ready and .env == $job and .store == "postgres"' <<< "$ready"
config=$(jq -er .config <<< "$ready")
echo "$GITHUB_JOB ready config hash: $config" >> "$GITHUB_STEP_SUMMARY"

if [[ "$GITHUB_JOB" == integration ]]; then
  # First deployment usually returns 502. Later runs can reach the previous prod.
  code=$(curl -sS --max-time 8 -o /dev/null -w '%{http_code}' "${URL%/integration}/prod/health")
  echo "Before approval, /prod/health returned $code." >> "$GITHUB_STEP_SUMMARY"
  exit 0
fi

# Only prod gets here. Confirm both environments still differ before reporting.
integration_config=$(get "$INTEGRATION/ready" | jq -er .config)
if [[ "$integration_config" == "$config" ]]; then
  echo "::error::Integration and production have identical configuration hashes."
  exit 1
fi

{
  echo '# Lab 05 promotion'
  echo
  echo "- Image digest: $digest"
  echo "- Integration: $INTEGRATION/"
  echo "- Production: $URL/"
  echo "- Run: $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
} | tee PROMOTION.md >> "$GITHUB_STEP_SUMMARY"
