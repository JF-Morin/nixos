# System modules shared by every computer (imported by configuration.nix).
{...} :
{
    imports = [
        ./internationalisation.nix  # Language, regional formats, time zone
        ./security.nix              # Permission prompts (polkit)
        ./network.nix               # Empty, kept for future network settings
        ./nas-mount.nix             # Connects the NAS shares when the network comes up
        ./sound.nix                 # Audio (PipeWire)
        ./bluetooth.nix             # Bluetooth
        ./noctalia-greeter.nix      # Login screen
    ];
}
