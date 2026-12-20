#!/usr/bin/env bash
set -euo pipefail

: "${TS_AUTHKEY:?TS_AUTHKEY is required (set it as a Runpod Secret)}"

# Start tailscaled in userspace mode (works without extra privileges)
tailscaled --tun=userspace-networking --socks5-server=localhost:1055 &
sleep 2

# Bring Tailscale up
tailscale up \
  --authkey="${TS_AUTHKEY}" \
  --hostname="${TS_HOSTNAME:-runpod-omlx-helper}"

# Start the helper
HELPER_ARGS=(--state-dir "${OMLX_STATE_DIR:-/data}" serve)

# Optional: if you set OMLX_PAIR_TARGET, force manual pairing mode
if [[ -n "${OMLX_PAIR_TARGET:-}" ]]; then
  HELPER_ARGS+=(--no-mdns --pair "${OMLX_PAIR_TARGET}")
fi

exec omlx-cuda-helper "${HELPER_ARGS[@]}"
