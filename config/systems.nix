# The computers this flake can build. Each entry becomes a configuration
# with the same name (e.g. `nixos-rebuild switch --flake .#desktop`).
# Its values are available everywhere as `sysConfig.system.<setting>`.
{

    desktop = {
        name = "desktop";            # Picks the matching hardware/GPU files and the hostname (JF-desktop)
        arch = "x86_64-linux";       # CPU architecture
        timezone = "Europe/Paris";   # Not used yet (the time zone is detected automatically)
        locale = "en_CA.UTF-8";      # Language of the system
        bootMode = "uefi";           # Not used yet (systemd-boot, UEFI, is always used)
        stateVersion = "25.05";      # NixOS release this computer was first installed with; never change it
        users = [                    # Usernames from config/users.nix to create on this computer
            "jf"
        ];
    };

    laptop = {
        name = "laptop";
        arch = "x86_64-linux";
        timezone = "Europe/Paris";
        locale = "en_CA.UTF-8";
        bootMode = "uefi";
        stateVersion = "25.05";
        users = [
            "jf"
        ];
    };
}
