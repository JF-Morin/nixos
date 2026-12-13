# =============================================================================
# mkHost: builds one complete computer configuration.
# Everything that is the same on all computers is listed here once; what is
# specific to one computer is in hosts/<name>/ (picked by sysConfig.system.name).
# =============================================================================
{
    inputs,
    sysConfig,         # This computer's settings + its users + shares
    modules ? [ ],     # Optional extra modules for one computer
}:

inputs.nixpkgs.lib.nixosSystem {
    # System type
    # CPU architecture, e.g. "x86_64-linux".
    system = sysConfig.system.arch;

    # Special args for the config file
    # Makes `sysConfig` and `inputs` available as arguments in
    # every NixOS module (e.g. `{ sysConfig, ... }:`).
    specialArgs = {
        inherit sysConfig inputs;
    };

    # Modules to include
    modules = [
        # Unfree pkgs
        # Allow non-open-source packages (NVIDIA driver, Steam, Discord, ...).
        {
            nixpkgs.config.allowUnfree = true;
            nixpkgs.config.allowUnfreePredicate = (_:true);
        }

        # Settings shared by every computer
        ../modules/nixos

        # This computer's own settings (hardware, GPU, power): hosts/<name>/default.nix
        ../hosts/${sysConfig.system.name}

        # Luciole file manager (provides programs.luciole)
        inputs.luciole.nixosModules.default

        # Home-Manager
        # Run home-manager as part of the system rebuild, so one
        # `nixos-rebuild switch` updates both the system and the users.
        inputs.home-manager.nixosModules.home-manager
        {
            # Use the system's nixpkgs (and its unfree setting).
            home-manager.useGlobalPkgs = true;
            # Install user packages into /etc/profiles/per-user/<name>.
            home-manager.useUserPackages = true;

            # One home-manager configuration per user of this computer,
            # read from users/<name>/home.nix.
            home-manager.users = builtins.listToAttrs (map (user: {
                name = user.username;
                value = {config, pkgs, lib, ...}:{
                    imports = [
                        ../users/${user.username}/home.nix
                        # Adds the `programs.spicetify` options.
                        inputs.spicetify-nix.homeManagerModules.default
                    ];
                    # Extra arguments available in every home-manager module:
                    # `user`, `sysConfig`, `inputs` and `pkgs-unstable`.
                    _module.args = {
                        inherit user sysConfig inputs;
                        # Packages from nixos-unstable, for apps that
                        # need a newer version than the stable release.
                        pkgs-unstable = import inputs.nixpkgs-unstable {
                            system = sysConfig.system.arch;
                            config.allowUnfree = true;
                        };
                    };
                };
            }) sysConfig.users);
        }

    ] ++ modules;
}
