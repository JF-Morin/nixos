# Base system services every computer needs, and the NixOS state version.
{ sysConfig, ... }:

{
    # dconf: settings database used by GTK/GNOME apps (themes, app preferences).
    programs.dconf.enable = true;
    # Polkit: lets normal apps ask for admin rights (e.g. mounting, power off, login-screen sync).
    security.polkit.enable = true;
    # D-Bus: the message bus apps and services use to talk to each other.
    services.dbus.enable = true;

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    # Set per computer in config/systems.nix.
    system.stateVersion = sysConfig.system.stateVersion; # Did you read the comment?
}
