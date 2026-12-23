{pkgs, ...}: {
  imports = [
    ./desktop.nix
    ./hardware.nix
    ./packages.nix
    ./services.nix
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];
  nixpkgs.config.allowUnfree = true;

  networking.hostName = "nixos-btw";

  users.users.sam = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    shell = pkgs.fish;
  };

  system.stateVersion = "26.11";
}
