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
        # (as pkgs.unstable.<name>, see overlays.unstable below).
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
        # that computer over SSH (the desktop and laptop update each other).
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

            # Builds one computer's configuration (see lib/mkHost.nix).
            mkHost = import ./lib/mkHost.nix;

        in {
            # --- Configurations --- #
            # One configuration per entry in config/systems.nix, named after it:
            # nixosConfigurations.desktop and nixosConfigurations.laptop.
            nixosConfigurations = builtins.mapAttrs (systemName: system: 
                let
                    # Turn the usernames listed for this computer into full user records.
                    systemUsers = map (username: allUsers.${username}) system.users;
                in 
                    mkHost {
                        inherit inputs;
                        sysConfig = {
                            inherit system;
                            users = systemUsers;
                            shares = allShares;
                        };
                    }
            ) allSystems;

            # --- Overlays --- #
            # Applied to every computer in lib/mkHost.nix.
            overlays = {
                # Packages made in this repo (pkgs/default.nix).
                default = import ./pkgs;
                # pkgs.unstable: the nixos-unstable package set, with the same
                # system and unfree setting as the stable one.
                unstable = final: prev: {
                    unstable = import nixpkgs-unstable {
                        system = final.stdenv.hostPlatform.system;
                        config.allowUnfree = true;
                    };
                };
            };

            # --- Packages --- #
            # The repo's own packages, buildable alone, e.g. `nix build .#herdr-app`.
            packages.x86_64-linux =
                let pkgs = import nixpkgs {
                    system = "x86_64-linux";
                    overlays = [ self.overlays.default ];
                };
                in { inherit (pkgs) herdr-app herdr-core herdr-notify switch-audio-sink wifi-qr; };

            # --- Remote deployment (deploy-rs) --- #
            # One deploy target per computer with a `deployHost` in config/systems.nix.
            # Build its system on this computer and push it over Tailscale:
            #   deploy .#laptop   (or .#desktop)
            # If the computer can't be reached after switching, deploy-rs rolls it
            # back automatically ("magic rollback").
            deploy.nodes = builtins.mapAttrs (name: system: {
                hostname = system.deployHost;  # Tailscale name of the computer
                profiles.system = {
                    sshUser = "root";      # Logs in as root with the desktop's SSH key
                    user = "root";
                    path = deploy-rs.lib.${system.arch}.activate.nixos self.nixosConfigurations.${name};
                };
            }) (nixpkgs.lib.filterAttrs (name: system: system ? deployHost) allSystems);

            # `nix flake check` also checks the deploy settings above.
            checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;

        };
}
