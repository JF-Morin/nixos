# Zsh: the shell (the program that runs your commands in the terminal).
{ config, pkgs, userSettings, ... } :

{
    programs.zsh = {
        enable = true;
        autosuggestion.enable = true;  # Suggest commands from history in grey; press → to accept
        history = {
            size = 1000;  # Commands remembered
        };
        # Run at the start of every shell: zoxide (`z` to jump to folders) and the prompt.
        # Prompt: Oh My Posh by default; `use-starship` / `use-posh` restart the shell with the other one.
        initContent = ''
            eval "$(zoxide init zsh)"
            if [[ "$PROMPT_THEME" == starship ]]; then
                eval "$(starship init zsh)"
            else
                eval "$(oh-my-posh init zsh --config ~/.config/oh-my-posh/jf_morin.omp.json)"
            fi
        '';
        # Short names for longer commands.
        shellAliases = {
            # Nixos, flakes and home-manager
            nrsf = "sudo nixos-rebuild switch --flake";
            hmsf = "home-manager switch --flake";

            # Prompt theme, for comparing (this shell only)
            use-starship = "PROMPT_THEME=starship exec zsh";
            use-posh = "PROMPT_THEME=posh exec zsh";

            # LS & tree
            ls = "eza --icons=auto";
            ll = "eza -la --icons=auto";
            tree = "eza --tree --icons=auto";
        };
    };
}
