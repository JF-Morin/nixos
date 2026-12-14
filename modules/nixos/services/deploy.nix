# Remote deployment: the desktop builds a computer's configuration and pushes it
# over SSH with deploy-rs (`deploy .#<name>`, see `deploy.nodes` in flake.nix).
# Applies to every computer with a `deployHost` in config/systems.nix.
{ lib, sysConfig, ... }:

{
    # Accept root logins with the desktop's SSH key (key only: the default
    # `PermitRootLogin = "prohibit-password"` refuses root passwords).
    users.users.root.openssh.authorizedKeys.keyFiles =
        lib.optionals (sysConfig.system ? deployHost) [ ../../../config/ssh/jf-desktop.pub ];
}
