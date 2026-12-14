# Facts about the computer that home-manager modules need. Each computer sets
# them in hosts/<name>/home.nix; modules read config.my.<name> instead of
# checking which computer they are on.
{ config, lib, ... }:

let
    inherit (lib) mkOption types;
in
{
    options.my = {
        # Where this repo is cloned. Files that must stay editable without a
        # rebuild (dotfiles/) are linked here rather than copied to the Nix store.
        flakePath = mkOption {
            type = types.str;
            default = "${config.home.homeDirectory}/Projects/nixos";
            defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/Projects/nixos"'';
            description = "Absolute path of this repo on disk.";
        };

        # Screens, used by Umbriel (umbriel.nix) and Hyprland (hyprland.nix).
        # Names and modes: `umbriel outputs` or `hyprctl monitors`.
        monitors = mkOption {
            description = "The computer's screens.";
            default = [ ];
            type = types.listOf (types.submodule {
                options = {
                    name     = mkOption { type = types.str; description = "Output name, e.g. DP-1."; };
                    mode     = mkOption { type = types.str; description = "Resolution and refresh rate, e.g. 1920x1080@60."; };
                    position = mkOption { type = types.str; default = "0x0"; description = "Position (Hyprland)."; };
                    scale    = mkOption { type = types.int; default = 1; description = "Scale (Hyprland)."; };
                    bitDepth = mkOption { type = types.nullOr types.int; default = null; description = "Colour depth, e.g. 10. Null: the default."; };
                    vrr      = mkOption { type = types.nullOr types.bool; default = null; description = "Variable refresh rate. Null: the default (off)."; };
                };
            });
        };

        # The screen is driven by an NVIDIA GPU: turns on NVIDIA workarounds.
        nvidia = mkOption {
            type = types.bool;
            default = false;
            description = "Whether the computer uses the NVIDIA driver.";
        };
    };
}
