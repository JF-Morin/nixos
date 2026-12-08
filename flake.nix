# =============================================================================
# flake.nix: the entry point of the whole configuration.
#
# A "flake" pins every outside source (nixpkgs, home-manager, ...) to an exact
# version, recorded in flake.lock, so both computers build the same thing.
# Build and switch with:  sudo nixos-rebuild switch --flake .#desktop  (or #laptop)
# =============================================================================
{
    description = "JF's flake";

    # -------------------------------------------------------------------------
    # Inputs: the outside sources this config is built from.
    # `inputs.nixpkgs.follows = "nixpkgs"` makes an input reuse our nixpkgs
    # instead of downloading its own copy (smaller and consistent).
    # -------------------------------------------------------------------------
    inputs = {

        # Nixpkgs: the package collection and NixOS modules.
        # "nixos-26.11" is the stable 26.11 channel (tested, with prebuilt packages);
        # "unstable" has newer versions and is only used for a few packages
        # (see pkgs-unstable below).
        nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
        nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

        # Home-manager: manages the user's own apps and dotfiles (~/.config).
        # Its version must match the nixpkgs release above.
        home-manager = {
            url = "github:nix-community/home-manager/release-26.11";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # Zen browser (Firefox-based), not packaged in nixpkgs.
        zen-browser = {
            url = "github:youwen5/zen-browser-flake";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # Luciole: Noctalia's file manager. Not in nixpkgs yet; pinned to its
        # stable release (change the tag to upgrade).
        luciole = {
            url = "github:noctalia-dev/luciole/v1.0.0";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # Spicetify: themes and extensions for the Spotify app.
        spicetify-nix = {
            url = "github:Gerg-L/spicetify-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # deploy-rs: builds a computer's configuration here and pushes it to
        # that computer over SSH (used to update the laptop from the desktop).
        # No `follows` on purpose: deploy-rs is tested with its own pinned nixpkgs.
        deploy-rs.url = "github:serokell/deploy-rs";
    };

    # -------------------------------------------------------------------------
    # Outputs: what this flake produces, one NixOS system per computer.
    # -------------------------------------------------------------------------
    outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, deploy-rs, ... } @ inputs:
        let
            # --- Settings --- #
            # Plain data files describing the computers, users and NAS shares.
            allSystems = import ./config/systems.nix;
            allUsers = import ./config/users.nix;
            allShares = import ./config/shares.nix;

            # Define lib module
            #lib = nixpkgs.lib;

            # Helper functions
            # mkNixOSConfiguration builds one complete computer configuration.
            # Everything that is the same on all computers is listed here once.
            mkNixOSConfiguration =
                {
                inputs,
                sysConfig,         # This computer's settings + its users + shares
                nixpkgs,
                nixpkgs-unstable,
                home-manager,
                modules ? [ ],     # Optional extra modules for one computer
                }:
                nixpkgs.lib.nixosSystem {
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

                        # Configuration (common config file)
                        ./nixos/hosts/configuration.nix

                        # Luciole file manager (provides programs.luciole)
                        inputs.luciole.nixosModules.default

                        # Home-Manager
                        # Run home-manager as part of the system rebuild, so one
                        # `nixos-rebuild switch` updates both the system and the users.
                        home-manager.nixosModules.home-manager
                        {
                            # Use the system's nixpkgs (and its unfree setting).
                            home-manager.useGlobalPkgs = true;
                            # Install user packages into /etc/profiles/per-user/<name>.
                            home-manager.useUserPackages = true;

                            # Creating nome-manager users dynamically
                            # One home-manager configuration per user of this computer.
                            home-manager.users = builtins.listToAttrs (map (user:
                                let
                                    # Set the userHomePath and if not found, take the default one
                                    # A user can have their own file homeManager/<name>.home.nix;
                                    # otherwise homeManager/home.nix is used.
                                    userHomePath = ./homeManager/${user.username}.home.nix;
                                    homeFilePath = if builtins.pathExists userHomePath
                                        then userHomePath
                                    else ./homeManager/home.nix;
                                in 
                                    {
                                    name = user.username;
                                    value = {config, pkgs, lib, ...}:{
                                        imports = [
                                            homeFilePath
                                            # Adds the `programs.spicetify` options.
                                            inputs.spicetify-nix.homeManagerModules.default
                                        ];
                                        # Extra arguments available in every home-manager module:
                                        # `user`, `sysConfig`, `inputs` and `pkgs-unstable`.
                                        _module.args = {
                                            inherit user sysConfig inputs;
                                            # Packages from nixos-unstable, for apps that
                                            # need a newer version than the stable release.
                                            pkgs-unstable = import nixpkgs-unstable {
                                                system = sysConfig.system.arch;
                                                config.allowUnfree = true;
                                            };
                                        };
                                    };
                                }
                            ) sysConfig.users);
                        }

                    ] ++ modules;
                };

        in {
            # --- Configurations --- #
            # One configuration per entry in config/systems.nix, named after it:
            # nixosConfigurations.desktop and nixosConfigurations.laptop.
            nixosConfigurations = builtins.mapAttrs (systemName: system: 
                let
                    # Turn the usernames listed for this computer into full user records.
                    systemUsers = map (username: allUsers.${username}) system.users;
                in 
                    mkNixOSConfiguration {
                        inherit nixpkgs nixpkgs-unstable home-manager inputs;
                        sysConfig = {
                            inherit system;
                            users = systemUsers;
                            shares = allShares;
                        };
                    }
            ) allSystems;

            # --- Remote deployment (deploy-rs) --- #
            # Build the laptop's system on the desktop and push it over Tailscale:
            #   deploy .#laptop
            # If the laptop can't be reached after switching, deploy-rs rolls it
            # back automatically ("magic rollback").
            deploy.nodes.laptop = {
                hostname = "jf-laptop";   # Tailscale name of the laptop
                profiles.system = {
                    sshUser = "root";      # Logs in as root with the desktop's SSH key
                    user = "root";
                    path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.laptop;
                };
            };

            # `nix flake check` also checks the deploy settings above.
            checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;

        };
}
