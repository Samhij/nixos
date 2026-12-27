{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./packages.nix
    ./peripheral-battery.nix
    ./portals.nix
    ./programs.nix
    ./theme.nix
    ./waybar.nix
  ];

  home.stateVersion = "26.11";
  home.enableNixpkgsReleaseCheck = false;

  home.username = "sam";
  home.homeDirectory = "/home/sam";

  # dbus-broker only rescans .service files on reload. A rebuild that
  # installs a DBusActivatable app such as Loupe otherwise leaves
  # double-click doing nothing until logout.
  home.activation.reloadDbus = lib.hm.dag.entryAfter ["installPackages" "linkGeneration"] ''
    if [ -S "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus" ]; then
      $DRY_RUN_CMD systemctl --user reload dbus-broker.service >/dev/null 2>&1 || \
      $DRY_RUN_CMD busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig >/dev/null 2>&1 || true
    fi
  '';

  # The OpenRGB GUI can rescan HID devices even when the SDK server is idle.
  home.activation.disableOpenrgbCorsairWireless = lib.hm.dag.entryAfter ["writeBoundary"] ''
    config_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/OpenRGB"
    $DRY_RUN_CMD mkdir -p "$config_dir"
    $DRY_RUN_CMD ${pkgs.python3}/bin/python3 ${../modules/openrgb-keep-corsair-wireless-idle.py} "$config_dir/OpenRGB.json"
  '';
}
