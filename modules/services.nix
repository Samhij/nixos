{pkgs, ...}: {
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Amsterdam";

  virtualisation.docker.enable = true;

  services.printing.enable = true;
  services.openssh.enable = true;
  services.tailscale.enable = true;

  services.hardware.openrgb = {
    enable = true;
    package = pkgs.openrgb-with-all-plugins;
    motherboard = "amd";
    server.port = 6742;
  };

  # OpenRGB runs as root and probes HID devices at startup. Keep it off the
  # Corsair wireless receivers so the 2.4 GHz link stays up.
  systemd.services.openrgb.preStart = ''
    ${pkgs.python3}/bin/python3 ${./openrgb-keep-corsair-wireless-idle.py} /var/lib/OpenRGB/OpenRGB.json
  '';

  services.flatpak = {
    enable = true;
    packages = ["org.vinegarhq.Sober" "io.github.Soundux"];
    update.auto.enable = true;
  };

  services.dunst = {
    enable = true;

    settings = {
      global = {
        monitor = "DP-1";
        follow = "none";
        width = "(280, 380)";
        height = "(0, 300)";
        origin = "top-right";
        offset = "(16, 16)";
        notification_limit = 5;
        gap_size = 8;
        padding = 12;
        horizontal_padding = 14;
        text_icon_padding = 12;
        frame_width = 2;
        frame_color = "#7aa2f7";
        corner_radius = 10;
        font = "JetBrainsMono Nerd Font 11";
        line_height = 2;
        markup = "full";
        format = "<span foreground='#7aa2f7'><b>%s</b></span>\n<span foreground='#a9b1d6'>%b</span>";
        alignment = "left";
        vertical_alignment = "center";
        word_wrap = true;
        ellipsize = "middle";
        icon_theme = "Tela-circle-dark";
        icon_position = "left";
        min_icon_size = 32;
        max_icon_size = 48;
        icon_corner_radius = 8;
        enable_recursive_icon_lookup = true;
        highlight = "#7aa2f7";
        progress_bar = true;
        progress_bar_height = 8;
        progress_bar_frame_width = 1;
        progress_bar_corner_radius = 4;
        progress_bar_min_width = 150;
        progress_bar_max_width = 300;
        separator_color = "frame";
        sort = true;
        idle_threshold = 120;
        mouse_left_click = "do_action, close_current";
        mouse_middle_click = "close_all";
        mouse_right_click = "close_current";
      };
      urgency_low = {
        background = "#16161e";
        foreground = "#c0caf5";
        frame_color = "#414868";
        highlight = "#7aa2f7";
        timeout = 5;
      };
      urgency_normal = {
        background = "#1a1b26";
        foreground = "#c0caf5";
        frame_color = "#7aa2f7";
        highlight = "#7aa2f7";
        timeout = 10;
      };
      urgency_critical = {
        background = "#1a1b26";
        foreground = "#f7768e";
        frame_color = "#f7768e";
        highlight = "#f7768e";
        timeout = 0;
      };
    };
  };
}
