# Remote access: SSH and the Tailscale VPN.
{ ... }:

{
    # Enable the OpenSSH daemon.
    # Lets you log in to this computer from another one with `ssh`.
    services.openssh.enable = true;

    # Tailscale: private VPN that connects your devices from anywhere.
    services.tailscale.enable = true;
}
