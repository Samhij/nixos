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
  ];

  programs.nix-ld.enable = true;
  programs.dconf.enable = true;
  programs.fish.enable = true;
  programs.steam.enable = true;
}
