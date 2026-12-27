{
  inputs,
  config,
  pkgs,
  ...
}: let
  cliTools = with pkgs; [
    ripgrep
    fzf
    nh
    fastfetch
    wl-clipboard
    glib.bin
    asciiquarium-transparent
    unzip
    rclone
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
    cargo-bump
  ];

  apps = with pkgs; [
    inputs.grok-bot.packages.${pkgs.system}.default
    inputs.code-cursor-nix.packages.${pkgs.system}.cursor
    inputs.samhij-todo-app.packages.${pkgs.system}.default
    kitty
    vscode
    nemo
    pavucontrol
    discord
    fluxer-bin
    loupe
    phpstorm
    rust-rover
    stremio-linux-shell
    vlc
    termius
    epic-games-launcher
  ];

  hypr = with pkgs; [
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
