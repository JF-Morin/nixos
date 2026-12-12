# Starship: an alternative prompt theme, installed next to Oh My Posh to compare.
{ lib, ... }:

{
    programs.starship = {
        enable = true;
        # Off: zsh.nix picks which prompt to load.
        enableZshIntegration = false;
        # Your prompt theme file.
        settings = lib.importTOML ./jf_morin.starship.toml;
    };
}
