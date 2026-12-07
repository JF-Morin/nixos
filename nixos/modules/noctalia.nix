# Noctalia: the desktop shell (bar, launcher, notifications, lock screen).
# Uses the module that ships with nixpkgs. Themes, templates and plugins are
# set per user in homeManager/modules/wm/noctalia.nix.
{ ... }:

{
    programs.noctalia = {
        enable = true;

        # Run Noctalia as a systemd user service: it starts with the desktop
        # session (graphical-session.target) and restarts by itself if it crashes.
        systemd.enable = true;
    };
}
