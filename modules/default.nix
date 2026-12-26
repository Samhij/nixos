{pkgs, ...}: let
  # nixos-unstable is still on Nix 2.35 / libgit2 1.9, which cannot open
  # SHA-256 Git repositories. This pin provides nixVersions.git with that support.
  nixpkgsNix =
    import (builtins.fetchTarball {
      url = "https://github.com/NixOS/nixpkgs/archive/21f669586c40eaa47620d2c16cb2849d1ac64725.tar.gz";
      sha256 = "sha256-+af/JrJaGkdp0TcC84oVJLWPWYoT40k4+0kua1/7h8E=";
    }) {
      system = pkgs.stdenv.hostPlatform.system;
    };
in {
  imports = [
    ./desktop.nix
    ./fonts.nix
    ./hardware.nix
    ./packages.nix
    ./services.nix
  ];

  nix.package = nixpkgsNix.nixVersions.git;
  nix.settings.experimental-features = ["nix-command" "flakes"];
  nixpkgs.config.allowUnfree = true;

  documentation.doc.enable = false;

  networking.hostName = "nixos-btw";

  networking.hosts = {
    "127.0.0.1" = ["portal.test" "artist-site.test"];
  };

  users.users.sam = {
    isNormalUser = true;
    extraGroups = ["wheel" "docker"];
    shell = pkgs.fish;
  };

  system.stateVersion = "26.11";
}
