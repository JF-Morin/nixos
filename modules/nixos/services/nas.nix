# NAS (SMB) shares: one network folder per user and share, ~/nasty/<share>
# (shares listed in config/shares.nix). They connect in the background as soon
# as the network is up, instead of making the boot wait for the network.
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
    # Samba: Windows-style file sharing (SMB). Also lets this computer share folders.
    services.samba.enable = true;

    # Tools needed to connect SMB (NAS) shares.
    environment.systemPackages = [
        pkgs.cifs-utils
    ];

    # Create all necessary parent folder (nasty) and secrets
    # tmpfiles rules create folders at boot ("d" = directory, mode, owner, group).
    systemd.tmpfiles.rules = [] ++ (builtins.concatMap (user: [
        # Create the secrets file
        #"f+ /etc/nixos/smb-secrets-${user.username} 0600 root root - username=SMB_USERNAME\\npassword=SMB_PASSWORD"
        # Folder for the NAS login files (created by hand, not stored in git):
        # /etc/nixos/smb-secrets/smb-secrets-<user> containing username=... and password=...
        "d /etc/nixos/smb-secrets 0755 root root"

        # Create parent folder for shares in NASTY
        "d /home/${user.username}/nasty 0755 ${user.username} users -"

    ] ++ (map (share:
            # Create a dedicated local folder for every share in the descriptions
            "d /home/${user.username}/nasty/${share.name} 0755 ${user.username} users -"
        ) sysConfig.shares)
    ) sysConfig.users);

    # Create all mount folders with the user's credentials
    # One network drive per user and share: //<address>/<share> appears at ~/nasty/<share>.
    fileSystems = builtins.listToAttrs (builtins.concatMap (user:
        map (share:{
            name = "/home/${user.username}/nasty/${share.name}";
            value = {
                device = "//${share.address}/${share.name}";
                fsType = "cifs";                       # cifs = the Linux SMB client
                options = [
                    # File with the NAS username and password.
                    "credentials=/etc/nixos/smb-secrets/smb-secrets-${user.username}"
                    # Connect when the folder is first opened, not during boot,
                    # so a missing NAS never slows the boot down.
                    "x-systemd.automount"
                    "noauto"
                    # It's a network drive: wait for the network before connecting.
                    "_netdev"
                    "x-systemd.requires=network-online.target"
                    "x-systemd.after=network-online.target"
                    # Give up after 30 seconds if the NAS doesn't answer.
                    "x-systemd.mount-timeout=30"
                    # Show every file as owned by this user and the "users" group.
                    "uid=${user.username}"
                    "gid=users"
                    "forceuid"
                    "forcegid"
                    # Permissions shown for files and folders (rwxr-xr-x).
                    "file_mode=0755"
                    "dir_mode=0755"
                    # Handle accented file names correctly.
                    "iocharset=utf8"
                    # SMB protocol version 3.0.
                    "vers=3.0"
                ];
            };
        }) sysConfig.shares
    ) sysConfig.users);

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
