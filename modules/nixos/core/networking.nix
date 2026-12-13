# Network: host name, NetworkManager, local name discovery.
{ sysConfig, ... }:

{
    networking.hostName = "JF-"+"${sysConfig.system.name}"; # Define your hostname.
    #networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
    # Enable networking
    # NetworkManager handles Wi-Fi and Ethernet (also used by the Noctalia network menu).
    networking.networkmanager.enable = true;
    # Do not hold up the boot until the network is connected (shares: see services/nas.nix)
    systemd.services.NetworkManager-wait-online.enable = false;

    # Avahi: finds devices on the local network by name (e.g. printers, "nas.local").
    services.avahi = {
        enable = true;
        nssmdns4 = true;        # Resolve *.local names
        openFirewall = true;    # Allow its discovery traffic through the firewall
    };

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";
}
