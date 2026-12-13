# Remote deployment: the desktop builds the laptop's configuration and pushes
# it over SSH with deploy-rs (see `deploy.nodes` in flake.nix).
{ pkgs, sysConfig, ... }:

{
    # The laptop accepts root logins with the desktop's SSH key (key only: the
    # default `PermitRootLogin = "prohibit-password"` refuses root passwords).
    users.users.root.openssh.authorizedKeys.keyFiles =
        pkgs.lib.optionals (sysConfig.system.name == "laptop") [ ../../../config/ssh/jf-desktop.pub ];
}
