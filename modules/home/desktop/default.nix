# Desktop: window managers and shell.
{ config, pkgs, ... } :

{
    imports = [
        ./umbriel.nix   # Window manager (default): layout, look, keyboard shortcuts
        ./hyprland.nix  # Previous window manager, kept as a backup session
        ./noctalia.nix  # Desktop shell: themes, colour templates, plugins
        ./keybinds-panel.nix  # Keybinds panel (Super+Shift+/): desktop and app shortcuts
    ];
}
