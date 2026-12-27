#!/usr/bin/env bash
set -euo pipefail

# Hyprland treats a newly mapped window as idle-inhibitor activity, which makes
# hypridle fire on-resume immediately. Keep the aquarium alive across that fake
# wake and close it only for real pointer motion, a keypress, or the lock screen.

pidfile="${XDG_RUNTIME_DIR:-/tmp}/hypr-screensaver.pid"
class="screensaver"
move_threshold=12

cursor_xy() {
  hyprctl cursorpos | tr -d ' '
}

screensaver_pid() {
  if [[ -f "$pidfile" ]]; then
    cat "$pidfile"
  fi
}

stop_screensaver() {
  local pid
  pid="$(screensaver_pid || true)"
  if [[ -n "${pid}" ]] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
  fi
  rm -f "$pidfile"
}

if [[ "${1:-start}" == "stop" ]]; then
  stop_screensaver
  exit 0
fi

existing="$(screensaver_pid || true)"
if [[ -n "${existing}" ]] && kill -0 "$existing" 2>/dev/null; then
  exit 0
fi

kitty --class "$class" --start-as=fullscreen -e asciiquarium -s -t &
kitty_pid=$!
echo "$kitty_pid" > "$pidfile"

cleanup() {
  rm -f "$pidfile"
}
trap cleanup EXIT

# Let the window map and any compositor cursor warp settle before watching.
sleep 0.6

origin="$(cursor_xy || true)"
IFS=',' read -r origin_x origin_y <<< "${origin:-0,0}"

while kill -0 "$kitty_pid" 2>/dev/null; do
  if pidof hyprlock >/dev/null 2>&1; then
    kill "$kitty_pid" 2>/dev/null || true
    break
  fi

  current="$(cursor_xy || true)"
  IFS=',' read -r current_x current_y <<< "${current:-$origin_x,$origin_y}"
  dx=$((current_x - origin_x))
  dy=$((current_y - origin_y))
  if (( dx < 0 )); then dx=$((-dx)); fi
  if (( dy < 0 )); then dy=$((-dy)); fi
  if (( dx + dy >= move_threshold )); then
    kill "$kitty_pid" 2>/dev/null || true
    break
  fi

  sleep 0.15
done

wait "$kitty_pid" 2>/dev/null || true
