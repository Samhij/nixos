{pkgs, ...}: {
  programs.hyprshot = {
    enable = true;
    saveLocation = "$HOME/Pictures/Screenshots";
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Sam Hijmans";
        email = "hijmanssam@gmail.com";
      };
      init.defaultBranch = "main";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings = {
      git_protocol = "ssh";
      prompt = "enabled";
    };
    extensions = with pkgs; [
      gh-dash
    ];
  };

  programs.starship = {
    enable = true;
    enableInteractive = true;

    enableFishIntegration = true;

    settings = {
      add_newline = true;
      command_timeout = 1300;
      scan_timeout = 50;
      # Keep this as "$all". Repeating git_branch/git_status/character
      # removes them from $all and prints them after its line break.
      format = "$all";
      character = {
        # Starship's default character format is "$symbol ", so the symbols
        # themselves should not include a trailing space.
        success_symbol = "[➜](bold green)";
        error_symbol = "[✗](bold red)";
      };
      nix_shell = {
        # Default is "❄️  " (two spaces) for terminals that treat the
        # snowflake as single-width. One space matches the other modules.
        symbol = "❄️ ";
      };
    };
  };
}
