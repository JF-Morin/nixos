# Bootloader.
{ ... }:

{
    # systemd-boot: the simple UEFI boot menu that lists system versions.
    boot.loader.systemd-boot.enable = true;
    boot.loader.systemd-boot.configurationLimit = 3; # Boot menu entries to keep
    # Allow NixOS to register itself in the computer's UEFI boot list.
    boot.loader.efi.canTouchEfiVariables = true;
}
