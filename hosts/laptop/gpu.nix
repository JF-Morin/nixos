# Laptop graphics (Intel integrated GPU) and battery/power settings.
{ config, pkgs, ... }: {

    # 1. Hardware Video Acceleration (Intel VA-API)
    hardware.graphics = {
        enable = true;        # OpenGL/Vulkan support
        enable32Bit = true;   # ...also for 32-bit apps (Steam and older games)
        # Video decoding/encoding drivers (smooth video with less battery use).
        extraPackages = with pkgs; [
            intel-media-driver # For Broadwell (5th gen) and newer CPUs
            intel-vaapi-driver # For older Intel CPUs (can be kept as fallback)
            vpl-gpu-rt         # Necessary for Quick Sync video on newer Intel chips
        ];
    };

    # 2. Optimized Environment Variables for Intel + Wayland
    environment.sessionVariables = {
        # Forces Video Acceleration API (VA-API) to use the Intel Media Driver
        LIBVA_DRIVER_NAME = "iHD";

        # Tells hardware acceleration frameworks to prefer Intel integrated graphics
        VDPAU_DRIVER = "va_gl";
    };

    # 3. Laptop Power Management (Crucial for battery life!)
    # TLP: automatic power saving, with different settings on battery and when plugged in.
    services.tlp = {
        enable = true;
        settings = {
            # How the CPU picks its speed: full speed when plugged in, save power on battery.
            CPU_SCALING_GOVERNOR_ON_AC = "performance";
            CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

            # Speed vs battery preference given to the CPU itself.
            CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
            CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

            # Keep the Bluetooth adapter awake (TLP autosuspends it after 2 s otherwise),
            # so earbuds can connect on their own when taken out of the case.
            USB_EXCLUDE_BTUSB = 1;

            # Optional: Helps prevent battery degradation if plugged in often
            # START_CHARGE_THRESH_BAT0 = 75;
            # STOP_CHARGE_THRESH_BAT0 = 80;
        };
    };

    # Disable conflicting power management daemons if using TLP
    services.power-profiles-daemon.enable = false;

    # Battery info over D-Bus (needed by Noctalia's battery widget; compatible with TLP)
    services.upower.enable = true;
}
