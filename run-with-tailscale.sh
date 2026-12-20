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

# Route outbound connections through Tailscale SOCKS5 proxy (best-effort)
export ALL_PROXY="${ALL_PROXY:-socks5h://127.0.0.1:1055}"
export NO_PROXY="${NO_PROXY:-127.0.0.1,localhost}"

# proxychains config to force TCP connects through tailscaled SOCKS5
cat >/etc/proxychains4.conf <<'EOF'
strict_chain
proxy_dns
[ProxyList]
socks5 127.0.0.1 1055
EOF

exec proxychains4 -f /etc/proxychains4.conf omlx-cuda-helper "${HELPER_ARGS[@]}"

