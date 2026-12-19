#!/usr/bin/env bash
set -euo pipefail

cd "$ROOT"
terraform init -input=false -no-color -reconfigure \
  -backend-config="address=${ADDRESS:?Missing state address}" \
  -backend-config="lock_address=${LOCK:?Missing lock address}" \
  -backend-config="unlock_address=$LOCK"

# Only a manual run on main can retire the old Lab 04 containers.
if [[ "$GITHUB_EVENT_NAME" == workflow_dispatch && "$GITHUB_REF" == refs/heads/main &&
      "$GITHUB_JOB" == edge && "$CLEAR_SPACE" == true ]]; then
  [[ "$DOCKER_HOST" == ssh://*@grizik.tech ]]
  containers=$(docker ps -a --filter network=lab-04 --format '{{.ID}} {{.Names}}')
  while read -r id name; do
    case "$name" in
      proxy|web-0|web-1|db) docker rm -f "$id" ;;
    esac
  done <<< "$containers"
fi

terraform plan -input=false -no-color -lock-timeout=60s -out=tfplan
if [[ "$GITHUB_EVENT_NAME" == pull_request ]]; then
  exit 0
fi

[[ "$GITHUB_REF" == refs/heads/main ]]
terraform apply -input=false -no-color -lock-timeout=60s tfplan

# Exit code 2 means the second plan still wants changes. Stop promotion.
terraform plan -input=false -no-color -lock-timeout=60s -detailed-exitcode
url=$(terraform output -raw url)
echo "url=$url" >> "$GITHUB_OUTPUT"
