{
  config,
  pkgs,
  ...
}: {
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.simp1e-cursors;
    name = "Simp1e-Tokyo-Night";
    size = 24;
  };

  gtk = {
    enable = true;

    font = {
      name = "Geist";
      size = 11;
    };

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

    # Nemo only hardcodes Home and Desktop. The other XDG folders show up
    # from GTK bookmarks, which xdg-user-dirs-gtk would normally create.
    gtk3.bookmarks = [
      "file://${config.xdg.userDirs.download} Downloads"
      "file://${config.xdg.userDirs.documents} Documents"
      "file://${config.xdg.userDirs.projects} Projects"
      "file://${config.xdg.userDirs.pictures} Pictures"
      "file://${config.xdg.userDirs.videos} Videos"
    ];

    # Tokyonight-Dark styles GtkTreeView selections with the light palette
    # (#e1e2e7). Nemo list view and the places sidebar both use that widget.
    gtk3.extraCss = ''
      treeview.view:selected,
      treeview.view:selected:focus,
      treeview.view:selected:hover,
      .nemo-window .view:selected,
      .nemo-window .view:selected:focus,
      .nemo-window .sidebar .view:selected,
      .nemo-window iconview:selected,
      .nemo-canvas-item:selected {
        background-color: #283457;
        color: #c0caf5;
      }

      treeview.view.expander:selected,
      treeview.view.expander:selected:hover,
      treeview.view.expander:selected:active {
        color: #c0caf5;
      }
    '';

    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      font-name = "Geist 11";
    };

    "org/cinnamon/dektop/applications/terminal" = {
      exec = "kitty";
    };

    # -1 means "not previously set": Nemo then places every bookmark in My Computer.
    "org/nemo/window-state" = {
      sidebar-bookmark-breakpoint = -1;
    };
  };
}
