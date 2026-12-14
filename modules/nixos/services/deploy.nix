# Remote deployment: one computer builds another's configuration and pushes it
# over SSH with deploy-rs (`deploy .#<name>`, see `deploy.nodes` in flake.nix).
# Applies to every computer with a `deployHost` in config/systems.nix.
{ lib, sysConfig, ... }:

let
    # SSH keys allowed to deploy: jf's key on each computer.
    deployKeys = [
        ../../../config/ssh/jf-desktop.pub
        ../../../config/ssh/jf-laptop.pub
    ];
in
{
    # Accept root logins with these keys (key only: the default
    # `PermitRootLogin = "prohibit-password"` refuses root passwords).
    users.users.root.openssh.authorizedKeys.keyFiles =
        lib.optionals (sysConfig.system ? deployHost) deployKeys;
}
