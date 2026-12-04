# Desktop: window manager and shell.
{ config, pkgs, ... } :

{
    imports = [
        ./hyprland.nix  # Window manager: layout, look, keyboard shortcuts
        ./noctalia.nix  # Desktop shell: themes, colour templates, plugins
    ];
}
