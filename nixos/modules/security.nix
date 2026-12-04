# Security settings.
{ ... }:

{
    # Polkit: lets normal apps ask for admin rights (also enabled in configuration.nix).
    security.polkit.enable = true;
}
