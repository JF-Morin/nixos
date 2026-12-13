# Window managers (desktop sessions) and the Wayland settings they share.
{ ... }:

{
    # Umbriel: the default window manager (from the Noctalia project).
    # Installs it, adds it to the login screen and sets up its screen-sharing portal.
    # Its look and shortcuts are in modules/home/desktop/umbriel.nix.
    programs.umbriel.enable = true;

    # Hyprland: the previous window manager, kept as a backup session that can be
    # picked on the login screen. Its settings are in modules/home/desktop/hyprland.nix.
    programs.hyprland = {
        enable = true;
        withUWSM = true;         # Start it through UWSM, which manages the session's services
        xwayland.enable = true;  # Run older X11 apps inside Wayland
    };

    # Variables set for every user session.
    environment.sessionVariables = {

        # Disables hardware-rendered mouse cursors.
        # Fixes the common issue on Wayland where the mouse cursor becomes completely invisible on NVIDIA GPUs.
        WLR_NO_HARDWARE_CURSORS = "1";

        # Forces Electron and Chromium-based apps (like VS Code, Discord, and Chrome) to use Wayland natively.
        NIXOS_OZONE_WL = "1";

        # Forces Firefox to use Wayland natively instead of running through XWayland.
        MOZ_ENABLE_WAYLAND = "1";
    };
}
