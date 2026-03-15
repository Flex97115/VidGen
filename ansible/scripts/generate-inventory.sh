#!/usr/bin/env bash
set -euo pipefail

POD_ID=$(cd infrastructure/runpod/setup-pod && terragrunt output -raw pod_id)
echo "Pod ID: $POD_ID"

QUERY='{"query":"{ pod(input: {podId: \"'$POD_ID'\"}) { runtime { ports { ip privatePort publicPort type } } } }"}'

POD_IP=""
SSH_PORT=""
ATTEMPTS=0
MAX_ATTEMPTS=20

echo "Waiting for pod to be ready..."
while [ $ATTEMPTS -lt $MAX_ATTEMPTS ]; do
    RESPONSE=$(curl -sf "https://api.runpod.io/graphql?api_key=$RUNPOD_API_KEY" \
        -H "Content-Type: application/json" \
        -d "$QUERY")

    POD_IP=$(echo "$RESPONSE" | jq -r '.data.pod.runtime.ports // empty | .[] | select(.privatePort == 22) | .ip' 2>/dev/null || true)
    SSH_PORT=$(echo "$RESPONSE" | jq -r '.data.pod.runtime.ports // empty | .[] | select(.privatePort == 22) | .publicPort' 2>/dev/null || true)

    if [ -n "$POD_IP" ] && [ "$POD_IP" != "null" ]; then
        break
    fi

    ATTEMPTS=$((ATTEMPTS + 1))
    echo "Not ready yet ($ATTEMPTS/$MAX_ATTEMPTS), retrying in 15s..."
    sleep 15
done

if [ -z "$POD_IP" ] || [ "$POD_IP" = "null" ]; then
    echo "ERROR: Pod did not start after $((MAX_ATTEMPTS * 15))s."
    exit 1
fi

sed "s/\${pod_ip}/$POD_IP/g; s/\${pod_ssh_port}/$SSH_PORT/g" \
    ansible/inventory.yml.tpl > ansible/inventory.yml
echo "Inventory generated → $POD_IP:$SSH_PORT"