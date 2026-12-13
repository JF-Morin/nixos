# System modules shared by every computer (imported by configuration.nix).
{...} :
{
    imports = [
        ./internationalisation.nix  # Language, regional formats, time zone
        ./nas-mount.nix             # Connects the NAS shares when the network comes up
        ./sound.nix                 # Audio (PipeWire)
        ./bluetooth.nix             # Bluetooth
        ./keyboard.nix              # Caps Lock = Escape (Shift + Caps Lock = Caps Lock)
        ./noctalia.nix              # Desktop shell (bar, launcher, notifications)
        ./noctalia-greeter.nix      # Login screen
        ./deploy.nix                # Lets the desktop push the laptop's configuration (deploy-rs)
    ];
}
