# Oh My Posh: the prompt theme (the line shown before each command).
{ config, pkgs, lib, ... }:

{
    programs.oh-my-posh = {
        enable = true;
        # Off: zsh.nix loads it with your own theme file instead.
        enableZshIntegration = false;
    };

    # Your prompt theme file.
    home.file.".config/oh-my-posh/jf_morin.omp.json".source = ./jf_morin.omp.json;
}
