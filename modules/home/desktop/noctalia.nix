# Noctalia: the desktop shell (bar, launcher, notifications, lock screen).
# Here: extra colour palettes, colour templates for other apps, and plugins.
{ config, pkgs, inputs, ... }:

let
  # The Noctalia package from nixpkgs (same one the system installs).
  noctalia = pkgs.noctalia;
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

  # Extra Noctalia setting (Noctalia reads every *.toml in ~/.config/noctalia).
  # Noctalia runs as a systemd service now: launch apps as their own systemd
  # services too, so they keep running when Noctalia restarts or updates.
  home.file.".config/noctalia/systemd.toml".text = ''
    [shell]
    launch_apps_as_systemd_services = true
  '';

  # Service: applies all templates and syncs the login screen at every login
  # (graphical-session.target) and whenever the Noctalia theme changes (path unit below).
  systemd.user.services.noctalia-theme-sync = {
    Unit = {
      Description = "Apply Noctalia templates and sync greeter on login and theme change";
      # Run after the Noctalia service has started; retried below until it answers.
      After = [ "graphical-session.target" "noctalia.service" ];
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

  ###############
  ### PLUGINS ###
  ###############
  # Your own Noctalia plugins. Noctalia finds local plugins in
  # ~/.local/share/noctalia/plugins/<name>/ (one folder per plugin, no author folder).

  # Audio Switcher: panel to pick the audio output (Super+A).
  home.file.".local/share/noctalia/plugins/audio-switcher/plugin.toml".source =
    ./noctalia-plugins/audio-switcher/plugin.toml;
  home.file.".local/share/noctalia/plugins/audio-switcher/panel.luau".source =
    ./noctalia-plugins/audio-switcher/panel.luau;

  # Wi-Fi QR: control-center tile to join a Wi-Fi network from a QR code.
  # Click = webcam, right-click = clipboard image. Add it from Settings → Control Center shortcuts.
  home.file.".local/share/noctalia/plugins/wifi-qr/plugin.toml".source =
    ./noctalia-plugins/wifi-qr/plugin.toml;
  home.file.".local/share/noctalia/plugins/wifi-qr/shortcut.luau".source =
    pkgs.replaceVars ./noctalia-plugins/wifi-qr/shortcut.luau { wifiQr = "${pkgs.wifi-qr}/bin/wifi-qr"; };

  # Keybindings: the keybinds panel (Super+Shift+/) is installed by keybinds-panel.nix.

  # Turn the plugins on (installed plugins stay off until enabled).
  home.file.".config/noctalia/plugins.toml".text = ''
    [plugins]
    enabled = ["jf/audio-switcher", "jf/keybinds", "jf/wifi-qr"]
  '';
}
