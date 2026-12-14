# System modules shared by every computer (imported for every host by lib/mkHost.nix).
{...} :
{
    imports = [
        # Core system
        ./core/base.nix              # dconf, polkit, D-Bus, state version
        ./core/boot.nix              # Bootloader (systemd-boot)
        ./core/nix.nix               # Flakes, garbage collection, build limits
        ./core/networking.nix        # Host name, NetworkManager, Avahi
        ./core/users.nix             # User accounts (config/users.nix)
        ./core/locale.nix            # Language, regional formats, time zone

        # Hardware
        ./hardware/sound.nix         # Audio (PipeWire)
        ./hardware/bluetooth.nix     # Bluetooth
        ./hardware/keyboard.nix      # Caps Lock = Escape (Shift + Caps Lock = Caps Lock)
        ./hardware/spacenav.nix      # 3Dconnexion 3D mice

        # Desktop
        ./desktop/sessions.nix       # Umbriel (default) and Hyprland (backup), Wayland variables
        ./desktop/portals.nix        # File pickers, screen sharing (xdg-desktop-portal)
        ./desktop/fonts.nix          # Fonts for every user
        ./desktop/apps.nix           # Luciole file manager, GVfs, Flatpak, AppImage
        ./desktop/noctalia.nix       # Desktop shell (bar, launcher, notifications)
        ./desktop/greeter.nix        # Login screen

        # Services
        ./services/nas.nix           # NAS (SMB) shares in ~/nasty, connected when the network is up
        ./services/remote-access.nix # SSH and Tailscale
        ./services/docker.nix        # Docker
        ./services/printing.nix      # Printing (CUPS)
        ./services/deploy.nix        # Accepts the desktop's deploy key (computers with a deployHost)

        ./gaming.nix                 # Steam, GameMode
    ];
}
