# The computers this flake can build. Each entry becomes a configuration
# with the same name (e.g. `nixos-rebuild switch --flake .#desktop`).
# Its values are available everywhere as `sysConfig.system.<setting>`.
{

    desktop = {
        name = "desktop";            # Picks hosts/desktop/ and the hostname (JF-desktop)
        arch = "x86_64-linux";       # CPU architecture
        locale = "en_CA.UTF-8";      # Language of the system
        stateVersion = "25.05";      # NixOS release this computer was first installed with; never change it
        users = [                    # Usernames from config/users.nix to create on this computer
            "jf"
        ];
    };

    laptop = {
        name = "laptop";
        arch = "x86_64-linux";
        locale = "en_CA.UTF-8";
        stateVersion = "25.05";
        users = [
            "jf"
        ];
        # Updated from the desktop with deploy-rs (`deploy .#laptop`): its name on
        # Tailscale. Also makes it accept the desktop's SSH key (services/deploy.nix).
        deployHost = "jf-laptop";
    };
}
