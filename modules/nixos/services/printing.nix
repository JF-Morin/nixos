# Printing (CUPS). Network printers are found by Avahi (core/networking.nix).
{ ... }:

{
    services.printing.enable = true;
}
