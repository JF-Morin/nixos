# Noctalia: the desktop shell (bar, launcher, notifications, lock screen).
# Here: extra colour palettes, colour templates for other apps, and plugins.
{ config, pkgs, inputs, ... }:

let
  noctalia = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  # Deploy custom palettes
  # A colour palette you can pick in Noctalia's settings.
  home.file.".config/noctalia/palettes/Nord.json" = {
    source = ./noctalia-palettes/Nord.json;
  };

  # Deploy Noctalia color templates
  # Templates turn the current Noctalia colours into theme files for other apps,
  # so Ghostty, Zen and Herdr follow the desktop theme.
  home.file.".config/noctalia/templates/ghostty.tmpl" = {
    source = ./noctalia-templates/ghostty.tmpl;
  };
  home.file.".config/noctalia/templates/zen-userChrome.tmpl" = {
    source = ./noctalia-templates/zen-userChrome.tmpl;
  };
  home.file.".config/noctalia/templates/zen-userContent.tmpl" = {
    source = ./noctalia-templates/zen-userContent.tmpl;
  };
  home.file.".config/noctalia/templates/herdr-app.tmpl" = {
    source = ./noctalia-templates/herdr-app.tmpl;
  };

  # Register templates in Noctalia's config so templates-apply knows about them
  # input_path = the template; output_path = the theme file written for the app.
  home.file.".config/noctalia/templates.toml".text = ''
    [theme.templates.user.ghostty]
    input_path  = "$XDG_CONFIG_HOME/noctalia/templates/ghostty.tmpl"
    output_path = "$XDG_CONFIG_HOME/ghostty/themes/noctalia"

    [theme.templates.user.zen-userchrome]
    input_path  = "$XDG_CONFIG_HOME/noctalia/templates/zen-userChrome.tmpl"
    output_path = "$HOME/.cache/noctalia/zen-browser/zen-userChrome.css"

    [theme.templates.user.zen-usercontent]
    input_path  = "$XDG_CONFIG_HOME/noctalia/templates/zen-userContent.tmpl"
    output_path = "$HOME/.cache/noctalia/zen-browser/zen-userContent.css"

    [theme.templates.user.herdr-app]
    input_path  = "$XDG_CONFIG_HOME/noctalia/templates/herdr-app.tmpl"
    output_path = "$XDG_CONFIG_HOME/herdr-app/themes/noctalia.json"
  '';

  # Service: applies all templates and syncs greeter when Noctalia theme changes
  systemd.user.services.noctalia-theme-sync = {
    Unit = {
      Description = "Apply Noctalia templates and sync greeter on theme change";
      After = [ "graphical-session.target" ];
    };
    Service = {
      Type       = "oneshot";
      ExecStart  = "${noctalia}/bin/noctalia msg templates-apply";
      ExecStartPost = "${noctalia}/bin/noctalia msg greeter-sync";
      Restart    = "on-failure";
      RestartSec = "2s";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # Path unit: fires whenever Noctalia's settings change (theme/palette switch)
  systemd.user.paths.noctalia-theme-sync = {
    Unit.Description = "Watch Noctalia settings for theme changes";
    Path.PathChanged = "%h/.local/state/noctalia/settings.toml";
    Install.WantedBy = [ "default.target" ];
  };

  # Audio Switcher plugin
  # Your own Noctalia panel to pick the audio output (Super+A in hyprland.nix).
  home.file.".local/share/noctalia/plugins/jf/audio-switcher/plugin.toml".source =
    ./noctalia-plugins/audio-switcher/plugin.toml;
  home.file.".local/share/noctalia/plugins/jf/audio-switcher/panel.luau".source =
    ./noctalia-plugins/audio-switcher/panel.luau;
}
