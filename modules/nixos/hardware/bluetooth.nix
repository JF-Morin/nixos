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
            };
        };

    };
    # Not needed because of noctalia
    # services.blueman.enable = true;
}
