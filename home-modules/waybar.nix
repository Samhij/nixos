{
  pkgs,
  config,
  ...
}: {
  programs.waybar = {
    enable = true;
    systemd = {
      enable = true;
      targets = ["graphical-session.target"];
    };

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 34;
        spacing = 6;
        margin-top = 8;
        margin-left = 12;
        margin-right = 12;

        modules-left = ["hyprland/workspaces"];
        modules-center = ["hyprland/window"];
        modules-right = [
          "cpu"
          "memory"
          "network"
          "pulseaudio"
          "custom/peripherals"
          "tray"
          "clock"
        ];

        "hyprland/workspaces" = {
          format = "{name}";
          sort-by = "number";
          persistent-workspaces = {
            "DP-1" = [1 2 3 4 5];
            "DP-2" = [6 7 8 9 10];
          };
        };

        "hyprland/window" = {
          format = "{title}";
          separate-outputs = true;
          max-length = 60;
        };

        cpu = {
          interval = 5;
          format = "󰻠 {usage}%";
          tooltip-format = "CPU {usage}%";
        };

        memory = {
          interval = 5;
          format = "󰍛 {percentage}%";
          tooltip-format = "Memory {used:0.1f} GiB / {total:0.1f} GiB";
        };

        network = {
          interval = 5;
          format-ethernet = "󰈀 {ipaddr}";
          format-wifi = "{icon} {essid}";
          format-linked = "󰈀 {ifname}";
          format-disconnected = "󰈂 disconnected";
          format-icons = ["󰤯" "󰤟" "󰤢" "󰤥" "󰤨"];
          tooltip-format-ethernet = "{ifname}: {ipaddr}/{cidr}";
          tooltip-format-wifi = "{essid} ({signalStrength}%)";
          tooltip-format-disconnected = "Disconnected";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰝟 muted";
          format-icons = {
            default = ["󰕿" "󰖀" "󰕾"];
            hdmi = "󰓃";
            headphone = "󰋋";
          };
          scroll-step = 5;
          on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        "custom/peripherals" = {
          exec = "${config.home.profileDirectory}/bin/peripheral-battery waybar";
          return-type = "json";
          interval = 60;
          tooltip = true;
          on-click = "${config.home.profileDirectory}/bin/peripheral-battery toggle";
          on-click-right = "/run/current-system/sw/bin/corsair-k65-reset";
        };

        tray = {
          icon-size = 16;
          spacing = 8;
        };

        clock = {
          format = "{:%a %d %b  %H:%M}";
          tooltip-format = "<tt>{calendar}</tt>";
          on-click = "${pkgs.firefox}/bin/firefox https://calendar.google.com";
        };
      };
    };

    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "JetBrainsMono Nerd Font";
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background: rgba(26, 27, 38, 0.92);
        color: #c0caf5;
        border-radius: 10px;
      }

      #workspaces {
        margin: 4px 6px;
      }

      #workspaces button {
        padding: 0 8px;
        margin: 0 2px;
        color: #565f89;
        background: transparent;
        border-radius: 8px;
      }

      #workspaces button.empty {
        color: #414868;
      }

      #workspaces button.visible {
        color: #a9b1d6;
      }

      #workspaces button.active {
        color: #1a1b26;
        background: #7aa2f7;
      }

      #workspaces button.urgent {
        color: #1a1b26;
        background: #f7768e;
      }

      #workspaces button:hover {
        color: #c0caf5;
        background: #414868;
      }

      #window {
        color: #a9b1d6;
      }

      window#waybar.empty #window {
        color: #565f89;
      }

      #cpu,
      #memory,
      #network,
      #pulseaudio,
      #custom-peripherals,
      #tray,
      #clock {
        padding: 0 10px;
        margin: 4px 2px;
        border-radius: 8px;
        background: #16161e;
      }

      #cpu {
        color: #7dcfff;
      }

      #memory {
        color: #bb9af7;
      }

      #network {
        color: #7aa2f7;
      }

      #network.disconnected {
        color: #f7768e;
      }

      #pulseaudio {
        color: #9ece6a;
      }

      #pulseaudio.muted {
        color: #f7768e;
      }

      #custom-peripherals {
        color: #9ece6a;
      }

      #custom-peripherals.warning {
        color: #e0af68;
      }

      #custom-peripherals.critical,
      #custom-peripherals.unavailable {
        color: #f7768e;
      }

      #clock {
        color: #e0af68;
        margin-right: 6px;
      }

      #tray {
        padding: 0 8px;
      }

      tooltip {
        background: #1a1b26;
        border: 1px solid #7aa2f7;
        border-radius: 8px;
      }

      tooltip label {
        color: #c0caf5;
      }
    '';
  };
}
