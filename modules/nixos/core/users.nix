# User accounts: one per user listed for this computer (config/users.nix).
{ pkgs, sysConfig, ... }:

{
    # Zsh must be enabled system-wide to be used as a login shell.
    programs.zsh.enable = true;
    # Shell for any user that doesn't choose one.
    users.defaultUserShell = pkgs.zsh;
    # Create one account per user listed for this computer (config/users.nix).
    users.users = builtins.listToAttrs (map (user: {
        name = user.username;
        value = {
            isNormalUser = user.isNormalUser;
            description = user.description;
            # Groups give permissions: "networkmanager" to change Wi-Fi,
            # "wheel" to use sudo, "docker" to run Docker without sudo.
            extraGroups = [ "networkmanager" ] ++ (if user.isAdmin then [ "wheel" "docker" ] else []);
            shell = pkgs.${user.defaultShell};
        };
    }) sysConfig.users);
}
