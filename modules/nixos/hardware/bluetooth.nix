# Bluetooth support (headphones, controllers, mice...).
# Pairing is done from the Noctalia bar.
{ config, pkgs, ... }: 

{
    # Enable bluetooth
    hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;          # Turn the Bluetooth adapter on at startup
        settings = {
            General = {
                Experimental = true;     # Extra features, e.g. showing headphone battery level
                FastConnectable = true;  # Reconnect to known devices faster (uses a bit more power)
                # If a paired device forgot our key and pairs again, accept it
                # instead of needing "remove device" and a fresh pairing.
                JustWorksRepairing = "always";
            };
            Policy = {
                # After the link drops unexpectedly (out of range, adapter reset after
                # suspend), keep trying to reconnect for about 2 minutes.
                ReconnectAttempts = 7;
                ReconnectIntervals = "1,2,4,8,16,32,64";
            };
        };

    };
    # The btusb driver puts the adapter to sleep after 2 s idle by default, so it
    # misses earbuds trying to connect when taken out of the case. Keep it awake.
    boot.extraModprobeConfig = ''
        options btusb enable_autosuspend=0
    '';

    # Not needed because of noctalia
    # services.blueman.enable = true;
}
