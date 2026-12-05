# Audio, using PipeWire (the modern Linux sound system).
{ config, pkgs, ... }: 

{
    # Enable sound with pipewire.
    services.pulseaudio.enable = false; # For older applications, pipewire.pulse is used instead
    # RealtimeKit: gives audio a high priority to avoid crackling.
    security.rtkit.enable = true;
    services.pipewire = {
        enable = true;
        alsa.enable = true;          # Apps that use ALSA (the low-level Linux sound API)
        alsa.support32Bit = true;    # ...including 32-bit apps such as older games and Steam
        pulse.enable = true;         # Apps made for PulseAudio (most desktop apps)
        # JACK apps (pro audio): start them with `pw-jack <app>` (the global
        # jack.enable option is deprecated since 26.11).
        wireplumber.enable = true;   # Picks devices and routes audio (e.g. switch to headphones)
    };

    # Provides the `pw-jack` command for running JACK apps through PipeWire.
    environment.systemPackages = [ pkgs.pipewire.jack ];
}
