{pkgs, ...}: {
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.simp1e-cursors;
    name = "Simp1e-Tokyo-Night";
    size = 24;
  };

  gtk = {
    enable = true;

    theme = {
      package = pkgs.tokyonight-gtk-theme;
      # This package only ships Tokyonight-Dark and Tokyonight-Light.
      name = "Tokyonight-Dark";
    };

    iconTheme = {
      # tokyonight-gtk-theme has no icons. Its index.theme asks for Tela Circle.
      # The installed directory is Tela-circle-dark.
      package = pkgs.tela-circle-icon-theme;
      name = "Tela-circle-dark";
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };

    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };

    "org/cinnamon/dektop/applications/terminal" = {
      exec = "kitty";
    };
  };
}
