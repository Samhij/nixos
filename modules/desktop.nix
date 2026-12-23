{...}: {
  services.displayManager.ly.enable = true;
  services.xserver.xkb.layout = "us";
  services.xserver.xkb.options = "eurosign:e,caps:escape";

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  programs._1password-gui.enable = true;

  programs.firefox = {
    enable = true;
    policies = {
      Preferences = {
        "browser.nova.enabled" = {
          Value = false;
          Staus = "locked";
        };
      };
    };
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  # Nemo needs GVfs for the Trash folder. Electron apps also need `gio` on PATH.
  services.gvfs.enable = true;

  # hyprlock authenticates through PAM; without this it falls back to su.
  security.pam.services.hyprlock = {};
}
