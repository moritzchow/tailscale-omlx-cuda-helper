# Wrapper image for Runpod: adds Tailscale and a PID1 script
FROM jundot/omlx-cuda-helper:latest

SHELL ["/bin/bash", "-lc"]

# Install Tailscale stable for the Ubuntu release used by the base image
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl gnupg \
    && . /etc/os-release \
    && test "$ID" = ubuntu \
    && test -n "$VERSION_CODENAME" \
    && install -d -m 0755 /usr/share/keyrings \
    && curl -fsSL "https://pkgs.tailscale.com/stable/ubuntu/${VERSION_CODENAME}.noarmor.gpg" \
      -o /usr/share/keyrings/tailscale-archive-keyring.gpg \
    && printf 'deb [signed-by=/usr/share/keyrings/tailscale-archive-keyring.gpg] https://pkgs.tailscale.com/stable/ubuntu %s main\n' "$VERSION_CODENAME" \
      > /etc/apt/sources.list.d/tailscale.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends tailscale \
    && rm -rf /var/lib/apt/lists/*

# Install proxychains for SOCKS5 wrapping (userspace; no NET_ADMIN needed)
RUN apt-get update && apt-get install -y --no-install-recommends proxychains4 \
  && rm -rf /var/lib/apt/lists/*

COPY run-with-tailscale.sh /opt/run-with-tailscale.sh
RUN chmod +x /opt/run-with-tailscale.sh

ENTRYPOINT ["/opt/run-with-tailscale.sh"]
