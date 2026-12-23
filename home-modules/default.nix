{...}: {
  imports = [
    ./packages.nix
    ./theme.nix
    ./waybar.nix
  ];

  home.stateVersion = "26.11";
  home.enableNixpkgsReleaseCheck = false;

  home.username = "sam";
  home.homeDirectory = "/home/sam";
}
