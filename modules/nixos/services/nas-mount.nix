# Connects the NAS (SMB) shares in the background as soon as the network is up,
# instead of making the boot wait for the network.
{ lib, pkgs, sysConfig, ... }:

let
    # Every share mount, for every user (e.g. home-jf-nasty-media.mount)
    mountUnits = lib.concatMap (user:
        map (share: {
            inherit (share) address;
            unit = "${lib.replaceStrings [ "/" ] [ "-" ] "home/${user.username}/nasty/${share.name}"}.mount";
        }) sysConfig.shares
    ) sysConfig.users;
in
{
    # Connect the SMB shares in the background. Nothing in the boot waits for this.
    systemd.services.nas-mount = {
        description = "Connect SMB shares once the network is up";
        serviceConfig.Type = "oneshot";
        path = [ pkgs.bash pkgs.coreutils ];
        script = lib.concatMapStringsSep "\n" (m: ''
            # Only try when the server answers (skips quickly away from home)
            if timeout 3 bash -c '</dev/tcp/${m.address}/445' 2>/dev/null; then
                systemctl reset-failed ${m.unit} 2>/dev/null || true
                systemctl start --no-block ${m.unit} || true
            fi
        '') mountUnits;
    };

    # NetworkManager runs this each time a connection comes up
    networking.networkmanager.dispatcherScripts = [{
        type = "basic";
        source = pkgs.writeShellScript "nas-mount-on-network-up" ''
            [ "$2" = "up" ] || exit 0
            case "$1" in
                lo|docker*|br-*|veth*) exit 0 ;;
            esac
            ${pkgs.systemd}/bin/systemctl start --no-block nas-mount.service
        '';
    }];
}
