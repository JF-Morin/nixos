# Starship: the prompt theme (the line shown before each command).
{ lib, ... }:

{
    programs.starship = {
        enable = true;
        # Load it in every zsh shell.
        enableZshIntegration = true;
        # Your prompt theme file.
        settings = lib.importTOML ./jf_morin.starship.toml;
    };
}
