# Laptop: home-manager settings for every user of this computer.
{ pkgs, inputs, ... }:

{
    my.monitors = [
        {
            name = "eDP-1";
            mode = "1920x1080@60";
        }
    ];

    home.packages = with pkgs; [
        brightnessctl # Screen brightness keys
        bambu-studio # 3D printer slicer (not prebuilt: compiled on the desktop and pushed with deploy-rs)
        nixos-anywhere # Install NixOS on another machine over SSH
        # `deploy .#<name>`: build a computer's configuration and push it over SSH
        inputs.deploy-rs.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
}
