{pkgs, ...}: let
in {
  environment.systemPackages = with pkgs; [
    wget
    gcc
    clang
    rustc
    cargo
    zig
    python314
    gnumake
    gamescope
    dpms-off
    openrgb-with-all-plugins
  ];

  programs.nix-ld.enable = true;
  programs.dconf.enable = true;
  programs.fish.enable = true;
  programs.steam.enable = true;
}
