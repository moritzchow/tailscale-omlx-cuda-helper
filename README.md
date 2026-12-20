# tailscale-omlx-cuda-helper

Wrapper image around `jundot/omlx-cuda-helper` that starts Tailscale first, then runs `omlx-cuda-helper`.

## Required env (set as secrets in Runpod)
- `TS_AUTHKEY`

## Optional env
- `TS_HOSTNAME` (default: runpod-omlx-helper)
- `OMLX_PAIR_TARGET` (if set, uses `--no-mdns --pair <target>`)
- `OMLX_STATE_DIR` (default: /data)
