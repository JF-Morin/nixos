# Desktop: window managers and shell.
{ config, pkgs, ... } :

{
    imports = [
        ./umbriel.nix   # Window manager (default): layout, look, keyboard shortcuts
        ./hyprland.nix  # Previous window manager, kept as a backup session
        ./noctalia.nix  # Desktop shell: themes, colour templates, plugins
        ./keybinds-panel.nix  # Keybinds panel (Super+Shift+/): desktop and app shortcuts
    ];

    # Scripts the keybinds of both window managers run by name (pkgs/scripts).
    home.packages = [
        pkgs.switch-audio-sink  # Super+A: next audio output
        pkgs.wifi-qr            # Join Wi-Fi from a QR code (launcher entries below)
    ];

    # Launcher (Super+Space) entries for wifi-qr.
    xdg.desktopEntries = {
        wifi-qr-camera = {
            name = "Join Wi-Fi from QR code (camera)";
            exec = "wifi-qr camera";
            icon = "network-wireless";
            categories = [ "Network" ];
        };
        wifi-qr-clipboard = {
            name = "Join Wi-Fi from QR code (clipboard screenshot)";
            exec = "wifi-qr clip";
            icon = "network-wireless";
            categories = [ "Network" ];
        };
    };
}
