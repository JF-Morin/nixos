# Desktop graphics: NVIDIA GeForce GTX 1070 (the only GPU, no integrated graphics).
{ config, pkgs, sysConfig, ... }:
{
    ############################################
    # GPU Driver and OpenGL
    ############################################
    hardware.graphics = {
        enable = true;        # OpenGL/Vulkan support
        enable32Bit = true;   # ...also for 32-bit apps (Steam and older games)
    };

    # Load the NVIDIA driver early in boot, so the screen uses it from the start.
    boot.initrd.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm"];
    # The NVIDIA kernel driver. legacy_580 is the last driver series that supports this GPU.
    boot.extraModulePackages = [ config.boot.kernelPackages.nvidiaPackages.legacy_580 ];
    boot.kernelParams = [
        "nvidia-drm.fbdev=1"  # Let NVIDIA drive the text console too (sharp boot text, no flicker)
    ];
    # Driver options: keep the GPU at its highest performance level instead of
    # lowering clock speeds at idle (avoids stutter, uses more power).
    boot.extraModprobeConfig = ''
        options nvidia NVreg_RegistryDwords="PowerMizerEnable=0x1;PerfLevelSrc=0x2222;PowerMizerLevel=0x1;PowerMizerDefaultAC=0x1"
    '';


    # Use the NVIDIA driver for the graphical session (also needed on Wayland).
    services.xserver.videoDrivers = ["nvidia"];

    hardware.nvidia = {
        # Required for Wayland compositors like Hyprland.
        modesetting.enable = true;

        # Save GPU memory to disk on suspend (off).
        powerManagement.enable = false;

        # Turn the GPU off when unused, for laptops with two GPUs (off).
        powerManagement.finegrained = false;

        # Use the closed-source driver; the open one does not support this older GPU.
        open = false;

        # Install the "NVIDIA X Server Settings" app.
        nvidiaSettings = true;

        # Driver version (must match boot.extraModulePackages above).
        package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

    };

    # Variables that tell apps and Hyprland to use the NVIDIA GPU.
    environment.sessionVariables = {
        # Aquamarine/Hyprland: Specifies the exact GPU device to use for Direct Rendering Manager (DRM).
        # Useful in multi-GPU/laptop setups to force the dedicated NVIDIA card over integrated graphics.
        AQ_DRM_DEVICES = "/dev/dri/card1";

        # Forces the Generic Buffer Management (GBM) API to use the NVIDIA DRM driver.
        # Essential for rendering Wayland compositors smoothly on modern NVIDIA drivers.
        GBM_BACKEND = "nvidia-drm";

        # Forces Video Acceleration API (VA-API) to use NVIDIA hardware acceleration for video decoding.
        LIBVA_DRIVER_NAME = "nvidia";

        # Tells GLX (OpenGL Extension to the X Window System) to use NVIDIA's hardware vendor library.
        # Prevents applications from falling back to software rendering or integrated graphics.
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";

        # Disable G-Sync/VRR at the driver level to prevent black screen flashes on Wayland.
        # VRR is also disabled in hyprland.conf (vrr = 0).
        __GL_GSYNC_ALLOWED = "0";
        __GL_VRR_ALLOWED = "0";

    };

    # The login screen (display-manager service) runs BEFORE any user session,
    # so the sessionVariables above don't reach it. These duplicated NVIDIA
    # variables make the login screen use the NVIDIA driver too.
    # (Originally added for SDDM; the login screen is now Noctalia Greeter.)
    systemd.services.display-manager.environment = {
        GBM_BACKEND               = "nvidia-drm";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        LIBVA_DRIVER_NAME         = "nvidia";
    };
}
