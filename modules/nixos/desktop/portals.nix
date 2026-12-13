# Portals: let apps open file pickers, share the screen, etc. in a way
# that works on Wayland and inside sandboxes (Flatpak).
{ pkgs, ... }:

{
    xdg.portal = {
        enable = true;
        extraPortals = [
            pkgs.xdg-desktop-portal-hyprland  # Screen sharing and screenshots in Hyprland
            pkgs.xdg-desktop-portal-gtk       # File pickers and other dialogs
        ];
        # (Luciole's file-picker portal comes with programs.luciole in desktop/apps.nix.)
        config = {
            # Any other session: GTK for everything, Luciole as the file picker.
            common = {
                default = [ "gtk" ];
                "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };
            # In Umbriel: its own portal (screen sharing, screenshots, shortcuts) first,
            # GTK for the rest, Luciole as the "Open/Save file" window.
            umbriel = {
                default = [ "umbriel" "gtk" ];
                "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };
            # In Hyprland: use the Hyprland portal first, GTK for the rest.
            hyprland = {
                default = [ "hyprland" "gtk" ];
                # "Inhibit" stops the screen from sleeping (e.g. during videos).
                "org.freedesktop.impl.portal.Inhibit" = ["hyprland"];
                "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };
        };
    };
}
