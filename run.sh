#!/usr/bin/env bash

set -euo pipefail

PORT="${PORT:-14500}"
DISPLAY_ID="${XPRA_DISPLAY:-:100}"
PROFILE_DIR="${CHROMIUM_PROFILE_DIR:-${XDG_CONFIG_HOME:-"$HOME/.config"}/chromium-replit}"

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/xpra-runtime-${UID}}"
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"

for command in chromium xpra; do
  if ! command -v "$command" >/dev/null 2>&1; then
    printf 'Error: %s is not installed or not on PATH.\n' "$command" >&2
    exit 1
  fi
done

if xpra info "$DISPLAY_ID" >/dev/null 2>&1; then
  if (exec 3<>"/dev/tcp/127.0.0.1/$PORT") >/dev/null 2>&1; then
    exec 3>&- 3<&-
    printf 'Chromium preview is already running.\n'
    printf 'Open forwarded port %s in a browser to view Chromium.\n' "$PORT"
    exit 0
  fi
fi

mkdir -p "$PROFILE_DIR"

CHROMIUM_COMMAND=$(printf '%q ' \
  chromium \
  --ignore-gpu-blocklist \
  --no-first-run \
  --no-sandbox \
  --password-store=basic \
  '--simulate-outdated-no-au=Tue, 31 Dec 2099 23:59:59 GMT' \
  --start-maximized \
  --test-type \
  "--user-data-dir=$PROFILE_DIR" \
  https://google.com)

printf 'Open forwarded port %s in a browser to view Chromium.\n' "$PORT"

exec xpra start "$DISPLAY_ID" \
  --daemon=no \
  --bind-tcp="0.0.0.0:$PORT" \
  --html=on \
  --pulseaudio=yes \
  --speaker=on \
  --start-child="$CHROMIUM_COMMAND"
