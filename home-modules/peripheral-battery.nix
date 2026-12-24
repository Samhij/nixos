{pkgs, ...}: let
  python = pkgs.python3.withPackages (ps: [ps.pygobject3]);
  giTypelibPath = pkgs.lib.makeSearchPath "lib/girepository-1.0" [
    pkgs.gtk4
    pkgs.glib.out
    pkgs.pango.out
    pkgs.harfbuzz
    pkgs.gdk-pixbuf
    pkgs.graphene
    pkgs.atk
    pkgs.at-spi2-core
    pkgs.gsettings-desktop-schemas
    pkgs.gobject-introspection
  ];

  peripheralBattery = pkgs.writeShellApplication {
    name = "peripheral-battery";
    runtimeInputs = [
      python
      pkgs.gtk4
    ];
    text = ''
      export GI_TYPELIB_PATH="${giTypelibPath}''${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"
      exec ${python}/bin/python3 ${./peripheral-battery}/peripheral-battery.py "$@"
    '';
  };
in {
  home.packages = [peripheralBattery];
}
