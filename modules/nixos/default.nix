# System modules shared by every computer (imported for every host by lib/mkHost.nix).
{...} :
{
    imports = [
        ./common.nix                 # Users, NAS mounts, boot, network, Nix, sessions, apps...
        ./core/locale.nix            # Language, regional formats, time zone
        ./hardware/sound.nix         # Audio (PipeWire)
        ./hardware/bluetooth.nix     # Bluetooth
        ./hardware/keyboard.nix      # Caps Lock = Escape (Shift + Caps Lock = Caps Lock)
        ./desktop/noctalia.nix       # Desktop shell (bar, launcher, notifications)
        ./desktop/greeter.nix        # Login screen
        ./services/nas-mount.nix     # Connects the NAS shares when the network comes up
        ./services/deploy.nix        # Lets the desktop push the laptop's configuration (deploy-rs)
    ];
}
