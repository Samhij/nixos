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
    qbittorrent
    spotify
  ];

  hypr = with pkgs; [
    hyprlauncher
    hyprpaper
    hyprlock
    hypridle
  ];

  fonts = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
  ];
in {
  home.packages = cliTools ++ devTools ++ apps ++ hypr ++ fonts;

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/nvim";
  xdg.configFile."fish".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/fish";
  xdg.configFile."hypr".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/hypr";
  xdg.configFile."fastfetch".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/fastfetch";
  xdg.configFile."kitty".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/home-modules/dotfiles/kitty";
}
