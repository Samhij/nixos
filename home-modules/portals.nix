{pkgs, ...}: let
  restartPortal = pkgs.writeShellScript "restart-xdg-desktop-portal-after-hyprland" ''
    set -eu

    systemctl=${pkgs.systemd}/bin/systemctl
    busctl=${pkgs.systemd}/bin/busctl

    # Hyprland restarts can crash-loop xdph before the compositor socket exists.
    # That leaves the unit start-limited, and xdg-desktop-portal then snapshots
    # ScreenCast version 0. Discord cannot share the screen in that state.
    "$systemctl" --user reset-failed \
      xdg-desktop-portal-hyprland.service \
      xdg-desktop-portal-gtk.service \
      xdg-desktop-portal.service || true

    "$systemctl" --user start xdg-desktop-portal-hyprland.service

    i=0
    while [ "$i" -lt 50 ]; do
      version="$("$busctl" --user get-property \
        org.freedesktop.impl.portal.desktop.hyprland \
        /org/freedesktop/portal/desktop \
        org.freedesktop.impl.portal.ScreenCast \
        version 2>/dev/null || true)"
      case "$version" in
        u\ [1-9]*) break ;;
      esac
      i=$((i + 1))
      sleep 0.1
    done

    "$systemctl" --user restart xdg-desktop-portal.service
  '';
in {
  # Package-provided xdph unit: drop-in only, do not redefine the service.
  xdg.configFile."systemd/user/xdg-desktop-portal-hyprland.service.d/restart.conf".text = ''
    [Unit]
    StartLimitIntervalSec=30
    StartLimitBurst=15

    [Service]
    RestartSec=1s
  '';

  systemd.user.services.restart-xdg-desktop-portal = {
    Unit = {
      Description = "Restart xdg-desktop-portal after Hyprland ScreenCast is ready";
      After = [
        "graphical-session.target"
        "xdg-desktop-portal-hyprland.service"
      ];
      PartOf = ["graphical-session.target"];
      Requisite = ["graphical-session.target"];
    };
    Install.WantedBy = ["graphical-session.target"];
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = restartPortal;
    };
  };
}
