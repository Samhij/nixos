#!/usr/bin/env bash
set -euo pipefail

# Electron tray clients probe the StatusNotifier host once at startup.
# If Waybar is not ready yet they fall back to XEmbed and never retry.
ready=0
for _ in $(seq 1 75); do
  if busctl --user get-property \
      org.kde.StatusNotifierWatcher \
      /StatusNotifierWatcher \
      org.kde.StatusNotifierWatcher \
      IsStatusNotifierHostRegistered 2>/dev/null | grep -qx 'b true'; then
    ready=1
    break
  fi
  sleep 0.2
done

if [ "$ready" -ne 1 ]; then
  echo "wait-for-tray: StatusNotifier host not ready; starting anyway: $*" >&2
fi

exec "$@"
