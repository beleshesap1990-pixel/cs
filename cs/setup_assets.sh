#!/usr/bin/env bash
set -euo pipefail

STEAMCMD_DIR="${STEAMCMD_DIR:-$HOME/steamcmd}"
GAME_DIR="${GAME_DIR:-$PWD/game}"

mkdir -p "$STEAMCMD_DIR" "$GAME_DIR"

if ! command -v steamcmd >/dev/null 2>&1; then
  echo "Installing SteamCMD locally into $STEAMCMD_DIR..."
  cd "$STEAMCMD_DIR"
  if [ ! -f steamcmd.sh ]; then
    curl -sqL "https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz" | tar zxf -
  fi
  STEAMCMD="$STEAMCMD_DIR/steamcmd.sh"
else
  STEAMCMD="$(command -v steamcmd)"
fi

USERNAME="${STEAM_USERNAME:-anonymous}"
PASSWORD="${STEAM_PASSWORD:-}"

if [ "$USERNAME" = "anonymous" ]; then
  LOGIN_ARGS="+login anonymous"
else
  if [ -z "$PASSWORD" ]; then
    echo "STEAM_USERNAME is set but STEAM_PASSWORD is empty." >&2
    echo "Please provide credentials via STEAM_USERNAME/STEAM_PASSWORD environment variables." >&2
    exit 1
  fi
  LOGIN_ARGS="+login ${USERNAME} ${PASSWORD}"
fi

"$STEAMCMD" \
  $LOGIN_ARGS \
  +force_install_dir "$GAME_DIR" \
  +app_update 90 validate \
  +quit

echo "Steam assets downloaded into: $GAME_DIR"
echo "Expected subdirectories: cstrike/ and valve/"

