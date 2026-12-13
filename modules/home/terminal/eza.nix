# eza: a modern replacement for `ls`, with colours and file icons.
{ config, pkgs, ... } :

{
    programs.eza = {
        enable = true;
        colors = "auto";  # Colours when the output is a terminal
        icons = "auto";   # File icons when the output is a terminal
    };
}
