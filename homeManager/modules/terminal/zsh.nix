# Zsh: the shell (the program that runs your commands in the terminal).
{ config, pkgs, userSettings, ... } :

{
    programs.zsh = {
        enable = true;
        autosuggestion.enable = true;  # Suggest commands from history in grey; press → to accept
        history = {
            size = 1000;  # Commands remembered
        };
        # Run at the start of every shell: zoxide (`z` to jump to folders).
        # The prompt (Starship) is loaded by starship.nix.
        initContent = ''
            eval "$(zoxide init zsh)"
        '';
        # Short names for longer commands.
        shellAliases = {
            # Nixos, flakes and home-manager
            nrsf = "sudo nixos-rebuild switch --flake";
            hmsf = "home-manager switch --flake";

            # LS & tree
            ls = "eza --icons=auto";
            ll = "eza -la --icons=auto";
            tree = "eza --tree --icons=auto";
        };
    };
}
