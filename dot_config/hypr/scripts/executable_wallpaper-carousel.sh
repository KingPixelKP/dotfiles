#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/Pictures/Wallpaper"
INTERVAL=600
CURRENT_FILE="${XDG_RUNTIME_DIR:-/tmp}/wallpaper-carousel.current"
EVENT_SOCKET="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

# Apply the current wallpaper to monitors as soon as they are plugged in.
socat -U - "UNIX-CONNECT:$EVENT_SOCKET" | while IFS= read -r EVENT; do
  if [[ "$EVENT" == monitoradded\>\>* ]]; then
    MONITOR="${EVENT#monitoradded>>}"
    WALLPAPER=$(cat "$CURRENT_FILE" 2>/dev/null)
    if [[ -n "$WALLPAPER" ]]; then
      sleep 1 # give hyprpaper time to see the new output
      echo "Monitor added: $MONITOR, applying $WALLPAPER"
      hyprctl hyprpaper wallpaper "$MONITOR,$WALLPAPER,cover"
    fi
  fi
done &
LISTENER_PID=$!
trap 'kill "$LISTENER_PID" 2>/dev/null' EXIT

while true; do
  WALLPAPER=$(find "$WALLPAPER_DIR" -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) |
    shuf -n 1)

  if [[ -n "$WALLPAPER" ]]; then
    echo "Applying wallpaper: $WALLPAPER"
    echo "$WALLPAPER" >"$CURRENT_FILE"

    MONITORS=$(hyprctl monitors -j | jq -r '.[].name')

    for MONITOR in $MONITORS; do
      hyprctl hyprpaper wallpaper "$MONITOR,$WALLPAPER,cover"
    done
  fi

  sleep "$INTERVAL"
done
