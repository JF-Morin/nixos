# Desktop: home-manager settings for every user of this computer.
{ pkgs, inputs, ... }:

{
    my.nvidia = true;  # GeForce GTX 1070 (hosts/desktop/gpu.nix)

    my.monitors = [
        {
            name = "DP-1";
            mode = "3440x1440@75";
            bitDepth = 10;  # 10-bit colour
            vrr = false;    # VRR caused black flashes on this setup
        }
    ];

    home.packages = with pkgs; [
        freecad-wayland # 3D CAD modelling
        # 3D printer slicer; renders through Mesa Zink to avoid a blank 3D view on NVIDIA
        (pkgs.unstable.bambu-studio.override { withNvidiaGLWorkaround = true; })
        # `deploy .#<name>`: build a computer's configuration and push it over SSH
        inputs.deploy-rs.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
}
