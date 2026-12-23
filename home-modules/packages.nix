{
  inputs,
  config,
  pkgs,
  ...
}: let
  hyprsaverPkg = inputs.hyprsaver.packages.${pkgs.system}.default;
  hyprsaverWrapped = pkgs.symlinkJoin {
    name = "hyprsaver-wrapped";
    paths = [hyprsaverPkg];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/hyprsaver \
        --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath [
        pkgs.libGL
        pkgs.libglvnd
        pkgs.wayland
        pkgs.libxkbcommon
      ]}:/run/opengl-driver/lib"
    '';
  };

  cliTools = with pkgs; [
    ripgrep
    fzf
    nh
    fastfetch
    wl-clipboard
    # VS Code and other Electron apps call `gio trash` on Hyprland.
    glib.bin
  ];

  devTools = with pkgs; [
    vim
    nixd
    alejandra
    nodejs_24
    direnv
    nix-direnv
    neovim
    cursor-cli
  ];

  apps = with pkgs; [
    inputs.grok-bot.packages.${pkgs.system}.default
    inputs.code-cursor-nix.packages.${pkgs.system}.cursor
    kitty
    vscode
    nemo
    pavucontrol
    discord
    fluxer-bin
    phpstorm
    loupe
  ];

  hypr = with pkgs; [
    hyprsaverWrapped
    hyprlauncher
    hyprpaper
    hyprlock
    hypridle
  ];

  fonts = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
  ];
in {
  home.packages = cliTools ++ devTools ++ apps ++ hypr ++ fonts;

  programs.hyprshot = {
    enable = true;
    saveLocation = "$HOME/Pictures/Screenshots";
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Sam Hijmans";
        email = "hijmanssam@gmail.com";
      };
      init.defaultBranch = "main";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings = {
      git_protocol = "ssh";
      prompt = "enabled";
    };
    extensions = with pkgs; [
      gh-dash
    ];
  };

  programs.starship = {
    enable = true;
    enableInteractive = true;

    enableFishIntegration = true;

    settings = {
      add_newline = true;
      command_timeout = 1300;
      scan_timeout = 50;
      # Keep this as "$all". Repeating git_branch/git_status/character
      # removes them from $all and prints them after its line break.
      format = "$all";
      character = {
        # Starship's default character format is "$symbol ", so the symbols
        # themselves should not include a trailing space.
        success_symbol = "[➜](bold green)";
        error_symbol = "[✗](bold red)";
      };
      nix_shell = {
        # Default is "❄️  " (two spaces) for terminals that treat the
        # snowflake as single-width. One space matches the other modules.
        symbol = "❄️ ";
      };
    };
  };

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/nvim";
  xdg.configFile."fish".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/fish";
  xdg.configFile."hypr".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/hypr";
  xdg.configFile."fastfetch".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/fastfetch";
  xdg.configFile."kitty".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/kitty";
}
