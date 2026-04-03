#!/bin/sh
set -e

CONFIG_PATH="${CONFIG_PATH:-/etc/vllm/router.yml}"

# If no config file exists, pass raw CLI args straight to vllm-router
if [ ! -f "$CONFIG_PATH" ]; then
  echo "[entrypoint] No config at $CONFIG_PATH – forwarding raw args to vllm-router"
  exec vllm-router "$@"
fi

echo "[entrypoint] Loading config from $CONFIG_PATH"

# --- Extract values with yq (mikefarah/yq) ---

ROUTING_LOGIC=$(yq -r '.routing_logic // "roundrobin"' "$CONFIG_PATH")
HOST=$(yq -r '.host // "0.0.0.0"' "$CONFIG_PATH")
PORT=$(yq -r '.port // 8080' "$CONFIG_PATH")
BACKEND=$(yq -r '.backend // "vllm"' "$CONFIG_PATH")
HEALTH_CHECK_INTERVAL=$(yq -r '.health_check_interval_secs // 30' "$CONFIG_PATH")
REQUEST_TIMEOUT=$(yq -r '.request_timeout_secs // 300' "$CONFIG_PATH")
RETRY_MAX_RETRIES=$(yq -r '.retry_max_retries // 3' "$CONFIG_PATH")
EXTRA_ARGS=$(yq -r '.extra_args // ""' "$CONFIG_PATH")

# --- Map routing_logic to --policy value ---
case "$ROUTING_LOGIC" in
  roundrobin)  POLICY="round_robin" ;;
  *)           POLICY="$ROUTING_LOGIC" ;;
esac

# --- Collect all static backend URLs ---
WORKER_URLS=$(yq -r '
  .static_models | to_entries[].value.static_backends[]
' "$CONFIG_PATH")

if [ -z "$WORKER_URLS" ]; then
  echo "[entrypoint] WARNING: no worker URLs found in config"
fi

# Build the --worker-urls argument list (space-separated)
WORKER_URLS_ARGS=""
for url in $WORKER_URLS; do
  WORKER_URLS_ARGS="$WORKER_URLS_ARGS $url"
done

# --- Build the full command ---
set -- \
  --host "$HOST" \
  --port "$PORT" \
  --backend "$BACKEND" \
  --worker-urls $WORKER_URLS_ARGS \
  --policy "$POLICY" \
  --health-check-interval-secs "$HEALTH_CHECK_INTERVAL" \
  --request-timeout-secs "$REQUEST_TIMEOUT" \
  --retry-max-retries "$RETRY_MAX_RETRIES" \
  $EXTRA_ARGS

echo "[entrypoint] exec vllm-router $*"
exec vllm-router "$@"
