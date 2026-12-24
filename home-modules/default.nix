{lib, ...}: {
  imports = [
    ./packages.nix
    ./theme.nix
    ./waybar.nix
    ./peripheral-battery.nix
    ./portals.nix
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
}
