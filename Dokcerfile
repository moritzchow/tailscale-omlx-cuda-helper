# Wrapper image for Runpod: adds Tailscale and a PID1 script
FROM jundot/omlx-cuda-helper:latest

SHELL ["/bin/bash", "-lc"]

# Install Tailscale stable for Ubuntu 24.04 (noble) at build time
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl gnupg \
    && install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/noble.noarmor.gpg \
      -o /etc/apt/keyrings/tailscale-archive-keyring.gpg \
    && curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/noble.tailscale-keyring.list \
      -o /etc/apt/sources.list.d/tailscale.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends tailscale \
    && rm -rf /var/lib/apt/lists/*

COPY run-with-tailscale.sh /opt/run-with-tailscale.sh
RUN chmod +x /opt/run-with-tailscale.sh

ENTRYPOINT ["/opt/run-with-tailscale.sh"]
