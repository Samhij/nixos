{pkgs, ...}: {
  fonts.packages = [pkgs.geist-font];

  # Apps that already pick a face (Kitty, VS Code, Waybar, …) keep theirs.
  fonts.fontconfig.defaultFonts = {
    sansSerif = ["Geist" "DejaVu Sans"];
    monospace = ["Geist Mono" "DejaVu Sans Mono"];
  };
}
