# Fonts installed for every user.
{ pkgs, ... }:

{
    fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono  # Main font, includes icons for the terminal and bar
        font-awesome               # Icon font
        mona-sans                  # GitHub's interface font (Herdr's panels)
    ];
}
